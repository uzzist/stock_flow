import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/widgets/message_view.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  static const Size _resolution = Size(1280, 720);
  static const double _frameWidthFactor = 0.8;
  static const double _frameHeightFactor = 0.4;
  static const double _maxFrameWidth = 400;
  static const double _scrimOpacity = 0.5;

  final _controller = MobileScannerController(
    autoStart: false,
    cameraResolution: _resolution,
  );
  late final AppLifecycleListener _lifecycle;
  bool _isDone = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: () => _whenPermitted(_controller.stop),
      onResume: () => _whenPermitted(_controller.start),
    );
    // Starting during the first build would notify widgets still being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_controller.start());
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_controller.dispose());
    super.dispose();
  }

  // The permission dialog also pauses the app, so wait until it is answered.
  void _whenPermitted(Future<void> Function() action) {
    if (_controller.value.hasCameraPermission) unawaited(action());
  }

  void _onDetect(BarcodeCapture capture) {
    final code = capture.barcodes
        .map((barcode) => barcode.rawValue?.trim() ?? '')
        .where((value) => value.isNotEmpty)
        .firstOrNull;
    if (code == null || _isDone || !mounted) return;
    _isDone = true;
    unawaited(HapticFeedback.mediumImpact());
    context.pop(code);
  }

  Rect _frame(Size size) => Rect.fromCenter(
    center: size.center(Offset.zero),
    width: (size.width * _frameWidthFactor).clamp(0, _maxFrameWidth),
    height: size.height * _frameHeightFactor,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan barcode'),
        actions: [_TorchButton(controller: _controller)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final frame = _frame(constraints.biggest);
                  return MobileScanner(
                    controller: _controller,
                    onDetect: _onDetect,
                    scanWindow: frame,
                    errorBuilder: (_, error) => _CameraError(
                      error: error,
                      onRetry: () => unawaited(_controller.start()),
                    ),
                    overlayBuilder: (_, _) => ScanWindowOverlay(
                      controller: _controller,
                      scanWindow: frame,
                      borderColor: context.colors.primaryFixed,
                      borderRadius: AppRadius.borderLg,
                      color: context.colors.scrim.withValues(
                        alpha: _scrimOpacity,
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: AppSpacing.paddingLg,
              child: Text(
                'Hold the barcode inside the frame',
                style: context.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TorchButton extends StatelessWidget {
  final MobileScannerController controller;

  const _TorchButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (_, state, _) {
        if (!state.isRunning || state.torchState == TorchState.unavailable) {
          return const SizedBox.shrink();
        }
        final isOn = state.torchState == TorchState.on;
        return IconButton(
          tooltip: isOn ? 'Turn flashlight off' : 'Turn flashlight on',
          isSelected: isOn,
          icon: const Icon(Icons.flashlight_on_outlined),
          selectedIcon: const Icon(Icons.flashlight_on),
          onPressed: controller.toggleTorch,
        );
      },
    );
  }
}

class _CameraError extends StatelessWidget {
  final MobileScannerException error;
  final VoidCallback onRetry;

  const _CameraError({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final (title, message) = switch (error.errorCode) {
      MobileScannerErrorCode.permissionDenied => (
        'Camera access is off',
        'Allow camera access for StockFlow in your device settings, '
            'then try again.',
      ),
      MobileScannerErrorCode.unsupported => (
        'No camera found',
        'Scanning needs a device with a camera.',
      ),
      _ => (
        'Could not start the camera',
        'Close other apps that use the camera, then try again.',
      ),
    };
    return MessageView(
      icon: Icons.no_photography_outlined,
      title: title,
      message: message,
      actionLabel: 'Try again',
      onAction: onRetry,
    );
  }
}
