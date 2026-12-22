import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:meye/meye_extend.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/repositories/APIRepository.dart';
import 'package:meye/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:meye/src/core/uiComponents/MiNetworkImage/ImageViewDialog.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';
import 'package:meye/src/core/utils/NetworkImageUtil.dart';
import 'package:meye/src/features/chat/cubit/ChatCubit.dart';
import 'package:provider/provider.dart';
// import 'package:meye/src/theme/theme.dart';

class Message extends MiStatelessWidgetDeprecated {
  final int? index;
  final ParamDeprecated<String, String>? text;
  final ParamDeprecated<String, String>? profilePhoto;
  final ParamDeprecated<List, List>? actions;
  final ParamDeprecated<bool, bool>? sentByClient;
  final ParamDeprecated<int, int>? delay;
  final ParamDeprecated<String, String>? textStyle;
  final ParamDeprecated<int, int>? maxLines;
  final ParamDeprecated<List, List>? images;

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
      return resolveColor('tertiary') ?? Colors.white;
    }
    return Colors.white;
  }

  Border? messageBorder(bool sentByClient) {
    // return null;
    if (sentByClient) {
      return null;
    }
    return Border.all(
      strokeAlign: BorderSide.strokeAlignInside,
      color: resolveColor('neutral95') ?? Colors.black,
      width: 1,
    );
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
                  imageUrl: MiExtensionRegistry.setting('chat.defaultSenderAvatarUrl'),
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
                            ? EdgeInsets.fromLTRB(12, hasImages ? 8 : 8, 14, 12)
                            : EdgeInsets.fromLTRB(
                                12, hasImages ? 8 : 8, 14, 12),
                        decoration: BoxDecoration(
                          color: messageColor(sentByClient),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(sentByClient ? 20 : 4),
                            topRight: Radius.circular(sentByClient ? 4 : 20),
                            bottomLeft: Radius.circular(20),
                            bottomRight: Radius.circular(20),
                          ),
                          border: messageBorder(sentByClient),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 4,
                              offset: Offset(2, 2),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAliasWithSaveLayer,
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
            width: sentByClient ? null : double.infinity,
            padding: sentByClient
                ? EdgeInsets.fromLTRB(12, 8, 14, 12)
                : EdgeInsets.fromLTRB(12, 8, 14, 12),
            decoration: BoxDecoration(
              color: messageColor(sentByClient),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(sentByClient ? 20 : 4),
                topRight: Radius.circular(sentByClient ? 4 : 20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              border: messageBorder(sentByClient),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 4,
                  offset: Offset(2, 2),
                ),
              ],
            ),
            clipBehavior: Clip.antiAliasWithSaveLayer,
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
    var resolvedColor = sentByClient ? 't1' : 'onSurface';
    return MiText.internal(
      cubit: cubit,
      widgetArgs: widgetArgs,
      text: resolveParamToString(text) ?? '',
      style: resolvedStyle ?? 'bodyLarge',
      size: 15,
      weight: sentByClient ? 500 : 400,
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
      String imageUrl = _getImageUrl(imageData: images[0], context: context);
      return Container(
        constraints: const BoxConstraints(maxWidth: 300, maxHeight: 300),
        child: GestureDetector(
          onTap: () {
            _showImageDialog(context, images);
          },
          child: Container(
            height: 200,
            margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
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
          String imageUrl = _getImageUrl(imageData: img, context: context);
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
              String imageUrl = _getImageUrl(imageData: img, context: context);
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
                imageUrl: _getImageUrl(imageData: displayImages[2], context: context),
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
              String imageUrl = _getImageUrl(imageData: img, context: context);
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
              String imageUrl = _getImageUrl(imageData: img, context: context);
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
              String imageUrl = _getImageUrl(imageData: img, context: context);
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
              String imageUrl = _getImageUrl(imageData: img, context: context);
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
              String imageUrl = _getImageUrl(imageData: img, context: context);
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
              String imageUrl = _getImageUrl(imageData: img, context: context);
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

  /// Look up full imageMap from imageStorageKey by matching s3Path
  /// Uses the same logic as handleTextInput() in ChatPageLayout
  /// Searches through common storage keys and also recursively searches state.data
  String? _lookupS3UrlFromStorage(String s3Path) {
    if (cubit == null || s3Path.isEmpty) return null;

    // Common imageStorageKey names to check (same as handleTextInput uses)
    // Also includes 'uploadedImages' which is commonly used in cameraConfig
    List<String> possibleKeys = [
      'uploadedImages', // Common key from cameraConfig['uploadedImagesPath']
      'CHAT_UPLOADED_IMAGES',
      '_UPLOADED_IMAGES',
      'UPLOADED_IMAGES',
    ];

    // Try with current widgetArgs and with null (global scope)
    List<Map?> widgetArgsToTry = [widgetArgs, null];

    // First, try common hardcoded keys (fast path) - both as template keys and direct keys
    for (String key in possibleKeys) {
      // Try as template key (${key})
      String storageKey = key.startsWith('\$') ? key : '\${$key}';
      for (Map? args in widgetArgsToTry) {
        String? foundUrl = _searchInStorageKey(storageKey, s3Path, args);
        if (foundUrl != null) return foundUrl;
      }

      // Also try as direct key in state.data (in case it's stored directly)
      dynamic directValue = cubit!.state.data[key];
      if (directValue is List) {
        String? foundUrl = _searchInList(directValue, s3Path);
        if (foundUrl != null) return foundUrl;
      }
    }

    // If not found in common keys, search recursively through state.data
    // This handles cases where the storage key is configured differently
    return _searchRecursivelyInData(cubit!.state.data, s3Path, widgetArgsToTry);
  }

  /// Search for imageMap in a list
  String? _searchInList(List images, String s3Path) {
    for (var img in images) {
      if (img is Map && img['s3Path'] == s3Path) {
        // Found matching imageMap, return s3Url if available
        String? foundS3Url = img['s3Url'];
        if (foundS3Url != null && foundS3Url.isNotEmpty) {
          return foundS3Url;
        }
        // If s3Url not found, try extracting from s3SignedUrl
        String? s3SignedUrl = img['s3SignedUrl'];
        if (s3SignedUrl != null && s3SignedUrl.isNotEmpty) {
          // Extract base URL from signed URL (everything before the '?')
          try {
            String cleanUrl = s3SignedUrl.contains('?')
                ? s3SignedUrl.substring(0, s3SignedUrl.indexOf('?'))
                : s3SignedUrl;
            return cleanUrl;
          } catch (e) {
            // If parsing fails, return null to fall through
          }
        }
      }
    }
    return null;
  }

  /// Search for imageMap in a specific storage key
  String? _searchInStorageKey(String storageKey, String s3Path, Map? args) {
    dynamic images = cubit!.getData(key: storageKey, widgetArgs: args);
    if (images is List) {
      return _searchInList(images, s3Path);
    }
    return null;
  }

  /// Recursively search through state.data to find any list containing imageMaps
  /// This handles cases where storage key is configured differently
  String? _searchRecursivelyInData(
      dynamic data, String s3Path, List<Map?> widgetArgsToTry) {
    if (data is Map) {
      // Search through all values in the map
      for (var value in data.values) {
        if (value is List) {
          // Check if this list contains imageMaps
          for (var item in value) {
            if (item is Map && item['s3Path'] == s3Path) {
              // Found matching imageMap
              String? foundS3Url = item['s3Url'];
              if (foundS3Url != null && foundS3Url.isNotEmpty) {
                return foundS3Url;
              }
              // Try extracting from s3SignedUrl
              String? s3SignedUrl = item['s3SignedUrl'];
              if (s3SignedUrl != null && s3SignedUrl.isNotEmpty) {
                try {
                  String cleanUrl = s3SignedUrl.contains('?')
                      ? s3SignedUrl.substring(0, s3SignedUrl.indexOf('?'))
                      : s3SignedUrl;
                  return cleanUrl;
                } catch (e) {
                  // Continue searching
                }
              }
            }
          }
        } else if (value is Map) {
          // Recursively search nested maps
          String? found =
              _searchRecursivelyInData(value, s3Path, widgetArgsToTry);
          if (found != null) return found;
        }
      }
    } else if (data is List) {
      // Search through list items
      for (var item in data) {
        if (item is Map && item['s3Path'] == s3Path) {
          String? foundS3Url = item['s3Url'];
          if (foundS3Url != null && foundS3Url.isNotEmpty) {
            return foundS3Url;
          }
          String? s3SignedUrl = item['s3SignedUrl'];
          if (s3SignedUrl != null && s3SignedUrl.isNotEmpty) {
            try {
              String cleanUrl = s3SignedUrl.contains('?')
                  ? s3SignedUrl.substring(0, s3SignedUrl.indexOf('?'))
                  : s3SignedUrl;
              return cleanUrl;
            } catch (e) {
              // Continue searching
            }
          }
        } else if (item is Map || item is List) {
          String? found =
              _searchRecursivelyInData(item, s3Path, widgetArgsToTry);
          if (found != null) return found;
        }
      }
    }
    return null;
  }

  String _getImageUrl({dynamic imageData, required BuildContext context}) {
    if (imageData is Map) {
      // Prefer s3Url (public URL) if available - this is set during upload
      String s3Url = imageData['s3Url'] ?? '';
      if (s3Url.isNotEmpty) {
        return s3Url;
      }

      // Fallback: look up full imageMap from imageStorageKey (same as handleTextInput)
      String s3Path = imageData['s3Path'] ?? '';
      if (s3Path.isNotEmpty) {
        // Try to find s3Url from imageStorageKey
        String? lookedUpS3Url = _lookupS3UrlFromStorage(s3Path);
        if (lookedUpS3Url != null && lookedUpS3Url.isNotEmpty) {
          return lookedUpS3Url;
        }

        // Last resort: construct public S3 URL (should rarely be needed)
        // Note: This still uses alpha, but only as absolute last resort
        final imageBaseUrl = MiExtensionRegistry.setting('chat.imageBaseUrl');
        if (imageBaseUrl != null && imageBaseUrl.isNotEmpty) {
          return '$imageBaseUrl/$s3Path';
        }
      }

      // Fallback to signed URL if no s3Path
      String fallbackUrl = imageData['s3SignedUrl'] ?? imageData.toString();
      return ImageUrlUtil.resolve(
          url: fallbackUrl, apiRepository: context.read<APIRepository>());
    } else if (imageData is String) {
      // Use ImageUrlUtil for string URLs
      return ImageUrlUtil.resolve(
          url: imageData, apiRepository: context.read<APIRepository>());
    }
    return imageData.toString();
  }

  void _showImageDialog(BuildContext context, List images,
      {int initialIndex = 0}) {
    // Convert images to list of URLs
    List<String> imageUrls = images
        .map((img) => _getImageUrl(
              imageData: img,
              context: context,
            ))
        .toList();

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
