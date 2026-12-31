import 'package:flutter/foundation.dart';
import '../models/cart_line.dart';
import '../models/product.dart';
import 'supabase_service.dart';

class StoreState extends ChangeNotifier {
  final Map<String, CartLine> _cart = {};
  Set<String> wishlist = {};
  List<Product> products = [];
  List<String> categories = ['All'];
  bool loading = false;
  String? error;

  List<CartLine> get cartItems => _cart.values.toList();
  int get cartCount => _cart.values.fold(0, (sum, line) => sum + line.quantity);
  double get cartTotal => _cart.values.fold(0, (sum, line) => sum + line.total);

  void add(Product product) {
    final line = _cart[product.id];
    if (line == null) {
      _cart[product.id] = CartLine(product: product);
    } else if (line.quantity < product.stock) {
      line.quantity++;
    }
    notifyListeners();
  }

  void remove(String id) {
    _cart.remove(id);
    notifyListeners();
  }

  void changeQuantity(String id, int value) {
    final line = _cart[id];
    if (line == null) {
      return;
    }
    if (value <= 0) {
      _cart.remove(id);
    } else if (value <= line.product.stock) {
      line.quantity = value;
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  Future<void> loadProducts(
      {String search = '', String category = 'All'}) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      products = await SupabaseService.instance.products(
        search: search,
        category: category,
      );
      categories = await SupabaseService.instance.categories();
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> loadUserData() async {
    try {
      wishlist = await SupabaseService.instance.wishlistIds();
    } catch (_) {}
    notifyListeners();
  }

  Future<void> toggleWishlist(Product product) async {
    final save = !wishlist.contains(product.id);
    if (save) {
      wishlist.add(product.id);
    } else {
      wishlist.remove(product.id);
    }
    notifyListeners();
    try {
      await SupabaseService.instance.setWishlisted(product.id, save);
    } catch (_) {
      if (save) {
        wishlist.remove(product.id);
      } else {
        wishlist.add(product.id);
      }
      notifyListeners();
      rethrow;
    }
  }
}
