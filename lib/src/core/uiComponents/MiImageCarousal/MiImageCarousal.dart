import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
// import 'package:fan_carousel_image_slider/fan_carousel_image_slider.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class MiImageCarousel extends MiStatelessWidget {
  final Param<List, List>? imageUrls;
 

  MiImageCarousel({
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
  });

  @override
  Widget buildWidget(BuildContext context) {
    return StreamBuilder(
        stream: cubit?.stream,
        builder: (context, snapshot) {
          List resolvedImageUrls=[];
          if (resolveParam(imageUrls) is List) {
            resolvedImageUrls = resolveParam(imageUrls) as List;
          } else if (resolveParam(imageUrls) is String) {
            resolvedImageUrls = [resolveParam(imageUrls) as String];
          }
          return LayoutBuilder(builder: (context, constraints) {
            return CarouselSlider(
              options: CarouselOptions(
                height: 180.0 ,
                aspectRatio: 16 / 9,
                viewportFraction: 0.8,
                initialPage: 0,
                enableInfiniteScroll: true,
                reverse: false,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 3),
                autoPlayAnimationDuration: const Duration(milliseconds: 800),
                autoPlayCurve: Curves.fastOutSlowIn,
                enlargeCenterPage: true,
                enlargeFactor: 0.3,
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
                      child: Image.network(
                        i,
                        fit: BoxFit.cover,
                      ),
                    );
                  },
                );
              }).toList(),
            );
          });
        });
  }
}
