import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_view/instrument_view_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/screen_layout_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/screen_view_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/sheet_width_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/song_view/lane_label_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/song_view/song_view_enum.dart';
import 'package:vaibe_piano/src/external/datasources/screen_view_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/screen_view_repository_impl.dart';

class _FakeScreenViewDatasource implements ScreenViewDatasource {
  Map<String, dynamic> saved = {};

  @override
  SharedPreferencesAsync get preferences => throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> read() async => saved;

  @override
  Future<void> write(Map<String, dynamic> view) async => saved = view;
}

void main() {
  late _FakeScreenViewDatasource datasource;
  late ScreenViewRepositoryImpl repository;

  setUp(() {
    datasource = _FakeScreenViewDatasource();
    repository = ScreenViewRepositoryImpl(datasource);
  });

  test('given nothing saved '
      'when the view is loaded '
      'then the song shows above the instrument', () async {
    expect((await repository.load()).success, const ScreenViewEntity());
  });

  test('given only the instrument saved '
      'when the view is loaded again '
      'then only the instrument shows', () async {
    await repository.save(
      const ScreenViewEntity(layout: ScreenLayoutEnum.instrument),
    );

    expect(
      (await repository.load()).success.layout,
      ScreenLayoutEnum.instrument,
    );
  });

  test('given a layout this version does not know '
      'when the view is loaded '
      'then the default one shows', () async {
    datasource.saved = {'layout': 'tiles'};

    expect((await repository.load()).success, const ScreenViewEntity());
  });

  test('given falling notes onto a violin saved '
      'when the view is loaded again '
      'then they come back', () async {
    const view = ScreenViewEntity(
      songView: SongViewEnum.fallingAndSheet,
      instrumentView: InstrumentViewEnum.violin,
    );
    await repository.save(view);

    expect((await repository.load()).success, view);
  });

  test('given the sheet set to the page width '
      'when the view is loaded again '
      'then it is still a page wide', () async {
    const view = ScreenViewEntity(sheetWidth: SheetWidthEnum.page);
    await repository.save(view);

    expect((await repository.load()).success, view);
  });

  test('given the practice panel left open '
      'when the view is loaded again '
      'then it is open', () async {
    await repository.save(const ScreenViewEntity(practicePanelOpen: true));

    expect((await repository.load()).success.practicePanelOpen, isTrue);
  });

  test('given note names chosen for the falling notes '
      'when the view is loaded again '
      'then they show names', () async {
    const view = ScreenViewEntity(laneLabel: LaneLabelEnum.note);
    await repository.save(view);

    expect((await repository.load()).success, view);
  });
}
