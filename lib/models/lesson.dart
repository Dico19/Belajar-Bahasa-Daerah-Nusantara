class Lesson {
  final String id;
  final String title;
  final String type;
  final int order;

  Lesson(
      {required this.id,
      required this.title,
      required this.type,
      required this.order});

  factory Lesson.fromMap(String id, Map<String, dynamic> data) {
    return Lesson(
      id: id,
      title: (data['title'] ?? '').toString(),
      type: (data['type'] ?? 'vocab').toString(),
      order: (data['order'] ?? 0) as int,
    );
  }
}
