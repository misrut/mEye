import 'dart:convert';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class InFlowAction extends MiAction {
  static const String actionType = 'inFlow';

  const InFlowAction();

  /// Helper to extract s3Path from imageMap or string
  String? getS3Path(dynamic image) {
    if (image is Map) {
      return image['s3Path'] ?? image['s3Url'] ?? image.toString();
    }
    return image?.toString();
  }

  /// Normalize images to list of imageMaps
  List<Map<String, dynamic>>? normalizeImages(dynamic images) {
    if (images == null) return null;

    // Handle stringified arrays (for backward compatibility during transition)
    if (images is String && images.startsWith('[') && images.endsWith(']')) {
      try {
        // Try to parse as JSON array
        images = jsonDecode(images);
      } catch (e) {
        // If parsing fails, treat as single image path
        return [
          {'s3Path': images, 'state': 'uploaded'}
        ];
      }
    }

    // Handle single string (backward compatibility with imageUrl)
    if (images is String && images.isNotEmpty) {
      return [
        {'s3Path': images, 'state': 'uploaded'}
      ];
    }

    // Handle list
    if (images is List && images.isNotEmpty) {
      // If list of strings (like ["USER/522/..."]), convert to imageMaps
      if (images.first is String) {
        return images.map<Map<String, dynamic>>((path) {
          return {
            's3Path': path.toString(),
            'state': 'uploaded',
          };
        }).toList();
      }
      // If already imageMaps, use as-is (but ensure proper format)
      return images.map<Map<String, dynamic>>((image) {
        if (image is Map) {
          return Map<String, dynamic>.from(image);
        }
        return {'s3Path': image.toString(), 'state': 'uploaded'};
      }).toList();
    }

    return null;
  }


  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    String? inputMessage =
        resolve(action['inputMessage'], cubit, data, widgetArgs)?.toString();

    // Accept image (can be string or list of strings)
    dynamic image = resolve(action['image'], cubit, data, widgetArgs);

    // Support backward compatibility: if image is null, check imageUrl
    if (image == null) {
      String? imageUrl =
          resolve(action['imageUrl'], cubit, data, widgetArgs)?.toString();
      if (imageUrl != null && imageUrl.isNotEmpty) {
        image = imageUrl;
      }
    }

    // Normalize image to list of imageMaps
    List<Map<String, dynamic>>? normalizedImages = normalizeImages(image);

    dynamic nextAction = resolve(action['nextAction'], cubit, data, widgetArgs);

    List actionsToExecute = [
      {
        "actionType": "clearTextField",
      },
      {
        "actionType": "clearSuggestions",
      },
    ];

    // Add text message if inputMessage is provided
    if (inputMessage != null) {
      Map<String, dynamic> message = {
        "component": "message",
        "text": inputMessage,
        "sentByClient": true,
      };

      // Include images if available (for text + images combo)
      if (normalizedImages != null && normalizedImages.isNotEmpty) {
        message["images"] = normalizedImages;
      }

      actionsToExecute.add({
        "actionType": "addMessage",
        "message": message,
      });
    }

    // Add image-only message if images are provided (but no text)
    if (normalizedImages != null &&
        normalizedImages.isNotEmpty &&
        inputMessage == null) {
      actionsToExecute.add({
        "actionType": "addMessage",
        "message": {
          "component": "message",
          "sentByClient": true,
          "images":
              normalizedImages, // Pass imageMaps array, just like chatPageLayout
        }
      });
    }

    // Clear uploadedImages after processing to hide preview
    // Check common storage keys and clear them if they contain the processed images
    if (normalizedImages != null && normalizedImages.isNotEmpty) {
      List<String> possibleKeys = [
        'uploadedImages',
        'CHAT_UPLOADED_IMAGES',
        '_UPLOADED_IMAGES',
        'UPLOADED_IMAGES',
      ];

      // Get the s3Paths that were processed
      List<String> processedS3Paths = normalizedImages
          .map((img) => img['s3Path']?.toString())
          .where((path) => path != null && path.isNotEmpty)
          .cast<String>()
          .toList();

      if (processedS3Paths.isNotEmpty) {
        // Check each possible key and clear if it contains the processed images
        for (String key in possibleKeys) {
          String storageKey = key.startsWith('\$') ? key : '\${$key}';
          dynamic storedImages =
              cubit.getData(key: storageKey, widgetArgs: widgetArgs);

          if (storedImages is List && storedImages.isNotEmpty) {
            // Check if any stored image matches the processed s3Paths
            bool hasMatch = storedImages.any((storedImg) {
              if (storedImg is Map) {
                String? storedS3Path = storedImg['s3Path']?.toString();
                return storedS3Path != null &&
                    processedS3Paths.contains(storedS3Path);
              }
              return false;
            });

            if (hasMatch) {
              actionsToExecute.add({
                "actionType": "updateData",
                "key": storageKey,
                "value": [],
              });
              // Also clear direct key in state.data
              if (cubit.state.data.containsKey(key)) {
                cubit.updateData(
                    key: storageKey, value: [], widgetArgs: widgetArgs);
              }
              break; // Only clear one key (the first match)
            }
          } else {
            // Also check direct key in state.data (for pageArgs data)
            if (cubit.state.data.containsKey(key)) {
              dynamic directValue = cubit.state.data[key];
              if (directValue is List && directValue.isNotEmpty) {
                bool hasMatch = directValue.any((storedImg) {
                  if (storedImg is Map) {
                    String? storedS3Path = storedImg['s3Path']?.toString();
                    return storedS3Path != null &&
                        processedS3Paths.contains(storedS3Path);
                  }
                  return false;
                });

                if (hasMatch) {
                  actionsToExecute.add({
                    "actionType": "updateData",
                    "key": storageKey,
                    "value": [],
                  });
                  break;
                }
              }
            }
          }
        }
      }
    }

    actionsToExecute.add(nextAction);

    data = await cubit.resolveAction(
      action: actionsToExecute,
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
