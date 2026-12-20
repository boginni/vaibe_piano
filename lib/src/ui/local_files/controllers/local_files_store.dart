import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/local_files/local_folder_enum.dart';

class LocalFilesStore extends ChangeNotifier {
  Map<LocalFolderEnum, String> _folders = const {};
  bool _canOpenFolders = false;
  Failure? _failure;

  Map<LocalFolderEnum, String> get folders => _folders;

  set folders(Map<LocalFolderEnum, String> newFolders) {
    _folders = newFolders;
    notifyListeners();
  }

  bool get canOpenFolders => _canOpenFolders;

  set canOpenFolders(bool isAbleToOpen) {
    _canOpenFolders = isAbleToOpen;
    notifyListeners();
  }

  Failure? get failure => _failure;

  set failure(Failure? newFailure) {
    _failure = newFailure;
    notifyListeners();
  }
}
