import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugPrint, defaultTargetPlatform, kDebugMode, kIsWeb;
import 'package:flutter_image_compress/flutter_image_compress.dart'
    show CompressFormat, FlutterImageCompress;
import 'package:image_picker/image_picker.dart';
import 'package:meye/src/core/utils/ImageCompressionPreset.dart';
import 'package:path/path.dart' as p;

/// File handling shared by the picker and uploader across web and native apps.
class ImageFileUtil {
  static bool get supportsFileCompression =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  // Browser paths are blob URLs; only the file name has the original extension.
  static bool isImage(XFile file) => [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
    'bmp',
  ].contains(file.name.split('.').last.toLowerCase());

  /// Compress images before upload, using bytes on web and files on native.
  /// Compression is optional: unsupported platforms and failures keep the input.
  /// [level] is a compression level name (see ImageCompressionPreset); absent or
  /// unknown values use 'high'.
  static Future<XFile> compressImage(XFile file, {Object? level}) async {
    final preset = ImageCompressionPreset.resolve(level);
    if (preset.skip) return file;
    if (!isImage(file) || (!kIsWeb && !supportsFileCompression)) return file;

    final quality = preset.quality;
    final minWidth = preset.minWidth;
    final minHeight = preset.minHeight;
    try {
      if (kIsWeb) {
        final original = await file.readAsBytes();
        final compressed = await FlutterImageCompress.compressWithList(
          original,
          quality: quality,
          format: CompressFormat.webp,
          minWidth: minWidth,
          minHeight: minHeight,
        );
        // Canvas can silently return PNG when WebP encoding is unsupported.
        // Only rename verified WebP output, and never upload a larger result.
        if (compressed.length >= original.length ||
            compressed.length < 12 ||
            String.fromCharCodes(compressed, 0, 4) != 'RIFF' ||
            String.fromCharCodes(compressed, 8, 12) != 'WEBP') {
          return file;
        }
        return XFile.fromData(
          compressed,
          name: '${p.basenameWithoutExtension(file.name)}.webp',
          mimeType: 'image/webp',
          length: compressed.length,
        );
      }

      final targetPath = p.join(
        p.dirname(file.path),
        '${DateTime.now().microsecondsSinceEpoch}.webp',
      );
      return await FlutterImageCompress.compressAndGetFile(
            file.path,
            targetPath,
            quality: quality,
            format: CompressFormat.webp,
            minWidth: minWidth,
            minHeight: minHeight,
            inSampleSize: preset.inSampleSize,
          ) ??
          file;
    } catch (error) {
      if (kDebugMode) debugPrint('ImageFileUtil: compression warning: $error');
      return file;
    }
  }

  /// Web XFile conversion requires bytes; native pickers can keep using paths.
  static Future<List<XFile>> pickFiles({
    required bool allowMultiple,
    required List<String> allowedExtensions,
  }) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
      allowMultiple: allowMultiple,
      withData: kIsWeb,
    );
    return result?.xFiles ?? [];
  }

  /// ProImageEditor outputs JPEG by default. Native compression needs a real
  /// file, while web previews and uploads use a browser-backed XFile.
  static Future<XFile> createEditedImage(Uint8List bytes) async {
    final name = '${DateTime.now().microsecondsSinceEpoch}.jpg';
    if (kIsWeb) {
      return XFile.fromData(bytes, name: name, mimeType: 'image/jpeg');
    }
    final file = File(p.join(Directory.systemTemp.path, name));
    await file.writeAsBytes(bytes);
    return XFile(file.path, name: name, mimeType: 'image/jpeg');
  }
}
