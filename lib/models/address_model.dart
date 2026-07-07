class AddressModel {
  final int id;
  final String title;
  final String address;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  AddressModel({
    required this.id,
    required this.title,
    required this.address,
    this.latitude,
    this.longitude,
    required this.isDefault,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'],
      title: json['title'] ?? '',
      address: json['address'] ?? '',
      latitude: json['latitude'] == null
          ? null
          : double.parse(json['latitude'].toString()),
      longitude: json['longitude'] == null
          ? null
          : double.parse(json['longitude'].toString()),
      isDefault: json['is_default'] == true || json['is_default'] == 1,
    );
  }
}