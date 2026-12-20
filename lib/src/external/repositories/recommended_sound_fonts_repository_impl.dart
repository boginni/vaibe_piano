import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:http/http.dart' as http;

import '../../domain/dto/entities/recommended_sound_fonts/recommended_sound_fonts_entity.dart';
import '../../domain/failures/recommended_sound_fonts_failure.dart';
import '../../domain/repositories/recommended_sound_fonts_repository.dart';
import '../datasources/recommended_sound_fonts_datasource.dart';
import '../dto/models/recommended_sound_font_model.dart';

class RecommendedSoundFontsRepositoryImpl
    implements RecommendedSoundFontsRepository {
  const RecommendedSoundFontsRepositoryImpl(this.datasource);

  final RecommendedSoundFontsDatasource datasource;

  @override
  Future<Result<RecommendedSoundFontsEntity>> list() async {
    try {
      return Result.success(
        RecommendedSoundFontsEntity(
          soundFonts: RecommendedSoundFontModel.listFromJson(
            await datasource.read(),
          ),
        ),
      );
    } catch (e, s) {
      return Result.failure(
        RecommendedSoundFontsFailure(
          e,
          s,
          isOffline: e is TimeoutException || e is http.ClientException,
        ),
      );
    }
  }
}
