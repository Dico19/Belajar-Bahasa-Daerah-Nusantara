import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/firestore_service.dart';

class KamusTab extends StatefulWidget {
  const KamusTab({super.key});

  @override
  State<KamusTab> createState() => _KamusTabState();
}

class _KamusTabState extends State<KamusTab> {
  final FirestoreService fs = FirestoreService();
  final TextEditingController q = TextEditingController();

  bool loading = false;
  List<Map<String, dynamic>> results = [];

  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  Future<void> _search(String langId) async {
    final query = q.text.trim();
    if (query.isEmpty) {
      setState(() => results = []);
      return;
    }

    setState(() => loading = true);
    try {
      final r = await fs.searchPhrasesByIndo(langId: langId, query: query);
      if (!mounted) return;
      setState(() {
        results = r;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mencari. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // ✅ aman kalau belum login (atau AuthGate belum selesai)
    if (user == null) {
      return const SafeArea(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    const green = Color(0xFF16A34A);

    return SafeArea(
      child: StreamBuilder(
        stream: fs.watchUser(user.uid),
        builder: (context, snap) {
          final langId =
              (snap.data?.data()?['selectedLanguageId'] ?? 'jawa').toString();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            children: [
              _KamusHeader(
                langId: langId,
                title: 'Kamus',
                subtitle:
                    'Cari terjemahan dari Bahasa Indonesia ke bahasa aktif.',
              ),
              const SizedBox(height: 14),

              // ✅ Search box premium
              _SearchBox(
                green: green,
                controller: q,
                loading: loading,
                onClear: () {
                  q.clear();
                  setState(() => results = []);
                },
                onSearch: () => _search(langId),
                onChanged: () => setState(() {}),
                onSubmitted: () => _search(langId),
              ),

              const SizedBox(height: 10),
              if (loading) const LinearProgressIndicator(),
              const SizedBox(height: 10),

              // ✅ Hint card (ketika kosong)
              if (!loading && results.isEmpty)
                _HintCard(
                  green: green,
                  title: 'Mulai cari kata',
                  desc:
                      'Ketik kata bahasa Indonesia untuk mencari terjemahan ($langId).',
                ),

              // ✅ Results modern
              ...results.map((e) {
                final indo = (e['indo'] ?? '').toString();
                final local = fs.resolveLocalText(e);

                final exampleIndo = (e['exampleIndo'] ?? '').toString();
                final exampleText = (e['exampleText'] ?? '').toString();

                return _ResultCard(
                  green: green,
                  indo: indo,
                  local: local,
                  exampleIndo: exampleIndo,
                  exampleText: exampleText,
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

// =========================
// UI Widgets (Kamus)
// =========================

class _KamusHeader extends StatelessWidget {
  final String langId;
  final String title;
  final String subtitle;

  const _KamusHeader({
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
                const Icon(Icons.search_rounded, color: Colors.white, size: 26),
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

class _SearchBox extends StatelessWidget {
  final Color green;
  final TextEditingController controller;
  final bool loading;
  final VoidCallback onSearch;
  final VoidCallback onClear;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  const _SearchBox({
    required this.green,
    required this.controller,
    required this.loading,
    required this.onSearch,
    required this.onClear,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final hasText = controller.text.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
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
              color: green.withOpacity(0.10),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.search_rounded, color: green),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.search,
              onChanged: (_) => onChanged(),
              onSubmitted: (_) => onSubmitted(),
              decoration: InputDecoration(
                hintText: 'Contoh: selamat pagi',
                hintStyle: TextStyle(
                  color: Colors.black.withOpacity(0.40),
                  fontWeight: FontWeight.w600,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          if (hasText)
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.close_rounded),
              onPressed: loading ? null : onClear,
            ),
          const SizedBox(width: 2),
          FilledButton(
            onPressed: loading ? null : onSearch,
            style: FilledButton.styleFrom(
              backgroundColor: green,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Icon(Icons.send_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}

class _HintCard extends StatelessWidget {
  final Color green;
  final String title;
  final String desc;

  const _HintCard({
    required this.green,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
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
            child:
                const Icon(Icons.menu_book_rounded, color: Color(0xFF16A34A)),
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

class _ResultCard extends StatelessWidget {
  final Color green;
  final String indo;
  final String local;
  final String exampleIndo;
  final String exampleText;

  const _ResultCard({
    required this.green,
    required this.indo,
    required this.local,
    required this.exampleIndo,
    required this.exampleText,
  });

  @override
  Widget build(BuildContext context) {
    final hasExample =
        exampleIndo.trim().isNotEmpty || exampleText.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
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
            // Indo title
            Text(
              indo,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),

            // Local translation highlight
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: green.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: green.withOpacity(0.18)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: green.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.translate_rounded,
                        color: Color(0xFF16A34A), size: 16),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      local,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (hasExample) ...[
              const SizedBox(height: 12),
              Text(
                'Contoh',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Colors.black.withOpacity(0.65),
                ),
              ),
              const SizedBox(height: 6),
              if (exampleIndo.trim().isNotEmpty)
                _ExampleLine(
                  emoji: '🇮🇩',
                  text: exampleIndo,
                ),
              if (exampleText.trim().isNotEmpty)
                _ExampleLine(
                  emoji: '🗣️',
                  text: exampleText,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExampleLine extends StatelessWidget {
  final String emoji;
  final String text;

  const _ExampleLine({
    required this.emoji,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        '$emoji $text',
        style: TextStyle(
          color: Colors.black.withOpacity(0.62),
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
      ),
    );
  }
}
