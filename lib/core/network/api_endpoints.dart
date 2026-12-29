abstract class ApiEndpoints {
  // Replace with your real backend server URL or local dev server
  static const String baseUrl = 'https://dummyjson.com';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);

  // Auth Routes
  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String refresh = '/auth/refresh';
  static const int accessTokenMinutes = 60;

  // Products Routes
  static const String products = '/products';
  static const String addProduct = '/products/add';
  static const String productCategories = '/products/categories';
}
