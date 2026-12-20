import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/about/app_info_entity.dart';

class AboutStore extends ChangeNotifier {
  AppInfoEntity? _info;

  AppInfoEntity? get info => _info;

  set info(AppInfoEntity? newInfo) {
    _info = newInfo;
    notifyListeners();
  }
}
