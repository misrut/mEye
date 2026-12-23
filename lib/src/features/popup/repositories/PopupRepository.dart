import 'dart:async';

class PopupRepository {
  final _controller = StreamController<Map?>.broadcast();
  Map? _popup;

  PopupRepository();

  Stream<Map?> get popupStream => _controller.stream;

  Map? get popup => _popup;

  void init() async {
    _controller.sink.add(null);
  }

  void setPopup({required Map popup}) {
    _popup = popup;
    _controller.sink.add(popup);
  }

  void removePopup() async {
    _popup = null;
    _controller.sink.add(_popup);
  }
}
