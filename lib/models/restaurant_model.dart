class Restaurant {
  final int id;
  final String name;
  final String description;
  final String phone;
  final String address;
  final String logo;

  Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.phone,
    required this.address,
    required this.logo,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      logo: json['logo'] ?? '',
    );
  }
}