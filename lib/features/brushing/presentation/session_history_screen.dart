import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../children/data/child_profile.dart';
import '../data/brushing_session.dart';
import '../data/brushing_session_service.dart';

class SessionHistoryScreen extends StatelessWidget {
  const SessionHistoryScreen({super.key, required this.profile});

  final ChildProfile profile;

  String _twoDigits(int value) => value.toString().padLeft(2, '0');

  String _formatDate(DateTime date) {
    return '${_twoDigits(date.day)}/${_twoDigits(date.month)}/'
        '${date.year} · ${_twoDigits(date.hour)}:${_twoDigits(date.minute)}';
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainder = seconds % 60;
    return '$minutes:${_twoDigits(remainder)} min';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Historial · ${profile.name}')),
      body: StreamBuilder<List<BrushingSession>>(
        stream: BrushingSessionService().watchSessions(profile.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No se pudo cargar el historial. Revisa la conexión y las reglas de Firestore.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final sessions = snapshot.data ?? const <BrushingSession>[];
          if (sessions.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Todavía no hay sesiones. Cuando terminen una rutina, aparecerá aquí.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sessions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final session = sessions[index];
              final completed = session.status == 'completada';
              final evidenceLabel = switch (session.evidenceStatus) {
                'disponible' => 'Evidencia guardada',
                'pendiente' => 'Evidencia pendiente',
                'fallida' => 'Evidencia no guardada',
                _ => 'Sin evidencia',
              };
              return Card(
                child: ListTile(
                  leading: Icon(
                    completed
                        ? Icons.check_circle_rounded
                        : Icons.schedule_rounded,
                    color: completed ? AppColors.teal : AppColors.honey,
                    size: 32,
                  ),
                  title: Text(
                    completed ? 'Rutina completada' : 'Rutina incompleta',
                  ),
                  subtitle: Text(
                    '${_formatDate(session.startedAt)}\n'
                    '${_formatDuration(session.durationSeconds)} · '
                    '$evidenceLabel',
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
