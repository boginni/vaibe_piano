import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/local_files/local_folder_enum.dart';

class LocalFilesStore extends ChangeNotifier {
  Map<LocalFolderEnum, String> _folders = const {};
  Failure? _failure;

  // Where each is, empty until found.
  Map<LocalFolderEnum, String> get folders => _folders;

  set folders(Map<LocalFolderEnum, String> value) {
    _folders = value;
    notifyListeners();
  }

  Failure? get failure => _failure;

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }
}
