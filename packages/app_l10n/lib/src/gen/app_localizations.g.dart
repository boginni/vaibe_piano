import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.g.dart';
import 'app_localizations_pt.g.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.g.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt')
  ];

  /// No description provided for @locale_name.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get locale_name;

  /// No description provided for @locale.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get locale;

  /// No description provided for @vaibe_piano.
  ///
  /// In en, this message translates to:
  /// **'Vaibe Piano'**
  String get vaibe_piano;

  /// No description provided for @loading_instruments.
  ///
  /// In en, this message translates to:
  /// **'Loading instruments…'**
  String get loading_instruments;

  /// No description provided for @play_your_midi_keyboard_or_your_computer_keyboard.
  ///
  /// In en, this message translates to:
  /// **'Play your MIDI keyboard, click the keys, or use A–; on your computer keyboard (space is the sustain pedal, M the metronome).'**
  String get play_your_midi_keyboard_or_your_computer_keyboard;

  /// No description provided for @no_midi_keyboard_found_plug_one_in.
  ///
  /// In en, this message translates to:
  /// **'No MIDI keyboard found. Plug one in, it connects automatically.'**
  String get no_midi_keyboard_found_plug_one_in;

  /// No description provided for @disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// No description provided for @system_default.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get system_default;

  /// No description provided for @audio_output.
  ///
  /// In en, this message translates to:
  /// **'Audio output'**
  String get audio_output;

  /// No description provided for @instrument.
  ///
  /// In en, this message translates to:
  /// **'Instrument'**
  String get instrument;

  /// No description provided for @sustain.
  ///
  /// In en, this message translates to:
  /// **'Sustain'**
  String get sustain;

  /// No description provided for @start_metronome_m.
  ///
  /// In en, this message translates to:
  /// **'Start metronome (M)'**
  String get start_metronome_m;

  /// No description provided for @stop_metronome_m.
  ///
  /// In en, this message translates to:
  /// **'Stop metronome (M)'**
  String get stop_metronome_m;

  /// No description provided for @slower.
  ///
  /// In en, this message translates to:
  /// **'Slower'**
  String get slower;

  /// No description provided for @faster.
  ///
  /// In en, this message translates to:
  /// **'Faster'**
  String get faster;

  /// No description provided for @x_bpm.
  ///
  /// In en, this message translates to:
  /// **'{x} BPM'**
  String x_bpm(int x);

  /// No description provided for @x_4.
  ///
  /// In en, this message translates to:
  /// **'{x}/4'**
  String x_4(int x);

  /// No description provided for @click.
  ///
  /// In en, this message translates to:
  /// **'Click'**
  String get click;

  /// No description provided for @woodblock.
  ///
  /// In en, this message translates to:
  /// **'Woodblock'**
  String get woodblock;

  /// No description provided for @cowbell.
  ///
  /// In en, this message translates to:
  /// **'Cowbell'**
  String get cowbell;

  /// No description provided for @hi_hat.
  ///
  /// In en, this message translates to:
  /// **'Hi-hat'**
  String get hi_hat;

  /// No description provided for @drum_kit.
  ///
  /// In en, this message translates to:
  /// **'Drum kit'**
  String get drum_kit;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @volume_x.
  ///
  /// In en, this message translates to:
  /// **'Volume {x}%'**
  String volume_x(int x);

  /// No description provided for @cutoff.
  ///
  /// In en, this message translates to:
  /// **'Cutoff'**
  String get cutoff;

  /// No description provided for @resonance.
  ///
  /// In en, this message translates to:
  /// **'Resonance'**
  String get resonance;

  /// No description provided for @attack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get attack;

  /// No description provided for @chorus.
  ///
  /// In en, this message translates to:
  /// **'Chorus'**
  String get chorus;

  /// No description provided for @delay.
  ///
  /// In en, this message translates to:
  /// **'Delay'**
  String get delay;

  /// No description provided for @reverb.
  ///
  /// In en, this message translates to:
  /// **'Reverb'**
  String get reverb;

  /// No description provided for @modulation.
  ///
  /// In en, this message translates to:
  /// **'Modulation'**
  String get modulation;

  /// No description provided for @pitch_bend.
  ///
  /// In en, this message translates to:
  /// **'Pitch bend'**
  String get pitch_bend;

  /// No description provided for @synth_piano.
  ///
  /// In en, this message translates to:
  /// **'Synth piano'**
  String get synth_piano;

  /// No description provided for @piano.
  ///
  /// In en, this message translates to:
  /// **'Piano'**
  String get piano;

  /// No description provided for @chromatic_percussion.
  ///
  /// In en, this message translates to:
  /// **'Chromatic percussion'**
  String get chromatic_percussion;

  /// No description provided for @organ.
  ///
  /// In en, this message translates to:
  /// **'Organ'**
  String get organ;

  /// No description provided for @guitar.
  ///
  /// In en, this message translates to:
  /// **'Guitar'**
  String get guitar;

  /// No description provided for @bass.
  ///
  /// In en, this message translates to:
  /// **'Bass'**
  String get bass;

  /// No description provided for @strings.
  ///
  /// In en, this message translates to:
  /// **'Strings'**
  String get strings;

  /// No description provided for @ensemble.
  ///
  /// In en, this message translates to:
  /// **'Ensemble'**
  String get ensemble;

  /// No description provided for @brass.
  ///
  /// In en, this message translates to:
  /// **'Brass'**
  String get brass;

  /// No description provided for @reed.
  ///
  /// In en, this message translates to:
  /// **'Reed'**
  String get reed;

  /// No description provided for @pipe.
  ///
  /// In en, this message translates to:
  /// **'Pipe'**
  String get pipe;

  /// No description provided for @synth_lead.
  ///
  /// In en, this message translates to:
  /// **'Synth lead'**
  String get synth_lead;

  /// No description provided for @synth_pad.
  ///
  /// In en, this message translates to:
  /// **'Synth pad'**
  String get synth_pad;

  /// No description provided for @synth_effects.
  ///
  /// In en, this message translates to:
  /// **'Synth effects'**
  String get synth_effects;

  /// No description provided for @ethnic.
  ///
  /// In en, this message translates to:
  /// **'Ethnic'**
  String get ethnic;

  /// No description provided for @percussive.
  ///
  /// In en, this message translates to:
  /// **'Percussive'**
  String get percussive;

  /// No description provided for @sound_effects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get sound_effects;

  /// No description provided for @drum_kits.
  ///
  /// In en, this message translates to:
  /// **'Drum kits'**
  String get drum_kits;

  /// No description provided for @built_in.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get built_in;

  /// No description provided for @could_not_start_the_audio.
  ///
  /// In en, this message translates to:
  /// **'Could not start the audio'**
  String get could_not_start_the_audio;

  /// No description provided for @could_not_read_the_soundfont_only_the_synth_piano.
  ///
  /// In en, this message translates to:
  /// **'Could not read the SoundFont: only the synth piano is available.'**
  String get could_not_read_the_soundfont_only_the_synth_piano;

  /// No description provided for @could_not_load_x.
  ///
  /// In en, this message translates to:
  /// **'Could not load {x}'**
  String could_not_load_x(String x);

  /// No description provided for @could_not_use_x.
  ///
  /// In en, this message translates to:
  /// **'Could not use {x}'**
  String could_not_use_x(String x);

  /// No description provided for @could_not_list_the_audio_outputs.
  ///
  /// In en, this message translates to:
  /// **'Could not list the audio outputs'**
  String get could_not_list_the_audio_outputs;

  /// No description provided for @could_not_read_x.
  ///
  /// In en, this message translates to:
  /// **'Could not read {x}'**
  String could_not_read_x(String x);

  /// No description provided for @could_not_list_the_midi_devices.
  ///
  /// In en, this message translates to:
  /// **'Could not list the MIDI devices. Is alsa-utils installed?'**
  String get could_not_list_the_midi_devices;

  /// No description provided for @unknown_error.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get unknown_error;

  /// No description provided for @open_a_song.
  ///
  /// In en, this message translates to:
  /// **'Open a song'**
  String get open_a_song;

  /// No description provided for @scores.
  ///
  /// In en, this message translates to:
  /// **'Scores'**
  String get scores;

  /// No description provided for @your_parts.
  ///
  /// In en, this message translates to:
  /// **'Your parts'**
  String get your_parts;

  /// No description provided for @start_over.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get start_over;

  /// No description provided for @close_the_song.
  ///
  /// In en, this message translates to:
  /// **'Close the song'**
  String get close_the_song;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @you_played_it_all.
  ///
  /// In en, this message translates to:
  /// **'You played it all!'**
  String get you_played_it_all;

  /// No description provided for @every_part_is_hidden.
  ///
  /// In en, this message translates to:
  /// **'Every part is hidden'**
  String get every_part_is_hidden;

  /// No description provided for @could_not_open_the_file_dialog.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file dialog'**
  String get could_not_open_the_file_dialog;

  /// No description provided for @could_not_open_x.
  ///
  /// In en, this message translates to:
  /// **'Could not open {x}'**
  String could_not_open_x(String x);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
