class Topic {
  final String id;
  final String title;
  final int order;

  Topic({required this.id, required this.title, required this.order});

  factory Topic.fromMap(String id, Map<String, dynamic> data) {
    return Topic(
      id: id,
      title: (data['title'] ?? '').toString(),
      order: (data['order'] ?? 0) as int,
    );
  }
}
