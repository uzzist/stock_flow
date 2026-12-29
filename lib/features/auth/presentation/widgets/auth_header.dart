import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/context_extensions.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.primary,
            borderRadius: AppRadius.borderLg,
          ),
          child: Padding(
            padding: AppSpacing.paddingSm,
            child: Icon(
              Icons.warehouse_outlined,
              size: AppSpacing.xl,
              color: context.colors.onPrimary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('StockFlow WMS', style: context.textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          'Find, count and move warehouse stock, even offline',
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
