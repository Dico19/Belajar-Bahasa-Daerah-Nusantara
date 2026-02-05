class Language {
  final String id;
  final String name;
  final String code;

  Language({required this.id, required this.name, required this.code});

  factory Language.fromMap(String id, Map<String, dynamic> data) {
    return Language(
      id: id,
      name: (data['name'] ?? '').toString(),
      code: (data['code'] ?? '').toString(),
    );
  }
}
