import 'package:parchment/codecs.dart';
import 'package:parchment/parchment.dart';

/// Markdown <-> Parchment conversion used by [MiRichTextEditor].
///
/// The stored value is plain Markdown limited to: paragraphs, `**bold**`,
/// `_italic_`, `###` headings, `-` / `1.` lists and `[text](url)` links.
/// Anything else the editor can hold (underline, code, quotes, embeds, text
/// direction, other heading levels) is reduced to that subset on encode, so
/// pasted or shortcut-applied styles can never make encoding fail.
class RichTextMarkdown {
  static const ParchmentMarkdownCodec codec =
      ParchmentMarkdownCodec(unorderedListToken: '-');

  static final Set<String> _inlineKeys = {
    ParchmentAttribute.bold.key,
    ParchmentAttribute.italic.key,
    ParchmentAttribute.link.key,
  };
  static final Set<String?> _blockValues = {
    ParchmentAttribute.ul.value,
    ParchmentAttribute.ol.value,
  };

  static ParchmentDocument decode(String? markdown) {
    if (markdown == null || markdown.trim().isEmpty) {
      return ParchmentDocument();
    }
    try {
      return codec.decode(markdown);
    } catch (_) {
      // Not parseable as Markdown: keep the text rather than lose it.
      return ParchmentDocument.fromDelta(Delta()..insert('$markdown\n'));
    }
  }

  /// Returns null for an empty document so `isRequired` and
  /// "hide empty section" checks see no value.
  static String? encode(ParchmentDocument document) {
    final plainText = document.toPlainText().trim();
    if (plainText.isEmpty) {
      return null;
    }
    try {
      final markdown = codec.encode(toSupportedSubset(document)).trim();
      return markdown.isEmpty ? null : markdown;
    } catch (_) {
      return plainText;
    }
  }

  static ParchmentDocument toSupportedSubset(ParchmentDocument document) {
    final out = Delta();
    for (final op in document.toDelta().toList()) {
      final data = op.data;
      if (data is! String) {
        continue; // embeds (rules, images) have no Markdown form here
      }
      final attributes = <String, dynamic>{};
      op.attributes?.forEach((key, value) {
        if (_inlineKeys.contains(key)) {
          attributes[key] = value;
        } else if (key == ParchmentAttribute.heading.key && value != null) {
          attributes[key] = ParchmentAttribute.h3.value;
        } else if (key == ParchmentAttribute.block.key &&
            _blockValues.contains(value)) {
          attributes[key] = value;
        }
      });
      out.insert(data, attributes.isEmpty ? null : attributes);
    }
    return ParchmentDocument.fromDelta(out);
  }
}
