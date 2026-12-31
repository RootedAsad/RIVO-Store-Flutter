import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../services/store_state.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Shopping cart')),
      body: Consumer<StoreState>(builder: (_, state, __) {
        if (state.cartItems.isEmpty) {
          return const Center(child: Text('Your cart is empty.'));
        }
        return Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: ListView(padding: const EdgeInsets.all(18), children: [
                  ...state.cartItems.map((line) => Card(
                      child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(children: [
                            ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SizedBox(
                                    width: 76,
                                    height: 76,
                                    child: line.product.imageUrl.isEmpty
                                        ? const ColoredBox(
                                            color: Color(0xFFE3F2FD),
                                            child: Icon(Icons.image))
                                        : CachedNetworkImage(
                                            imageUrl: line.product.imageUrl,
                                            fit: BoxFit.cover,
                                            errorWidget: (_, __, ___) =>
                                                const Icon(
                                                    Icons.broken_image)))),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(line.product.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  Text(
                                      'Rs. ${line.product.price.toStringAsFixed(0)}'),
                                  Row(children: [
                                    IconButton(
                                        onPressed: () => state.changeQuantity(
                                            line.product.id, line.quantity - 1),
                                        icon: const Icon(
                                            Icons.remove_circle_outline)),
                                    Text('${line.quantity}'),
                                    IconButton(
                                        onPressed: () => state.changeQuantity(
                                            line.product.id, line.quantity + 1),
                                        icon: const Icon(
                                            Icons.add_circle_outline))
                                  ])
                                ])),
                            IconButton(
                                onPressed: () => state.remove(line.product.id),
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red)),
                          ])))),
                  const SizedBox(height: 14),
                  Card(
                      child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(children: [
                            Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Subtotal'),
                                  Text(
                                      'Rs. ${state.cartTotal.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800))
                                ]),
                            const SizedBox(height: 5),
                            const Align(
                                alignment: Alignment.centerLeft,
                                child: Text('Payment: Cash on Delivery',
                                    style: TextStyle(color: Colors.green))),
                            const SizedBox(height: 15),
                            SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                    onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const CheckoutScreen())),
                                    child: const Text('Continue to checkout')))
                          ])))
                ])));
      }));
}
