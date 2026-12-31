import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../services/supabase_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late Future<List<Map<String, dynamic>>> _orders;
  late Future<List<Map<String, dynamic>>> _products;
  String? _updatingOrderId;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _tabs.addListener(_handleTabChange);
    _orders = _loadOrders();
    _products = _loadProducts();
  }

  void _handleTabChange() {
    if (mounted && !_tabs.indexIsChanging) {
      setState(() {});
    }
  }

  Future<List<Map<String, dynamic>>> _loadOrders() {
    return SupabaseService.instance.client
        .from('orders')
        .select('*, order_items(*)')
        .order('created_at', ascending: false);
  }

  Future<List<Map<String, dynamic>>> _loadProducts() {
    return SupabaseService.instance.client
        .from('products')
        .select()
        .order('created_at', ascending: false);
  }

  Future<void> _refreshOrders() async {
    try {
      final latestOrders = await _loadOrders();
      if (!mounted) {
        return;
      }
      setState(() {
        _orders = Future<List<Map<String, dynamic>>>.value(latestOrders);
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not refresh orders: $e')),
      );
    }
  }

  Future<void> _refreshProducts() async {
    try {
      final latestProducts = await _loadProducts();
      if (!mounted) {
        return;
      }
      setState(() {
        _products = Future<List<Map<String, dynamic>>>.value(latestProducts);
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not refresh products: $e')),
      );
    }
  }

  Future<void> _updateOrderStatus(
    String orderId,
    String status,
  ) async {
    setState(() {
      _updatingOrderId = orderId;
    });

    try {
      await SupabaseService.instance.updateOrderStatus(orderId, status);
      final latestOrders = await _loadOrders();
      if (!mounted) {
        return;
      }
      setState(() {
        _orders = Future.value(latestOrders);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order status updated to $status.')),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update order status: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _updatingOrderId = null;
        });
      }
    }
  }

  @override
  void dispose() {
    _tabs.removeListener(_handleTabChange);
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _productDialog([Map<String, dynamic>? existing]) async {
    final name = TextEditingController(text: existing?['name'] ?? '');
    final description =
        TextEditingController(text: existing?['description'] ?? '');
    final price =
        TextEditingController(text: existing?['price']?.toString() ?? '');
    final image = TextEditingController(text: existing?['image_url'] ?? '');
    final category =
        TextEditingController(text: existing?['category'] ?? 'General');
    final stock =
        TextEditingController(text: existing?['stock']?.toString() ?? '0');
    final form = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(existing == null ? 'Add product' : 'Edit product'),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: name,
                    decoration:
                        const InputDecoration(labelText: 'Product name'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: description,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: price,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price (PKR)'),
                    validator: (value) {
                      if (double.tryParse(value ?? '') == null) {
                        return 'Enter a valid price';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: image,
                    decoration: const InputDecoration(labelText: 'Image URL'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: stock,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Stock quantity'),
                    validator: (value) {
                      if (int.tryParse(value ?? '') == null) {
                        return 'Enter a whole number';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) {
      try {
        final product = Product(
          id: existing?['id']?.toString() ?? '',
          name: name.text.trim(),
          description: description.text.trim(),
          price: double.parse(price.text),
          imageUrl: image.text.trim(),
          category:
              category.text.trim().isEmpty ? 'General' : category.text.trim(),
          stock: int.parse(stock.text),
          isActive: true,
        );
        await SupabaseService.instance.saveProduct(
          product,
          id: existing?['id']?.toString(),
        );
        await _refreshProducts();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Product saved.')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not save product: $e')),
          );
        }
      }
    }

    name.dispose();
    description.dispose();
    price.dispose();
    image.dispose();
    category.dispose();
    stock.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RIVO admin'),
        actions: [
          if (_tabs.index == 1)
            IconButton(
              tooltip: 'Refresh orders',
              onPressed: _refreshOrders,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabs,
            tabs: const [
              Tab(text: 'Products'),
              Tab(text: 'Orders'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                FutureBuilder(
                  future: _products,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Could not load products: ${snapshot.error}',
                              textAlign: TextAlign.center,
                            ),
                            TextButton(
                              onPressed: _refreshProducts,
                              child: const Text('Try again'),
                            ),
                          ],
                        ),
                      );
                    }
                    final rows = snapshot.data as List;
                    return Column(
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: FilledButton.icon(
                              onPressed: () => _productDialog(),
                              icon: const Icon(Icons.add),
                              label: const Text('Add product'),
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: rows.length,
                            itemBuilder: (context, index) {
                              final product = rows[index];
                              return ListTile(
                                title: Text(product['name']),
                                subtitle: Text(
                                  'Rs. ${product['price']} · Stock ${product['stock']}',
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => _productDialog(product),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _orders,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Could not load orders: ${snapshot.error}',
                              textAlign: TextAlign.center,
                            ),
                            TextButton(
                              onPressed: _refreshOrders,
                              child: const Text('Try again'),
                            ),
                          ],
                        ),
                      );
                    }
                    final rows = snapshot.data!;
                    if (rows.isEmpty) {
                      return const Center(child: Text('No orders yet.'));
                    }
                    return ListView.builder(
                      itemCount: rows.length,
                      itemBuilder: (context, index) {
                        final order = rows[index];
                        return Card(
                          child: ListTile(
                            title: Text(
                              'Order #${order['id'].toString().substring(0, 8)}',
                            ),
                            subtitle: Text(
                              'Rs. ${order['total']} · ${order['phone']}',
                            ),
                            trailing: DropdownButton<String>(
                              value: order['status'] as String,
                              onChanged:
                                  _updatingOrderId == order['id'].toString()
                                      ? null
                                      : (value) {
                                          if (value == null) {
                                            return;
                                          }
                                          _updateOrderStatus(
                                            order['id'].toString(),
                                            value,
                                          );
                                        },
                              items: const [
                                'pending',
                                'confirmed',
                                'processing',
                                'shipped',
                                'delivered',
                                'cancelled',
                              ]
                                  .map(
                                    (status) => DropdownMenuItem(
                                      value: status,
                                      child: Text(status),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
