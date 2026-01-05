import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';

import 'config.dart';
import 'firebase/default_firebase_options.dart';
import 'inventory/firestore_inventory_repository.dart';
import 'inventory/inventory_repository.dart';
import 'inventory/memory_inventory_repository.dart';

class BootstrappedServices {
  BootstrappedServices({
    required this.repository,
    required this.usingFirebase,
  });

  final InventoryRepository repository;
  final bool usingFirebase;
}

Future<BootstrappedServices> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kUseFirebase) {
    return BootstrappedServices(
      repository: MemoryInventoryRepository(),
      usingFirebase: false,
    );
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return BootstrappedServices(
      repository: FirestoreInventoryRepository(),
      usingFirebase: true,
    );
  } catch (_) {
    // If Firebase is not configured yet, fall back to local mode so the app
    // still launches and you can validate the UI.
    return BootstrappedServices(
      repository: MemoryInventoryRepository(),
      usingFirebase: false,
    );
  }
}

