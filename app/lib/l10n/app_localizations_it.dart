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

  @override
  String get solo => 'Gioca contro i bot';

  @override
  String get hostGame => 'Crea una partita in LAN';

  @override
  String get joinGame => 'Entra in una partita in LAN';

  @override
  String get yourName => 'Il tuo nome';

  @override
  String get roomCode => 'Codice stanza (facoltativo, 4 cifre)';

  @override
  String get turnTimer => 'Timer per turno';

  @override
  String get timerOff => 'Spento';

  @override
  String seconds(int n) {
    return '$n s';
  }

  @override
  String get openRoom => 'Apri la stanza';

  @override
  String get lobby => 'Stanza';

  @override
  String get startGame => 'Inizia (i posti vuoti vanno ai bot)';

  @override
  String get seatBot => 'bot';

  @override
  String get seatEmpty => 'libero: giocherà un bot';

  @override
  String spectators(int n) {
    return 'Spettatori: $n';
  }

  @override
  String get joinHint =>
      'Sulla stessa Wi-Fi: apri l\'app e scegli questa stanza, oppure inquadra il QR o apri l\'indirizzo nel browser.';

  @override
  String codeLabel(String code) {
    return 'Codice: $code';
  }

  @override
  String get roomsFound => 'Stanze in questa rete';

  @override
  String get noRooms => 'Cerco stanze… nessuna per ora.';

  @override
  String get address => 'Indirizzo dell\'host (es. 192.168.1.20)';

  @override
  String get connect => 'Connetti';

  @override
  String get spectate => 'Guarda come spettatore';

  @override
  String get connecting => 'Connessione…';

  @override
  String get cannotConnect => 'Impossibile raggiungere l\'host.';

  @override
  String get rejectCode => 'Codice stanza sbagliato.';

  @override
  String get rejectFull => 'La stanza è piena.';

  @override
  String get rejectProtocol =>
      'Versioni dell\'app diverse: aggiorna entrambi i dispositivi.';

  @override
  String get rejectToken => 'Quel posto non è più disponibile.';

  @override
  String get disconnected => 'Connessione persa.';

  @override
  String get rejoin => 'Riconnetti';

  @override
  String get waitingHost => 'In attesa che l\'host inizi…';

  @override
  String get waitingOthers => 'In attesa degli altri…';

  @override
  String get hostOnlyNative =>
      'Per ospitare serve l\'app (iOS, Android, macOS, Windows, Linux); dal browser si può entrare.';

  @override
  String get chat => 'Messaggio';

  @override
  String get you2 => 'tu';

  @override
  String get resumeGame => 'Riprendi partita';

  @override
  String get migrating =>
      'Host caduto: la stanza passa a un altro dispositivo…';

  @override
  String get assist => 'Aiuti del tutor';

  @override
  String get assistOff => 'Nessun aiuto';

  @override
  String get assistCoach => 'Allenatore';

  @override
  String get assistGuided => 'Guidata';

  @override
  String get guidedGame => 'Partita guidata';

  @override
  String get tutor => 'Tutor';

  @override
  String get showAdvice => 'Mostra consiglio';

  @override
  String get usesAssist => 'Gioca con gli aiuti';

  @override
  String shantenN(int n) {
    return '$n passi dal tenpai';
  }

  @override
  String tenpaiOn(String tiles) {
    return 'Tenpai, attendi $tiles';
  }

  @override
  String suggest(String move) {
    return 'Consiglio: $move';
  }

  @override
  String get colDiscard => 'Scarto';

  @override
  String get colShanten => 'Shanten';

  @override
  String get colUseful => 'Utili';

  @override
  String get colRisk => 'Rischio';

  @override
  String get gradeBest => 'Ottima scelta';

  @override
  String get gradeGood => 'Buona scelta';

  @override
  String gradeInaccuracy(String move) {
    return 'Imprecisione: il tutor preferiva $move';
  }

  @override
  String gradeMistake(String move) {
    return 'Errore: il tutor preferiva $move';
  }

  @override
  String tutorSummary(int best, int good, int inaccuracy, int mistake) {
    return 'Tutor: $best ottime, $good buone, $inaccuracy imprecisioni, $mistake errori';
  }

  @override
  String moveRiichi(String tile) {
    return 'riichi su $tile';
  }

  @override
  String get movePass => 'passa';

  @override
  String get hintWin => 'Puoi vincere: dichiaralo.';

  @override
  String get hintTenpai => 'Questo scarto ti porta in tenpai.';

  @override
  String hintEfficiency(int n) {
    return 'Questo scarto tiene più tessere utili: $n tessere non ancora viste migliorano la mano.';
  }

  @override
  String hintIsolated(String tile) {
    return '$tile è isolata: non ha tessere vicine con cui fare sequenze o terne.';
  }

  @override
  String get hintFuriten =>
      'Attenzione: attendi una tessera che hai già scartato. Sei in furiten e non puoi fare ron.';

  @override
  String get hintNoYaku =>
      'La mano non ha yaku: senza riichi può vincere solo con uno yaku da tsumo.';

  @override
  String get hintRiichi =>
      'Dichiara riichi: l\'attesa è buona e il riichi aggiunge valore.';

  @override
  String get hintDama =>
      'Resta dama (senza riichi): la mano vale già abbastanza, l\'attesa è scarsa o il muro è quasi finito.';

  @override
  String get hintFold =>
      'Un avversario è probabilmente in tenpai e la tua mano è lenta o economica: difenditi.';

  @override
  String get hintPush =>
      'C\'è una minaccia, ma la tua mano merita di spingere.';

  @override
  String hintGenbutsu(String tile) {
    return '$tile è genbutsu: il giocatore in riichi l\'ha già scartata, quindi non può farti ron.';
  }

  @override
  String hintSuji(String tile) {
    return '$tile è suji rispetto al riichi: più sicura di una tessera qualsiasi.';
  }

  @override
  String get hintCallYakuhai =>
      'Chiama pon: una terna di questo onore ti dà uno yaku (yakuhai).';

  @override
  String get hintCallSpeed =>
      'Chiama: la mano tiene uno yaku e si avvicina al tenpai.';

  @override
  String get hintPassNoYaku => 'Passa: aprendo la mano resteresti senza yaku.';

  @override
  String get hintPassSlow =>
      'Passa: la chiamata non accelera abbastanza la mano.';

  @override
  String get hintPassDefend =>
      'Passa: c\'è un riichi e la mano è troppo lenta per aprirla.';

  @override
  String get hintKan =>
      'Dichiara kan: la mano resta veloce e si scopre un nuovo dora.';

  @override
  String get academy => 'Lezioni';

  @override
  String get glossary => 'Glossario';

  @override
  String get puzzles => 'Puzzle';

  @override
  String get campaign => 'Campagna';

  @override
  String get back => 'Indietro';

  @override
  String get practiceStart => 'Esercizio';

  @override
  String get lessonDone => 'Fatto';

  @override
  String practice(int n, int total) {
    return 'Esercizio: $n su $total risolti';
  }

  @override
  String get search => 'Cerca';

  @override
  String yakumanHan(int n) {
    return 'Yakuman ×$n';
  }

  @override
  String hanClosedOnly(int n) {
    return '$n han, solo chiusa';
  }

  @override
  String hanOpenClosed(int closed, int open) {
    return '$closed han chiusa, $open aperta';
  }

  @override
  String get puzzleWaits => 'Trova le attese';

  @override
  String get puzzleDiscard => 'Scarto migliore';

  @override
  String get puzzleScore => 'Quanto vale?';

  @override
  String get puzzleDefense => 'Tessera sicura';

  @override
  String get puzzleEasy => 'Facile';

  @override
  String get puzzleMedium => 'Medio';

  @override
  String get puzzleHard => 'Difficile';

  @override
  String puzzleStats(int solved, int tried) {
    return '$solved risolti su $tried';
  }

  @override
  String get campaignIntro =>
      'Sali di grado: ogni tappa è una partita da solo contro bot più forti. Arriva al piazzamento indicato o meglio per sbloccare la successiva.';

  @override
  String needRank(int n) {
    return 'arriva $n° o meglio';
  }

  @override
  String bestRank(int n) {
    return 'migliore $n°';
  }

  @override
  String get qWaits => 'Questa mano è in tenpai. Quali tessere vincono?';

  @override
  String get qDiscard => 'Quale scarto rende la mano più veloce?';

  @override
  String qScore(String who) {
    return '$who: quanti punti?';
  }

  @override
  String get qDefense =>
      'Un avversario ha dichiarato riichi. Quale tua tessera è sicura al 100%?';

  @override
  String get dealerRon => 'Il mazziere vince di ron';

  @override
  String get nonDealerRon => 'Un non mazziere vince di ron';

  @override
  String get pickWaits => 'Seleziona tutte le tessere vincenti, poi verifica.';

  @override
  String get check => 'Verifica';

  @override
  String get doraIndicator => 'Indicatore dora';

  @override
  String get dealer => 'Mazziere';

  @override
  String get nonDealer => 'Non mazziere';

  @override
  String roundEastSeat(String wind) {
    return 'Giro di Est, posto $wind';
  }

  @override
  String get riichiRiver => 'Il fiume di chi è in riichi:';

  @override
  String get yourHand => 'La tua mano:';

  @override
  String get correct => 'Giusto!';

  @override
  String get wrong => 'Non proprio.';

  @override
  String get nextPuzzle => 'Prossimo puzzle';

  @override
  String answerWaits(String tiles) {
    return 'Attese: $tiles';
  }

  @override
  String get answerDiscard =>
      'Prima lo shanten più basso, poi le tessere più utili:';

  @override
  String answerScore(int points) {
    return 'Pagamento: $points punti';
  }

  @override
  String answerDefense(String tiles) {
    return 'Sicure: $tiles. Sono nel fiume di chi è in riichi, quindi un ron su di esse sarebbe furiten.';
  }

  @override
  String campaignTitle(String rank) {
    return 'Grado: $rank';
  }

  @override
  String get learn => 'Impara';

  @override
  String get forward => 'Avanti';

  @override
  String get data => 'Profilo e dati';

  @override
  String get stats => 'Statistiche';

  @override
  String get history => 'Storico';

  @override
  String get backupSync => 'Backup e sync';

  @override
  String get modeSolo => 'Da solo';

  @override
  String get modeHost => 'LAN (host)';

  @override
  String get modeGuest => 'LAN (ospite)';

  @override
  String get allModes => 'Tutte le modalità';

  @override
  String get noGames =>
      'Ancora nessuna partita registrata. Ogni partita che giochi viene salvata qui.';

  @override
  String get gamesPlayed => 'Partite concluse';

  @override
  String get avgRank => 'Piazzamento medio';

  @override
  String get rankSpread => '1° / 2° / 3° / 4°';

  @override
  String get handsPlayed => 'Mani giocate';

  @override
  String get winRate => 'Mani vinte (agari)';

  @override
  String get tsumoShare => 'Vinte di tsumo';

  @override
  String get dealInRate => 'Ron concessi (houjuu)';

  @override
  String get riichiRate => 'Mani con riichi';

  @override
  String get openRate => 'Mani aperte (furo)';

  @override
  String get drawTenpai => 'Tenpai a muro finito';

  @override
  String get avgWin => 'Vincita media';

  @override
  String get avgDealIn => 'Perdita media su ron';

  @override
  String get topYaku => 'Gli yaku con cui vinci';

  @override
  String get unfinished => 'non finita';

  @override
  String get deleteGame => 'Eliminare questa partita?';

  @override
  String get ok => 'OK';

  @override
  String get resultDealIn => 'Ron concesso';

  @override
  String get resultOtherWin => 'Ha vinto un altro';

  @override
  String get showAllHands => 'Tutte le mani';

  @override
  String get stepBack => 'Indietro';

  @override
  String get stepForward => 'Avanti';

  @override
  String get prevDecision => 'Decisione precedente';

  @override
  String get nextDecision => 'Decisione successiva';

  @override
  String get dataMine => 'Miei';

  @override
  String get dataTheirs => 'Di un\'altra persona';

  @override
  String get dataMineHint =>
      'L\'altro dispositivo o il file sono tuoi: partite, progressi e impostazioni vengono uniti.';

  @override
  String get dataTheirsHint =>
      'L\'altro dispositivo è di un\'altra persona: le sue partite arrivano col suo nome, i tuoi progressi restano tuoi.';

  @override
  String get backup => 'Backup';

  @override
  String get backupHint =>
      'Tutto in un file JSON: partite, replay, progressi e impostazioni. L\'importazione unisce, non si perde nulla.';

  @override
  String get exportData => 'Esporta';

  @override
  String get importData => 'Importa';

  @override
  String get exported => 'Salvato.';

  @override
  String imported(int n) {
    return 'Importate $n partite nuove.';
  }

  @override
  String fileError(String error) {
    return 'Impossibile leggere il file: $error';
  }

  @override
  String get syncLan => 'Sync in LAN';

  @override
  String get syncHint =>
      'Alla fine i due dispositivi hanno lo stesso storico. Uno aspetta e mostra un codice, l\'altro si collega con quel codice.';

  @override
  String get syncWait => 'Aspetta l\'altro dispositivo';

  @override
  String get syncShowCode => 'Scrivi questo codice sull\'altro dispositivo:';

  @override
  String get syncCodeLabel => 'Codice dell\'altro dispositivo';

  @override
  String get syncAddress => 'Indirizzo (se non compare)';

  @override
  String get syncConnect => 'Collegati';

  @override
  String syncDone(int n) {
    return 'Sincronizzato: $n partite nuove.';
  }

  @override
  String get syncWrongCode => 'Codice sbagliato.';

  @override
  String get syncLost => 'L\'altro dispositivo non risponde.';

  @override
  String get syncWebHint =>
      'Dal browser puoi solo collegarti a un dispositivo che aspetta.';

  @override
  String get webStorageHint =>
      'Nel browser i dati stanno nella memoria di questo sito: cancellando i dati del sito spariscono. Esporta un backup ogni tanto.';

  @override
  String get sfxVolume => 'Effetti sonori';

  @override
  String get musicVolume => 'Musica';

  @override
  String get voices => 'Voci delle chiamate';

  @override
  String get voicesCredit =>
      'VOICEVOX: Kurono Takehiro, Aoyama Ryusei, Shirakami Kotarou, Shikoku Metan';

  @override
  String get haptics => 'Vibrazione al tuo turno';

  @override
  String get about => 'Informazioni e crediti';

  @override
  String get legalese =>
      '© 2026 Sotoru · MIT OR Apache-2.0\nNon affiliato a SEGA né alla serie Yakuza / Ryu ga Gotoku.';

  @override
  String get credits =>
      'Tessere: riichi-mahjong-tiles di FluffyStuff (CC0).\nVoci: VOICEVOX:玄野武宏, VOICEVOX:青山龍星, VOICEVOX:白上虎太郎, VOICEVOX:四国めたん.\nEffetti sonori e musica: creati per Jantaku Mahjong (CC0).\nPunteggi verificati con la libreria Python mahjong (MIT).';

  @override
  String get tileSize => 'Dimensione delle tessere';

  @override
  String get twoRowHand => 'Mano su due righe in verticale';

  @override
  String get tileLabels => 'Mostra il nome delle tessere';

  @override
  String get portraitTable => 'Ottimizza per il verticale';

  @override
  String get portraitTableHint =>
      'Gli scarti di tutti dritti, una riga per giocatore';

  @override
  String get tagline => 'Riichi mahjong giapponese';

  @override
  String get guidedHint => 'Il tutor ti suggerisce ogni mossa';

  @override
  String get campaignHint => 'Scala i gradi dan';

  @override
  String get lanGame => 'Partita in LAN';

  @override
  String get multiplayer => 'Multigiocatore';

  @override
  String get multiplayerHint => 'Gioca in LAN con gli amici';

  @override
  String get learnHint => 'Lezioni, puzzle e glossario';

  @override
  String get lessonsHint => 'Le regole passo per passo';

  @override
  String get puzzlesHint => 'Allenati su attese, scarti e punti';

  @override
  String get glossaryHint => 'I termini giapponesi del gioco';

  @override
  String get hostDesc => 'Apri una stanza sul tuo dispositivo';

  @override
  String get joinDesc => 'Con il codice o il QR di chi ospita';

  @override
  String get profileHint => 'Statistiche, storico e backup';

  @override
  String get settingsGame => 'Partita';

  @override
  String get settingsLook => 'Aspetto';

  @override
  String get settingsAudio => 'Audio';

  @override
  String pageOf(Object n, Object total) {
    return 'Pagina $n di $total';
  }

  @override
  String lessonPages(Object n) {
    return '$n pagine';
  }

  @override
  String get withPractice => 'esercizio finale';

  @override
  String get lessonCompleted => 'Lezione completata!';

  @override
  String get nextLesson => 'Prossima lezione';

  @override
  String get backToLessons => 'Torna alle lezioni';

  @override
  String get startHere => 'Inizia da qui';

  @override
  String lessonsProgress(Object done, Object total) {
    return '$done di $total completate';
  }

  @override
  String get lessonNav => 'Frecce ← → per sfogliare';

  @override
  String get prevPage => 'Pagina precedente';
}
