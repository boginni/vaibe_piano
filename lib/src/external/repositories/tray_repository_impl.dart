import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:platform_io/platform_io.dart';

import '../../domain/dto/entities/app/tray_menu_entity.dart';
import '../../domain/failures/tray_failure.dart';
import '../../domain/repositories/tray_repository.dart';
import '../datasources/tray_datasource.dart';
import '../stores/tray_store.dart';

class TrayRepositoryImpl implements TrayRepository {
  const TrayRepositoryImpl(
    this.datasource,
    this.host, {
    required this.store,
    required this.iconAsset,
  });

  final TrayDatasource datasource;
  final HostPlatformDatasource host;
  final TrayStore store;
  final String iconAsset;

  @override
  Future<Result<void>> keepRunning(TrayMenuEntity menu) async {
    try {
      if (datasource.isSupported == false) {
        return const Result.success();
      }

      final isMacOS = host.platform == HostPlatformEnum.macos;

      datasource.showIcon(
        iconAsset: iconAsset,
        menu: menu,
        doesClickOpenMenu: isMacOS,
        onOpen: datasource.showWindow,
        onQuit: () {
          store.quitting = true;
          unawaited(datasource.quitApp());
        },
      );
      datasource.watchClose(datasource.hideWindow);
      store.running = true;

      return const Result.success();
    } catch (e, s) {
      return Result.failure(TrayFailure(e, s));
    }
  }

  @override
  Future<Result<void>> stopKeepingRunning() async {
    try {
      store.running = false;
      datasource
        ..stopWatchingClose()
        ..removeIcon();

      return const Result.success();
    } catch (e, s) {
      return Result.failure(TrayFailure(e, s));
    }
  }

  @override
  Future<Result<bool>> hidesOnExitRequest() async {
    try {
      final isOnMacos = host.platform == HostPlatformEnum.macos;

      return Result.success(
        store.running && !store.quitting && isOnMacos == false,
      );
    } catch (e, s) {
      return Result.failure(TrayFailure(e, s));
    }
  }

  @override
  Future<Result<void>> hideWindow() async {
    try {
      datasource.hideWindow();

      return const Result.success();
    } catch (e, s) {
      return Result.failure(TrayFailure(e, s));
    }
  }
}
