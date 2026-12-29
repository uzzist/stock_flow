import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/context_extensions.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: context.colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.warehouse_rounded,
            size: 48,
            color: context.colors.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'StockFlow WMS',
          style: context.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Enterprise Warehouse Management',
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colors.outline,
          ),
        ),
      ],
    );
  }
}
