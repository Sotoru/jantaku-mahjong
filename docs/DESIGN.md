# Jantaku Mahjong — design system

Il codice dei token è in `app/lib/ui/theme.dart`. Questo documento spiega quando usare ciascuno. Le schermate prendono colori, raggi e spaziature solo da lì: `app/test/design_tokens_test.dart` fallisce se in `lib/ui/` compare un `Color(0x…)` o un `Colors.…` fuori da `theme.dart` (`Colors.transparent` è ammesso).

## Idea

Un tavolo da mahjong: feltro verde scuro, tessere d'avorio, dettagli in oro. Lo sfondo resta scuro e calmo; il colore acceso serve solo a dire qualcosa: di chi è il turno, cosa suggerisce il tutor, se una mossa è buona.

## Colori

### Feltro

| Token | Valore | Uso |
|---|---|---|
| `feltGlow` | `#2C6A40` | Centro della sfumatura dei menu |
| `felt` | `#1F4D2E` | Colore seme del tema Material |
| `feltEdge` | `#14532D` | Tavolo di gioco, bordi delle pagine, barre di Safari |
| `feltDeep` | `#0F3D21` | Fogli e dialoghi (bottom sheet, alert) |
| `feltDark` | `#12301C` | Testo e icone sull'oro, transizioni tra pagine |

`feltEdge` è ripetuto in `app/web/index.html` (`theme-color` e sfondo della pagina): se cambia, va cambiato in tutti e due i file.

I menu stanno su `feltGradient`, una sfumatura radiale da `feltGlow` a `feltEdge` che arriva al colore pieno prima dei bordi. Il tavolo è `feltEdge` pieno, senza sfumatura.

### Oro

`gold` `#E8C468` è il colore primario. Si usa per:

- l'azione principale di una schermata (la card "Gioca contro i bot", i pulsanti pieni);
- titoli delle barre, icone delle card e delle liste;
- il turno in corso nella barra del tavolo.

Sopra l'oro testo e icone sono sempre `feltDark`.

### Testo

| Token | Uso |
|---|---|
| `text` | Testo normale sul feltro |
| `textMuted` | Sottotitoli, descrizioni, icone secondarie |
| `textFaint` | Note e testo disabilitato |

### Livelli

Sopra il feltro non si usano colori pieni ma livelli trasparenti, così la sfumatura resta visibile.

| Token | Uso |
|---|---|
| `surface` | Card e riquadri dei menu |
| `well` | Riquadri sul tavolo (dora, badge della barra, pannelli dei giocatori) |
| `wellStrong` | Lo stesso, quando è attivo o va evidenziato |
| `scrim` | Velo dietro i pannelli sovrapposti (fine mano) |
| `outline` | Bordi leggeri, elementi non attivi |
| `track` | Binari e passi non raggiunti (barra delle lezioni) |

### Segnali di gioco

| Token | Significato |
|---|---|
| `focus` | Di chi è il turno, la mossa suggerita, la tessera selezionata, l'ultimo scarto |
| `score` | Punteggi; anche il tono del suggerimento in modalità guidata |
| `assist` | Un giocatore usa il tutor |
| `dealer` | Il vento del mazziere, il punto rosso del bastoncino riichi |

Un segnale ha un solo colore in tutta l'app: un bordo `focus` vuol dire sempre "guarda qui".

### Esiti

| Token | Uso |
|---|---|
| `good` | Risposta giusta, mossa migliore, punti guadagnati |
| `fair` | Mossa buona ma non la migliore |
| `warn` | Imprecisione |
| `bad` | Errore, risposta sbagliata, punti persi, ultimi secondi del timer |

Sono toni chiari pensati per il feltro scuro. Non vanno usati come sfondo pieno sotto testo bianco; per uno sfondo leggero si usa il token con trasparenza (per esempio `good.withValues(alpha: 0.15)`).

### Tessere

`ivory` per la faccia, `ivoryEdge` per il bordo, `tileBack` per il dorso visibile sotto, `tileFaceDown` per le tessere coperte, `shadow` per l'ombra. Le tessere si disegnano solo con `TileView`.

`qrPaper` è il bianco puro sotto il codice QR: i lettori hanno bisogno di contrasto pieno.

## Spaziature

Griglia da 4 px, in `Space`:

| Token | px | Uso tipico |
|---|---|---|
| `joint` | 1 | Tra le tessere di una stessa mano o chiamata |
| `xxs` | 2 | Tra righe molto strette |
| `xs` | 4 | Dentro i badge, tra tessere e testo |
| `sm` | 8 | Tra elementi di una riga, margini sul tavolo |
| `md` | 12 | Tra card |
| `lg` | 16 | Dentro le card |
| `xl` | 20 | Margini laterali delle pagine di menu |
| `xxl` | 32 | Tra blocchi di una pagina |

Altre misure fisse:

- `Widths.page` (560) — larghezza massima delle pagine di menu e dei form;
- `Widths.wide` (720) — larghezza massima di pannelli larghi, come il riepilogo di fine mano;
- `Sizes.touch` (48) — altezza minima di un pulsante principale a tutta larghezza.

Sul tavolo le misure delle tessere e degli scarti dipendono dallo schermo (sono multipli della larghezza della tessera), non da questi token.

## Raggi

| Token | px | Uso |
|---|---|---|
| `xs` | 2 | Bastoncini, piccoli segni |
| `sm` | 6 | Evidenziazioni attorno a tessere e risposte |
| `md` | 12 | Card, pannelli, dialoghi |
| `pill` | 20 | Pulsanti, chip, badge |

## Testo

Si usa la scala tipografica del tema (`Theme.of(context).textTheme`), non `fontSize` fissi:

- `displayMedium` — solo il titolo "JANTAKU" in home;
- `titleLarge` — titolo della card principale, esito di un puzzle;
- `titleMedium` — titoli delle card e delle scelte;
- `labelLarge` — barra del tavolo, badge;
- `bodyMedium` / `bodySmall` — descrizioni e sottotitoli.

Fanno eccezione le scritte dentro le tessere e la dora, che crescono con la tessera.

## Componenti

- **Pulsanti**: tutti a pillola. `FilledButton` per l'azione principale (oro), `OutlinedButton` per le alternative (bordo `textMuted`), `TextButton` per azioni minori nei dialoghi. Sul tavolo il pulsante suggerito dal tutor ha un bordo `focus` da 3 px.
- **Card**: `Card` del tema, raggio `md`, colore `surface`, bordo `outline`, senza ombra. Nei menu una card è un'azione; la card principale è in oro. Sopra il tavolo (fine mano) la card è opaca, `feltDeep`.
- **SectionCard**: un gruppo di impostazioni o di campi con un titolo in oro (`titleMedium`). Si usa per le impostazioni, i form LAN e l'elenco dei puzzle; con `padded: true` i figli sono campi o testo e hanno margini propri, altrimenti sono `ListTile`.
- **Chip e badge**: raggio `pill`, sfondo `well` o `wellStrong`. Mostrano un glifo e un numero; il testo completo va nel tooltip e nella semantica.
- **Pannelli sul tavolo**: raggio `md`, sfondo `well`, bordo `outline`; quando il giocatore è di turno sfondo `wellStrong` e bordo `focus`.
- **Fogli e dialoghi**: `feltDeep`, raggio `md`. I dialoghi hanno il titolo in oro, il testo in `textMuted`, un bordo `outline` e lo sfondo dietro in `scrim`; i fogli hanno la maniglia in `track`.
- **Campi di testo**: pieni in `well`, raggio `md`, bordo `outline`, oro da 2 px quando hanno il focus.
- **Menu a tendina**: senza sottolineatura, raggio `md`, elenco su `feltDeep`.
- **Schede, snackbar e tooltip**: schede in oro su `textMuted`; snackbar fluttuanti su `feltDeep`; tooltip su `feltDark` con raggio `sm`.

## Come aggiungere qualcosa

1. Se serve un colore nuovo, dargli un nome in `Palette` che dica a cosa serve (`dealer`, non `red2`) e aggiungerlo a questo documento.
2. Se un componente si ripete in più schermate, va nel tema (`jantakuTheme()`) invece che negli stili locali.
3. `test/design_tokens_test.dart` fallisce se in `lib/ui` compaiono colori, spaziature, raggi, larghezze o dimensioni del testo scritti a mano: vanno usati i token.
4. Prima di un nuovo stile locale, controllare se un token esistente dice già la stessa cosa.
