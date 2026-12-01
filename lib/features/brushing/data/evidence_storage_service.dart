import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Sube una captura a una ruta privada asociada a UID, perfil y sesión.
class EvidenceStorageService {
  EvidenceStorageService({FirebaseStorage? storage, FirebaseAuth? auth})
    : _storage = storage ?? FirebaseStorage.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  Future<String> uploadEvidence({
    required String localFilePath,
    required String childId,
    required String sessionId,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Se necesita una sesión para subir evidencia.');
    }

    final storagePath =
        'users/$uid/children/$childId/sessions/$sessionId/evidence.jpg';
    final reference = _storage.ref(storagePath);
    await reference.putFile(
      File(localFilePath),
      SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'apoderadoUid': uid,
          'childId': childId,
          'sessionId': sessionId,
        },
      ),
    );

    // Guardamos la ruta privada, nunca una URL pública permanente.
    return reference.fullPath;
  }

  Future<void> deleteEvidence(String storagePath) {
    return _storage.ref(storagePath).delete();
  }
}
