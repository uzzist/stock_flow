import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/database/stock_movement_type.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/entities/stock_movement.dart';

extension StockMovementTypeLabel on StockMovementType {
  String get label => switch (this) {
    StockMovementType.receive => 'Receive',
    StockMovementType.issue => 'Issue',
    StockMovementType.adjustment => 'Adjust',
  };

  IconData get icon => switch (this) {
    StockMovementType.receive => Icons.south_west,
    StockMovementType.issue => Icons.north_east,
    StockMovementType.adjustment => Icons.tune,
  };
}

class MovementTile extends StatelessWidget {
  final StockMovement movement;
  final bool showProduct;

  const MovementTile({
    required this.movement,
    this.showProduct = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.onSurfaceVariant;
    final localTime = movement.createdAt.toLocal();
    final time = TimeOfDay.fromDateTime(localTime).format(context);
    final delta = movement.quantityDelta;

    return ListTile(
      contentPadding: showProduct ? null : EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: context.colors.surfaceContainerHighest,
        foregroundColor: muted,
        child: Icon(movement.type.icon),
      ),
      title: Row(
        spacing: AppSpacing.md,
        children: [
          Expanded(
            child: Text(
              showProduct ? movement.productName : movement.type.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            delta > 0 ? '+$delta' : '$delta',
            style: context.textTheme.titleMedium?.copyWith(
              fontFeatures: AppTypography.tabularFigures,
            ),
          ),
        ],
      ),
      subtitle: Row(
        spacing: AppSpacing.md,
        children: [
          Expanded(
            child: Text(
              [
                if (showProduct)
                  movement.type.label
                else
                  MaterialLocalizations.of(context).formatShortDate(localTime),
                time,
                ?movement.note,
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${movement.stockAfter} on hand',
            style: context.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}
