import 'package:flutter/foundation.dart';

class ViolinStore extends ChangeNotifier {
  final Map<int, int> pointerNotes = {};

  double _zoom = 1.3;
  double get zoom => _zoom;
  set zoom(double newZoom) {
    _zoom = newZoom;
    notifyListeners();
  }

  double _width = 234;
  double get width => _width;
  set width(double newWidth) {
    _width = newWidth;
    notifyListeners();
  }
}
