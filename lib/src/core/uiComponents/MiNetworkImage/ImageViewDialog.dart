import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:video_player/video_player.dart';

class ImageViewDialog extends StatefulWidget {
  final List<String> imageList;
  final MiCubit? cubit;
  final int initialIndex;
  final int initialIndex;

  const ImageViewDialog({
    super.key,
    required this.imageList,
    required this.cubit,
    this.initialIndex = 0,
    this.initialIndex = 0,
  });

  @override
  State<ImageViewDialog> createState() => _ImageViewDialogState();
}

class _ImageViewDialogState extends State<ImageViewDialog> {
  late final PageController _controller;
  late final PageController _controller;
  double position = 0;
  String _baseUrl = "";

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.initialIndex);
    position = widget.initialIndex.toDouble();
    
    _controller.addListener(() {
      if (mounted && SchedulerBinding.instance.schedulerPhase != SchedulerPhase.persistentCallbacks) {
        setState(() {
          position = _controller.page!;
        });
      }
    });

    _findBaseUrl();
  }

  void _findBaseUrl() {
    if (widget.cubit == null) return;

    try {
      final dynamic cubitDynamic = widget.cubit;
      final dynamic apiRepo = cubitDynamic.apiRepository;
      
      String? foundUrl;

      try { foundUrl = apiRepo.baseUrl; } catch (_) {}
      

      if (foundUrl == null) {
         try { foundUrl = apiRepo.s3Url; } catch (_) {}
      }
      if (foundUrl == null) {
         try { foundUrl = apiRepo.imageBaseUrl; } catch (_) {}
      }

      if (foundUrl != null && foundUrl.isNotEmpty) {
        debugPrint("[VIDEO] URL Resolved: $foundUrl");
        setState(() {
          _baseUrl = foundUrl!;
        });
      } else {
        debugPrint("[VIDEO] API Repository found, but URL was empty/null.");
      }
    } catch (e) {
      debugPrint("[VIDEO] Failed to access API Repository: $e");
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool isVideoFile(String path) {
    final ext = path.split('.').last.toLowerCase();
    return ['mp4', 'mov', 'avi', 'mkv', 'webm'].contains(ext);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          PageView.builder(
            physics: const BouncingScrollPhysics(),
            controller: _controller,
            itemCount: widget.imageList.length,
            onPageChanged: (value) {
              setState(() {
                position = value.toDouble();
              });
            },
            itemBuilder: (context, index) {
              final path = widget.imageList[index];

              if (isVideoFile(path)) {
                // If lookup somehow failed, resolveUrl handles empty baseUrl gracefully
                final fullUrl = ImageUrlUtil.resolve(url: path, baseUrl: _baseUrl);

                return Center(
                  child: SimpleVideoPlayer(videoUrl: fullUrl),
                );
              }

              return InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: MiNetworkImage.internal(
                    cubit: widget.cubit,
                    imageUrl: path,
                  ),
                ),
              );
            },
          ),
          if (widget.imageList.length > 1)
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: Center(
                child: DotsIndicator(
                  dotsCount: widget.imageList.length,
                  position: position,
                  decorator: const DotsDecorator(
                    activeColor: Colors.white,
                    color: Colors.white54,
                    size: Size(8, 8),
                    activeSize: Size(8, 8),
                    spacing: EdgeInsets.all(4),
                  ),
                ),
              ),
            ),
        ],
      ),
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
  bool _initialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    // Stop if URL is invalid (prevents crash)
    if (widget.videoUrl.isEmpty || !widget.videoUrl.startsWith('http')) {
       debugPrint("[VIDEO] Invalid URL (Base URL missing?): ${widget.videoUrl}");
       if (mounted) setState(() => _hasError = true);
       return;
    }

    debugPrint("[VIDEO] Loading: ${widget.videoUrl}");
    try {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await _videoController.initialize();
      _videoController.setLooping(true);
      if (mounted) {
        setState(() {
          _initialized = true;
        });
      }
    } catch (e) {
      debugPrint("[VIDEO] Error: $e");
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
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.broken_image, color: Colors.white, size: 40),
            SizedBox(height: 8),
            Text("Cannot play video", style: TextStyle(color: Colors.white)),
          ],
        ),
      );
    }

    if (!_initialized) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _videoController.value.isPlaying
              ? _videoController.pause()
              : _videoController.play();
        });
      },
      child: AspectRatio(
        aspectRatio: _videoController.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(_videoController),
            if (!_videoController.value.isPlaying)
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(12),
                child: const Icon(Icons.play_arrow,
                    color: Colors.white, size: 40),
              ),
          ],
        ),
      ),
    );
  }
}

class ImageUrlUtil {
  static String resolve({required String url, required String baseUrl}) {
    if (url.startsWith('http')) {
      return url;
    }
    
    if (baseUrl.isEmpty) return url;

    // Clean slashes
    if (baseUrl.endsWith('/')) baseUrl = baseUrl.substring(0, baseUrl.length - 1);
    if (url.startsWith('/')) url = url.substring(1);

    // If using AWS/S3 URL directly, append path
    if (baseUrl.contains('s3') || baseUrl.contains('amazonaws')) {
       return '$baseUrl/$url';
    }
    
    // Default fallback for custom domains
    return '$baseUrl/assets/img/$url';
  }
}