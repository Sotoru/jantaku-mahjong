import 'package:jantaku_ai/jantaku_ai.dart';

import 'text.dart';

/// A paragraph with an optional row of example tiles (compact notation).
class Section {
  const Section(this.text, [this.tiles]);

  final Bi text;
  final String? tiles;
}

class Lesson {
  const Lesson(this.id, this.title, this.sections, {this.practice});

  final String id;
  final Bi title;
  final List<Section> sections;

  /// Three generated puzzles close the lesson; null for reading only.
  final (PuzzleKind, PuzzleLevel)? practice;
}

const academy = <Lesson>[
  Lesson(
    'tiles',
    (it: 'Le tessere', en: 'The tiles'),
    [
      Section((
        it:
            'Si gioca con 136 tessere: quattro copie di 34 tipi. Ci sono tre '
            'semi numerati da 1 a 9: caratteri (manzu, m), cerchi (pinzu, p) e '
            'bambù (souzu, s).',
        en:
            'The game uses 136 tiles: four copies of 34 kinds. There are three '
            'suits numbered 1 to 9: characters (manzu, m), circles (pinzu, p) '
            'and bamboo (souzu, s).',
      ), '123456789m'),
      Section((
        it: 'Cerchi e bambù. L\'1 di bambù è un uccellino.',
        en: 'Circles and bamboo. The 1 of bamboo is a bird.',
      ), '123456789p123456789s'),
      Section((
        it:
            'Gli onori: i quattro venti Est, Sud, Ovest, Nord (東南西北) e i tre '
            'draghi bianco, verde e rosso (白發中). Non formano sequenze.',
        en:
            'The honors: the four winds East, South, West, North (東南西北) and '
            'the three dragons white, green and red (白發中). They never form '
            'runs.',
      ), '1234567z'),
      Section((
        it:
            'In ogni seme un 5 è rosso (aka dora): vale un han in più a chi lo '
            'usa in una mano vincente.',
        en:
            'In each suit one 5 is red (aka dora): it adds one han to a winning '
            'hand that uses it.',
      ), '0m0p0s'),
      Section((
        it:
            'Gli 1 e i 9 sono terminali; dal 2 all\'8 sono semplici. Questa '
            'differenza conta per molti yaku.',
        en:
            '1s and 9s are terminals; 2 to 8 are simples. Many yaku depend on '
            'this.',
      ), '19m28p37s'),
    ],
  ),
  Lesson(
    'hand',
    (it: 'La mano vincente', en: 'A winning hand'),
    [
      Section((
        it:
            'Hai 13 tessere. A ogni turno ne peschi una e ne scarti una. Vinci '
            'quando le 14 tessere formano quattro gruppi e una coppia.',
        en:
            'You hold 13 tiles. Each turn you draw one and discard one. You win '
            'when the 14 tiles form four sets and a pair.',
      ), '123m456p789s222z55m'),
      Section((
        it:
            'Un gruppo è una sequenza (tre numeri consecutivi dello stesso seme, '
            'shuntsu) o una terna (tre uguali, koutsu).',
        en:
            'A set is a run (three consecutive numbers in one suit, shuntsu) or '
            'a triplet (three identical tiles, koutsu).',
      ), '345s777p'),
      Section((
        it: 'Le sequenze non girano: 891 non vale, e gli onori fanno solo terne.',
        en: 'Runs do not wrap: 891 is not a run, and honors only make triplets.',
      )),
      Section((
        it:
            'Due forme speciali: sette coppie diverse (chiitoitsu) e i tredici '
            'orfani (kokushi musou).',
        en:
            'Two special shapes: seven different pairs (chiitoitsu) and the '
            'thirteen orphans (kokushi musou).',
      ), '11m44m77p22s99s33z66z'),
    ],
  ),
  Lesson(
    'turn',
    (it: 'Turni e chiamate', en: 'Turns and calls'),
    [
      Section((
        it:
            'Si gioca in senso antiorario a partire dal mazziere (Est). Peschi '
            'dal muro e scarti nel tuo fiume, davanti a te.',
        en:
            'Play goes counter-clockwise from the dealer (East). You draw from '
            'the wall and discard into your river, in front of you.',
      )),
      Section((
        it:
            'Pon: chiunque scarti una tessera di cui hai una coppia, puoi '
            'prenderla e mostrare la terna. Il turno passa a te.',
        en:
            'Pon: when anyone discards a tile you hold a pair of, you may take '
            'it and show the triplet. The turn jumps to you.',
      ), '555p'),
      Section((
        it:
            'Chi: solo dallo scarto del giocatore alla tua sinistra, per '
            'completare una sequenza.',
        en: 'Chi: only from the player on your left, to complete a run.',
      ), '678s'),
      Section((
        it:
            'Kan: con quattro uguali. Peschi un rimpiazzo e si scopre un nuovo '
            'indicatore di dora.',
        en:
            'Kan: with four of a kind. You draw a replacement and a new dora '
            'indicator is revealed.',
      ), '9999m'),
      Section((
        it:
            'Chiamare apre la mano: molti yaku richiedono la mano chiusa e il '
            'riichi non è più possibile. Ron (vincere su uno scarto) ha la '
            'precedenza su pon e kan, che hanno la precedenza su chi.',
        en:
            'Calling opens the hand: many yaku need it closed and riichi is no '
            'longer possible. Ron (winning on a discard) beats pon and kan, '
            'which beat chi.',
      )),
    ],
  ),
  Lesson(
    'waits',
    (it: 'Tenpai e attese', en: 'Tenpai and waits'),
    [
      Section((
        it:
            'Sei in tenpai quando manca una sola tessera per vincere. Le tessere '
            'che completano la mano sono le tue attese.',
        en:
            'You are in tenpai when one tile completes the hand. The tiles that '
            'do are your waits.',
      )),
      Section((
        it:
            'Ryanmen (bilaterale): 45 aspetta 3 e 6, fino a 8 tessere. È '
            'l\'attesa migliore.',
        en:
            'Ryanmen (two-sided): 45 waits on 3 and 6, up to 8 tiles. The best '
            'wait.',
      ), '45m'),
      Section((
        it:
            'Kanchan (46 aspetta il 5) e penchan (12 aspetta il 3) hanno una '
            'sola tessera vincente: 4 copie al massimo.',
        en:
            'Kanchan (46 waits on 5) and penchan (12 waits on 3) have one '
            'winning kind: 4 copies at most.',
      ), '46p12s'),
      Section((
        it:
            'Shanpon (due coppie) e tanki (una tessera sola) completano la '
            'coppia o una terna.',
        en:
            'Shanpon (two pairs) and tanki (a single tile) complete the pair or '
            'a triplet.',
      ), '33m77p'),
      Section((
        it:
            'Le mani di un solo seme possono avere molte attese insieme: '
            '2345678 aspetta 2, 5 e 8.',
        en:
            'One-suit hands can wait on many tiles at once: 2345678 waits on 2, '
            '5 and 8.',
      ), '2345678s'),
    ],
    practice: (PuzzleKind.waits, PuzzleLevel.easy),
  ),
  Lesson(
    'yaku',
    (it: 'Gli yaku', en: 'Yaku'),
    [
      Section((
        it:
            'Per vincere serve almeno uno yaku, cioè una combinazione che vale '
            'han. Una mano completa senza yaku non può vincere: è l\'errore più '
            'comune dei principianti.',
        en:
            'To win you need at least one yaku, a pattern worth han. A complete '
            'hand without one cannot win: the most common beginner mistake.',
      )),
      Section((
        it:
            'Riichi: con la mano chiusa in tenpai lo dichiari e sei a posto. È '
            'lo yaku più usato.',
        en:
            'Riichi: declare it with a closed tenpai hand and you have a yaku. '
            'The most common one.',
      )),
      Section((
        it: 'Tanyao: solo tessere dal 2 all\'8. Vale anche con la mano aperta.',
        en: 'Tanyao: only tiles from 2 to 8. Counts with an open hand too.',
      ), '234m456p678s345s22p'),
      Section((
        it:
            'Yakuhai: una terna di draghi, del tuo vento o del vento del giro. '
            'Il modo più semplice di avere uno yaku chiamando.',
        en:
            'Yakuhai: a triplet of dragons, your seat wind or the round wind. '
            'The simplest way to have a yaku while calling.',
      ), '777z'),
      Section((
        it:
            'Menzen tsumo (vincere di tsumo chiuso) e pinfu (solo sequenze, '
            'attesa bilaterale, chiuso) completano gli yaku base. Il glossario '
            'li elenca tutti.',
        en:
            'Menzen tsumo (closed tsumo win) and pinfu (runs only, two-sided '
            'wait, closed) complete the basics. The glossary lists them all.',
      )),
    ],
  ),
  Lesson(
    'efficiency',
    (it: 'Scartare bene', en: 'Efficient discards'),
    [
      Section((
        it:
            'Lo shanten dice quante tessere ti separano dal tenpai. Scarta la '
            'tessera che lo abbassa, o che almeno non lo alza.',
        en:
            'Shanten counts how many tiles you are from tenpai. Discard the '
            'tile that lowers it, or at least keeps it.',
      )),
      Section((
        it:
            'A parità di shanten, scegli la mano con più tessere utili '
            '(ukeire): quelle che, pescate, migliorano la mano.',
        en:
            'At equal shanten, keep the hand with more useful tiles (ukeire): '
            'the draws that would improve it.',
      )),
      Section((
        it:
            'Per prime vanno le tessere isolate: onori che non sono yakuhai, '
            'poi terminali soli, poi semplici sole.',
        en:
            'Isolated tiles go first: honors that are not yakuhai, then lone '
            'terminals, then lone simples.',
      ), '4z9m'),
      Section((
        it:
            'Fra le forme incomplete: una coppia vale come attesa, 45 è meglio '
            'di 46 che è meglio di 12.',
        en:
            'Among incomplete shapes: a pair is a valid wait, 45 beats 46 which '
            'beats 12.',
      ), '45m46p12s'),
    ],
    practice: (PuzzleKind.discard, PuzzleLevel.easy),
  ),
  Lesson(
    'riichi',
    (it: 'Riichi e furiten', en: 'Riichi and furiten'),
    [
      Section((
        it:
            'In riichi paghi 1000 punti (un bastoncino) e non puoi più cambiare '
            'la mano: scarti ogni tessera pescata che non vince.',
        en:
            'In riichi you pay 1000 points (one stick) and can no longer change '
            'the hand: every drawn tile that does not win is discarded.',
      )),
      Section((
        it:
            'In cambio: uno yaku, la possibilità di ippatsu e gli ura dora. '
            'Conviene quasi sempre con un\'attesa buona.',
        en:
            'In return: a yaku, a chance of ippatsu and the ura dora. Almost '
            'always worth it on a good wait.',
      )),
      Section((
        it:
            'Furiten: se una qualsiasi delle tue attese è nel tuo fiume, non '
            'puoi fare ron, solo tsumo. Controlla sempre le tue attese contro i '
            'tuoi scarti.',
        en:
            'Furiten: if any of your waits is in your own river you cannot ron, '
            'only tsumo. Always check your waits against your discards.',
      )),
      Section((
        it:
            'Anche lasciar passare una vincita ti mette in furiten fino al tuo '
            'prossimo scarto, e per il resto della mano se sei in riichi.',
        en:
            'Passing on a win also puts you in furiten until your next discard, '
            'and for the rest of the hand in riichi.',
      )),
    ],
  ),
  Lesson(
    'scoring',
    (it: 'Han, fu e punti', en: 'Han, fu and points'),
    [
      Section((
        it:
            'Il valore viene dagli han (yaku e dora) e dai fu (dettagli della '
            'forma). Con 5 han o più contano solo gli han: mangan, haneman, '
            'baiman…',
        en:
            'Value comes from han (yaku and dora) and fu (details of the '
            'shape). From 5 han on only han matter: mangan, haneman, baiman…',
      )),
      Section((
        it:
            'Il dora è la tessera dopo l\'indicatore: se l\'indicatore è il 3 di '
            'cerchi, il dora è il 4 di cerchi. Dopo il 9 viene l\'1.',
        en:
            'The dora is the tile after the indicator: indicator 3p makes 4p '
            'dora. After 9 comes 1.',
      ), '3p4p'),
      Section((
        it:
            'Punti base = fu × 2^(han+2). Un non mazziere che fa ron prende 4 '
            'volte i punti base, il mazziere 6, arrotondati al centinaio.',
        en:
            'Base points = fu × 2^(han+2). A non-dealer ron takes 4 times the '
            'base, a dealer 6, rounded up to 100.',
      )),
      Section((
        it:
            'Valori da ricordare (ron, non mazziere): 1 han 30 fu 1000, 2 han '
            '30 fu 2000, 3 han 30 fu 3900, mangan 8000. Il mazziere: 1500, '
            '2900, 5800, 12000.',
        en:
            'Values to remember (non-dealer ron): 1 han 30 fu 1000, 2 han 30 '
            'fu 2000, 3 han 30 fu 3900, mangan 8000. Dealer: 1500, 2900, 5800, '
            '12000.',
      )),
    ],
    practice: (PuzzleKind.score, PuzzleLevel.easy),
  ),
  Lesson(
    'defense',
    (it: 'Difendersi', en: 'Defense'),
    [
      Section((
        it:
            'Quando un avversario dichiara riichi, chiediti se la tua mano vale '
            'il rischio. Se sei lontano dal tenpai o la mano vale poco, '
            'ritirati (ori).',
        en:
            'When an opponent declares riichi, ask whether your hand is worth '
            'the risk. Far from tenpai or cheap? Fold (ori).',
      )),
      Section((
        it:
            'Genbutsu: le tessere che il giocatore in riichi ha già scartato '
            'sono sicure al 100% contro di lui (furiten). Anche quelle scartate '
            'da altri dopo il suo riichi, se non ha fatto ron.',
        en:
            'Genbutsu: tiles the riichi player already discarded are 100% safe '
            'against them (furiten). So are tiles others discarded after the '
            'riichi that they did not ron.',
      )),
      Section((
        it:
            'Suji: se ha scartato il 4, le attese bilaterali su 1 e 7 sono '
            'impossibili. Più sicuro, non sicuro: restano kanchan e shanpon.',
        en:
            'Suji: if they discarded 4, two-sided waits on 1 and 7 are '
            'impossible. Safer, not safe: kanchan and shanpon remain.',
      ), '147m'),
      Section((
        it:
            'Kabe: se vedi tutte e 4 le copie di un 7, nessuno aspetta 8-9 con '
            'una bilaterale 78: l\'8 e il 9 diventano più sicuri.',
        en:
            'Kabe: if all four copies of a 7 are visible, nobody waits with a '
            'two-sided 78: the 8 and 9 get safer.',
      ), '7777p'),
    ],
    practice: (PuzzleKind.defense, PuzzleLevel.easy),
  ),
  Lesson(
    'game',
    (it: 'La partita', en: 'The game'),
    [
      Section((
        it:
            'Tutti partono da 25.000 punti. Il mazziere (Est) ruota a ogni mano, '
            'a meno che vinca o sia in tenpai al pareggio: allora resta e si '
            'aggiunge un honba (+300 alla prossima vincita).',
        en:
            'Everyone starts at 25,000. The dealer (East) rotates each hand '
            'unless they win or are tenpai at a draw: then they stay and an '
            'honba is added (+300 to the next win).',
      )),
      Section((
        it: 'Tonpuusen: un giro di Est, quattro mani o più. Hanchan: Est e Sud.',
        en:
            'Tonpuusen: one East round, four hands or more. Hanchan: East and '
            'South.',
      )),
      Section((
        it:
            'Al pareggio chi è noten paga 3000 punti in totale a chi è tenpai. '
            'I bastoncini dei riichi restano sul tavolo e vanno al prossimo che '
            'vince.',
        en:
            'At a draw, noten players pay 3000 in total to the tenpai ones. '
            'Riichi sticks stay on the table for the next winner.',
      )),
      Section((
        it:
            'La partita finisce dopo l\'ultima mano o se qualcuno va sotto zero. '
            'Conta il piazzamento: spesso è meglio arrivare secondi senza '
            'rischi che rischiare il quarto posto.',
        en:
            'The game ends after the last hand or when someone drops below '
            'zero. Placement is what counts: second place safely often beats '
            'risking fourth.',
      )),
    ],
  ),
];
