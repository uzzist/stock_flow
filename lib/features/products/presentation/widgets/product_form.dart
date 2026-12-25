import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_draft.dart';
import '../../domain/entities/product_entity.dart';
import '../providers/product_providers.dart';

class ProductForm extends ConsumerStatefulWidget {
  final ProductEntity? product;
  final VoidCallback onSaved;

  const ProductForm({required this.onSaved, this.product, super.key});

  @override
  ConsumerState<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<ProductForm> {
  static const double _maxContentWidth = 560;
  static const int _defaultReorderLevel = 10;

  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _sku = TextEditingController(text: widget.product?.sku);
  late final _description = TextEditingController(
    text: widget.product?.description,
  );
  late final _price = TextEditingController(
    text: switch (widget.product) {
      final product? => Money.toInput(product.priceMinor),
      null => '',
    },
  );
  late final _reorderLevel = TextEditingController(
    text: '${widget.product?.reorderLevel ?? _defaultReorderLevel}',
  );
  late final _openingStock = TextEditingController(text: '0');
  late final _barcode = TextEditingController(text: widget.product?.barcode);
  late int? _categoryId = widget.product?.categoryId;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _sku,
      _description,
      _price,
      _reorderLevel,
      _openingStock,
      _barcode,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final barcode = _barcode.text.trim();
    final saved = await ref
        .read(productEditorProvider.notifier)
        .save(
          ProductDraft(
            sku: _sku.text.trim(),
            name: _name.text.trim(),
            description: _description.text.trim(),
            priceMinor: Money.tryParse(_price.text)!,
            reorderLevel: int.parse(_reorderLevel.text),
            categoryId: _categoryId,
            barcode: barcode.isEmpty ? null : barcode,
            openingStock: int.parse(_openingStock.text),
          ),
          id: widget.product?.id,
        );
    if (saved && mounted) widget.onSaved();
  }

  static String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'This field is required' : null;

  static String? _wholeNumber(String? value) =>
      int.tryParse(value ?? '') == null ? 'Enter a whole number' : null;

  @override
  Widget build(BuildContext context) {
    final editor = ref.watch(productEditorProvider);
    final categories =
        ref.watch(categoriesProvider).valueOrNull ?? const <CategoryEntity>[];
    final isSaving = editor.isLoading;
    const gap = SizedBox(height: AppSpacing.md);

    return SafeArea(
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
                  TextFormField(
                    controller: _name,
                    enabled: !isSaving,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: _required,
                  ),
                  gap,
                  TextFormField(
                    controller: _sku,
                    enabled: !isSaving,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(labelText: 'SKU'),
                    validator: _required,
                  ),
                  gap,
                  DropdownButtonFormField<int?>(
                    // Rebuild once the categories have loaded.
                    key: ValueKey(categories.length),
                    initialValue: categories.any((c) => c.id == _categoryId)
                        ? _categoryId
                        : null,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Category'),
                    onChanged: isSaving ? null : (id) => _categoryId = id,
                    items: [
                      const DropdownMenuItem(child: Text('Uncategorized')),
                      for (final category in categories)
                        DropdownMenuItem(
                          value: category.id,
                          child: Text(category.name),
                        ),
                    ],
                  ),
                  gap,
                  TextFormField(
                    controller: _price,
                    enabled: !isSaving,
                    textInputAction: TextInputAction.next,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Price',
                      prefixText: r'$ ',
                    ),
                    validator: (value) => Money.tryParse(value ?? '') == null
                        ? 'Enter a price such as 19.99'
                        : null,
                  ),
                  gap,
                  if (widget.product == null) ...[
                    _NumberField(
                      controller: _openingStock,
                      label: 'Opening stock',
                      enabled: !isSaving,
                      validator: _wholeNumber,
                    ),
                    gap,
                  ],
                  _NumberField(
                    controller: _reorderLevel,
                    label: 'Reorder level',
                    helperText: 'Marked as low stock at or below this quantity',
                    enabled: !isSaving,
                    validator: _wholeNumber,
                  ),
                  gap,
                  TextFormField(
                    controller: _barcode,
                    enabled: !isSaving,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Barcode (optional)',
                    ),
                  ),
                  gap,
                  TextFormField(
                    controller: _description,
                    enabled: !isSaving,
                    minLines: 3,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                    ),
                  ),
                  if (editor.hasError && !isSaving) ...[
                    gap,
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        '${editor.error}',
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: context.semanticColors.error,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  ElevatedButton(
                    onPressed: isSaving ? null : _save,
                    child: Text(isSaving ? 'Saving…' : 'Save product'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  static const int _maxDigits = 9;

  final TextEditingController controller;
  final String label;
  final String? helperText;
  final bool enabled;
  final FormFieldValidator<String> validator;

  const _NumberField({
    required this.controller,
    required this.label,
    required this.enabled,
    required this.validator,
    this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      textInputAction: TextInputAction.next,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(_maxDigits),
      ],
      decoration: InputDecoration(labelText: label, helperText: helperText),
      validator: validator,
    );
  }
}
