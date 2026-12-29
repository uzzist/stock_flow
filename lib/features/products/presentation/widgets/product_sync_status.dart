import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/context_extensions.dart';
import '../providers/product_providers.dart';

class ProductSyncStatus extends ConsumerWidget {
  const ProductSyncStatus({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(productSyncProvider);
    if (sync.isLoading) return const LinearProgressIndicator();
    if (!sync.hasError) return const SizedBox.shrink();
    return Padding(
      padding: AppSpacing.paddingHorizontalMd,
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, color: context.semanticColors.warning),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'Showing saved products. ${sync.error}',
              style: context.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
