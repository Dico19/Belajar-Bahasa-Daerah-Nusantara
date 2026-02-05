import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../services/user_bootstrap.dart';

import 'login_page.dart';
import 'app_shell.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    final bootstrap = context.read<UserBootstrap>();

    return StreamBuilder<User?>(
      stream: auth.authState(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        final user = snap.data;
        if (user == null) return const LoginPage();

        return FutureBuilder(
          future: bootstrap.ensureUserDoc(user),
          builder: (context, s) {
            if (s.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                  body: Center(child: CircularProgressIndicator()));
            }
            if (s.hasError) {
              return Scaffold(
                body: Center(
                  child: Text('Bootstrap error: ${s.error}'),
                ),
              );
            }
            return const AppShell();
          },
        );
      },
    );
  }
}
