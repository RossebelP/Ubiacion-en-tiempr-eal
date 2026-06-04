import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../repositories/user_repository.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthService authService,
    required UserRepository userRepository,
  })  : _authService = authService,
        _userRepository = userRepository {
    _subscription = _authService.authStateChanges(_userRepository).listen((user) {
      currentUser = user;
      initialized = true;
      notifyListeners();
    });
  }

  final AuthService _authService;
  final UserRepository _userRepository;
  StreamSubscription<AppUser?>? _subscription;

  AppUser? currentUser;
  bool initialized = false;
  bool loading = false;
  String? errorMessage;

  bool get isSignedIn => currentUser != null;

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return _runAuthAction(() async {
      final user = await _authService.register(name: name, email: email, password: password);
      await _userRepository.saveUser(user);
      currentUser = user;
    });
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    return _runAuthAction(() async {
      currentUser = await _authService.signIn(email: email, password: password);
    });
  }

  Future<void> signOut() async {
    await _authService.signOut();
    currentUser = null;
    notifyListeners();
  }

  Future<bool> _runAuthAction(Future<void> Function() action) async {
    loading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } catch (error) {
      errorMessage = _friendlyError(error);
      return false;
    } finally {
      loading = false;
      initialized = true;
      notifyListeners();
    }
  }

  String _friendlyError(Object error) {
    if (error is firebase_auth.FirebaseAuthException) {
      return switch (error.code) {
        'operation-not-allowed' =>
          'Activa Email/Password en Firebase Console: Authentication > Sign-in method > Email/Password.',
        'email-already-in-use' => 'Ese correo ya esta registrado. Inicia sesion o usa otro correo.',
        'invalid-email' => 'El correo no tiene un formato valido.',
        'weak-password' => 'La contrasena es muy debil. Usa al menos 6 caracteres.',
        'user-not-found' => 'No existe una cuenta con ese correo.',
        'wrong-password' || 'invalid-credential' => 'Correo o contrasena incorrectos.',
        'network-request-failed' => 'No hay conexion estable con Firebase.',
        _ => error.message ?? 'Firebase Authentication devolvio un error: ${error.code}',
      };
    }

    return error.toString();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
