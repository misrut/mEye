import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class ImageViewDialog extends StatefulWidget {
  final List<String> imageList;
  final MiCubit? cubit;
  final int initialIndex;

  const ImageViewDialog({
    super.key,
    required this.imageList,
    required this.cubit,
    this.initialIndex = 0,
  });

  @override
  State<ImageViewDialog> createState() => _ImageViewDialogState();
}

class _ImageViewDialogState extends State<ImageViewDialog> {
  late final PageController _controller;
  double position = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.initialIndex);
    position = widget.initialIndex.toDouble();
    _controller.addListener(() {
      setState(() {
        position = _controller.page!;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
          icon: Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Full screen image viewer with zoom/pan
          PageView(
            physics: const BouncingScrollPhysics(),
            controller: _controller,
            pageSnapping: true,
            onPageChanged: (value) {
              setState(() {
                position = value.toDouble();
              });
            },
            children: [
              for (int i = 0; i < widget.imageList.length; i++)
                InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Center(
                    child: Image.network(
                      widget.imageList[i],
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                            color: Colors.white,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Icon(
                            Icons.error_outline,
                            color: Colors.white,
                            size: 50,
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
          // Dots indicator (only show if multiple images)
            if (widget.imageList.length > 1)
              Positioned(
                bottom: 30,
                left: 0,
                right: 0,
                child: Center(
                  child: DotsIndicator(
                    dotsCount: widget.imageList.length,
                    position: position,
                    decorator: DotsDecorator(
                      activeColor: Colors.white,
                      color: Colors.white54,
                      size: const Size(8, 8),
                      activeSize: const Size(8, 8),
                      spacing: const EdgeInsets.all(4),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
