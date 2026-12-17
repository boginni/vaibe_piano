import 'dart:convert';

import 'package:app_assets/app_assets.dart';
import 'package:flutter/services.dart';

class LevelsDatasource {
  const LevelsDatasource(this.assets);

  final AssetBundle assets;

  Future<List<Map<String, dynamic>>> read() async =>
      (jsonDecode(await assets.loadString(AppAssetsLevels.catalogue)) as List)
          .cast<Map<String, dynamic>>();

  Future<Uint8List> readFile(String name) async {
    final fileBytes = await assets.load(AppAssetsLevels.file(name));

    return fileBytes.buffer.asUint8List(
      fileBytes.offsetInBytes,
      fileBytes.lengthInBytes,
    );
  }
}
