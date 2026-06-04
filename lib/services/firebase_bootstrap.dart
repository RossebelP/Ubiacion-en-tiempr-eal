import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';

class FirebaseBootstrap {
  static Future<FirebaseBootstrapResult> initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      return const FirebaseBootstrapResult(
        initialized: true,
        message: 'Firebase conectado al proyecto ubicaciontienporeal.',
      );
    } on UnsupportedError catch (error) {
      return FirebaseBootstrapResult(
        initialized: false,
        message: 'Firebase no esta configurado para esta plataforma: $error',
      );
    } on FirebaseException catch (error) {
      return FirebaseBootstrapResult(
        initialized: false,
        message: 'Firebase no pudo iniciar: ${error.message ?? error.code}',
      );
    } catch (error) {
      return FirebaseBootstrapResult(
        initialized: false,
        message: 'Firebase no pudo iniciar: $error',
      );
    }
  }
}

class FirebaseBootstrapResult {
  const FirebaseBootstrapResult({
    required this.initialized,
    required this.message,
  });

  final bool initialized;
  final String message;
}
