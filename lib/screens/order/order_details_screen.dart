import 'package:flutter/material.dart';
import 'package:food_delivery/config/api_config.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:food_delivery/screens/widgets/app_bottom_nav.dart';
import 'package:food_delivery/screens/widgets/app_header.dart';

class OrderDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> order;

  const OrderDetailsScreen({
    super.key,
    required this.order,
  });

  Future<void> openMap(BuildContext context) async {
    final lat = order['latitude'];
    final lng = order['longitude'];

    if (lat == null || lng == null || lat.toString().isEmpty || lng.toString().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('GPS location not available')),
      );
      return;
    }

    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );

    await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );
  }

  Widget deliveryLocationCard(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => openMap(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.deepPurple.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.location_on,
                  color: Colors.deepPurple,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Delivery Location',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order['delivery_address'] ?? 'No address',
                      style: const TextStyle(color: Colors.black87),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap to verify on Google Maps',
                      style: TextStyle(
                        color: Colors.deepPurple.shade400,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.map_outlined,
                color: Colors.deepPurple,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget orderSummaryCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        title: Text(
          order['order_no'] ?? 'Order',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Status: ${order['order_status']}\nPayment: ${order['payment_status']}',
        ),
      ),
    );
  }

  Widget itemCard(dynamic item) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [

            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: item['food_item']?['image'] != null
                  ? Image.network(
                ApiConfig.imageUrl(
                  item['food_item']['image'],
                ),
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return Container(
                    width: 70,
                    height: 70,
                    color: Colors.deepPurple.shade100,
                    child: const Icon(
                      Icons.fastfood,
                      color: Colors.deepPurple,
                    ),
                  );
                },
              )
                  : Container(
                width: 70,
                height: 70,
                color: Colors.deepPurple.shade100,
                child: const Icon(
                  Icons.fastfood,
                  color: Colors.deepPurple,
                ),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['food_item']?['name'] ?? 'Unknown Food',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'Qty: ${item['quantity']} × SAR ${item['price']}',
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            Text(
              'SAR ${item['total']}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget amountCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          ListTile(
            title: const Text('Subtotal'),
            trailing: Text('SAR ${order['subtotal']}'),
          ),
          ListTile(
            title: const Text('Delivery Fee'),
            trailing: Text('SAR ${order['delivery_fee']}'),
          ),
          ListTile(
            title: const Text('Discount'),
            trailing: Text(
              '- SAR ${order['discount']}',
              style: const TextStyle(color: Colors.red),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text(
              'Total',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: Text(
              'SAR ${order['total_amount']}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = order['items'] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xffF7F4FA),
      appBar: AppHeader(
        title: 'Order Details',
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          orderSummaryCard(),

          const SizedBox(height: 12),

          deliveryLocationCard(context),

          const SizedBox(height: 18),

          const Text(
            'Items',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          ...items.map<Widget>((item) => itemCard(item)).toList(),

          const SizedBox(height: 12),

          amountCard(),
        ],
      ),
    );
  }
}