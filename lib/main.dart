import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'app_theme.dart';

import 'services/auth_service.dart';
import 'services/user_bootstrap.dart';
import 'services/firestore_service.dart';
import 'services/theme_controller.dart';

import 'pages/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<UserBootstrap>(create: (_) => UserBootstrap()),
        Provider<FirestoreService>(create: (_) => FirestoreService()),

        // ✅ Theme global (Mode Gelap)
        ChangeNotifierProvider<ThemeController>(
          create: (_) => ThemeController(),
        ),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'NusaLingo',

            // ✅ Light & Dark Theme
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),

            // ✅ ini yang bikin mode gelap beneran ngikut semua halaman
            themeMode: theme.mode,

            home: const AuthGate(),
          );
        },
      ),
    );
  }
}
