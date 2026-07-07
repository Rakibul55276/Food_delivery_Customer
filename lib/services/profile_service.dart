import 'dart:convert';
import 'package:food_delivery/screens/utils/storage_helper.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';


class ProfileService {
  static Future<Map<String, dynamic>> getProfile() async {
    final token = await StorageHelper.getToken();

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/profile'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data['user'];
    }

    throw Exception('Failed to load profile');
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String phone,
  }) async {
    final token = await StorageHelper.getToken();

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/profile'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'name': name,
        'phone': phone,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data['user'];
    }

    throw Exception('Failed to update profile');
  }
}