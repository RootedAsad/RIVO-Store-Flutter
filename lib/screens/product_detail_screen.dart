import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/product.dart';
import '../services/store_state.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});
  final Product product;
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(padding: const EdgeInsets.all(20), children: [
                ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: AspectRatio(
                        aspectRatio: 1.5,
                        child: product.imageUrl.isEmpty
                            ? const ColoredBox(
                                color: RivoTheme.ice,
                                child: Icon(Icons.image_outlined, size: 70))
                            : CachedNetworkImage(
                                imageUrl: product.imageUrl,
                                fit: BoxFit.contain,
                                errorWidget: (_, __, ___) => const ColoredBox(
                                    color: RivoTheme.ice,
                                    child:
                                        Icon(Icons.broken_image_outlined))))),
                const SizedBox(height: 20),
                Text(product.category.toUpperCase(),
                    style: const TextStyle(
                        color: RivoTheme.blue,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(product.name,
                    style: const TextStyle(
                        fontSize: 27, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Text('Rs. ${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontSize: 23,
                        color: RivoTheme.navy,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                Text(
                    product.description.isEmpty
                        ? 'No description provided.'
                        : product.description,
                    style: const TextStyle(height: 1.5)),
                const SizedBox(height: 12),
                Text(
                    product.stock > 0
                        ? '${product.stock} available'
                        : 'Currently out of stock',
                    style: TextStyle(
                        color: product.stock > 0 ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 22),
                Consumer<StoreState>(
                    builder: (_, state, __) => FilledButton.icon(
                        onPressed: product.stock < 1
                            ? null
                            : () {
                                state.add(product);
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Added to cart.')));
                              },
                        icon: const Icon(Icons.shopping_bag_outlined),
                        label: const Text('Add to cart'))),
              ]))));
}
