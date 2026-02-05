class SecureNote {
  final int? id;
  final String title;
  final String content;
  final String sensitivityLevel;
  final String? imagePath;
  final DateTime createdAt;

  SecureNote({
    this.id,
    required this.title,
    required this.content,
    required this.sensitivityLevel,
    this.imagePath,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'sensitivityLevel': sensitivityLevel,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SecureNote.fromMap(Map<String, dynamic> map) {
    return SecureNote(
      id: map['id'] as int?,
      title: map['title'] as String,
      content: map['content'] as String,
      sensitivityLevel: map['sensitivityLevel'] as String,
      imagePath: map['imagePath'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  SecureNote copyWith({
    int? id,
    String? title,
    String? content,
    String? sensitivityLevel,
    String? imagePath,
    DateTime? createdAt,
  }) {
    return SecureNote(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      sensitivityLevel: sensitivityLevel ?? this.sensitivityLevel,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
