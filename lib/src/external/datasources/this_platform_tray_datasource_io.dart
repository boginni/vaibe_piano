import 'package:platform_io/platform_io.dart';

import '../stores/native_tray_store.dart';
import 'native_tray_datasource.dart';
import 'no_tray_datasource.dart';
import 'tray_datasource.dart';

TrayDatasource trayDatasource() =>
    HostPlatformDatasource.forThisPlatform().platform.isDesktop
    ? NativeTrayDatasource(store: NativeTrayStore())
    : const NoTrayDatasource();
