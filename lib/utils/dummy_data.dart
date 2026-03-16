import 'dart:math';
import '../models/post_model.dart';

class DummyData {
  static List<Post> generateDummyPosts(int page, int limit) {
    List<Post> posts = [];
    final random = Random(page);

    for (int i = 0; i < limit; i++) {
      int index = page * limit + i;
      int imagesCount = random.nextInt(3) + 1;

      posts.add(
        Post(
          id: 'post_$index',
          user: User(
            id: 'user_$index',
            username: 'user_dev_$index',
            profileImageUrl: 'https://i.pravatar.cc/150?img=$index',
            hasStory: index % 3 == 0,
          ),
          imageUrls: List.generate(
            imagesCount,
                (imgIndex) => 'https://picsum.photos/id/${index + imgIndex}/800/800',
          ),
          likes: random.nextInt(800) + 12,
          caption:
          'Building the aman_insta_clone with strict clean architecture and pixel perfect UI. Exploring Flutter Riverpod! #flutter #zrex #cleanarchitecture',
          createdAt: DateTime.now().subtract(
            Duration(hours: index, minutes: random.nextInt(60)),
          ),
        ),
      );
    }

    return posts;
  }
}