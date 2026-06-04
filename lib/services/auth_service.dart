import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

import '../models/app_user.dart';
import '../repositories/user_repository.dart';

class AuthService {
  AuthService({required this.firebaseReady}) {
    if (!firebaseReady) {
      Future<void>.microtask(() => _demoAuthController.add(null));
    }
  }

  final bool firebaseReady;
  final _demoAuthController = StreamController<AppUser?>.broadcast();
  AppUser? _demoUser;

  Stream<AppUser?> authStateChanges(UserRepository userRepository) {
    if (!firebaseReady) {
      return _demoAuthController.stream;
    }

    return firebase_auth.FirebaseAuth.instance.authStateChanges().asyncMap((user) async {
      if (user == null) {
        return null;
      }

      return await userRepository.findById(user.uid) ??
          AppUser(
            id: user.uid,
            name: user.displayName ?? 'Pasajero',
            email: user.email ?? '',
          );
    });
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (!firebaseReady) {
      _demoUser = AppUser(id: 'demo-user', name: name, email: email);
      _demoAuthController.add(_demoUser);
      return _demoUser!;
    }

    final credential = await firebase_auth.FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user?.updateDisplayName(name);
    return AppUser(id: credential.user!.uid, name: name, email: email);
  }

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    if (!firebaseReady) {
      _demoUser = AppUser(id: 'demo-user', name: 'Pasajero Demo', email: email);
      _demoAuthController.add(_demoUser);
      return _demoUser!;
    }

    final credential = await firebase_auth.FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    return AppUser(
      id: user.uid,
      name: user.displayName ?? 'Pasajero',
      email: user.email ?? email,
    );
  }

  Future<void> signOut() async {
    if (!firebaseReady) {
      _demoUser = null;
      _demoAuthController.add(null);
      return;
    }

    await firebase_auth.FirebaseAuth.instance.signOut();
  }

  void dispose() {
    _demoAuthController.close();
  }
}
