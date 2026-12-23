import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:meye/meye_extend.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:meye/src/theme/theme.dart';
import 'package:shimmer/shimmer.dart';

class ChatHeader extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<String, String>? image;
  final ParamDeprecated<String, String>? name;
  final ParamDeprecated<String, String>? profileTapAction;
  final ParamDeprecated<String, String>? backButtonRoute;
  final ParamDeprecated<List, List>? trailingButtons;
  final ParamDeprecated<bool, Map>? availabilityStatus;

  const ChatHeader({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.image,
    required this.name,
    required this.profileTapAction,
    required this.backButtonRoute,
    required this.trailingButtons,
    required this.availabilityStatus,
  });

  @override
  Widget buildWidget(BuildContext context) {
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, snapshot) {
        return LayoutBuilder(
          builder: (context, constraints) {
            var resolvedName = resolveParam(name);
            var resolvedBackButtonRoute = resolveParam(backButtonRoute);
            var resolvedTrailingButtons = resolveParam(trailingButtons);
            if (resolvedTrailingButtons is List) {
              resolvedTrailingButtons = resolvedTrailingButtons.cast<Widget>();
            } else {
              resolvedTrailingButtons = [];
            }
            bool? resolvedAvailabilityStatus = resolveParam(availabilityStatus);
            return GestureDetector(
              onTap: () {
                if (profileTapAction != null) {
                  var resolvedTapAction = resolveParam(profileTapAction);
                  cubit?.invokeAction(
                      action: resolvedTapAction, widgetArgs: widgetArgs);
                }
              },
              child: Container(
                height: 60,
                width: constraints.maxWidth,
                decoration: BoxDecoration(
                  color: resolveColor('white'),
                  // boxShadow: CustomTheme.shadow100,
                  // border: Border(
                  //   bottom: BorderSide(
                  //     color: resolveColor('surfaceContainer') ?? Colors.black,
                  //     width: 1,
                  //   ),
                  // ),
                ),
                child: Row(
                  children: [
                    (Navigator.of(context).canPop() ||
                            resolvedBackButtonRoute != null)
                        ? Container(
                            height: 40,
                            padding: const EdgeInsets.only(left: 18),
                            child: InkWell(
                              child: Icon(
                                Icons.arrow_back_ios,
                                size: 22,
                                color: CustomTheme.t1,
                              ),
                              onTap: () {
                                if (resolvedBackButtonRoute != null) {
                                  GoRouter.of(context)
                                      .go(resolvedBackButtonRoute);
                                } else {
                                  Navigator.of(context).pop();
                                }
                              },
                            ),
                          )
                        : const SizedBox(width: 22),
                    resolveParam(image) == null
                        ? const SizedBox.shrink()
                        : Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                            ),
                            clipBehavior: Clip.antiAliasWithSaveLayer,
                            height: 40,
                            width: 40,
                            child: MiNetworkImage(
                              imageUrl: image,
                              cubit: cubit,
                              widgetArgs: widgetArgs,
                            ),
                          ),
                    const SizedBox(width: 12),
                    resolvedName != null
                        ? Expanded(
                            child: FittedBox(
                              alignment: Alignment.centerLeft,
                              fit: BoxFit.scaleDown,
                              child: resolvedName == MiExtensionRegistry.setting('chat.brandSenderName')
                                  ? Text(
                                      resolvedName,
                                      style: GoogleFonts.josefinSans(
                                        color: resolveColor('accent'),
                                        fontSize: 24,
                                        letterSpacing: -0.7,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    )
                                  : Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          resolvedName,
                                          style: TextStyle(
                                            color: resolveColor('t1'),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        if (resolvedAvailabilityStatus != null)
                                          Row(
                                            children: [
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: BoxDecoration(
                                                  color: resolvedAvailabilityStatus ? Color(0xFF3BC838) : Colors.red,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                resolvedAvailabilityStatus ? 'Online' : 'Offline',
                                                style: TextStyle(
                                                  color: resolveColor('t1'),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                            ),
                          )
                        : Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: 150,
                                height: 25,
                                child: Shimmer.fromColors(
                                  baseColor: Colors.grey[100]!,
                                  highlightColor: Colors.white,
                                  child: Container(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                    // const Spacer(),
                    ...resolvedTrailingButtons,
                    const SizedBox(width: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
