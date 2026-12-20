/// Decides when the controller of a `textField` must follow the data bound to it.
///
/// A text field keeps one controller per key for the life of the page, so a bottom sheet reopened for
/// another record would show the old text. The controller follows the data whenever the data changed
/// since the last build; while the data is unchanged, the controller (what the user is typing) wins.
class TextFieldSync {
  const TextFieldSync._();

  /// The text a field shows for [data]: empty for null.
  static String textFor(dynamic data) => data == null ? '' : data.toString();

  /// The text to put into the controller, or null to leave it alone.
  ///
  /// [lastSeen] is [textFor] of the data at the previous build (null the first time).
  static String? nextText({
    required String controllerText,
    required dynamic data,
    required String? lastSeen,
  }) {
    final current = textFor(data);
    if (lastSeen == null) return null;
    // Data not changed since the last build: the user may be mid-keystroke, before the data catches up.
    if (current == lastSeen) return null;
    if (current == controllerText) return null;
    // A number field stores 1.5 while the user has typed "1.50" or "1.": same value, keep their text.
    if (data is num && num.tryParse(controllerText.trim()) == data) return null;
    return current;
  }
}
