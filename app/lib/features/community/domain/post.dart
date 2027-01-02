enum PostCategory {
  portUpdate,
  tip,
  question,
  sharedTrip,
  review,
  price,
  photo,
  correction,
}

/// How far a post's information has been checked.
enum PostStatus { pending, verified, recentlyConfirmed, outdated, disputed }

class Post {
  const Post({
    required this.id,
    required this.category,
    required this.port,
    required this.title,
    required this.body,
    required this.postedOn,
    this.author,
    this.status = PostStatus.pending,
    this.sample = false,
    this.helpful = 0,
    this.mine = false,
  });

  factory Post.fromJson(Map<String, Object?> json) => Post(
    id: json['id']! as String,
    category: PostCategory.values.byName(json['category']! as String),
    port: json['port']! as String,
    title: json['title']! as String,
    body: json['body']! as String,
    status: PostStatus.values.byName(json['status']! as String),
    postedOn: DateTime.parse(json['postedOn']! as String),
    author: json['author'] as String?,
    helpful: json['helpful']! as int,
    mine: json['mine'] == true,
  );

  final int helpful;

  /// Whether the signed-in member wrote it.
  final bool mine;

  final String id;
  final PostCategory category;
  final String port;
  final String title;
  final String body;
  final DateTime postedOn;

  /// Null when a verified sailor posted without their name.
  final String? author;
  final PostStatus status;

  /// Made-up data, labelled wherever shown.
  final bool sample;
}

/// Newest first, matching the words in [text] against title, port and body.
List<Post> searchPosts(
  List<Post> posts, {
  String text = '',
  PostCategory? category,
}) {
  final words = text.toLowerCase().split(' ').where((word) => word.isNotEmpty);
  return [
    for (final post in posts)
      if (category == null || post.category == category)
        if (words.every(
          '${post.title} ${post.port} ${post.body}'.toLowerCase().contains,
        ))
          post,
  ]..sort((a, b) => b.postedOn.compareTo(a.postedOn));
}
