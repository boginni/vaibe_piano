import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_view_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/practice_layout_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/practice_view_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sheet_width_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/song_view_enum.dart';
import 'package:vaibe_piano/src/external/datasources/practice_view_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/practice_view_repository_impl.dart';

class _FakePracticeViewDatasource implements PracticeViewDatasource {
  Map<String, dynamic> saved = {};

  @override
  SharedPreferencesAsync get preferences => throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> read() async => saved;

  @override
  Future<void> write(Map<String, dynamic> view) async => saved = view;
}

void main() {
  late _FakePracticeViewDatasource datasource;
  late PracticeViewRepositoryImpl repository;

  setUp(() {
    datasource = _FakePracticeViewDatasource();
    repository = PracticeViewRepositoryImpl(datasource);
  });

  test('given nothing saved '
      'when the view is loaded '
      'then the song shows above the instrument', () async {
    expect((await repository.load()).success, const PracticeViewEntity());
  });

  test('given only the instrument saved '
      'when the view is loaded again '
      'then only the instrument shows', () async {
    await repository.save(
      const PracticeViewEntity(layout: PracticeLayoutEnum.instrument),
    );

    expect(
      (await repository.load()).success.layout,
      PracticeLayoutEnum.instrument,
    );
  });

  test('given a layout this version does not know '
      'when the view is loaded '
      'then the default one shows', () async {
    datasource.saved = {'layout': 'tiles'};

    expect((await repository.load()).success, const PracticeViewEntity());
  });

  test('given falling notes onto a violin saved '
      'when the view is loaded again '
      'then they come back', () async {
    const view = PracticeViewEntity(
      songView: SongViewEnum.fallingAndSheet,
      instrumentView: InstrumentViewEnum.violin,
    );
    await repository.save(view);

    expect((await repository.load()).success, view);
  });

  test('given the sheet set to the page width '
      'when the view is loaded again '
      'then it is still a page wide', () async {
    const view = PracticeViewEntity(sheetWidth: SheetWidthEnum.page);
    await repository.save(view);

    expect((await repository.load()).success, view);
  });
}
