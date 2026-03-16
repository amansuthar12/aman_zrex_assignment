import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post_model.dart';
import '../services/post_repository.dart';

// Provides the repository
final postRepositoryProvider = Provider((ref) => PostRepository());

// Notifier for the feed state (handling pagination and local toggles)
class FeedNotifier extends Notifier<AsyncValue<List<Post>>> {
  int _page = 0;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  @override
  AsyncValue<List<Post>> build() {
    Future.microtask(() => _fetchInitial());
    return const AsyncValue.loading();
  }

  Future<void> _fetchInitial() async {
    state = const AsyncValue.loading();
    try {
      final posts = await ref.read(postRepositoryProvider).fetchPosts(page: 0);
      state = AsyncValue.data(posts);
      _page = 1;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> fetchNextPage() async {
    if (state.isLoading || _isLoadingMore || state.hasError || !_hasMore) return;
    
    _isLoadingMore = true;
    final currentPosts = state.value ?? [];
    
    try {
      final newPosts = await ref.read(postRepositoryProvider).fetchPosts(page: _page);
      if (newPosts.isEmpty) {
        _hasMore = false;
      } else {
        state = AsyncValue.data([...currentPosts, ...newPosts]);
        _page++;
      }
    } catch (e) {
      // In a real app we'd expose this error to the UI to show a retry button
      print("Error fetching next page: $e");
    } finally {
      _isLoadingMore = false;
    }
  }

  // Local State: Toggle Like
  void toggleLike(String postId) {
    if (state.value == null) return;
    final posts = state.value!.map((post) {
      if (post.id == postId) {
        return post.copyWith(
          isLiked: !post.isLiked,
          likes: post.isLiked ? post.likes - 1 : post.likes + 1,
        );
      }
      return post;
    }).toList();
    state = AsyncValue.data(posts);
  }

  // Local State: Toggle Save
  void toggleSave(String postId) {
    if (state.value == null) return;
    final posts = state.value!.map((post) {
      if (post.id == postId) {
        return post.copyWith(isSaved: !post.isSaved);
      }
      return post;
    }).toList();
    state = AsyncValue.data(posts);
  }
}

final feedProvider = NotifierProvider<FeedNotifier, AsyncValue<List<Post>>>(() {
  return FeedNotifier();
});
