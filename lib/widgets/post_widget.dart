import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/post_model.dart';
import '../providers/feed_provider.dart';

class PostWidget extends ConsumerStatefulWidget {
  final Post post;

  const PostWidget({super.key, required this.post});

  @override
  ConsumerState<PostWidget> createState() => _PostWidgetState();
}

class _PostWidgetState extends ConsumerState<PostWidget> with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  // Pinch to zoom state
  late AnimationController _animationController;
  Animation<Matrix4>? _animation;
  OverlayEntry? _overlayEntry;
  final TransformationController _transformationController = TransformationController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 200));
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  void _showOverlay(BuildContext context, String imageUrl) {
    if (_overlayEntry != null) return;
    final size = MediaQuery.sizeOf(context);

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Positioned.fill(
          child: GestureDetector(
            onScaleEnd: (details) {
              _removeOverlay();
            },
            child: Container(
              color: Colors.black.withOpacity(0.8), // Instagram darkens the background
              alignment: Alignment.center,
              child: InteractiveViewer(
                transformationController: _transformationController,
                panEnabled: true,
                scaleEnabled: true,
                minScale: 1.0,
                maxScale: 4.0,
                onInteractionEnd: (details) {
                  _removeOverlay();
                },
                child: Hero(
                  tag: 'post_${widget.post.id}_$imageUrl',
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    width: size.width,
                    height: size.width,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    if (_overlayEntry == null) return;
    
    // Animate back to original scale
    _animation = Matrix4Tween(
      begin: _transformationController.value,
      end: Matrix4.identity(),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _animation!.addListener(() {
      _transformationController.value = _animation!.value;
    });

    _animationController.forward(from: 0).whenComplete(() {
      _overlayEntry?.remove();
      _overlayEntry = null;
    });
  }

  void _showSnack(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final size = MediaQuery.sizeOf(context);
    final double screenWidth = size.width > 600 ? 600 : size.width;
    final double iconSize = screenWidth * 0.07;
    final double avatarRadius = screenWidth * 0.04;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        /// HEADER
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.03, 
            vertical: size.height * 0.01
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: avatarRadius,
                backgroundColor: Colors.grey[200],
                backgroundImage:
                CachedNetworkImageProvider(post.user.profileImageUrl),
              ),
              SizedBox(width: screenWidth * 0.03),
              Text(
                post.user.username,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: screenWidth * 0.035
                ),
              ),
              const Spacer(),
              Icon(CupertinoIcons.ellipsis, size: screenWidth * 0.05),
            ],
          ),
        ),

        /// IMAGE CAROUSEL
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            SizedBox(
              width: screenWidth,
              height: screenWidth, // Ensures AspectRatio 1:1
              child: PageView.builder(
                controller: _pageController,
                itemCount: post.imageUrls.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final imageUrl = post.imageUrls[index];
                  return GestureDetector(
                    onScaleStart: (details) {
                      _showOverlay(context, imageUrl);
                    },
                    child: Hero(
                      tag: 'post_${post.id}_$imageUrl',
                      child: InteractiveViewer(
                        minScale: 1,
                        maxScale: 1, // Disable inner scaling, handle it in overlay
                        child: SizedBox.expand(
                          child: CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) =>
                                Container(color: Colors.grey[300]),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            /// DOT INDICATOR
            if (post.imageUrls.length > 1)
              Positioned(
                bottom: size.height * 0.015,
                child: Row(
                  children: List.generate(
                    post.imageUrls.length,
                        (index) => Container(
                      margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.008),
                      width: screenWidth * 0.015,
                      height: screenWidth * 0.015,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentPage == index
                            ? Colors.white
                            : Colors.white54,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),

        /// ACTION BUTTONS
        Row(
          children: [
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Icon(
                post.isLiked ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                color: post.isLiked ? Colors.red : Colors.black,
                size: iconSize,
              ),
              onPressed: () {
                ref.read(feedProvider.notifier).toggleLike(post.id);
              },
            ),
            SizedBox(width: screenWidth * 0.04),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Icon(CupertinoIcons.chat_bubble, size: iconSize),
              onPressed: () => _showSnack(context, "Comments not implemented"),
            ),
            SizedBox(width: screenWidth * 0.04),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Transform.rotate(
                angle: -0.5,
                child: Icon(CupertinoIcons.paperplane, color: Colors.black, size: iconSize),
              ),
              onPressed: () {},
            ),
            const Spacer(),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Icon(
                post.isSaved ? CupertinoIcons.bookmark_fill : CupertinoIcons.bookmark,
                size: iconSize,
              ),
              onPressed: () {
                ref.read(feedProvider.notifier).toggleSave(post.id);
              },
            ),
          ],
        ),

        /// POST INFO
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.035,
            vertical: size.height * 0.01
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${post.likes} likes",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: screenWidth * 0.035
                ),
              ),
              SizedBox(height: size.height * 0.005),
              RichText(
                text: TextSpan(
                  style: TextStyle(color: Colors.black, fontSize: screenWidth * 0.035),
                  children: [
                    TextSpan(
                      text: "${post.user.username} ",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: post.caption),
                  ],
                ),
              ),
              SizedBox(height: size.height * 0.005),
              Text(
                "View all ${post.likes ~/ 4 + 2} comments",
                style: TextStyle(color: Colors.grey, fontSize: screenWidth * 0.035),
              ),
              SizedBox(height: size.height * 0.005),
              Text(
                "${post.createdAt.hour} hours ago",
                style: TextStyle(color: Colors.grey, fontSize: screenWidth * 0.03),
              ),
              SizedBox(height: size.height * 0.02),
            ],
          ),
        ),
      ],
    );
  }
}