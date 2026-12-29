import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/database/stock_movement_type.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/entities/stock_movement.dart';

extension StockMovementTypeLabel on StockMovementType {
  String get label => switch (this) {
    StockMovementType.receive => 'Receive',
    StockMovementType.issue => 'Issue',
    StockMovementType.adjustment => 'Adjustment',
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
    final (icon, color) = switch (movement.type) {
      StockMovementType.receive => (
        Icons.south_west,
        context.semanticColors.success,
      ),
      StockMovementType.issue => (
        Icons.north_east,
        context.semanticColors.warning,
      ),
      StockMovementType.adjustment => (Icons.tune, context.semanticColors.info),
    };
    final localTime = movement.createdAt.toLocal();
    final date = MaterialLocalizations.of(context).formatShortDate(localTime);
    final time = TimeOfDay.fromDateTime(localTime).format(context);
    final delta = movement.quantityDelta;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      leading: Icon(icon, color: color),
      title: Text(showProduct ? movement.productName : movement.type.label),
      subtitle: Text(
        [
          if (showProduct) movement.type.label,
          '$date, $time',
          ?movement.note,
        ].join(' · '),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            delta > 0 ? '+$delta' : '$delta',
            style: context.textTheme.titleSmall,
          ),
          Text(
            '${movement.stockAfter} on hand',
            style: context.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
