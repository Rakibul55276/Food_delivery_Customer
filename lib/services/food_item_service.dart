import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/food_item_model.dart';
import '../screens/utils/storage_helper.dart' show StorageHelper;

class FoodItemService {
  static Future<List<FoodItem>> getFoodItems() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/food-items'),
      headers: {
        'Accept': 'application/json',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return (data['food_items'] as List)
          .map((e) => FoodItem.fromJson(e))
          .toList();
    }

    throw Exception(data['message'] ?? 'Failed to load food items');
  }

  static Future<List<FoodItem>> getFoodItemsByRestaurant(int restaurantId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/food-items?restaurant_id=$restaurantId'),
      headers: {
        'Accept': 'application/json',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return (data['food_items'] as List)
          .map((e) => FoodItem.fromJson(e))
          .toList();
    }

    throw Exception(data['message'] ?? 'Failed to load restaurant food items');
  }

  static Future<void> addToCart({
    required int foodItemId,
    required int quantity,
  }) async {
    final token = await StorageHelper.getToken();

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/cart'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'food_item_id': foodItemId,
        'quantity': quantity,
      }),
    );

    final data = response.body.isNotEmpty ? jsonDecode(response.body) : {};

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception(data['message'] ?? 'Failed to add item to cart');
    }
  }
}