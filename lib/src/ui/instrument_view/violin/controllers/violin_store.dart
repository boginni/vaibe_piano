import 'package:flutter/foundation.dart';

class ViolinStore extends ChangeNotifier {
  final Map<int, int> pointerNotes = {};

  double _zoom = 1.3;
  double get zoom => _zoom;
  set zoom(double value) {
    _zoom = value;
    notifyListeners();
  }

  double _width = 234;
  double get width => _width;
  set width(double value) {
    _width = value;
    notifyListeners();
  }
}
