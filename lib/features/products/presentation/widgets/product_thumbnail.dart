import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_radius.dart';
import '../../../../core/utils/context_extensions.dart';

class ProductThumbnail extends StatelessWidget {
  final String? url;
  final double size;

  const ProductThumbnail({required this.url, required this.size, super.key});

  @override
  Widget build(BuildContext context) {
    final placeholder = Icon(
      Icons.inventory_2_outlined,
      size: size / 2,
      color: context.colors.outline,
    );
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: AppRadius.borderSm,
        child: ColoredBox(
          color: context.colors.surfaceContainerHighest,
          child: SizedBox.square(
            dimension: size,
            child: switch (url) {
              final url? => Image.network(
                url,
                fit: BoxFit.cover,
                cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                    .round(),
                errorBuilder: (_, _, _) => placeholder,
              ),
              null => placeholder,
            },
          ),
        ),
      ),
    );
  }
}
