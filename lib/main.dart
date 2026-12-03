import 'package:aut_cse464_class_project/firebase_options.dart';
import 'package:aut_cse464_class_project/provider/counter_provider.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:aut_cse464_class_project/screens/main_app_home.dart';
import 'package:aut_cse464_class_project/screens/sign_in_page.dart';
import 'package:aut_cse464_class_project/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const useEmulator = bool.fromEnvironment(
    'USE_FIRESTORE_EMULATOR',
    defaultValue: false,
  );
  final FirebaseApp app;
  if (useEmulator) {
    const demoProjectId = 'demo-flutter-bonus-2220067';
    // Web OAuth popups need an authDomain even in the emulator. On Windows,
    // FlutterFire also needs the default app before loading Firestore.
    app =
        kIsWeb || defaultTargetPlatform == TargetPlatform.windows
            ? await Firebase.initializeApp(
              name: kIsWeb ? demoProjectId : null,
              options: const FirebaseOptions(
                apiKey: 'ADemoProjectApiKey000000000000000000000',
                appId: '1:1:web:1',
                messagingSenderId: '1',
                projectId: demoProjectId,
                authDomain: '$demoProjectId.firebaseapp.com',
              ),
            )
            : await Firebase.initializeApp(demoProjectId: demoProjectId);
  } else {
    app = await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  final firestore = FirebaseFirestore.instanceFor(app: app);
  final auth = FirebaseAuth.instanceFor(app: app);
  if (useEmulator) {
    const host = String.fromEnvironment(
      'FIRESTORE_EMULATOR_HOST',
      defaultValue: 'localhost',
    );
    firestore.useFirestoreEmulator(
      host,
      const int.fromEnvironment('FIRESTORE_EMULATOR_PORT', defaultValue: 8080),
    );
    await auth.useAuthEmulator(
      host,
      const int.fromEnvironment(
        'FIREBASE_AUTH_EMULATOR_PORT',
        defaultValue: 9099,
      ),
    );
  }

  runApp(
    IUBApp(
      firestore: firestore,
      auth: AuthService(auth, useEmulator: useEmulator),
    ),
  );
}

class IUBApp extends StatelessWidget {
  const IUBApp({super.key, required this.firestore, required this.auth});

  final FirebaseFirestore firestore;
  final AuthService auth;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: auth.authState,
      builder: (context, snapshot) {
        final uid = snapshot.data?.uid;
        final app = MaterialApp(
          key: ValueKey(uid),
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
            primaryColor: Colors.pink,
          ),
          home: switch (snapshot.connectionState) {
            ConnectionState.waiting => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
            _ when snapshot.hasError => const Scaffold(
              body: Center(
                child: Text('Could not check your sign-in session.'),
              ),
            ),
            _ when uid == null => SignInPage(auth: auth),
            _ => MainAppHome(onSignOut: auth.signOut),
          },
        );
        if (uid == null) return app;
        return MultiProvider(
          key: ValueKey(uid),
          providers: [
            Provider(
              create:
                  (context) => StudentManagementProvider(firestore, uid: uid),
            ),
            ChangeNotifierProvider(create: (context) => CounterProvider()),
          ],
          child: app,
        );
      },
    );
  }
}
