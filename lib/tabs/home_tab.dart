import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/firestore_service.dart';
import '../pages/lesson_detail_page.dart';
import '../pages/quiz_player_page.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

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
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const SafeArea(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    const green = Color(0xFF16A34A);

    return SafeArea(
      child: StreamBuilder(
        stream: fs.watchUser(user.uid),
        builder: (context, userSnap) {
          final userData = userSnap.data?.data() ?? <String, dynamic>{};

          final selectedLangId =
              (userData['selectedLanguageId'] ?? 'jawa').toString();

          final xp = _toInt(userData['xp']);
          final streak = _toInt(userData['streak']);

          final name =
              (userData['name'] ?? user.displayName ?? 'User').toString();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            children: [
              _PremiumHeader(name: name, xp: xp, streak: streak),
              const SizedBox(height: 16),

              const Text(
                'Pilih Bahasa',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),

              // ✅ Chips bahasa (modern)
              StreamBuilder(
                stream: fs.watchLanguages(),
                builder: (context, snap) {
                  final docs = snap.data?.docs ?? [];

                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LinearProgressIndicator();
                  }

                  if (docs.isEmpty) {
                    return const Text('Belum ada data bahasa di Firestore.');
                  }

                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: docs.map((d) {
                      final data = d.data();
                      final id = d.id;

                      final label =
                          (data['shortName'] ?? data['name'] ?? id).toString();
                      final active = id == selectedLangId;

                      return _ModernChoiceChip(
                        label: label,
                        selected: active,
                        onTap: () => fs.setSelectedLanguage(user.uid, id),
                      );
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 18),

              // ✅ Continue learning card
              FutureBuilder<Map<String, dynamic>?>(
                future: fs.getLatestProgress(user.uid),
                builder: (context, progSnap) {
                  if (progSnap.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: LinearProgressIndicator(),
                    );
                  }

                  final p = progSnap.data;
                  if (p == null) {
                    return _ModernActionCard(
                      accent: green,
                      title: 'Mulai Belajar',
                      subtitle:
                          'Buka tab Materi, pilih topik, lalu mulai belajar.',
                      icon: Icons.play_arrow_rounded,
                      onTap: () {},
                    );
                  }

                  final topicId = (p['topicId'] ?? '').toString();
                  final langId = (p['languageId'] ?? selectedLangId).toString();
                  final topicTitle = (p['topicTitle'] ?? topicId).toString();

                  return _ModernActionCard(
                    accent: green,
                    title: 'Lanjutkan Belajar',
                    subtitle: 'Bahasa: $langId • Topik: $topicTitle',
                    icon: Icons.history_rounded,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LessonDetailPage(
                            langId: langId,
                            topicId: topicId,
                            topicTitle: topicTitle,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 12),

              _ModernActionCard(
                accent: green,
                title: 'Latihan Kuis Cepat (MCQ)',
                subtitle: 'Kuis otomatis dari phrases untuk bahasa aktif.',
                icon: Icons.quiz_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizPlayerPage(
                        langId: selectedLangId,
                        topicId: 'sapaan',
                        topicTitle: 'Sapaan',
                        quizType: 'mcq',
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

// =========================
// UI Widgets (Home)
// =========================

class _PremiumHeader extends StatelessWidget {
  final String name;
  final int xp;
  final int streak;

  const _PremiumHeader({
    required this.name,
    required this.xp,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [
            green.withOpacity(0.92),
            const Color(0xFF22C55E).withOpacity(0.85),
            const Color(0xFF4ADE80).withOpacity(0.70),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: green.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.25)),
            ),
            child:
                const Icon(Icons.school_rounded, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, $name 👋',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MiniPill(
                      icon: Icons.bolt_rounded,
                      text: 'XP $xp',
                    ),
                    _MiniPill(
                      icon: Icons.local_fire_department_rounded,
                      text: 'Streak $streak hari',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MiniPill({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModernChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModernChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? green.withOpacity(0.12) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? green.withOpacity(0.38)
                : Colors.black.withOpacity(0.08),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: green.withOpacity(0.10),
                    blurRadius: 14,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check_rounded, size: 18, color: green),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: selected ? green : Colors.black.withOpacity(0.78),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModernActionCard extends StatelessWidget {
  final Color accent;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ModernActionCard({
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.black.withOpacity(0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent.withOpacity(0.10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.black.withOpacity(0.55),
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: Colors.black.withOpacity(0.35)),
          ],
        ),
      ),
    );
  }
}
