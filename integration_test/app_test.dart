import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stock_flow/core/widgets/number_field.dart';
import 'package:stock_flow/features/auth/presentation/pages/login_page.dart';
import 'package:stock_flow/features/dashboard/presentation/widgets/stock_health_card.dart';
import 'package:stock_flow/features/products/presentation/widgets/product_tile.dart';
import 'package:stock_flow/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('main warehouse flow', (tester) async {
    Future<void> settle([int milliseconds = 1200]) async {
      final end = DateTime.now().add(Duration(milliseconds: milliseconds));
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> waitFor(Finder finder) async {
      final end = DateTime.now().add(const Duration(seconds: 30));
      while (finder.evaluate().isEmpty) {
        if (DateTime.now().isAfter(end)) fail('Timed out waiting for $finder');
        await tester.pump(const Duration(milliseconds: 100));
      }
      await settle();
    }

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await settle(300);
      await tester.tap(finder);
      await settle();
    }

    Future<void> capture(String name) async {
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(2500);
      await binding.takeScreenshot(name);
    }

    Finder tab(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );
    Finder field(String label) => find.widgetWithText(TextFormField, label);

    app.main();
    await settle(3000);
    await binding.convertFlutterSurfaceToImage();
    await settle();

    if (find.byType(LoginPage).evaluate().isEmpty) {
      await tap(tab('Profile'));
      await tap(find.text('Sign out'));
      await waitFor(find.byType(LoginPage));
    }
    await capture('login');

    await tap(find.text('Sign in'));
    await waitFor(find.byType(StockHealthCard));
    await waitFor(find.byType(ProductTile));
    await capture('dashboard');

    await tap(tab('Products'));
    await waitFor(find.byType(ProductTile));
    await capture('products');

    await tester.enterText(find.byType(TextField), 'mascara');
    await settle();
    final mascara = find.byType(ProductTile);
    expect(mascara, findsOneWidget);
    await tap(mascara);
    await waitFor(find.text('Product details'));

    await tap(find.widgetWithText(FilledButton, 'Receive'));
    await waitFor(find.text('Save movement'));
    await tester.enterText(field('Quantity'), '24');
    await tester.enterText(field('Note (optional)'), 'Supplier delivery');
    await capture('record_movement');
    await tap(find.text('Save movement'));
    await waitFor(find.text('Stock history'));
    expect(find.text('+24'), findsWidgets);
    await capture('product_details');

    await tester.pageBack();
    await settle();
    await tap(find.byTooltip('Clear search'));
    await tap(find.text('Add product'));
    final sku = 'WRAP-${DateTime.now().millisecondsSinceEpoch % 10000}';
    await tester.enterText(field('Name'), 'Pallet wrap roll');
    await tester.enterText(field('SKU'), sku);
    await tester.enterText(field('Price'), '12.50');
    await tester.enterText(
      find.widgetWithText(NumberField, 'Opening stock'),
      '40',
    );
    await capture('add_product');
    await tap(find.text('Save product'));
    await tester.enterText(find.byType(TextField), sku);
    await settle();
    await tap(find.byType(ProductTile));
    await tap(find.byTooltip('Delete product'));
    await tap(find.text('Delete'));
    await waitFor(find.text('No matching products'));

    await tap(tab('Inventory'));
    await tap(find.text('Record movement'));
    await tester.enterText(
      find.descendant(
        of: find.byType(DropdownMenuFormField<int>),
        matching: find.byType(TextField),
      ),
      'American Football',
    );
    await settle();
    await tester.tap(
      find.widgetWithText(MenuItemButton, 'American Football').hitTestable(),
    );
    await settle();
    await tap(find.text('Issue'));
    await tester.enterText(field('Quantity'), '1');
    await tap(find.text('Save movement'));
    await waitFor(find.text('-1'));
    await capture('inventory');

    await tap(tab('Profile'));
    await waitFor(find.text('Everything is synced'));
    await capture('profile');

    binding.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(binding.platformDispatcher.clearPlatformBrightnessTestValue);
    await tap(tab('Dashboard'));
    await capture('dashboard_dark');
    await tap(tab('Products'));
    await tap(find.text('Clear filters'));
    await capture('products_dark');
  });
}
