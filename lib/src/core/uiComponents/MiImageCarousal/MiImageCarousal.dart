import 'package:carousel_slider/carousel_slider.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/misrut_core.dart';
// import 'package:fan_carousel_image_slider/fan_carousel_image_slider.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiImageCarousel extends MiStatelessWidget {
  final Param<List, List>? imageUrls;
  final Param<bool, bool>? previewNextImage;
  final Param<bool, bool>? autoPlay;
  final Param<double, num>? borderRadius;
  final Param<double, num>? aspectRatio;
  final Param<double, num>? viewportFraction;
  final Param<double, num>? enlargeFactor;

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
    if (resolveParam(previewNextImage) != true) {
      return AspectRatio(
        aspectRatio: resolveParam(aspectRatio) ?? 16 / 9,
        child: ImageCarousel(
          imageList: resolvedImageUrls,
          cubit: cubit,
          borderRadius: resolveParam(borderRadius),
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
          // handle page change if necessary
        },
        scrollDirection: Axis.horizontal,
      ),
      items: resolvedImageUrls.map((i) {
        return Builder(
          builder: (BuildContext context) {
            return Container(
              width: 366,
              margin: const EdgeInsets.symmetric(horizontal: 5.0),
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(8)),
                color: Colors.white,
              ),
              child: MiNetworkImage.internal(
                imageUrl: i,
                borderRadius: resolveParam(borderRadius),
              ),
            );
          },
        );
      }).toList(),
    );
  }
}

class ImageCarousel extends StatefulWidget {
  final List imageList;
  final MiCubit? cubit;
  final double? borderRadius;

  const ImageCarousel({
    super.key,
    required this.imageList,
    required this.cubit,
    required this.borderRadius,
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
      setState(() {
        position = _controller.page!;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
  alignment: Alignment.bottomCenter,
  children: [
    AspectRatio(
      aspectRatio: 1, // or 16/9, or resolveParam(aspectRatio)
      child: PageView(
        physics: const BouncingScrollPhysics(),
        controller: _controller,
        pageSnapping: true,
        children: [
          for (int i = 0; i < widget.imageList.length; i++)
            ClipRRect(
              borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
              child: MiNetworkImage.internal(
                cubit: widget.cubit,
                imageUrl: widget.imageList[i],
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
