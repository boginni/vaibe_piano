import '../datasources/soloud_keys_datasource.dart';

class SoloudKeysStore {
  final Map<String, SoloudKeysChannel> channels = {};
  bool isOpen = false;
  int loadCount = 0;
}
