class TheoryTopic {
  const TheoryTopic({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    this.file,
    this.soon = false,
  });

  final String id;
  final String category;
  final String title;
  final String subtitle;
  final String? file;
  final bool soon;

  factory TheoryTopic.fromJson(Map<String, dynamic> json) {
    return TheoryTopic(
      id: json['id'] as String,
      category: json['category'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      file: json['file'] as String?,
      soon: (json['soon'] as bool?) ?? false,
    );
  }
}