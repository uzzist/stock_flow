import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:stock_flow/app/app.dart';
import 'package:stock_flow/app/router/app_router.dart';
import 'package:stock_flow/core/database/stock_movement_type.dart';
import 'package:stock_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:stock_flow/features/auth/domain/user_entity.dart';
import 'package:stock_flow/features/auth/presentation/pages/login_page.dart';
import 'package:stock_flow/features/auth/presentation/providers/auth_provider.dart';
import 'package:stock_flow/features/dashboard/presentation/widgets/stock_health_card.dart';
import 'package:stock_flow/features/inventory/domain/entities/stock_movement.dart';
import 'package:stock_flow/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:stock_flow/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:stock_flow/features/products/domain/entities/category_entity.dart';
import 'package:stock_flow/features/products/domain/entities/product_draft.dart';
import 'package:stock_flow/features/products/domain/entities/product_entity.dart';
import 'package:stock_flow/features/products/domain/entities/product_filter.dart';
import 'package:stock_flow/features/products/domain/product_failure.dart';
import 'package:stock_flow/features/products/domain/repositories/product_repository.dart';
import 'package:stock_flow/features/products/presentation/providers/product_providers.dart';
import 'package:stock_flow/features/suppliers/domain/entities/supplier_entity.dart';
import 'package:stock_flow/features/suppliers/presentation/providers/supplier_providers.dart';

import '../../helpers/fake_camera.dart';
import '../../helpers/fake_sync.dart';

class _SignedInAuth implements AuthRepository {
  static const _user = UserEntity(id: '1', email: 'a@b.co', name: 'Test');

  @override
  Future<UserEntity?> getCurrentUser() async => _user;
  @override
  Future<void> verifySession() async {}
  @override
  Future<UserEntity> login({
    required String username,
    required String password,
  }) async => _user;
  @override
  Future<void> logout() async {}
}

class _FakeProducts implements ProductRepository {
  static const box = ProductEntity(
    id: 1,
    sku: 'BOX-1',
    name: 'Blue box',
    description: 'A box',
    priceMinor: 1999,
    stockQuantity: 3,
    reorderLevel: 10,
    categoryId: 1,
    barcode: '4006381333931',
  );

  ProductFailure? refreshFailure;
  ProductFailure? writeFailure;
  final created = <ProductDraft>[];
  final deleted = <int>[];

  @override
  Stream<List<ProductEntity>> watchProducts(ProductFilter filter) =>
      Stream.value([
        if (box.name.toLowerCase().contains(filter.search.toLowerCase())) box,
      ]);
  @override
  Stream<ProductEntity?> watchProduct(int id) =>
      Stream.value(id == box.id ? box : null);
  @override
  Future<List<ProductEntity>> findByCode(String code) async => [
    if (box.barcode == code) box,
  ];
  @override
  Stream<List<CategoryEntity>> watchCategories() =>
      Stream.value(const [CategoryEntity(id: 1, name: 'Storage')]);
  @override
  Future<void> refresh() async {
    if (refreshFailure case final failure?) throw failure;
  }

  @override
  Future<int> create(ProductDraft draft) async {
    if (writeFailure case final failure?) throw failure;
    created.add(draft);
    return 2;
  }

  @override
  Future<void> update(int id, ProductDraft draft) async {}
  @override
  Future<void> delete(int id) async => deleted.add(id);
}

class _FakeInventory implements InventoryRepository {
  final recorded = <(StockMovementType, int)>[];

  @override
  Stream<List<StockMovement>> watchMovements({
    int? productId,
    StockMovementType? type,
  }) => Stream.value([
    StockMovement(
      id: 1,
      productId: 1,
      productName: 'Blue box',
      type: StockMovementType.receive,
      quantityDelta: 3,
      stockAfter: 3,
      createdAt: DateTime.utc(2026, 1, 1),
    ),
  ]);

  @override
  Future<void> record({
    required int productId,
    required StockMovementType type,
    required int quantityDelta,
    String? note,
  }) async => recorded.add((type, quantityDelta));
}

void main() {
  late _FakeProducts products;
  late _FakeInventory inventory;
  late FakeCamera camera;

  setUp(() {
    products = _FakeProducts();
    inventory = _FakeInventory();
    MobileScannerPlatform.instance = camera = FakeCamera();
  });

  Future<void> pumpAt(WidgetTester tester, String location) async {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        ...fakeSyncOverrides,
        inventoryRepositoryProvider.overrideWithValue(inventory),
        authRepositoryProvider.overrideWithValue(_SignedInAuth()),
        productRepositoryProvider.overrideWithValue(products),
        suppliersProvider.overrideWith(
          (ref) => Stream.value(const <SupplierEntity>[]),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const StockFlowApp(),
      ),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }

  testWidgets('searching can empty the list and be cleared', (tester) async {
    await pumpAt(tester, '/products');
    expect(find.text('Blue box'), findsOneWidget);
    expect(find.text(r'$19.99'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No matching products'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Blue box'), findsOneWidget);
    expect(find.text('zzz'), findsNothing);
  });

  testWidgets('wide windows use a navigation rail', (tester) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpAt(tester, '/dashboard');
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a dashboard card opens the filtered products', (tester) async {
    await pumpAt(tester, '/dashboard');
    expect(find.text('1 product to restock'), findsOneWidget);
    expect(find.text(r'$59.97'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(StockHealthCard),
        matching: find.text('Low stock'),
      ),
    );
    await tester.pumpAndSettle();
    final chip = tester.widget<FilterChip>(
      find.widgetWithText(FilterChip, 'Low stock'),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('a failed refresh still shows cached products', (tester) async {
    products.refreshFailure = const ProductSyncFailure('Offline.');
    await pumpAt(tester, '/products');

    expect(find.text('Showing saved products. Offline.'), findsOneWidget);
    expect(find.text('Blue box'), findsOneWidget);
  });

  testWidgets('deleting from details asks first, then returns', (tester) async {
    await pumpAt(tester, '/products');
    await tester.tap(find.text('Blue box'));
    await tester.pumpAndSettle();
    expect(find.text('Product details'), findsOneWidget);
    expect(find.text('Storage'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete product'));
    await tester.pumpAndSettle();
    expect(products.deleted, isEmpty);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(products.deleted, [1]);
    expect(find.text('Product details'), findsNothing);
  });

  testWidgets('the form validates, shows failures, then saves', (tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    addTearDown(tester.view.resetPhysicalSize);
    await pumpAt(tester, '/products/new');
    final save = find.text('Save product');

    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsNWidgets(2));
    expect(find.text('Enter a price such as 19.99'), findsOneWidget);

    Finder field(String label) => find.widgetWithText(TextFormField, label);
    await tester.enterText(field('Name'), 'Crate');
    await tester.enterText(field('SKU'), 'CR-1');
    await tester.enterText(field('Price'), '4.5');
    await tester.enterText(field('Opening stock'), '12');

    products.writeFailure = const DuplicateSkuFailure('CR-1');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.textContaining('already uses SKU "CR-1"'), findsOneWidget);

    products.writeFailure = null;
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(products.created.single.priceMinor, 450);
    expect(products.created.single.openingStock, 12);
    expect(find.text('Add product'), findsOneWidget);
    expect(save, findsNothing);
  });

  testWidgets('pages open after visiting both tabs with a button', (
    tester,
  ) async {
    await pumpAt(tester, '/products');
    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Record movement'));
    await tester.pumpAndSettle();
    expect(find.text('Save movement'), findsOneWidget);
  });

  testWidgets('inventory lists stock movements', (tester) async {
    await pumpAt(tester, '/inventory');
    expect(find.text('Blue box'), findsOneWidget);
    expect(find.text('+3'), findsOneWidget);
  });

  testWidgets('stock movements are validated and recorded', (tester) async {
    await pumpAt(tester, '/inventory/record?productId=1');

    final quantity = find.widgetWithText(TextFormField, 'Quantity');
    await tester.tap(find.text('Issue'));
    await tester.enterText(quantity, '4');
    await tester.tap(find.text('Save movement'));
    await tester.pumpAndSettle();
    expect(find.text('Only 3 on hand'), findsOneWidget);

    await tester.tap(find.text('Adjust'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Counted quantity'),
      '1',
    );
    await tester.tap(find.text('Save movement'));
    await tester.pumpAndSettle();
    expect(inventory.recorded, [(StockMovementType.adjustment, -2)]);
  });

  testWidgets('quick actions open the matching movement', (tester) async {
    await pumpAt(tester, '/products/details/1');
    await tester.tap(find.widgetWithText(FilledButton, 'Issue'));
    await tester.pumpAndSettle();
    expect(find.text('Blue box'), findsWidgets);

    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pump();
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pump();
    await tester.tap(find.byTooltip('Decrease quantity'));
    await tester.pump();
    expect(find.text('3 on hand, 2 after this'), findsOneWidget);

    await tester.tap(find.text('Save movement'));
    await tester.pumpAndSettle();
    expect(inventory.recorded, [(StockMovementType.issue, -1)]);
  });

  for (final location in [
    '/dashboard',
    '/products/details/1',
    '/inventory',
    '/scan',
    '/products/new',
    '/products',
    '/inventory/record?productId=1&type=adjustment',
  ]) {
    testWidgets('$location fits a small phone with large text', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpAt(tester, location);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a stock count steps from the current stock', (tester) async {
    await pumpAt(tester, '/inventory/record?productId=1&type=adjustment');
    await tester.tap(find.byTooltip('Decrease quantity'));
    await tester.pump();
    expect(find.text('3 on hand, 2 after this'), findsOneWidget);
  });

  Future<void> scan(WidgetTester tester, String code) async {
    final button = find.byTooltip('Scan barcode');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Hold the barcode inside the frame'), findsOneWidget);
    camera
      ..scan(code)
      ..scan(code);
    await tester.pumpAndSettle();
    expect(find.text('Hold the barcode inside the frame'), findsNothing);
  }

  testWidgets('scanning a known barcode opens its product', (tester) async {
    await pumpAt(tester, '/products');
    await scan(tester, '4006381333931');
    expect(find.text('Product details'), findsOneWidget);
    expect(find.text('Blue box'), findsOneWidget);
  });

  testWidgets('an unknown barcode can be added as a product', (tester) async {
    await pumpAt(tester, '/products');
    await scan(tester, '12345670');
    expect(find.text('No product has the code 12345670'), findsOneWidget);

    await tester.tap(find.widgetWithText(SnackBarAction, 'Add product'));
    await tester.pumpAndSettle();
    expect(find.text('Save product'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '12345670'), findsOneWidget);
  });

  testWidgets('scanning fills the barcode on the product form', (tester) async {
    await pumpAt(tester, '/products/new');
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Crate');
    await scan(tester, '12345670');
    expect(find.widgetWithText(TextFormField, '12345670'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Crate'), findsOneWidget);
  });

  testWidgets('scanning chooses the product for a movement', (tester) async {
    await pumpAt(tester, '/inventory/record?type=issue');
    await tester.enterText(find.widgetWithText(TextFormField, 'Quantity'), '2');
    await scan(tester, '000');
    expect(find.text('No product has the code 000'), findsOneWidget);

    await scan(tester, '4006381333931');
    expect(find.text('3 on hand, 1 after this'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Blue box'), findsOneWidget);

    await tester.tap(find.text('Save movement'));
    await tester.pumpAndSettle();
    expect(inventory.recorded, [(StockMovementType.issue, -2)]);
  });

  testWidgets('scanning can recover from denied camera access', (tester) async {
    camera.startError = MobileScannerErrorCode.permissionDenied;
    await pumpAt(tester, '/scan');
    expect(find.text('Camera access is off'), findsOneWidget);

    camera.startError = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Camera access is off'), findsNothing);
    expect(find.byTooltip('Turn flashlight on'), findsOneWidget);
  });

  testWidgets('signing out from the profile returns to login', (tester) async {
    await pumpAt(tester, '/profile');
    expect(find.text('Everything is synced'), findsOneWidget);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
  });

  for (final location in ['details/99', 'details/abc/edit']) {
    testWidgets('$location shows not found', (tester) async {
      await pumpAt(tester, '/products/$location');
      expect(find.text('Product not found'), findsOneWidget);
    });
  }
}
