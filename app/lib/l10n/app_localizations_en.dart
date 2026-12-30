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

  @override
  String get assist => 'Tutor help';

  @override
  String get assistOff => 'No help';

  @override
  String get assistCoach => 'Coach';

  @override
  String get assistGuided => 'Guided';

  @override
  String get guidedGame => 'Guided game';

  @override
  String get tutor => 'Tutor';

  @override
  String get showAdvice => 'Show advice';

  @override
  String get usesAssist => 'Plays with help';

  @override
  String shantenN(int n) {
    return '$n steps from tenpai';
  }

  @override
  String tenpaiOn(String tiles) {
    return 'Tenpai, waiting on $tiles';
  }

  @override
  String suggest(String move) {
    return 'Suggested: $move';
  }

  @override
  String get colDiscard => 'Discard';

  @override
  String get colShanten => 'Shanten';

  @override
  String get colUseful => 'Useful';

  @override
  String get colRisk => 'Risk';

  @override
  String get gradeBest => 'Best move';

  @override
  String get gradeGood => 'Good move';

  @override
  String gradeInaccuracy(String move) {
    return 'Inaccuracy: the tutor preferred $move';
  }

  @override
  String gradeMistake(String move) {
    return 'Mistake: the tutor preferred $move';
  }

  @override
  String tutorSummary(int best, int good, int inaccuracy, int mistake) {
    return 'Tutor: $best best, $good good, $inaccuracy inaccuracies, $mistake mistakes';
  }

  @override
  String moveRiichi(String tile) {
    return 'riichi on $tile';
  }

  @override
  String get movePass => 'pass';

  @override
  String get hintWin => 'You can win: declare it.';

  @override
  String get hintTenpai => 'This discard gets you to tenpai.';

  @override
  String hintEfficiency(int n) {
    return 'This discard keeps the most useful tiles: $n unseen tiles improve the hand.';
  }

  @override
  String hintIsolated(String tile) {
    return '$tile is isolated: nothing next to it to build a run or a set.';
  }

  @override
  String get hintFuriten =>
      'Careful: you wait on a tile you already discarded. That is furiten, so you cannot ron.';

  @override
  String get hintNoYaku =>
      'The hand has no yaku: without riichi it can only win with a tsumo yaku.';

  @override
  String get hintRiichi =>
      'Declare riichi: the wait is good and riichi adds value.';

  @override
  String get hintDama =>
      'Stay dama (no riichi): the hand is worth enough already, the wait is poor or the wall is nearly gone.';

  @override
  String get hintFold =>
      'Someone is likely tenpai and your hand is slow or cheap: defend.';

  @override
  String get hintPush => 'There is a threat, but your hand is worth pushing.';

  @override
  String hintGenbutsu(String tile) {
    return '$tile is genbutsu: the riichi player discarded it, so it cannot deal in.';
  }

  @override
  String hintSuji(String tile) {
    return '$tile is suji against the riichi: safer than an ordinary tile.';
  }

  @override
  String get hintCallYakuhai =>
      'Call pon: a triplet of this honor gives you a yaku (yakuhai).';

  @override
  String get hintCallSpeed =>
      'Call: the hand keeps a yaku and gets closer to tenpai.';

  @override
  String get hintPassNoYaku =>
      'Pass: opening the hand would leave it without a yaku.';

  @override
  String get hintPassSlow =>
      'Pass: the call does not speed the hand up enough.';

  @override
  String get hintPassDefend =>
      'Pass: a riichi is out and the hand is too slow to open.';

  @override
  String get hintKan =>
      'Declare kan: the hand stays as fast and a new dora is revealed.';

  @override
  String get academy => 'Academy';

  @override
  String get glossary => 'Glossary';

  @override
  String get puzzles => 'Puzzles';

  @override
  String get campaign => 'Campaign';

  @override
  String get back => 'Back';

  @override
  String get practiceStart => 'Practice';

  @override
  String get lessonDone => 'Done';

  @override
  String practice(int n, int total) {
    return 'Practice: $n of $total solved';
  }

  @override
  String get search => 'Search';

  @override
  String yakumanHan(int n) {
    return 'Yakuman ×$n';
  }

  @override
  String hanClosedOnly(int n) {
    return '$n han, closed only';
  }

  @override
  String hanOpenClosed(int closed, int open) {
    return '$closed han closed, $open open';
  }

  @override
  String get puzzleWaits => 'Find the waits';

  @override
  String get puzzleDiscard => 'Best discard';

  @override
  String get puzzleScore => 'How much is it?';

  @override
  String get puzzleDefense => 'Safe tile';

  @override
  String get puzzleEasy => 'Easy';

  @override
  String get puzzleMedium => 'Medium';

  @override
  String get puzzleHard => 'Hard';

  @override
  String puzzleStats(int solved, int tried) {
    return '$solved solved of $tried';
  }

  @override
  String get campaignIntro =>
      'Climb the ranks: each stage is a solo game against stronger bots. Finish at the place shown or better to unlock the next.';

  @override
  String needRank(int n) {
    return 'finish $n° or better';
  }

  @override
  String bestRank(int n) {
    return 'best $n°';
  }

  @override
  String get qWaits => 'This hand is in tenpai. Which tiles win?';

  @override
  String get qDiscard => 'Which discard keeps the hand fastest?';

  @override
  String qScore(String who) {
    return '$who: how many points?';
  }

  @override
  String get qDefense =>
      'An opponent declared riichi. Which of your tiles is 100% safe?';

  @override
  String get dealerRon => 'The dealer wins by ron';

  @override
  String get nonDealerRon => 'A non-dealer wins by ron';

  @override
  String get pickWaits => 'Select every winning tile, then check.';

  @override
  String get check => 'Check';

  @override
  String get doraIndicator => 'Dora indicator';

  @override
  String get dealer => 'Dealer';

  @override
  String get nonDealer => 'Non-dealer';

  @override
  String roundEastSeat(String wind) {
    return 'East round, seat $wind';
  }

  @override
  String get riichiRiver => 'The riichi player\'s river:';

  @override
  String get yourHand => 'Your hand:';

  @override
  String get correct => 'Correct!';

  @override
  String get wrong => 'Not quite.';

  @override
  String get nextPuzzle => 'Next puzzle';

  @override
  String answerWaits(String tiles) {
    return 'Waits: $tiles';
  }

  @override
  String get answerDiscard =>
      'Lowest shanten first, then the most useful tiles:';

  @override
  String answerScore(int points) {
    return 'Payment: $points points';
  }

  @override
  String answerDefense(String tiles) {
    return 'Safe: $tiles. They are in the riichi player\'s river, so a ron on them would be furiten.';
  }

  @override
  String campaignTitle(String rank) {
    return 'Rank: $rank';
  }

  @override
  String get learn => 'Learn';

  @override
  String get forward => 'Next';
}
