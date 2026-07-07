import 'package:flutter/material.dart';
import 'package:food_delivery/screens/order/checkout_screen.dart';
import 'package:food_delivery/screens/widgets/app_bottom_nav.dart';
import 'package:food_delivery/screens/widgets/app_header.dart';
import '../../models/cart_model.dart';
import '../../services/cart_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late Future<Map<String, dynamic>> cartFuture;

  @override
  void initState() {
    super.initState();
    cartFuture = CartService.getCart();
  }

  void refreshCart() {
    setState(() {
      cartFuture = CartService.getCart();
    });
  }

  Future<void> removeItem(int id) async {
    await CartService.removeCartItem(id);
    refreshCart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F4FA),
      appBar: AppHeader(
        title: 'My Cart',
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      body: FutureBuilder<Map<String, dynamic>>(
        future: cartFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data?['items'] as List<CartItem>? ?? [];
          final total = snapshot.data?['total'] ?? 0.0;

          if (items.isEmpty) {
            return const Center(child: Text('Cart is empty'));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(item.foodName),
                        subtitle: Text(
                          'Qty: ${item.quantity} × SAR ${item.price}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => removeItem(item.id),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'SAR $total',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CheckoutScreen(),
                            ),
                          );
                        },
                        child: const Text('Checkout'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}