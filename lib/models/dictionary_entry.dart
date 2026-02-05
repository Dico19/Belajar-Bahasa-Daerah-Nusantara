class DictionaryEntry {
  final String id;
  final String indo;
  final String local;
  final String? example;

  DictionaryEntry(
      {required this.id,
      required this.indo,
      required this.local,
      this.example});

  factory DictionaryEntry.fromMap(String id, Map<String, dynamic> data) {
    return DictionaryEntry(
      id: id,
      indo: (data['indo'] ?? '').toString(),
      local: (data['local'] ?? '').toString(),
      example: data['example']?.toString(),
    );
  }
}
