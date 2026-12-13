import '../../domain/dto/entities/devices/audio_output_target_enum.dart';
import '../datasources/soloud_routes_datasource.dart';

class SoloudRoutesStore {
  final Map<AudioOutputTargetEnum, List<RoutedBus>> buses = {};
  final Map<AudioOutputTargetEnum, String> devices = {};
  int usedTaps = 0;
}
