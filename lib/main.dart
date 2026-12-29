import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  runApp(
    // ProviderScope stores state for all Riverpod providers across the app
    ProviderScope(retry: (_, _) => null, child: const StockFlowApp()),
  );
}
