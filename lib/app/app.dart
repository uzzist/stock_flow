import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import '../core/utils/context_extensions.dart';

class StockFlowApp extends StatelessWidget {
  const StockFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StockFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const ThemeVerificationScreen(),
    );
  }
}

class ThemeVerificationScreen extends StatelessWidget {
  const ThemeVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('StockFlow Design Token Test')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'WMS Dashboard Header',
              style: context.textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Design token system properly configured with light and dark theme mode support.',
              style: context.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Inventory Status Indicators',
                      style: context.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Chip(
                          label: const Text('In Stock'),
                          backgroundColor: context.semanticColors.success
                              .withValues(alpha: 0.2),
                          side: BorderSide.none,
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          label: const Text('Low Stock'),
                          backgroundColor: context.semanticColors.warning
                              .withValues(alpha: 0.2),
                          side: BorderSide.none,
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          label: const Text('Out of Stock'),
                          backgroundColor: context.semanticColors.error
                              .withValues(alpha: 0.2),
                          side: BorderSide.none,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Primary Warehouse Action'),
            ),
          ],
        ),
      ),
    );
  }
}
