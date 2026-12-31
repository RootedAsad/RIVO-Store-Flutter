import 'product.dart';

class CartLine {
  final Product product;
  int quantity;
  CartLine({required this.product, this.quantity = 1});
  double get total => product.price * quantity;
}
