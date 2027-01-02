import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/features/community/data/sample_posts.dart';
import 'package:navyrix/features/community/domain/post.dart';

void main() {
  test('posts are newest first and filtered by words and category', () {
    expect(searchPosts(samplePosts).first.id, 'post-gate');
    expect(searchPosts(samplePosts, text: 'shore SIM').single.id, 'post-sim');
    expect(searchPosts(samplePosts, category: PostCategory.question), isEmpty);
  });
}
