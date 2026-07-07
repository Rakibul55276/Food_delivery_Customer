import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:food_delivery/screens/utils/storage_helper.dart';
import 'package:food_delivery/screens/widgets/app_bottom_nav.dart';
import 'package:food_delivery/screens/widgets/app_header.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../models/address_model.dart';
import '../../services/address_service.dart';


class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool isLoading = false;
  AddressModel? selectedAddress;
  late Future<List<AddressModel>> addressFuture;

  @override
  void initState() {
    super.initState();
    addressFuture = AddressService.getAddresses();
  }

  Future<void> placeOrder() async {
    if (selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select delivery address')),
      );
      return;
    }

    setState(() => isLoading = true);

    final token = await StorageHelper.getToken();

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/orders'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'delivery_address': selectedAddress!.address,
        'payment_method': 'cash',
        'latitude': selectedAddress!.latitude,
        'longitude': selectedAddress!.longitude,
      }),
    );

    setState(() => isLoading = false);

    if (!mounted) return;

    if (response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order placed successfully')),
      );

      Navigator.pop(context);
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response.body)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F4FA),
      appBar: AppHeader(
        title: 'Checkout',

      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: FutureBuilder<List<AddressModel>>(
        future: addressFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final addresses = snapshot.data ?? [];

          if (addresses.isEmpty) {
            return const Center(
              child: Text('Please add an address from Profile > My Addresses'),
            );
          }

          selectedAddress ??= addresses.firstWhere(
                (a) => a.isDefault,
            orElse: () => addresses.first,
          );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Select Delivery Address',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<AddressModel>(
                value: selectedAddress,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Address',
                ),
                items: addresses.map((address) {
                  return DropdownMenuItem(
                    value: address,
                    child: Text('${address.title} '),//- ${address.address}
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedAddress = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              const Card(
                child: ListTile(
                  leading: Icon(Icons.payments),
                  title: Text('Payment Method'),
                  subtitle: Text('Cash on Delivery'),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : placeOrder,
                  child: Text(isLoading ? 'Placing...' : 'Place Order'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}