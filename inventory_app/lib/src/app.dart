import 'package:flutter/material.dart';

import 'inventory/inventory_page.dart';
import 'inventory/inventory_repository.dart';

class InventoryApp extends StatelessWidget {
  const InventoryApp({
    super.key,
    required this.repository,
    required this.usingFirebase,
  });

  final InventoryRepository repository;
  final bool usingFirebase;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      useMaterial3: true,
    );

    return MaterialApp(
      title: 'Inventory',
      theme: theme,
      home: InventoryPage(
        repository: repository,
        usingFirebase: usingFirebase,
      ),
    );
  }
}

