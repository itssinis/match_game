import 'package:firebase_auth/firebase_auth.dart';

/// Servicio que maneja toda la autenticación con Firebase
class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Stream para escuchar cambios en el estado de autenticación
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Usuario actual (null si no está autenticado)
  User? get currentUser => _auth.currentUser;

  /// Verifica si hay un usuario autenticado
  bool get isAuthenticated => _auth.currentUser != null;

  /// Login anónimo (jugar sin registro)
  Future<User?> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      return userCredential.user;
    } catch (e) {
      throw Exception('Error al iniciar sesión anónima: $e');
    }
  }

  /// Registro con email y contraseña
  Future<User?> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Actualizar el nombre de usuario si se proporcionó
      if (displayName != null && userCredential.user != null) {
        await userCredential.user!.updateDisplayName(displayName);
        await userCredential.user!.reload();
      }

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'weak-password':
          throw Exception('La contraseña es muy débil');
        case 'email-already-in-use':
          throw Exception('Este correo ya está registrado');
        case 'invalid-email':
          throw Exception('Correo electrónico inválido');
        default:
          throw Exception('Error al registrarse: ${e.message}');
      }
    }
  }

  /// Login con email y contraseña
  Future<User?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw Exception('Usuario no encontrado');
        case 'wrong-password':
          throw Exception('Contraseña incorrecta');
        case 'invalid-email':
          throw Exception('Correo electrónico inválido');
        case 'user-disabled':
          throw Exception('Usuario deshabilitado');
        default:
          throw Exception('Error al iniciar sesión: ${e.message}');
      }
    }
  }

  /// Cerrar sesión
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Error al cerrar sesión: $e');
    }
  }

  /// Actualizar nombre de usuario
  Future<void> updateDisplayName(String displayName) async {
    try {
      await _auth.currentUser?.updateDisplayName(displayName);
      await _auth.currentUser?.reload();
    } catch (e) {
      throw Exception('Error al actualizar nombre: $e');
    }
  }

  /// Enviar email de verificación
  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } catch (e) {
      throw Exception('Error al enviar email de verificación: $e');
    }
  }

  /// Restablecer contraseña
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception('Error al enviar email de recuperación: $e');
    }
  }

  /// Convertir cuenta anónima a cuenta con email
  Future<User?> linkAnonymousAccountWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );
      
      final userCredential = await _auth.currentUser?.linkWithCredential(credential);
      return userCredential?.user;
    } catch (e) {
      throw Exception('Error al vincular cuenta: $e');
    }
  }

  /// Eliminar cuenta
  Future<void> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
    } catch (e) {
      throw Exception('Error al eliminar cuenta: $e');
    }
  }
}
