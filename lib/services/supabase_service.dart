import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

class SupabaseService {
  SupabaseService._();

  static final SupabaseService instance = SupabaseService._();

  SupabaseClient get client => Supabase.instance.client;

  User? get user => client.auth.currentUser;

  Future<List<Product>> products({
    String search = '',
    String category = 'All',
  }) async {
    var query = client.from('products').select().eq('is_active', true);

    if (category != 'All') {
      query = query.eq('category', category);
    }

    if (search.trim().isNotEmpty) {
      query = query.ilike('name', '%${search.trim()}%');
    }

    final rows = await query.order('created_at', ascending: false);

    return rows.map((row) => Product.fromMap(row)).toList();
  }

  Future<List<String>> categories() async {
    final rows =
        await client.from('products').select('category').eq('is_active', true);

    final values = rows
        .map((e) => e['category'] as String? ?? '')
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    return ['All', ...values];
  }

  Future<void> ensureProfile({
    String? fullName,
    String? phone,
  }) async {
    final current = user;

    if (current == null) return;

    await client.from('profiles').upsert({
      'id': current.id,
      'email': current.email,
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
    }, onConflict: 'id');
  }

  Future<Map<String, dynamic>> profile() async {
    final current = user;

    if (current == null) return {};

    final row = await client
        .from('profiles')
        .select()
        .eq('id', current.id)
        .maybeSingle();

    return row ?? {};
  }

  Future<String> uploadProfileImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final current = user;

    if (current == null) {
      throw Exception('User not logged in');
    }

    final extension =
        fileName.contains('.') ? fileName.split('.').last.toLowerCase() : 'jpg';

    const allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];

    if (!allowedExtensions.contains(extension)) {
      throw Exception('Please select a JPG, PNG or WEBP image.');
    }

    final contentType = switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };

    final path =
        '${current.id}/${DateTime.now().microsecondsSinceEpoch}.$extension';

    await client.storage.from('profile-images').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: contentType,
            upsert: false,
          ),
        );

    final imageUrl = client.storage.from('profile-images').getPublicUrl(path);

    await client.from('profiles').update({
      'avatar_url': imageUrl,
    }).eq('id', current.id);

    return imageUrl;
  }

  Future<Set<String>> wishlistIds() async {
    final rows = await client
        .from('wishlists')
        .select('product_id')
        .eq('user_id', user!.id);

    return rows.map((e) => e['product_id'].toString()).toSet();
  }

  Future<void> setWishlisted(String productId, bool saved) async {
    if (saved) {
      await client.from('wishlists').upsert({
        'user_id': user!.id,
        'product_id': productId,
      });
    } else {
      await client
          .from('wishlists')
          .delete()
          .eq('user_id', user!.id)
          .eq('product_id', productId);
    }
  }

  Future<void> placeOrder({
    required List<Map<String, dynamic>> items,
    required String address,
    required String phone,
  }) async {
    await client.rpc('place_rivo_cod_order', params: {
      'p_shipping_address': address,
      'p_phone': phone,
      'p_items': items
          .map((item) => {
                'product_id': item['product_id'],
                'quantity': item['quantity'],
              })
          .toList(),
    });
  }

  Future<List<Map<String, dynamic>>> myOrders() async {
    final currentUser = user;
    if (currentUser == null) {
      return [];
    }

    return await client
        .from('orders')
        .select('*, order_items(*)')
        .eq('user_id', currentUser.id)
        .order('created_at', ascending: false);
  }

  Future<bool> isAdmin() async {
    final currentUser = user;
    if (currentUser == null) {
      return false;
    }

    final row = await client
        .from('profiles')
        .select('role')
        .eq('id', currentUser.id)
        .maybeSingle();

    return row?['role'] == 'admin';
  }

  Future<void> saveProduct(Product product, {String? id}) async {
    if (id == null) {
      await client.from('products').insert(product.toInsertMap());
    } else {
      await client.from('products').update(product.toInsertMap()).eq('id', id);
    }
  }

  Future<void> updateOrderStatus(String id, String status) async {
    if (!await isAdmin()) {
      throw Exception('Only admins can update order statuses.');
    }

    await client.from('orders').update({
      'status': status,
    }).eq('id', id);
  }
}
