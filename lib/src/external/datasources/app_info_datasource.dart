import 'package:package_info_plus/package_info_plus.dart';

class AppInfoDatasource {
  const AppInfoDatasource();

  Future<PackageInfo> read() => PackageInfo.fromPlatform();
}
