import '../models/post_model.dart';
import '../utils/dummy_data.dart';

class PostRepository {
  Future<List<Post>> fetchPosts({int page = 0, int limit = 10}) async {
    // Force a 1.5-second delay to demonstrate Loading State (Shimmer)
    await Future.delayed(const Duration(milliseconds: 1500));
    
    // Generate dummy posts using our utility
    return DummyData.generateDummyPosts(page, limit);
  }
}
