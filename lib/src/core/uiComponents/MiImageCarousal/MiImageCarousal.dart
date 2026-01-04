import 'package:carousel_slider/carousel_slider.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:video_player/video_player.dart';
import 'package:misrut_core/src/core/utils/NetworkImageUtil.dart';

class MiImageCarousel extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<List, List>? imageUrls;
  final ParamDeprecated<bool, bool>? previewNextImage;
  final ParamDeprecated<bool, bool>? autoPlay;
  final ParamDeprecated<double, num>? borderRadius;
  final ParamDeprecated<double, num>? aspectRatio;
  final ParamDeprecated<double, num>? viewportFraction;
  final ParamDeprecated<double, num>? enlargeFactor;

  const MiImageCarousel({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.imageUrls,
    required this.previewNextImage,
    required this.autoPlay,
    required this.borderRadius,
    required this.aspectRatio,
    required this.viewportFraction,
    required this.enlargeFactor,
  });

  @override
  Widget buildWidget(BuildContext context) {
    List resolvedImageUrls = [];
    if (resolveParam(imageUrls) is List) {
      resolvedImageUrls = resolveParam(imageUrls) as List;
    } else if (resolveParam(imageUrls) is String) {
      resolvedImageUrls = [resolveParam(imageUrls) as String];
    }
    String baseUrl = _findBaseUrl(cubit);
    if (resolveParam(previewNextImage) != true) {
      return AspectRatio(
        aspectRatio: resolveParam(aspectRatio) ?? 16 / 9,
        child: ImageCarousel(
          imageList: resolvedImageUrls,
          cubit: cubit,
          borderRadius: resolveParam(borderRadius),
          baseUrl: baseUrl, // Pass URL down
        ),
      );
    }
    
    return CarouselSlider(
      options: CarouselOptions(
        aspectRatio: resolveParam(aspectRatio) ?? 16 / 9,
        viewportFraction: resolveParam(viewportFraction) ?? 0.8,
        initialPage: 0,
        enableInfiniteScroll: true,
        reverse: false,
        autoPlay: resolveParam(autoPlay) ?? false,
        autoPlayInterval: const Duration(seconds: 3),
        autoPlayAnimationDuration: const Duration(milliseconds: 800),
        autoPlayCurve: Curves.fastOutSlowIn,
        enlargeCenterPage: true,
        enlargeFactor: resolveParam(enlargeFactor) ?? 0.3,
        onPageChanged: (index, reason) {
        },
        scrollDirection: Axis.horizontal,
      ),
      items: resolvedImageUrls.map((path) {
        return Builder(
          builder: (BuildContext context) {
            final isVideo = _isVideoFile(path);

            return Container(
              width: 366,
              margin: const EdgeInsets.symmetric(horizontal: 5.0),
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(8)),
                color: Colors.white,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(resolveParam(borderRadius) ?? 8),
                child: isVideo
                    ? SimpleVideoPlayer(
                        videoUrl: ImageUrlUtil.resolve(url: path, baseUrl: baseUrl),
                      )
                    : MiNetworkImage.internal(
                        imageUrl: path,
                        borderRadius: resolveParam(borderRadius),
                      ),
              ),
            );
          },
        );
      }).toList(),
    );
  }
  String _findBaseUrl(MiCubit? cubit) {
    if (cubit == null) return "";
    try {
      final dynamic cubitDynamic = cubit;
      final dynamic apiRepo = cubitDynamic.apiRepository;
      
      String? foundUrl;
      try { foundUrl = apiRepo.baseUrl; } catch (_) {}
      
      if (foundUrl == null) {
         try { foundUrl = apiRepo.s3Url; } catch (_) {}
      }
      if (foundUrl == null) {
         try { foundUrl = apiRepo.imageBaseUrl; } catch (_) {}
      }

      return foundUrl ?? "";
    } catch (e) {
      return "";
    }
  }

  bool _isVideoFile(String path) {
    final ext = path.split('.').last.toLowerCase();
    return ['mp4', 'mov', 'avi', 'mkv', 'webm'].contains(ext);
  }
}

class ImageCarousel extends StatefulWidget {
  final List imageList;
  final MiCubit? cubit;
  final double? borderRadius;
  final String baseUrl; // Received from parent

  const ImageCarousel({
    super.key,
    required this.imageList,
    required this.cubit,
    required this.borderRadius,
    required this.baseUrl,
  });

  @override
  State<ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<ImageCarousel> {
  final _controller = PageController();
  double position = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (mounted) {
        setState(() {
          position = _controller.page!;
        });
      }
    });
  }

  bool _isVideoFile(String path) {
    final ext = path.split('.').last.toLowerCase();
    return ['mp4', 'mov', 'avi', 'mkv', 'webm'].contains(ext);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        AspectRatio(
          aspectRatio: 1, 
          child: PageView(
            physics: const BouncingScrollPhysics(),
            controller: _controller,
            pageSnapping: true,
            children: [
              for (int i = 0; i < widget.imageList.length; i++)
                ClipRRect(
                  borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
                  child: Builder(
                    builder: (context) {
                      final path = widget.imageList[i];
                      
                      if (_isVideoFile(path)) {
                        return SimpleVideoPlayer(
                          videoUrl: ImageUrlUtil.resolve(url: path, baseUrl: widget.baseUrl),
                        );
                      }
                      
                      return MiNetworkImage.internal(
                        cubit: widget.cubit,
                        imageUrl: path,
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
        if (widget.imageList.length > 1)
          Positioned(
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(30),
              ),
              child: DotsIndicator(
                dotsCount: widget.imageList.length,
                position: position,
                decorator: DotsDecorator(
                  activeColor: CustomTheme.accent,
                  size: const Size(5, 5),
                  spacing: const EdgeInsets.all(3),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class SimpleVideoPlayer extends StatefulWidget {
  final String videoUrl;
  const SimpleVideoPlayer({super.key, required this.videoUrl});

  @override
  State<SimpleVideoPlayer> createState() => _SimpleVideoPlayerState();
}

class _SimpleVideoPlayerState extends State<SimpleVideoPlayer> {
  late VideoPlayerController _videoController;
  bool _isInitialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    if (widget.videoUrl.isEmpty || !widget.videoUrl.startsWith('http')) {
       if (mounted) setState(() => _hasError = true);
       return;
    }
    
    try {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      
      // 1. Initialize (The 4-second wait happens here)
      await _videoController.initialize();
      _videoController.setLooping(true);
      
      // 2. Start Playing immediately after load
      _videoController.play(); 

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        // Listen for buffering updates
        _videoController.addListener(() {
          if (mounted) setState(() {});
        });
      }
    } catch (e) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  @override
  void dispose() {
    if (!_hasError) _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Container(
        color: Colors.black12,
        child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
      );
    }

    // 1. INITIAL LOADING (The first 4 seconds)
    // We show a spinner because we don't have the first frame yet.
    if (!_isInitialized) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.white, // Fixed: Force white to match your theme
          strokeWidth: 2,
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _videoController.value.isPlaying
              ? _videoController.pause()
              : _videoController.play();
        });
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 2. The Video
          AspectRatio(
            aspectRatio: _videoController.value.aspectRatio,
            child: VideoPlayer(_videoController),
          ),

          // 3. BUFFERING (Happens if internet drops during play)
          if (_videoController.value.isBuffering)
            const Center(
              child: CircularProgressIndicator(
                color: Colors.white, 
                strokeWidth: 3,
              ),
            ),

          // 4. PAUSE BUTTON (Only shows when manually paused)
          if (!_videoController.value.isPlaying && !_videoController.value.isBuffering)
            Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.play_arrow, color: Colors.white, size: 40),
            ),
        ],
      ),
    );
  }
}