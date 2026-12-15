import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vaibe_piano/src/domain/failures/recommended_sound_fonts_failure.dart';
import 'package:vaibe_piano/src/external/datasources/recommended_sound_fonts_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/recommended_sound_fonts_repository_impl.dart';

class _Bundle extends CachingAssetBundle {
  _Bundle(this.text);

  final String text;

  @override
  Future<ByteData> load(String key) async {
    return ByteData.sublistView(Uint8List.fromList(text.codeUnits));
  }
}

const _remote = '''
{"soundFonts": [{"title": "Remote", "website": "https://remote.example",
  "icon": null, "description": {"en": "From the repository", "pt": "Do repositório"}}]}
''';

const _local = '''
{"soundFonts": [{"title": "Local", "website": "https://local.example",
  "icon": "https://local.example/favicon.ico", "description": {"en": "Local"}}]}
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  RecommendedSoundFontsRepositoryImpl repository({
    required http.Client client,
    bool readsLocalCopy = false,
  }) => RecommendedSoundFontsRepositoryImpl(
    RecommendedSoundFontsDatasource(
      client,
      _Bundle(_local),
      readsLocalCopy: readsLocalCopy,
    ),
  );

  final online = MockClient((request) async => http.Response(_remote, 200));
  final offline = MockClient(
    (request) async => throw http.ClientException('offline'),
  );

  test('given the repository reachable '
      'when the list is asked for '
      "then it is the repository's, in the player's language", () async {
    final recommended = (await repository(client: online).list()).success;

    expect(recommended.soundFonts.single.title, 'Remote');
    expect(
      recommended.soundFonts.single.descriptionIn('pt'),
      'Do repositório',
    );
    expect(
      recommended.soundFonts.single.descriptionIn('de'),
      'From the repository',
    );
  });

  test('given the app offline '
      'when the list is asked for '
      'then it fails as offline, with no list', () async {
    final result = await repository(client: offline).list();

    expect(
      result.failure,
      isA<RecommendedSoundFontsFailure>().having(
        (failure) => failure.isOffline,
        'isOffline',
        isTrue,
      ),
    );
  });

  test('given the repository answering with an error '
      'when the list is asked for '
      'then it fails, not as offline', () async {
    final notFound = MockClient((request) async => http.Response('', 404));

    final result = await repository(client: notFound).list();

    expect(
      result.failure,
      isA<RecommendedSoundFontsFailure>().having(
        (failure) => failure.isOffline,
        'isOffline',
        isFalse,
      ),
    );
  });

  test('given a debug build '
      'when the list is asked for, online or not '
      "then it is the app's own copy", () async {
    for (final client in [online, offline]) {
      final result = await repository(
        client: client,
        readsLocalCopy: true,
      ).list();

      expect(result.success.soundFonts.single.title, 'Local');
    }
  });

  test('given the copy the app ships '
      'when it is read '
      'then every SoundFont has a title, a website and English and '
      'Portuguese descriptions', () async {
    final recommended = (await RecommendedSoundFontsRepositoryImpl(
      RecommendedSoundFontsDatasource(
        offline,
        rootBundle,
        readsLocalCopy: true,
      ),
    ).list()).success;

    expect(recommended.soundFonts, isNotEmpty);

    for (final soundFont in recommended.soundFonts) {
      expect(soundFont.title, isNotEmpty);
      expect(Uri.parse(soundFont.website).scheme, 'https');
      expect(soundFont.descriptions.keys, containsAll(['en', 'pt']));
    }
  });
}
