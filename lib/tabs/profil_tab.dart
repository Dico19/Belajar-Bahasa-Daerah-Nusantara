import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../services/firestore_service.dart';
import '../services/auth_service.dart';

class ProfilTab extends StatelessWidget {
  const ProfilTab({super.key});

  int _toInt(dynamic v, {int fallback = 0}) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? fallback;
  }

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();
    final auth = context.read<AuthService>();
    final user = FirebaseAuth.instance.currentUser;

    // ✅ aman kalau belum login
    if (user == null) {
      return const SafeArea(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return SafeArea(
      child: StreamBuilder(
        stream: fs.watchUser(user.uid),
        builder: (context, snap) {
          final data = snap.data?.data() ?? <String, dynamic>{};

          final name = (data['name'] ?? user.displayName ?? 'User').toString();
          final email = (data['email'] ?? user.email ?? '').toString();
          final xp = _toInt(data['xp']);
          final streak = _toInt(data['streak']);
          final langId = (data['selectedLanguageId'] ?? 'jawa').toString();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Header profile card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                    colors: [Colors.green.shade700, Colors.green.shade400],
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white24,
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Stats
              Row(
                children: [
                  Expanded(child: _MiniStat(title: 'XP', value: '$xp')),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _MiniStat(title: 'Streak', value: '$streak hari')),
                ],
              ),
              const SizedBox(height: 10),
              _MiniStat(title: 'Bahasa aktif', value: langId),

              const SizedBox(height: 16),

              // Logout
              Card(
                child: ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  title: const Text(
                    'Logout',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                  subtitle: Text(
                    'Keluar dari akun kamu',
                    style: TextStyle(color: Colors.black.withOpacity(0.65)),
                  ),
                  onTap: () async {
                    await auth.logout(); // ✅ logout google + firebase
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String title;
  final String value;

  const _MiniStat({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.black.withOpacity(0.55),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
