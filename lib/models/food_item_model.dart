class FoodItem {
  final int id;
  final int restaurantId;
  final int categoryId;
  final String categoryName;
  final String name;
  final String description;
  final double price;
  final double? discountPrice;
  final String? image;

  FoodItem({
    required this.id,
    required this.restaurantId,
    required this.categoryId,
    required this.categoryName,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    this.image,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'],
      restaurantId: json['restaurant_id'],
      categoryId: json['category_id'],
      categoryName: json['category']?['name'] ?? json['category_name'] ?? 'Category',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: double.parse(json['price'].toString()),
      discountPrice: json['discount_price'] != null
          ? double.parse(json['discount_price'].toString())
          : null,
      image: json['image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurant_id': restaurantId,
      'category_id': categoryId,
      'category_name': categoryName,
      'name': name,
      'description': description,
      'price': price,
      'discount_price': discountPrice,
      'image': image,
    };
  }
}