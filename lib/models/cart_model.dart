class CartItem {
  final int id;
  final int foodItemId;
  final int quantity;
  final double price;
  final String foodName;
  final String foodDescription;

  CartItem({
    required this.id,
    required this.foodItemId,
    required this.quantity,
    required this.price,
    required this.foodName,
    required this.foodDescription,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'],
      foodItemId: json['food_item_id'],
      quantity: json['quantity'],
      price: double.parse(json['price'].toString()),
      foodName: json['food_item']['name'] ?? '',
      foodDescription: json['food_item']['description'] ?? '',
    );
  }
}