# Leonida Zombie

**Una mod survival a zombie per GTA VI su PC (port VODKA).**
Fatta da RavnVarg. All'inizio era solo per me, poi l'ho passata a qualche amico e adesso la metto qui per chi vuole provarla.

Leonida è caduta. I pedoni sono diventati zombie, i negozi sono da saccheggiare e la notte è meglio non stare in giro. Non c'è una storia da finire: si sopravvive finché si può. Quando muori, ricominci da capo. L'armadietto del rifugio però resta.

---

## Cosa c'è dentro

**Gli zombie**
- I pedoni diventano zombie. Ognuno ha il suo passo: c'è chi si trascina, chi cammina e chi corre. Poi ci sono i corazzati, che incassano parecchio, e gli urlatori: quando ti vedono chiamano gli altri.
- Ti sentono quando spari o fai rumore. Di notte ti vedono e ti sentono da più lontano.
- Mira alla testa. Chi muore senza un colpo in testa a volte si rialza dopo un po'.
- I versi sono suoni a parte, non l'audio del gioco, e cambiano con la distanza.

**Sopravvivere**
- Fame, sete e stanchezza, con le barre a schermo. La vita non si ricarica da sola.
- Dopo circa un'ora in giro sei a pezzi: il fiato dura meno e devi dormire al rifugio.
- Una borsa a griglia stile Tarkov: prima le tasche, poi lo zaino, poi il borsone. Gli oggetti si girano, si impilano e si buttano.
- Saccheggi negozi, distributori, bar, banche, bagagliai e cadaveri.
- Un banco di lavoro per filtrare l'acqua, cucinare, fare bende, kit medici, munizioni, attrezzi, esche rumorose e benzina.
- **Le munizioni si trovano solo come oggetto nella borsa.** Gli scaffali delle armerie e le ricariche del gioco non valgono: se vuoi sparare, prima devi trovare i colpi.
- Quando mangi o bevi parte l'animazione del gioco, ma fame e sete le conta la mod.
- Ogni tanto compare un mercante sopravvissuto da qualche parte sulla mappa (segnalino blu). Si paga in mazzette.

**Il cane**
- Puoi adottare un cane vero del gioco: quello che vuoi, col colore che ha.
- Ti segue ovunque, anche dentro casa e nel rifugio. Morde gli zombie che ti stanno intorno e quelli che azzanna non si rialzano.
- Ha la sua barra di vita. Si cura con le crocchette, che trovi in giro o compri dal mercante.
- In auto sparisce e quando scendi te lo ritrovi accanto. Se si incastra da qualche parte ti raggiunge da solo.
- Se muore, lo perdi.

**Gli incarichi**
Ogni 30-40 minuti compare un sopravvissuto con una richiesta. Ci parli e scegli con A o B. Può essere:
- **Scambio**: ti dà qualcosa in cambio di qualcos'altro.
- **Portami qualcosa**: gli serve un oggetto e hai un tempo limite.
- **Ripulisci il covo**: c'è un posto pieno di zombie da svuotare, poi torni da lui per la ricompensa.
- **Salva il sopravvissuto**: qualcuno è nei guai e devi arrivare prima che sia tardi.

Se lo ignori, dopo una ventina di minuti se ne va. La ricompensa va nella borsa, e se è piena finisce nell'armadietto del rifugio.

**Il rifugio**
- Lo scegli tu, dentro un posto vero del gioco: casa, negozio, garage.
- È una zona sicura: lì gli zombie non entrano e se un'orda ti segue fin lì si disperde.
- Vari oggetti per arredare, baule fornello e banco da lavoro per vari impieghi. Ci dormi, ma solo se intorno non c'è nessuno.
- Anche il bagagliaio della tua auto può diventare un deposito.

**Gli eventi**
- **Orde**: ogni tanto, mentre sei in giro a piedi, un'orda ti trova. Venti secondi di avviso, poi due minuti e mezzo con fino a 15 zombie addosso. Se resisti, tra i corpi c'è roba buona.
- **Notti più cattive**: più zombie, più corridori, più attenti.
- **Blackout**: a volte, quando è buio, salta la corrente in tutta la città.
- **Meteo cupo**: pioggia, nebbia, temporali e ogni tanto un uragano breve.

**Pulita quando è spenta**
La mod parte spenta. Quando la spegni il gioco torna normale: pedoni, traffico, polizia e meteo. Borsa, rifugio, depositi e cane restano salvati per la volta dopo.

---

## Cosa serve

- GTA VI per PC tramite **VODKA**, versione del gioco **1.0.2.1**
- **VISE 0.5.2** (se non ce l'hai lo mette l'installer)
- Windows 10 o 11 a 64 bit
- Consiglio il controller. Con la tastiera puoi comunque accendere, spegnere e aprire la borsa.

## Installazione

**Il modo facile:** scarica lo zip dalla pagina [Releases](../../releases), estrailo e avvia `Leonida Zombie by RavnVarg.exe`.
1. Chiudi il gioco.
2. Avvia l'exe e scegli **1 - Installa**.
3. Indica la cartella di VODKA, quella con il launcher.
4. Fatto. Se VISE manca lo installa, se c'è già lo lascia com'è.

Con lo stesso exe puoi togliere solo la mod, oppure la mod e VISE insieme.

**A mano**, se VISE ce l'hai già:
1. Copia il contenuto di `mod/scripts/` dentro la cartella `scripts` di VODKA, cioè `leonida_zombie.luau` e la cartella `leonida_zombie` con icone e suoni.
2. Apri `vise.ini` nella cartella di VODKA e sotto `[vise]` metti `max_source_bytes = 524288`. Lo script è più grande del limite di base e senza questa riga VISE non lo carica.
3. Avvia il gioco e accendi la mod da F4 o con `Alt + Z`.

## Comandi

| Cosa | Controller | Tastiera |
|---|---|---|
| Accendi / spegni la mod | dal menu F4 | `Alt + Z` |
| Apri la borsa | `RB` + `D-pad giù` | `Alt + I` |
| Prendi / posa | `A` | `Invio` |
| Ruota l'oggetto | `X` | `R` |
| Usa / mangia / bevi | `Y` | `U` |
| Butta | `View` | `Canc` |
| Chiudi la borsa | `B` | `Backspace` |
| Banco di lavoro | `LB` / `RB` | `Q` / `E` |
| Saccheggia, parla, apri l'armadietto | `Y` vicino | `E` |
| Pannello a schermo | | `Alt + J` |

Il menu è in VISE: **F4 → Extensions & Custom Menus → Leonida Zombie**. L'ho tenuto corto apposta:
- accendi o spegni la mod;
- quanti zombie al massimo;
- quanti pedoni in giro;
- se si riaccende da sola quando riapri il gioco;
- adotta o lascia andare il cane;
- registra la tua auto;
- registra o togli il rifugio;
- ricomincia da zero.

Tutto il resto (orde, notti, blackout, incarichi, mercante, velocità degli zombie) è già acceso e regolato.

### Come si adotta il cane
1. Spegni la mod.
2. Trova un cane in giro, anche uno al guinzaglio di qualcuno.
3. Avvicinati a meno di 6 metri.
4. F4 → Leonida Zombie → **Adotta il cane qui vicino**.
5. Riaccendi la mod: da lì in poi è tuo, con il suo colore.

### Cambiare personaggio
Fallo a mod spenta, poi riaccendila. Borsa, depositi e barre sono gli stessi per Jason e per Lucia. A mod accesa la ruota dei personaggi non ti lascia chiamare l'altro protagonista e il telefono è spento.

## Se qualcosa non va

- **F4 non mostra niente**: VISE funziona solo con il gioco alla 1.0.2.1. Il motivo lo trovi in `vise.log` nella cartella di VODKA.
- **Icone sbagliate o mancanti**: riavvia il gioco. Le immagini restano in memoria finché non lo chiudi.
- **La mod non si carica**: controlla che in `vise.ini` ci sia `max_source_bytes = 524288`.
- **Il cane non arriva**: sali e scendi da un'auto, così riprova subito. Se ancora niente, riavvia il gioco.

## Cosa c'è in questa cartella

```
mod/scripts/leonida_zombie.luau          lo script della mod
mod/scripts/leonida_zombie/atlas_icone.png   le icone degli oggetti
mod/scripts/leonida_zombie/suoni/        i versi degli zombie
```

Se trovi un bug apri una issue e scrivi cosa stavi facendo. Se puoi, allega anche il pezzo di `vise.log` con le righe `leonida_zombie`.

## Note

- È una mod amatoriale, gratis e senza garanzie. Fatti un backup dei salvataggi prima di provarla.
- Funziona solo in single player sul port VODKA. Con GTA Online non c'entra niente e lì non va usata.
- Il codice l'ho scritto con l'aiuto di un'intelligenza artificiale (Claude). Idee, prove in gioco, scelte e tanta pazienza sono mie.

## Crediti

- **VISE** di letilav0 (licenza MIT), il motore di script che rende possibile tutto questo: <https://github.com/letilav0/vise>
- Il team di **VODKA**, per il port.
- Rockstar Games, per Leonida. Questa mod non è affiliata né a Rockstar né a Take-Two.

— RavnVarg
