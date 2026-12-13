import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/about/app_info_entity.dart';

class AboutStore extends ChangeNotifier {
  AppInfoEntity? _info;

  /// Null until it is read.
  AppInfoEntity? get info => _info;

  set info(AppInfoEntity? value) {
    _info = value;
    notifyListeners();
  }
}
