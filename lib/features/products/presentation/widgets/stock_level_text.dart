import 'package:material_ui/material_ui.dart';

import '../../../../core/database/product_query.dart';
import '../../../../core/utils/context_extensions.dart';

extension StockLevelStyle on StockLevel {
  String get label => switch (this) {
    StockLevel.inStock => 'In stock',
    StockLevel.low => 'Low stock',
    StockLevel.out => 'Out of stock',
  };

  Color color(BuildContext context) => switch (this) {
    StockLevel.inStock => context.colors.primary,
    StockLevel.low => context.semanticColors.warning,
    StockLevel.out => context.semanticColors.error,
  };
}

class StockLevelText extends StatelessWidget {
  final StockLevel level;

  const StockLevelText({required this.level, super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      level.label,
      style: context.textTheme.labelMedium?.copyWith(
        color: level.color(context),
      ),
    );
  }
}
