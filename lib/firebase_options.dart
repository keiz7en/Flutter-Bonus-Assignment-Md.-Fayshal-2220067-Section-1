import 'package:firebase_core/firebase_core.dart';

// Cloud setup: replace this placeholder by running `flutterfire configure`.
// The Firestore Emulator does not need any cloud project configuration.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform =>
      throw UnsupportedError(
        'Run flutterfire configure to enable cloud mode, or use the emulator.',
      );
}
