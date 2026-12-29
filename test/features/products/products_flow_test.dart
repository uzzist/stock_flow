import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_flow/app/app.dart';
import 'package:stock_flow/app/router/app_router.dart';
import 'package:stock_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:stock_flow/features/auth/domain/user_entity.dart';
import 'package:stock_flow/features/auth/presentation/providers/auth_provider.dart';
import 'package:stock_flow/features/dashboard/presentation/widgets/kpi_card.dart';
import 'package:stock_flow/features/products/domain/entities/category_entity.dart';
import 'package:stock_flow/features/products/domain/entities/product_draft.dart';
import 'package:stock_flow/features/products/domain/entities/product_entity.dart';
import 'package:stock_flow/features/products/domain/entities/product_filter.dart';
import 'package:stock_flow/features/products/domain/product_failure.dart';
import 'package:stock_flow/features/products/domain/repositories/product_repository.dart';
import 'package:stock_flow/features/products/presentation/providers/product_providers.dart';
import 'package:stock_flow/features/suppliers/domain/entities/supplier_entity.dart';
import 'package:stock_flow/features/suppliers/presentation/providers/supplier_providers.dart';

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

void main() {
  late _FakeProducts products;

  setUp(() => products = _FakeProducts());

  Future<void> pumpAt(WidgetTester tester, String location) async {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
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

  testWidgets('a dashboard card opens the filtered products', (tester) async {
    await pumpAt(tester, '/dashboard');
    expect(find.text('Welcome back, Test'), findsOneWidget);
    expect(find.text(r'$59.97'), findsOneWidget);

    await tester.tap(find.widgetWithText(KpiCard, 'Low stock'));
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

  for (final location in ['details/99', 'details/abc/edit']) {
    testWidgets('$location shows not found', (tester) async {
      await pumpAt(tester, '/products/$location');
      expect(find.text('Product not found'), findsOneWidget);
    });
  }
}
