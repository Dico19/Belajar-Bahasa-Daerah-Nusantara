import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class QuizPlayerPage extends StatefulWidget {
  final String langId;
  final String topicId;
  final String topicTitle;
  final String quizType; // mcq | guess | match

  const QuizPlayerPage({
    super.key,
    required this.langId,
    required this.topicId,
    required this.topicTitle,
    required this.quizType,
  });

  @override
  State<QuizPlayerPage> createState() => _QuizPlayerPageState();
}

class _QuizPlayerPageState extends State<QuizPlayerPage> {
  bool _loading = true;

  /// tiap item berisi data phrase + id
  List<Map<String, dynamic>> _bank = [];

  int _index = 0;
  int _correct = 0;

  // mcq
  String? _selected;

  // guess
  final TextEditingController _guess = TextEditingController();

  // match
  final Map<String, String> _match = {}; // left(indo) -> chosen(local)
  final Map<int, List<MapEntry<String, String>>> _matchPairsCache = {};
  final Map<int, List<String>> _matchRightsCache = {};

  // anti double count skor
  final Map<int, bool> _answeredResult = {}; // questionIndex -> benar/salah

  @override
  void initState() {
    super.initState();
    _loadBank();
  }

  @override
  void dispose() {
    _guess.dispose();
    super.dispose();
  }

  /// resolver teks lokal (aman walau field beda-beda)
  String _resolveLocalText(Map<String, dynamic> data) {
    // paling umum: "text"
    final a = (data['text'] ?? '').toString().trim();
    if (a.isNotEmpty) return a;

    // alternatif: "local"
    final b = (data['local'] ?? '').toString().trim();
    if (b.isNotEmpty) return b;

    // alternatif: "translations" map {jawa: "..."}
    final tr = data['translations'];
    if (tr is Map) {
      final v = (tr[widget.langId] ?? '').toString().trim();
      if (v.isNotEmpty) return v;
    }

    // alternatif: pakai field sesuai langId
    final c = (data[widget.langId] ?? '').toString().trim();
    if (c.isNotEmpty) return c;

    return '';
  }

  Future<void> _loadBank() async {
    try {
      final q = await FirebaseFirestore.instance
          .collection('phrases')
          .where('languageId', isEqualTo: widget.langId)
          .where('topicId', isEqualTo: widget.topicId)
          .orderBy('level')
          .limit(200)
          .get();

      final raw = q.docs.map((d) {
        final m = Map<String, dynamic>.from(d.data());
        m['_id'] = d.id;
        return m;
      }).toList();

      final clean = raw.where((e) {
        final indo = (e['indo'] ?? '').toString().trim();
        final local = _resolveLocalText(e).trim();
        return indo.isNotEmpty && local.isNotEmpty;
      }).toList();

      clean.shuffle();

      setState(() {
        _bank = clean.take(20).toList(); // max 20 soal
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _bank = [];
        _loading = false;
      });
    }
  }

  void _resetPerQuestion() {
    _selected = null;
    _guess.text = '';
    _match.clear();
  }

  List<String> _mcqOptions(int correctIndex) {
    final rand = Random();
    final correct = _resolveLocalText(_bank[correctIndex]).trim();

    final options = <String>{correct};
    while (options.length < 4 && options.length < _bank.length) {
      final pick = _resolveLocalText(_bank[rand.nextInt(_bank.length)]).trim();
      if (pick.isNotEmpty) options.add(pick);
    }

    final list = options.toList()..shuffle();
    return list;
  }

  bool _checkMcqOrGuess(String correctLocal) {
    final correct = correctLocal.trim().toLowerCase();
    if (widget.quizType == 'mcq') {
      return (_selected ?? '').trim().toLowerCase() == correct;
    }
    if (widget.quizType == 'guess') {
      return _guess.text.trim().toLowerCase() == correct;
    }
    return false;
  }

  List<MapEntry<String, String>> _getMatchPairsForIndex(int idx) {
    // cache biar tidak berubah-ubah saat rebuild
    if (_matchPairsCache.containsKey(idx)) return _matchPairsCache[idx]!;

    final rand = Random();
    final list = <MapEntry<String, String>>[];

    // ambil 4 dari bank (mulai idx)
    for (int i = idx; i < min(idx + 4, _bank.length); i++) {
      final indo = (_bank[i]['indo'] ?? '').toString().trim();
      final local = _resolveLocalText(_bank[i]).trim();
      if (indo.isNotEmpty && local.isNotEmpty) {
        list.add(MapEntry(indo, local));
      }
    }

    // kalau kurang, ambil random sampai 4
    while (list.length < 4 && list.length < _bank.length) {
      final it = _bank[rand.nextInt(_bank.length)];
      final indo = (it['indo'] ?? '').toString().trim();
      final local = _resolveLocalText(it).trim();
      if (indo.isNotEmpty &&
          local.isNotEmpty &&
          !list.any((e) => e.key == indo)) {
        list.add(MapEntry(indo, local));
      }
    }

    _matchPairsCache[idx] = list;

    // rights cache juga
    final rights = list.map((e) => e.value).toList()..shuffle();
    _matchRightsCache[idx] = rights;

    return list;
  }

  bool _checkMatchAll(int idx) {
    final pairs = _getMatchPairsForIndex(idx);
    for (final p in pairs) {
      final chosen = (_match[p.key] ?? '').trim().toLowerCase();
      final real = p.value.trim().toLowerCase();
      if (chosen.isEmpty || chosen != real) return false;
    }
    return true;
  }

  Future<void> _applyScoreForCurrentQuestion() async {
    // jangan double count kalau user back/next
    if (_answeredResult.containsKey(_index)) return;

    final item = _bank[_index];
    final correctLocal = _resolveLocalText(item).trim();

    bool ok = false;
    if (widget.quizType == 'match') {
      ok = _checkMatchAll(_index);
    } else {
      ok = _checkMcqOrGuess(correctLocal);
    }

    _answeredResult[_index] = ok;
    if (ok) _correct++;
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  String _yesterdayKey() {
    final d = DateTime.now().subtract(const Duration(days: 1));
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _finishQuiz() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final total = _bank.length;
    final score = total == 0 ? 0 : ((_correct * 100) / total).round();

    // XP: 10 per benar + bonus 20 jika >=80
    int xp = _correct * 10;
    if (score >= 80) xp += 20;

    final userRef = FirebaseFirestore.instance.collection('users').doc(uid);

    // 1) simpan attempt
    await userRef.collection('quiz_attempts').add({
      'languageId': widget.langId,
      'topicId': widget.topicId,
      'quizType': widget.quizType,
      'score': score,
      'correct': _correct,
      'total': total,
      'xpGained': xp,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 2) update xp + streak aman (harian)
    final today = _todayKey();
    final yesterday = _yesterdayKey();

    await FirebaseFirestore.instance.runTransaction((tx) async {
      final snap = await tx.get(userRef);
      final data = snap.data() ?? {};

      final currentXp = (data['xp'] ?? 0);
      final currentStreak = (data['streak'] ?? 0);
      final lastStudy = (data['lastStudyDate'] ?? '').toString();

      int newStreak = currentStreak is int ? currentStreak : 0;

      if (lastStudy == today) {
        // streak tidak berubah
      } else if (lastStudy == yesterday) {
        newStreak = newStreak + 1;
      } else {
        newStreak = 1;
      }

      tx.set(
        userRef,
        {
          'xp': FieldValue.increment(xp),
          'streak': newStreak,
          'lastStudyDate': today,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    });

    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kuis selesai! Score $score • XP +$xp ✅')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title =
        'Kuis ${widget.quizType.toUpperCase()} • ${widget.topicTitle}';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : (_bank.length < 4
                ? const Center(
                    child: Text(
                        'Data belum cukup untuk kuis (minimal 4 phrase valid).'),
                  )
                : Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _TopBar(
                          index: _index + 1,
                          total: _bank.length,
                          correct: _correct,
                        ),
                        const SizedBox(height: 14),
                        Expanded(child: _buildQuestion()),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.chevron_left_rounded),
                                label: const Text('Prev'),
                                onPressed: _index == 0
                                    ? null
                                    : () {
                                        setState(() {
                                          _index--;
                                          _resetPerQuestion();
                                        });
                                      },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton.icon(
                                icon: Icon(_index == _bank.length - 1
                                    ? Icons.check_rounded
                                    : Icons.chevron_right_rounded),
                                label: Text(_index == _bank.length - 1
                                    ? 'Selesai'
                                    : 'Next'),
                                onPressed: () async {
                                  // kunci skor 1x per soal
                                  await _applyScoreForCurrentQuestion();

                                  if (_index == _bank.length - 1) {
                                    await _finishQuiz();
                                  } else {
                                    setState(() {
                                      _index++;
                                      _resetPerQuestion();
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )),
      ),
    );
  }

  Widget _buildQuestion() {
    final item = _bank[_index];
    final indo = (item['indo'] ?? '').toString();
    final correctLocal = _resolveLocalText(item).trim();

    if (widget.quizType == 'mcq') {
      final options = _mcqOptions(_index);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Apa arti: "$indo" ?',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              children: options.map((c) {
                final selected = _selected == c;
                return Card(
                  child: ListTile(
                    title: Text(c,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    trailing: selected
                        ? const Icon(Icons.check_circle_rounded)
                        : const Icon(Icons.circle_outlined),
                    onTap: () => setState(() => _selected = c),
                  ),
                );
              }).toList(),
            ),
          ),
          // NOTE: jangan tampilkan jawaban benar (biar kuis beneran)
          if (correctLocal.isEmpty)
            Text('⚠️ Phrase ini belum punya terjemahan.',
                style: TextStyle(color: Colors.black.withOpacity(0.45))),
        ],
      );
    }

    if (widget.quizType == 'guess') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Tulis terjemahan untuk: "$indo"',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _guess,
            decoration: const InputDecoration(
              labelText: 'Jawaban kamu',
              prefixIcon: Icon(Icons.edit_rounded),
            ),
          ),
          const SizedBox(height: 8),
          Text('Catatan: dicek sama persis (abaikan huruf besar-kecil).',
              style: TextStyle(color: Colors.black.withOpacity(0.55))),
          const Spacer(),
        ],
      );
    }

    // match
    return _buildMatch();
  }

  Widget _buildMatch() {
    final pairs = _getMatchPairsForIndex(_index);
    final rights =
        _matchRightsCache[_index] ?? pairs.map((e) => e.value).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text('Cocokkan kata (pilih terjemahan yang tepat)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            children: pairs.map((p) {
              final left = p.key;
              final selected = _match[left];

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(left,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 10),
                      DropdownButton<String>(
                        value: selected,
                        hint: const Text('Pilih'),
                        items: rights
                            .map((opt) =>
                                DropdownMenuItem(value: opt, child: Text(opt)))
                            .toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          setState(() => _match[left] = v);
                        },
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Text('Tip: 1 poin kalau semua pasangan benar.',
            style: TextStyle(color: Colors.black.withOpacity(0.55))),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  final int index;
  final int total;
  final int correct;

  const _TopBar({
    required this.index,
    required this.total,
    required this.correct,
  });

  @override
  Widget build(BuildContext context) {
    final v = total == 0 ? 0.0 : (index / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$index / $total • Benar: $correct',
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
