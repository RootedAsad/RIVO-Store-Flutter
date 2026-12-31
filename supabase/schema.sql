-- Run this script in Supabase SQL Editor before starting the app.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  full_name text not null default '',
  phone text not null default '',
  role text not null default 'customer' check (role in ('customer','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text not null default '',
  price numeric(12,2) not null check (price >= 0),
  image_url text not null default '',
  category text not null default 'General',
  stock integer not null default 0 check (stock >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.wishlists (
  user_id uuid not null references public.profiles(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, product_id)
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id),
  total numeric(12,2) not null check (total >= 0),
  payment_method text not null default 'COD' check (payment_method = 'COD'),
  payment_status text not null default 'unpaid' check (payment_status in ('unpaid','paid')),
  status text not null default 'pending' check (status in ('pending','confirmed','processing','shipped','delivered','cancelled')),
  shipping_address text not null,
  phone text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  product_name text not null,
  unit_price numeric(12,2) not null check (unit_price >= 0),
  quantity integer not null check (quantity > 0)
);

create or replace function public.create_profile_for_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, email, full_name)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'full_name',''))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_rivo on auth.users;
create trigger on_auth_user_created_rivo after insert on auth.users
for each row execute procedure public.create_profile_for_new_user();

create or replace function public.is_rivo_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

alter table public.profiles enable row level security;
alter table public.products enable row level security;
alter table public.wishlists enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;

drop policy if exists "profiles read own or admin" on public.profiles;
create policy "profiles read own or admin" on public.profiles for select to authenticated using (id = auth.uid() or public.is_rivo_admin());
drop policy if exists "profiles update own or admin" on public.profiles;
create policy "profiles update own or admin" on public.profiles for update to authenticated using (id = auth.uid() or public.is_rivo_admin()) with check (id = auth.uid() or public.is_rivo_admin());

drop policy if exists "active products public read" on public.products;
create policy "active products public read" on public.products for select to anon, authenticated using (is_active = true or public.is_rivo_admin());
drop policy if exists "admin manage products" on public.products;
create policy "admin manage products" on public.products for all to authenticated using (public.is_rivo_admin()) with check (public.is_rivo_admin());

drop policy if exists "users manage own wishlist" on public.wishlists;
create policy "users manage own wishlist" on public.wishlists for all to authenticated using (user_id = auth.uid() or public.is_rivo_admin()) with check (user_id = auth.uid() or public.is_rivo_admin());

drop policy if exists "users create own orders" on public.orders;
create policy "users create own orders" on public.orders for insert to authenticated with check (user_id = auth.uid() and payment_method = 'COD' and payment_status = 'unpaid');
drop policy if exists "users read own orders or admin" on public.orders;
create policy "users read own orders or admin" on public.orders for select to authenticated using (user_id = auth.uid() or public.is_rivo_admin());
drop policy if exists "admin update orders" on public.orders;
create policy "admin update orders" on public.orders for update to authenticated using (public.is_rivo_admin()) with check (public.is_rivo_admin());

drop policy if exists "users create items for own orders" on public.order_items;
create policy "users create items for own orders" on public.order_items for insert to authenticated with check (exists (select 1 from public.orders o where o.id = order_id and o.user_id = auth.uid()));
drop policy if exists "users read own order items or admin" on public.order_items;
create policy "users read own order items or admin" on public.order_items for select to authenticated using (exists (select 1 from public.orders o where o.id = order_id and (o.user_id = auth.uid() or public.is_rivo_admin())));
drop policy if exists "admin manage order items" on public.order_items;
create policy "admin manage order items" on public.order_items for all to authenticated using (public.is_rivo_admin()) with check (public.is_rivo_admin());

-- After creating your own account, promote it to admin from SQL Editor:
-- update public.profiles set role = 'admin' where email = 'YOUR_EMAIL_ADDRESS';

-- Secure COD checkout: prices and stock are read from the database, not trusted from the browser.
create or replace function public.place_rivo_cod_order(
  p_shipping_address text,
  p_phone text,
  p_items jsonb
) returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_order_id uuid;
  v_item jsonb;
  v_product public.products%rowtype;
  v_quantity integer;
  v_total numeric(12,2) := 0;
begin
  if v_user_id is null then raise exception 'You must be signed in.'; end if;
  if length(trim(coalesce(p_shipping_address,''))) < 10 then raise exception 'A complete delivery address is required.'; end if;
  if length(trim(coalesce(p_phone,''))) < 7 then raise exception 'A valid phone number is required.'; end if;
  if jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then raise exception 'Your cart is empty.'; end if;

  -- Lock each product row while checking stock and calculating the authoritative total.
  for v_item in select value from jsonb_array_elements(p_items) loop
    v_quantity := (v_item->>'quantity')::integer;
    if v_quantity < 1 then raise exception 'Invalid item quantity.'; end if;
    select * into v_product from public.products
      where id = (v_item->>'product_id')::uuid and is_active = true
      for update;
    if not found then raise exception 'A product is no longer available.'; end if;
    if v_product.stock < v_quantity then raise exception 'Insufficient stock for %.', v_product.name; end if;
    v_total := v_total + (v_product.price * v_quantity);
  end loop;

  insert into public.orders(user_id,total,payment_method,payment_status,status,shipping_address,phone)
  values (v_user_id,v_total,'COD','unpaid','pending',trim(p_shipping_address),trim(p_phone))
  returning id into v_order_id;

  for v_item in select value from jsonb_array_elements(p_items) loop
    v_quantity := (v_item->>'quantity')::integer;
    select * into v_product from public.products where id = (v_item->>'product_id')::uuid for update;
    insert into public.order_items(order_id,product_id,product_name,unit_price,quantity)
    values (v_order_id,v_product.id,v_product.name,v_product.price,v_quantity);
    update public.products set stock = stock - v_quantity where id = v_product.id;
  end loop;

  return v_order_id;
end;
$$;

revoke all on function public.place_rivo_cod_order(text,text,jsonb) from public;
grant execute on function public.place_rivo_cod_order(text,text,jsonb) to authenticated;
