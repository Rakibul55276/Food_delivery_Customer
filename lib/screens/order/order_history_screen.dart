import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:food_delivery/screens/order/order_details_screen.dart';
import 'package:food_delivery/screens/utils/storage_helper.dart';
import 'package:food_delivery/screens/widgets/app_bottom_nav.dart';
import 'package:food_delivery/screens/widgets/app_header.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';


class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  late Future<List<dynamic>> ordersFuture;

  @override
  void initState() {
    super.initState();
    ordersFuture = getOrders();
  }

  Future<List<dynamic>> getOrders() async {
    final token = await StorageHelper.getToken();

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/orders'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data['orders'];
    }

    throw Exception('Failed to load orders');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F4FA),
      appBar: const AppHeader(
        title: 'My Orders',
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: FutureBuilder<List<dynamic>>(
        future: ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) {
            return const Center(child: Text('No orders found'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(order['order_no'] ?? 'Order'),
                  subtitle: Text(
                    'Status: ${order['order_status']}\nPayment: ${order['payment_status']}',
                  ),
                  trailing: Text(
                    'SAR ${order['total_amount']}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderDetailsScreen(order: order),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}