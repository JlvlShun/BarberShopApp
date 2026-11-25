import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  final FirebaseAuth _auth;
  AuthRepository(this._auth);

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<void> iniciarSesion(String correo, String contrasenia) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: correo,
        password: contrasenia,
      );
    } on FirebaseAuthException catch (error) {
      throw Exception(_traducirErrorDeAutenticacion(error.code));
    }
  }

  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }

  Future<void> cambiarContrasenia(String nuevaContrasenia) async {
  try {
    User? usuario = _auth.currentUser;
    if (usuario != null) {
      await usuario.updatePassword(nuevaContrasenia);
    }
  } on FirebaseAuthException catch (e) {
    throw Exception(e.message);
  }
}

Future<void> cambiarCorreo(String nuevoCorreo) async {
  try {
    User? usuario = _auth.currentUser;
    if (usuario != null) {
      await usuario.verifyBeforeUpdateEmail(nuevoCorreo);
    }
  } on FirebaseAuthException catch (e) {
    throw Exception(e.message);
  }
}

  String _traducirErrorDeAutenticacion(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Correo inválido';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos';
      case 'too-many-requests':
        return 'Demasiados intentos, espera un momento';
      default:
        return 'Error al iniciar sesión';
    }
  }
}
