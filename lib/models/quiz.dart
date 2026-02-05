class Quiz {
  final String id;
  final String title;
  final String quizType;

  Quiz({required this.id, required this.title, required this.quizType});

  factory Quiz.fromMap(String id, Map<String, dynamic> data) {
    return Quiz(
      id: id,
      title: (data['title'] ?? '').toString(),
      quizType: (data['quizType'] ?? 'mcq').toString(),
    );
  }
}
