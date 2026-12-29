import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  runApp(
    // ProviderScope stores state for all Riverpod providers across the app
    ProviderScope(retry: (_, _) => null, child: const StockFlowApp()),
  );
}
