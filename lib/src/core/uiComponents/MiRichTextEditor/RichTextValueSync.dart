/// Decides when [MiRichTextEditor] must reload its document from the bound
/// value.
///
/// Edits are written to state asynchronously, so a rebuild can still carry a
/// value this editor wrote a moment ago (fast typing). Reloading on that echo
/// would drop the newer keystrokes and reset the cursor; only a value this
/// editor never wrote (list row removed, data reloaded) is an outside change.
class RichTextValueSync {
  String? _current;
  final Set<String?> _pendingWrites = {};

  RichTextValueSync(this._current);

  String? get current => _current;

  /// Records an edit. Returns false when nothing changed (no write needed).
  bool wrote(String? value) {
    if (value == _current) return false;
    _current = value;
    _pendingWrites.add(value);
    return true;
  }

  /// Returns true when [bound] is an outside change the editor must load.
  bool shouldReload(String? bound) {
    if (bound == _current) {
      _pendingWrites.clear();
      return false;
    }
    if (_pendingWrites.contains(bound)) {
      return false;
    }
    _pendingWrites.clear();
    _current = bound;
    return true;
  }
}
