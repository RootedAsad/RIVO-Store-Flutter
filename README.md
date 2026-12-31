# RIVO Store

RIVO is a Flutter Web e-commerce application powered by Supabase. It provides customer shopping features and an admin panel for managing products and orders.

**Tagline:** DISCOVER · SHOP · ENJOY

**Technology Stack:** Flutter, Dart, Supabase, PostgreSQL

**Payment Method:** Cash on Delivery (COD)

## 1. Requirements

- Flutter SDK installed and configured in PATH
- A Supabase project
- Google Chrome for Flutter Web testing
- VS Code (recommended)

## 2. Configure Supabase

1. Open `lib/core/config.dart`.
2. Add your Supabase Project URL.
3. Add your Supabase publishable key (or anon key, if configured).
4. Never use the Supabase `service_role` key in the Flutter application.

## 3. Database Setup

1. Open your Supabase project dashboard.
2. Navigate to SQL Editor.
3. Open `supabase/schema.sql`.
4. Run the complete SQL script in your Supabase project.

The database supports:

- User profiles and role management
- Products and product categories
- Customer wishlists
- Orders and order items
- Cash on Delivery order processing
- Row Level Security (RLS) policies
- Server-side order processing through the `place_rivo_cod_order` RPC

### Profile Picture Setup

The profile image feature requires:

- A public Supabase Storage bucket named `profile-images`
- An `avatar_url` column in `public.profiles`
- Appropriate Storage upload and read policies
- Profile update permissions for the authenticated user

If these settings are not included in `schema.sql`, configure them separately in Supabase.

### Product Images

The application stores product image URLs in the products table. Product images can use externally hosted HTTPS image URLs.

## 4. Create the First Admin Account

1. Register an account through the application.
2. Open Supabase SQL Editor.
3. Assign the admin role to your account:

```sql
UPDATE public.profiles
SET role = 'admin'
WHERE email = 'you@example.com';
```

4. Sign out and sign in again.
5. Open the account menu and access the Admin Panel.

Only a trusted project owner should assign admin roles.

## 5. Run the Application

Install dependencies:

```bash
flutter pub get
```

Run the application in Chrome:

```bash
flutter run -d chrome
```

Create a production web build:

```bash
flutter build web --release
```

## 6. Customer Features

- Email and password registration
- Secure sign-in and sign-out
- Browse products from Supabase
- Search and category filtering
- Product details and stock information
- Add products to cart
- Manage cart quantities
- Persistent wishlist
- Cash on Delivery checkout
- Delivery phone number and address
- View order history
- Refresh order history to see updated statuses
- Edit profile name and phone number
- Upload and display profile pictures

## 7. Admin Features

- Admin authentication and role verification
- Admin dashboard
- Create and edit products
- Manage product information
- View customer orders
- Update order statuses
- Refresh the order list
- Manage order processing through Supabase

## 8. Order Management

RIVO supports Cash on Delivery only.

- Customers place orders with delivery details.
- Orders are processed through the `place_rivo_cod_order` database function.
- The backend validates product prices and stock during order creation.
- Admins can update order statuses.
- Updated statuses are saved in Supabase.
- Customers can see the latest order status by reopening or refreshing My Orders.

## 9. Security

- Supabase authentication is used for user accounts.
- Row Level Security protects database records.
- Customers can access their own order information.
- Admin permissions are restricted by role.
- Admin role assignment is performed by a trusted project owner.
- The Supabase service role key must never be exposed in the client application.

## 10. Project Limitations

The current version does not include:

- Online payment gateway integration
- Courier API integration or live shipment tracking
- Automated email or SMS notifications
- Guest checkout
- Native Android APK release
- Automated application test suite

The application is currently configured for Flutter Web. Android support would require separate device testing and an Android build.

## 11. Project Purpose

RIVO was developed as a university semester mini-project to demonstrate practical Flutter development, Supabase integration, authentication, database operations, role-based access, e-commerce functionality and responsive user interface design.

---

**Project:** RIVO Store  
**Platform:** Flutter Web  
**Backend:** Supabase  
**Payment:** Cash on Delivery