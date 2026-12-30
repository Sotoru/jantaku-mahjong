// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Jantaku Mahjong';

  @override
  String get newGame => 'New game';

  @override
  String get settings => 'Settings';

  @override
  String get botLevel => 'Bot level';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String get levelExpert => 'Expert';

  @override
  String get gameLength => 'Game length';

  @override
  String get tonpuusen => 'East only (Tonpuusen)';

  @override
  String get hanchan => 'East + South (Hanchan)';

  @override
  String get language => 'Language';

  @override
  String get langSystem => 'System';

  @override
  String get showKanji => 'Show kanji';

  @override
  String get botSpeed => 'Bot speed';

  @override
  String get speedFast => 'Fast';

  @override
  String get speedNormal => 'Normal';

  @override
  String get speedSlow => 'Slow';

  @override
  String get reduceMotion => 'Reduce motion';

  @override
  String get you => 'You';

  @override
  String bot(int n) {
    return 'Bot $n';
  }

  @override
  String tilesLeft(int n) {
    return 'Tiles left: $n';
  }

  @override
  String honba(int n) {
    return 'Honba $n';
  }

  @override
  String sticks(int n) {
    return 'Riichi sticks $n';
  }

  @override
  String get dora => 'Dora';

  @override
  String get ura => 'Ura dora';

  @override
  String get actTsumo => 'Tsumo';

  @override
  String get actRon => 'Ron';

  @override
  String get actRiichi => 'Riichi';

  @override
  String get actPon => 'Pon';

  @override
  String get actChi => 'Chi';

  @override
  String get actKan => 'Kan';

  @override
  String get actPass => 'Pass';

  @override
  String get riichiPick => 'Riichi: pick the discard';

  @override
  String get cancel => 'Cancel';

  @override
  String handWon(String who) {
    return '$who wins';
  }

  @override
  String get byTsumo => 'by tsumo';

  @override
  String byRon(String who) {
    return 'by ron from $who';
  }

  @override
  String get draw => 'Exhaustive draw (Ryuukyoku)';

  @override
  String get tenpai => 'Tenpai';

  @override
  String get noten => 'Noten';

  @override
  String get nagashi => 'Nagashi mangan';

  @override
  String hanFu(int han, int fu) {
    return '$han han $fu fu';
  }

  @override
  String get fuBreakdown => 'Fu';

  @override
  String basePoints(int n) {
    return 'Base points: $n';
  }

  @override
  String get points => 'Points';

  @override
  String get next => 'Next hand';

  @override
  String get gameOver => 'Game over';

  @override
  String get finalRanking => 'Final ranking';

  @override
  String get backToMenu => 'Back to menu';

  @override
  String get quitGame => 'Quit game?';

  @override
  String get quit => 'Quit';

  @override
  String get keyboardHint =>
      'Keys: 1-9/0/-/= pick a tile, Enter discards, T tsumo, R ron/riichi, P pon, C chi, K kan, Space pass';

  @override
  String get wind0 => 'East';

  @override
  String get wind1 => 'South';

  @override
  String get wind2 => 'West';

  @override
  String get wind3 => 'North';

  @override
  String round(String wind, int n) {
    return '$wind $n';
  }

  @override
  String get solo => 'Play vs bots';

  @override
  String get hostGame => 'Host a LAN game';

  @override
  String get joinGame => 'Join a LAN game';

  @override
  String get yourName => 'Your name';

  @override
  String get roomCode => 'Room code (optional, 4 digits)';

  @override
  String get turnTimer => 'Turn timer';

  @override
  String get timerOff => 'Off';

  @override
  String seconds(int n) {
    return '$n s';
  }

  @override
  String get openRoom => 'Open the room';

  @override
  String get lobby => 'Room';

  @override
  String get startGame => 'Start (empty seats get bots)';

  @override
  String get seatBot => 'bot';

  @override
  String get seatEmpty => 'empty — a bot will play';

  @override
  String spectators(int n) {
    return 'Spectators: $n';
  }

  @override
  String get joinHint =>
      'On the same Wi-Fi: open the app and pick this room, or scan the QR code / open the address in a browser.';

  @override
  String codeLabel(String code) {
    return 'Code: $code';
  }

  @override
  String get roomsFound => 'Rooms on this network';

  @override
  String get noRooms => 'Looking for rooms… none yet.';

  @override
  String get address => 'Host address (e.g. 192.168.1.20)';

  @override
  String get connect => 'Connect';

  @override
  String get spectate => 'Watch as spectator';

  @override
  String get connecting => 'Connecting…';

  @override
  String get cannotConnect => 'Cannot reach the host.';

  @override
  String get rejectCode => 'Wrong room code.';

  @override
  String get rejectFull => 'The room is full.';

  @override
  String get rejectProtocol => 'Different app version: update both devices.';

  @override
  String get rejectToken => 'That seat is no longer available.';

  @override
  String get disconnected => 'Connection lost.';

  @override
  String get rejoin => 'Reconnect';

  @override
  String get waitingHost => 'Waiting for the host to start…';

  @override
  String get waitingOthers => 'Waiting for the others…';

  @override
  String get hostOnlyNative =>
      'Hosting needs the app (iOS, Android, macOS, Windows, Linux); the browser can join.';

  @override
  String get chat => 'Message';

  @override
  String get you2 => 'you';

  @override
  String get resumeGame => 'Resume game';

  @override
  String get migrating => 'Host gone: moving the room to another device…';
}
