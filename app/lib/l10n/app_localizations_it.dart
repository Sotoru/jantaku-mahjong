// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Jantaku Mahjong';

  @override
  String get newGame => 'Nuova partita';

  @override
  String get settings => 'Impostazioni';

  @override
  String get botLevel => 'Livello dei bot';

  @override
  String get levelBeginner => 'Principiante';

  @override
  String get levelIntermediate => 'Intermedio';

  @override
  String get levelAdvanced => 'Avanzato';

  @override
  String get levelExpert => 'Esperto';

  @override
  String get gameLength => 'Durata';

  @override
  String get tonpuusen => 'Solo Est (Tonpuusen)';

  @override
  String get hanchan => 'Est + Sud (Hanchan)';

  @override
  String get language => 'Lingua';

  @override
  String get langSystem => 'Sistema';

  @override
  String get showKanji => 'Mostra i kanji';

  @override
  String get botSpeed => 'Velocità dei bot';

  @override
  String get speedFast => 'Veloce';

  @override
  String get speedNormal => 'Normale';

  @override
  String get speedSlow => 'Lenta';

  @override
  String get reduceMotion => 'Riduci movimento';

  @override
  String get you => 'Tu';

  @override
  String bot(int n) {
    return 'Bot $n';
  }

  @override
  String tilesLeft(int n) {
    return 'Tessere nel muro: $n';
  }

  @override
  String honba(int n) {
    return 'Honba $n';
  }

  @override
  String sticks(int n) {
    return 'Bastoncini riichi $n';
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
  String get actPass => 'Passa';

  @override
  String get riichiPick => 'Riichi: scegli lo scarto';

  @override
  String get cancel => 'Annulla';

  @override
  String handWon(String who) {
    return 'Vince $who';
  }

  @override
  String get byTsumo => 'in tsumo';

  @override
  String byRon(String who) {
    return 'in ron su $who';
  }

  @override
  String get draw => 'Pareggio (Ryuukyoku)';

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
    return 'Punti base: $n';
  }

  @override
  String get points => 'Punti';

  @override
  String get next => 'Mano successiva';

  @override
  String get gameOver => 'Fine partita';

  @override
  String get finalRanking => 'Classifica finale';

  @override
  String get backToMenu => 'Torna al menu';

  @override
  String get quitGame => 'Abbandonare la partita?';

  @override
  String get quit => 'Abbandona';

  @override
  String get keyboardHint =>
      'Tasti: 1-9/0/-/= scegli una tessera, Invio scarta, T tsumo, R ron/riichi, P pon, C chi, K kan, Spazio passa';

  @override
  String get wind0 => 'Est';

  @override
  String get wind1 => 'Sud';

  @override
  String get wind2 => 'Ovest';

  @override
  String get wind3 => 'Nord';

  @override
  String round(String wind, int n) {
    return '$wind $n';
  }
}
