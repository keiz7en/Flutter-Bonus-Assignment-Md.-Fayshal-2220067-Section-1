import 'package:aut_cse464_class_project/firebase_options.dart';
import 'package:aut_cse464_class_project/provider/counter_provider.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:aut_cse464_class_project/screens/main_app_home.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const useEmulator = bool.fromEnvironment(
    'USE_FIRESTORE_EMULATOR',
    defaultValue: true,
  );
  final FirebaseFirestore firestore;
  if (useEmulator) {
    final app = await Firebase.initializeApp(
      demoProjectId: 'demo-flutter-bonus-2220067',
    );
    firestore = FirebaseFirestore.instanceFor(app: app);
    firestore.useFirestoreEmulator(
      const String.fromEnvironment(
        'FIRESTORE_EMULATOR_HOST',
        defaultValue: 'localhost',
      ),
      8080,
    );
  } else {
    final app = await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firestore = FirebaseFirestore.instanceFor(app: app);
  }

  runApp(IUBApp(firestore: firestore));
}

class IUBApp extends StatelessWidget {
  const IUBApp({super.key, required this.firestore});

  final FirebaseFirestore firestore;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (context) => StudentManagementProvider(firestore)),
        ChangeNotifierProvider(create: (context) => CounterProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
          primaryColor: Colors.pink,
        ),
        home: const MainAppHome(),
      ),
    );
  }
}
