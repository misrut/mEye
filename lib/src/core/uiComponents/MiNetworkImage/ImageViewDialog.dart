import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:misrut_core/src/theme/theme.dart';

class ImageViewDialog extends StatefulWidget {
  final List<String> imageList;
  final MiCubit? cubit;

  const ImageViewDialog({
    super.key,
    required this.imageList,
    required this.cubit,
  });

  @override
  State<ImageViewDialog> createState() => _ImageViewDialogState();
}

class _ImageViewDialogState extends State<ImageViewDialog> {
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
    return ResponsiveBuilder(builder: (context, constraints, layout) {
      double padding = 0;
      if (layout == LayoutType.compact) {
        padding = 28;
      } else {
        padding = (constraints.maxWidth - 414) / 2;
      }
      return Dialog(
        backgroundColor: CustomTheme.bgColor,
        insetPadding: EdgeInsets.symmetric(horizontal: padding),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 10, top: 10),
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Icon(
                      Icons.close,
                      size: 22,
                      color: CustomTheme.t5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 400,
              child: PageView(
                physics: const BouncingScrollPhysics(),
                controller: _controller,
                pageSnapping: true,
                onPageChanged: (value) {},
                children: [
                  for (int i = 0; i < widget.imageList.length; i++)
                    AspectRatio(
                      aspectRatio: 1,
                      child: MiNetworkImage.internal(
                        cubit: widget.cubit,
                        imageUrl: widget.imageList[i],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            DotsIndicator(
              dotsCount: widget.imageList.length,
              // DotsIndicator expects a double for `position`
              position: position,
              decorator: DotsDecorator(
                  activeColor: CustomTheme.accent,
                  size: const Size(5, 5),
                  spacing: const EdgeInsets.all(3)),
            ),
            const SizedBox(height: 10),
          ],
        ),
      );
    });
  }
}
