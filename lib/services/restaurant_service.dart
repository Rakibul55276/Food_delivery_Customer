import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/restaurant_model.dart';
import '../screens/utils/storage_helper.dart';

class RestaurantService {
  static Future<List<Restaurant>> getRestaurants() async {
    final token = await StorageHelper.getToken();

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/restaurants'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return (data['restaurants'] as List)
          .map((e) => Restaurant.fromJson(e))
          .toList();
    }

    throw Exception('Failed to load restaurants');
  }
}