# Bot livello 4 (esperto): stato e considerazioni

Note per chi riprende il lavoro: obiettivo, come si misura, cosa è stato
provato, cosa resta da provare. L'obiettivo è che l'esperto batta l'avanzato
(livello 3) in modo misurabile. **Raggiunto, ma di poco**:
la configurazione attuale (`BotParams.expert`: `placement`, `pf=24`, `z=1,5`,
senza playout) batte l'avanzato di +0,030 ± 0,014 in rango medio su 4000
partite, circa 2σ. C'è ampio margine per migliorare.

## Come si misura

- `packages/ai/tool/ab.dart`: avanzato (A) contro esperto (B), con i
  parametri dell'esperto passati come flag.
  - Uso: `dart compile exe tool/ab.dart -o /tmp/ab`, poi
    `/tmp/ab <partite> <playouts> <waitSamples> [flag,separati,da,virgola] [seed]`.
  - Flag: `placement`, `lookahead`, `riichi`, `callShanten=`, `callDora=`,
    `minLive=`, `worlds=`, `cand=`, `margin=`, `pf=`, `z=` (in decimi: `z=20` = 2,0).
- Le partite sono **a coppie**: stesso muro, posti scambiati. Il risultato è
  `rank diff` = rango medio dell'avanzato − rango medio dell'esperto
  (positivo = l'esperto è meglio), con l'errore standard calcolato sulle coppie.
- Gira su tutti i core in isolate paralleli. Sui 12 core del Mac:
  - circa 2 s a partita con le simulazioni attive (`pf=24`);
  - molto meno senza.
- `tool/tune.dart`: ricerca per coordinate sui `BotParams` (euristica pura, senza playout).
- Regola pratica: un risultato vale solo se supera **2 errori standard** ed è
  confermato con un **seme diverso**. Più volte un +0,1 su 800 partite è
  sparito su 1600.

## Risultati

| Variante | Partite | rank diff |
|---|---|---|
| Esperto originale (playout con "hazard") | 2000 | −0,133 ± 0,027 |
| Playout con numeri casuali comuni + soglia 2σ | 1000 | +0,005 ± 0,032 |
| ukeire a due passi (`followWeight`) | 1000 | +0,021 ± 0,023 |
| Tuner sui pesi | 1200/valutazione | rumore (nessun parametro accettato in modo credibile) |
| Avversari simulati nei playout | 1000 | −0,005 |
| `waitSamples=600` (attese campionate nel modello di pericolo) | 1000 | +0,001 |
| `placement` (valore in base alla classifica) | 8000 | **+0,022 ± 0,009** (≈2,4σ) |
| `lookahead` (valore del tenpai raggiunto) | 2000 | −0,095 |
| `riichi` (regola riichi/dama) | — | ≈0 |
| `worlds` (rollout in mondi campionati sui primi scarti) | 96 | −0,18 ± 0,13 |
| `pf=24` attacca/ritirati con simulazione, sceglie il massimo | 1600 | +0,018 ± 0,025 (seed 7; seed 1 su 800 dava +0,125, non confermato) |
| `pf=24,z=20` come sopra, ma cambia la scelta euristica solo se meglio di 2σ | 1600 | +0,014 ± 0,013 |
| `placement,pf=24,z=15` | 4000 | **+0,030 ± 0,014** (≈2,1σ) ← configurazione attuale |

Osservazioni:
- Scegliere "il massimo" fra le simulazioni porta l'esperto a subire più ron
  (12% contro 10%): con 24 mondi la stima è rumorosa e il massimo premia il
  rumore. Con il vincolo dei 2σ il tasso di ron torna uguale all'avanzato.
- Le idee "analitiche" (lookahead, regola del riichi, ukeire a due passi,
  pesi) non danno nulla: l'euristica dell'avanzato è già in un massimo locale.
- Il segnale più affidabile finora è `placement`: piccolo ma ripetibile.

## Architettura (packages/ai)

- `bot.dart`: un solo `HeuristicBot`, i livelli accendono funzioni; `BotParams`
  raccoglie pesi e interruttori. `BotParams.expert` è la configurazione di default
  dell'esperto.
- `danger.dart`: pericolo analitico (genbutsu, suji, kabe, onori), opzionalmente
  con attese campionate.
- `world.dart`: `sampleWorld(view, rng)` ricostruisce una partita completa coerente
  con ciò che il giocatore vede (tessere note fissate nelle posizioni del muro, riichi
  con mano tenpai non furiten), rigiocando i comandi. Fallisce ≈0,15% delle volte.
- `rollout.dart`: rollout veloci, `FoldBot`, `evaluateWithBots` (righe per mondo) e
  `pickPaired` (cambia solo se meglio di z errori standard sulla differenza appaiata).
- `placement.dart`: `expectedRank` (approssimazione normale) e `PlacementScale`.
- `monte_carlo.dart`: i vecchi playout ad "hazard" (`playouts`), ancora usati.
- Il motore (`kyoku.dart`) calcola le opzioni di riichi solo se la mano è tenpai:
  questo ha portato una mano intera da 6,4 ms a 1,6 ms.

## Idee non ancora provate

1. **Campionare meglio le mani aperte**: oggi un avversario con chiamate riceve
   tessere casuali, quindi sembra innocuo. Andrebbe campionato vicino al tenpai,
   coerente con le chiamate (yakuhai, tanyao, honitsu dal fiume e dalle chiamate).
   Questo permetterebbe di usare `pf` anche contro le mani aperte.
2. **Più mondi solo dove conta**: 24 mondi sono pochi. Si può usare un
   campionamento sequenziale: se dopo 24 mondi la differenza è vicina a 2σ, se ne
   aggiungono altri fino a 100.
3. **Rollout più fedeli**: nei mondi gli avversari sono bot avanzati; si potrebbe
   provare l'esperto stesso a profondità 1 (costoso).
4. **Decisioni di chiamata** (pon/chi) e **riichi/dama** valutate con i mondi, non
   solo lo scarto contro un riichi.
5. **Ultima mano** (all-last): rifiutare un ron che non cambia la classifica, e
   attaccare o difendere in base alla distanza dal piazzamento. Oggi il bot prende
   sempre la vittoria (`ponytail:` in `decide`).
6. Alternativa più ambiziosa: una piccola rete (il piano dice "niente rete neurale
   per ora") addestrata sui log delle partite fra bot.

## Vincoli da rispettare

- Sull'app l'esperto deve decidere in meno di un secondo. `decideInBackground`
  (isolate) passa un `budget` di 800 ms, e `evaluateWithBots` lo rispetta.
  Sul web gli isolate non ci sono, quindi il budget va tenuto basso.
- Il test `ladder` in CI controlla solo principiante < intermedio < avanzato.
  Aggiungere esperto > avanzato solo quando la differenza è solida, perché in CI
  servirebbero migliaia di partite.
