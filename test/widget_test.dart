import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_flow/app/app.dart';
import 'package:stock_flow/features/auth/presentation/pages/login_page.dart';

void main() {
  testWidgets('signed-out users land on the login page', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: StockFlowApp()));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });
}
