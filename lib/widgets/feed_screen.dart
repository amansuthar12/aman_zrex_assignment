import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/feed_provider.dart';
import 'post_widget.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 2000) {
      ref.read(feedProvider.notifier).fetchNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(feedProvider);
    final size = MediaQuery.sizeOf(context);
    final double screenWidth = size.width > 600 ? 600 : size.width;

    final double avatarRadius = screenWidth * 0.085;
    final double storyTrayHeight = (avatarRadius * 2) + 50;
    final double shimmerAvatarRadius = screenWidth * 0.05;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Instagram",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                fontFamily: 'Billabong',
                color: Colors.black,
              ),
            ),
            SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down, color: Colors.black, size: 20),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(CupertinoIcons.heart,
                color: Colors.black, size: 28),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              icon: Transform.rotate(
                angle: -0.5,
                child: const Icon(CupertinoIcons.paperplane,
                    color: Colors.black, size: 28),
              ),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: feedState.when(
        data: (posts) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: CustomScrollView(
                controller: _scrollController,
                slivers: [

                  /// STORIES
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: storyTrayHeight,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 11,
                        itemBuilder: (context, index) {
                          final isYourStory = index == 0;

                          return Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.02,
                                vertical: size.height * 0.01),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [

                                /// YOUR STORY
                                if (isYourStory)
                                  Stack(
                                    children: [
                                      CircleAvatar(
                                        radius: avatarRadius + 3,
                                        backgroundColor: Colors.grey[200],
                                        backgroundImage: const NetworkImage(
                                            'https://i.pravatar.cc/150?img=99'),
                                      ),
                                      Positioned(
                                        bottom: 0,
                                        right: 0,
                                        child: Container(
                                          padding: const EdgeInsets.all(2),
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Container(
                                            decoration: const BoxDecoration(
                                              color: Colors.blue,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.add,
                                              color: Colors.white,
                                              size: screenWidth * 0.035,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )

                                /// OTHER STORIES
                                else
                                  Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0xFFFEDA75),
                                          Color(0xFFD62976),
                                          Color(0xFF962FBF),
                                        ],
                                      ),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: CircleAvatar(
                                        radius: avatarRadius,
                                        backgroundColor: Colors.grey[200],
                                        backgroundImage: NetworkImage(
                                            'https://picsum.photos/seed/user${index - 1}/100'),
                                      ),
                                    ),
                                  ),

                                SizedBox(height: size.height * 0.005),

                                Flexible(
                                  child: Text(
                                    isYourStory
                                        ? 'Your story'
                                        : 'User ${index - 1}',
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.03,
                                      overflow: TextOverflow.ellipsis,
                                      color: isYourStory
                                          ? Colors.black54
                                          : Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                      child: Divider(height: 1, color: Colors.black12)),

                  /// POSTS
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        if (index == posts.length) {
                          return Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: size.height * 0.04),
                            child: const Center(
                                child: CircularProgressIndicator(
                                    color: Colors.black)),
                          );
                        }

                        return PostWidget(post: posts[index]);
                      },
                      childCount: posts.length + 1,
                    ),
                  ),
                ],
              ),
            ),
          );
        },

        loading: () => _buildShimmerFeed(context),

        error: (err, stack) =>
            Center(child: Text('Error loading feed: $err')),
      ),
    );
  }

  Widget _buildShimmerFeed(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final double screenWidth = size.width > 600 ? 600 : size.width;
    final double shimmerAvatarRadius = screenWidth * 0.05;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: ListView.builder(
            itemCount: 3,
            itemBuilder: (context, index) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// HEADER
                  Padding(
                    padding: EdgeInsets.all(screenWidth * 0.02),
                    child: Row(
                      children: [
                        Container(
                          width: shimmerAvatarRadius * 2,
                          height: shimmerAvatarRadius * 2,
                          decoration: const BoxDecoration(
                              shape: BoxShape.circle, color: Colors.white),
                        ),
                        SizedBox(width: screenWidth * 0.02),
                        Container(
                            width: screenWidth * 0.3,
                            height: 12,
                            color: Colors.white),
                      ],
                    ),
                  ),

                  /// IMAGE
                  Container(
                    width: double.infinity,
                    height: screenWidth,
                    color: Colors.white,
                  ),

                  /// CAPTION
                  Padding(
                    padding: EdgeInsets.all(screenWidth * 0.02),
                    child: Container(
                        width: screenWidth * 0.25,
                        height: 12,
                        color: Colors.white),
                  )
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}