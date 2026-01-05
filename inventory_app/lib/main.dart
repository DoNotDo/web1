import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/bootstrap.dart';

Future<void> main() async {
  final services = await bootstrap();
  runApp(
    InventoryApp(
      repository: services.repository,
      usingFirebase: services.usingFirebase,
    ),
  );
}
