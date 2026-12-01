import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'brushing_session.dart';

/// Persiste cada rutina en el perfil infantil correspondiente.
class BrushingSessionService {
  BrushingSessionService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Se necesita una sesión para guardar la rutina.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _sessions(String childId) {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('children')
        .doc(childId)
        .collection('sessions');
  }

  /// Reserva un ID una sola vez; los reintentos usan el mismo documento.
  String createSessionId(String childId) => _sessions(childId).doc().id;

  Future<void> saveSession({
    required String sessionId,
    required String childId,
    required DateTime startedAt,
    required DateTime endedAt,
    required int durationSeconds,
    required String status,
    required String evidenceStatus,
    String? evidencePath,
  }) {
    final reference = _sessions(childId).doc(sessionId);
    return reference.set({
      'apoderadoUid': _uid,
      'childId': childId,
      'startedAt': Timestamp.fromDate(startedAt),
      'endedAt': Timestamp.fromDate(endedAt),
      'durationSeconds': durationSeconds,
      'status': status,
      'estadoEvidencia': evidenceStatus,
      'evidenciaPath': evidencePath ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateEvidence({
    required String childId,
    required String sessionId,
    required String evidenceStatus,
    String? evidencePath,
  }) {
    return _sessions(childId).doc(sessionId).update({
      'estadoEvidencia': evidenceStatus,
      'evidenciaPath': evidencePath ?? '',
    });
  }

  /// Emite sesiones desde la más reciente a la más antigua.
  Stream<List<BrushingSession>> watchSessions(String childId) {
    return _sessions(childId)
        .orderBy('startedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(BrushingSession.fromDocument)
              .toList(growable: false),
        );
  }
}
