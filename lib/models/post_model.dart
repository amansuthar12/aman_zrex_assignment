class User {
  final String id;
  final String username;
  final String profileImageUrl;
  final bool hasStory;

  const User({
    required this.id,
    required this.username,
    required this.profileImageUrl,
    this.hasStory = false,
  });
}

class Post {
  final String id;
  final User user;
  final List<String> imageUrls;
  final int likes;
  final String caption;
  final DateTime createdAt;
  final bool isLiked;
  final bool isSaved;

  const Post({
    required this.id,
    required this.user,
    required this.imageUrls,
    required this.likes,
    required this.caption,
    required this.createdAt,
    this.isLiked = false,
    this.isSaved = false,
  });

  Post copyWith({
    String? id,
    User? user,
    List<String>? imageUrls,
    int? likes,
    String? caption,
    DateTime? createdAt,
    bool? isLiked,
    bool? isSaved,
  }) {
    return Post(
      id: id ?? this.id,
      user: user ?? this.user,
      imageUrls: imageUrls ?? this.imageUrls,
      likes: likes ?? this.likes,
      caption: caption ?? this.caption,
      createdAt: createdAt ?? this.createdAt,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}
