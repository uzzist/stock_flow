import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';
import 'main_shell_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

abstract class AppRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.dashboard,
    debugLogDiagnostics: true,
    routes: [
      // Auth Route (Outside Bottom Navigation Shell)
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) =>
            const _PlaceholderScreen(title: 'Login Screen'),
      ),

      // Stateful Bottom Navigation Shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          // Branch 1: Dashboard
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                name: AppRoutes.dashboardName,
                builder: (context, state) =>
                    const _PlaceholderScreen(title: 'Dashboard Screen'),
              ),
            ],
          ),

          // Branch 2: Products
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.products,
                name: AppRoutes.productsName,
                builder: (context, state) =>
                    const _PlaceholderScreen(title: 'Products List'),
                routes: [
                  GoRoute(
                    path: AppRoutes.productDetails,
                    name: AppRoutes.productDetailsName,
                    builder: (context, state) {
                      final id = state.pathParameters['id'] ?? 'N/A';
                      return _PlaceholderScreen(
                        title: 'Product Details (ID: $id)',
                      );
                    },
                  ),
                ],
              ),
            ],
          ),

          // Branch 3: Inventory
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.inventory,
                name: AppRoutes.inventoryName,
                builder: (context, state) =>
                    const _PlaceholderScreen(title: 'Inventory Stock'),
              ),
            ],
          ),

          // Branch 4: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: AppRoutes.profileName,
                builder: (context, state) =>
                    const _PlaceholderScreen(title: 'User Profile'),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

// Temporary Verification Screen
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.login),
              child: const Text('Go to Login'),
            ),
          ],
        ),
      ),
    );
  }
}
