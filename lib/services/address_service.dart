import 'dart:convert';
import 'package:food_delivery/screens/utils/storage_helper.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/address_model.dart';

class AddressService {
  static Future<List<AddressModel>> getAddresses() async {
    final token = await StorageHelper.getToken();

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/addresses'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return (data['addresses'] as List)
          .map((e) => AddressModel.fromJson(e))
          .toList();
    }

    throw Exception('Failed to load addresses: ${response.body}');
  }

  static Future<void> addAddress({
    required String title,
    required String address,
    String? latitude,
    String? longitude,
    bool isDefault = false,
  }) async {
    final token = await StorageHelper.getToken();

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/addresses'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'title': title,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'is_default': isDefault ? 1 : 0,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to add address: ${response.body}');
    }
  }

  static Future<void> deleteAddress(int id) async {
    final token = await StorageHelper.getToken();

    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/addresses/$id'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete address: ${response.body}');
    }
  }
}