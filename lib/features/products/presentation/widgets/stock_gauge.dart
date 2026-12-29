import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../domain/entities/product_entity.dart';
import 'stock_level_text.dart';

class StockGauge extends StatelessWidget {
  final ProductEntity product;
  final double height;

  const StockGauge({required this.product, this.height = 6, super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Reorder level ${product.reorderLevel}',
      child: SizedBox(
        height: height * 2,
        width: double.infinity,
        child: CustomPaint(
          painter: _GaugePainter(
            quantity: product.stockQuantity,
            reorderLevel: product.reorderLevel,
            barHeight: height,
            track: context.colors.surfaceContainerHighest,
            notch: context.colors.onSurfaceVariant,
            fill: product.stockLevel.color(context),
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  // Full at three times the reorder level, so the notch always sits at a third.
  static const _fullAtReorderLevels = 3;
  static const _notchWidth = 2.0;

  final int quantity;
  final int reorderLevel;
  final double barHeight;
  final Color track;
  final Color fill;
  final Color notch;

  const _GaugePainter({
    required this.quantity,
    required this.reorderLevel,
    required this.barHeight,
    required this.track,
    required this.fill,
    required this.notch,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bar = Rect.fromLTWH(
      0,
      (size.height - barHeight) / 2,
      size.width,
      barHeight,
    );
    final radius = Radius.circular(barHeight / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bar, radius),
      Paint()..color = track,
    );

    final capacity = max(reorderLevel, 1) * _fullAtReorderLevels;
    final filled = size.width * min(quantity / capacity, 1);
    if (filled > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, bar.top, max(filled, barHeight), barHeight),
          radius,
        ),
        Paint()..color = fill,
      );
    }
    if (reorderLevel > 0) {
      canvas.drawRect(
        Rect.fromLTWH(
          size.width / _fullAtReorderLevels - _notchWidth / 2,
          0,
          _notchWidth,
          size.height,
        ),
        Paint()..color = notch,
      );
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.quantity != quantity ||
      old.reorderLevel != reorderLevel ||
      old.barHeight != barHeight ||
      old.track != track ||
      old.fill != fill ||
      old.notch != notch;
}
