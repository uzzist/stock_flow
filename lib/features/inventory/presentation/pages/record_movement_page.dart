import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/database/stock_movement_type.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/widgets/number_field.dart';
import '../../../products/domain/entities/product_entity.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../providers/inventory_providers.dart';
import '../widgets/movement_tile.dart';

class RecordMovementPage extends ConsumerStatefulWidget {
  final int? productId;

  const RecordMovementPage({this.productId, super.key});

  @override
  ConsumerState<RecordMovementPage> createState() => _RecordMovementPageState();
}

class _RecordMovementPageState extends ConsumerState<RecordMovementPage> {
  static const double _maxContentWidth = 560;

  final _formKey = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  final _note = TextEditingController();
  late int? _productId = widget.productId;
  var _type = StockMovementType.receive;

  @override
  void dispose() {
    _quantity.dispose();
    _note.dispose();
    super.dispose();
  }

  int _delta(int quantity, ProductEntity product) => switch (_type) {
    StockMovementType.receive => quantity,
    StockMovementType.issue => -quantity,
    StockMovementType.adjustment => quantity - product.stockQuantity,
  };

  String? _validateQuantity(int quantity, ProductEntity? product) {
    if (product == null) return null;
    if (_type == StockMovementType.adjustment) {
      return _delta(quantity, product) == 0
          ? 'This matches the current stock'
          : null;
    }
    if (quantity == 0) return 'Enter a quantity above zero';
    if (_type == StockMovementType.issue && quantity > product.stockQuantity) {
      return 'Only ${product.stockQuantity} on hand';
    }
    return null;
  }

  Future<void> _save(ProductEntity? product) async {
    if (!_formKey.currentState!.validate() || product == null) return;
    FocusScope.of(context).unfocus();

    final note = _note.text.trim();
    final saved = await ref
        .read(movementRecorderProvider.notifier)
        .record(
          productId: product.id,
          type: _type,
          quantityDelta: _delta(int.parse(_quantity.text), product),
          note: note.isEmpty ? null : note,
        );
    if (saved && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final products =
        ref.watch(allProductsProvider).value ?? const <ProductEntity>[];
    final product = products.where((p) => p.id == _productId).firstOrNull;
    final recorder = ref.watch(movementRecorderProvider);
    final isSaving = recorder.isLoading;
    const gap = SizedBox(height: AppSpacing.md);

    return Scaffold(
      appBar: AppBar(title: const Text('Record movement')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.paddingMd,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<int>(
                      key: ValueKey(products.length),
                      initialValue: product?.id,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Product'),
                      onChanged: isSaving
                          ? null
                          : (id) => setState(() => _productId = id),
                      validator: (id) => id == null ? 'Choose a product' : null,
                      items: [
                        for (final product in products)
                          DropdownMenuItem(
                            value: product.id,
                            child: Text(
                              '${product.name} (${product.sku})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                    if (product != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${product.stockQuantity} on hand',
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                    gap,
                    SegmentedButton<StockMovementType>(
                      showSelectedIcon: false,
                      segments: [
                        for (final type in StockMovementType.values)
                          ButtonSegment(value: type, label: Text(type.label)),
                      ],
                      selected: {_type},
                      onSelectionChanged: isSaving
                          ? null
                          : (selection) =>
                                setState(() => _type = selection.single),
                    ),
                    gap,
                    NumberField(
                      controller: _quantity,
                      label: _type == StockMovementType.adjustment
                          ? 'Counted quantity'
                          : 'Quantity',
                      helperText: _type == StockMovementType.adjustment
                          ? 'The total you counted on the shelf'
                          : null,
                      enabled: !isSaving,
                      validator: (quantity) => quantity == null
                          ? null
                          : _validateQuantity(quantity, product),
                    ),
                    gap,
                    TextFormField(
                      controller: _note,
                      enabled: !isSaving,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Note (optional)',
                      ),
                    ),
                    if (recorder.hasError && !isSaving) ...[
                      gap,
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          '${recorder.error}',
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: context.semanticColors.error,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    ElevatedButton(
                      onPressed: isSaving ? null : () => _save(product),
                      child: Text(isSaving ? 'Saving…' : 'Save movement'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
