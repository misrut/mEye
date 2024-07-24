import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiRow/MiRow.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:percent_indicator/percent_indicator.dart';

class MiProgressBar extends MiStatelessWidget {
  final Param<double, num>? filledPercent;
  final Param<String, String>? label;
  final Param<double, num>? lineHeight;
  final Param<Color, String>? backgroundColor;
  final Param<Color, String>? progressColor;
  final Param<String, String>? leading;
  final Param<String, String>? trailing;
  final Param<String, String>? leadingHeading;
  final Param<String, String>? trailingHeading;
  final Param<String, String>? center;
  final Param<double, num>? lineWidth;

  const MiProgressBar(
      {super.key,
      required super.cubit,
      required super.widgetArgs,
      required super.padding,
      required super.margin,
      required super.alignment,
      required super.color,
      required super.width,
      required super.height,
      required this.filledPercent,
      required this.label,
      required this.lineHeight,
      required this.backgroundColor,
      required this.progressColor,
      required this.trailingHeading,
      required this.leadingHeading,
      required this.trailing,
      required this.leading,
      required this.center,
      required this.lineWidth});

  @override
  Widget buildWidget(BuildContext context) {
    return StreamBuilder(
        stream: cubit?.stream,
        builder: (context, snapshot) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Wrap(
                        children: [
                          Text(
                            resolveParam(leadingHeading) ?? '',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Wrap(
                        children: [
                          Text(
                            resolveParam(trailingHeading) ?? '',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Wrap(
                        children: [
                         Text(
                            resolveParam(leading) ?? '',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Wrap(
                        children: [
                          Text(
                            resolveParam(trailing) ?? '',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              LinearPercentIndicator(
                width: resolveParam(lineWidth) ?? 350.0,
                lineHeight: resolveParam(lineHeight) ?? 24.0,
                percent: resolveParam(filledPercent) ?? 0.0,
                backgroundColor: resolveParam(backgroundColor) ?? Colors.grey,
                progressColor: resolveParam(progressColor) ?? Colors.green,
                animation: true,
                animationDuration: 1000,
                center: Text(resolveParam(center) ?? ''),
                barRadius: const Radius.circular(16),
              ),
            ],
          );
        });
  }
}
