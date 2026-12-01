import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'child_profile.dart';

/// Lee y guarda los perfiles dentro de la cuenta del apoderado autenticado.
class ChildProfileService {
  ChildProfileService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Se necesita una sesión para acceder a los perfiles.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _children =>
      _firestore.collection('users').doc(_uid).collection('children');

  /// Emite los perfiles del apoderado, ordenados por fecha de creación.
  Stream<List<ChildProfile>> watchProfiles() {
    return _children
        .orderBy('createdAt')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(ChildProfile.fromDocument)
              .toList(growable: false),
        );
  }

  /// Crea un perfil o actualiza uno existente.
  Future<ChildProfile> saveProfile({
    String? profileId,
    required String name,
    required int age,
    String avatarId = 'bee',
  }) async {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty || normalizedName.length > 40) {
      throw ArgumentError('El nombre debe tener entre 1 y 40 caracteres.');
    }
    if (age < 7 || age > 12) {
      throw ArgumentError('La edad debe estar entre 7 y 12 años.');
    }

    final isNewProfile = profileId == null;
    final reference = isNewProfile ? _children.doc() : _children.doc(profileId);
    final data = <String, Object?>{
      'apoderadoUid': _uid,
      'name': normalizedName,
      'age': age,
      'avatarId': avatarId,
      'updatedAt': FieldValue.serverTimestamp(),
      if (isNewProfile) 'createdAt': FieldValue.serverTimestamp(),
    };

    await reference.set(data, SetOptions(merge: true));
    return ChildProfile.fromDocument(await reference.get());
  }
}
