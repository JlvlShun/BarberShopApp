import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
// o, más ligero:
import 'package:flutter/widgets.dart';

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
