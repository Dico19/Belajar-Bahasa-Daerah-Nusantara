import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/firestore_service.dart';
import '../pages/quiz_player_page.dart';

class KuisTab extends StatelessWidget {
  const KuisTab({super.key});

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();
    final user = FirebaseAuth.instance.currentUser;

    // ✅ aman kalau belum login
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
          final selectedLangId =
              (userSnap.data?.data()?['selectedLanguageId'] ?? 'jawa')
                  .toString();

          return StreamBuilder(
            stream: fs.watchTopicsForLanguage(selectedLangId),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final topics = snap.data?.docs ?? [];

              if (topics.isEmpty) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                  children: const [
                    _QuizHeader(
                      langId: '—',
                      title: 'Kuis Latihan',
                      subtitle:
                          'Pilih topik, lalu pilih jenis kuis. XP & streak akan bertambah otomatis.',
                    ),
                    SizedBox(height: 12),
                    _EmptyCard(
                      title: 'Topik kuis belum tersedia',
                      desc: 'Tidak ada topik untuk kuis pada bahasa ini.',
                    ),
                  ],
                );
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                children: [
                  _QuizHeader(
                    langId: selectedLangId,
                    title: 'Kuis Latihan',
                    subtitle:
                        'Pilih topik, lalu pilih jenis kuis. XP & streak akan bertambah otomatis.',
                  ),
                  const SizedBox(height: 14),
                  ...topics.map((t) {
                    final data = t.data();
                    final topicId = t.id;
                    final title = (data['title'] ?? topicId).toString();
                    final desc = (data['description'] ?? '').toString();
                    final icon = (data['icon'] ?? '🎯').toString();

                    return _QuizTopicCard(
                      green: green,
                      icon: icon,
                      title: title,
                      desc: desc,
                      onMcq: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizPlayerPage(
                            langId: selectedLangId,
                            topicId: topicId,
                            topicTitle: title,
                            quizType: 'mcq',
                          ),
                        ),
                      ),
                      onGuess: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizPlayerPage(
                            langId: selectedLangId,
                            topicId: topicId,
                            topicTitle: title,
                            quizType: 'guess',
                          ),
                        ),
                      ),
                      onMatch: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizPlayerPage(
                            langId: selectedLangId,
                            topicId: topicId,
                            topicTitle: title,
                            quizType: 'match',
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

// =========================
// UI Widgets (Kuis)
// =========================

class _QuizHeader extends StatelessWidget {
  final String langId;
  final String title;
  final String subtitle;

  const _QuizHeader({
    required this.langId,
    required this.title,
    required this.subtitle,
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
            const Color(0xFF22C55E).withOpacity(0.82),
            const Color(0xFF4ADE80).withOpacity(0.65),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: green.withOpacity(0.16),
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
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.25)),
            ),
            child:
                const Icon(Icons.quiz_rounded, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                _LangPill(text: 'Bahasa aktif: $langId'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LangPill extends StatelessWidget {
  final String text;
  const _LangPill({required this.text});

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
          const Icon(Icons.language_rounded, color: Colors.white, size: 16),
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

class _EmptyCard extends StatelessWidget {
  final String title;
  final String desc;

  const _EmptyCard({required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
        color: green.withOpacity(0.05),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: green.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.info_outline_rounded,
                color: Color(0xFF16A34A)),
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
                  desc,
                  style: TextStyle(
                    color: Colors.black.withOpacity(0.65),
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizTopicCard extends StatelessWidget {
  final Color green;
  final String icon;
  final String title;
  final String desc;
  final VoidCallback onMcq;
  final VoidCallback onGuess;
  final VoidCallback onMatch;

  const _QuizTopicCard({
    required this.green,
    required this.icon,
    required this.title,
    required this.desc,
    required this.onMcq,
    required this.onGuess,
    required this.onMatch,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle =
        desc.trim().isEmpty ? 'Pilih jenis kuis untuk topik ini' : desc;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: green.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Text(icon, style: const TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.black.withOpacity(0.60),
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ✅ Buttons modern
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _QuizTypeButton(
                  green: green,
                  icon: Icons.checklist_rounded,
                  label: 'Pilihan Ganda',
                  onTap: onMcq,
                ),
                _QuizTypeButton(
                  green: green,
                  icon: Icons.help_outline_rounded,
                  label: 'Tebak Arti',
                  onTap: onGuess,
                ),
                _QuizTypeButton(
                  green: green,
                  icon: Icons.grid_view_rounded,
                  label: 'Cocokkan Kata',
                  onTap: onMatch,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizTypeButton extends StatelessWidget {
  final Color green;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuizTypeButton({
    required this.green,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: green.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: green.withOpacity(0.22)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: green, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
