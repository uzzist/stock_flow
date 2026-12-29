import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/message_view.dart';
import '../providers/product_providers.dart';
import '../widgets/product_form.dart';

class ProductCreatePage extends StatelessWidget {
  final String? barcode;

  const ProductCreatePage({this.barcode, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add product')),
      body: ProductForm(barcode: barcode, onSaved: () => context.pop()),
    );
  }
}

class ProductEditPage extends ConsumerWidget {
  final int? productId;

  const ProductEditPage({required this.productId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const notFound = MessageView(
      icon: Icons.search_off,
      title: 'Product not found',
      message: 'It may have been deleted.',
    );
    final id = productId;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit product')),
      body: id == null
          ? notFound
          : ref
                .watch(productProvider(id))
                .when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => MessageView(
                    icon: Icons.error_outline,
                    title: 'Could not load this product',
                    message: 'Something went wrong reading the saved product.',
                    actionLabel: 'Try again',
                    onAction: () => ref.invalidate(productProvider(id)),
                  ),
                  data: (product) => product == null
                      ? notFound
                      : ProductForm(
                          key: ValueKey(product.id),
                          product: product,
                          onSaved: () => context.pop(),
                        ),
                ),
    );
  }
}
