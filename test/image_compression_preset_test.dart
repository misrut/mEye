import 'package:flutter_test/flutter_test.dart';
import 'package:meye/src/core/utils/ImageCompressionPreset.dart';

void main() {
  group('ImageCompressionPreset.resolve fallback to high', () {
    test('null, empty, unknown and non-string values resolve to high', () {
      for (final value in <Object?>[
        null,
        '',
        'bogus',
        42,
        true,
        ['high'],
        '\${global.user.MY_PRIVILEGES.SETTINGS.menu.image_compression}',
      ]) {
        expect(ImageCompressionPreset.resolve(value).level, 'high',
            reason: 'value: $value');
      }
    });

    test('unresolved template text resolves to high', () {
      expect(
        ImageCompressionPreset.resolve('\${unresolved.template}').level,
        'high',
      );
    });
  });

  group('ImageCompressionPreset.resolve normalisation', () {
    test('is case and whitespace insensitive', () {
      expect(ImageCompressionPreset.resolve('  MEDIUM ').level, 'medium');
      expect(ImageCompressionPreset.resolve('Low').level, 'low');
      expect(ImageCompressionPreset.resolve('\tNONE\n').level, 'none');
    });
  });

  group('ImageCompressionPreset table', () {
    test('high equals the original hardcoded recipe', () {
      final high = ImageCompressionPreset.resolve('high');
      expect(high.skip, isFalse);
      expect(high.quality, 65);
      expect(high.minWidth, 500);
      expect(high.minHeight, 800);
      expect(high.inSampleSize, 2);
      expect(high.legacyJpegPass, isTrue);
      expect(high.cameraMaxDimension, 1000);
    });

    test('none skips processing and has no camera cap', () {
      final none = ImageCompressionPreset.resolve('none');
      expect(none.skip, isTrue);
      expect(none.legacyJpegPass, isFalse);
      expect(none.cameraMaxDimension, isNull);
    });

    test('only none has an image size ceiling (15 MB)', () {
      expect(ImageCompressionPreset.resolve('none').maxImageSizeKb, 15360);
      for (final level in ['low', 'medium', 'high']) {
        expect(ImageCompressionPreset.resolve(level).maxImageSizeKb, isNull,
            reason: level);
      }
    });

    test('only none skips', () {
      for (final level in ['low', 'medium', 'high']) {
        expect(ImageCompressionPreset.resolve(level).skip, isFalse,
            reason: level);
      }
    });

    test('quality and minWidth strictly increase high < medium < low', () {
      final high = ImageCompressionPreset.resolve('high');
      final medium = ImageCompressionPreset.resolve('medium');
      final low = ImageCompressionPreset.resolve('low');
      expect(high.quality < medium.quality, isTrue);
      expect(medium.quality < low.quality, isTrue);
      expect(high.minWidth < medium.minWidth, isTrue);
      expect(medium.minWidth < low.minWidth, isTrue);
    });
  });
}
