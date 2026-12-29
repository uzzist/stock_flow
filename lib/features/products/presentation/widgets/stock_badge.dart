import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/database/product_query.dart';
import '../../../../core/utils/context_extensions.dart';

extension StockLevelLabel on StockLevel {
  String get label => switch (this) {
    StockLevel.inStock => 'In stock',
    StockLevel.low => 'Low stock',
    StockLevel.out => 'Out of stock',
  };
}

class StockBadge extends StatelessWidget {
  final StockLevel level;

  const StockBadge({required this.level, super.key});

  @override
  Widget build(BuildContext context) {
    final color = switch (level) {
      StockLevel.inStock => context.semanticColors.success,
      StockLevel.low => context.semanticColors.warning,
      StockLevel.out => context.semanticColors.error,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.borderSm,
        border: Border.all(color: color),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxxs,
        ),
        child: Text(level.label, style: context.textTheme.labelSmall),
      ),
    );
  }
}
