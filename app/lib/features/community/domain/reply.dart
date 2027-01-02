class Reply {
  const Reply({
    required this.author,
    required this.body,
    required this.postedOn,
  });

  factory Reply.fromJson(Map<String, Object?> json) => Reply(
    author: json['author']! as String,
    body: json['body']! as String,
    postedOn: DateTime.parse(json['postedOn']! as String),
  );

  final String author;
  final String body;
  final DateTime postedOn;
}
