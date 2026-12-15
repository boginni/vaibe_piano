import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_io/platform_io.dart';
import 'package:vaibe_piano/src/external/datasources/open_with_datasource.dart';

class _Host implements HostPlatformDatasource {
  const _Host(this.platform);

  @override
  final HostPlatformEnum platform;

  @override
  Map<String, String> get environment => const {};

  @override
  String get pathSeparator => '/';

  @override
  String? get homeFolder => null;

  @override
  String? get temporaryFolder => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('vaibe_piano/open_with');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> calls;

  setUp(() {
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);

      return call.method == 'launchFiles' ? ['/scores/minuet.mxl'] : null;
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<void> sendFromRunner(List<String> paths) =>
      messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('openFiles', paths),
        ),
        (_) {},
      );

  test('given the app started with a file '
      'when its launch files are asked for '
      'then the runner gives it', () async {
    const datasource = OpenWithDatasource(_Host(HostPlatformEnum.linux));

    expect(await datasource.launchFiles(), ['/scores/minuet.mxl']);
  });

  test('given the app listening '
      'when the runner sends files opened with it '
      'then each comes, the runner told to send them', () async {
    const datasource = OpenWithDatasource(_Host(HostPlatformEnum.windows));
    final opened = <String>[];

    final subscription = datasource.openedFiles().listen(opened.add);
    await pumpEventQueue();
    await sendFromRunner(['/a.mxl', '/b.musicxml']);
    await pumpEventQueue();
    await subscription.cancel();

    expect(calls, ['watch']);
    expect(opened, ['/a.mxl', '/b.musicxml']);
  });

  test('given a browser '
      'when files are asked for '
      'then there are none, and the runner is never called', () async {
    const datasource = OpenWithDatasource(_Host(HostPlatformEnum.web));

    expect(await datasource.launchFiles(), isEmpty);
    expect(await datasource.openedFiles().isEmpty, isTrue);
    expect(calls, isEmpty);
  });
}
