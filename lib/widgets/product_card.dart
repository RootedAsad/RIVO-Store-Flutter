import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/product.dart';
import '../services/store_state.dart';
import '../screens/product_detail_screen.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});
  final Product product;
  @override
  Widget build(BuildContext context) => Consumer<StoreState>(
      builder: (context, state, _) => InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ProductDetailScreen(product: product))),
            child: Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          child: Stack(fit: StackFit.expand, children: [
                        product.imageUrl.isEmpty
                            ? const ColoredBox(
                                color: RivoTheme.ice,
                                child: Icon(Icons.image_outlined,
                                    size: 42, color: RivoTheme.blue))
                            : CachedNetworkImage(
                                imageUrl: product.imageUrl,
                                fit: BoxFit.cover,
                                placeholder: (_, __) =>
                                    const ColoredBox(color: RivoTheme.ice),
                                errorWidget: (_, __, ___) => const ColoredBox(
                                    color: RivoTheme.ice,
                                    child: Icon(Icons.broken_image_outlined))),
                        Positioned(
                            right: 7,
                            top: 7,
                            child: CircleAvatar(
                                backgroundColor: Colors.white,
                                radius: 17,
                                child: IconButton(
                                    padding: EdgeInsets.zero,
                                    iconSize: 18,
                                    icon: Icon(
                                        state.wishlist.contains(product.id)
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color:
                                            state.wishlist.contains(product.id)
                                                ? Colors.red
                                                : RivoTheme.navy),
                                    onPressed: () async {
                                      try {
                                        await state.toggleWishlist(product);
                                      } catch (_) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(const SnackBar(
                                                  content: Text(
                                                      'Wishlist update failed.')));
                                        }
                                      }
                                    })))
                      ])),
                      Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(product.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                const SizedBox(height: 5),
                                Row(children: [
                                  Expanded(
                                      child: Text(
                                          'Rs. ${product.price.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                              color: RivoTheme.navy,
                                              fontWeight: FontWeight.w800))),
                                  Text(
                                      product.stock > 0
                                          ? 'In stock'
                                          : 'Out of stock',
                                      style: TextStyle(
                                          fontSize: 10,
                                          color: product.stock > 0
                                              ? Colors.green
                                              : Colors.red))
                                ]),
                              ]))
                    ])),
          ));
}
