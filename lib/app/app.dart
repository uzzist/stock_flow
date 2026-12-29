import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/sync/presentation/providers/sync_providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class StockFlowApp extends ConsumerWidget {
  const StockFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps background sync alive for as long as the app is open.
    ref.listen(syncControllerProvider, (_, _) {});
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'StockFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: _systemBars(Theme.of(context).brightness),
        child: child!,
      ),
    );
  }

  static SystemUiOverlayStyle _systemBars(Brightness brightness) {
    final style = brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return style.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      systemNavigationBarIconBrightness: style.statusBarIconBrightness,
    );
  }
}
