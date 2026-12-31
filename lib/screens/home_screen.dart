import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../services/store_state.dart';
import '../services/supabase_service.dart';
import '../widgets/product_card.dart';
import '../widgets/rivo_logo.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'wishlist_screen.dart';
import 'admin_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();

  String _category = 'All';
  String? _avatarUrl;
  bool _admin = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final state = context.read<StoreState>();

      await state.loadProducts();
      await state.loadUserData();
      await _loadProfileData();
    });
  }

  Future<void> _loadProfileData() async {
    try {
      final service = SupabaseService.instance;

      if (service.user == null) return;

      final data = await service.profile();
      final isAdmin = await service.isAdmin();

      if (!mounted) return;

      setState(() {
        _avatarUrl = data['avatar_url'];
        _admin = isAdmin;
      });
    } catch (e) {
      debugPrint('Profile loading error: $e');
    }
  }

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfileScreen(),
      ),
    );

    if (mounted) {
      await _loadProfileData();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _go(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoreState>(
      builder: (context, state, _) => Scaffold(
        appBar: AppBar(
          title: const RivoLogo(compact: true),
          actions: [
            IconButton(
              tooltip: 'Wishlist',
              onPressed: () => _go(const WishlistScreen()),
              icon: const Icon(Icons.favorite_border),
            ),
            Stack(
              alignment: Alignment.topRight,
              children: [
                IconButton(
                  tooltip: 'Cart',
                  onPressed: () => _go(const CartScreen()),
                  icon: const Icon(Icons.shopping_bag_outlined),
                ),
                if (state.cartCount > 0)
                  Positioned(
                    right: 4,
                    top: 3,
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: RivoTheme.blue,
                      child: Text(
                        '${state.cartCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'profile') {
                  await _openProfile();
                }

                if (v == 'orders') {
                  _go(const OrdersScreen());
                }

                if (v == 'admin') {
                  _go(const AdminScreen());
                }

                if (v == 'logout') {
                  await SupabaseService.instance.client.auth.signOut();

                  if (mounted) {
                    setState(() {
                      _admin = false;
                      _avatarUrl = null;
                    });
                  }
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'profile',
                  child: Text('My profile'),
                ),
                const PopupMenuItem(
                  value: 'orders',
                  child: Text('My orders'),
                ),
                if (_admin)
                  const PopupMenuItem(
                    value: 'admin',
                    child: Text('Admin panel'),
                  ),
                const PopupMenuItem(
                  value: 'logout',
                  child: Text('Sign out'),
                ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: _avatarUrl != null && _avatarUrl!.isNotEmpty
                      ? NetworkImage(_avatarUrl!)
                      : null,
                  child: _avatarUrl == null || _avatarUrl!.isEmpty
                      ? const Icon(
                          Icons.account_circle_outlined,
                          size: 27,
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [RivoTheme.navy, RivoTheme.blue],
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DISCOVER · SHOP · ENJOY',
                        style: TextStyle(
                          color: Colors.white70,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Find what you love.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 29,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Explore the RIVO collection.',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _search,
                  onSubmitted: (_) => state.loadProducts(
                    search: _search.text,
                    category: _category,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search products',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: () => state.loadProducts(
                        search: _search.text,
                        category: _category,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: state.categories.map((c) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(c),
                          selected: _category == c,
                          onSelected: (_) {
                            setState(() => _category = c);

                            state.loadProducts(
                              search: _search.text,
                              category: c,
                            );
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Explore products',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${state.products.length} items',
                      style: const TextStyle(color: Colors.blueGrey),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (state.loading)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (state.error != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.cloud_off_outlined,
                            size: 40,
                          ),
                          const SizedBox(height: 10),
                          const Text('Could not load products.'),
                          TextButton(
                            onPressed: () => state.loadProducts(
                              search: _search.text,
                              category: _category,
                            ),
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (state.products.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Text('No products available yet.'),
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final count = constraints.maxWidth > 900
                          ? 4
                          : constraints.maxWidth > 600
                              ? 3
                              : 2;

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.products.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: count,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: .72,
                        ),
                        itemBuilder: (_, i) => ProductCard(
                          product: state.products[i],
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 28),
                const Center(
                  child: Text(
                    'RIVO  ·  DISCOVER · SHOP · ENJOY',
                    style: TextStyle(
                      color: Colors.blueGrey,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
