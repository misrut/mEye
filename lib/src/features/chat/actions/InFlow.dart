import 'dart:convert';
import 'package:flutter/foundation.dart';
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
  /// If images are strings (s3Paths), tries to enrich them with s3Url from storage
  List<Map<String, dynamic>>? normalizeImages(
    dynamic images, {
    MiCubit? cubit,
    Map? widgetArgs,
  }) {
    debugPrint('🔵 [InFlow] normalizeImages() called');
    debugPrint('🔵 [InFlow] images type: ${images.runtimeType}');
    debugPrint('🔵 [InFlow] images value: $images');
    debugPrint('🔵 [InFlow] cubit: ${cubit != null ? "present" : "null"}');
    debugPrint('🔵 [InFlow] widgetArgs: $widgetArgs');

    if (images == null) {
      debugPrint('🔵 [InFlow] images is null, returning null');
      return null;
    }

    // Handle stringified arrays (for backward compatibility during transition)
    if (images is String && images.startsWith('[') && images.endsWith(']')) {
      try {
        // Try to parse as JSON array
        images = jsonDecode(images);
      } catch (e) {
        // If parsing fails, treat as single image path
        List<Map<String, dynamic>> result = [
          {'s3Path': images, 'state': 'uploaded'}
        ];
        return _enrichImageMaps(result, cubit, widgetArgs);
      }
    }

    // Handle single string (backward compatibility with imageUrl)
    if (images is String && images.isNotEmpty) {
      debugPrint('🔵 [InFlow] Handling single string: $images');
      List<Map<String, dynamic>> result = [
        {'s3Path': images, 'state': 'uploaded'}
      ];
      debugPrint('🔵 [InFlow] Before enrichment: $result');
      List<Map<String, dynamic>>? enriched =
          _enrichImageMaps(result, cubit, widgetArgs);
      debugPrint('🔵 [InFlow] After enrichment: $enriched');
      return enriched;
    }

    // Handle list
    if (images is List && images.isNotEmpty) {
      debugPrint('🔵 [InFlow] Handling list with ${images.length} items');
      debugPrint('🔵 [InFlow] First item type: ${images.first.runtimeType}');
      debugPrint('🔵 [InFlow] First item value: ${images.first}');

      List<Map<String, dynamic>> result;
      // If list of strings (like ["USER/522/..."]), convert to imageMaps
      if (images.first is String) {
        debugPrint('🔵 [InFlow] Converting list of strings to imageMaps');
        result = images.map<Map<String, dynamic>>((path) {
          return {
            's3Path': path.toString(),
            'state': 'uploaded',
          };
        }).toList();
      } else {
        debugPrint('🔵 [InFlow] List contains non-strings, using as-is');
        // If already imageMaps, use as-is (but ensure proper format)
        result = images.map<Map<String, dynamic>>((image) {
          if (image is Map) {
            return Map<String, dynamic>.from(image);
          }
          return {'s3Path': image.toString(), 'state': 'uploaded'};
        }).toList();
      }
      debugPrint('🔵 [InFlow] Before enrichment: $result');
      // Enrich with s3Url from storage if available
      List<Map<String, dynamic>>? enriched =
          _enrichImageMaps(result, cubit, widgetArgs);
      debugPrint('🔵 [InFlow] After enrichment: $enriched');
      return enriched;
    }

    return null;
  }

  /// Enrich imageMaps with s3Url by looking up from common storage keys
  /// This matches the same logic used in Message._getImageUrl()
  List<Map<String, dynamic>> _enrichImageMaps(
    List<Map<String, dynamic>> imageMaps,
    MiCubit? cubit,
    Map? widgetArgs,
  ) {
    debugPrint(
        '🟢 [InFlow] _enrichImageMaps() called with ${imageMaps.length} imageMaps');

    if (cubit == null) {
      debugPrint('🟢 [InFlow] cubit is null, skipping enrichment');
      return imageMaps;
    }

    // Debug: Dump state.data to see what's actually stored
    debugPrint(
        '🟢 [InFlow] Dumping state.data keys: ${cubit.state.data.keys.toList()}');
    debugPrint('🟢 [InFlow] Full state.data: ${cubit.state.data}');

    // Check if uploadedImages exists in state.data (from pageArgs)
    if (cubit.state.data.containsKey('uploadedImages')) {
      dynamic pageArgsImages = cubit.state.data['uploadedImages'];
      debugPrint(
          '🟢 [InFlow] ✅ Found uploadedImages in state.data (from pageArgs)');
      debugPrint(
          '🟢 [InFlow] uploadedImages type: ${pageArgsImages.runtimeType}');
      debugPrint('🟢 [InFlow] uploadedImages value: $pageArgsImages');
      if (pageArgsImages is List && pageArgsImages.isNotEmpty) {
        debugPrint(
            '🟢 [InFlow] uploadedImages list length: ${pageArgsImages.length}');
        if (pageArgsImages.first is Map) {
          debugPrint('🟢 [InFlow] First imageMap: ${pageArgsImages.first}');
        }
      }
    } else {
      debugPrint('🟢 [InFlow] ⚠️ uploadedImages NOT found in state.data keys');
    }

    // Common storage keys to check (same as Message._getImageUrl())
    List<String> possibleKeys = [
      'uploadedImages',
      'CHAT_UPLOADED_IMAGES',
      '_UPLOADED_IMAGES',
      'UPLOADED_IMAGES',
    ];

    List<Map?> widgetArgsToTry = [widgetArgs, null];

    // Try to enrich each imageMap
    for (var imageMap in imageMaps) {
      String? s3Path = imageMap['s3Path'];
      debugPrint('🟢 [InFlow] Processing imageMap with s3Path: $s3Path');

      if (s3Path == null || s3Path.isEmpty) {
        debugPrint('🟢 [InFlow] s3Path is null or empty, skipping');
        continue;
      }

      // If already has s3Url, skip
      if (imageMap['s3Url'] != null &&
          imageMap['s3Url'].toString().isNotEmpty) {
        debugPrint(
            '🟢 [InFlow] ImageMap already has s3Url: ${imageMap['s3Url']}, skipping');
        continue;
      }

      debugPrint('🟢 [InFlow] Looking for s3Path "$s3Path" in storage...');

      // Try to find full imageMap in storage
      bool found = false;
      for (String key in possibleKeys) {
        if (key == 'uploadedImages') {
          debugPrint('🟢 [InFlow] Checking key: $key (from pageArgs)');
        } else {
          debugPrint('🟢 [InFlow] Checking key: $key');
        }
        // Try as template key
        String storageKey = key.startsWith('\$') ? key : '\${$key}';
        debugPrint('🟢 [InFlow] Trying template key: $storageKey');

        for (Map? args in widgetArgsToTry) {
          debugPrint(
              '🟢 [InFlow] Getting data with key: $storageKey, widgetArgs: $args');
          dynamic images = cubit.getData(key: storageKey, widgetArgs: args);
          debugPrint('🟢 [InFlow] Retrieved data type: ${images.runtimeType}');
          debugPrint('🟢 [InFlow] Retrieved data: $images');

          if (images is List) {
            debugPrint('🟢 [InFlow] Found list with ${images.length} items');
            for (var storedImg in images) {
              if (storedImg is Map) {
                String? storedS3Path = storedImg['s3Path'];
                debugPrint(
                    '🟢 [InFlow] Comparing stored s3Path: "$storedS3Path" with target: "$s3Path"');

                if (storedS3Path == s3Path) {
                  debugPrint(
                      '🟢 [InFlow] ✅ MATCH FOUND! Stored imageMap: $storedImg');
                  // Found matching imageMap, enrich with s3Url
                  String? s3Url = storedImg['s3Url'];
                  if (s3Url != null && s3Url.isNotEmpty) {
                    imageMap['s3Url'] = s3Url;
                    debugPrint('🟢 [InFlow] ✅ Enriched with s3Url: $s3Url');
                    found = true;
                    break;
                  }
                  // Try extracting from s3SignedUrl
                  String? s3SignedUrl = storedImg['s3SignedUrl'];
                  if (s3SignedUrl != null && s3SignedUrl.isNotEmpty) {
                    try {
                      String cleanUrl = s3SignedUrl.contains('?')
                          ? s3SignedUrl.substring(0, s3SignedUrl.indexOf('?'))
                          : s3SignedUrl;
                      imageMap['s3Url'] = cleanUrl;
                      debugPrint(
                          '🟢 [InFlow] ✅ Enriched with s3Url from s3SignedUrl: $cleanUrl');
                      found = true;
                      break;
                    } catch (e) {
                      debugPrint(
                          '🟢 [InFlow] ❌ Error extracting from s3SignedUrl: $e');
                      // Continue searching
                    }
                  } else {
                    debugPrint(
                        '🟢 [InFlow] ⚠️ Match found but no s3Url or s3SignedUrl');
                  }
                }
              }
            }
            if (found) break;
          } else {
            debugPrint('🟢 [InFlow] Data is not a List, skipping');
          }
        }

        // Also try as direct key in state.data (this is where pageArgs data lives)
        if (key == 'uploadedImages') {
          debugPrint(
              '🟢 [InFlow] Trying direct key in state.data: $key (from pageArgs)');
        } else {
          debugPrint('🟢 [InFlow] Trying direct key in state.data: $key');
        }
        dynamic directValue = cubit.state.data[key];
        debugPrint('🟢 [InFlow] Direct value type: ${directValue.runtimeType}');
        debugPrint('🟢 [InFlow] Direct value: $directValue');

        if (directValue is List) {
          debugPrint(
              '🟢 [InFlow] Direct value is List with ${directValue.length} items');
          for (var storedImg in directValue) {
            if (storedImg is Map) {
              String? storedS3Path = storedImg['s3Path'];
              debugPrint(
                  '🟢 [InFlow] Direct: Comparing stored s3Path: "$storedS3Path" with target: "$s3Path"');

              if (storedS3Path == s3Path) {
                debugPrint(
                    '🟢 [InFlow] ✅ DIRECT MATCH FOUND! Stored imageMap: $storedImg');
                String? s3Url = storedImg['s3Url'];
                if (s3Url != null && s3Url.isNotEmpty) {
                  imageMap['s3Url'] = s3Url;
                  debugPrint('🟢 [InFlow] ✅ Enriched with s3Url: $s3Url');
                  found = true;
                  break;
                }
                String? s3SignedUrl = storedImg['s3SignedUrl'];
                if (s3SignedUrl != null && s3SignedUrl.isNotEmpty) {
                  try {
                    String cleanUrl = s3SignedUrl.contains('?')
                        ? s3SignedUrl.substring(0, s3SignedUrl.indexOf('?'))
                        : s3SignedUrl;
                    imageMap['s3Url'] = cleanUrl;
                    debugPrint(
                        '🟢 [InFlow] ✅ Enriched with s3Url from s3SignedUrl: $cleanUrl');
                    found = true;
                    break;
                  } catch (e) {
                    debugPrint(
                        '🟢 [InFlow] ❌ Error extracting from s3SignedUrl: $e');
                    // Continue searching
                  }
                }
              }
            }
          }
          if (found) break;
        }

        if (found) break;
      }

      // Also try recursive search through entire state.data (ignores widgetArgs)
      if (!found) {
        debugPrint('🟢 [InFlow] Trying recursive search through state.data...');
        String? recursiveResult =
            _searchRecursivelyInStateData(cubit.state.data, s3Path);
        if (recursiveResult != null) {
          debugPrint(
              '🟢 [InFlow] ✅ Found via recursive search: $recursiveResult');
          imageMap['s3Url'] = recursiveResult;
          found = true;
        } else {
          debugPrint('🟢 [InFlow] ❌ Recursive search also failed');
        }
      }

      if (!found) {
        debugPrint('🟢 [InFlow] ❌ Could not find s3Url for s3Path: $s3Path');
      }
    }

    debugPrint('🟢 [InFlow] Final enriched imageMaps: $imageMaps');

    // Summary: Check if enrichment was successful
    int enrichedCount = 0;
    for (var img in imageMaps) {
      if (img['s3Url'] != null && img['s3Url'].toString().isNotEmpty) {
        enrichedCount++;
      }
    }
    debugPrint(
        '🟢 [InFlow] 📊 Enrichment Summary: ${enrichedCount}/${imageMaps.length} imageMaps have s3Url');
    if (enrichedCount == imageMaps.length) {
      debugPrint('🟢 [InFlow] ✅ All imageMaps successfully enriched!');
    } else if (enrichedCount > 0) {
      debugPrint(
          '🟢 [InFlow] ⚠️ Partial enrichment: ${imageMaps.length - enrichedCount} imageMaps missing s3Url');
    } else {
      debugPrint(
          '🟢 [InFlow] ❌ No imageMaps were enriched - all missing s3Url');
    }

    return imageMaps;
  }

  /// Recursively search through state.data to find imageMap by s3Path
  /// This searches the entire data structure regardless of widgetArgs
  String? _searchRecursivelyInStateData(dynamic data, String s3Path) {
    if (data is Map) {
      for (var value in data.values) {
        if (value is List) {
          for (var item in value) {
            if (item is Map && item['s3Path'] == s3Path) {
              String? s3Url = item['s3Url'];
              if (s3Url != null && s3Url.isNotEmpty) {
                debugPrint('🟢 [InFlow] Recursive: Found s3Url: $s3Url');
                return s3Url;
              }
              String? s3SignedUrl = item['s3SignedUrl'];
              if (s3SignedUrl != null && s3SignedUrl.isNotEmpty) {
                try {
                  String cleanUrl = s3SignedUrl.contains('?')
                      ? s3SignedUrl.substring(0, s3SignedUrl.indexOf('?'))
                      : s3SignedUrl;
                  debugPrint(
                      '🟢 [InFlow] Recursive: Found s3Url from s3SignedUrl: $cleanUrl');
                  return cleanUrl;
                } catch (e) {
                  debugPrint(
                      '🟢 [InFlow] Recursive: Error extracting from s3SignedUrl: $e');
                  // Continue
                }
              }
            }
          }
        } else if (value is Map || value is List) {
          String? found = _searchRecursivelyInStateData(value, s3Path);
          if (found != null) return found;
        }
      }
    } else if (data is List) {
      for (var item in data) {
        if (item is Map && item['s3Path'] == s3Path) {
          String? s3Url = item['s3Url'];
          if (s3Url != null && s3Url.isNotEmpty) {
            debugPrint('🟢 [InFlow] Recursive: Found s3Url in list: $s3Url');
            return s3Url;
          }
          String? s3SignedUrl = item['s3SignedUrl'];
          if (s3SignedUrl != null && s3SignedUrl.isNotEmpty) {
            try {
              String cleanUrl = s3SignedUrl.contains('?')
                  ? s3SignedUrl.substring(0, s3SignedUrl.indexOf('?'))
                  : s3SignedUrl;
              debugPrint(
                  '🟢 [InFlow] Recursive: Found s3Url from s3SignedUrl in list: $cleanUrl');
              return cleanUrl;
            } catch (e) {
              // Continue
            }
          }
        } else if (item is Map || item is List) {
          String? found = _searchRecursivelyInStateData(item, s3Path);
          if (found != null) return found;
        }
      }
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
    debugPrint('🔴 [InFlow] execute() - Resolved image from action: $image');
    debugPrint('🔴 [InFlow] execute() - Image type: ${image.runtimeType}');

    // Support backward compatibility: if image is null, check imageUrl
    if (image == null) {
      debugPrint('🔴 [InFlow] execute() - Image is null, checking imageUrl');
      String? imageUrl =
          resolve(action['imageUrl'], cubit, data, widgetArgs)?.toString();
      if (imageUrl != null && imageUrl.isNotEmpty) {
        image = imageUrl;
        debugPrint('🔴 [InFlow] execute() - Using imageUrl: $image');
      }
    }

    // Normalize image to list of imageMaps
    // Pass cubit and widgetArgs to enable enrichment with s3Url from storage
    debugPrint('🔴 [InFlow] execute() - Calling normalizeImages()...');
    List<Map<String, dynamic>>? normalizedImages = normalizeImages(
      image,
      cubit: cubit,
      widgetArgs: widgetArgs,
    );
    debugPrint('🔴 [InFlow] execute() - Normalized images: $normalizedImages');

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
              debugPrint(
                  '🔴 [InFlow] Clearing storage key: $storageKey after processing images');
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
                  debugPrint(
                      '🔴 [InFlow] Clearing direct key in state.data: $key after processing images');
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
