// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.g.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get locale_name => 'Português';

  @override
  String get locale => 'PT';

  @override
  String get vaibe_piano => 'Vaibe Piano';

  @override
  String get loading_instruments => 'Carregando instrumentos…';

  @override
  String get play_your_midi_keyboard_or_your_computer_keyboard =>
      'Toque no seu teclado MIDI, clique nas teclas ou use A–; no teclado do computador (espaço é o pedal de sustain, M o metrônomo).';

  @override
  String get no_midi_keyboard_found_plug_one_in =>
      'Nenhum teclado MIDI encontrado. Conecte um, ele se liga sozinho.';

  @override
  String get disconnected => 'Desconectado';

  @override
  String get system_default => 'Padrão do sistema';

  @override
  String get audio_output => 'Saída de áudio';

  @override
  String get instrument => 'Instrumento';

  @override
  String get sustain => 'Sustain';

  @override
  String get start_metronome_m => 'Iniciar metrônomo (M)';

  @override
  String get stop_metronome_m => 'Parar metrônomo (M)';

  @override
  String get slower => 'Mais lento';

  @override
  String get faster => 'Mais rápido';

  @override
  String x_bpm(int x) {
    return '$x BPM';
  }

  @override
  String x_4(int x) {
    return '$x/4';
  }

  @override
  String get click => 'Clique';

  @override
  String get woodblock => 'Woodblock';

  @override
  String get cowbell => 'Cowbell';

  @override
  String get hi_hat => 'Chimbal';

  @override
  String get drum_kit => 'Bateria';

  @override
  String get volume => 'Volume';

  @override
  String volume_x(int x) {
    return 'Volume $x%';
  }

  @override
  String get cutoff => 'Corte';

  @override
  String get resonance => 'Ressonância';

  @override
  String get attack => 'Ataque';

  @override
  String get chorus => 'Chorus';

  @override
  String get delay => 'Delay';

  @override
  String get reverb => 'Reverb';

  @override
  String get modulation => 'Modulação';

  @override
  String get pitch_bend => 'Pitch bend';

  @override
  String get synth_piano => 'Piano sintetizado';

  @override
  String get piano => 'Piano';

  @override
  String get chromatic_percussion => 'Percussão cromática';

  @override
  String get organ => 'Órgão';

  @override
  String get guitar => 'Violão e guitarra';

  @override
  String get bass => 'Baixo';

  @override
  String get strings => 'Cordas';

  @override
  String get ensemble => 'Conjunto';

  @override
  String get brass => 'Metais';

  @override
  String get reed => 'Palhetas';

  @override
  String get pipe => 'Sopros';

  @override
  String get synth_lead => 'Synth lead';

  @override
  String get synth_pad => 'Synth pad';

  @override
  String get synth_effects => 'Efeitos de synth';

  @override
  String get ethnic => 'Étnicos';

  @override
  String get percussive => 'Percussivos';

  @override
  String get sound_effects => 'Efeitos sonoros';

  @override
  String get drum_kits => 'Baterias';

  @override
  String get built_in => 'Embutidos';

  @override
  String get could_not_start_the_audio => 'Não foi possível iniciar o áudio';

  @override
  String get could_not_read_the_soundfont_only_the_synth_piano =>
      'Não foi possível ler o SoundFont: só o piano sintetizado está disponível.';

  @override
  String could_not_load_x(String x) {
    return 'Não foi possível carregar $x';
  }

  @override
  String could_not_use_x(String x) {
    return 'Não foi possível usar $x';
  }

  @override
  String get could_not_list_the_audio_outputs =>
      'Não foi possível listar as saídas de áudio';

  @override
  String could_not_read_x(String x) {
    return 'Não foi possível ler $x';
  }

  @override
  String get could_not_list_the_midi_devices =>
      'Não foi possível listar os dispositivos MIDI. O alsa-utils está instalado?';

  @override
  String get unknown_error => 'Erro desconhecido';

  @override
  String get open_a_song => 'Abrir uma música';

  @override
  String get scores => 'Partituras';

  @override
  String get your_parts => 'Suas partes';

  @override
  String get start_over => 'Recomeçar';

  @override
  String get close_the_song => 'Fechar a música';

  @override
  String get close => 'Fechar';

  @override
  String get you_played_it_all => 'Você tocou tudo!';

  @override
  String get every_part_is_hidden => 'Todas as partes estão ocultas';

  @override
  String get could_not_open_the_file_dialog =>
      'Não foi possível abrir a janela de arquivos';

  @override
  String could_not_open_x(String x) {
    return 'Não foi possível abrir $x';
  }
}
