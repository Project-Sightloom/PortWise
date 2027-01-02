import '../domain/post.dart';

/// Invented posts for trying the screen.
final samplePosts = <Post>[
  Post(
    id: 'post-gate',
    category: PostCategory.portUpdate,
    port: 'Sample Port',
    title: 'Sample: gate queue in the evening',
    body: 'Invented example. Allow extra time to get back through the gate.',
    author: 'Sample sailor',
    postedOn: DateTime(2026, 12, 28),
    status: PostStatus.recentlyConfirmed,
    sample: true,
  ),
  Post(
    id: 'post-sim',
    category: PostCategory.tip,
    port: 'Sample Port',
    title: 'Sample: carry your shore pass for a SIM',
    body: 'Invented example of a tip from another sailor.',
    postedOn: DateTime(2026, 12, 20),
    sample: true,
  ),
];
