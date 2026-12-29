import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/database/stock_movement_type.dart';
import 'movement_tile.dart';

class MovementActions extends StatelessWidget {
  static const double _height = 72;

  final int? productId;

  const MovementActions({this.productId, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.xs,
      children: [
        for (final type in StockMovementType.values)
          Expanded(
            child: FilledButton.tonal(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(_height),
                padding: AppSpacing.paddingXs,
                shape: RoundedRectangleBorder(borderRadius: AppRadius.borderLg),
              ),
              onPressed: () => context.pushNamed(
                AppRoutes.recordMovementName,
                queryParameters: {
                  'type': type.name,
                  if (productId != null) 'productId': '$productId',
                },
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xxs,
                children: [
                  Icon(type.icon),
                  FittedBox(fit: BoxFit.scaleDown, child: Text(type.label)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
