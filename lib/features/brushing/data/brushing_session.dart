import 'package:cloud_firestore/cloud_firestore.dart';

class BrushingSession {
  const BrushingSession({
    required this.id,
    required this.childId,
    required this.startedAt,
    required this.endedAt,
    required this.durationSeconds,
    required this.status,
    required this.evidenceStatus,
    this.evidencePath,
  });

  final String id;
  final String childId;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSeconds;
  final String status;
  final String evidenceStatus;
  final String? evidencePath;

  factory BrushingSession.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null) {
      throw StateError('La sesión no contiene datos.');
    }

    return BrushingSession(
      id: document.id,
      childId: data['childId'] as String,
      startedAt: (data['startedAt'] as Timestamp).toDate(),
      endedAt: (data['endedAt'] as Timestamp).toDate(),
      durationSeconds: data['durationSeconds'] as int,
      status: data['status'] as String,
      evidenceStatus: data['estadoEvidencia'] as String,
      evidencePath: data['evidenciaPath'] as String?,
    );
  }
}
