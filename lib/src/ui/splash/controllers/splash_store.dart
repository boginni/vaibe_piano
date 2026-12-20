import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/splash/day_part_enum.dart';

class SplashStore extends ChangeNotifier {
  DayPartEnum? _dayPart;

  DayPartEnum? get dayPart => _dayPart;

  set dayPart(DayPartEnum? newDayPart) {
    _dayPart = newDayPart;
    notifyListeners();
  }
}
