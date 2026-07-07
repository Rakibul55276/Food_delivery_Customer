import 'dart:convert';
import 'package:food_delivery/screens/utils/storage_helper.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/cart_model.dart' show CartItem;


class CartService {
  static Future<Map<String, dynamic>> getCart() async {
    final token = await StorageHelper.getToken();

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/cart'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final items = (data['cart_items'] as List)
          .map((e) => CartItem.fromJson(e))
          .toList();

      return {
        'items': items,
        'total': double.parse(data['total'].toString()),
      };
    }

    throw Exception('Failed to load cart');
  }

  static Future<void> removeCartItem(int id) async {
    final token = await StorageHelper.getToken();

    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/cart/$id'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to remove item');
    }
  }
}