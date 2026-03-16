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

class _PostWidgetState extends ConsumerState<PostWidget>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  OverlayEntry? _overlayEntry;
  final TransformationController _transformationController =
  TransformationController();

  bool _isZooming = false;
  Offset _initialFocalPoint = Offset.zero;

  // The key used to precisely locate the image render box, avoiding the Sliver crash
  final GlobalKey _carouselKey = GlobalKey();

  // Animation Controller for the Instagram snap-back effect
  late AnimationController _animationController;
  Animation<Matrix4>? _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    )..addListener(() {
      _transformationController.value = _animation!.value;
    });
  }

  // Removed the BuildContext parameter, as we now use the GlobalKey
  void _showOverlay(String imageUrl) {
    if (_overlayEntry != null) return;

    final overlay = Overlay.of(context);

    // Safely get the RenderBox of the specific widget using the GlobalKey
    final RenderBox renderBox = _carouselKey.currentContext!.findRenderObject() as RenderBox;
    final RenderBox overlayBox = overlay.context.findRenderObject() as RenderBox;

    final Offset globalOffset =
    renderBox.localToGlobal(Offset.zero, ancestor: overlayBox);

    final Size imageSize = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        // IgnorePointer so the overlay doesn't block underlying gestures
        return IgnorePointer(
          ignoring: true,
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.85),
                ),
              ),
              Positioned(
                top: globalOffset.dy,
                left: globalOffset.dx,
                width: imageSize.width,
                height: imageSize.height,
                child: ValueListenableBuilder<Matrix4>(
                  valueListenable: _transformationController,
                  builder: (context, matrix, child) {
                    return Transform(
                      transform: matrix,
                      alignment: Alignment.center,
                      child: child,
                    );
                  },
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    overlay.insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _transformationController.value = Matrix4.identity();
  }

  void _showSnack(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _transformationController.dispose();
    _animationController.dispose();
    super.dispose();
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
              horizontal: screenWidth * 0.03, vertical: size.height * 0.01),
          child: Row(
            children: [
              CircleAvatar(
                radius: avatarRadius,
                backgroundImage:
                CachedNetworkImageProvider(post.user.profileImageUrl),
              ),
              SizedBox(width: screenWidth * 0.03),
              Text(
                post.user.username,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: screenWidth * 0.035),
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
              key: _carouselKey, // The key is attached here
              width: screenWidth,
              height: screenWidth,
              child: PageView.builder(
                controller: _pageController,
                physics: _isZooming
                    ? const NeverScrollableScrollPhysics()
                    : const BouncingScrollPhysics(),
                itemCount: post.imageUrls.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final imageUrl = post.imageUrls[index];

                  return GestureDetector(
                    onScaleStart: (details) {
                      // Use global focalPoint
                      _initialFocalPoint = details.focalPoint;
                    },
                    onScaleUpdate: (details) {
                      if (details.scale > 1.02 || _isZooming) {
                        if (!_isZooming) {
                          // Wrap in setState to lock PageView
                          setState(() {
                            _isZooming = true;
                          });
                          _showOverlay(imageUrl); // No longer passing context
                        }

                        // Stable matrix math for smooth panning & zooming
                        final double dx =
                            details.focalPoint.dx - _initialFocalPoint.dx;
                        final double dy =
                            details.focalPoint.dy - _initialFocalPoint.dy;

                        final Matrix4 matrix = Matrix4.identity()
                          ..translate(dx, dy)
                          ..scale(details.scale, details.scale);

                        _transformationController.value = matrix;
                      }
                    },
                    onScaleEnd: (details) {
                      if (_isZooming) {
                        // Smooth snap-back animation
                        _animation = Matrix4Tween(
                          begin: _transformationController.value,
                          end: Matrix4.identity(),
                        ).animate(CurveTween(curve: Curves.easeOut)
                            .animate(_animationController));

                        _animationController.forward(from: 0).then((_) {
                          _removeOverlay();
                          setState(() {
                            _isZooming = false;
                          });
                        });
                      }
                    },
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      placeholder: (context, url) =>
                          Container(color: Colors.grey[300]),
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
                      margin:
                      EdgeInsets.symmetric(horizontal: screenWidth * 0.008),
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
              icon: Icon(
                post.isLiked
                    ? CupertinoIcons.heart_fill
                    : CupertinoIcons.heart,
                color: post.isLiked ? Colors.red : Colors.black,
                size: iconSize,
              ),
              onPressed: () =>
                  ref.read(feedProvider.notifier).toggleLike(post.id),
            ),
            IconButton(
              icon: Icon(CupertinoIcons.chat_bubble, size: iconSize),
              onPressed: () => _showSnack(context, "Comments not implemented"),
            ),
            IconButton(
              icon: Icon(CupertinoIcons.paperplane, size: iconSize),
              onPressed: () => _showSnack(context, "Share not implemented"),
            ),
            const Spacer(),
            IconButton(
              icon: Icon(
                post.isSaved
                    ? CupertinoIcons.bookmark_fill
                    : CupertinoIcons.bookmark,
                size: iconSize,
              ),
              onPressed: () =>
                  ref.read(feedProvider.notifier).toggleSave(post.id),
            ),
          ],
        ),

        /// POST INFO
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.035, vertical: size.height * 0.01),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("${post.likes} likes",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: screenWidth * 0.035)),
              SizedBox(height: size.height * 0.005),
              RichText(
                text: TextSpan(
                  style: TextStyle(
                      color: Colors.black, fontSize: screenWidth * 0.035),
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
                "${post.createdAt.hour} hours ago",
                style: TextStyle(
                    color: Colors.grey, fontSize: screenWidth * 0.03),
              ),
            ],
          ),
        ),
      ],
    );
  }
}