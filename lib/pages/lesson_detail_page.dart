import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/firestore_service.dart';

class LessonDetailPage extends StatefulWidget {
  final String langId;
  final String topicId;
  final String topicTitle;

  const LessonDetailPage({
    super.key,
    required this.langId,
    required this.topicId,
    required this.topicTitle,
  });

  @override
  State<LessonDetailPage> createState() => _LessonDetailPageState();
}

class _LessonDetailPageState extends State<LessonDetailPage> {
  final FirestoreService fs = FirestoreService();

  int _index = 0;
  bool _loadingProgress = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    // ambil progress spesifik topic ini
    final p = await fs.getProgress(
      uid: uid,
      langId: widget.langId,
      topicId: widget.topicId,
    );

    int idx = 0;
    if (p != null) {
      final lastIndex = p['lastIndex'];
      if (lastIndex is int) idx = lastIndex;
      if (lastIndex is num) idx = lastIndex.toInt();
    }

    if (!mounted) return;
    setState(() {
      _index = idx;
      _loadingProgress = false;
    });
  }

  Future<void> _saveProgress(int idx) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await fs.saveProgress(
      uid: uid,
      langId: widget.langId,
      topicId: widget.topicId,
      lastIndex: idx,
    );
  }

  Future<void> _finishStudy() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await fs.awardXpAndStreak(uid: uid, xpGained: 15);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.topicTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_added_rounded),
            onPressed: () async {
              await _saveProgress(_index);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Progress tersimpan ✅')),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: _loadingProgress
            ? const Center(child: CircularProgressIndicator())
            : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: fs.watchPhrases(
                  langId: widget.langId,
                  topicId: widget.topicId,
                ),
                builder: (context, snap) {
                  if (snap.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Error: ${snap.error}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snap.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Center(
                      child: Text('Belum ada data phrases untuk topik ini.'),
                    );
                  }

                  final safeIndex = _index.clamp(0, docs.length - 1);
                  final doc = docs[safeIndex];
                  final data = doc.data();
                  final phraseId = doc.id;

                  final indo = (data['indo'] ?? '').toString();
                  final local = fs.resolveLocalText(data);
                  final pronounce = (data['pronounce'] ?? '').toString();
                  final exampleIndo = (data['exampleIndo'] ?? '').toString();
                  final exampleText = (data['exampleText'] ?? '').toString();
                  final audioUrl = data['audioUrl']?.toString();

                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ProgressBar(
                            current: safeIndex + 1, total: docs.length),
                        const SizedBox(height: 14),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  indo.isEmpty ? '(kosong)' : indo,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  local.isEmpty
                                      ? '(terjemahan belum ada)'
                                      : local,
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black.withOpacity(0.75),
                                  ),
                                ),
                                if (pronounce.trim().isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      const Icon(
                                          Icons.record_voice_over_rounded,
                                          size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          pronounce,
                                          style: TextStyle(
                                            color:
                                                Colors.black.withOpacity(0.6),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (exampleIndo.trim().isNotEmpty ||
                                    exampleText.trim().isNotEmpty) ...[
                                  const SizedBox(height: 14),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (exampleIndo.trim().isNotEmpty)
                                          Text('🇮🇩 $exampleIndo',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700)),
                                        if (exampleText.trim().isNotEmpty) ...[
                                          const SizedBox(height: 6),
                                          Text('🗣️ $exampleText',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700)),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                                if (audioUrl != null &&
                                    audioUrl.trim().isNotEmpty) ...[
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      const Icon(Icons.audiotrack_rounded,
                                          color: Color(0xFF16A34A)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Audio tersedia: ${audioUrl.trim()}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.chevron_left_rounded),
                                label: const Text('Prev'),
                                onPressed: safeIndex <= 0
                                    ? null
                                    : () async {
                                        final next = safeIndex - 1;
                                        setState(() => _index = next);
                                        await _saveProgress(next);
                                      },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton.icon(
                                icon: Icon(
                                  safeIndex >= docs.length - 1
                                      ? Icons.check_rounded
                                      : Icons.chevron_right_rounded,
                                ),
                                label: Text(
                                  safeIndex >= docs.length - 1
                                      ? 'Selesai'
                                      : 'Next',
                                ),
                                onPressed: () async {
                                  if (safeIndex >= docs.length - 1) {
                                    await _finishStudy();
                                    await _saveProgress(safeIndex);
                                    if (!mounted) return;
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Belajar selesai! XP & streak bertambah ✅'),
                                      ),
                                    );
                                  } else {
                                    final next = safeIndex + 1;
                                    setState(() => _index = next);
                                    await _saveProgress(next);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.tonalIcon(
                            icon: const Icon(Icons.favorite_rounded),
                            label: const Text('Simpan ke Favorit'),
                            onPressed: () async {
                              final uid =
                                  FirebaseAuth.instance.currentUser!.uid;

                              await fs.addFavorite(
                                uid: uid,
                                phraseId: phraseId,
                                langId: widget.langId,
                                topicId: widget.topicId,
                                indo: indo,
                                text: local,
                              );

                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Ditambahkan ke favorit ✅')),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final int current;
  final int total;
  const _ProgressBar({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    final v = total == 0 ? 0.0 : (current / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$current / $total',
            style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(value: v, minHeight: 10),
        ),
      ],
    );
  }
}
