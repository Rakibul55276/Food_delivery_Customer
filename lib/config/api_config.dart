// class ApiConfig {
//   static const String baseUrl = 'http://172.16.10.209:8000/api/customer';
//   static const String serverUrl = 'http://172.16.10.209:8000';
//
//   static String imageUrl(String? path) {
//     if (path == null || path.isEmpty) return '';
//     if (path.startsWith('http')) return path;
//     return '$serverUrl/storage/$path';
//   }
// }
class ApiConfig {
  static const String baseUrl =
      'https://food-delivery-api-1-k78g.onrender.com/api/customer';

  static const String rootUrl =
      'https://food-delivery-api-1-k78g.onrender.com';

  static String imageUrl(String? path) {
    if (path == null || path.isEmpty) return '';

    if (path.startsWith('http')) {
      return path;
    }

    path = path.replaceFirst('public/', '');
    path = path.replaceFirst('storage/', '');

    return '$rootUrl/storage/$path';
  }
}