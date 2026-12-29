import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';

class ScanButton extends StatelessWidget {
  final ValueChanged<String> onScanned;
  final bool enabled;

  const ScanButton({required this.onScanned, this.enabled = true, super.key});

  static bool get _isSupported =>
      kIsWeb ||
      switch (defaultTargetPlatform) {
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.macOS => true,
        _ => false,
      };

  Future<void> _scan(BuildContext context) async {
    final code = await context.pushNamed<String>(AppRoutes.scanName);
    if (code != null && context.mounted) onScanned(code);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isSupported) return const SizedBox.shrink();
    return IconButton(
      tooltip: 'Scan barcode',
      icon: const Icon(Icons.qr_code_scanner),
      onPressed: enabled ? () => _scan(context) : null,
    );
  }
}
