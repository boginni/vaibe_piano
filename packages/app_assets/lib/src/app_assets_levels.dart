import 'const.dart';

class AppAssetsLevels {
  const AppAssetsLevels._();

  static const _prefix = 'packages/$packageName/assets/levels';

  static const catalogue = '$_prefix/levels.json';

  static String file(String name) => '$_prefix/$name';
}
