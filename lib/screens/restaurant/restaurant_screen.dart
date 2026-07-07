import 'package:flutter/material.dart';

import '../../models/restaurant_model.dart';
import '../../services/restaurant_service.dart';

class RestaurantListScreen extends StatefulWidget {
  const RestaurantListScreen({super.key});

  @override
  State<RestaurantListScreen> createState() =>
      _RestaurantListScreenState();
}

class _RestaurantListScreenState
    extends State<RestaurantListScreen> {

  late Future<List<Restaurant>> restaurants;

  @override
  void initState() {
    super.initState();
    restaurants = RestaurantService.getRestaurants();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Restaurants"),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Restaurant>>(
        future: restaurants,
        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          final data = snapshot.data ?? [];

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {

              final restaurant = data[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.restaurant),
                  ),
                  title: Text(restaurant.name),
                  subtitle: Text(restaurant.address),
                ),
              );
            },
          );
        },
      ),
    );
  }
}