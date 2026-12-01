import 'package:firebase_auth/firebase_auth.dart';

/// Encapsula las operaciones de acceso para que las pantallas no llamen
/// directamente a Firebase Authentication.
class AuthService {
  AuthService({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  /// Emite el apoderado actual y los cambios de inicio/cierre de sesión.
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  /// Crea una cuenta con correo y contraseña y guarda el nombre visible.
  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await credential.user?.updateDisplayName(name.trim());
    return credential;
  }

  /// Inicia sesión con las credenciales del apoderado.
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Cierra la sesión local de Firebase Authentication.
  Future<void> signOut() => _firebaseAuth.signOut();
}
