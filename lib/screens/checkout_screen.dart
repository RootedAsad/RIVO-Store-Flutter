import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../services/store_state.dart';
import '../services/supabase_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _place(StoreState state) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await SupabaseService.instance.placeOrder(
        items: state.cartItems
            .map((line) =>
                {'product_id': line.product.id, 'quantity': line.quantity})
            .toList(),
        address: _address.text.trim(),
        phone: _phone.text.trim(),
      );
      state.clearCart();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Your order has been placed. Payment is due on delivery.')),
        );
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order could not be placed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Consumer<StoreState>(
        builder: (_, state, __) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Delivery details',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 18),
                Form(
                  key: _form,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone number',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (v) => v == null || v.trim().length < 7
                            ? 'Enter a valid phone number'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _address,
                        minLines: 3,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'Complete delivery address',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (v) => v == null || v.trim().length < 10
                            ? 'Enter your complete address'
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Payment method',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 10),
                        const Row(
                          children: [
                            Icon(Icons.payments_outlined, color: Colors.green),
                            SizedBox(width: 10),
                            Expanded(child: Text('Cash on Delivery (COD)')),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Pay in cash when your order is delivered.',
                          style: TextStyle(color: Colors.blueGrey),
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Order total'),
                            Text(
                              'Rs. ${state.cartTotal.toStringAsFixed(0)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900, fontSize: 18),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _busy || state.cartItems.isEmpty
                        ? null
                        : () => _place(state),
                    child: _busy
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Place order'),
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
