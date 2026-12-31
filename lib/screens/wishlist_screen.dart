import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../services/store_state.dart';
import '../widgets/product_card.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: Consumer<StoreState>(
        builder: (_, state, __) {
          final items = state.products
              .where((product) => state.wishlist.contains(product.id))
              .toList();
          if (items.isEmpty) {
            return const Center(child: Text('Your wishlist is empty.'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: .72,
            ),
            itemBuilder: (_, index) => ProductCard(product: items[index]),
          );
        },
      ),
    );
  }
}
