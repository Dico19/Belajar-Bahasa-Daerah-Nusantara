import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // =========================
  // USERS
  // =========================
  Stream<DocumentSnapshot<Map<String, dynamic>>> watchUser(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  Future<void> setSelectedLanguage(String uid, String langId) async {
    await _db.collection('users').doc(uid).set({
      'selectedLanguageId': langId,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // =========================
  // PROGRESS
  // users/{uid}/progress/{langId_topicId}
  // =========================
  String _progressDocId(String langId, String topicId) => '${langId}_$topicId';

  Future<Map<String, dynamic>?> getProgress({
    required String uid,
    required String langId,
    required String topicId,
  }) async {
    final doc = await _db
        .collection('users')
        .doc(uid)
        .collection('progress')
        .doc(_progressDocId(langId, topicId))
        .get();

    return doc.data();
  }

  Future<Map<String, dynamic>?> getLatestProgress(String uid) async {
    final q = await _db
        .collection('users')
        .doc(uid)
        .collection('progress')
        .orderBy('updatedAt', descending: true)
        .limit(1)
        .get();

    if (q.docs.isEmpty) return null;
    return q.docs.first.data();
  }

  Future<void> saveProgress({
    required String uid,
    required String langId,
    required String topicId,
    required int lastIndex,
  }) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('progress')
        .doc(_progressDocId(langId, topicId))
        .set({
      'languageId': langId,
      'topicId': topicId,
      'lastIndex': lastIndex,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // =========================
  // XP + STREAK
  // =========================
  Future<void> awardXpAndStreak({
    required String uid,
    required int xpGained,
  }) async {
    final ref = _db.collection('users').doc(uid);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data() as Map<String, dynamic>? ?? {};

      final int xp = _toInt(data['xp']);
      final int streak = _toInt(data['streak']);
      final Timestamp? lastStudyAt = data['lastStudyAt'] as Timestamp?;

      final now = DateTime.now();
      int newStreak;

      if (lastStudyAt == null) {
        newStreak = 1;
      } else {
        final last = lastStudyAt.toDate();
        final lastDate = DateTime(last.year, last.month, last.day);
        final today = DateTime(now.year, now.month, now.day);
        final diff = today.difference(lastDate).inDays;

        if (diff == 0) {
          newStreak = streak;
        } else if (diff == 1) {
          newStreak = streak + 1;
        } else {
          newStreak = 1;
        }
      }

      tx.set(
        ref,
        {
          'xp': xp + xpGained,
          'streak': newStreak,
          'lastStudyAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    });
  }

  // =========================
  // LANGUAGES (TOP-LEVEL)
  // =========================
  Stream<QuerySnapshot<Map<String, dynamic>>> watchLanguages() {
    return _db
        .collection('languages')
        .where('isActive', isEqualTo: true)
        .orderBy('order')
        .snapshots();
  }

  // =========================
  // TOPICS (TOP-LEVEL)
  // topics: enabledLanguages arrayContains langId
  // =========================
  Stream<QuerySnapshot<Map<String, dynamic>>> watchTopicsForLanguage(
      String langId) {
    return _db
        .collection('topics')
        .where('isActive', isEqualTo: true)
        .where('enabledLanguages', arrayContains: langId)
        .orderBy('order')
        .snapshots();
  }

  // =========================
  // PHRASES (TOP-LEVEL)
  // phrases: languageId, topicId, indo, indoLower, text/local, level, ...
  // =========================
  Stream<QuerySnapshot<Map<String, dynamic>>> watchPhrases({
    required String langId,
    required String topicId,
  }) {
    return _db
        .collection('phrases')
        .where('languageId', isEqualTo: langId)
        .where('topicId', isEqualTo: topicId)
        .orderBy('level')
        .snapshots();
  }

  Future<List<Map<String, dynamic>>> getPhrasesOnce({
    required String langId,
    required String topicId,
    int limit = 200,
  }) async {
    final q = await _db
        .collection('phrases')
        .where('languageId', isEqualTo: langId)
        .where('topicId', isEqualTo: topicId)
        .orderBy('level')
        .limit(limit)
        .get();

    return q.docs.map((d) => d.data()).toList();
  }

  // Kamus: cari indoLower prefix
  Future<List<Map<String, dynamic>>> searchPhrasesByIndo({
    required String langId,
    required String query,
    int limit = 30,
  }) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];

    final snap = await _db
        .collection('phrases')
        .where('languageId', isEqualTo: langId)
        .orderBy('indoLower')
        .startAt([q])
        .endAt(['$q\uf8ff'])
        .limit(limit)
        .get();

    return snap.docs.map((d) => d.data()).toList();
  }

  // Resolver text lokal aman
  String resolveLocalText(Map<String, dynamic> data) {
    final t1 = (data['text'] ?? data['local'] ?? '').toString().trim();
    if (t1.isNotEmpty) return t1;

    final indo = (data['indo'] ?? '').toString().trim();
    if (indo.isNotEmpty && data.containsKey(indo)) {
      final v = (data[indo] ?? '').toString().trim();
      if (v.isNotEmpty) return v;
    }
    return '';
  }

  // =========================
  // QUIZ ATTEMPTS
  // users/{uid}/quiz_attempts/{auto}
  // =========================
  Future<void> addQuizAttempt({
    required String uid,
    required String langId,
    required String topicId,
    required String quizType,
    required int score,
    required int correct,
    required int total,
  }) async {
    await _db.collection('users').doc(uid).collection('quiz_attempts').add({
      'languageId': langId,
      'topicId': topicId,
      'quizType': quizType,
      'score': score,
      'correct': correct,
      'total': total,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // =========================
  // FAVORITES
  // users/{uid}/favorites/{phraseId}
  // =========================
  Future<void> addFavorite({
    required String uid,
    required String phraseId,
    required String langId,
    required String topicId,
    required String indo,
    required String text,
  }) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(phraseId)
        .set({
      'phraseId': phraseId,
      'languageId': langId,
      'topicId': topicId,
      'indo': indo,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // helper int aman
  int _toInt(dynamic v, {int fallback = 0}) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? fallback;
  }

  int randInt(int maxExclusive) => Random().nextInt(maxExclusive);
}
