import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stock_flow/app/app.dart';
import 'package:stock_flow/core/network/api_exception.dart';
import 'package:stock_flow/core/network/network_providers.dart';
import 'package:stock_flow/core/storage/session_storage.dart';
import 'package:stock_flow/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:stock_flow/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:stock_flow/features/auth/domain/auth_failure.dart';
import 'package:stock_flow/features/auth/presentation/pages/login_page.dart';
import 'package:stock_flow/features/auth/presentation/providers/auth_provider.dart';

import '../../helpers/fake_session_storage.dart';
import '../../helpers/fake_sync.dart';

class _FakeRemote implements AuthRemoteDatasource {
  ApiException? error;

  static const _user = UserModel(
    id: 1,
    username: 'emilys',
    email: 'emily@example.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    token: 'access',
    refreshToken: 'refresh',
  );

  @override
  Future<UserModel> login(String username, String password) async =>
      error == null ? _user : throw error!;

  @override
  Future<UserModel> getCurrentUser() async =>
      error == null ? _user : throw error!;
}

void main() {
  late FakeSessionStorage storage;
  late _FakeRemote remote;

  setUp(() {
    storage = FakeSessionStorage();
    remote = _FakeRemote();
  });

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        ...fakeSyncOverrides,
        sessionStorageProvider.overrideWithValue(storage),
        authRemoteDatasourceProvider.overrideWithValue(remote),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('a saved session is restored without a connection', () async {
    final repository = AuthRepositoryImpl(remote, storage);
    await repository.login(username: 'emilys', password: 'secret');
    remote.error = const ApiException(message: 'offline');

    final user = await createContainer().read(authNotifierProvider.future);
    expect(user?.name, 'Emily Johnson');
  });

  test('login failures are told apart and save nothing', () async {
    final repository = AuthRepositoryImpl(remote, storage);
    Future<void> login() => repository.login(username: 'a', password: 'b');

    remote.error = const ApiException(message: 'bad', statusCode: 400);
    await expectLater(login(), throwsA(isA<InvalidCredentialsFailure>()));
    remote.error = const ApiException(message: 'offline');
    await expectLater(login(), throwsA(isA<NetworkFailure>()));
    expect(storage.tokens, null);
  });

  test('logout clears the stored session', () async {
    final container = createContainer();
    final notifier = container.read(authNotifierProvider.notifier);
    await container.read(authNotifierProvider.future);
    await notifier.login('emilys', 'secret');
    expect(storage.tokens?.refresh, 'refresh');

    await notifier.logout();
    expect(storage.tokens, null);
    expect(container.read(authNotifierProvider).value, null);
  });

  testWidgets('an expired session returns to login with a reason', (
    tester,
  ) async {
    final container = createContainer();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const StockFlowApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    container.read(sessionExpiredProvider).add(null);
    await tester.pumpAndSettle();
    expect(find.textContaining('session has expired'), findsOneWidget);
  });

  testWidgets('a failed login keeps what the user typed', (tester) async {
    remote.error = const ApiException(message: 'bad', statusCode: 400);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: createContainer(),
        child: const StockFlowApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Username'), 'x');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Invalid username or password'), findsOneWidget);
    expect(find.text('x'), findsOneWidget);
  });
}
