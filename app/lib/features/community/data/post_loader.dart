import '../domain/post.dart';

/// Supplies the posts Community shows. Connect the server here.
typedef PostLoader = Future<List<Post>> Function();

/// No community server is connected yet.
Future<List<Post>> noCommunityPosts() async => const [];
