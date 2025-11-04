import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';

class ImagePickerUtil {
  /// Get preview color based on file extension
  static Color getPreviewColorByExtension(String extension) {
    switch (extension) {
      case 'pdf':
        return Colors.red;
      case 'csv':
        return Colors.blue;
      case 'xlsx':
        return Colors.green;
      default:
        return Colors.grey[800]!;
    }
  }

  /// Build image preview widget based on image map
  static Widget buildImage(
    Map imageMap, {
    required MiCubit? cubit,
    required Map? widgetArgs,
    required Color? Function(String?) resolveColor,
  }) {
    if (!['png', 'jpg', 'jpeg', 'webp'].contains(imageMap['extension'])) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.grey,
          ),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: getPreviewColorByExtension(imageMap['extension']),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                imageMap['extension'].toString().toUpperCase(),
                style: TextStyle(
                  color: resolveColor('t2'),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                imageMap['name'],
                style: TextStyle(
                  color: resolveColor('t1'),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      );
    }
    if (imageMap['localPath'] != null) {
      if (!kIsWeb) {
        return Image.file(
          File(
            imageMap['localPath'],
          ),
          fit: BoxFit.cover,
        );
      } else {
        return Image.network(
          imageMap['localPath'],
          fit: BoxFit.cover,
        );
      }
    }
    return MiNetworkImage.internal(
      cubit: cubit,
      widgetArgs: widgetArgs,
      imageUrl: imageMap['s3Path'],
    );
  }

  /// Pick images from camera or gallery
  static Future<void> pickImage({
    required BuildContext context,
    required ImageSource source,
    required bool allowMultiple,
    required List<String>? allowedExtensions,
    required double? maxUploadSize,
    required Future<void> Function({required BuildContext context, required dynamic imagePickerResult}) processImagePickerResult,
  }) async {
    final ImagePicker picker = ImagePicker();
    dynamic imagePickerResult;
    int? imageQuality;
    double? maxHeight;
    double? maxWidth;
    if (maxUploadSize == null) {
      imageQuality = 100;
      maxHeight = 1000;
      maxWidth = 1000;
    }
    if (source == ImageSource.camera) {
      imagePickerResult = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: imageQuality,
        maxHeight: maxHeight,
        maxWidth: maxWidth,
      );
    } else {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions ?? ['jpg', 'png', 'jpeg', 'webp'],
        allowMultiple: allowMultiple,
      );
      imagePickerResult = result?.xFiles ?? [];
    }
    if (context.mounted) {
      processImagePickerResult(context: context, imagePickerResult: imagePickerResult);
    }
  }

  /// Update image path in cubit
  static void updateImagePath({
    required dynamic imageMaps,
    required bool allowMultiple,
    required MiCubit? cubit,
    required String imagePathKey,
    required Map? widgetArgs,
    bool includeNotUploaded = false,
  }) {
    dynamic updatedImagePath;
    for (var imageMap in imageMaps) {
      if (includeNotUploaded || (imageMap['state'] == 'uploaded')) {
        if (allowMultiple) {
          updatedImagePath ??= [];
          updatedImagePath.add(imageMap['s3Path']);
        } else {
          updatedImagePath = imageMap['s3Path'];
        }
      }
    }
    cubit?.updateData(
      key: imagePathKey,
      value: updatedImagePath,
      widgetArgs: widgetArgs,
    );
  }

  /// Build max size label widget
  static Widget buildMaxSizeLabel({
    required double? maxUploadSize,
    required Color? Function(String?) resolveColor,
  }) {
    if (maxUploadSize != null) {
      String label = 'Maximum upload size: ';
      RegExp regex = RegExp(r'([.]*0)(?!.*\d)');
      if (maxUploadSize >= 1024) {
        String sizeStr = (maxUploadSize / 1024)
            .toStringAsFixed(1)
            .replaceAll(regex, '');
        label += '$sizeStr MB';
      } else {
        String sizeStr =
            maxUploadSize.toStringAsFixed(1).replaceAll(regex, '');
        label += '$sizeStr KB';
      }
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: resolveColor('t3'),
            fontWeight: FontWeight.w400,
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  /// Build bottom popup modal for source selection
  static Widget buildBottomPopUp({
    required BuildContext context,
    required Color? Function(String?) resolveColor,
    required Future<void> Function({required BuildContext context, required ImageSource source}) pickImage,
  }) {
    return Card(
      margin: const EdgeInsets.all(15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            (!kIsWeb)
                ? ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.camera_alt_outlined,
                        color: resolveColor('t1')),
                    title: Text(
                      'Camera',
                      style: TextStyle(fontSize: 17, color: resolveColor('t1')),
                    ),
                    onTap: () async {
                      await pickImage(context: context, source: ImageSource.camera);
                      if (context.mounted) GoRouter.of(context).pop();
                    },
                  )
                : const SizedBox.shrink(),
            (!kIsWeb)
                ? const Divider(
                    indent: 10,
                    endIndent: 10,
                    height: 8,
                    thickness: 1.5,
                  )
                : const SizedBox.shrink(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.add_photo_alternate_outlined,
                  color: resolveColor('t1')),
              title: Text(
                'Gallery',
                style: TextStyle(fontSize: 17, color: resolveColor('t1')),
              ),
              onTap: () async {
                await pickImage(context: context, source: ImageSource.gallery);
                if (context.mounted) GoRouter.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
