import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../products/presentation/providers/product_providers.dart';
import '../../../suppliers/presentation/providers/supplier_providers.dart';
import '../../domain/entities/dashboard_summary.dart';

final dashboardSummaryProvider =
    Provider.autoDispose<AsyncValue<DashboardSummary>>((ref) {
      final products = ref.watch(allProductsProvider);
      final categories = ref.watch(categoriesProvider);
      final suppliers = ref.watch(suppliersProvider);

      for (final source in [products, categories, suppliers]) {
        if (source case AsyncError(:final error, :final stackTrace)) {
          return AsyncError(error, stackTrace);
        }
      }
      if ((products.value, categories.value, suppliers.value) case (
        final products?,
        final categories?,
        final suppliers?,
      )) {
        return AsyncData(
          DashboardSummary.from(
            products: products,
            categories: categories.length,
            suppliers: suppliers.length,
          ),
        );
      }
      return const AsyncLoading();
    });
