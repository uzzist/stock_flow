import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/products/presentation/pages/product_details_page.dart';
import '../../features/products/presentation/pages/product_form_page.dart';
import '../../features/products/presentation/pages/products_page.dart';
import 'app_routes.dart';
import 'main_shell_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

int? _idFrom(GoRouterState state) =>
    int.tryParse(state.pathParameters['id'] ?? '');

final routerProvider = Provider<GoRouter>((ref) {
  // Watch the auth state so the router re-evaluates redirects on state change
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.dashboard,
    debugLogDiagnostics: true,
    redirect: (BuildContext context, GoRouterState state) {
      final isAuthenticated = authState.value != null;
      final isLoggingIn = state.matchedLocation == AppRoutes.login;

      // Unauthenticated users are redirected to login
      if (!isAuthenticated && !isLoggingIn) {
        return AppRoutes.login;
      }

      // Authenticated users are redirected away from login directly to dashboard
      if (isAuthenticated && isLoggingIn) {
        return AppRoutes.dashboard;
      }

      return null; // No redirection necessary
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) => const LoginPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                name: AppRoutes.dashboardName,
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.products,
                name: AppRoutes.productsName,
                builder: (context, state) => const ProductsPage(),
                routes: [
                  GoRoute(
                    path: AppRoutes.productCreate,
                    name: AppRoutes.productCreateName,
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const ProductCreatePage(),
                  ),
                  GoRoute(
                    path: AppRoutes.productDetails,
                    name: AppRoutes.productDetailsName,
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) =>
                        ProductDetailsPage(productId: _idFrom(state)),
                    routes: [
                      GoRoute(
                        path: AppRoutes.productEdit,
                        name: AppRoutes.productEditName,
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) =>
                            ProductEditPage(productId: _idFrom(state)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.inventory,
                name: AppRoutes.inventoryName,
                builder: (context, state) => const DashboardPlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: AppRoutes.profileName,
                builder: (context, state) => const ProfilePlaceholderScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

// Interactive Authentication Placeholder Screens
class DashboardPlaceholderScreen extends ConsumerWidget {
  const DashboardPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Warehouse Dashboard')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Welcome back, ${user?.name ?? "User"}!'),
            const SizedBox(height: 8),
            Text('Email: ${user?.email ?? "N/A"}'),
          ],
        ),
      ),
    );
  }
}

class ProfilePlaceholderScreen extends ConsumerWidget {
  const ProfilePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Profile')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => ref.read(authNotifierProvider.notifier).logout(),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          child: const Text('Logout'),
        ),
      ),
    );
  }
}
