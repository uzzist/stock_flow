abstract class AppRoutes {
  // Auth
  static const String splash = '/splash';
  static const String login = '/login';
  static const String loginName = 'login';

  // Shell Tabs
  static const String dashboard = '/dashboard';
  static const String dashboardName = 'dashboard';

  static const String products = '/products';
  static const String productsName = 'products';

  static const String inventory = '/inventory';
  static const String inventoryName = 'inventory';

  static const String profile = '/profile';
  static const String profileName = 'profile';

  static const String scan = '/scan';
  static const String scanName = 'scan';

  static const String recordMovement = 'record';
  static const String recordMovementName = 'recordMovement';

  // Sub-routes (Deep routes that push on top of shell)
  static const String productDetails = 'details/:id';
  static const String productDetailsName = 'productDetails';
  static const String productCreate = 'new';
  static const String productCreateName = 'productCreate';
  static const String productEdit = 'edit';
  static const String productEditName = 'productEdit';
}
