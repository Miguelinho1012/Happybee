import 'package:cloud_firestore/cloud_firestore.dart';

/// Datos mínimos del perfil infantil, sin información personal innecesaria.
class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.apoderadoUid,
    required this.avatarId,
  });

  final String id;
  final String name;
  final int age;
  final String apoderadoUid;
  final String avatarId;

  factory ChildProfile.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null) {
      throw StateError('El perfil infantil no contiene datos.');
    }

    return ChildProfile(
      id: document.id,
      name: data['name'] as String,
      age: data['age'] as int,
      apoderadoUid: data['apoderadoUid'] as String,
      avatarId: data['avatarId'] as String? ?? 'bee',
    );
  }
}
