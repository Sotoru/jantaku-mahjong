import 'package:jantaku_engine/jantaku_engine.dart';

import 'text.dart';

class Term {
  const Term(this.romaji, this.kanji, this.meaning, {this.tiles, this.yaku});

  final String romaji;
  final String kanji;
  final Bi meaning;

  /// Example in compact notation (`123m55z`).
  final String? tiles;

  /// Set for yaku entries: han closed/open come from the engine.
  final Yaku? yaku;
}

const glossary = <Term>[
  // --- table and play ------------------------------------------------------
  Term('Jantaku', '雀卓', (
    it: 'Il tavolo da mahjong.',
    en: 'The mahjong table.',
  )),
  Term('Tehai', '手牌', (
    it: 'La mano: 13 tessere, 14 dopo la pescata.',
    en: 'The hand: 13 tiles, 14 after drawing.',
  )),
  Term('Manzu', '萬子', (
    it: 'Il seme dei caratteri (m), da 1 a 9.',
    en: 'The characters suit (m), 1 to 9.',
  ), tiles: '123456789m'),
  Term('Pinzu', '筒子', (
    it: 'Il seme dei cerchi (p), da 1 a 9.',
    en: 'The circles suit (p), 1 to 9.',
  ), tiles: '123456789p'),
  Term('Souzu', '索子', (
    it: 'Il seme dei bambù (s), da 1 a 9.',
    en: 'The bamboo suit (s), 1 to 9.',
  ), tiles: '123456789s'),
  Term('Jihai', '字牌', (
    it:
        'Gli onori: i quattro venti (Est, Sud, Ovest, Nord) e i tre draghi '
        '(bianco, verde, rosso).',
    en:
        'The honors: the four winds (East, South, West, North) and the three '
        'dragons (white, green, red).',
  ), tiles: '1234567z'),
  Term('Routouhai', '老頭牌', (
    it: 'I terminali: gli 1 e i 9 dei semi.',
    en: 'Terminals: the 1s and 9s of the suits.',
  ), tiles: '19m19p19s'),
  Term('Yaochuuhai', '幺九牌', (
    it: 'Terminali e onori insieme.',
    en: 'Terminals and honors together.',
  )),
  Term('Chunchanpai', '中張牌', (
    it: 'Le tessere semplici, dal 2 all\'8.',
    en: 'Simples: the tiles from 2 to 8.',
  ), tiles: '2345678p'),
  Term('Shuntsu', '順子', (
    it: 'Sequenza: tre numeri consecutivi dello stesso seme.',
    en: 'Run: three consecutive numbers in one suit.',
  ), tiles: '345s'),
  Term('Koutsu', '刻子', (
    it: 'Terna: tre tessere uguali.',
    en: 'Triplet: three identical tiles.',
  ), tiles: '777p'),
  Term('Kantsu', '槓子', (
    it: 'Quaterna: quattro tessere uguali, dichiarata con un kan.',
    en: 'Quad: four identical tiles, declared with a kan.',
  ), tiles: '5555z'),
  Term('Jantou', '雀頭', (
    it: 'La coppia della mano finita (detta anche atama, "testa").',
    en: 'The pair of a finished hand (also atama, "head").',
  ), tiles: '22m'),
  Term('Mentsu', '面子', (
    it:
        'Un gruppo: sequenza, terna o quaterna. Una mano finita ha quattro '
        'gruppi e una coppia.',
    en:
        'A set: run, triplet or quad. A finished hand has four sets and a '
        'pair.',
  )),
  Term('Tsumo', 'ツモ', (
    it: 'Pescare dal muro; vincere con la propria pescata.',
    en: 'Drawing from the wall; winning on your own draw.',
  )),
  Term('Ron', 'ロン', (
    it: 'Vincere con lo scarto di un altro giocatore, che paga tutto.',
    en: 'Winning on another player\'s discard; they pay it all.',
  )),
  Term('Pon', 'ポン', (
    it:
        'Prendere uno scarto qualsiasi per fare una terna. La mano diventa '
        'aperta.',
    en: 'Taking any discard to make a triplet. The hand becomes open.',
  )),
  Term('Chi', 'チー', (
    it:
        'Prendere lo scarto del giocatore alla tua sinistra per fare una '
        'sequenza. La mano diventa aperta.',
    en:
        'Taking the discard of the player on your left to make a run. The '
        'hand becomes open.',
  )),
  Term('Kan', 'カン', (
    it:
        'Dichiarare quattro tessere uguali: ankan (tutte tue, mano chiusa), '
        'daiminkan (con uno scarto), shouminkan (aggiunta a un pon). Si pesca '
        'una tessera di rimpiazzo e si scopre un nuovo dora.',
    en:
        'Declaring four identical tiles: ankan (all yours, hand stays '
        'closed), daiminkan (with a discard), shouminkan (added to a pon). '
        'You draw a replacement and a new dora is revealed.',
  )),
  Term('Menzen', '門前', (
    it: 'Mano chiusa: nessuna chiamata (l\'ankan non la apre).',
    en: 'Closed hand: no calls (an ankan keeps it closed).',
  )),
  Term('Naki', '鳴き', (
    it:
        'Chiamare uno scarto (pon, chi, kan). Molti yaku valgono meno o '
        'spariscono con la mano aperta.',
    en:
        'Calling a discard (pon, chi, kan). Many yaku lose value or vanish '
        'on an open hand.',
  )),
  Term('Kawa', '河', (
    it: 'Il fiume: gli scarti di un giocatore, in ordine, sei per riga.',
    en: 'The river: a player\'s discards in order, six per row.',
  )),
  Term('Tsumogiri', 'ツモ切り', (
    it: 'Scartare subito la tessera appena pescata.',
    en: 'Discarding the tile you just drew.',
  )),
  Term('Oya', '親', (
    it:
        'Il mazziere (Est). Vince e paga il 50% in più e, se vince o è in '
        'tenpai al pareggio, resta mazziere (renchan).',
    en:
        'The dealer (East). Wins and pays 50% more and, on a win or tenpai at '
        'a draw, stays dealer (renchan).',
  )),
  Term('Ko', '子', (it: 'Chi non è mazziere.', en: 'A non-dealer.')),
  Term('Kyoku', '局', (
    it: 'Una mano della partita (Est 1, Est 2…).',
    en: 'One hand of the game (East 1, East 2…).',
  )),
  Term('Honba', '本場', (
    it:
        'Contatore delle mani ripetute: ogni honba aggiunge 300 punti alla '
        'prossima vincita.',
    en:
        'Counter of repeated hands: each honba adds 300 points to the next '
        'win.',
  )),
  Term('Tonpuusen', '東風戦', (
    it: 'Partita del solo giro di Est (4 mani o più).',
    en: 'Game of the East round only (4 hands or more).',
  )),
  Term('Hanchan', '半荘', (
    it: 'Partita di Est e Sud (8 mani o più).',
    en: 'Game of East and South rounds (8 hands or more).',
  )),
  Term('Ryuukyoku', '流局', (
    it:
        'Pareggio a muro finito: chi è noten paga 3000 punti in tutto a chi '
        'è tenpai.',
    en:
        'Draw when the wall runs out: noten players pay 3000 in total to '
        'those in tenpai.',
  )),
  Term('Haitei', '海底', (
    it: 'L\'ultima tessera del muro.',
    en: 'The last tile of the wall.',
  )),
  Term('Wanpai', '王牌', (
    it:
        'Il muro morto: 14 tessere con gli indicatori dei dora e i rimpiazzi '
        'dei kan.',
    en:
        'The dead wall: 14 tiles holding the dora indicators and the kan '
        'replacements.',
  )),
  // --- reading the hand ----------------------------------------------------
  Term('Shanten', '向聴', (
    it: 'Quante tessere mancano al tenpai. 0 = tenpai, 1 = una sola.',
    en: 'How many tiles away from tenpai. 0 = tenpai, 1 = one away.',
  )),
  Term('Tenpai', '聴牌', (
    it: 'Pronto: manca una tessera per vincere.',
    en: 'Ready: one tile from winning.',
  )),
  Term('Noten', '不聴', (it: 'Non in tenpai.', en: 'Not in tenpai.')),
  Term('Ukeire', '受け入れ', (
    it:
        'Le tessere che migliorano la mano, contate fra quelle non ancora '
        'viste.',
    en: 'The tiles that improve the hand, counted among those not yet seen.',
  )),
  Term('Ryanmen', '両面', (
    it: 'Attesa bilaterale: 45 aspetta 3 o 6. La migliore (8 tessere).',
    en: 'Two-sided wait: 45 waits on 3 or 6. The best (8 tiles).',
  ), tiles: '45m'),
  Term('Kanchan', '嵌張', (
    it: 'Attesa centrale: 46 aspetta solo il 5.',
    en: 'Closed wait: 46 waits only on 5.',
  ), tiles: '46p'),
  Term('Penchan', '辺張', (
    it: 'Attesa al bordo: 12 aspetta solo il 3, 89 solo il 7.',
    en: 'Edge wait: 12 waits only on 3, 89 only on 7.',
  ), tiles: '12s'),
  Term('Shanpon', '双碰', (
    it: 'Due coppie: la prima che diventa terna vince.',
    en: 'Two pairs: whichever becomes a triplet wins.',
  ), tiles: '33m77p'),
  Term('Tanki', '単騎', (
    it: 'Attesa sulla coppia: si aspetta il gemello di una tessera sola.',
    en: 'Pair wait: waiting for the twin of a single tile.',
  ), tiles: '6z'),
  Term('Furiten', '振聴', (
    it:
        'Se una delle tue attese è nel tuo fiume non puoi fare ron, solo '
        'tsumo. Vale anche se hai lasciato passare una tua vincita (fino al '
        'prossimo scarto, o per sempre in riichi).',
    en:
        'If any of your waits is in your own river you cannot ron, only '
        'tsumo. Passing on a win does the same (until your next discard, or '
        'for good in riichi).',
  )),
  Term('Dama', '黙聴', (
    it: 'Restare in tenpai senza dichiarare riichi.',
    en: 'Staying in tenpai without declaring riichi.',
  )),
  // --- value ---------------------------------------------------------------
  Term('Yaku', '役', (
    it:
        'Una combinazione che dà diritto a vincere. Senza almeno uno yaku '
        'non si può vincere, anche con la mano completa. Dora non conta.',
    en:
        'A pattern that lets you win. Without at least one yaku you cannot '
        'win, even with a complete hand. Dora does not count.',
  )),
  Term('Han', '翻', (
    it: 'I "raddoppi" della mano: ogni yaku e ogni dora vale uno o più han.',
    en: 'The hand\'s "doubles": each yaku and each dora is worth han.',
  )),
  Term('Fu', '符', (
    it:
        'Punti minuti: 20 di base (25 nel chiitoitsu), più terne, attese e '
        'modo di vincere; arrotondati alla decina.',
    en:
        'Minipoints: 20 to start (25 for chiitoitsu), plus triplets, waits '
        'and how you won; rounded up to ten.',
  )),
  Term('Dora', 'ドラ', (
    it:
        'Tessera bonus: quella dopo l\'indicatore scoperto (dopo il 9 viene '
        'l\'1, Nord → Est, rosso → bianco). Ogni copia vale un han.',
    en:
        'Bonus tile: the one after the revealed indicator (9 → 1, North → '
        'East, red → white). Each copy is one han.',
  )),
  Term('Aka dora', '赤ドラ', (
    it: 'I tre 5 rossi, uno per seme: un han ciascuno.',
    en: 'The three red fives, one per suit: one han each.',
  ), tiles: '0m0p0s'),
  Term('Ura dora', '裏ドラ', (
    it:
        'Dora nascosti sotto gli indicatori: contano solo per chi vince in '
        'riichi.',
    en:
        'Dora hidden under the indicators: they count only for a riichi '
        'winner.',
  )),
  Term('Mangan', '満貫', (
    it:
        'Limite di 5 han (o 4 han 40 fu, 3 han 70 fu): 8000 punti, 12000 '
        'per il mazziere.',
    en:
        'Limit of 5 han (or 4 han 40 fu, 3 han 70 fu): 8000 points, 12000 '
        'for the dealer.',
  )),
  Term('Haneman', '跳満', (
    it: '6–7 han: 12000 (18000 il mazziere).',
    en: '6–7 han: 12000 (18000 for the dealer).',
  )),
  Term('Baiman', '倍満', (
    it: '8–10 han: 16000 (24000 il mazziere).',
    en: '8–10 han: 16000 (24000 for the dealer).',
  )),
  Term('Sanbaiman', '三倍満', (
    it: '11–12 han: 24000 (36000 il mazziere).',
    en: '11–12 han: 24000 (36000 for the dealer).',
  )),
  Term('Yakuman', '役満', (
    it:
        'Il limite massimo: 32000 (48000 il mazziere). Anche 13 han o più '
        '(kazoe yakuman).',
    en:
        'The top limit: 32000 (48000 for the dealer). Also 13 han or more '
        '(kazoe yakuman).',
  )),
  // --- defense -------------------------------------------------------------
  Term('Houjuu', '放銃', (
    it: 'Fare ron a un avversario: pagare la sua vincita da soli.',
    en: 'Dealing in: paying someone\'s win by yourself.',
  )),
  Term('Oshi / Ori', '押し・降り', (
    it:
        'Spingere (giocare per vincere) o ritirarsi (scartare solo tessere '
        'sicure).',
    en: 'Pushing (playing to win) or folding (discarding only safe tiles).',
  )),
  Term('Genbutsu', '現物', (
    it:
        'Una tessera che l\'avversario ha già scartato: contro di lui è '
        'sicura al 100% per via del furiten.',
    en:
        'A tile the opponent already discarded: 100% safe against them '
        'because of furiten.',
  )),
  Term('Suji', '筋', (
    it:
        'Se ha scartato il 4, un\'attesa bilaterale 23 o 56 su 1-4 o 4-7 è '
        'impossibile: 1 e 7 sono più sicuri. Coppie suji: 1-4-7, 2-5-8, '
        '3-6-9.',
    en:
        'If they discarded 4, a two-sided wait on 1-4 or 4-7 is impossible: '
        '1 and 7 are safer. Suji lines: 1-4-7, 2-5-8, 3-6-9.',
  )),
  Term('Kabe', '壁', (
    it:
        '"Muro": se vedi tutte e quattro le copie di una tessera, nessuno '
        'può avere un\'attesa bilaterale che la usa.',
    en:
        '"Wall": when all four copies of a tile are visible, nobody can hold '
        'a two-sided wait that needs it.',
  )),
  // --- yaku ----------------------------------------------------------------
  Term('Riichi', '立直', (
    it:
        'Mano chiusa in tenpai: dichiari, paghi 1000 punti e da lì scarti '
        'ogni tessera pescata che non vince. Sblocca ippatsu e ura dora.',
    en:
        'Closed hand in tenpai: declare, pay 1000 points, then discard every '
        'drawn tile that does not win. Unlocks ippatsu and ura dora.',
  ), yaku: Yaku.riichi),
  Term('Ippatsu', '一発', (
    it: 'Vincere entro un giro dal riichi, senza chiamate di mezzo.',
    en: 'Winning within one go-around of riichi, with no calls in between.',
  ), yaku: Yaku.ippatsu),
  Term('Double Riichi', '両立直', (
    it: 'Riichi al primo scarto, senza chiamate prima.',
    en: 'Riichi on your first discard, with no calls before it.',
  ), yaku: Yaku.doubleRiichi),
  Term('Menzen Tsumo', '門前清自摸和', (
    it: 'Vincere di tsumo con la mano chiusa.',
    en: 'Winning by tsumo with a closed hand.',
  ), yaku: Yaku.menzenTsumo),
  Term(
    'Pinfu',
    '平和',
    (
      it:
          'Mano chiusa di sole sequenze, coppia che non vale fu, attesa '
          'bilaterale.',
      en: 'Closed hand of runs only, a pair worth no fu, a two-sided wait.',
    ),
    yaku: Yaku.pinfu,
    tiles: '234m567p345s88s23p',
  ),
  Term(
    'Tanyao',
    '断幺九',
    (
      it:
          'Solo tessere semplici (2–8), nessun terminale né onore. Vale anche '
          'aperto (kuitan).',
      en:
          'Simples only (2–8), no terminals or honors. Counts open too '
          '(kuitan).',
    ),
    yaku: Yaku.tanyao,
    tiles: '234m456p678s345s22p',
  ),
  Term(
    'Iipeikou',
    '一盃口',
    (
      it: 'Due sequenze identiche nello stesso seme, mano chiusa.',
      en: 'Two identical runs in one suit, closed hand.',
    ),
    yaku: Yaku.iipeikou,
    tiles: '223344m',
  ),
  Term(
    'Yakuhai',
    '役牌',
    (
      it:
          'Una terna di draghi, del tuo vento o del vento del giro. Lo yaku più '
          'facile con la mano aperta.',
      en:
          'A triplet of dragons, your seat wind or the round wind. The easiest '
          'yaku for an open hand.',
    ),
    yaku: Yaku.chunYakuhai,
    tiles: '777z',
  ),
  Term('Haitei / Houtei', '海底・河底', (
    it:
        'Vincere con l\'ultima tessera del muro (tsumo) o con l\'ultimo '
        'scarto (ron).',
    en: 'Winning on the last wall tile (tsumo) or on the last discard (ron).',
  ), yaku: Yaku.haitei),
  Term('Rinshan Kaihou', '嶺上開花', (
    it: 'Vincere con la tessera di rimpiazzo di un kan.',
    en: 'Winning on a kan replacement tile.',
  ), yaku: Yaku.rinshan),
  Term('Chankan', '槍槓', (
    it: 'Fare ron sulla tessera che un altro aggiunge a un pon (shouminkan).',
    en: 'Ron on the tile someone adds to a pon (shouminkan).',
  ), yaku: Yaku.chankan),
  Term(
    'Chiitoitsu',
    '七対子',
    (
      it: 'Sette coppie diverse. Sempre chiusa, 25 fu.',
      en: 'Seven different pairs. Always closed, 25 fu.',
    ),
    yaku: Yaku.chiitoitsu,
    tiles: '11m44m77p22s99s33z66z',
  ),
  Term(
    'Sanshoku Doujun',
    '三色同順',
    (
      it: 'La stessa sequenza nei tre semi.',
      en: 'The same run in all three suits.',
    ),
    yaku: Yaku.sanshokuDoujun,
    tiles: '345m345p345s',
  ),
  Term(
    'Ittsu',
    '一気通貫',
    (
      it: '123, 456 e 789 dello stesso seme.',
      en: '123, 456 and 789 of one suit.',
    ),
    yaku: Yaku.ittsu,
    tiles: '123456789p',
  ),
  Term(
    'Chanta',
    '混全帯幺九',
    (
      it: 'Ogni gruppo e la coppia contengono un terminale o un onore.',
      en: 'Every set and the pair hold a terminal or an honor.',
    ),
    yaku: Yaku.chanta,
    tiles: '123m789p999s11z789s',
  ),
  Term(
    'Toitoi',
    '対々和',
    (
      it: 'Quattro terne (o quaterne) e una coppia.',
      en: 'Four triplets (or quads) and a pair.',
    ),
    yaku: Yaku.toitoi,
    tiles: '222m555p888s333z66z',
  ),
  Term('Sanankou', '三暗刻', (
    it: 'Tre terne chiuse, fatte senza chiamare.',
    en: 'Three concealed triplets, made without calling.',
  ), yaku: Yaku.sanankou),
  Term(
    'Sanshoku Doukou',
    '三色同刻',
    (
      it: 'La stessa terna nei tre semi.',
      en: 'The same triplet in all three suits.',
    ),
    yaku: Yaku.sanshokuDoukou,
    tiles: '444m444p444s',
  ),
  Term('Sankantsu', '三槓子', (
    it: 'Tre kan.',
    en: 'Three kans.',
  ), yaku: Yaku.sankantsu),
  Term(
    'Honroutou',
    '混老頭',
    (it: 'Solo terminali e onori.', en: 'Terminals and honors only.'),
    yaku: Yaku.honroutou,
    tiles: '111m999p111z555z99s',
  ),
  Term(
    'Shousangen',
    '小三元',
    (
      it: 'Due terne di draghi e la coppia del terzo.',
      en: 'Two dragon triplets and a pair of the third.',
    ),
    yaku: Yaku.shousangen,
    tiles: '555z666z77z',
  ),
  Term(
    'Honitsu',
    '混一色',
    (it: 'Un solo seme più gli onori.', en: 'One suit plus honors.'),
    yaku: Yaku.honitsu,
    tiles: '123456s888s222z55z',
  ),
  Term(
    'Junchan',
    '純全帯幺九',
    (
      it: 'Ogni gruppo e la coppia contengono un terminale, niente onori.',
      en: 'Every set and the pair hold a terminal, no honors.',
    ),
    yaku: Yaku.junchan,
    tiles: '123m789m123p999s11p',
  ),
  Term(
    'Ryanpeikou',
    '二盃口',
    (
      it: 'Due volte iipeikou, mano chiusa.',
      en: 'Iipeikou twice, closed hand.',
    ),
    yaku: Yaku.ryanpeikou,
    tiles: '223344m667788p55s',
  ),
  Term(
    'Chinitsu',
    '清一色',
    (
      it: 'Tutta la mano in un solo seme, niente onori.',
      en: 'The whole hand in one suit, no honors.',
    ),
    yaku: Yaku.chinitsu,
    tiles: '11123455678999m',
  ),
  Term('Nagashi Mangan', '流し満貫', (
    it:
        'Al pareggio, se hai scartato solo terminali e onori e nessuno li ha '
        'chiamati: vale un mangan.',
    en:
        'At a draw, if you discarded only terminals and honors and none was '
        'called: worth a mangan.',
  ), yaku: Yaku.nagashiMangan),
  // --- yakuman -------------------------------------------------------------
  Term(
    'Kokushi Musou',
    '国士無双',
    (
      it: 'Tredici orfani: uno di ogni terminale e onore, più un doppione.',
      en: 'Thirteen orphans: one of each terminal and honor, plus a pair.',
    ),
    yaku: Yaku.kokushi,
    tiles: '19m19p19s12345677z',
  ),
  Term('Suuankou', '四暗刻', (
    it: 'Quattro terne chiuse.',
    en: 'Four concealed triplets.',
  ), yaku: Yaku.suuankou),
  Term(
    'Daisangen',
    '大三元',
    (it: 'Tre terne di draghi.', en: 'Three dragon triplets.'),
    yaku: Yaku.daisangen,
    tiles: '555z666z777z',
  ),
  Term('Shousuushii / Daisuushii', '小四喜・大四喜', (
    it:
        'Tre terne di venti e la coppia del quarto, oppure quattro terne di '
        'venti (doppio yakuman).',
    en:
        'Three wind triplets and a pair of the fourth, or four wind '
        'triplets (double yakuman).',
  ), yaku: Yaku.shousuushii),
  Term('Tsuuiisou', '字一色', (
    it: 'Solo onori.',
    en: 'Honors only.',
  ), yaku: Yaku.tsuuiisou),
  Term('Chinroutou', '清老頭', (
    it: 'Solo terminali.',
    en: 'Terminals only.',
  ), yaku: Yaku.chinroutou),
  Term(
    'Ryuuiisou',
    '緑一色',
    (
      it: 'Solo tessere verdi: 2, 3, 4, 6, 8 di bambù e il drago verde.',
      en: 'Green tiles only: 2, 3, 4, 6, 8 of bamboo and the green dragon.',
    ),
    yaku: Yaku.ryuuiisou,
    tiles: '22334466888s666z',
  ),
  Term(
    'Chuuren Poutou',
    '九蓮宝燈',
    (
      it:
          'Nove porte: 1112345678999 di un seme più una tessera qualsiasi '
          'dello stesso seme, mano chiusa.',
      en:
          'Nine gates: 1112345678999 of one suit plus any tile of that suit, '
          'closed hand.',
    ),
    yaku: Yaku.chuuren,
    tiles: '1112345678999p',
  ),
  Term('Suukantsu', '四槓子', (
    it: 'Quattro kan.',
    en: 'Four kans.',
  ), yaku: Yaku.suukantsu),
  Term('Tenhou / Chiihou', '天和・地和', (
    it:
        'Il mazziere vince con la mano iniziale (tenhou), o un altro vince '
        'con la prima pescata senza chiamate prima (chiihou).',
    en:
        'The dealer wins on the starting hand (tenhou), or another player '
        'wins on their first draw with no calls before (chiihou).',
  ), yaku: Yaku.tenhou),
];
