class Post {
  final int id;
  final String title;
  final String body;
  final int userId;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.title,
    required this.body,
    required this.userId,
    required this.createdAt,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      userId: json['userId'] ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '')?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'body': body,
      'userId': userId,
      'createdAt':createdAt.toIso8601String(),
    };
  }

  // Create a copy with optional changes
  Post copyWith({
    int? id,
    String? title,
    String? body,
    int? userId,
    DateTime? createdAt,
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Post(id: $id, title: $title, body: $body, userId: $userId, createdAt: $createdAt)';
  }
}
