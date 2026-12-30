import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('it'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Jantaku Mahjong'**
  String get appTitle;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGame;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @botLevel.
  ///
  /// In en, this message translates to:
  /// **'Bot level'**
  String get botLevel;

  /// No description provided for @levelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get levelBeginner;

  /// No description provided for @levelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get levelAdvanced;

  /// No description provided for @levelExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get levelExpert;

  /// No description provided for @gameLength.
  ///
  /// In en, this message translates to:
  /// **'Game length'**
  String get gameLength;

  /// No description provided for @tonpuusen.
  ///
  /// In en, this message translates to:
  /// **'East only (Tonpuusen)'**
  String get tonpuusen;

  /// No description provided for @hanchan.
  ///
  /// In en, this message translates to:
  /// **'East + South (Hanchan)'**
  String get hanchan;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @langSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get langSystem;

  /// No description provided for @showKanji.
  ///
  /// In en, this message translates to:
  /// **'Show kanji'**
  String get showKanji;

  /// No description provided for @botSpeed.
  ///
  /// In en, this message translates to:
  /// **'Bot speed'**
  String get botSpeed;

  /// No description provided for @speedFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get speedFast;

  /// No description provided for @speedNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get speedNormal;

  /// No description provided for @speedSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get speedSlow;

  /// No description provided for @reduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get reduceMotion;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @bot.
  ///
  /// In en, this message translates to:
  /// **'Bot {n}'**
  String bot(int n);

  /// No description provided for @tilesLeft.
  ///
  /// In en, this message translates to:
  /// **'Tiles left: {n}'**
  String tilesLeft(int n);

  /// No description provided for @honba.
  ///
  /// In en, this message translates to:
  /// **'Honba {n}'**
  String honba(int n);

  /// No description provided for @sticks.
  ///
  /// In en, this message translates to:
  /// **'Riichi sticks {n}'**
  String sticks(int n);

  /// No description provided for @dora.
  ///
  /// In en, this message translates to:
  /// **'Dora'**
  String get dora;

  /// No description provided for @ura.
  ///
  /// In en, this message translates to:
  /// **'Ura dora'**
  String get ura;

  /// No description provided for @actTsumo.
  ///
  /// In en, this message translates to:
  /// **'Tsumo'**
  String get actTsumo;

  /// No description provided for @actRon.
  ///
  /// In en, this message translates to:
  /// **'Ron'**
  String get actRon;

  /// No description provided for @actRiichi.
  ///
  /// In en, this message translates to:
  /// **'Riichi'**
  String get actRiichi;

  /// No description provided for @actPon.
  ///
  /// In en, this message translates to:
  /// **'Pon'**
  String get actPon;

  /// No description provided for @actChi.
  ///
  /// In en, this message translates to:
  /// **'Chi'**
  String get actChi;

  /// No description provided for @actKan.
  ///
  /// In en, this message translates to:
  /// **'Kan'**
  String get actKan;

  /// No description provided for @actPass.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get actPass;

  /// No description provided for @riichiPick.
  ///
  /// In en, this message translates to:
  /// **'Riichi: pick the discard'**
  String get riichiPick;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @handWon.
  ///
  /// In en, this message translates to:
  /// **'{who} wins'**
  String handWon(String who);

  /// No description provided for @byTsumo.
  ///
  /// In en, this message translates to:
  /// **'by tsumo'**
  String get byTsumo;

  /// No description provided for @byRon.
  ///
  /// In en, this message translates to:
  /// **'by ron from {who}'**
  String byRon(String who);

  /// No description provided for @draw.
  ///
  /// In en, this message translates to:
  /// **'Exhaustive draw (Ryuukyoku)'**
  String get draw;

  /// No description provided for @tenpai.
  ///
  /// In en, this message translates to:
  /// **'Tenpai'**
  String get tenpai;

  /// No description provided for @noten.
  ///
  /// In en, this message translates to:
  /// **'Noten'**
  String get noten;

  /// No description provided for @nagashi.
  ///
  /// In en, this message translates to:
  /// **'Nagashi mangan'**
  String get nagashi;

  /// No description provided for @hanFu.
  ///
  /// In en, this message translates to:
  /// **'{han} han {fu} fu'**
  String hanFu(int han, int fu);

  /// No description provided for @fuBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Fu'**
  String get fuBreakdown;

  /// No description provided for @basePoints.
  ///
  /// In en, this message translates to:
  /// **'Base points: {n}'**
  String basePoints(int n);

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next hand'**
  String get next;

  /// No description provided for @gameOver.
  ///
  /// In en, this message translates to:
  /// **'Game over'**
  String get gameOver;

  /// No description provided for @finalRanking.
  ///
  /// In en, this message translates to:
  /// **'Final ranking'**
  String get finalRanking;

  /// No description provided for @backToMenu.
  ///
  /// In en, this message translates to:
  /// **'Back to menu'**
  String get backToMenu;

  /// No description provided for @quitGame.
  ///
  /// In en, this message translates to:
  /// **'Quit game?'**
  String get quitGame;

  /// No description provided for @quit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get quit;

  /// No description provided for @keyboardHint.
  ///
  /// In en, this message translates to:
  /// **'Keys: 1-9/0/-/= pick a tile, Enter discards, T tsumo, R ron/riichi, P pon, C chi, K kan, Space pass'**
  String get keyboardHint;

  /// No description provided for @wind0.
  ///
  /// In en, this message translates to:
  /// **'East'**
  String get wind0;

  /// No description provided for @wind1.
  ///
  /// In en, this message translates to:
  /// **'South'**
  String get wind1;

  /// No description provided for @wind2.
  ///
  /// In en, this message translates to:
  /// **'West'**
  String get wind2;

  /// No description provided for @wind3.
  ///
  /// In en, this message translates to:
  /// **'North'**
  String get wind3;

  /// No description provided for @round.
  ///
  /// In en, this message translates to:
  /// **'{wind} {n}'**
  String round(String wind, int n);

  /// No description provided for @solo.
  ///
  /// In en, this message translates to:
  /// **'Play vs bots'**
  String get solo;

  /// No description provided for @hostGame.
  ///
  /// In en, this message translates to:
  /// **'Host a LAN game'**
  String get hostGame;

  /// No description provided for @joinGame.
  ///
  /// In en, this message translates to:
  /// **'Join a LAN game'**
  String get joinGame;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @roomCode.
  ///
  /// In en, this message translates to:
  /// **'Room code (optional, 4 digits)'**
  String get roomCode;

  /// No description provided for @turnTimer.
  ///
  /// In en, this message translates to:
  /// **'Turn timer'**
  String get turnTimer;

  /// No description provided for @timerOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get timerOff;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String seconds(int n);

  /// No description provided for @openRoom.
  ///
  /// In en, this message translates to:
  /// **'Open the room'**
  String get openRoom;

  /// No description provided for @lobby.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get lobby;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start (empty seats get bots)'**
  String get startGame;

  /// No description provided for @seatBot.
  ///
  /// In en, this message translates to:
  /// **'bot'**
  String get seatBot;

  /// No description provided for @seatEmpty.
  ///
  /// In en, this message translates to:
  /// **'empty — a bot will play'**
  String get seatEmpty;

  /// No description provided for @spectators.
  ///
  /// In en, this message translates to:
  /// **'Spectators: {n}'**
  String spectators(int n);

  /// No description provided for @joinHint.
  ///
  /// In en, this message translates to:
  /// **'On the same Wi-Fi: open the app and pick this room, or scan the QR code / open the address in a browser.'**
  String get joinHint;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code: {code}'**
  String codeLabel(String code);

  /// No description provided for @roomsFound.
  ///
  /// In en, this message translates to:
  /// **'Rooms on this network'**
  String get roomsFound;

  /// No description provided for @noRooms.
  ///
  /// In en, this message translates to:
  /// **'Looking for rooms… none yet.'**
  String get noRooms;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Host address (e.g. 192.168.1.20)'**
  String get address;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @spectate.
  ///
  /// In en, this message translates to:
  /// **'Watch as spectator'**
  String get spectate;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connecting;

  /// No description provided for @cannotConnect.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the host.'**
  String get cannotConnect;

  /// No description provided for @rejectCode.
  ///
  /// In en, this message translates to:
  /// **'Wrong room code.'**
  String get rejectCode;

  /// No description provided for @rejectFull.
  ///
  /// In en, this message translates to:
  /// **'The room is full.'**
  String get rejectFull;

  /// No description provided for @rejectProtocol.
  ///
  /// In en, this message translates to:
  /// **'Different app version: update both devices.'**
  String get rejectProtocol;

  /// No description provided for @rejectToken.
  ///
  /// In en, this message translates to:
  /// **'That seat is no longer available.'**
  String get rejectToken;

  /// No description provided for @disconnected.
  ///
  /// In en, this message translates to:
  /// **'Connection lost.'**
  String get disconnected;

  /// No description provided for @rejoin.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get rejoin;

  /// No description provided for @waitingHost.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the host to start…'**
  String get waitingHost;

  /// No description provided for @waitingOthers.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the others…'**
  String get waitingOthers;

  /// No description provided for @hostOnlyNative.
  ///
  /// In en, this message translates to:
  /// **'Hosting needs the app (iOS, Android, macOS, Windows, Linux); the browser can join.'**
  String get hostOnlyNative;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get chat;

  /// No description provided for @you2.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get you2;

  /// No description provided for @resumeGame.
  ///
  /// In en, this message translates to:
  /// **'Resume game'**
  String get resumeGame;

  /// No description provided for @migrating.
  ///
  /// In en, this message translates to:
  /// **'Host gone: moving the room to another device…'**
  String get migrating;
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
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
