import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'firebase_options.dart';

const _useFirebaseEmulators = bool.fromEnvironment(
  'USE_FIREBASE_EMULATORS',
  defaultValue: false,
);
const _firebaseEmulatorHost = String.fromEnvironment(
  'FIREBASE_EMULATOR_HOST',
  defaultValue: '10.0.2.2',
);

Future<void> main() async {
  // Inicializa Flutter y Firebase antes de mostrar la primera pantalla.
  WidgetsFlutterBinding.ensureInitialized();

  // En modo local usamos un proyecto demo sin recursos en la nube.
  if (_useFirebaseEmulators) {
    await Firebase.initializeApp(demoProjectId: 'demo-happybee');
  } else {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  if (_useFirebaseEmulators) {
    // Evita reutilizar en el emulador el caché de Firestore en la nube.
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
    );
    FirebaseFirestore.instance.useFirestoreEmulator(
      _firebaseEmulatorHost,
      8080,
      automaticHostMapping: false,
    );
    await FirebaseAuth.instance.useAuthEmulator(
      _firebaseEmulatorHost,
      9099,
      automaticHostMapping: false,
    );
    await FirebaseStorage.instance.useStorageEmulator(
      _firebaseEmulatorHost,
      9199,
      // Permite usar 127.0.0.1 con `adb reverse` en un teléfono USB.
      automaticHostMapping: false,
    );
  }

  runApp(const HappyBeeApp());
}
