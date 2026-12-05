import 'package:flutter/services.dart';

class ClipboardDatasource {
  const ClipboardDatasource();

  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  Future<String?> read() async =>
      (await Clipboard.getData(Clipboard.kTextPlain))?.text;
}
