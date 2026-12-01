import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../data/child_profile.dart';
import '../data/child_profile_service.dart';

class ChildProfileScreen extends StatefulWidget {
  const ChildProfileScreen({super.key, this.profile});

  final ChildProfile? profile;

  @override
  State<ChildProfileScreen> createState() => _ChildProfileScreenState();
}

class _ChildProfileScreenState extends State<ChildProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _age;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile?.name ?? '');
    _age = widget.profile?.age ?? 7;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await ChildProfileService().saveProfile(
        profileId: widget.profile?.id,
        name: _nameController.text,
        age: _age,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } on FirebaseException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        'permission-denied' => 'Firestore rechazó el guardado. Revisa que las reglas estén publicadas.',
        'unavailable' => 'No se pudo conectar. Revisa tu conexión a Internet.',
        'failed-precondition' => 'Firestore aún no está listo. Revisa la configuración de la base de datos.',
        _ => 'No se pudo guardar el perfil. Inténtalo de nuevo.',
      };
      _showMessage(message);
    } on ArgumentError catch (error) {
      if (!mounted) return;
      _showMessage(error.message?.toString() ?? 'Revisa los datos del perfil.');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Ocurrió un error al guardar el perfil.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.profile != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Editar perfil infantil' : 'Crear perfil infantil',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Datos del niño o niña',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Usa un nombre ficticio para las pruebas de clase.',
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 40,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (value) {
                        final name = value?.trim() ?? '';
                        if (name.isEmpty) return 'Escribe un nombre.';
                        if (name.length > 40) return 'Usa hasta 40 caracteres.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: _age,
                      decoration: const InputDecoration(
                        labelText: 'Edad',
                        prefixIcon: Icon(Icons.cake_outlined),
                      ),
                      items: [
                        for (var age = 7; age <= 12; age++)
                          DropdownMenuItem(
                            value: age,
                            child: Text('$age años'),
                          ),
                      ],
                      onChanged: _isSaving
                          ? null
                          : (value) {
                              if (value != null) setState(() => _age = value);
                            },
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _isSaving ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              isEditing ? 'Guardar cambios' : 'Guardar perfil',
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
