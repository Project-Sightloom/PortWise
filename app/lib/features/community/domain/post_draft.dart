import 'post.dart';

/// A post being written. It stays on the device.
class PostDraft {
  const PostDraft({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    this.port = '',
  });

  factory PostDraft.fromJson(Map<String, Object?> json) => PostDraft(
    id: json['id']! as String,
    category: PostCategory.values.byName(json['category']! as String),
    title: json['title']! as String,
    body: json['body']! as String,
    port: json['port'] as String? ?? '',
  );

  final String id;
  final PostCategory category;
  final String title;
  final String body;

  /// As typed. Empty when the post is not about one port.
  final String port;

  Map<String, Object?> toJson() => {
    'id': id,
    'category': category.name,
    'title': title,
    'body': body,
    'port': port,
  };
}
