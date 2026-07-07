import 'package:flutter/material.dart';
import 'package:food_delivery/config/api_config.dart';
import 'package:food_delivery/screens/widgets/app_bottom_nav.dart';
import 'package:food_delivery/screens/widgets/app_header.dart';

import '../../models/food_item_model.dart';
import '../../services/food_item_service.dart';

class FoodItemScreen extends StatefulWidget {
  final int restaurantId;
  final String restaurantName;

  const FoodItemScreen({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
  });

  @override
  State<FoodItemScreen> createState() => _FoodItemScreenState();
}

class _FoodItemScreenState extends State<FoodItemScreen> {
  late Future<List<FoodItem>> foods;

  int? selectedCategoryId;

  @override
  void initState() {
    super.initState();
    foods = FoodItemService.getFoodItemsByRestaurant(widget.restaurantId);
  }

  Future<void> addToCart(FoodItem food) async {
    try {
      await FoodItemService.addToCart(
        foodItemId: food.id,
        quantity: 1,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${food.name} added to cart'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  Widget categoryTabs(List<FoodItem> restaurantFoods) {
    final Map<int, String> categories = {};

    for (final food in restaurantFoods) {
      if (food.categoryId != null) {
        categories[food.categoryId!] = food.categoryName ?? 'Category';
      }
    }

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          categoryButton(
            title: 'All',
            isSelected: selectedCategoryId == null,
            onTap: () {
              setState(() {
                selectedCategoryId = null;
              });
            },
          ),

          ...categories.entries.map((category) {
            return categoryButton(
              title: category.value,
              isSelected: selectedCategoryId == category.key,
              onTap: () {
                setState(() {
                  selectedCategoryId = category.key;
                });
              },
            );
          }),
        ],
      ),
    );
  }

  Widget categoryButton({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepPurple : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? Colors.deepPurple : Colors.grey.shade300,
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget foodImage(FoodItem food) {
    final imageUrl = ApiConfig.imageUrl(food.image);

    if (imageUrl.isEmpty) {
      return foodPlaceholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        imageUrl,
        width: 82,
        height: 82,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return foodPlaceholder();
        },
      ),
    );
  }

  Widget foodPlaceholder() {
    return Container(
      width: 82,
      height: 82,
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(
        Icons.fastfood,
        color: Colors.deepPurple,
        size: 36,
      ),
    );
  }

  Widget foodCard(FoodItem food) {
    final price = food.discountPrice ?? food.price;
    final hasDiscount = food.discountPrice != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            foodImage(food),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    food.description ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Text(
                        'SAR $price',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                          fontSize: 15,
                        ),
                      ),

                      if (hasDiscount) ...[
                        const SizedBox(width: 8),
                        Text(
                          'SAR ${food.price}',
                          style: const TextStyle(
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            ElevatedButton(
              onPressed: () => addToCart(food),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F4FA),
      appBar: AppHeader(
        title: widget.restaurantName,
      ),
      bottomNavigationBar: const AppBottomNav(
        currentIndex: 1,
      ),
      body: FutureBuilder<List<FoodItem>>(
        future: foods,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          final allFoods = snapshot.data ?? [];

          final restaurantFoods = allFoods
              .where((food) => food.restaurantId == widget.restaurantId)
              .toList();

          if (restaurantFoods.isEmpty) {
            return const Center(
              child: Text('No food items found'),
            );
          }

          final filteredFoods = selectedCategoryId == null
              ? restaurantFoods
              : restaurantFoods
              .where((food) => food.categoryId == selectedCategoryId)
              .toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: categoryTabs(restaurantFoods),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredFoods.length,
                  itemBuilder: (context, index) {
                    final food = filteredFoods[index];
                    return foodCard(food);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}