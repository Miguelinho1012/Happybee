import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/data/auth_service.dart';
import '../../brushing/presentation/brushing_session_screen.dart';
import '../../brushing/presentation/session_history_screen.dart';
import '../../children/data/child_profile.dart';
import '../../children/data/child_profile_service.dart';
import '../../children/presentation/child_profile_screen.dart';

/// Pantalla inicial protegida: Firebase solo la muestra con una sesión activa.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    try {
      await AuthService().signOut();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo cerrar la sesión.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName?.trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text('HappyBee'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () => _signOut(context),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                name == null || name.isEmpty
                    ? '¡Bienvenida, familia!'
                    : '¡Hola, $name!',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(user?.email ?? 'Sesión iniciada'),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => _openProfileEditor(context),
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('Agregar perfil infantil'),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: StreamBuilder<List<ChildProfile>>(
                  stream: ChildProfileService().watchProfiles(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'No se pudieron cargar los perfiles. Revisa que Firestore esté creado y que las reglas estén publicadas.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }

                    final profiles = snapshot.data ?? const <ChildProfile>[];
                    if (profiles.isEmpty) {
                      return const Center(
                        child: Text(
                          'Aún no hay perfiles. Agrega uno para comenzar.',
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: profiles.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final profile = profiles[index];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              children: [
                                ListTile(
                                  leading: const CircleAvatar(
                                    child: Icon(Icons.child_care_rounded),
                                  ),
                                  title: Text(profile.name),
                                  subtitle: Text('${profile.age} años'),
                                  trailing: IconButton(
                                    tooltip: 'Editar perfil',
                                    onPressed: () => _openProfileEditor(
                                      context,
                                      profile: profile,
                                    ),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: () =>
                                            _openBrushing(context, profile),
                                        icon: const Icon(
                                          Icons.play_arrow_rounded,
                                        ),
                                        label: const Text('Comenzar'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _openHistory(context, profile),
                                        icon: const Icon(Icons.history_rounded),
                                        label: const Text('Historial'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openProfileEditor(BuildContext context, {ChildProfile? profile}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChildProfileScreen(profile: profile),
      ),
    );
  }

  Future<void> _openBrushing(BuildContext context, ChildProfile profile) async {
    final cameraConsent = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Evidencia opcional'),
        content: const Text(
          'Si aceptas, durante la rutina se abrirá la cámara en un momento aleatorio y tomará una sola foto para intentar guardarla en Firebase Storage. Si Storage no está habilitado, la rutina podrá continuar sin evidencia. Para las pruebas, no fotografíes a menores reales.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Continuar sin foto'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Aceptar captura'),
          ),
        ],
      ),
    );

    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BrushingSessionScreen(
          profile: profile,
          cameraConsent: cameraConsent ?? false,
        ),
      ),
    );
  }

  void _openHistory(BuildContext context, ChildProfile profile) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionHistoryScreen(profile: profile),
      ),
    );
  }
}
