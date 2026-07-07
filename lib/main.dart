import 'package:flutter/material.dart';
import 'package:food_delivery/screens/splash/splash_screen.dart' show SplashScreen;
import 'screens/auth/login_screen.dart';

void main() {
  runApp(const FoodDeliveryApp());
}

class FoodDeliveryApp extends StatelessWidget {
  const FoodDeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Food Delivery',
      home: const SplashScreen(),
    );
  }
}