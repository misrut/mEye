import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/ImageViewDialog.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/core/utils/NetworkImageUtil.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';
// import 'package:misrut_core/src/theme/theme.dart';

class Message extends MiStatelessWidget {
  final int? index;
  final Param<String, String>? text;
  final Param<String, String>? profilePhoto;
  final Param<List, List>? actions;
  final Param<bool, bool>? sentByClient;
  final Param<int, int>? delay;
  final Param<String, String>? textStyle;
  final Param<int, int>? maxLines;
  final Param<List, List>? images;

  const Message({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.index,
    required this.text,
    required this.profilePhoto,
    required this.actions,
    required this.sentByClient,
    required this.delay,
    this.textStyle,
    this.maxLines,
    this.images,
  });

  const Message.empty({
    super.key,
    super.cubit,
    super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    this.index,
    this.text,
    this.profilePhoto,
    this.actions,
    this.sentByClient,
    this.delay,
    this.textStyle,
    this.maxLines,
    this.images,
  });

  dynamic getMessageData(String? key) {
    if (index != null) {
      return (cubit as ChatCubit?)
          ?.getMessageData(index: index!, key: key, widgetArgs: {});
    }
  }

  void updateMessageData(String? key, dynamic value) {
    if (index != null && key != null) {
      (cubit as ChatCubit?)?.updateMessageData(
          index: index!, key: key, value: value, widgetArgs: {});
    }
  }

  bool checkIfActive() {
    int inactiveIndex = ((cubit as ChatCubit?)?.getInactiveIndex() ?? 0);
    if ((index ?? 0) <= inactiveIndex) {
      return false;
    }
    return true;
  }

  bool get loadWithDelay => true;

  EdgeInsets get messagePadding => const EdgeInsets.fromLTRB(0, 0, 40, 10);

  EdgeInsets get sentByClientMessagePadding =>
      const EdgeInsets.fromLTRB(56, 8, 0, 24);

  Color messageColor(bool sentByClient) {
    if (sentByClient) {
      return resolveColor('secondary50') ?? Colors.white;
    }
    return Colors.white;
  }

  Border? messageBorder(bool sentByClient) {
    return null;
    // if (sentByClient) {
    //   return null;
    // }
    // return Border.all(
    //   strokeAlign: BorderSide.strokeAlignInside,
    //   color: resolveColor('neutral95') ?? Colors.black,
    //   width: 1,
    // );
  }

  @override
  Widget buildWidget(BuildContext context) {
    bool resolvedSentByClient = resolveParam(sentByClient) ?? false;
    if (loadWithDelay) {
      bool loaded = false;
      if (getMessageData('loaded') == true ||
          resolveParam(sentByClient) == true) {
        loaded = true;
      }
      if (!loaded) {
        return buildLoadingMessage();
      }
    }
    bool active = checkIfActive();
    if (!resolvedSentByClient) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (resolveParam(profilePhoto) != null)
              Container(
                height: 32,
                width: 32,
                margin: const EdgeInsets.only(right: 12, bottom: 20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: resolveColor('white'),
                ),
                clipBehavior: Clip.antiAliasWithSaveLayer,
                child: MiNetworkImage.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  // imageUrl: resolveParam(profilePhoto),
                  imageUrl: "https://www.misrut.com//mrimg/misrut_logo.png",
                ),
              ),
            Flexible(
              child: Container(
                alignment: Alignment.centerLeft,
                padding: messagePadding,
                child: buildMessage(
                  context: context,
                  sentByClient: resolvedSentByClient,
                  active: active,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        alignment:
            resolvedSentByClient ? Alignment.centerRight : Alignment.centerLeft,
        padding:
            resolvedSentByClient ? sentByClientMessagePadding : messagePadding,
        child: buildMessage(
          context: context,
          sentByClient: resolvedSentByClient,
          active: active,
        ),
      ),
    );
  }

  Widget? buildMessage({
    required BuildContext context,
    required bool sentByClient,
    required bool active,
  }) {
    var resolvedImages = resolveParam(images);
    var resolvedText = resolveParam(text);
    bool hasImages = resolvedImages != null && resolvedImages.isNotEmpty;
    bool hasText = resolvedText != null && resolvedText.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        Widget messageContent = Container(
          decoration: BoxDecoration(
            color: messageColor(sentByClient),
            borderRadius: BorderRadius.circular(20),
            border: messageBorder(sentByClient),
          ),
          clipBehavior: Clip.antiAliasWithSaveLayer,
          child: hasImages && hasText
              ? _buildMessageWithImagesAndText(
                  context,
                  resolvedImages,
                  constraints,
                  active,
                  sentByClient,
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Display images FIRST (if present)
                    if (hasImages) _buildImages(context, resolvedImages),

                    // Display text (if present)
                    if (hasText)
                      Container(
                        width: sentByClient ? null : double.infinity,
                        padding: sentByClient
                            ? EdgeInsets.fromLTRB(
                                14, hasImages ? 8 : 14, 14, 14)
                            : EdgeInsets.fromLTRB(
                                14, hasImages ? 8 : 14, 14, 14),
                        child: buildMessageBody(
                          context: context,
                          constraints: constraints,
                          active: active,
                          sentByClient: sentByClient,
                        ),
                      ),

                    // Cards section
                    Builder(
                      builder: (context) {
                        Widget? cards = buildCards(
                          context: context,
                          active: active,
                        );
                        if (cards == null) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: EdgeInsets.only(
                              top: resolveParam(text) != null ? 8 : 0,
                              bottom: 4),
                          child: cards,
                        );
                      },
                    ),
                  ],
                ),
        );

        return messageContent;
      },
    );
  }

  Widget _buildMessageWithImagesAndText(
    BuildContext context,
    List images,
    BoxConstraints constraints,
    bool active,
    bool sentByClient,
  ) {
    // Use IntrinsicWidth to match the actual image width
    // This ensures text width matches the rendered image width, not just maxWidth
    return IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment:
            CrossAxisAlignment.stretch, // Stretch to match width
        children: [
          // Display images FIRST
          _buildImages(context, images),

          // Display text - will automatically match image width due to IntrinsicWidth
          Container(
            padding: EdgeInsets.fromLTRB(14, 8, 14, 14),
            child: buildMessageBody(
              context: context,
              constraints: constraints,
              active: active,
              sentByClient: sentByClient,
            ),
          ),

          // Cards section
          Builder(
            builder: (context) {
              Widget? cards = buildCards(
                context: context,
                active: active,
              );
              if (cards == null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: EdgeInsets.only(
                    top: resolveParam(text) != null ? 8 : 0, bottom: 4),
                child: cards,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget? buildMessageBody({
    required BuildContext context,
    required BoxConstraints constraints,
    required bool active,
    required bool sentByClient,
  }) {
    var resolvedStyle = resolveParamToString(textStyle);
    var resolvedColor = sentByClient ? 't2' : 'onSurface';
    return MiText.internal(
      cubit: cubit,
      widgetArgs: widgetArgs,
      text: resolveParamToString(text) ?? '',
      style: resolvedStyle ?? 'bodyLarge',
      maxLines: resolveParam(maxLines) ?? 4,
      color: resolvedColor,
    );
  }

  Widget? buildCards({
    required BuildContext context,
    required bool active,
  }) {
    return null;
  }

  Widget buildLoadingMessage() {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(bottom: 10, left: 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 4),
        decoration: BoxDecoration(
          color: messageColor(false),
          // boxShadow: CustomTheme.customBoxShadow,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Container(
                width: 60,
                padding: const EdgeInsets.only(right: 10, bottom: 10),
                child: SpinKitThreeBounce(
                  color: resolveColor('secondary50'),
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImages(BuildContext context, List images) {
    if (images.isEmpty) return const SizedBox.shrink();

    // For single image
    if (images.length == 1) {
      String imageUrl = _getImageUrl(images[0]);
      return Container(
        constraints: const BoxConstraints(maxWidth: 300, maxHeight: 300),
        child: GestureDetector(
          onTap: () {
            _showImageDialog(context, images);
          },
          child: MiNetworkImage.internal(
            cubit: cubit,
            widgetArgs: widgetArgs,
            imageUrl: imageUrl,
          ),
        ),
      );
    }

    // For multiple images - improved grid layout (show up to 6 images)
    List displayImages = images.take(6).toList();
    int imageCount = displayImages.length;

    return Container(
      padding: const EdgeInsets.all(8),
      child: _buildImageGrid(context, images, displayImages, imageCount),
    );
  }

  Widget _buildImageGrid(
      BuildContext context, List allImages, List displayImages, int count) {
    if (count == 2) {
      // 2 images side by side
      return Row(
        children: displayImages.asMap().entries.map((entry) {
          int index = entry.key;
          dynamic img = entry.value;
          String imageUrl = _getImageUrl(img);
          return Expanded(
            child: GestureDetector(
              onTap: () {
                _showImageDialog(context, allImages, initialIndex: index);
              },
              child: Container(
                height: 150,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                clipBehavior: Clip.antiAliasWithSaveLayer,
                child: MiNetworkImage.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  imageUrl: imageUrl,
                ),
              ),
            ),
          );
        }).toList(),
      );
    } else if (count == 3) {
      // 3 images: 2 on top, 1 on bottom
      return Column(
        children: [
          Row(
            children:
                displayImages.take(2).toList().asMap().entries.map((entry) {
              int index = entry.key;
              dynamic img = entry.value;
              String imageUrl = _getImageUrl(img);
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    _showImageDialog(context, allImages, initialIndex: index);
                  },
                  child: Container(
                    height: 120,
                    margin:
                        const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    child: MiNetworkImage.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      imageUrl: imageUrl,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          GestureDetector(
            onTap: () {
              _showImageDialog(context, allImages, initialIndex: 2);
            },
            child: Container(
              height: 120,
              margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
              ),
              clipBehavior: Clip.antiAliasWithSaveLayer,
              child: MiNetworkImage.internal(
                cubit: cubit,
                widgetArgs: widgetArgs,
                imageUrl: _getImageUrl(displayImages[2]),
              ),
            ),
          ),
        ],
      );
    } else if (count == 4) {
      // 4 images: 2x2 grid
      return Column(
        children: [
          Row(
            children:
                displayImages.take(2).toList().asMap().entries.map((entry) {
              int index = entry.key;
              dynamic img = entry.value;
              String imageUrl = _getImageUrl(img);
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    _showImageDialog(context, allImages, initialIndex: index);
                  },
                  child: Container(
                    height: 120,
                    margin:
                        const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    child: MiNetworkImage.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      imageUrl: imageUrl,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          Row(
            children:
                displayImages.skip(2).toList().asMap().entries.map((entry) {
              int index = entry.key + 2; // Offset by 2 since we skipped first 2
              dynamic img = entry.value;
              String imageUrl = _getImageUrl(img);
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    _showImageDialog(context, allImages, initialIndex: index);
                  },
                  child: Container(
                    height: 120,
                    margin:
                        const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    child: MiNetworkImage.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      imageUrl: imageUrl,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      );
    } else if (count == 5) {
      // 5 images: 3 on top, 2 on bottom
      return Column(
        children: [
          Row(
            children:
                displayImages.take(3).toList().asMap().entries.map((entry) {
              int index = entry.key;
              dynamic img = entry.value;
              String imageUrl = _getImageUrl(img);
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    _showImageDialog(context, allImages, initialIndex: index);
                  },
                  child: Container(
                    height: 100,
                    margin:
                        const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    child: MiNetworkImage.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      imageUrl: imageUrl,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          Row(
            children:
                displayImages.skip(3).toList().asMap().entries.map((entry) {
              int index = entry.key + 3; // Offset by 3 since we skipped first 3
              dynamic img = entry.value;
              String imageUrl = _getImageUrl(img);
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    _showImageDialog(context, allImages, initialIndex: index);
                  },
                  child: Container(
                    height: 100,
                    margin:
                        const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    child: MiNetworkImage.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      imageUrl: imageUrl,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      );
    } else {
      // 6+ images: 3x2 grid (showing first 6)
      return Column(
        children: [
          Row(
            children:
                displayImages.take(3).toList().asMap().entries.map((entry) {
              int index = entry.key;
              dynamic img = entry.value;
              String imageUrl = _getImageUrl(img);
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    _showImageDialog(context, allImages, initialIndex: index);
                  },
                  child: Container(
                    height: 100,
                    margin:
                        const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    child: MiNetworkImage.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      imageUrl: imageUrl,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          Row(
            children: displayImages
                .skip(3)
                .take(3)
                .toList()
                .asMap()
                .entries
                .map((entry) {
              int index = entry.key + 3; // Offset by 3 since we skipped first 3
              dynamic img = entry.value;
              String imageUrl = _getImageUrl(img);
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    _showImageDialog(context, allImages, initialIndex: index);
                  },
                  child: Container(
                    height: 100,
                    margin:
                        const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    child: MiNetworkImage.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      imageUrl: imageUrl,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      );
    }
  }

  String _getImageUrl(dynamic imageData) {
    if (imageData is Map) {
      // Prefer s3Url (public URL) if available - this is set during upload
      String s3Url = imageData['s3Url'] ?? '';
      if (s3Url.isNotEmpty) {
        return s3Url;
      }

      // Fallback: construct public URL from s3Path
      String s3Path = imageData['s3Path'] ?? '';
      if (s3Path.isNotEmpty) {
        // Construct public S3 URL (without /assets/img/ since it's S3)
        return 'https://misrut-merchant-alpha.s3.ap-south-1.amazonaws.com/$s3Path';
      }

      // Fallback to signed URL if no s3Path
      String fallbackUrl = imageData['s3SignedUrl'] ?? imageData.toString();
      return ImageUrlUtil.resolve(
          url: fallbackUrl,
          baseUrl: 'https://misrut-merchant-alpha.s3.ap-south-1.amazonaws.com');
    } else if (imageData is String) {
      // Use ImageUrlUtil for string URLs
      return ImageUrlUtil.resolve(
          url: imageData,
          baseUrl: 'https://misrut-merchant-alpha.s3.ap-south-1.amazonaws.com');
    }
    return imageData.toString();
  }

  void _showImageDialog(BuildContext context, List images,
      {int initialIndex = 0}) {
    // Convert images to list of URLs
    List<String> imageUrls = images.map((img) => _getImageUrl(img)).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (BuildContext dialogContext) {
          return ImageViewDialog(
            cubit: cubit,
            imageList: imageUrls,
            initialIndex: initialIndex,
          );
        },
      ),
    );
  }
}
