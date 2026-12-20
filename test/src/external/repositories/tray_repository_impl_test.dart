import 'package:flutter_test/flutter_test.dart';
import 'package:platform_io/platform_io.dart';
import 'package:vaibe_piano/src/domain/dto/entities/app/tray_menu_entity.dart';
import 'package:vaibe_piano/src/external/datasources/tray_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/tray_repository_impl.dart';
import 'package:vaibe_piano/src/external/stores/tray_store.dart';

class _Tray implements TrayDatasource {
  bool supported = true;
  bool? menuOnClick;
  void Function()? onOpen;
  void Function()? onQuit;
  void Function()? onClose;
  int shows = 0;
  int hides = 0;
  int quits = 0;
  int removes = 0;

  @override
  bool get isSupported => supported;

  @override
  void showIcon({
    required String iconAsset,
    required TrayMenuEntity menu,
    required bool doesClickOpenMenu,
    required void Function() onOpen,
    required void Function() onQuit,
  }) {
    menuOnClick = doesClickOpenMenu;
    this.onOpen = onOpen;
    this.onQuit = onQuit;
  }

  @override
  void removeIcon() => removes++;

  @override
  void watchClose(void Function() onClose) => this.onClose = onClose;

  @override
  void stopWatchingClose() => onClose = null;

  @override
  void showWindow() => shows++;

  @override
  void hideWindow() => hides++;

  @override
  Future<void> quitApp() async => quits++;
}

class _Host implements HostPlatformDatasource {
  _Host(this.platform);

  @override
  final HostPlatformEnum platform;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const menu = TrayMenuEntity(tooltip: 'V', open: 'Open', quit: 'Quit');

  late _Tray tray;

  TrayRepositoryImpl repository(HostPlatformEnum platform) =>
      TrayRepositoryImpl(
        tray = _Tray(),
        _Host(platform),
        store: TrayStore(),
        iconAsset: 'tray.png',
      );

  test('given nothing kept running '
      'when the app is asked to quit '
      'then it quits', () async {
    expect(
      (await repository(HostPlatformEnum.linux).hidesOnExitRequest()).success,
      isFalse,
    );
  });

  test(
    'given the app kept running on Linux '
    'when its window is closed, then the icon opens it '
    'then it hides and comes back, and a request to quit hides it too',
    () async {
      final linux = repository(HostPlatformEnum.linux);

      await linux.keepRunning(menu);
      tray.onClose!();
      tray.onOpen!();

      expect(tray.hides, 1);
      expect(tray.shows, 1);
      expect(tray.menuOnClick, isFalse);
      expect((await linux.hidesOnExitRequest()).success, isTrue);
    },
  );

  test('given the app kept running '
      'when Quit is picked on the icon '
      'then the request to quit that follows quits', () async {
    final windows = repository(HostPlatformEnum.windows);

    await windows.keepRunning(menu);
    tray.onQuit!();

    expect(tray.quits, 1);
    expect((await windows.hidesOnExitRequest()).success, isFalse);
  });

  test(
    'given the app kept running on macOS '
    'when it is asked to quit '
    'then it quits: that is Cmd+Q, and the icon opens its menu on a click',
    () async {
      final macos = repository(HostPlatformEnum.macos);

      await macos.keepRunning(menu);

      expect((await macos.hidesOnExitRequest()).success, isFalse);
      expect(tray.menuOnClick, isTrue);
    },
  );

  test('given the app kept running '
      'when that is switched off '
      'then the icon goes and closing the window quits again', () async {
    final linux = repository(HostPlatformEnum.linux);

    await linux.keepRunning(menu);
    await linux.stopKeepingRunning();

    expect(tray.removes, 1);
    expect(tray.onClose, isNull);
    expect((await linux.hidesOnExitRequest()).success, isFalse);
  });

  test('given a platform without a tray '
      'when the app is kept running '
      'then nothing changes and closing quits', () async {
    final linux = TrayRepositoryImpl(
      tray = _Tray()..supported = false,
      _Host(HostPlatformEnum.linux),
      store: TrayStore(),
      iconAsset: 'tray.png',
    );

    await linux.keepRunning(menu);

    expect(tray.onClose, isNull);
    expect((await linux.hidesOnExitRequest()).success, isFalse);
  });
}
