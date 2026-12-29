import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/database/stock_movement_type.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../products/domain/entities/product_entity.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../../products/presentation/widgets/stock_gauge.dart';
import '../../../scanner/presentation/widgets/scan_button.dart';
import '../providers/inventory_providers.dart';
import '../widgets/movement_tile.dart';
import '../widgets/quantity_stepper.dart';

class RecordMovementPage extends ConsumerStatefulWidget {
  final int? productId;
  final StockMovementType? type;

  const RecordMovementPage({this.productId, this.type, super.key});

  @override
  ConsumerState<RecordMovementPage> createState() => _RecordMovementPageState();
}

class _RecordMovementPageState extends ConsumerState<RecordMovementPage> {
  static const double _maxContentWidth = 560;
  static const double _menuHeight = 320;

  final _formKey = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  final _note = TextEditingController();
  late int? _productId = widget.productId;
  int _scanCount = 0;
  late var _type = widget.type ?? StockMovementType.receive;

  @override
  void dispose() {
    _quantity.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _selectScanned(String code) async {
    final matches = await ref.read(productRepositoryProvider).findByCode(code);
    if (!mounted) return;

    if (matches.length == 1) {
      setState(() {
        _productId = matches.single.id;
        _scanCount++;
      });
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            matches.isEmpty
                ? 'No product has the code $code'
                : 'Several products share the code $code. Choose one.',
          ),
        ),
      );
  }

  int _delta(int quantity, ProductEntity product) => switch (_type) {
    StockMovementType.receive => quantity,
    StockMovementType.issue => -quantity,
    StockMovementType.adjustment => quantity - product.stockQuantity,
  };

  int _previewDelta(ProductEntity product) {
    final quantity = int.tryParse(_quantity.text);
    return quantity == null ? 0 : _delta(quantity, product);
  }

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
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xs,
                      children: [
                        Expanded(
                          child: DropdownMenuFormField<int>(
                            key: ValueKey((products.length, _scanCount)),
                            enabled: !isSaving,
                            initialSelection: product?.id,
                            expandedInsets: EdgeInsets.zero,
                            menuHeight: _menuHeight,
                            enableFilter: true,
                            requestFocusOnTap: true,
                            label: const Text('Product'),
                            onSelected: (id) => setState(() => _productId = id),
                            validator: (id) =>
                                id == null ? 'Choose a product' : null,
                            dropdownMenuEntries: [
                              for (final product in products)
                                DropdownMenuEntry(
                                  value: product.id,
                                  label: product.name,
                                  trailingIcon: Text(
                                    '${product.stockQuantity}',
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xxs),
                          child: ScanButton(
                            enabled: !isSaving,
                            onScanned: _selectScanned,
                          ),
                        ),
                      ],
                    ),
                    gap,
                    SegmentedButton<StockMovementType>(
                      showSelectedIcon: false,
                      segments: [
                        for (final type in StockMovementType.values)
                          ButtonSegment(
                            value: type,
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(type.label),
                            ),
                          ),
                      ],
                      selected: {_type},
                      onSelectionChanged: isSaving
                          ? null
                          : (selection) =>
                                setState(() => _type = selection.single),
                    ),
                    gap,
                    QuantityStepper(
                      controller: _quantity,
                      label: _type == StockMovementType.adjustment
                          ? 'Counted quantity'
                          : 'Quantity',
                      helperText: _type == StockMovementType.adjustment
                          ? 'The total you counted on the shelf'
                          : null,
                      emptyValue: _type == StockMovementType.adjustment
                          ? product?.stockQuantity ?? 0
                          : 0,
                      onChanged: () => setState(() {}),
                      enabled: !isSaving,
                      validator: (quantity) => quantity == null
                          ? null
                          : _validateQuantity(quantity, product),
                    ),
                    if (product != null) ...[
                      gap,
                      _StockPreview(
                        product: product,
                        delta: _previewDelta(product),
                      ),
                    ],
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
                    FilledButton(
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

class _StockPreview extends StatelessWidget {
  final ProductEntity product;
  final int delta;

  const _StockPreview({required this.product, required this.delta});

  @override
  Widget build(BuildContext context) {
    final after = product.stockQuantity + delta;
    final preview = product.copyWith(stockQuantity: max(after, 0));

    return Card(
      child: Padding(
        padding: AppSpacing.paddingMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              delta == 0 || after < 0
                  ? '${product.stockQuantity} on hand'
                  : '${product.stockQuantity} on hand, $after after this',
              style: context.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            StockGauge(product: after < 0 ? product : preview),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Reorder at ${product.reorderLevel}',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
