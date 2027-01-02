import '../../../core/server/server_call.dart';
import '../../account/data/supabase_account_repository.dart';
import '../domain/post.dart';
import '../domain/post_draft.dart';
import '../domain/reply.dart';

/// Posting and reading on the server. The server decides what is allowed.
class CommunityServer {
  const CommunityServer();

  /// False until a server is configured and connected.
  bool get connected => SupabaseAccountRepository.client != null;

  bool get signedIn =>
      SupabaseAccountRepository.client?.auth.currentSession != null;

  Future<List<Post>> feed() async {
    if (!connected) return const [];
    final rows = await serverCall('portwise_feed') as List<Object?>;
    return [for (final row in rows) Post.fromJson((row! as Map).cast())];
  }

  Future<List<Reply>> replies(String post) async {
    final rows =
        await serverCall('portwise_replies', {'post': post}) as List<Object?>;
    return [for (final row in rows) Reply.fromJson((row! as Map).cast())];
  }

  Future<void> _act(String operation, Map<String, Object?> fields) async {
    await serverCall('portwise_community', {
      'operation': operation,
      'fields': fields,
    });
  }

  Future<void> publish(PostDraft draft, {required bool anonymous}) =>
      _act('post', {
        'category': draft.category.name,
        'title': draft.title,
        'body': draft.body,
        'port': draft.port,
        'anonymous': anonymous,
      });

  Future<void> reply(String post, String body) =>
      _act('reply', {'post': post, 'body': body});

  Future<void> toggleHelpful(String post) => _act('vote', {'post': post});

  Future<void> report(String post, String reason) =>
      _act('report', {'post': post, 'reason': reason});

  Future<void> block(String post) => _act('block', {'post': post});

  /// Shows posts from every member the caller blocked again.
  Future<void> unblockAll() => _act('unblock', const {});

  /// The edited post goes back to being unchecked.
  Future<void> edit(String post, String title, String body) =>
      _act('edit', {'post': post, 'title': title, 'body': body});

  Future<void> delete(String post) => _act('delete', {'post': post});
}
