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

    actionsToExecute.add(nextAction);

    data = await cubit.resolveAction(
      action: actionsToExecute,
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
