import 'dart:async';

class SnackbarRepository {
  final _controller = StreamController<Map?>.broadcast();
  Map? _snackbar;

  SnackbarRepository();

  Stream<Map?> get snackbarStream => _controller.stream;

  Map? get snackbar => _snackbar;

  void init() async {
    _controller.sink.add(null);
  }

  void showSnackbar({required Map snackbar}) {
    _snackbar = snackbar;
    _controller.sink.add(_snackbar);
  }

  void removeSnackbar() async {
    _snackbar = null;
    _controller.sink.add(_snackbar);
  }
}
