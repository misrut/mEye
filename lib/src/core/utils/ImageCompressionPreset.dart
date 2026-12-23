/// Compression levels for picker uploads. Pure Dart (no plugin imports) so the
/// table and resolution rules can be unit-tested without a device.
///
/// Callers pass the raw `compressionLevel` value from JSON; [resolve] maps any
/// missing, unknown or unresolved value to [defaultLevel] ('high'), which is
/// the behaviour mEye shipped before levels existed.
class ImageCompressionPreset {
  static const String defaultLevel = 'high';

  /// Canonical level name (lowercase).
  final String level;

  /// When true, the file is uploaded untouched (no re-encode, no resize).
  final bool skip;

  /// WebP/JPEG quality passed to the compressor.
  final int quality;
  final int minWidth;
  final int minHeight;
  final int inSampleSize;

  /// Whether the extra JPEG quality-40 pass runs on native platforms.
  final bool legacyJpegPass;

  /// Longest edge (px) requested from the camera. Null means no cap.
  final double? cameraMaxDimension;

  /// Largest image (KB) this level accepts. Null means no limit. Only the
  /// level that uploads the original file sets one; other levels shrink the
  /// image, so their size is bounded by the compression itself.
  final double? maxImageSizeKb;

  const ImageCompressionPreset._({
    required this.level,
    required this.skip,
    required this.quality,
    required this.minWidth,
    required this.minHeight,
    required this.inSampleSize,
    required this.legacyJpegPass,
    required this.cameraMaxDimension,
    this.maxImageSizeKb,
  });

  /// The single source of truth for every compression preset.
  static const Map<String, ImageCompressionPreset> _presets = {
    'none': ImageCompressionPreset._(
      level: 'none',
      skip: true,
      quality: 100,
      minWidth: 0,
      minHeight: 0,
      inSampleSize: 1,
      legacyJpegPass: false,
      cameraMaxDimension: null,
      maxImageSizeKb: 15360,
    ),
    'low': ImageCompressionPreset._(
      level: 'low',
      skip: false,
      quality: 90,
      minWidth: 1600,
      minHeight: 2400,
      inSampleSize: 1,
      legacyJpegPass: false,
      cameraMaxDimension: 3000,
    ),
    'medium': ImageCompressionPreset._(
      level: 'medium',
      skip: false,
      quality: 80,
      minWidth: 1080,
      minHeight: 1920,
      inSampleSize: 1,
      legacyJpegPass: false,
      cameraMaxDimension: 2000,
    ),
    'high': ImageCompressionPreset._(
      level: 'high',
      skip: false,
      quality: 65,
      minWidth: 500,
      minHeight: 800,
      inSampleSize: 2,
      legacyJpegPass: true,
      cameraMaxDimension: 1000,
    ),
  };

  /// Resolves a raw level value. Case-insensitive and whitespace-tolerant.
  /// Null, non-string, empty, unknown or unresolved template values fall back
  /// to [defaultLevel].
  static ImageCompressionPreset resolve(Object? level) {
    if (level is String) {
      final normalized = level.trim().toLowerCase();
      final preset = _presets[normalized];
      if (preset != null) return preset;
    }
    return _presets[defaultLevel]!;
  }
}
