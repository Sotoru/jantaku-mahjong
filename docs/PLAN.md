# Jantaku Mahjong — piano

Questo documento raccoglie le decisioni prese il 2026-12-30.

## Tecnologia e struttura
- **Flutter** con il motore in **Dart puro**, comunicazione solo tramite **comandi/eventi JSON**. Questo permette di sostituire il motore con un core Rust in futuro senza toccare UI e rete.
- **Monorepo** con pub workspaces: `packages/engine` (incluso il protocollo), `packages/ai`, `packages/netplay`, `app`. I tre package non importano Flutter.
- **Riverpod** per lo stato della UI.
- **Test**: regressione sui punteggi, test property-based su muro e regole, partite bot contro bot in CI, golden test per la UI.

## Regole
- **Riichi giapponese a 4 giocatori**, standard da sala. Di default **Tonpuusen**, in opzione **Hanchan**. Aka dora, kuitan, partenza da 25.000 punti. In v1 niente sanma e niente regole locali.
- Priorità delle chiamate: ron > pon/kan > chi. Di default vale l'**atamahane**, il doppio ron è configurabile.
- **Punteggi e shanten** scritti in Dart e validati in CI con la libreria Python `mahjong` (MIT, MahjongRepository/mahjong). Python serve solo in CI.

## Grafica e audio
- Facce delle tessere: **FluffyStuff/riichi-mahjong-tiles (CC0)**, dentro un corpo della tessera disegnato in Flutter, in stile Yakuza. Nessun asset SEGA.
- **Layout adattivo**: in partita il telefono va in orizzontale; menu, Accademia e replay anche in verticale. Sugli schermi larghi il tutor sta in un pannello laterale. Tasti rapidi da tastiera, accessibilità di base (dimensione delle tessere, semi distinguibili anche senza colore, screen reader).
- **Animazioni** brevi e funzionali, con l'opzione "riduci movimento". Schermata di fine mano completa: yaku, han, fu, dora e calcolo passo per passo.
- **Audio**: effetti sonori CC0, musica con licenza libera (crediti nel NOTICE), vibrazione disattivabile, volumi separati. Le voci VOICEVOX si aggiungono solo se le condizioni del personaggio scelto sono compatibili (vedi sotto). Niente voci registrate dagli utenti.
- Motore audio: `flutter_soloud`, anche sul web.

## Multiplayer in LAN
- Qualsiasi app nativa può fare da **host** e serve anche il **client web**. Le app native si trovano con mDNS, dal web si entra con QR o IP.
- **Codice stanza** a 4 cifre (nel QR) oppure "stanza aperta". **Spettatori** ammessi. Niente TLS in LAN.
- **Solo l'host decide lo stato**: le informazioni segrete non lasciano l'host, salvo che verso il successore.
- **Timer** per turno con riserva, configurabile e disattivabile in solo. Ritardo casuale sulle finestre di chiamata. Velocità dei bot regolabile.
- **Disconnessioni**: si rientra con un token, nel frattempo gioca un bot al proprio posto. Il log degli eventi resta su disco e permette "Riprendi partita".
- **Host migration**: l'host designa un successore nativo, che rileva la sua caduta tramite heartbeat e subentra a catena.
- Versione del protocollo nell'handshake e hash di sincronia a ogni evento.

## IA e modalità
- **Bot a 4 livelli**, puramente matematici. Il livello 4 usa Monte Carlo in un isolate, con limite di tempo. In v1 niente rete neurale.
- **Modalità**: A Accademia, B Partita guidata, C Campagna (gradi dan), D Puzzle, E Partita libera.
- Gli **aiuti** si possono attivare anche in LAN, per singolo giocatore, e chi li usa è indicato a tutti.

## Lingua e dati
- **Italiano e inglese**. Termini giapponesi in romaji, kanji attivabili, glossario.
- Dati in **SQLite (drift)**: profilo, progressi, statistiche, replay (seed + eventi). Esporta/importa e sync in LAN. Niente cloud.

## Distribuzione
- Repo pubblica `Sotoru/jantaku-mahjong`, licenza **MIT OR Apache-2.0**.
- **GitHub Actions**: CI a ogni push; release a ogni tag `v*` con APK, DMG (non firmato), Windows, Linux, web e build iOS non firmata. Web pubblico su **GitHub Pages**.
- Nessun account a pagamento per ora: la firma si aggiunge in seguito tramite secret della CI.

## Fasi
| # | Contenuto |
|---|---|
| 0 | Fondamenta: monorepo, CI multipiattaforma, licenze, verifica degli asset ✅ |
| 1 | Motore: tessere, muro con seed, turni, chiamate, riichi, furiten, comandi/eventi JSON ✅ |
| 2 | Punteggi: yaku, han/fu, pagamenti, validazione con `mahjong` Python ✅ |
| 3 | IA: bot livelli 1–4, partite bot contro bot in CI ✅ |
| 4 | UI di gioco: tavolo, layout adattivo, tastiera, fine mano, it/en + kanji ✅ |
| 5 | Multiplayer LAN: host, client web, mDNS, QR, codice stanza, timer, spettatori, riconnessione ✅ |
| 6 | Host migration ✅ |
| 7 | Tutor e partita guidata ✅ |
| 8 | Contenuti: Accademia, Campagna, Puzzle, glossario ✅ |
| 9 | Profilo e dati: SQLite, statistiche, replay, export/import, sync in LAN ✅ |
| 10 | Audio e rifinitura → v1.0 ✅ |

Dalla fase 4 in poi, ogni fase si chiude con un rilascio taggato.

## Stato delle licenze degli asset (verificate in fase 0)
| Asset | Licenza | Stato |
|---|---|---|
| Tessere FluffyStuff/riichi-mahjong-tiles | CC0 1.0 | ✅ incluse in `app/assets/tiles/` |
| Libreria Python `mahjong` (MahjongRepository) | MIT, mantenuta (2.3.0, nov 2026) | ✅ solo per la CI |
| Voci VOICEVOX | Verificate in fase 10. 玄野武宏, 青山龍星, 白上虎太郎 (VirVox): uso commerciale e non commerciale con credito "VOICEVOX:nome"; vietato addestrare modelli; per 青山龍星 le aziende devono chiedere a ななはぴ, un privato no. 四国めたん (zunko.jp): uso libero con credito nell'app in un punto trovabile. | ✅ in `app/assets/audio/voice/`, crediti in impostazioni, "Informazioni" e NOTICE. Escluse dalla licenza MIT/Apache |
| Effetti e musica | sintetizzati da `tools/audio/synth.py`, nessun campione | ✅ CC0 |
| `flutter_soloud` sul web | funziona; senza header COOP/COEP (GitHub Pages) usa la build a thread singolo | ✅ |

## Fase 1: note di implementazione
- **RNG**: xoshiro128** con operazioni esplicite a 32 bit (`packages/engine/lib/src/rng.dart`). Il test golden è stato confrontato con un'implementazione Python di riferimento e gira sia in VM sia in Chrome. Non va cambiato: i replay dipendono da questo generatore.
- **Muro**: `wall[0..121]` sono le tessere vive, `122..135` il muro morto. Le tessere di rinshan si prendono da 135 a scendere; gli indicatori di dora sono 131, 129, … e quelli di ura 130, 128, …
- **Event sourcing**: `Kyoku(setup)` + `commands` produce sempre gli stessi eventi. `Event.toJson(viewer:)` nasconde le informazioni private (mani, pescate, seed, muro). Con `-1` si ottiene la vista spettatore, senza argomento il log completo.
- **Hook per la fase 2**: `Kyoku(canWin: ...)` decide se una forma completa è una vincita legale, cioè se ha almeno uno yaku. Per ora si guarda solo la forma. `Game.finishKyoku(KyokuResult)` riceve i punteggi calcolati dalla fase 2.
- **Limiti ancora aperti** (segnati nel codice con `ponytail:`):
  - kan in riichi: si confrontano solo i tipi di tessera attesi, non la lettura della mano;
  - dora del kan aperto: viene girato al momento dello scarto o del kan successivo;
  - manca il prolungamento della partita nel giro dell'Ovest.
- **Non ancora implementati** (da aggiungere con flag nelle regole): pareggi abortivi (kyuushu kyuuhai, suufon renda, suucha riichi, suukaikan, sanchahou) e pao.
- **Fuzz test**: 2000 mani casuali con controllo che il numero di tessere si conservi e che il replay da JSON sia identico.

## Fase 2: note di implementazione
- `scoreWin(WinInfo, ScoreContext)` (`packages/engine/lib/src/scoring.dart`) prova tutte le letture della mano e tiene la migliore: prima per punti, poi per han, poi per fu. Restituisce gli yaku e i fu **voce per voce**, che poi servono al tutor e alla schermata di fine mano.
- Le regole sono quelle di Riichi standard: kuitan, aka dora, niente kiriage mangan, kazoe fermato a yakuman, yakuman doppi (kokushi 13 attese, suuankou tanki, daisuushii, junsei chuuren), renhou non contato.
- Il motore vincola le vincite allo yaku: senza almeno uno yaku niente tsumo né ron, e il tile atteso causa comunque furiten. A fine mano gli eventi `HandWon`/`ExhaustiveDraw` portano punteggi e `deltas`.
- Pagamenti: honba 300 (100 a testa in tsumo) e bastoncini del riichi vanno solo al primo vincitore se il ron è multiplo. Al pareggio i 3000 punti di noten si dividono tra i giocatori in tenpai. Il nagashi mangan si paga come mangan tsumo, senza honba, e i bastoncini restano sul tavolo.
- **Oracolo in CI**: `tool/oracle/gen.dart` genera 100.000 mani casuali (con temi per coprire tutti gli yaku, kan, dora/ura, honba, rinshan, chankan, double riichi) e `tool/oracle/check.py` le confronta con `mahjong` 2.3.0. Risultato attuale: **100.000 su 100.000 concordano** su han, fu e punti totali.
- Il fuzz dei motori controlla anche che i punti totali si conservino.

## Fase 3: note di implementazione
- **Shanten** (`packages/engine/lib/src/shanten.dart`): porting della ricerca di `mahjong` 2.3.0, più chiitoitsu e kokushi. In CI 500.000 mani casuali da 1 a 14 tessere vanno confrontate con la libreria Python (in locale 200.000 su 200.000 concordano). Tempo medio di circa 1,4 µs per mano.
- **`TableView`** (`packages/engine/lib/src/table_view.dart`): ricostruisce il tavolo di un giocatore solo dagli eventi già oscurati per lui. Lo usano i bot, e in fase 5 lo useranno i client di rete, quindi nessuno vede più di quanto vedrebbe al tavolo. Un test verifica che, per 300 mani e per ogni punto di vista, la vista coincida con il motore.
- **Bot** (`packages/ai`), un'unica classe `HeuristicBot` con quattro livelli:
  1. **Principiante**: punta al tenpai ma nel 30% dei casi scarta a caso; chiama quasi tutto; nessuna difesa.
  2. **Intermedio**: scarto efficiente (shanten, poi tessere utili), riichi appena in tenpai, pon solo di yakuhai, con un riichi avversario si chiude se è a due o più passi dal tenpai.
  3. **Avanzato**: velocità e valore della mano (dora, yaku delle mani aperte), pericolo di ogni scarto (genbutsu, suji, kabe, onori visibili), push/fold calcolato sulla minaccia, riichi oppure dama in base al valore atteso, chiamate solo se mantengono uno yaku.
  4. **Esperto**: come l'avanzato, più due cose. Gioca per il piazzamento: il valore di vincere e il costo di perdere punti dipendono da quanto cambiano il rango atteso. Contro un riichi controlla la scelta fra attaccare, ritirarsi e lo scarto prudente giocando la mano fino in fondo in 24 "mondi" campionati, coerenti con ciò che vede. Cambia scelta solo se la differenza supera 1,5 errori standard. È limitato da un budget di tempo e gira in un isolate (`package:jantaku_ai/isolate.dart`, solo su piattaforme native). Dettagli ed esperimenti in [EXPERT_BOT.md](EXPERT_BOT.md).
- **Scala dei livelli in CI** (job `bot-ladder`, `dart test -P ladder`), due bot per livello con posti alternati. Risultati attuali in piazzamento medio (più basso è meglio):
  - intermedio 1,90 contro principiante 3,10;
  - avanzato 2,44 contro intermedio 2,56 su 400 partite, con il 9% di ron subiti contro il 16%.
- **Limiti noti**:
  - l'**esperto batte l'avanzato solo di poco**: +0,030 ± 0,014 in rango medio su 4000 partite a coppie (stesso muro, posti scambiati). Per questo non è nel ladder di CI, che richiederebbe migliaia di partite. Le idee per migliorarlo sono in [EXPERT_BOT.md](EXPERT_BOT.md);
  - i bot non dichiarano mai daiminkan e prendono sempre la vincita, senza ragionare sul piazzamento finale (es. all-last);
  - il pericolo degli scarti è stimato con pesi scelti a mano; un modello stimato sui log delle partite potrà sostituirli.
- `dart run tool/tournament.dart <partite> <livelloA> <livelloB>` (in `packages/ai`) per confrontare due livelli, con statistiche su vittorie, ron subiti, riichi, chiamate e tenpai al pareggio.

## Fase 4: note di implementazione
- **Controller** (`app/lib/game/controller.dart`, Riverpod): il motore resta l'unica fonte di verità. Il giocatore umano siede al posto 0 e vede il tavolo solo tramite il suo `TableView` oscurato, come lo vedrà un client LAN in fase 5. I bot giocano i posti 1–3. Il livello esperto decide in un isolate sulle piattaforme native e direttamente sul web (`bot_runner*.dart`, import condizionale), con un budget di 600 ms.
- **Tavolo** (`app/lib/ui/table.dart`):
  - fiumi a sei tessere per riga, con la tessera del riichi di traverso e le tessere chiamate sbiadite;
  - dora, chiamate aperte (ankan con le tessere coperte agli estremi), punteggi, vento del posto, bastoncino del riichi e indicatore del turno;
  - barra delle azioni con tsumo, ron, riichi, pon, chi, kan e passa;
  - selezione con un primo tocco e scarto con il secondo, così si gioca bene anche su telefono;
  - in riichi la tessera pescata viene scartata da sola.
- **Tasti rapidi**: 1–9, 0, -, =, [ e ] scelgono la tessera; frecce e Invio scartano; T tsumo, R ron o riichi, P pon, C chi, K kan, Spazio passa e va alla mano successiva.
- **Tessere**: facce SVG CC0 di FluffyStuff dentro un corpo disegnato in Flutter (fronte avorio, dorso verde spesso).
- **Fine mano** (`hand_end.dart`):
  - chi vince e da chi, la mano con la tessera vincente evidenziata;
  - ogni yaku con i suoi han, han/fu oppure limite (mangan…yakuman), il dettaglio dei fu e i punti base, gli ura dora;
  - variazioni di punteggio; per il pareggio, chi è tenpai o noten e il nagashi mangan;
  - a fine partita la classifica.
- **Lingue**: `gen-l10n` con italiano e inglese. Yaku e termini restano in romaji, con i kanji attivabili nelle impostazioni (anche per i venti e i limiti).
- **Layout adattivo**: le dimensioni derivano dallo spazio disponibile, con `FittedBox` sui blocchi. È provato a 1280×800 e su telefono in orizzontale (800×380 e 844×390).
- **Test**:
  - i widget test giocano mani intere bot contro bot sul tavolo vero, a entrambe le dimensioni, e falliscono su qualsiasi overflow o eccezione;
  - `flutter test test/tool/shot_test.dart --update-goldens` (tag `shot`, escluso di default) salva in `/tmp` le schermate del tavolo per un controllo a occhio.
- **Limiti noti**:
  - le impostazioni non sono ancora salvate su disco (arrivano con il profilo in fase 9);
  - "riduci movimento" per ora disattiva solo le animazioni del tema, perché il tavolo non ne ha altre;
  - le dimensioni delle tessere non si possono ancora regolare a mano.

## Fase 5: note di implementazione
- **Stanza** (`packages/netplay`, Dart puro): `HostRoom` è l'unica autorità.
  - Tiene il motore, assegna i posti agli umani e ai bot e manda a ciascuno solo gli eventi oscurati per il suo posto (`toJson(viewer:)`), più i comandi legali.
  - Il trasporto è astratto in `Link`: link in memoria per il solo e i test, WebSocket per la LAN.
  - Anche il **solo passa dalla stanza**, quindi solo, host e ospite usano lo stesso tavolo e lo stesso codice.
- **Protocollo** JSON:
  - dal client: `hello` (versione, nome, codice, token, spettatore), `act`, `ready`, `chat`;
  - dall'host: `welcome`, `reject` (protocol/code/full/token), `lobby`, `event`, `legal`, `timer`, `waiting`, `chat`, `gameOver`, `resync`;
  - `SyncHash` (FNV-1a sugli eventi) permette di confrontare lo stato.
- **Regole della stanza**:
  - ritardo casuale di 300–900 ms dopo ogni scarto in LAN (0 in solo), così i tempi non rivelano chi può chiamare;
  - timer per turno con riserva (20 s); allo scadere si passa o si scarta la tessera pescata;
  - chi cade viene sostituito da un bot e rientra con il suo token, ricevendo un `resync`;
  - spettatori senza limite, che vedono solo le informazioni pubbliche;
  - a fine mano si va avanti quando tutti gli umani connessi hanno premuto "Mano successiva".
- **Host nativo** (`app/lib/net/host_server_io.dart`): `HttpServer` di `dart:io` sulla porta **47210** (in caso di conflitto una porta libera).
  - `/ws` è il WebSocket.
  - Ogni altro percorso serve il **client web** preso da `assets/web/web.zip` (`tool/bundle_web.sh`, eseguito nella release prima delle build native), con `Cache-Control: no-cache`.
  - Annuncio mDNS con bonsoir (`_jantaku._tcp`).
  - Nella lobby mostra QR (`http://IP:47210/#join` oppure `#code=XXXX`), indirizzi, posti e spettatori.
- **Client web**: aperto dall'host (porta 47210 oppure `#join`/`#code=`), va subito alla schermata "Entra" con l'indirizzo già compilato.
  - Nome e token del posto restano in `shared_preferences`: dopo un reload la pagina si risiede da sola.
  - Se il token non vale più (nuova stanza) entra da capo.
- **Riprendi partita**: in solo e da host, lo stato della stanza (`HostRoom.save()`, cioè config, seed e comandi) viene salvato a ogni cambiamento e cancellato a fine partita.
  - Dal menu "Riprendi partita" lo ricostruisce rigiocando i comandi.
  - Da host riapre la stanza: gli ospiti rientrano con il loro token.
- **Permessi**:
  - macOS: entitlement server e client;
  - Android: INTERNET, Wi-Fi, multicast, cleartext;
  - iOS/macOS: `NSLocalNetworkUsageDescription` e `NSBonjourServices`.
- **Test**:
  - `packages/netplay/test/room_test.dart`: partita intera, oscuramento e spettatori, codice e stanza piena, caduta e rientro, token errato, timer, salvataggio e ripresa;
  - `app/test/lan_test.dart`: due client su WebSocket veri in loopback;
  - widget test della ripresa;
  - `packages/netplay/tool/serve.dart [web.zip] [codice|-] [secondi]` è un host senza interfaccia per le prove a mano: con questo il client web è stato provato nel browser (entrata, mano intera, fine mano, reload con rientro, timer con riserva e scarto automatico).
- **Limiti noti**:
  - il web non può fare da host né trovare stanze con mDNS: si entra con QR o indirizzo;
  - su Linux mDNS richiede Avahi;
  - mDNS e host nativo non sono ancora provati su dispositivi reali (Android e Mac fisici);
  - la chat c'è nel protocollo ma non ha interfaccia (giocando nella stessa stanza non serve);
  - il salvataggio sta in `shared_preferences` finché non arriva SQLite in fase 9.

## Fase 6: note di implementazione
- **Chi può subentrare**:
  - ogni app nativa, nel `hello`, dice dove sarebbe raggiungibile come host (`reach`: indirizzi LAN e porta 47210);
  - l'host sceglie come **successori** i primi due giocatori connessi che possono ospitare, nell'ordine dei posti;
  - la lista va a tutti nel messaggio `lobby` e si aggiorna quando qualcuno entra o cade.
- **Segreti**: solo i successori ricevono `state`, cioè la stanza intera (`HostRoom.save()`: config, seed, posti con i token, comandi).
  - Viene mandata al cambio dei successori e poi al massimo ogni 250 ms dopo ogni comando.
  - Gli altri client continuano a vedere solo il proprio posto.
- **Heartbeat**: l'host manda `beat` ogni 2 s.
  - Un client che non sente l'host per 7 s lo considera caduto, anche se il socket non si è chiuso (Wi-Fi sparito).
  - Chiudere l'app chiude il socket, quindi in quel caso si accorge subito.
- **Subentro a catena** (`failover()` in `packages/netplay`): chi perde l'host scorre i successori in ordine.
  - Se il primo successore è questo dispositivo, riapre la stanza dalla sua copia (`HostRoom.restore` più il server WebSocket e mDNS) e ci rientra.
  - Altrimenti prova a connettersi a ogni suo indirizzo per 6 s, poi passa al successore seguente. Così, se è caduto anche il primo, il secondo si accorge che nessuno risponde e subentra lui.
  - Si rientra con lo stesso token, quindi al proprio posto.
- **Grazia**: il nuovo host lascia 12 s agli umani assenti per riconnettersi prima di far giocare i bot al loro posto. Il posto del vecchio host passa a un bot.
- **UI**: durante il subentro il tavolo mostra "Host caduto: la stanza passa a un altro dispositivo…". Chi diventa host mostra il tavolo come prima; ora è lui a servire il client web.
- **Test**:
  - in `room_test.dart`, su una LAN finta con link in memoria: il primo successore subentra a metà mano e la partita arriva in fondo con gli stessi punteggi per tutti; il secondo subentra se è caduto anche il primo; `state` arriva solo ai successori;
  - `app/test/migration_test.dart`: due `GameController` veri su WebSocket reali; l'host esce a metà mano, l'ospite riapre la stanza sulla porta 47210 e il gioco continua.
- **Limiti noti**:
  - un **browser non può subentrare**: se al tavolo restano solo client web, la partita finisce con l'host;
  - un client web dopo il subentro gioca con il nuovo host, ma se ricarica la pagina torna all'indirizzo del vecchio: deve aprire il QR o l'indirizzo del nuovo host;
  - se la porta 47210 è occupata sul successore, il server ne usa un'altra ma l'annuncio dice ancora 47210: gli altri lo trovano solo via mDNS;
  - i comandi decisi ma non ancora arrivati al successore (al massimo 250 ms) vanno persi e quella mossa si rigioca.

## Fase 7: note di implementazione
- **Tutor** (`packages/ai/lib/src/tutor.dart`, Dart puro): legge solo il `TableView` del giocatore, quindi è leale anche in LAN.
  - `advise(view, legal)` restituisce la mossa consigliata, i motivi (`Hint`: efficienza, tessera isolata, tenpai, furiten, mano senza yaku, riichi o dama, attacco o difesa, genbutsu, suji, chiamata di yakuhai o per velocità, perché passare, kan) e, nel proprio turno, la tabella degli scarti con shanten, tessere utili e rischio di ron.
  - Consiglia come il bot **avanzato**: è deterministico e le sue regole si possono spiegare a parole. I mondi campionati dell'esperto no.
  - `judge(advice, mossa)` valuta la mossa fatta: ottima, buona, imprecisione o errore. Conta lo shanten, poi le tessere utili (85% e 60% del meglio), poi in difesa il rischio. Chiamate e passaggi diversi dal consiglio sono al massimo imprecisioni.
  - Il motore resta separato: i testi stanno nell'app (`app/lib/ui/tutor.dart`, it/en).
- **Modalità degli aiuti** (impostazione, più il pulsante "Partita guidata" del menu):
  - *Allenatore*: stato della mano, giudizio su ogni mossa, consiglio a richiesta;
  - *Guidata*: consiglio sempre visibile, tessera o pulsante consigliato bordati di arancio.
- **Dove compare**: sugli schermi larghi almeno 1000 px in un pannello a destra; su telefono in una riga sopra la barra delle azioni, che con un tocco apre il pannello completo. A fine mano c'è il riepilogo delle valutazioni con gli errori.
- **LAN**: il client manda `assist` all'host, che lo mette nel `lobby`. Chi gioca con gli aiuti ha un'icona sul proprio badge, visibile a tutti. Gli aiuti si calcolano sul dispositivo del giocatore.
- **Test**: casi del tutor su mani costruite, il tutor che coincide con il bot avanzato per ogni mossa di una partita intera, una mano guidata sul tavolo vero a 1280×800 e 800×380, l'annuncio degli aiuti in LAN.
- **Limiti noti**:
  - il rischio mostrato è la stima a tabella dei bot (suji, kabe, genbutsu), non una probabilità misurata;
  - il giudizio confronta solo con la scelta del bot avanzato: una mossa da esperto diversa può risultare "imprecisione";
  - niente analisi a posteriori della partita intera: arriva con i replay in fase 9.

## Fase 8: note di implementazione
- **Puzzle** (`packages/ai/lib/src/puzzle.dart`, Dart puro): generati da un seme, quindi infiniti e riproducibili. Quattro tipi, ciascuno in tre livelli:
  - *trova le attese*: mano in tenpai, si selezionano tutte le tessere vincenti. Il livello sale con meno semi e più attese (difficile = un solo seme, tre attese o più);
  - *scarto migliore*: 14 tessere a 1–2 shanten. La risposta ha lo shanten più basso e più tessere utili; il livello dipende dallo scarto fra la migliore e la seconda;
  - *quanto vale*: mano chiusa vinta di ron, quattro pagamenti fra cui scegliere. Il riichi entra dal medio e il mazziere nel difficile; le alternative sbagliate sono valori plausibili con ±1 han, ±10 fu o il pagamento dell'altro tipo di posto. Il punteggio viene dal motore validato in fase 2;
  - *tessera sicura*: fiume di chi è in riichi e propria mano, si cerca il genbutsu (nel difficile ce n'è uno solo).
- **Accademia** (`app/lib/content/academy.dart`): 10 lezioni in italiano e inglese con esempi di tessere (tessere, mano vincente, turni e chiamate, attese, yaku, efficienza, riichi e furiten, punteggio, difesa, la partita). Quattro lezioni finiscono con tre puzzle da risolvere.
- **Glossario** (`app/lib/content/glossary.dart`): circa 90 voci con romaji, kanji, spiegazione e quando serve un esempio di tessere. Ci sono tutti gli yaku del motore con gli han da chiusa e da aperta, e un test controlla che non ne manchi nessuno. Si può cercare per nome, kanji o testo.
- **Campagna** (`app/lib/content/campaign.dart`): 10 gradi da 10 kyū a Yondan. Ogni grado è una partita da solo con un livello di bot, una durata e un piazzamento minimo; superarlo sblocca il successivo. Il grado raggiunto compare nel menu e una partita di campagna salvata riprende come tale.
- **Progressi** (`app/lib/profile.dart`): lezioni fatte, puzzle risolti e tentati per tipo e livello, miglior piazzamento per grado. È un JSON in `shared_preferences`, che passa a SQLite in fase 9.
- I testi lunghi stanno in Dart come coppie it/en; gli ARB tengono solo le stringhe brevi dell'interfaccia.
- **Test**: ogni tipo e livello di puzzle su 40 semi (valido, riproducibile, risposta coerente con shanten, attese e punteggio), tutti gli esempi di tessere leggibili, tutte le lezioni lette fino in fondo, un puzzle risolto che finisce nel profilo, la ricerca nel glossario, una partita di campagna completa che registra il piazzamento.
- **Limiti noti**:
  - i puzzle di punteggio usano solo mani chiuse vinte di ron, senza tsumo, honba e mani aperte;
  - i puzzle di difesa insegnano solo il genbutsu; suji e kabe sono spiegati nell'Accademia ma non hanno ancora esercizi propri;
  - i progressi non si esportano finché non arriva la fase 9.

## Fase 9: note di implementazione
- **Database** (`app/lib/data/db.dart`, drift): tre tabelle.
  - `games`: una riga per partita giocata da questo dispositivo (spettatori esclusi). Contiene modalità, durata, livello dei bot, grado della campagna, il posto e i nomi, i punteggi finali e il piazzamento. L'`uid` è casuale, quindi la stessa partita arrivata da un altro dispositivo non si conta due volte. `owner` è l'id del giocatore, così le statistiche restano per persona anche dopo un sync con il telefono di qualcun altro.
  - `hands`: una riga per mano finita, con risultato visto dal proprio posto (tsumo, ron, ron concesso, vince un altro, pareggio), punti, riichi/mano aperta/tenpai, han, fu e yaku. Ci sono anche il log degli eventi per il replay e le decisioni del giocatore (eventi visti, mosse legali, mossa scelta). La chiave della mano è vento·mazziere·honba, quindi resta la stessa dopo una ripresa o una host migration.
  - `kv`: documenti JSON per i progressi (Accademia, Puzzle, Campagna) e le impostazioni.
- **Dove sta**: un file SQLite sulle app native; sul web IndexedDB/OPFS tramite `sqlite3.wasm` e `drift_worker.js`, presi dalla release `drift-2.36.0` e messi in `app/web/`. Al primo avvio i progressi della fase 8 passano da `shared_preferences` al database. Le impostazioni ora sono salvate anche loro, per dispositivo.
- **Registrazione** (`app/lib/data/record.dart`): il controller scrive la partita appena ha il posto e la aggiorna alla fine. Ogni mano si scrive una volta sola, quando finisce. In solo e da host il log è completo (tutte le mani, il seme), da ospite è quello che il giocatore ha visto. L'uid della partita viaggia nel salvataggio, quindi "Riprendi partita" continua la stessa voce. Un ospite che diventa host per migrazione resta sulla stessa voce.
- **Statistiche**: piazzamento medio e distribuzione, mani vinte, tsumo, ron concessi, riichi, mani aperte, tenpai a muro finito, vincita e perdita media, voti del tutor accumulati, gli yaku usati più spesso. Si filtrano per modalità e per giocatore.
- **Storico e replay**: la lista delle partite (si possono eliminare), le mani di ogni partita, e il replay passo per passo con cursore, frecce della tastiera e salto da una decisione all'altra.
  - A ogni decisione registrata il tutor rivede la mossa dal punto di vista di quel momento, anche se in partita gli aiuti erano spenti.
  - Con il log completo si possono scoprire tutte le mani.
- **Export/import**: un file JSON con formato e versione, che contiene tutto.
  - L'import unisce: una partita già presente non si duplica, una partita finita sostituisce la sua copia non finita.
  - Si sceglie se i dati sono "miei" o "di un'altra persona". Se sono miei, le partite diventano dell'utente, i progressi si uniscono (lezioni in unione, contatori dei puzzle al massimo, grado migliore per tappa) e arrivano le impostazioni. Se sono di un'altra persona, entrano solo le sue partite, con il suo nome.
  - Si salva e si apre con `file_picker` (sul web diventa un download). Su macOS serve l'entitlement `files.user-selected.read-write`.
- **Sync in LAN** (`app/lib/data/sync.dart`, `app/lib/net/sync_server*.dart`):
  - Un dispositivo nativo aspetta sulla porta 47211, si annuncia via mDNS come `_jantaku-sync._tcp` e mostra un codice di 6 cifre. L'altro lo trova in lista o tramite indirizzo e scrive il codice.
  - I due si mandano tutto e ciascuno importa con le stesse regole dell'import.
  - Il browser può solo collegarsi.
  - Con un codice sbagliato non passa nulla.
- **Test**: una partita solo registrata mano per mano con il tutor che la rivede; export e import due volte senza duplicati, con unione dei progressi; dati di un'altra persona tenuti separati; sync su collegamento in memoria e su WebSocket vero; codice sbagliato; migrazione dei vecchi progressi; impostazioni con valori sconosciuti; le schermate (statistiche, storico, replay, backup); la host migration che lascia una sola voce nello storico del telefono.
- **Limiti noti**:
  - il sync è manuale (un dispositivo aspetta, l'altro si collega): non parte da solo durante una partita in LAN;
  - il replay mostra le mani in lista, non sul tavolo grafico della partita;
  - lo schema è alla versione 1: le migrazioni drift arriveranno con il primo cambio.

## Fase 10: note di implementazione
- **Motore audio** (`app/lib/audio.dart`): `flutter_soloud`, avviato al primo suono. I browser concedono l'audio solo dopo un gesto, e ogni suono qui ne segue uno. Se non c'è un dispositivo audio (CI, alcune VM) il gioco resta muto senza errori. I test usano `SilentAudio`, che registra cosa avrebbe suonato.
- **Suoni dagli eventi**: `cues(eventi, posto)` traduce i nuovi eventi del tavolo in effetti e voci. Si sente la propria pescata, ogni scarto, chiamata, riichi, vittoria e pareggio. Una vista ricostruita a metà mano (ripresa, riconnessione) non risuona tutto il log. Funziona allo stesso modo in solo, in LAN e da spettatore, perché passa da `RoomClient`.
- **Tempo quasi scaduto**: negli ultimi 5 secondi del proprio turno (base più riserva) suona un tic al secondo, smette appena si gioca. Si sente solo chi è di turno e segue il volume degli effetti. C'è solo quando la stanza ha il timer (LAN).
- **Voci**: riichi, pon, chi, kan, ron e tsumo, una voce per posto: 玄野武宏, 青山龍星, 白上虎太郎, 四国めたん. Le genera `tools/audio/voices.py` da un motore VOICEVOX locale in Docker. Si possono spegnere.
- **Effetti e musica**: `tools/audio/synth.py` li sintetizza da zero, senza campioni né dipendenze, e li rilascia in CC0. Ci sono il clack delle tessere (pescata, scarto, chiamata), una campana per riichi, vittoria e pareggio, e un loop di 64 secondi in scala miyako-bushi (koto su bordone). La musica suona solo al tavolo, con dissolvenza in entrata e in uscita.
- **Impostazioni**: volume degli effetti, volume della musica, voci sì/no, vibrazione al proprio turno (solo app native) e **dimensione delle tessere** (80–140%), che chiude un limite della fase 4. Tutto è salvato nel database.
- **Rifinitura**:
  - icona dell'app (un 中 sul panno verde), generata da `app/tool/icon_test.dart` con lo stesso `TileView` del gioco e ridimensionata con `sips` per ogni piattaforma (`flutter_launcher_icons` è incompatibile con le dipendenze di drift);
  - nome "Jantaku Mahjong" nelle finestre di Windows e Linux e nel manifest web;
  - schermata "Informazioni e crediti";
  - versione 1.0.0, che un test tiene uguale a `pubspec.yaml`.
- **Limiti noti**:
  - le voci sono in giapponese e le stesse per ogni lingua dell'interfaccia;
  - non è provato su dispositivi reali (iPhone, Android, Windows, Linux): nel browser di Orca il contesto audio parte e il tavolo funziona, ma il suono non si può ascoltare da qui.
