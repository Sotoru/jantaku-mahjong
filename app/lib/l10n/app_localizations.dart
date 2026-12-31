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

  /// No description provided for @assist.
  ///
  /// In en, this message translates to:
  /// **'Tutor help'**
  String get assist;

  /// No description provided for @assistOff.
  ///
  /// In en, this message translates to:
  /// **'No help'**
  String get assistOff;

  /// No description provided for @assistCoach.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get assistCoach;

  /// No description provided for @assistGuided.
  ///
  /// In en, this message translates to:
  /// **'Guided'**
  String get assistGuided;

  /// No description provided for @guidedGame.
  ///
  /// In en, this message translates to:
  /// **'Guided game'**
  String get guidedGame;

  /// No description provided for @tutor.
  ///
  /// In en, this message translates to:
  /// **'Tutor'**
  String get tutor;

  /// No description provided for @showAdvice.
  ///
  /// In en, this message translates to:
  /// **'Show advice'**
  String get showAdvice;

  /// No description provided for @usesAssist.
  ///
  /// In en, this message translates to:
  /// **'Plays with help'**
  String get usesAssist;

  /// No description provided for @shantenN.
  ///
  /// In en, this message translates to:
  /// **'{n} steps from tenpai'**
  String shantenN(int n);

  /// No description provided for @tenpaiOn.
  ///
  /// In en, this message translates to:
  /// **'Tenpai, waiting on {tiles}'**
  String tenpaiOn(String tiles);

  /// No description provided for @suggest.
  ///
  /// In en, this message translates to:
  /// **'Suggested: {move}'**
  String suggest(String move);

  /// No description provided for @colDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get colDiscard;

  /// No description provided for @colShanten.
  ///
  /// In en, this message translates to:
  /// **'Shanten'**
  String get colShanten;

  /// No description provided for @colUseful.
  ///
  /// In en, this message translates to:
  /// **'Useful'**
  String get colUseful;

  /// No description provided for @colRisk.
  ///
  /// In en, this message translates to:
  /// **'Risk'**
  String get colRisk;

  /// No description provided for @gradeBest.
  ///
  /// In en, this message translates to:
  /// **'Best move'**
  String get gradeBest;

  /// No description provided for @gradeGood.
  ///
  /// In en, this message translates to:
  /// **'Good move'**
  String get gradeGood;

  /// No description provided for @gradeInaccuracy.
  ///
  /// In en, this message translates to:
  /// **'Inaccuracy: the tutor preferred {move}'**
  String gradeInaccuracy(String move);

  /// No description provided for @gradeMistake.
  ///
  /// In en, this message translates to:
  /// **'Mistake: the tutor preferred {move}'**
  String gradeMistake(String move);

  /// No description provided for @tutorSummary.
  ///
  /// In en, this message translates to:
  /// **'Tutor: {best} best, {good} good, {inaccuracy} inaccuracies, {mistake} mistakes'**
  String tutorSummary(int best, int good, int inaccuracy, int mistake);

  /// No description provided for @moveRiichi.
  ///
  /// In en, this message translates to:
  /// **'riichi on {tile}'**
  String moveRiichi(String tile);

  /// No description provided for @movePass.
  ///
  /// In en, this message translates to:
  /// **'pass'**
  String get movePass;

  /// No description provided for @hintWin.
  ///
  /// In en, this message translates to:
  /// **'You can win: declare it.'**
  String get hintWin;

  /// No description provided for @hintTenpai.
  ///
  /// In en, this message translates to:
  /// **'This discard gets you to tenpai.'**
  String get hintTenpai;

  /// No description provided for @hintEfficiency.
  ///
  /// In en, this message translates to:
  /// **'This discard keeps the most useful tiles: {n} unseen tiles improve the hand.'**
  String hintEfficiency(int n);

  /// No description provided for @hintIsolated.
  ///
  /// In en, this message translates to:
  /// **'{tile} is isolated: nothing next to it to build a run or a set.'**
  String hintIsolated(String tile);

  /// No description provided for @hintFuriten.
  ///
  /// In en, this message translates to:
  /// **'Careful: you wait on a tile you already discarded. That is furiten, so you cannot ron.'**
  String get hintFuriten;

  /// No description provided for @hintNoYaku.
  ///
  /// In en, this message translates to:
  /// **'The hand has no yaku: without riichi it can only win with a tsumo yaku.'**
  String get hintNoYaku;

  /// No description provided for @hintRiichi.
  ///
  /// In en, this message translates to:
  /// **'Declare riichi: the wait is good and riichi adds value.'**
  String get hintRiichi;

  /// No description provided for @hintDama.
  ///
  /// In en, this message translates to:
  /// **'Stay dama (no riichi): the hand is worth enough already, the wait is poor or the wall is nearly gone.'**
  String get hintDama;

  /// No description provided for @hintFold.
  ///
  /// In en, this message translates to:
  /// **'Someone is likely tenpai and your hand is slow or cheap: defend.'**
  String get hintFold;

  /// No description provided for @hintPush.
  ///
  /// In en, this message translates to:
  /// **'There is a threat, but your hand is worth pushing.'**
  String get hintPush;

  /// No description provided for @hintGenbutsu.
  ///
  /// In en, this message translates to:
  /// **'{tile} is genbutsu: the riichi player discarded it, so it cannot deal in.'**
  String hintGenbutsu(String tile);

  /// No description provided for @hintSuji.
  ///
  /// In en, this message translates to:
  /// **'{tile} is suji against the riichi: safer than an ordinary tile.'**
  String hintSuji(String tile);

  /// No description provided for @hintCallYakuhai.
  ///
  /// In en, this message translates to:
  /// **'Call pon: a triplet of this honor gives you a yaku (yakuhai).'**
  String get hintCallYakuhai;

  /// No description provided for @hintCallSpeed.
  ///
  /// In en, this message translates to:
  /// **'Call: the hand keeps a yaku and gets closer to tenpai.'**
  String get hintCallSpeed;

  /// No description provided for @hintPassNoYaku.
  ///
  /// In en, this message translates to:
  /// **'Pass: opening the hand would leave it without a yaku.'**
  String get hintPassNoYaku;

  /// No description provided for @hintPassSlow.
  ///
  /// In en, this message translates to:
  /// **'Pass: the call does not speed the hand up enough.'**
  String get hintPassSlow;

  /// No description provided for @hintPassDefend.
  ///
  /// In en, this message translates to:
  /// **'Pass: a riichi is out and the hand is too slow to open.'**
  String get hintPassDefend;

  /// No description provided for @hintKan.
  ///
  /// In en, this message translates to:
  /// **'Declare kan: the hand stays as fast and a new dora is revealed.'**
  String get hintKan;

  /// No description provided for @academy.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get academy;

  /// No description provided for @glossary.
  ///
  /// In en, this message translates to:
  /// **'Glossary'**
  String get glossary;

  /// No description provided for @puzzles.
  ///
  /// In en, this message translates to:
  /// **'Puzzles'**
  String get puzzles;

  /// No description provided for @campaign.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get campaign;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @practiceStart.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practiceStart;

  /// No description provided for @lessonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get lessonDone;

  /// No description provided for @practice.
  ///
  /// In en, this message translates to:
  /// **'Practice: {n} of {total} solved'**
  String practice(int n, int total);

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @yakumanHan.
  ///
  /// In en, this message translates to:
  /// **'Yakuman ×{n}'**
  String yakumanHan(int n);

  /// No description provided for @hanClosedOnly.
  ///
  /// In en, this message translates to:
  /// **'{n} han, closed only'**
  String hanClosedOnly(int n);

  /// No description provided for @hanOpenClosed.
  ///
  /// In en, this message translates to:
  /// **'{closed} han closed, {open} open'**
  String hanOpenClosed(int closed, int open);

  /// No description provided for @puzzleWaits.
  ///
  /// In en, this message translates to:
  /// **'Find the waits'**
  String get puzzleWaits;

  /// No description provided for @puzzleDiscard.
  ///
  /// In en, this message translates to:
  /// **'Best discard'**
  String get puzzleDiscard;

  /// No description provided for @puzzleScore.
  ///
  /// In en, this message translates to:
  /// **'How much is it?'**
  String get puzzleScore;

  /// No description provided for @puzzleDefense.
  ///
  /// In en, this message translates to:
  /// **'Safe tile'**
  String get puzzleDefense;

  /// No description provided for @puzzleEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get puzzleEasy;

  /// No description provided for @puzzleMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get puzzleMedium;

  /// No description provided for @puzzleHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get puzzleHard;

  /// No description provided for @puzzleStats.
  ///
  /// In en, this message translates to:
  /// **'{solved} solved of {tried}'**
  String puzzleStats(int solved, int tried);

  /// No description provided for @campaignIntro.
  ///
  /// In en, this message translates to:
  /// **'Climb the ranks: each stage is a solo game against stronger bots. Finish at the place shown or better to unlock the next.'**
  String get campaignIntro;

  /// No description provided for @needRank.
  ///
  /// In en, this message translates to:
  /// **'finish {n}° or better'**
  String needRank(int n);

  /// No description provided for @bestRank.
  ///
  /// In en, this message translates to:
  /// **'best {n}°'**
  String bestRank(int n);

  /// No description provided for @qWaits.
  ///
  /// In en, this message translates to:
  /// **'This hand is in tenpai. Which tiles win?'**
  String get qWaits;

  /// No description provided for @qDiscard.
  ///
  /// In en, this message translates to:
  /// **'Which discard keeps the hand fastest?'**
  String get qDiscard;

  /// No description provided for @qScore.
  ///
  /// In en, this message translates to:
  /// **'{who}: how many points?'**
  String qScore(String who);

  /// No description provided for @qDefense.
  ///
  /// In en, this message translates to:
  /// **'An opponent declared riichi. Which of your tiles is 100% safe?'**
  String get qDefense;

  /// No description provided for @dealerRon.
  ///
  /// In en, this message translates to:
  /// **'The dealer wins by ron'**
  String get dealerRon;

  /// No description provided for @nonDealerRon.
  ///
  /// In en, this message translates to:
  /// **'A non-dealer wins by ron'**
  String get nonDealerRon;

  /// No description provided for @pickWaits.
  ///
  /// In en, this message translates to:
  /// **'Select every winning tile, then check.'**
  String get pickWaits;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @doraIndicator.
  ///
  /// In en, this message translates to:
  /// **'Dora indicator'**
  String get doraIndicator;

  /// No description provided for @dealer.
  ///
  /// In en, this message translates to:
  /// **'Dealer'**
  String get dealer;

  /// No description provided for @nonDealer.
  ///
  /// In en, this message translates to:
  /// **'Non-dealer'**
  String get nonDealer;

  /// No description provided for @roundEastSeat.
  ///
  /// In en, this message translates to:
  /// **'East round, seat {wind}'**
  String roundEastSeat(String wind);

  /// No description provided for @riichiRiver.
  ///
  /// In en, this message translates to:
  /// **'The riichi player\'s river:'**
  String get riichiRiver;

  /// No description provided for @yourHand.
  ///
  /// In en, this message translates to:
  /// **'Your hand:'**
  String get yourHand;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get correct;

  /// No description provided for @wrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite.'**
  String get wrong;

  /// No description provided for @nextPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Next puzzle'**
  String get nextPuzzle;

  /// No description provided for @answerWaits.
  ///
  /// In en, this message translates to:
  /// **'Waits: {tiles}'**
  String answerWaits(String tiles);

  /// No description provided for @answerDiscard.
  ///
  /// In en, this message translates to:
  /// **'Lowest shanten first, then the most useful tiles:'**
  String get answerDiscard;

  /// No description provided for @answerScore.
  ///
  /// In en, this message translates to:
  /// **'Payment: {points} points'**
  String answerScore(int points);

  /// No description provided for @answerDefense.
  ///
  /// In en, this message translates to:
  /// **'Safe: {tiles}. They are in the riichi player\'s river, so a ron on them would be furiten.'**
  String answerDefense(String tiles);

  /// No description provided for @campaignTitle.
  ///
  /// In en, this message translates to:
  /// **'Rank: {rank}'**
  String campaignTitle(String rank);

  /// No description provided for @learn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get learn;

  /// No description provided for @forward.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get forward;

  /// No description provided for @data.
  ///
  /// In en, this message translates to:
  /// **'Profile and data'**
  String get data;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @backupSync.
  ///
  /// In en, this message translates to:
  /// **'Backup & sync'**
  String get backupSync;

  /// No description provided for @modeSolo.
  ///
  /// In en, this message translates to:
  /// **'Solo'**
  String get modeSolo;

  /// No description provided for @modeHost.
  ///
  /// In en, this message translates to:
  /// **'LAN (host)'**
  String get modeHost;

  /// No description provided for @modeGuest.
  ///
  /// In en, this message translates to:
  /// **'LAN (guest)'**
  String get modeGuest;

  /// No description provided for @allModes.
  ///
  /// In en, this message translates to:
  /// **'All modes'**
  String get allModes;

  /// No description provided for @noGames.
  ///
  /// In en, this message translates to:
  /// **'No games recorded yet. Every game you play is saved here.'**
  String get noGames;

  /// No description provided for @gamesPlayed.
  ///
  /// In en, this message translates to:
  /// **'Games finished'**
  String get gamesPlayed;

  /// No description provided for @avgRank.
  ///
  /// In en, this message translates to:
  /// **'Average placement'**
  String get avgRank;

  /// No description provided for @rankSpread.
  ///
  /// In en, this message translates to:
  /// **'1st / 2nd / 3rd / 4th'**
  String get rankSpread;

  /// No description provided for @handsPlayed.
  ///
  /// In en, this message translates to:
  /// **'Hands played'**
  String get handsPlayed;

  /// No description provided for @winRate.
  ///
  /// In en, this message translates to:
  /// **'Win rate (agari)'**
  String get winRate;

  /// No description provided for @tsumoShare.
  ///
  /// In en, this message translates to:
  /// **'Won by tsumo'**
  String get tsumoShare;

  /// No description provided for @dealInRate.
  ///
  /// In en, this message translates to:
  /// **'Deal-in rate (houjuu)'**
  String get dealInRate;

  /// No description provided for @riichiRate.
  ///
  /// In en, this message translates to:
  /// **'Riichi rate'**
  String get riichiRate;

  /// No description provided for @openRate.
  ///
  /// In en, this message translates to:
  /// **'Open hand rate (furo)'**
  String get openRate;

  /// No description provided for @drawTenpai.
  ///
  /// In en, this message translates to:
  /// **'Tenpai at exhaustive draw'**
  String get drawTenpai;

  /// No description provided for @avgWin.
  ///
  /// In en, this message translates to:
  /// **'Average win'**
  String get avgWin;

  /// No description provided for @avgDealIn.
  ///
  /// In en, this message translates to:
  /// **'Average deal-in'**
  String get avgDealIn;

  /// No description provided for @topYaku.
  ///
  /// In en, this message translates to:
  /// **'Yaku you win with'**
  String get topYaku;

  /// No description provided for @unfinished.
  ///
  /// In en, this message translates to:
  /// **'unfinished'**
  String get unfinished;

  /// No description provided for @deleteGame.
  ///
  /// In en, this message translates to:
  /// **'Delete this game?'**
  String get deleteGame;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @resultDealIn.
  ///
  /// In en, this message translates to:
  /// **'Dealt in'**
  String get resultDealIn;

  /// No description provided for @resultOtherWin.
  ///
  /// In en, this message translates to:
  /// **'Someone else won'**
  String get resultOtherWin;

  /// No description provided for @showAllHands.
  ///
  /// In en, this message translates to:
  /// **'All hands'**
  String get showAllHands;

  /// No description provided for @stepBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get stepBack;

  /// No description provided for @stepForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get stepForward;

  /// No description provided for @prevDecision.
  ///
  /// In en, this message translates to:
  /// **'Previous decision'**
  String get prevDecision;

  /// No description provided for @nextDecision.
  ///
  /// In en, this message translates to:
  /// **'Next decision'**
  String get nextDecision;

  /// No description provided for @dataMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get dataMine;

  /// No description provided for @dataTheirs.
  ///
  /// In en, this message translates to:
  /// **'Someone else\'s'**
  String get dataTheirs;

  /// No description provided for @dataMineHint.
  ///
  /// In en, this message translates to:
  /// **'The other device or the file is yours: games, progress and settings are merged.'**
  String get dataMineHint;

  /// No description provided for @dataTheirsHint.
  ///
  /// In en, this message translates to:
  /// **'The other device belongs to someone else: their games come in under their name, your progress stays yours.'**
  String get dataTheirsHint;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupHint.
  ///
  /// In en, this message translates to:
  /// **'Everything in one JSON file: games, replays, progress and settings. Importing merges, nothing is lost.'**
  String get backupHint;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportData;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importData;

  /// No description provided for @exported.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get exported;

  /// No description provided for @imported.
  ///
  /// In en, this message translates to:
  /// **'Imported: {n} new games.'**
  String imported(int n);

  /// No description provided for @fileError.
  ///
  /// In en, this message translates to:
  /// **'Could not read the file: {error}'**
  String fileError(String error);

  /// No description provided for @syncLan.
  ///
  /// In en, this message translates to:
  /// **'Sync on the LAN'**
  String get syncLan;

  /// No description provided for @syncHint.
  ///
  /// In en, this message translates to:
  /// **'Both devices end up with the same history. One waits and shows a code, the other connects with it.'**
  String get syncHint;

  /// No description provided for @syncWait.
  ///
  /// In en, this message translates to:
  /// **'Wait for the other device'**
  String get syncWait;

  /// No description provided for @syncShowCode.
  ///
  /// In en, this message translates to:
  /// **'Type this code on the other device:'**
  String get syncShowCode;

  /// No description provided for @syncCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code from the other device'**
  String get syncCodeLabel;

  /// No description provided for @syncAddress.
  ///
  /// In en, this message translates to:
  /// **'Address (if not listed)'**
  String get syncAddress;

  /// No description provided for @syncConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get syncConnect;

  /// No description provided for @syncDone.
  ///
  /// In en, this message translates to:
  /// **'Synced: {n} new games.'**
  String syncDone(int n);

  /// No description provided for @syncWrongCode.
  ///
  /// In en, this message translates to:
  /// **'Wrong code.'**
  String get syncWrongCode;

  /// No description provided for @syncLost.
  ///
  /// In en, this message translates to:
  /// **'The other device could not be reached.'**
  String get syncLost;

  /// No description provided for @syncWebHint.
  ///
  /// In en, this message translates to:
  /// **'In the browser you can only connect to a device that is waiting.'**
  String get syncWebHint;

  /// No description provided for @webStorageHint.
  ///
  /// In en, this message translates to:
  /// **'In the browser, data lives in this site\'s storage: clearing site data deletes it. Export a backup now and then.'**
  String get webStorageHint;

  /// No description provided for @sfxVolume.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get sfxVolume;

  /// No description provided for @musicVolume.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get musicVolume;

  /// No description provided for @voices.
  ///
  /// In en, this message translates to:
  /// **'Call voices'**
  String get voices;

  /// No description provided for @voicesCredit.
  ///
  /// In en, this message translates to:
  /// **'VOICEVOX: Kurono Takehiro, Aoyama Ryusei, Shirakami Kotarou, Shikoku Metan'**
  String get voicesCredit;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Vibration on your turn'**
  String get haptics;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About and credits'**
  String get about;

  /// No description provided for @legalese.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Sotoru · MIT OR Apache-2.0\nNot affiliated with SEGA or the Yakuza / Ryu ga Gotoku series.'**
  String get legalese;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Tiles: riichi-mahjong-tiles by FluffyStuff (CC0).\nVoices: VOICEVOX:玄野武宏, VOICEVOX:青山龍星, VOICEVOX:白上虎太郎, VOICEVOX:四国めたん.\nSound effects and music: made for Jantaku Mahjong (CC0).\nScoring checked against the mahjong Python library (MIT).'**
  String get credits;

  /// No description provided for @tileSize.
  ///
  /// In en, this message translates to:
  /// **'Tile size'**
  String get tileSize;

  /// No description provided for @twoRowHand.
  ///
  /// In en, this message translates to:
  /// **'Hand on two rows in portrait'**
  String get twoRowHand;

  /// No description provided for @tileLabels.
  ///
  /// In en, this message translates to:
  /// **'Show tile names'**
  String get tileLabels;

  /// No description provided for @portraitTable.
  ///
  /// In en, this message translates to:
  /// **'Optimise for portrait'**
  String get portraitTable;

  /// No description provided for @portraitTableHint.
  ///
  /// In en, this message translates to:
  /// **'Every player\'s discards upright, one row each'**
  String get portraitTableHint;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Japanese riichi mahjong'**
  String get tagline;

  /// No description provided for @guidedHint.
  ///
  /// In en, this message translates to:
  /// **'The tutor suggests every move'**
  String get guidedHint;

  /// No description provided for @campaignHint.
  ///
  /// In en, this message translates to:
  /// **'Climb the dan ranks'**
  String get campaignHint;

  /// No description provided for @lanGame.
  ///
  /// In en, this message translates to:
  /// **'LAN game'**
  String get lanGame;

  /// No description provided for @multiplayer.
  ///
  /// In en, this message translates to:
  /// **'Multiplayer'**
  String get multiplayer;

  /// No description provided for @multiplayerHint.
  ///
  /// In en, this message translates to:
  /// **'Play over LAN with friends'**
  String get multiplayerHint;

  /// No description provided for @learnHint.
  ///
  /// In en, this message translates to:
  /// **'Lessons, puzzles and glossary'**
  String get learnHint;

  /// No description provided for @lessonsHint.
  ///
  /// In en, this message translates to:
  /// **'The rules step by step'**
  String get lessonsHint;

  /// No description provided for @puzzlesHint.
  ///
  /// In en, this message translates to:
  /// **'Practise waits, discards and scoring'**
  String get puzzlesHint;

  /// No description provided for @glossaryHint.
  ///
  /// In en, this message translates to:
  /// **'The Japanese terms of the game'**
  String get glossaryHint;

  /// No description provided for @hostDesc.
  ///
  /// In en, this message translates to:
  /// **'Open a room on your device'**
  String get hostDesc;

  /// No description provided for @joinDesc.
  ///
  /// In en, this message translates to:
  /// **'With the host\'s code or QR'**
  String get joinDesc;

  /// No description provided for @profileHint.
  ///
  /// In en, this message translates to:
  /// **'Stats, history and backup'**
  String get profileHint;

  /// No description provided for @settingsGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get settingsGame;

  /// No description provided for @settingsLook.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsLook;

  /// No description provided for @settingsAudio.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsAudio;

  /// No description provided for @pageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {n} of {total}'**
  String pageOf(Object n, Object total);

  /// No description provided for @lessonPages.
  ///
  /// In en, this message translates to:
  /// **'{n} pages'**
  String lessonPages(Object n);

  /// No description provided for @withPractice.
  ///
  /// In en, this message translates to:
  /// **'final practice'**
  String get withPractice;

  /// No description provided for @lessonCompleted.
  ///
  /// In en, this message translates to:
  /// **'Lesson complete!'**
  String get lessonCompleted;

  /// No description provided for @nextLesson.
  ///
  /// In en, this message translates to:
  /// **'Next lesson'**
  String get nextLesson;

  /// No description provided for @backToLessons.
  ///
  /// In en, this message translates to:
  /// **'Back to lessons'**
  String get backToLessons;

  /// No description provided for @startHere.
  ///
  /// In en, this message translates to:
  /// **'Start here'**
  String get startHere;

  /// No description provided for @lessonsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String lessonsProgress(Object done, Object total);

  /// No description provided for @lessonNav.
  ///
  /// In en, this message translates to:
  /// **'Arrow keys ← → to turn pages'**
  String get lessonNav;

  /// No description provided for @prevPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get prevPage;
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
