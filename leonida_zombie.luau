-- Leonida Zombie 3.0: apocalisse zombie per GTA VI (VODKA + VISE Luau), uso personale.
--
-- PARTE SPENTA: il gioco resta normale finche' non la accendi.
--
-- ACCENDERE / SPEGNERE
--   F4 -> Extensions & Custom Menus -> "Leonida Zombie" (accanto a Leonida Patrol), oppure Alt+Z.
--   Spenta = traffico, polizia, meteo, pedoni, testimoni e reputazione tornano come prima.
--
-- MENTRE E' ACCESA
--   * niente traffico, niente polizia (ricercato bloccato a zero), niente animali, niente scenette dei pedoni
--   * tempo sempre brutto: nuvoloso, nebbia, pioggia, temporale (cambia ogni tanto, il sole non torna)
--   * i pedoni a piedi diventano zombie muti e lenti (di notte un po' meno) e ti attaccano: ti devi difendere
--   * difenderti non ti rovina il personaggio: niente testimoni, niente fedina penale, la relazione tra i
--     protagonisti non puo' scendere sotto il valore che aveva quando hai acceso la mod
--   * D-pad del gioco spento (telefono, cambio personaggio, ecc.): resti nella sopravvivenza
--   * FAME e SETE scendono col tempo; a zero perdi energia (salute)
--
-- SACCHEGGIARE (compare la scritta del gioco, premi Y)
--   * zombie a terra ............ "PERQUISISCI"
--   * auto ferme ................ apri il bagagliaio col comando del gioco: dentro c'e' la roba (quasi sempre poca)
--   * negozi, distributori, bar, banche: un punto preciso; il pannello ti dice quando sei vicino e a quanti metri
--   RB + D-pad giu' vicino a una di queste cose la apre direttamente.
--
-- LA BORSA (griglia stile Tetris)          Pad Xbox            Tastiera
--   aprire / chiudere                        RB + D-pad giu'      Alt+I  (chiudi: Backspace)
--   muovere il cursore                       D-pad o stick sx     frecce
--   prendere / posare un oggetto             A                    Invio
--   ruotare l'oggetto in mano                X                    R
--   prendi tutto (dal contenitore)           X senza oggetto      R senza oggetto
--   usare (mangia, bevi, cura, munizioni)    Y                    U
--   buttare                                  View                 Canc
--   passare tra contenitore e borsa          LB / RB              Q / E
--   chiudere (o rimettere a posto l'oggetto) B                    Backspace
--   Le munizioni aggiungono colpi all'arma che hai selezionato.
--   La borsa parte piccola (tasche 4x3): trova uno ZAINO (6x4) o un BORSONE DELLA RAPINA (8x5, le banche...).
--
-- Native: solo firme verificate sulla 1.0.2.1 (Leonida Patrol, kit VISE) o con argomenti controllati sul
-- database rage.tools (ragetools/vi-natives). Quelle meno sicure stanno in gruppi che si spengono da soli al
-- primo errore. Log: prefisso "leonida_zombie:".

local Prompt = require("prompt_helpers")
local MenuBridge = require("menu_bridge")
local UI = require("ui_kit")
local Draw = UI.draw

---------------------------------------------------------------------------------------------------
-- Impostazioni
---------------------------------------------------------------------------------------------------
local C = {
    MAX_ZOMBIES = 12,
    PED_DENSITY = 0.25,
    SCAN_RADIUS = 70.0,
    EXTRA_DELETE_DIST = 30.0,
    ZOMBIE_SPEED = 0.55,
    NIGHT_BONUS = 0.15,
    ZOMBIE_MELEE = 1.4,          -- colpi degli zombie un po' piu' forti
    CAR_DELETE_DIST = 35.0,      -- auto con autista piu' lontane di cosi' vengono tolte

    HUNGER_MINUTES = 40.0,
    THIRST_MINUTES = 28.0,
    STARVE_DAMAGE = 0.02,

    SPOT_RANGE = 3.5,            -- metri dal punto di saccheggio di un negozio
    SPOT_HINT = 40.0,            -- da qui il pannello dice "provviste a N m"
    SHOP_COOLDOWN = 600.0,
    BODY_RANGE = 2.2,
    TRUNK_RANGE = 2.6,
    TRUNK_BACK = 2.5,
    TRUNK_DOOR = 5,              -- indice del bagagliaio (come GTA V)
    BODY_FORGET_S = 300.0,
    AMMO_ADD = 18,               -- colpi per scatola
    HIT_DIST = 1.9,              -- se il combattimento del gioco non parte: colpo dello zombie a questa distanza
    HIT_EVERY = 1.8,             -- secondi tra un colpo e l'altro dello stesso zombie
    HIT_DAMAGE = 0.06,           -- frazione della vita per colpo
    HIT_HOLD = 0.5,              -- secondi che lo zombie deve restarti addosso prima del primo colpo
    CHASE_EVERY = 1.5,           -- secondi tra un ordine "vai dal giocatore" e il successivo
    GRACE_RADIUS = 20.0,         -- all'accensione i pedoni piu' vicini di cosi' spariscono: gli zombie arrivano da lontano

    -- tipi di zombie (probabilita' per ogni nuovo zombie)
    RUNNER_CHANCE = 0.12,        -- veloce: corre davvero
    ARMORED_CHANCE = 0.08,       -- corazzato: regge molti piu' colpi
    SCREAMER_CHANCE = 0.06,      -- urlatore: quando ti vede richiama gli altri
    ARMORED_HP = 2.5,            -- vita del corazzato rispetto a un pedone normale
    SCREAM_RADIUS = 70.0,

    -- rumore: gli zombie vagano finche' non ti vedono o non ti sentono
    SIGHT = 20.0,                -- ti vedono entro questa distanza (di notte un po' di piu': sono piu' svegli)
    SIGHT_NIGHT = 30.0,
    HEAR_ALWAYS = 6.0,           -- cosi' vicino ti sentono comunque
    SHOT_NOISE = 90.0,           -- sparo normale
    SHOT_NOISE_SILENCED = 15.0,  -- sparo col silenziatore
    CAR_NOISE = 30.0,            -- auto in movimento
    HORN_NOISE = 70.0,           -- clacson
    LOUD_SECONDS = 45.0,         -- dopo uno sparo forte, per un po' ne arrivano altri (gia' svegli)
    LOUD_EXTRA = 4,

    -- rifugio
    SAFE_RADIUS = 40.0,          -- nessuno zombie entro questi metri dal rifugio
    SAFE_INNER = 20.0,           -- qui dentro riposi: un po' di vita torna, fame e sete calano piano
    SAFE_HEAL = 0.02,            -- frazione di vita ogni 3 s mentre riposi
    LOCKER_RANGE = 2.5,

    -- benzina (sistema del gioco): le auto abbandonate sono quasi a secco
    FUEL_MIN = 0.04,
    FUEL_MAX = 0.30,
    CAN_FUEL = 0.40,             -- una tanica: +40% di serbatoio
    CAN_RANGE = 4.5,

    -- versi degli zombie (file WAV in scripts\leonida_zombie\suoni, preparati a volume basso)
    SOUNDS = true,
    MOANS = 9,                   -- verso_1..9 (_vicino, _medio, _lontano)
    MOAN_MIN = 4.0, MOAN_MAX = 9.0,
    SOUND_RANGE = 45.0,

    HURRICANES = true,           -- uragani nel ciclo del meteo (rari e corti)
    LURE_SECONDS = 30.0,         -- esca rumorosa
    LURE_RADIUS = 70.0,

    -- animazioni quando mangi e bevi: scenari del gioco (solo l'animazione; fame e sete le cura la mod)
    EAT_ANIM = true,
    ANIM_MS = 6000,              -- quanto dura l'animazione
    ANIM_SAFE = 10.0,            -- con uno zombie che ti ha visto piu' vicino di cosi' si mangia senza animazione
    ANIM_BREAK = 4.0,            -- se uno zombie arriva piu' vicino di cosi' l'animazione si interrompe

    -- notte piu' cattiva: piu' zombie, piu' corridori, ti vedono e ti sentono da piu' lontano
    NIGHT_HARD = true,
    NIGHT_EXTRA = 0.5,           -- +50% di zombie massimi
    NIGHT_RUNNERS = 2.5,         -- corridori x2.5
    NIGHT_HEAR = 1.3,            -- rumori sentiti da x1.3 piu' lontano
    NIGHT_DENSITY = 1.5,         -- pedoni x1.5

    -- orde: ogni tanto un gruppo grosso converge su di te
    HORDES = true,
    HORDE_EVERY_MIN = 25.0, HORDE_EVERY_MAX = 45.0,  -- minuti di gioco tra un'orda e l'altra
    HORDE_WARN = 20.0,           -- secondi di avviso
    HORDE_SECONDS = 150.0,       -- quanto dura
    HORDE_MAX = 15,              -- durante l'orda fino a 15 zombie (di piu' se nelle impostazioni ne hai messi di piu')
    HORDE_MOAN_MIN = 1.2, HORDE_MOAN_MAX = 3.0,  -- versi fitti durante l'orda
    HORDE_DENSITY = 2.5,
    HORDE_CALL = 160.0,          -- ogni 5 s richiama tutti gli zombie entro questi metri

    -- morti che si rialzano: se non li colpisci alla testa (la testa si riconosce dall'osso colpito)
    RISE = true,
    RISE_CHANCE = 0.35,
    RISE_MIN = 15.0, RISE_MAX = 40.0,  -- secondi dopo la morte
    RISE_RANGE = 70.0,           -- si rialzano solo se sei entro questi metri
    HEAD_TAG = nil,              -- numero dell'osso della testa (dal log), se il nome dell'osso non viene trovato

    -- assalto al rifugio: ogni tanto, a caso, mai di fila. A ogni arrivo al rifugio un tiro solo, con una probabilita'
    -- che cambia: dopo un assalto scende quasi a zero e risale piano a ogni visita tranquilla (in media ~1 volta su 5-6)
    SIEGE = false,               -- tolto: il rifugio e' di nuovo sicuro (resta solo il codice, spento)
    SIEGE_CHANCE_MIN = 0.04,     -- subito dopo un assalto
    SIEGE_CHANCE_MAX = 0.28,     -- dopo tante visite tranquille
    SIEGE_CHANCE_STEP = 0.05,    -- quanto sale a ogni visita senza assalto
    SIEGE_DELAY_MIN = 30.0, SIEGE_DELAY_MAX = 300.0,
    SIEGE_SECONDS = 180.0,
    SIEGE_COOLDOWN = 1200.0,     -- dopo un assalto, almeno 20 minuti di calma
    SIEGE_TARGET = 6,            -- zombie all'assalto: se intorno non ce ne sono abbastanza, nascono
    SIEGE_MAX_SPAWN = 8,         -- al massimo cosi' tanti creati per assalto
    SIEGE_SPAWN_DIST = 55.0,     -- nascono lontano dal rifugio (fuori vista) e ti vengono a cercare


    -- stanchezza: sale da sveglio, scende dormendo al rifugio; peggiora fiato, corsa e passo
    FATIGUE = true,
    -- incarichi: un sopravvissuto ogni 30-40 minuti (scambio, portami qualcosa, ripulisci il covo, salva qualcuno)
    QUESTS = true,
    QUEST_FIRST_MIN = 4.0, QUEST_FIRST_MAX = 7.0,      -- il primo, dopo l'accensione (minuti)
    QUEST_EVERY_MIN = 30.0, QUEST_EVERY_MAX = 40.0,    -- poi ogni 30-40 minuti
    QUEST_WAIT = 20.0,           -- minuti che ti aspetta prima di andarsene
    QUEST_FETCH_MIN = 15.0,      -- minuti per portargli quello che chiede
    QUEST_SAVE_MIN = 12.0,       -- minuti prima che il sopravvissuto da salvare non ce la faccia
    -- il cane: lo adotti a mod spenta vicino a un cane vero, poi con la mod accesa ti segue e morde gli zombie
    DOG = true,
    DOG_HP = 1500,               -- resistente: un pedone ne ha circa 200
    DOG_RANGE = 25.0,            -- attacca gli zombie entro questi metri da te
    DOG_WEAR = 6.0,              -- vita persa al secondo per ogni zombie che gli sta addosso (da solo ci mette 4 minuti)
    DOG_FOOD = 0.4,              -- le crocchette gli ridanno il 40%
    DOG_TELEPORT = 40.0,         -- se resta indietro piu' di cosi', ti raggiunge
    DOG_BITE = 0.34,             -- ogni morso toglie un terzo della vita allo zombie (3 morsi, i corazzati reggono di piu')
    DOG_BITE_EVERY = 0.7,        -- secondi tra un morso e l'altro
    DOG_BITE_DIST = 2.0,
    FATIGUE_MINUTES = 67.0,      -- da riposato a sfinito: dopo 1 ora in giro il riposo e' al 10%
    SLEEP_MINUTES = 4.0,         -- da sfinito a riposato dormendo al rifugio

    SLOWMO_BAG = true,
    BLACKOUTS = true,      -- blackout casuali (solo quando e' buio)
    AUTO_START = true,     -- se il gioco e' stato chiuso con la mod accesa, si riaccende da sola
    SLOWMO_SCALE = 0.3,

    WEATHERS = { "OVERCAST", "FOGGY", "RAIN", "CLOUDS", "THUNDER", "FOGGY" },
    WEATHER_MINUTES = 8.0,
}

local MAX_CHOICES = { 6, 12, 20, 30 }
-- ora fissa: { ora, minuti, nome } (nil = ora normale del gioco)
local TIME_CHOICES = { { 19, 30, "imbrunire 19:30" }, { 6, 30, "alba 6:30" }, false }
local DENSITY_CHOICES = { 0.10, 0.25, 0.50, 1.00 }
local SPEED_CHOICES = { { 0.45, "lentissimi" }, { 0.55, "lenti" }, { 0.75, "normali" }, { 1.0, "veloci" } }

---------------------------------------------------------------------------------------------------
-- Oggetti (w, h = celle; lab = scritta nella cella; col = colore 0..255)
---------------------------------------------------------------------------------------------------
-- funzioni e tabelle delle aggiunte: un solo local (Luau ne ammette al massimo 200 per file)
local X: any = {}

-- Lingua: italiano se il gioco e' in italiano, altrimenti inglese. Dal menu F4 si puo' forzare (Auto / Italiano / English).
-- I testi restano scritti in italiano nel codice: X.T li traduce al volo quando serve l'inglese.
X.EN = {
    ["  -  ASSALTO AL RIFUGIO"] = "  -  SAFEHOUSE UNDER ATTACK",
    ["  -  ORDA %d:%02d"] = "  -  HORDE %d:%02d",
    ["  -  arriva un'orda"] = "  -  a horde is coming",
    ["  -  notte"] = "  -  night",
    ["  -  ti hanno sentito"] = "  -  they heard you",
    [" (%dx%d)"] = " (%dx%d)",
    [" (ne hai %d su %d)"] = " (you have %d of %d)",
    [" (ne hai %d)"] = " (you have %d)",
    [" (ne' in borsa ne' nell'armadietto)"] = " (neither in your bag nor in the locker)",
    [" animale"] = " animal",
    [" c'e' un covo pieno di quelle cose. Ripuliscilo e torna da me: ti do "] = " there's a nest full of those things. Clear it out and come back to me: I'll give you ",
    [" e la roba e' tua."] = " and the stuff is yours.",
    [" e' circondato al "] = " is surrounded at ",
    [" minuti"] = " minutes",
    [" minuti e ti do "] = " minutes and I'll give you ",
    [" minuti per salvarlo"] = " minutes to save them",
    [" non c'e' piu'"] = " is gone",
    [" non ce l'ha fatta"] = " didn't make it",
    [" non ti ha aspettato: e' sparito"] = " didn't wait for you: they're gone",
    [" per la ricompensa"] = " for the reward",
    [" ti cerca (segnato sulla mappa)"] = " is looking for you (marked on the map)",
    [" ti cerca al "] = " is looking for you at ",
    [" umano"] = " human",
    ["%d zombie%s"] = "%d zombie%s",
    ["%dh %02dm"] = "%dh %02dm",
    ["%dm %02ds"] = "%dm %02ds",
    ["%s costa %d $: ti servono %d mazzette, ne hai %d"] = "%s costs $%d: you need %d cash bundles, you have %d",
    ["%s: provviste a %d m"] = "%s: supplies %d m away",
    ["%s: ti gira lo stomaco (vita -%d%%)"] = "%s: your stomach turns (health -%d%%)",
    ["+%d colpi all'arma"] = "+%d rounds for your weapon",
    ["+%d colpi all'arma selezionata"] = "+%d rounds for the selected weapon",
    [", %d oggetti non ci stavano"] = ", %d items didn't fit",
    [", e in fretta. Portamelo entro "] = ", and fast. Bring it to me within ",
    [". Affare?"] = ". Deal?",
    [". In cambio ti do "] = ". In exchange I'll give you ",
    [": niente di utile"] = ": nothing useful",
    [": riprovo senza scritta"] = ": retrying without text",
    ["A compra"] = "A buy",
    ["A crea   B borsa   LB/RB pannelli"] = "A craft   B bag   LB/RB panels",
    ["A metti in borsa"] = "A put in bag",
    ["A prendi/posa"] = "A pick up/place",
    ["APRI IL BAGAGLIAIO"] = "OPEN THE TRUNK",
    ["ARMADIETTO DEL RIFUGIO"] = "SAFEHOUSE LOCKER",
    ["Accetta"] = "Accept",
    ["Acqua"] = "Water",
    ["Acqua sporca"] = "Dirty water",
    ["Adotta il cane qui vicino"] = "Adopt the nearby dog",
    ["Al "] = "At ",
    ["Al buio ne escono di piu'..."] = "More of them come out in the dark...",
    ["Alcol"] = "Alcohol",
    ["Alcol disinfettante"] = "Rubbing alcohol",
    ["Alt+Z. Spenta, il gioco torna normale."] = "Alt+Z. When off, the game goes back to normal.",
    ["Antidolorifici"] = "Painkillers",
    ["Apocalisse zombie: accendi, borsa, impostazioni."] = "Zombie apocalypse: on/off, bag, settings.",
    ["Apri il bagagliaio"] = "Open the trunk",
    ["Armadietto del rifugio"] = "Safehouse locker",
    ["Arrivano. Tutti quanti"] = "They're coming. All of them",
    ["Attrezzi"] = "Tools",
    ["Auto abbandonata: benzina al %d%%"] = "Abandoned car: fuel at %d%%",
    ["Auto registrata: il suo bagagliaio e' il tuo deposito (8x6, resta anche se muori)"] = "Car registered: its trunk is your storage (8x6, kept even if you die)",
    ["Auto riparata"] = "Car repaired",
    ["Avvicinati a un'auto per ripararla"] = "Get close to a car to repair it",
    ["Avvicinati a un'auto per versare la tanica"] = "Get close to a car to pour the jerry can",
    ["Azzera fame, sete, borsa, deposito dell'auto, armadietto del rifugio e record. Va premuto due volte."] = "Resets hunger, thirst, bag, car storage, safehouse locker and record. Press it twice.",
    ["B chiudi"] = "B close",
    ["BENZINA"] = "FUEL",
    ["BLACKOUT: e' saltata la corrente in tutta la citta'"] = "BLACKOUT: the power is out across the whole city",
    ["Bagagliaio"] = "Trunk",
    ["Banca"] = "Bank",
    ["Banco di lavoro"] = "Workbench",
    ["Bar"] = "Bar",
    ["Bende"] = "Bandages",
    ["Bevanda energetica"] = "Energy drink",
    ["Bibita"] = "Soda",
    ["Borsa RB+giu' | A prendi/posa | X ruota o prendi tutto | Y usa"] = "Bag RB+down | A pick up/place | X rotate or take all | Y use",
    ["Borsa piena: messo nell'armadietto"] = "Bag full: put in the locker",
    ["Borsa piena: messo nell'armadietto del rifugio "] = "Bag full: put in the safehouse locker ",
    ["Borsa piena: sistemalo tu (frecce, A per posare)"] = "Bag full: place it yourself (arrows, A to place)",
    ["Borsone"] = "Duffel bag",
    ["Borsone della rapina (borsa 8x5)"] = "Heist duffel bag (8x5 bag)",
    ["Bottiglia d'acqua"] = "Water bottle",
    ["Buttato: "] = "Dropped: ",
    ["CANE"] = "DOG",
    ["CANE (via)"] = "DOG (away)",
    ["COMMERCIA"] = "TRADE",
    ["CORRI O COMBATTI"] = "RUN OR FIGHT",
    ["COVO RIPULITO"] = "NEST CLEARED",
    ["Cane adottato! Accendi la mod: ti segue e morde gli zombie"] = "Dog adopted! Turn the mod on: it follows you and bites zombies",
    ["Ce l'hai fatta"] = "You made it",
    ["Ce l'hai fatta! Dammi "] = "You made it! Give me ",
    ["Chiama il cane vicino a te per dargli da mangiare"] = "Call the dog close to you to feed it",
    ["Chiudi"] = "Close",
    ["Chiudi il menu per leggerli."] = "Close the menu to read them.",
    ["Comprato: %s (%d $)"] = "Bought: %s ($%d)",
    ["Con la mod SPENTA, vicino a un cane vero (entro 6 m): diventa il tuo. Con la mod accesa ti segue ovunque, morde gli zombie entro 25 m, ha la sua barra di vita (crocchette per curarlo). In auto sparisce e torna quando scendi. Se muore, lo perdi."] = "With the mod OFF, near a real dog (within 6 m): it becomes yours. With the mod on it follows you everywhere, bites zombies within 25 m and has its own health bar (dog food heals it). It disappears in cars and comes back when you get out. If it dies, it's gone.",
    ["Consegna"] = "Hand over",
    ["Covo al %s: %d/%d zombie"] = "Nest at %s: %d/%d zombies",
    ["Creato: %s%s"] = "Crafted: %s%s",
    ["Crocch."] = "Dog food",
    ["Crocchette per cani"] = "Dog food",
    ["Dal mercante si compra con A"] = "Buy from the merchant with A",
    ["Dentro un posto vero del gioco (casa, negozio, garage...): zona sicura: niente zombie nel raggio di 40 m e chi ti segue sparisce, l'orda si disperde. Armadietto 10x6 che resta anche se muori, e li' riposi: la vita torna piano, fame e sete calano meno, dormi."] = "Inside a real place in the game (house, shop, garage...): safe zone: no zombies within 40 m, anyone following you vanishes and the horde scatters. A 10x6 locker that stays even if you die, and you rest there: health slowly comes back, hunger and thirst drop slower, you sleep.",
    ["Distributore"] = "Gas station",
    ["E' notte: gli zombie sono piu' svegli"] = "It's night: the zombies are more alert",
    ["E' notte: piu' zombie, piu' corridori, ti sentono da lontano"] = "It's night: more zombies, more runners, they hear you from far away",
    ["Ehi, abbassa l'arma. Non sono uno di loro. Mi servono "] = "Hey, lower the gun. I'm not one of them. I need ",
    ["Energ."] = "Energy",
    ["Esca"] = "Lure",
    ["Esca piazzata: per %d secondi attira gli zombie qui. Allontanati!"] = "Lure placed: it draws zombies here for %d seconds. Get away!",
    ["Esca rumorosa"] = "Noise lure",
    ["Esci dal rifugio: li' dentro l'orda non arriva"] = "Leave the safehouse: the horde can't reach you in there",
    ["FAME"] = "HUNGER",
    ["Grazie ancora. Stai attento la' fuori."] = "Thanks again. Be careful out there.",
    ["Hai cambiato personaggio: fallo a mod spenta (borsa e depositi restano)"] = "You switched character: do it with the mod off (bag and storage are kept)",
    ["Hai gia' una borsa grande cosi'"] = "You already have a bag this big",
    ["Hai lasciato andare il cane"] = "You let the dog go",
    ["Hai ricevuto: "] = "You received: ",
    ["Hanno sentito il tuo odore"] = "They caught your scent",
    ["I contanti si spendono dal mercante sopravvissuto"] = "Cash is spent at the survivor merchant",
    ["IL COVO"] = "THE NEST",
    ["IL TUO CANE E' MORTO"] = "YOUR DOG IS DEAD",
    ["INCARICO COMPLETATO"] = "JOB DONE",
    ["Il banco di lavoro e' nel rifugio"] = "The workbench is in the safehouse",
    ["Il banco di lavoro e' nel rifugio: aprilo li' dentro (o dall'armadietto)"] = "The workbench is in the safehouse: open it in there (or from the locker)",
    ["Il cane e' ferito: dagli le crocchette"] = "The dog is hurt: give it dog food",
    ["Il cane e' gia' in forma"] = "The dog is already fine",
    ["Il cane mangia: vita %d%%"] = "The dog eats: health %d%%",
    ["Il cane non e' qui"] = "The dog isn't here",
    ["Il cane non riesce ad arrivare: prova ad adottarne un altro (modello non supportato?)"] = "The dog can't make it here: try adopting another one (unsupported model?)",
    ["Il cane non ti segue piu'."] = "The dog stops following you.",
    ["Il covo e' al %s. Ne hai fatti fuori %d su %d."] = "The nest is at %s. You've killed %d of %d.",
    ["Il covo e' segnato sulla mappa: "] = "The nest is marked on the map: ",
    ["Il market e' chiuso: quella roba non ti cura"] = "The store is closed: that stuff won't heal you",
    ["Il rifugio si registra dentro un posto vero: casa, negozio, garage..."] = "The safehouse must be set inside a real place: house, shop, garage...",
    ["Il rifugio sparisce dalla mappa; l'armadietto resta e lo ritrovi nel prossimo rifugio."] = "The safehouse disappears from the map; the locker stays and you'll find it in your next safehouse.",
    ["Il serbatoio e' gia' pieno"] = "The tank is already full",
    ["Il tuo bagagliaio"] = "Your trunk",
    ["Il tuo bagagliaio: aprilo (o RB + giu')"] = "Your trunk: open it (or RB + down)",
    ["Incarico accettato: hai "] = "Job accepted: you have ",
    ["Incarico accettato: ti aspetta qui"] = "Job accepted: they'll wait for you here",
    ["Kit"] = "Kit",
    ["Kit medico"] = "Medkit",
    ["Kit riparazione auto"] = "Car repair kit",
    ["L'ORDA E' QUI"] = "THE HORDE IS HERE",
    ["L'assalto e' finito: i rimasti se ne vanno"] = "The attack is over: the rest are leaving",
    ["L'hai ripulito davvero? Sei matto... Ecco quello che ti avevo promesso: "] = "You actually cleared it? You're crazy... Here's what I promised you: ",
    ["L'orda e' al rifugio"] = "The horde is at the safehouse",
    ["L'orda e' finita"] = "The horde is over",
    ["L'orda ti ha seguito al rifugio: difenditi!"] = "The horde followed you to the safehouse: defend yourself!",
    ["LB/RB banco di lavoro"] = "LB/RB workbench",
    ["LB/RB lato e banco"] = "LB/RB side and bench",
    ["LIBERO"] = "FREE",
    ["La corrente e' tornata... per ora"] = "The power is back... for now",
    ["La mia auto: registrata (premi per cambiarla)"] = "My car: registered (press to change it)",
    ["La strada si riempie di ombre"] = "The street fills with shadows",
    ["La tua borsa: %s %dx%d"] = "Your bag: %s %dx%d",
    ["Lascia andare il cane"] = "Let the dog go",
    ["Lascia perdere, non e' niente."] = "Forget it, it's nothing.",
    ["Lattina di bibita"] = "Soda can",
    ["Le orde sono spente: accendile prima"] = "Hordes are off: turn them on first",
    ["Le pompe sono senza corrente: la benzina solo con le taniche"] = "The pumps have no power: fuel only from jerry cans",
    ["Le urla si avvicinano"] = "The screams are getting closer",
    ["Lettore di modelli acceso (60 s): mira l'oggetto con l'arma"] = "Model reader on (60 s): aim at the object with your gun",
    ["Lettore di modelli spento"] = "Model reader off",
    ["Lo sparo si e' sentito lontano: ne arrivano altri"] = "That shot was heard far away: more are coming",
    ["MODALITA' ZOMBIE ACCESA - borsa: RB + D-pad giu'"] = "ZOMBIE MODE ON - bag: RB + D-pad down",
    ["MRE"] = "MRE",
    ["Mazzetta di contanti (500 $)"] = "Cash bundle ($500)",
    ["Me ne servono ancora: %s (ne hai %d)."] = "I still need: %s (you have %d).",
    ["Mercante"] = "Merchant",
    ["Mercante (giallo in mappa): %d m"] = "Merchant (on the map): %d m",
    ["Mercante sopravvissuto"] = "Survivor merchant",
    ["Mi serve "] = "I need ",
    ["Mirato: %s %s"] = "Aimed: %s %s",
    ["Modalita' zombie"] = "Zombie mode",
    ["Modalita' zombie riaccesa: era accesa quando hai chiuso il gioco"] = "Zombie mode back on: it was on when you closed the game",
    ["Modalita' zombie spenta: il gioco torna normale"] = "Zombie mode off: the game goes back to normal",
    ["Modalita' zombie: ACCESA (premi per spegnere)"] = "Zombie mode: ON (press to turn off)",
    ["Modalita' zombie: SPENTA (premi per accendere)"] = "Zombie mode: OFF (press to turn on)",
    ["Mostra i comandi"] = "Show controls",
    ["Muni"] = "Ammo",
    ["Munizioni solo con le scatole nella borsa"] = "Ammo only from the boxes in your bag",
    ["NON FARTI CIRCONDARE"] = "DON'T GET SURROUNDED",
    ["Nastro"] = "Tape",
    ["Nastro adesivo"] = "Duct tape",
    ["Negozio"] = "Shop",
    ["Nella borsa %d %s: per gli altri %d non c'e' posto"] = "%d %s in your bag: no room for the other %d",
    ["Nella borsa: "] = "In your bag: ",
    ["Nessun animale entro 6 metri: avvicinati di piu' al cane"] = "No animal within 6 meters: get closer to the dog",
    ["Nessun profilo salvato da rimettere"] = "No saved profile to restore",
    ["Niente corrente alle pompe: la benzina si fa solo con le taniche"] = "No power at the pumps: fuel only from jerry cans",
    ["No"] = "No",
    ["Non c'e' posto nella borsa per "] = "No room in your bag for ",
    ["Non c'e' posto per "] = "No room for ",
    ["Non ci sta li': ruotalo (X) o spostati"] = "It doesn't fit there: rotate it (X) or move",
    ["Non hai posto per tutto. Fai spazio (o torna al rifugio) e ripassa: ti tengo da parte "] = "You don't have room for everything. Make space (or go back to the safehouse) and come back: I'll keep aside ",
    ["Non hai un cane"] = "You don't have a dog",
    ["Non hai un cane: adottalo a mod spenta (F4)"] = "You don't have a dog: adopt one with the mod off (F4)",
    ["Non hai un rifugio"] = "You don't have a safehouse",
    ["Non ne hai abbastanza: "] = "You don't have enough: ",
    ["Non ora"] = "Not now",
    ["Non riesci a riposare: %d zombie intorno al rifugio"] = "You can't rest: %d zombies around the safehouse",
    ["Non riesco a capire se sei dentro un edificio: rifugio non registrato"] = "Can't tell if you're inside a building: safehouse not set",
    ["Non riesco a leggere il modello di quest'auto"] = "Can't read this car's model",
    ["Non riesco a leggere questo animale"] = "Can't read this animal",
    ["Non riesco a riparare questa auto"] = "Can't repair this car",
    ["Non sei piu' solo"] = "You're not alone anymore",
    ["Nuovo cane adottato: accendi la mod e ti seguira'"] = "New dog adopted: turn the mod on and it will follow you",
    ["Ora hai: "] = "Now you have: ",
    ["Orda respinta"] = "Horde repelled",
    ["PARLA CON "] = "TALK TO ",
    ["PERQUISISCI"] = "SEARCH",
    ["PREZZO %d $ (%d mazzette, ne hai %d)"] = "PRICE $%d (%d cash bundles, you have %d)",
    ["Parla con "] = "Talk to ",
    ["Pedoni in giro"] = "Pedestrians around",
    ["Pedoni in giro: %d%%"] = "Pedestrians around: %d%%",
    ["Pensavo di morire qui... Grazie. Tieni, e' tutto quello che ho: "] = "I thought I'd die here... Thank you. Take this, it's all I have: ",
    ["Pillole"] = "Pills",
    ["Polvere"] = "Powder",
    ["Polvere da sparo"] = "Gunpowder",
    ["Porta %s a %s (%d/%d)"] = "Bring %s to %s (%d/%d)",
    ["Posto"] = "Room",
    ["Prendi"] = "Take",
    ["Preparati: arriva un'orda"] = "Get ready: a horde is coming",
    ["Presi %d oggetti"] = "Took %d items",
    ["Presi %d oggetti, %d non ci stanno"] = "Took %d items, %d don't fit",
    ["Prima accendi la modalita' zombie"] = "Turn on zombie mode first",
    ["Profilo criminale rimesso com'era prima"] = "Criminal profile restored as it was",
    ["Profilo criminale riportato al piu' buono (Jason e Lucia)"] = "Criminal profile reset to the cleanest (Jason and Lucia)",
    ["QUALCUNO URLA AIUTO"] = "SOMEONE IS SCREAMING FOR HELP",
    ["Qualcosa si muove all'orizzonte"] = "Something is moving on the horizon",
    ["Quanti pedoni fa nascere il gioco: 10 / 25 / 50 / 100%."] = "How many pedestrians the game spawns: 10 / 25 / 50 / 100%.",
    ["Questo veicolo non va a benzina (o non riesco a leggerlo)"] = "This vehicle doesn't run on gas (or I can't read it)",
    ["RIPOSO"] = "REST",
    ["Razione militare"] = "Military ration",
    ["Registra il rifugio qui"] = "Set safehouse here",
    ["Registra il rifugio qui (dentro una casa o un negozio)"] = "Set safehouse here (inside a house or a shop)",
    ["Registra la mia auto"] = "Register my car",
    ["Registra la mia auto (deposito)"] = "Register my car (storage)",
    ["Resisti "] = "Hold out ",
    ["Riaccendi da sola all'avvio del gioco"] = "Turn back on when the game starts",
    ["Riaccendi da sola all'avvio del gioco: "] = "Turn back on when the game starts: ",
    ["Ricomincia da zero"] = "Start over",
    ["Ricomincia da zero (barre, borsa, depositi, record)"] = "Start over (bars, bag, storage, record)",
    ["Rifornito: benzina dal %d%% al %d%%"] = "Refueled: fuel from %d%% to %d%%",
    ["Rifugio"] = "Safehouse",
    ["Rifugio registrato: niente zombie qui intorno, armadietto 10x6, qui riposi"] = "Safehouse set: no zombies around here, 10x6 locker, you rest here",
    ["Rifugio tolto (l'armadietto resta: lo ritrovi nel prossimo rifugio)"] = "Safehouse removed (the locker stays: you'll find it in your next safehouse)",
    ["Rifugio: %d zombie intorno"] = "Safehouse: %d zombies around",
    ["Rifugio: registrato (premi dentro un altro posto per spostarlo)"] = "Safehouse: set (press inside another place to move it)",
    ["Rifugio: sei al sicuro e riposi"] = "Safehouse: you're safe and resting",
    ["Rifugio: zona sicura"] = "Safehouse: safe zone",
    ["Rottami"] = "Scrap",
    ["Rottami di metallo"] = "Scrap metal",
    ["SACCHEGGIA "] = "LOOT ",
    ["SETE"] = "THIRST",
    ["SICURO? Premi di nuovo per ricominciare da zero"] = "SURE? Press again to start over",
    ["SONO ARRIVATI"] = "THEY'RE HERE",
    ["Sali sulla tua auto, poi registrala"] = "Get in your car, then register it",
    ["Salva %s: %d/%d zombie - %d:%02d"] = "Save %s: %d/%d zombies - %d:%02d",
    ["Scambia"] = "Trade",
    ["Scatol."] = "Can",
    ["Scatola di munizioni"] = "Box of ammo",
    ["Scatoletta"] = "Canned food",
    ["Scendi dal veicolo per aprire la borsa"] = "Get out of the vehicle to open the bag",
    ["Se chiudi il gioco con la mod accesa, alla partita dopo si riaccende da sola appena sei in gioco. Borsa, deposito e barre restano salvati comunque."] = "If you close the game with the mod on, next time it turns back on by itself as soon as you're in game. Bag, storage and bars are saved either way.",
    ["Seduto nella tua auto (o appena sceso): il suo bagagliaio diventa il tuo deposito 8x6, che resta anche se muori."] = "Sitting in your car (or just out of it): its trunk becomes your 8x6 storage, kept even if you die.",
    ["Segnato sulla mappa: hai "] = "Marked on the map: you have ",
    ["Sei a secco: serve una tanica o una pompa"] = "You're out of gas: you need a jerry can or a pump",
    ["Sei ancora vivo"] = "You're still alive",
    ["Sei molto stanco: dormi al rifugio"] = "You're very tired: sleep at the safehouse",
    ["Sei sfinito: ti trascini"] = "You're exhausted: you're dragging yourself",
    ["Sei stanco: il fiato dura meno"] = "You're tired: your stamina runs out faster",
    ["Seleziona prima un'arma da fuoco"] = "Select a firearm first",
    ["Senti dei passi... tanti passi"] = "You hear footsteps... lots of footsteps",
    ["Serve per creare oggetti: banco di lavoro con LB/RB nella borsa"] = "Used for crafting: workbench with LB/RB in the bag",
    ["Si ricomincia da zero"] = "Starting over",
    ["Silenzio, per ora"] = "Silence, for now",
    ["Snack"] = "Snack",
    ["Sono ancora qui intorno... ammazzali, ti prego!"] = "They're still around here... kill them, please!",
    ["Sopravvissuto %s (record %s). Si riparte, la borsa e' persa."] = "Survived %s (record %s). Starting again, the bag is lost.",
    ["Spegni la modalita' zombie e avvicinati a un cane vero: con la mod accesa gli animali spariscono"] = "Turn off zombie mode and get close to a real dog: animals disappear with the mod on",
    ["Sporca"] = "Dirty",
    ["Stracci"] = "Rags",
    ["Stufato"] = "Stew",
    ["Stufato caldo"] = "Hot stew",
    ["TI HANNO SEGUITO"] = "THEY FOLLOWED YOU",
    ["TIENI DURO"] = "HOLD ON",
    ["TROPPO TARDI"] = "TOO LATE",
    ["Tanica"] = "Jerry can",
    ["Tanica di benzina"] = "Jerry can of gas",
    ["Tanica vuota"] = "Empty jerry can",
    ["Tasche"] = "Pockets",
    ["Te li porto"] = "I'll bring them",
    ["Ti ha difeso fino alla fine"] = "It defended you to the end",
    ["Ti hanno fiutato: un gruppo sta arrivando al rifugio!"] = "They sniffed you out: a group is heading to the safehouse!",
    ["Ti manca: "] = "You're missing: ",
    ["Ti sei chiuso nel rifugio: l'orda si disperde"] = "You locked yourself in the safehouse: the horde scatters",
    ["Ti sei riposato"] = "You rested",
    ["Togli il rifugio"] = "Remove safehouse",
    ["Torna da "] = "Go back to ",
    ["Tra i corpi c'era roba, ma la borsa e' piena"] = "There was stuff on the bodies, but your bag is full",
    ["Tra i corpi trovi: "] = "On the bodies you find: ",
    ["Troppo tardi: "] = "Too late: ",
    ["UN SOPRAVVISSUTO"] = "A SURVIVOR",
    ["Uccidili tutti: "] = "Kill them all: ",
    ["Un mercante sopravvissuto aspetta al %s (segnato sulla mappa)"] = "A survivor merchant is waiting at %s (marked on the map)",
    ["Un morto si sta rialzando..."] = "A dead one is getting back up...",
    ["Un sopravvissuto ha bisogno di te: segnato sulla mappa, parlaci con Y"] = "A survivor needs you: marked on the map, talk to them with Y",
    ["Un urlatore ti ha visto: arrivano gli altri!"] = "A screamer saw you: the others are coming!",
    ["Un'orda ti ha fiutato"] = "A horde caught your scent",
    ["Un'orda ti ha visto"] = "A horde has seen you",
    ["Usato: "] = "Used: ",
    ["VITA"] = "HEALTH",
    ["View butta"] = "View drop",
    ["View butta | LB/RB cambia lato | B chiudi | Y sul prompt saccheggia"] = "View drop | LB/RB switch side | B close | Y on the prompt to loot",
    ["Vuota"] = "Empty",
    ["X prendi tutto"] = "X take all",
    ["X ruota"] = "X rotate",
    ["Y col cane vicino: vita del cane +%d%%"] = "Y with the dog nearby: dog health +%d%%",
    ["Y per usarla come borsa"] = "Y to use it as your bag",
    ["Y usa"] = "Y use",
    ["Y vicino a un'auto: +%d%% di benzina"] = "Y near a car: +%d%% fuel",
    ["Y vicino a un'auto: la ripara"] = "Y near a car: repairs it",
    ["Y: armadietto del rifugio"] = "Y: safehouse locker",
    ["Y: attira gli zombie qui per 30 s"] = "Y: draws zombies here for 30 s",
    ["Zaino"] = "Backpack",
    ["Zaino (borsa 6x4)"] = "Backpack (6x4 bag)",
    ["Zombie massimi"] = "Max zombies",
    ["Zombie massimi intorno a te: "] = "Max zombies around you: ",
    ["energia +%d%%"] = "energy +%d%%",
    ["fame +"] = "hunger +",
    ["si usa al banco di lavoro del rifugio"] = "used at the safehouse workbench",
    ["si'"] = "yes",
    ["no"] = "no",
    ["stanchezza -%d"] = "fatigue -%d",
    ["sete +"] = "thirst +",
    ["vita -%d%% (filtrala al banco)"] = "health -%d%% (filter it at the bench)",
    ["Lingua: "] = "Language: ",
    [" (nomi degli oggetti al prossimo avvio)"] = " (item names from the next game start)",
}
X.LANG = nil
X.LANG_RAW = nil
function X.lang_pref(): string
    local ok, v = pcall(vise.storage.get, "lingua")
    if ok and type(v) == "table" and (v.pref == "it" or v.pref == "en") then
        return v.pref
    end
    return "auto"
end
function X.lang(): string
    if X.LANG ~= nil then
        return X.LANG
    end
    local pref = X.lang_pref()
    if pref ~= "auto" then
        X.LANG = pref
        return pref
    end
    -- lingua del gioco (segue quella del sistema): GTA VI da' joaat del codice, "it" = 383825714 (verificato nel log). Se il gioco non risponde riprovo ogni 300 testi,
    -- e dopo 10 tentativi tengo l'ultima lingua rilevata, cosi' non chiedo al gioco a ogni scritta
    X.LANG_CALLS = (X.LANG_CALLS or 0) + 1
    local ok, v = false, nil
    if X.LANG_CALLS == 1 or X.LANG_CALLS % 300 == 0 then
        ok, v = pcall(vise.native.call, "LOCALIZATION::GET_CURRENT_LANGUAGE", "->i32")
        if not (ok and type(v) == "number") then
            X.LANG_FAILS = (X.LANG_FAILS or 0) + 1
        end
    end
    if ok and type(v) == "number" then
        X.LANG_RAW = v
        X.LANG = if v == 383825714 or v == 3 then "it" else "en" -- in GTA VI e' l'hash del codice: joaat("it")
        pcall(vise.storage.set, "lingua", { pref = "auto", det = X.LANG })
        return X.LANG
    end
    -- gioco non ancora pronto: uso l'ultima lingua rilevata (non la fisso, riprovo dopo)
    local okd, d = pcall(vise.storage.get, "lingua")
    local fallback = if okd and type(d) == "table" and (d.det == "it" or d.det == "en") then d.det else "it"
    if (X.LANG_FAILS or 0) >= 10 then
        X.LANG = fallback
    end
    return fallback
end
function X.T(s: string): string
    if X.lang() == "en" then
        return X.EN[s] or s
    end
    return s
end

local ITEMS: { [string]: any } = {
    acqua = { nome = X.T("Bottiglia d'acqua"), lab = X.T("Acqua"), w = 1, h = 2, col = { 64, 140, 242 }, sete = 35 },
    bibita = { nome = X.T("Lattina di bibita"), lab = X.T("Bibita"), w = 1, h = 1, col = { 217, 64, 64 }, sete = 20, fame = 5, sveglia = 10 },
    snack = { nome = X.T("Snack"), lab = X.T("Snack"), w = 1, h = 1, col = { 230, 166, 51 }, fame = 20, stack = 3 },
    scatoletta = { nome = X.T("Scatoletta"), lab = X.T("Scatol."), w = 1, h = 1, col = { 178, 140, 90 }, fame = 35 },
    crocchette = { nome = X.T("Crocchette per cani"), lab = X.T("Crocch."), w = 1, h = 2, col = { 170, 120, 70 }, dog = true, stack = 3 },
    razione = { nome = X.T("Razione militare"), lab = X.T("MRE"), w = 2, h = 1, col = { 115, 140, 64 }, fame = 60, sete = 10 },
    medicine = { nome = X.T("Antidolorifici"), lab = X.T("Pillole"), w = 1, h = 1, col = { 235, 235, 235 }, salute = 0.15, stack = 4 },
    bende = { nome = X.T("Bende"), lab = X.T("Bende"), w = 1, h = 1, col = { 230, 217, 191 }, salute = 0.25, stack = 4 },
    kit = { nome = X.T("Kit medico"), lab = X.T("Kit"), w = 2, h = 2, col = { 230, 51, 51 }, salute = 0.70 },
    munizioni = { nome = X.T("Scatola di munizioni"), lab = X.T("Muni"), w = 2, h = 1, col = { 204, 178, 77 }, ammo = true, stack = 3 },
    zaino = { nome = X.T("Zaino (borsa 6x4)"), lab = X.T("Zaino"), w = 2, h = 2, col = { 90, 102, 140 }, bag = 2 },
    borsone = { nome = X.T("Borsone della rapina (borsa 8x5)"), lab = X.T("Borsone"), w = 3, h = 2, col = { 70, 70, 76 }, bag = 3 },
    contanti = { nome = X.T("Mazzetta di contanti (500 $)"), lab = "$500", w = 1, h = 1, col = { 70, 170, 90 }, cash = 500, stack = 10 },
    stracci = { nome = X.T("Stracci"), lab = X.T("Stracci"), w = 1, h = 1, col = { 150, 140, 120 }, part = true, stack = 6 },
    alcol = { nome = X.T("Alcol disinfettante"), lab = X.T("Alcol"), w = 1, h = 2, col = { 200, 200, 210 }, part = true },
    nastro = { nome = X.T("Nastro adesivo"), lab = X.T("Nastro"), w = 1, h = 1, col = { 160, 165, 170 }, part = true, stack = 4 },
    tanica = { nome = X.T("Tanica di benzina"), lab = X.T("Tanica"), w = 2, h = 2, col = { 190, 40, 30 }, fuel = 0.40, empty_to = "tanica_vuota" },
    tanica_vuota = { nome = X.T("Tanica vuota"), lab = X.T("Vuota"), w = 2, h = 2, col = { 120, 60, 50 }, part = true },
    rottami = { nome = X.T("Rottami di metallo"), lab = X.T("Rottami"), w = 1, h = 1, col = { 140, 140, 140 }, part = true, stack = 6 },
    polvere = { nome = X.T("Polvere da sparo"), lab = X.T("Polvere"), w = 1, h = 1, col = { 80, 80, 80 }, part = true, stack = 4 },
    attrezzi = { nome = X.T("Kit riparazione auto"), lab = X.T("Attrezzi"), w = 2, h = 1, col = { 170, 40, 40 }, repair = true },
    esca = { nome = X.T("Esca rumorosa"), lab = X.T("Esca"), w = 1, h = 1, col = { 200, 170, 60 }, lure = true, stack = 3 },
    acqua_sporca = { nome = X.T("Acqua sporca"), lab = X.T("Sporca"), w = 1, h = 2, col = { 110, 105, 60 }, sete = 25, male = 0.06 },
    stufato = { nome = X.T("Stufato caldo"), lab = X.T("Stufato"), w = 1, h = 1, col = { 140, 70, 30 }, fame = 60, sete = 15 },
    energetica = { nome = X.T("Bevanda energetica"), lab = X.T("Energ."), w = 1, h = 1, col = { 90, 160, 70 }, sete = 10, sveglia = 35 },
}

-- banco di lavoro della borsa (LB/RB): cosa si crea con cosa
X.RECIPES = {
    { out = "bende", n = 2, need = { { "stracci", 1 }, { "alcol", 1 } } },
    { out = "kit", n = 1, need = { { "bende", 2 }, { "medicine", 1 }, { "nastro", 1 } } },
    { out = "tanica", n = 1, need = { { "tanica_vuota", 1 }, { "alcol", 2 } } },
    { out = "munizioni", n = 1, need = { { "rottami", 2 }, { "polvere", 1 } } },
    { out = "attrezzi", n = 1, need = { { "rottami", 2 }, { "nastro", 1 } } },
    { out = "esca", n = 2, need = { { "rottami", 1 }, { "nastro", 1 } } },
    { out = "zaino", n = 1, need = { { "stracci", 3 }, { "nastro", 2 } } },
    { out = "borsone", n = 1, need = { { "stracci", 5 }, { "nastro", 3 } } },
    { out = "acqua", n = 2, need = { { "acqua_sporca", 2 }, { "stracci", 1 } } },   -- filtro di stracci
    { out = "stufato", n = 1, need = { { "scatoletta", 1 }, { "acqua", 1 } } },      -- scaldato nel rifugio
}

-- pedoni degli eventi casuali di GTA 6 (modelli "Event: ..." dal catalogo nomi del mod menu M0): a mod accesa spariscono
X.EVENT_PEDS = {}
for _, hx in string.split("00743078F6324B6E,01E2D745E6017E7F,01E731F3AABB419B,020CC2A7EDE77D63,0369378670637E5E,03A060C84B5AC02F,04A2995714CC7DC2,04BDDBE3CCA0CB0B,05D222C30CA3EE6D,05F1B42E19F965B4,0632FBB26B014C15,0641DBE7DF743282,0697E7006F780E72,071315BA7C5D81B1,0766BCB03DA7CAA1,07B989CB289221EA,083AAEAD01243A3C,0A4E18714773F84D,0AA84A3F004D67AE,0C2E54786DD5ED54,0D5F11835A40A9EA,0E74C4163AD30A83,103020A1F7115084,10CB237F2557688D,12CCCFD1C4422F3A,13CF8DD2D23DE0C4,15AE540597C72DEA,16B498393AD7410C,1724F9B1E111E3FA,1A38F51C9BFA7127,1AE60DE792A37BE1,1E390C80BFF96866,205D65E73689D8A8,20B250A3CE3A92F8,20F697958BA8B9F9,21C1DF7D91B09723,23B5B687D4C3E8E8,23D9994578F8D903,258CCA41B434492C,26482FB9889C1E57,2769A10C1860FA0A,278DA38A71EA8D8A,29D309F3EC502AA1,2A56EAC630FCF4B4,2AA71832AD015761,2AF6EC227838957D,2B427D82037FDA87,2C529AEA3FFA98F3,2C64423B094A6075,2F222615661D4881,3259E6622DD83E06,32BAAEA3FF5D1245,32EF184BAEDCA8AB,35378E080459456F,35BF247557B3778B,365A08F807BB1E87,3851BA184DD7803F,385AC351704C7B26,3946BFA519D2AECF,39F86F9767495CCF,3BA9DD0A3AC29AF8,3E6FF302939C5B29,3ED64B00DADD7C1C,3F4C2F4B2B42440A,3FD396CFE1012FF6,40FE93FD962B4633,41333C635034C573,414F0D33D079086E,41E894E623739F05,42206F30C29992A9,43824AC80C07459E,44610319015BB278,4494FD59D4E1545D,44AFA1663D7F14B7,450218148A9E58B4,46E8B15F0D8964E4,4A492270AE764890,4A5FBDC56F8AAE85,4ADDBD80BA67DC48,4B9C1DB5EE3FEB6D,4CF4289E7BD2A4C3,4EB3AA449275443C,4F6DA47F8B6202AF,50C384EE3DD1D0F1,53AEA653DFA2C42E,542FD00A22F3D6C9,54A7776760096B0E,5829161BB0C5BA84,5892D5A63A127541,5A032AC00A486733,5B7EC14ECE8ED768,5DB0041827FD10FC,5E0F847D120DF132,5F3D5C1835437EA1,6074C52D4C3F1193,61F351F53519E605,62800EC467A99C0B,6BB3DD85903362C1,6BB5F1FB8AA75053,6D0A86F3FD67312E,701ED448CB4ECAE7,7091C561B3B84DEB,71A10020C10A07D7,72E25A37E3EF3EDB,754E36BBF8553DC0,75CE4E623F15FFAA,78D1E25F1C82B437,7AC80B661528F312,7AF0DF768FCC510F,7B9D0AB8F5BBADB6,7D70564446F028EE,7DA4536B8F2EC625,7DB8FE3B891EEF3A,7DE4D648FDF99B44,7DEDF9D2224F94BC,7E3A79BA6039C286,7EA8AA694F814919,7F9633A658AC8BDD,80BABF35AD895B46,8423494B77E3A873,853C8498CFC98B44,87013B30A1B9134E,887C9DC3C88B166B,897CE6170A400B5A,8B157E303145396F,8BF9E93F37B2BFFC,8D0B2F138F034F19,8DE56B2D29567A40,909B55A2813E2660,9127092E4DCF62BD,91F82902BECB0EC1,92ABA6286107901B,9582C851824E8B03,9755A3BDC701F7E5,97B29587D12D92B3,97F4C106AB5B1510,9857FCFDFCA31E67,98AD9A7A7085244D,9A306FFB64689E1C,9A333D5768FB5C72,9C4CB8D0C37FE3EB,9CDAFED8C987AD1A,9DE38DECC32B59DE,9ED6411F7FD02BEB,A052D2259198B40D,A51C09B92E9A7B53,A5B9A5C87728CCF3,A5C6C593A42DAAEC,A6550A5A14687E6C,ABE2FE64FD0AC83F,AD6A3720C20EB28A,AFDE1793A9299160,B0CE614AF710CC76,B1B93CA03CE68617,B1D51EA9EFC621D6,B2625E3D818FDB7A,B2C8EEBB939DEBCB,B4DD40F6EED09579,B50191644B7B9C66,B6D70EEA128E5801,B7053A15ADA1BB1C,B733B72D57717A7D,B819506B9D465953,B9CDB626B6A79196,BAB0930B4C6A7A9F,BAF0E8538C7162D7,BBD9965F4B08D526,BCEDF014F9911539,BDEE4EFC1DB696C3,BE0E030EC8520E5B,BF32DCCA315A132B,BFE4168CB8DBB03A,C105A9B524332D44,C111A678578577F5,C2D306291C134B23,C35F8C717744AE7D,C747243256D86381,C8538559F8982463,CC38AD0C92573775,CCA00A502D233F2E,CCB1F503570B86FF,CD864C35500378E9,CD8E7E03BAC7D5AB,CEFAB46AB92D8ADC,CEFEFB31C86B4C05,CFDBE1DF40BDE2B4,D14B0DB73B728FF9,D2F83915AD01655E,D4A5CF32F5DA6CF6,D53CECF0A5740001,D99AC7A43C444D8B,DA68475276CC1FA5,DB9C4E8B79F22E6B,DFCD72097F775B6A,E10E1B0A5F7A7714,E254F90CE174C4D6,E536778459B4F7D7,E7EC0FA1289D068E,E9BA26995D2CB229,EA416DF78323BC4E,EA5A06371B0C55CE,EA60FA2057669F17,EAEB5344E157156F,EBED5E557341340D,EC1CF6FDAF171CDC,EE073896447D8360,F01EB2BE7CA5D48E,F35E59F4ABA901C0,F51FB8723773133E,F5272BCCA257400C,F579563AA27E13C6,F5BCA40C67084B25,F97F8D6320DA660E,F9B2C19DC4ACEBEF,FAF085B433BA5FB1,FBBC7F220FCBA690,FC355568AEDE03D3,FC96670B646F894B,FCCF606640EC9A54,FDF922506D5063C5", ",") do
    X.EVENT_PEDS["0X" .. hx] = true
end
local CASH_VALUE = 500

-- Mercante sopravvissuto: merce e prezzi (in dollari, pagati in mazzette da 500)
local MERCHANT_STOCK = { { "crocchette", 12 }, { "munizioni", 30 }, { "kit", 15 }, { "bende", 25 }, { "medicine", 20 }, { "razione", 20 },
    { "acqua", 25 }, { "zaino", 6 }, { "borsone", 3 }, { "tanica", 15 }, { "stracci", 15 }, { "alcol", 12 }, { "nastro", 12 },
    { "rottami", 10 }, { "polvere", 6 }, { "attrezzi", 4 }, { "energetica", 8 } }
local PRICES: { [string]: number } = { crocchette = 800, munizioni = 1500, kit = 2500, bende = 500, medicine = 1000, razione = 1000,
    acqua = 500, zaino = 3000, borsone = 6000, tanica = 2000, stracci = 500, alcol = 500, nastro = 500,
    rottami = 500, polvere = 1500, attrezzi = 2500, energetica = 800 }
-- modelli di pedone per il mercante (dal catalogo pedoni di VISE, come Leonida Patrol)
local MERCHANT_MODELS = { "0xB46A7A512AEC747B", "0x22EAC394B6342FA6", "0xCDDD32EE706D9886", "0xA7B3C88937C4FF93", -- vise-validate: model-hash
    "0xBE87B459DB325423", "0x0ABF9989288B26DF" } -- vise-validate: model-hash

-- premio per chi resiste a un'orda: roba buona
local HORDE_REWARD = { { "munizioni", 30 }, { "kit", 15 }, { "medicine", 15 }, { "attrezzi", 10 }, { "razione", 10 },
    { "polvere", 10 } }

local BAG_LEVELS = { { w = 4, h = 3, nome = X.T("Tasche") }, { w = 6, h = 4, nome = X.T("Zaino") }, { w = 8, h = 5, nome = X.T("Borsone") } }

-- { oggetto, peso }; "-" = niente. Roba utile rara, soprattutto nelle auto e sugli zombie.
local LOOT = {
    shop = { { "-", 25 }, { "contanti", 3 }, { "acqua", 18 }, { "bibita", 18 }, { "snack", 20 }, { "scatoletta", 12 }, { "razione", 2 }, { "crocchette", 6 },
        { "medicine", 4 }, { "bende", 5 }, { "zaino", 2 }, { "stracci", 9 }, { "alcol", 6 }, { "nastro", 7 }, { "rottami", 2 },
        { "polvere", 1 }, { "acqua_sporca", 4 }, { "energetica", 3 } },
    gas = { { "-", 30 }, { "contanti", 2 }, { "acqua", 15 }, { "bibita", 20 }, { "snack", 22 }, { "scatoletta", 4 }, { "bende", 3 }, { "crocchette", 3 },
        { "munizioni", 1 }, { "tanica", 7 }, { "nastro", 7 }, { "stracci", 6 }, { "alcol", 2 }, { "tanica_vuota", 4 },
        { "rottami", 4 }, { "attrezzi", 3 }, { "acqua_sporca", 6 }, { "energetica", 4 } },
    bar = { { "-", 30 }, { "contanti", 2 }, { "bibita", 35 }, { "acqua", 15 }, { "snack", 15 }, { "scatoletta", 3 }, { "alcol", 12 },
        { "stracci", 5 }, { "acqua_sporca", 3 } },
    bank = { { "-", 15 }, { "contanti", 35 }, { "borsone", 30 }, { "zaino", 8 }, { "munizioni", 8 }, { "medicine", 10 }, { "kit", 5 },
        { "razione", 8 }, { "acqua", 10 } },
    car = { { "-", 70 }, { "contanti", 3 }, { "acqua", 6 }, { "bibita", 6 }, { "snack", 6 }, { "bende", 3 }, { "medicine", 2 },
        { "munizioni", 2 }, { "kit", 1 }, { "zaino", 2 }, { "borsone", 1 }, { "razione", 1 }, { "tanica", 3 }, { "stracci", 9 },
        { "nastro", 6 }, { "alcol", 2 }, { "tanica_vuota", 3 }, { "rottami", 9 }, { "polvere", 2 }, { "attrezzi", 2 }, { "acqua_sporca", 10 }, { "energetica", 2 }, { "crocchette", 2 } },
    body = { { "-", 65 }, { "contanti", 3 }, { "snack", 10 }, { "acqua", 7 }, { "bibita", 7 }, { "bende", 4 }, { "medicine", 4 },
        { "munizioni", 2 }, { "stracci", 14 }, { "rottami", 3 }, { "polvere", 1 }, { "acqua_sporca", 8 } },
}
local ROLLS = { shop = { 2, 3 }, gas = { 1, 3 }, bar = { 1, 2 }, bank = { 2, 3 }, car = { 1, 2 }, body = { 1, 1 } }
local KIND_NAME = { shop = X.T("Negozio"), gas = X.T("Distributore"), bar = X.T("Bar"), bank = X.T("Banca") }

-- comandi del gioco spenti mentre la borsa e' aperta (elenco del kit VISE ui_kit_game, 1.0.2.1)
local BLOCK_BAG: { number } = {
    0x4CF871D0, 0x0F39B3D4, 0x972F8D1E, 0xE8342FF2, 0x580C4473, 0xF1301666, 0xAC4BD4F1, 0xD9D0E1C0, 0x8FFC75D6,
    0xCEFD9220, 0x07CE1E61, 0xF84FA74F, 0xB2F377E8, 0xE30CD707, 0xDE794E3E, 0xDB096B85, 0x06052D11, 0x7DCA9C75,
    0xB73BCA77, 0xF19BE385, 0x9469BE68, 0xCEE12B50, 0xD0842EDF, 0xF78D7337, 0x7F8D09B8, 0x9959A6F0, 0xF8982F00,
    0xF63A17F9, 0x26A18F47, 0x09A92B8B, 0xF6BB7378, 0x424BD2D2, 0xFEFAB9B4, 0x63A0D258, 0x65D24C98, 0x22E0F7E7,
    0x9785CE13, 0x889A626F, 0x4D8FB4C1, 0xFDA83190,
    -- D-pad: mostra HUD (vita, bussola) e radar (joaat dei nomi INPUT_REVEAL_HUD, INPUT_EXPAND_RADAR,
    -- INPUT_SIMPLE_RADAR, INPUT_REGULAR_RADAR del gioco)
    0xCF8A4ECA, 0xCF0B11DE, 0x5FEF1B6D, 0x51AA7A35,
}
-- spenti sempre a mod accesa: telefono, modo radar, ruota personaggi, info, HUD speciale (il D-pad del gioco)
-- + copertura (RB): RB serve per la borsa (RB + D-pad giu')
-- ruota dei personaggi (D-pad destro tenuto): la apre il gioco leggendo il pad per conto suo, quindi non si puo'
-- spegnere. Si spengono pero' i tasti dentro la ruota (Y chiama, X messaggio, A/levetta per cambiare personaggio):
-- i comandi dei menu del gioco nelle tre famiglie (GAME_MENU_*, SCRIPT_PAD_*, FRONTEND_*, elenco del kit VISE
-- ui_kit_game) + ruota, menu a ruota, abilita', uso rapido e il movimento. Solo dopo 0.15 s di D-pad destro tenuto,
-- cosi' un tocco nei menu del gioco resta normale.
X.WHEEL_KILL = {
    0x972F8D1E, 0xAC4BD4F1, 0xCEE12B50, 0xC1989F95, 0x4D8FB4C1, 0xFDA83190,
    0x911CB09E, 0x0DC15ADD, 0x6319DB71, 0x4403F97F, 0xB1DA5574, 0x05CA7C52,
    0xAD7FCC5B, 0x1AF81D9E, 0xA65EBAB4, 0x65F9EC5B, 0x82A9B758, 0xDEB34313,
    0x43DBF61F, 0x37933367, 0xC7B5340A, 0x308588E6, 0x22A3B800, 0x156F7119,
    0xFBD7B3E6, 0xA4DB0458, 0x6DB8C62F, 0xD596CFB0, 0x771D6E13, 0x7C0162C0,
    0xCBD5B26E, 0xE624C062, 0xE885EF16, 0x110AD1D2, 0x91E9231C, 0x17BEC168,
}
local BLOCK_ALWAYS: { number } = { 0x4CF871D0, 0x0F39B3D4, 0x972F8D1E, 0xE8342FF2, 0x580C4473, 0xDE794E3E }
-- interagisci / contesto (elenco del kit VISE ui_kit_game): spenti vicino ai market
-- interagisci, contesto, parla (NON "sali sul veicolo": l'auto parcheggiata davanti al market deve restare usabile)
local SHOP_BLOCK: { number } = { 0xF6BB7378, 0x424BD2D2, 0xB73BCA77, 0xF19BE385, 0x7DCA9C75 }
local SHOP_ZONE = 35.0

local RELATIONSHIP_REASON = 0xC401B1A5 -- motivo predefinito del gioco per _SET_RELATIONSHIP_VALUE
local GROUP_PLAYER = 0x6F0783F5         -- gruppo relazione del giocatore (verificato, vise_helpers)
local REL_RESPECT, REL_HATE = 1, 5
-- attributi di combattimento (numerazione GTA V): 5 combatte anche disarmato contro armati, 46 combatte sempre,
-- 58 non scappa dal combattimento
local COMBAT_ATTRS = { 5, 46, 58 }

---------------------------------------------------------------------------------------------------
-- Stato
---------------------------------------------------------------------------------------------------
local S: any = {
    on = false, want_on = nil, show_hud = true,
    ammo_seen = {}, -- [tipo di munizione] = colpi che avevi (per bloccare quelle gratis)
    hunger = 100.0, thirst = 100.0,
    zombies = {}, alive_n = 0, kills = 0,
    scan_t = 0.0, veh_t = 0.0, target_t = 0.0, upd_t = 0.0, starve_t = 0.0, save_t = 0.0, menu_t = 0.0,
    weather_t = 0.0, weather_i = 1,
    clock = 0.0, survived = 0.0, best = 0.0,
    was_dead = false,
    toasts = {},
    health = 0, max_health = 0,
    night = false,
    fatigue = 0.0,
    horde = nil,
    horde_next = nil,
    siege = nil,
    siege_next = 0.0,
    ai_off = {},
    human_check = true,
    -- borsa
    bag = { level = 1, items = {} },
    open = false, open_req = nil, close_block = 0.0,
    box = nil, panel = "bag", cx = 0, cy = 0, held = nil, rep = {},
    -- saccheggio
    cars = {}, shops = {}, trunk_was_open = {},
    target = nil, spot_hint = nil,
    prompt_id = nil, prompt_key = nil,
    pending = {},
    reset_armed = 0.0,
    -- cose del gioco da rimettere a posto
    saved_max_wanted = nil,
    rel_floor = nil, rel_fixed = 0,
    zgroup = nil,          -- gruppo relazione degli zombie
    time_i = 3,            -- indice in TIME_CHOICES: ora normale, il tempo scorre da solo
    merchant = { phase = "idle", next_t = 60.0 }, -- mercante sopravvissuto
    merch_t = 0.0,
    in_shop_zone = false,
    regen_t = 0.0,
    last_hp = nil,         -- salute del frame prima (per annullare le cure dei market)
    heal_ok_t = 0.0,       -- per un attimo dopo un nostro oggetto la cura e' lecita
    shop_heals = 0,
    saved_clock = nil,     -- ora del gioco prima dell'accensione
    bo = { on = false, next_t = 0.0, end_t = 0.0, flick = nil }, -- blackout
    auto_wait = nil,       -- secondi di gioco pronto prima della riaccensione automatica
    clock_t = 0.0,
    hp_floor = nil,        -- salute sotto cui si muore (misurata alla prima morte)
    -- auto personale: il suo bagagliaio e' un deposito che resta anche quando muori
    my_car = nil,          -- handle in questa partita
    my_car_model = nil,    -- modello (stringa "0x...") per riconoscerla anche dopo
    stash = { name = X.T("Il tuo bagagliaio"), w = 8, h = 6, items = {} },
    locker = { name = X.T("Armadietto del rifugio"), w = 10, h = 6, items = {} },
    safe = nil,            -- rifugio registrato { x, y, z, interior }
    safe_blip = nil,
    in_safe = false, resting = false,
    rest_t = 0.0,
    interior = 0,          -- interno in cui sei (0 = fuori)
    interior_logs = 0,
    loud_t = -999.0,       -- ultimo rumore forte (sparo, urlatore)
    shot_t = -999.0, horn_t = -999.0, loud_toast_t = -999.0, scream_toast_t = -999.0,
    shot_logs = 0,
    craft_i = 1,
    fuel = {},             -- [auto] = { orig = livello di prima } (solo a mod accesa)
    fuel_t = 0.0,
    fuel_now = nil,        -- benzina dell'auto che guidi (0..1) per il pannello
    fuel_logs = 0,
    mycar_fuel = nil,
    temper = {},           -- temperamento (la "reputazione" della storia) per personaggio: { hash, name, start }
    hp_logged = false,
}
local nearby_out = buffer.create(8)

---------------------------------------------------------------------------------------------------
-- Utilita'
---------------------------------------------------------------------------------------------------
local function log(msg: string)
    vise.log("leonida_zombie: " .. msg)
end

local function toast(msg: string)
    table.insert(S.toasts, { msg, S.clock })
    if #S.toasts > 3 then
        table.remove(S.toasts, 1)
    end
    log(msg)
end

local function call(name: string, sig: string, ...: any): (boolean, any, any, any)
    local ok, a, b, c = pcall(vise.native.call, name, sig, ...)
    if not ok then
        return false, nil, nil, nil
    end
    return true, a, b, c
end

-- native meno sicure: il gruppo si spegne per la sessione al primo errore
local function ai(group: string, name: string, sig: string, ...: any): (boolean, any)
    if S.ai_off[group] then
        return false, nil
    end
    local ok, res = pcall(vise.native.call, name, sig, ...)
    if not ok then
        S.ai_off[group] = true
        log("gruppo '" .. group .. "' spento per questa sessione: " .. name .. ": " .. tostring(res))
        return false, nil
    end
    return true, res
end

local function valid(h: any): boolean
    if type(h) ~= "string" or not vise.native.handle_valid(h) then
        return false
    end
    local ok, exists = call("ENTITY::DOES_ENTITY_EXIST", "h->b", h)
    return ok and exists == true
end

local function player_ped(): string?
    local ok, ped = call("PLAYER::PLAYER_PED_ID", "->h")
    if ok and vise.native.handle_valid(ped) then
        return ped
    end
    return nil
end

local function pos(h: string): (number?, number?, number?)
    local ok, x, y, z = call("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h, true)
    if ok and type(x) == "number" then
        return x, y, z
    end
    return nil, nil, nil
end

local function dist3(ax: number, ay: number, az: number, bx: number, by: number, bz: number): number
    local dx, dy, dz = ax - bx, ay - by, az - bz
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function is_dead(ped: string): boolean
    local ok, dead = call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", ped, true)
    return ok and dead == true
end

-- in piedi e in grado di colpire: non in ragdoll, non incapacitato, non sdraiato (piu' basso del giocatore)
local function zombie_can_hit(ped: string, pz: number, mz: number): boolean
    local ok_r, rag = call("PED::IS_PED_RAGDOLL", "h->b", ped)
    if ok_r and rag == true then
        return false
    end
    local ok_i, inc = ai("incap", "PED::IS_PED_INCAPACITATED", "h->b", ped)
    if ok_i and inc == true then
        return false
    end
    return pz > mz - 0.6
end

-- morto davvero (non solo a terra ferito): una qualsiasi delle verifiche del gioco
local function zombie_dead(ped: string): boolean
    if is_dead(ped) then
        return true
    end
    local ok_e, dead = call("ENTITY::IS_ENTITY_DEAD", "h->b", ped)
    if ok_e and dead == true then
        return true
    end
    local ok_f, fatal = ai("fatal", "PED::IS_PED_FATALLY_INJURED", "h->b", ped)
    if ok_f and fatal == true then
        return true
    end
    local ok_h, hp = call("ENTITY::GET_ENTITY_HEALTH", "h->i32", ped)
    return ok_h and type(hp) == "number" and hp <= 0
end

local function vehicle_of(ped: string): string?
    local ok, veh = call("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
    if ok and valid(veh) then
        return veh
    end
    return nil
end

local function driver_of(veh: string): string?
    local ok, d = call("VEHICLE::GET_DRIVER_OF_VEHICLE", "h->h", veh)
    if ok and valid(d) then
        return d
    end
    return nil
end

local function clamp(v: number, lo: number, hi: number): number
    if v ~= v or v < lo then
        return lo
    end
    if v > hi then
        return hi
    end
    return v
end

local function set_health(ped: string, hp: number)
    call("ENTITY::SET_ENTITY_HEALTH", "h,i32,u64,u64,b,b->", ped, math.max(0, math.floor(hp)),
        "0x0000000000000000", "0x0000000000000000", false, false)
end

local function handle_buf(h: string): buffer
    local b = buffer.create(16)
    buffer.writestring(b, 0, h)
    return b
end

-- come Leonida Patrol: DELETE_PED / DELETE_VEHICLE, poi DELETE_ENTITY, poi la versione differita
local function delete_entity(h: string, kind: string)
    call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
    if kind == "veh" then
        pcall(vise.native.call, "VEHICLE::DELETE_VEHICLE", "buf->", handle_buf(h))
    else
        pcall(vise.native.call, "PED::DELETE_PED", "buf->", handle_buf(h))
    end
    if valid(h) then
        pcall(vise.native.call, "ENTITY::DELETE_ENTITY", "buf->", handle_buf(h))
    end
    if valid(h) then
        pcall(vise.native.call, "ENTITY::_DELETE_ENTITY_DEFERRED", "h->", h)
    end
end

local function fmt_time(sec: number): string
    local m = math.floor(sec / 60)
    if m >= 60 then
        return string.format(X.T("%dh %02dm"), math.floor(m / 60), m % 60)
    end
    return string.format(X.T("%dm %02ds"), m, math.floor(sec % 60))
end

-- generatore Park-Miller (come Leonida Patrol): math.random non e' garantito nel sandbox
local rng_state = 20261214
local function rand(): number
    rng_state = (rng_state * 16807) % 2147483647
    return (rng_state - 1) / 2147483646
end
local function rand_int(lo: number, hi: number): number
    return lo + math.floor(rand() * (hi - lo + 1))
end

local function pick_weighted(list: { any }): string
    local total = 0
    for _, e in list do
        total += e[2]
    end
    local r = rand() * total
    for _, e in list do
        r -= e[2]
        if r <= 0 then
            return e[1]
        end
    end
    return list[1][1]
end

-- entita' vicine (stesso metodo di Leonida Patrol); kind 1 = pedoni, 2 = veicoli
local nearby_broken: { [string]: boolean } = {}
local function nearby(me: string, native: string, sig: string, want_kind: number, ...: any): { string }
    local list: { string } = {}
    if nearby_broken[native] then
        return list
    end
    buffer.fill(nearby_out, 0, 0)
    local ok, err = pcall(vise.native.call, native, sig, me, nearby_out, ...)
    if not ok then
        nearby_broken[native] = true
        log(native .. " non disponibile in questa sessione: " .. tostring(err))
        return list
    end
    local lo, hi = buffer.readu32(nearby_out, 0), buffer.readu32(nearby_out, 4)
    local addr = hi * 4294967296 + lo
    if addr < 65536 then
        return list
    end
    local mem = vise.memory.read(addr, 1024) or vise.memory.read(addr, 256)
    if mem == nil then
        return list
    end
    local seen: { [string]: boolean } = {}
    local off = 0
    while off + 16 <= buffer.len(mem) do
        local h = buffer.readstring(mem, off, 16)
        if h ~= me and not seen[h] and vise.native.handle_valid(h) then
            seen[h] = true
            local ok_e, exists = pcall(vise.native.call, "ENTITY::DOES_ENTITY_EXIST", "h->b", h)
            if ok_e and exists == true then
                local ok_t, kind = pcall(vise.native.call, "ENTITY::GET_ENTITY_TYPE", "h->u32", h)
                if ok_t and kind == want_kind then
                    table.insert(list, h)
                end
            end
        end
        off += 8
    end
    return list
end

local function nearby_peds(me: string): { string }
    return nearby(me, "PED::GET_PED_NEARBY_PEDS", "h,buf,i32->", 1, -1)
end

local function nearby_vehicles(me: string): { string }
    return nearby(me, "PED::GET_PED_NEARBY_VEHICLES", "h,buf->", 2)
end

-- nil = non si sa (native spenta)
local function is_human(ped: string): boolean?
    if not S.human_check then
        return nil
    end
    local ok, human = pcall(vise.native.call, "PED::IS_PED_HUMAN", "h->b", ped)
    if not ok then
        S.human_check = false
        log("controllo umano/animale non disponibile: " .. tostring(human))
        return nil
    end
    return human == true
end

-- compagni (Lucia che ti accompagna), personaggi di missione e chi e' nel tuo gruppo: mai zombie
local GROUP_COMPANION = 0x880E50D5
-- al buio ne escono di piu', e dopo uno sparo forte arrivano anche da lontano
local function zombie_cap(): number
    -- il numero scelto nel menu e' un tetto vero: notte, blackout e spari rendono gli zombie piu' svegli e
    -- aggressivi, ma non ne aggiungono. Solo l'orda (15, o di piu' se ne hai scelti di piu') e il covo di un
    -- incarico (+8, finche' combatti li') possono superarlo.
    local cap = C.MAX_ZOMBIES
    if S.quest ~= nil and S.quest.fight ~= nil and S.quest.fight.started then
        cap += 8
    end
    if S.horde ~= nil and S.horde.phase == "on" then
        cap = math.max(C.MAX_ZOMBIES, C.HORDE_MAX)
    end
    return math.min(40, cap)
end

-- densita' dei pedoni da far nascere (notte e orde ne fanno nascere di piu')
function X.density(): number
    local d = C.PED_DENSITY
    if S.night and C.NIGHT_HARD then
        d *= C.NIGHT_DENSITY
    end
    if (S.horde ~= nil and S.horde.phase == "on") or S.siege ~= nil then
        d *= C.HORDE_DENSITY
    end
    return clamp(d, 0, 1)
end

-- distanza (in piano) dal rifugio; enorme se non c'e'
function X.safe_dist(x: number, y: number): number
    local sf = S.safe
    if sf == nil then
        return math.huge
    end
    return math.sqrt((sf.x - x) ^ 2 + (sf.y - y) ^ 2)
end

local FRIENDS: { [string]: boolean } = {}
-- compagni veri (Lucia che ti accompagna, il tuo gruppo): mai toccati
function X.is_companion(ped: string, me: string): boolean
    if FRIENDS[ped] then
        return true
    end
    local okg, grp = call("PED::GET_PED_RELATIONSHIP_GROUP_HASH", "h->u32", ped)
    if okg and (grp == GROUP_PLAYER or grp == GROUP_COMPANION) then
        return true
    end
    local okp, pg = call("PED::GET_PED_GROUP_INDEX", "h->h", me)
    if okp and vise.native.handle_valid(pg) then
        local okin, member = ai("groupmember", "PED::IS_PED_GROUP_MEMBER", "h,h,b->b", ped, pg, false)
        if okin and member == true then
            return true
        end
    end
    return false
end

-- pedoni da togliere anche se il gioco li protegge: quelli degli eventi casuali e la polizia
function X.cleanup_kind(ped: string, me: string): string?
    if X.is_companion(ped, me) then
        return nil
    end
    local okm, m = call("ENTITY::GET_ENTITY_MODEL", "h->u64", ped)
    if okm and type(m) == "string" and X.EVENT_PEDS[string.upper(m)] then
        return "evento"
    end
    local okc, cop = call("PED::_IS_PED_A_COP", "h->b", ped)
    if okc and cop == true then
        return "polizia"
    end
    return nil
end

local function is_friend(ped: string, me: string): boolean
    if FRIENDS[ped] then
        return true
    end
    local okg, grp = call("PED::GET_PED_RELATIONSHIP_GROUP_HASH", "h->u32", ped)
    if okg and (grp == GROUP_PLAYER or grp == GROUP_COMPANION) then
        return true
    end
    local okm, mission = ai("mission", "ENTITY::IS_ENTITY_A_MISSION_ENTITY", "h->b", ped)
    if okm and mission == true and ped ~= S.merchant.ped and S.zombies[ped] == nil then
        return true
    end
    local okp, pg = call("PED::GET_PED_GROUP_INDEX", "h->h", me)
    if okp and vise.native.handle_valid(pg) then
        local okin, member = ai("groupmember", "PED::IS_PED_GROUP_MEMBER", "h,h,b->b", ped, pg, false)
        if okin and member == true then
            return true
        end
    end
    return false
end

local function is_cop(ped: string): boolean
    local ok, cop = call("PED::_IS_PED_A_COP", "h->b", ped)
    return ok and cop == true
end

---------------------------------------------------------------------------------------------------
-- Griglie (borsa e contenitori): { w, h, items = { { id, x, y, r } } }
---------------------------------------------------------------------------------------------------
local function size_of(it: any): (number, number)
    local d = ITEMS[it.id]
    if it.r then
        return d.h, d.w
    end
    return d.w, d.h
end

local function item_at(g: any, x: number, y: number): any
    for _, it in g.items do
        local w, h = size_of(it)
        if x >= it.x and x < it.x + w and y >= it.y and y < it.y + h then
            return it
        end
    end
    return nil
end

local function fits(g: any, w: number, h: number, x: number, y: number, ignore: any): boolean
    if x < 0 or y < 0 or x + w > g.w or y + h > g.h then
        return false
    end
    for _, it in g.items do
        if it ~= ignore then
            local iw, ih = size_of(it)
            if x < it.x + iw and it.x < x + w and y < it.y + ih and it.y < y + h then
                return false
            end
        end
    end
    return true
end

local function remove_item(g: any, it: any)
    local at = table.find(g.items, it)
    if at ~= nil then
        table.remove(g.items, at)
    end
end

-- pile: quanti pezzi in una casella (n assente = 1) e quanti ce ne stanno
function X.qty(it: any): number
    return it.n or 1
end

function X.stack_max(id: string): number
    return ITEMS[id].stack or 1
end

-- toglie un pezzo (l'ultimo pezzo toglie la casella)
function X.take_one(g: any, it: any)
    if X.qty(it) > 1 then
        it.n = X.qty(it) - 1
    else
        remove_item(g, it)
    end
end

local function auto_place(g: any, id: string): boolean
    local d = ITEMS[id]
    -- prima si aggiunge a una pila che ha ancora posto
    local cap = d.stack or 1
    if cap > 1 then
        for _, it in g.items do
            if it.id == id and X.qty(it) < cap then
                it.n = X.qty(it) + 1
                return true
            end
        end
    end
    for _, r in { false, true } do
        local w, h = if r then d.h else d.w, if r then d.w else d.h
        if not r or d.w ~= d.h then
            for y = 0, g.h - h do
                for x = 0, g.w - w do
                    if fits(g, w, h, x, y, nil) then
                        table.insert(g.items, { id = id, x = x, y = y, r = r })
                        return true
                    end
                end
            end
        end
    end
    return false
end

-- mette `n` pezzi (impilati dove si puo'); ritorna quanti ci sono stati
function X.place_units(g: any, id: string, n: number): number
    local done = 0
    for _ = 1, n do
        if not auto_place(g, id) then
            break
        end
        done += 1
    end
    return done
end

local function bag_grid(): any
    local lv = BAG_LEVELS[S.bag.level] or BAG_LEVELS[1]
    return { w = lv.w, h = lv.h, items = S.bag.items }
end

local function new_box(name: string, kind: string): any
    local g = { name = name, w = 6, h = 4, items = {} }
    local r = ROLLS[kind] or { 1, 2 }
    for _ = 1, rand_int(r[1], r[2]) do
        local id = pick_weighted(LOOT[kind])
        if id ~= "-" then
            auto_place(g, id)
        end
    end
    return g
end

local function upgrade_bag(level: number): boolean
    if level <= S.bag.level then
        return false
    end
    local old = S.bag.items
    table.sort(old, function(a, b)
        local da, db = ITEMS[a.id], ITEMS[b.id]
        return da.w * da.h > db.w * db.h
    end)
    S.bag.level = level
    S.bag.items = {}
    local g = bag_grid()
    local lost = 0
    for _, it in old do
        lost += X.qty(it) - X.place_units(g, it.id, X.qty(it))
    end
    S.bag.items = g.items
    toast(X.T("Ora hai: ") .. BAG_LEVELS[level].nome .. string.format(X.T(" (%dx%d)"), BAG_LEVELS[level].w, BAG_LEVELS[level].h)
        .. (if lost > 0 then string.format(X.T(", %d oggetti non ci stavano"), lost) else ""))
    return true
end

local function new_bag()
    S.bag = { level = 1, items = {} }
    local g = bag_grid()
    auto_place(g, "acqua")
    auto_place(g, "snack")
    auto_place(g, "bende")
    S.bag.items = g.items
end

---------------------------------------------------------------------------------------------------
-- Punti di saccheggio dei posti (lista di Leonida Patrol)
---------------------------------------------------------------------------------------------------
-- Negozi, distributori, bar e banche: coordinate dal catalogo POI di VISE (vise-menu world_poi_catalog, la stessa
-- lista che usa Leonida Patrol), copiate qui perche' VISE rifiuta il require di quel modulo da questo script.
-- Formato: tipo|x|y|z|nome separati da ";" (s = negozio, g = distributore, b = bar, k = banca). Letto al secondo tick.
local PLACES_DATA = [==[s|-420|1621|5|247 - Bayside;s|-1798|2702|19|247 - Belville;s|-897|106|13|247 - Downtown;s|-3374|-3374|13|247 - Emerald Springs;s|-2000|-5353|9|247 - Key Lento;s|-1426|6359|99|247 - Millport;s|1801|311|5|247 - Ocean Beach;s|-305|4237|6|247 - Waning Sands;s|937|2906|7|247 - Washington Beach;s|-4487|224|11|247 - West Vice-Dale County;s|-1236|2896|11|A Better You;s|1945|1315|4|A&L Surf Mart;s|-1019|1429|5|Aline's Thrift Store;s|-5282|3577|65|Alpha Convenience Store - Gellhorn;s|-1204|-1750|4|Au Courant;s|-6366|2774|11|Bargain World;s|-3205|-6681|8|Barnacle Beauties;s|-6423|-6346|3|Barrage Gun Supply;s|-307|45|3|Basic Beach - Ocean Beach;s|-2811|756|4|Bellissima Hair Salon;s|-3298|4243|32|Biff's Gun Supply;s|-2324|-3397|10|Big Shots;s|-2578|1372|9|Black Eagle;s|-1100|1204|6|Blessed Food Market;s|-4850|-3374|4|Bunch Farms Country Store;s|-2777|4335|24|Captain Starlings Barber Shop;s|-2143|-5533|6|Chuck's Tackle & Shot;s|-300|1808|9|Clip & Fade;s|-278|-44|3|Coquina Box;s|-628|1191|18|Crosstown Cutz;s|-1835|374|4|Delgado & Sons;s|-2767|769|4|Discount Sunglasses;s|-384|1808|3|Dr Froogal;s|-1009|1490|5|Drip Drops;s|-6344|2744|13|Eager Beaver Express;s|-265|-528|22|El Jardin;s|-3993|2124|6|Emerald Springs Country Store;s|-1098|731|5|Emilio's Auto Center Food Store;s|-1215|1133|12|Fabiola's Unisex Salon;s|-2427|-5886|8|Flip Flop House;s|1846|600|4|Gabriel Wexler;s|-6747|4041|4|Gellhorn Outfitters;s|-765|660|4|Globe Oil Food Center - Crosstown;s|-4836|-3368|4|Guns Aplenty!;s|-6934|182|16|Hair By Clair;s|-2613|-3592|10|Hamlet Thrift;s|-2574|-3051|12|Hamlet Traders;s|-889|888|4|Hugo's Quick-Mart;s|-264|1839|4|Iron & Oak;s|-1718|426|4|Jackson Firearms;s|1963|-317|128|Jagua Club Lounge;s|-2279|-5543|3|Key Lento Yard Sale;s|-2577|-3552|11|Kurt's Barber Shop;s|-1211|27|1|La Vaca Sabrosa;s|-2805|-6301|5|Leonida Key Lento Mini Mart;s|1984|1168|6|Leonida Point Champagne Bar;s|-4953|-3356|6|Lori Scott Hair & Beauty;s|1800|43|4|LTD Food Mart - Ocean Beach;s|-1209|129|1|Martez Empeños;s|-2553|-3368|9|Maximo Grill;s|1627|224|15|MID - Ocean Beach;s|1780|1349|4|MID - Ocean Beach;s|-154|4028|6|MID - Waning Sands;s|-2683|-6112|6|Nifty Threads Island Wear;s|-165|2184|6|Onyx Salon;s|1899|1620|6|Oomph!;s|-760|651|4|Pawn & Gun - Crosstown;s|-6347|3365|7|Pawn & Gun - Port Gellhorn;s|-6323|3285|6|Pearl House Hair Salon;s|-1793|-2463|6|Phil's Ammu-Nation;s|-6529|2959|5|Port Gellhorn Yard Sale;s|1675|1370|4|Prestige Firearms;s|-794|-278|4|Quick Picks Mini Mart;s|-3152|6972|139|Redshaw's General Store;s|-5566|-1448|41|Richardson Hunting Supplies;s|-1283|803|6|Rico's Convenience Store;s|-6859|297|13|Rogue Rag;s|-2750|918|4|RON Stop'N'Snack - Balsero;s|-2068|1145|7|RON Stop'N'Snack - Balsero;s|-1053|212|3|RON Stop'N'Snack - Little Cuba;s|-1980|177|3|RON Stop'N'Snack - Salton;s|-1707|-1772|6|RON Stop'N'Snack - Southside;s|-3151|6957|140|Rusty Willis Jr. Hunting Supplies;s|-1304|816|7|Salon Belle;s|-1060|151|3|Salon Pérez;s|-2567|-3402|13|Sara's Unisex Salon;s|-6536|3609|6|Sarena's Bargain Store;s|-579|-236|3|Señorita Co.;s|-280|51|3|Shiners Leonida - Downtown;s|-322|3960|7|Shiners Leonida - Waning Sands;s|275|512|4|Shiners Leonida - Waxman Island;s|-345|2098|5|Slinger - Decor District;s|-768|-282|3|Slinger - Downtown;s|1673|1343|3|Slinger - Ocean Beach;s|-1294|-1640|4|Slinger - Peacock Bay;s|-1756|-2422|10|Slinger - Southside;s|-892|-1033|8|Slinger - Tequesta;s|-343|1766|3|Stock 305;s|-548|-45|6|Suburban;s|-2018|2820|22|Tactical Outlet Guns;s|-1179|-1195|4|Tequesta Guns & Ammo;s|-2256|-5268|4|The Rusty Anchor;s|-2023|3900|35|The Thirsty Wolf;s|-234|2324|3|This / That - Decor District;s|1703|-145|4|This / That - Ocean Beach;s|1733|581|3|This / That - Ocean Beach;s|-240|3952|103|This / That - Waning Sands;s|-2793|792|4|Thongs of Praise;s|-3776|4914|19|Thrillbilly Mud Club Drinks Tent;s|-1211|84|1|Tropik Haze;s|-1125|6471|32|Trotman's Supermarket;s|-3764|2955|30|Tucker's Citrus Farms;s|-645|1174|3|Urban Legendz;s|-1008|1541|5|Vetiver Minimarket;s|-1365|-597|4|Vice City Firearms;s|-307|5|3|Vice Style;s|-1266|-1772|5|Wells Rosa;s|-6762|-96|9|Woodhatch;s|-1424|2523|16|Xero Food Mart - Belville;s|-3634|751|3|Xero Food Mart - Buckskin Swamp;s|-3560|834|7|Xero Food Mart - Buckskin Swamp;s|-701|1156|2|Xero Food Mart - Crosstown;s|-6228|-779|8|Xero Food Mart - Grassrivers;s|-4098|-2360|27|Xero Food Mart - Grassrivers;s|-622|1918|4|Xero Food Mart - La Perle;s|-1289|996|4|Xero Food Mart - Rockridge;s|-1572|-88|3|Xero Food Mart - Salton;s|-1674|-2187|5|Xero Food Mart - Southside;s|-6379|-6397|4|Xero Food Mart - Southwind;s|-1109|-888|3|Xero Food Mart - Tequesta;s|159|4041|4|Xero Food Mart - Waning Sands;s|-781|987|4|XYZ Market;s|-2838|830|4|Zotico's;s|1798|966|4|Black Spot Tattoo;s|-2744|4365|24|Blood Sugar Tattoo;s|-750|939|3|Cross My Heart Tattoos;s|-800|-298|3|Dominion Ink;s|-385|1842|3|Electric Fang Tattoo;s|-6396|3626|8|Freedom Tattoo;s|-1372|403|2|Hyper Ink;s|-1185|1130|5|Inkomplete Tattoo Co.;s|-2555|-3450|10|Layin' Ink;s|-2097|-5489|13|The Inked Mermaid;s|-1054|1394|5|Twa Ponya Tattoo;s|-6373|3845|18|Avery Pawn;s|1659|1341|6|Ayoka Jewelers;s|-288|2235|4|Blanc & Giroux;s|-1274|2860|15|Brilliant Cuts;s|-6426|3059|7|Buck's Jewelry & Pawn;s|1770|1021|5|Casa de Empeño;s|-2821|723|4|Crown Jewels;s|-1216|-1715|4|Donovan Banks & Co.;s|-1195|707|7|Dorado Pawn Shop;s|-777|901|4|Down Town Pawn;s|-1658|-2078|6|Ernesto's Pawn;s|-2546|-3624|10|Hamlet Pawn;s|-622|-183|5|ICEGEM Diamonds & Watches;s|-1760|-2209|5|Joyeria Empeños;s|-202|4058|7|Kowalski;s|1958|1341|4|Marshal's;s|-1453|-590|4|Pawn City;s|-629|1657|6|Pawn Stash;s|-305|171|4|Peacock;s|-915|-1037|8|Plush;s|-680|-100|5|Richardson Jewelry & Diamonds;s|1763|656|4|Rococo Rich;s|-334|2255|9|Roval Jewelry;s|-132|3963|6|Skala;s|-2787|759|4|The Jewelry Place;s|-1252|642|4|Vice City Gun & Pawn;s|-669|1174|4|Vice City Pawn;s|-6860|229|14|Victoria Lee Jeweler;s|-1161|1109|7|White Sand Jewelry Pawn;s|-1125|1324|6|Zenon's Pawn Shop;k|-6403|3913|18|Cash Flow;k|-1393|2803|20|Druthers State Bank;k|-1193|226|11|Fast Cash;k|-723|-180|3|Fleeca - Downtown;k|-2685|-6152|5|Fleeca - Key Lento;k|1680|57|3|Fleeca - Ocean Beach;k|1796|507|4|Fleeca - Ocean Beach;k|-1264|-1698|4|Fleeca - Peacock Bay;k|-943|-1105|3|Fleeca - Tequesta;k|-1726|-487|5|Fleeca - VCIA;k|1500|1812|6|Fleeca - Washington Beach;k|-6934|270|15|Gibson Brothers Bank;k|-347|1614|3|Lombank - Bayside;k|-586|-310|3|Lombank - Downtown;k|1410|354|4|Lombank - Ocean Beach;k|1655|33|3|Lombank - Ocean Beach;k|1745|1317|4|Lombank - Ocean Beach;k|-1318|-1803|4|Lombank - Peacock Bay;k|-1298|442|14|Payday Loans Store - Little Cuba;k|-1151|1010|8|Payday Loans Store - Rockridge;k|-1653|-2046|8|Payday Loans Store - Southside;k|-2235|-3261|12|Payline Loans 247;k|-2552|-3642|14|Quick Buck - Hamlet;k|-762|-228|3|ShoreFront - Downtown;k|1766|1145|4|ShoreFront - Ocean Beach;k|-1355|801|5|ShoreFront - Rockridge;k|-5055|-3273|5|ShoreFront - Watson Bay;k|-940|-1249|5|Sinfrontera National Bank;b|-2223|-3188|11|247 - Hamlet;b|-6362|3532|8|247 - Port Gellhorn;b|-6593|289|9|A-Roamer Wild Coffee;b|-2794|6756|119|A-Roamer Wild Coffee;b|1998|-314|132|Acai Dreams Balcony VIP Bar;b|1958|-329|132|Acai Dreams Rooftop Bar;b|1974|-306|132|Acai Dreams Rooftop Pool Bar;b|-3877|705|6|Adventure Golf Desk Deli;b|-223|-71|3|Adventure Golf Desk Deli;b|21|165|3|Aficiona Dough;b|-387|-1254|6|Akio Hotel Poolside Bar;b|2009|1785|8|Albany Hotel Outdoor Bar;b|1641|2382|4|Albany Hotel Poolside Bar;b|-418|866|3|Alderney Joe's - Bayside;b|-1980|157|3|Alderney Joe's - Salton;b|-206|4015|6|Alderney Joe's - Waning Sands;b|-1227|218|1|Aleja's Cafe;b|-5558|-1454|40|Aletha's Panaderia Y Cafeteria;b|-2839|763|4|Aletha's Panaderia Y Cafeteria;b|-6861|146|12|Alleyway Coffee;b|-798|2942|8|Alpha Convenience Store - Belville;b|1587|240|15|Alpha Sports - Ocean Beach;b|-3224|4262|30|Ambrosia Liquors;b|-2966|4636|25|Ambrosia Raceway Park Bar;b|-2462|4174|24|Anakala Sam's;b|-778|475|4|Annabelle Hotel Champagne Bar;b|-2762|769|4|Antonio Produce;b|-642|142|27|Arcadian Bar;b|-6331|3292|6|Asian Fusion;b|-942|1304|4|Aunt Zola's Soul Food;b|-658|-822|5|Aurum Condos Champagne Bar;b|-3244|4361|28|Bareback Bronc BBQ;b|2046|-263|5|Barra Rosa Drinks Stand;b|1669|-1651|4|Beach Club Cafe;b|1163|998|6|Beach Rose Apartments Poolside Bar;b|1203|840|7|Beach Rose Apartments Poolside Bar;b|-353|44|3|Bembe's Kitchen;b|-6409|367|8|Better Bread;b|257|550|7|Big City Coconuts - Waxman Island;b|-775|-573|3|Bimyou;b|-4098|2808|10|Black Bear Cafe;b|-26|71|3|Blazed Burgers;b|-1251|-1623|8|Blend Coffee House;b|-1176|-1732|4|Bodega De Mora;b|-4892|6649|104|Boiled Peanuts Stand;b|-4833|1894|12|Boiled Peanuts Stand;b|-4832|-3357|3|Boiled Peanuts Stand;b|-3772|4908|18|Boiled Peanuts Stand;b|-2959|-3255|10|Boiled Peanuts Stand;b|-2774|7325|71|Boiled Peanuts Stand;b|-1281|-1627|4|Bonds Bistro;b|1577|2597|3|Brandy Carmine Hotel Bar;b|-6808|197|14|Brewtiful Coffee Co. - Capri;b|-302|156|8|Brewtiful Coffee Co. - Downtown;b|44|-1659|7|Brodies Snack Bar - Catalan Key;b|-6865|544|2|Buck Creek Country Store;b|-1375|799|4|Bump & Grind Coffee;b|-281|171|3|Burger Shot - Downtown;b|1721|188|4|Burger Shot - Ocean Beach;b|1819|66|11|Básica Living Bar;b|1707|1120|4|Cafe Orquídea;b|1907|815|16|Calique Rooftop Bar;b|1934|830|16|Calique Rooftop Pool Bar;b|-1039|1590|5|Calypso's Crab House;b|-2800|4370|23|Cane Grocery;b|-7239|155|6|Capri Country Club Champagne Bar;b|-4872|-3430|7|Carla's Pantry;b|-5195|-3238|4|Cash's Crawfish;b|-274|282|7|Chacey's - Downtown;b|-2320|159|4|Chacey's - Salton;b|-1770|-2504|6|Chacey's - Southside;b|-6701|-117|8|Chang Thai & Sushi;b|-1246|1186|5|Chez Lovelie Restaurant;b|-2876|773|4|Chicha's Cuban Cafe;b|-6322|-6534|3|Chicky's Tiki Bar;b|-250|1783|3|Chido! - Stockyard;b|-4774|4433|15|Chihuahua Hotdogs - Balsero;b|-841|-61|3|Chihuahua Hotdogs - Downtown;b|-361|-154|3|Chihuahua Hotdogs - Downtown;b|-3553|-2989|2|Chihuahua Hotdogs - Grassrivers;b|-2179|-5749|5|Chihuahua Hotdogs - Key Lento;b|-1423|-1456|3|Chihuahua Hotdogs - Salton;b|-1604|-1948|4|Chihuahua Hotdogs - Southside;b|-2275|-3469|8|Chumbox Seafood;b|-6976|276|14|Coffee Bandstand;b|-854|75|14|Coffee Break Cafe & Deli;b|-974|1562|4|Conch King Outdoor Bar;b|-4111|-2474|22|Cone Castle;b|1729|1015|6|Corked Wine Bank;b|-361|1729|3|Courtyard Bar;b|-2758|-6368|21|Crastenburg Hotel Poolside Bar;b|1704|1244|5|Craw Mama!;b|1574|2483|4|Crimson Palms Champagne Bar;b|-5918|0|6|Crop Circles Donuts & Coffee;b|-387|324|3|Crust Fund - Downtown;b|-254|1828|3|Crust Fund - Stockyard;b|2084|1373|6|Crystal Beach Club Outdoor Bar;b|-2786|736|4|Cuban Food Counter;b|-1506|-597|3|Dave's Pit Stop;b|1877|854|4|De'Luge Swimwear;b|-6379|3579|8|Delights Cabaret Bar;b|-5709|4238|25|Dicken Buns;b|-6405|2781|11|Dirt Merchants;b|-1988|-2161|6|Discount Liquors;b|2083|1121|6|Doigt d'Or Champagne Bar;b|-812|-244|3|Down Time Café;b|-5229|3530|65|Drive-Thru Speaker;b|-4389|229|11|Drive-Thru Speaker;b|-4240|7197|66|Drive-Thru Speaker;b|-2770|4130|24|Drive-Thru Speaker;b|-1382|6444|39|Drive-Thru Speaker;b|-1328|512|3|Drive-Thru Speaker;b|-1|4218|5|Drive-Thru Speaker;b|-211|426|11|Dunk's Bar;b|-662|1218|4|Dutch Courage;b|-2651|-4659|3|Déjà Brew Coffee;b|-270|1108|3|Déjà Brew Coffee;b|1966|1081|7|Eden Grove;b|1470|1339|43|Effluvia;b|-1182|11|1|El Rincon Notorio Restaurant;b|-2883|759|4|Elena's Fruit Market;b|-5766|6620|16|Emerald Springs Country Store Gas;b|1581|221|15|Endzone - Ocean Beach;b|-187|380|27|Eris;b|1731|-145|4|Fate's Brew;b|-6934|369|12|Ferruccio Tucci - Capri;b|-253|2212|3|Ferruccio Tucci - Decor District;b|1585|1310|3|Ferruccio Tucci - Ocean Beach;b|1858|689|5|Ferruccio Tucci - Ocean Beach;b|-181|4048|7|Ferruccio Tucci - Waning Sands;b|1794|-490|3|Fin & Farm Bar;b|-519|-142|3|Flavors Bar;b|-2827|741|4|Flea Market BBQ Stand;b|-2799|690|4|Flea Market Fruit Stalls;b|-1210|-1217|4|Frank's Waffles;b|-335|1735|3|Fresco;b|-2835|564|4|Fresh Mexican Food;b|-1092|-1382|4|Full Plate Brasserie Bar;b|-162|618|3|Future Leonida Art Museum Bar;b|-498|688|4|Galina Ballet Opera House Deli;b|-270|906|35|Gemini Tower Champagne Bar;b|-990|-1020|3|Gino's Nitrogen Ice Cream;b|-1071|-1317|4|Glamis Hotel Rooftop Bar;b|-2823|-3421|4|Globe Oil Food Center - Hamlet;b|2094|1041|4|Golden Sands Poolside Bar;b|-2667|-4725|3|Grassrivers Cafe & Deli;b|-6574|3760|7|Grill Seekers Bar & Grill;b|1743|-145|4|Grubbies;b|1877|892|17|Hamilton Hotel Rooftop Bar;b|-6190|4528|16|Hank's Waffles;b|1383|241|68|Harrison Harbor Rooftop Bar;b|1268|594|96|Haymarket Champagne Bar;b|-1321|2895|11|Health, Self & Happiness;b|-2879|825|4|Hernandez Produce;b|1961|1856|6|High Tide Hotel Poolside Bar;b|-1154|-1995|89|High Tide Hotel Restaurant;b|1964|1875|28|High Tide Hotel Rooftop Bar;b|-4766|2481|17|Hollow Earth Stall;b|-3146|4048|26|Home Bar;b|-1932|7134|33|Home Grown Produce;b|1416|1259|3|Homeslice - Ocean Beach;b|1734|1049|5|Homeslice - Ocean Beach;b|-331|860|21|Hotel Bello Champagne Bar;b|1671|1861|4|Hotel Sapphire Lounge Bar;b|1738|1833|3|Hotel Sapphire Poolside Bar;b|1820|1591|6|Hotel Valetta Poolside Bar;b|-340|3750|9|Ice Cream Cafe;b|-695|1204|4|Jack of Hearts Bar;b|-691|1224|4|Jack of Hearts Bar;b|-2818|4487|25|Jackson's Tire Co.;b|-1102|6479|31|Jacob's Tavern;b|-209|449|15|Jagua Club Lounge;b|-6830|256|12|Janet's Bakery;b|1937|-268|13|Janus Bar;b|-2028|-5645|4|Jeb's Snack Bar;b|-938|1553|4|Jeudy's Restaurant;b|-5145|-3186|4|Jim's Mini Mart;b|2134|-35|3|Juice Hut - Ocean Beach;b|-5729|4242|26|Juice Stall;b|-2662|-6096|4|Key Lento Candy;b|-4135|1009|5|Kowaachobee Cafe & Bar;b|-7096|110|8|La Costa Poolside Bar;b|-3303|-6588|11|La Medusa;b|-1561|4380|26|La Parrilla Cubana;b|2124|316|8|La Sombrilla - Ocean Beach;b|-384|-562|26|La Terraza Bar;b|1948|2025|2|La Villette Poolside Bar;b|754|2343|8|Leaf Links Champagne Bar;b|-5174|6900|39|Lennie's Diner;b|-3272|-2961|9|Leonida Truck Stop;b|1550|1263|3|Lickety Split;b|-1300|-403|4|Liquor Store;b|-17|98|3|Lizzy's Glizzies;b|-3198|4263|31|Lola's Cantina;b|-1221|-1812|4|Los Bollos - Peacock Bay;b|-1162|-1192|3|Los Bollos - Tequesta;b|-481|1790|3|Lot6;b|-2589|-3051|11|LTD Food Mart - Hamlet;b|1548|-183|4|Lucciano's;b|-721|-205|3|Mamma Cita's Cafe - Downtown;b|-529|-448|4|Mamma Cita's Cafe - Downtown;b|-937|-987|3|Mamma Cita's Cafe - Tequesta;b|-1901|-5500|3|Manatee's Rest;b|-3087|4308|26|Marbles - Ambrosia;b|-283|94|4|Marbles - Downtown;b|-1993|-5336|7|Marbles - Key Lento;b|-1281|-808|4|Marbles - Salton;b|-4412|241|11|Marbles - West Vice-Dale County;b|-2596|-3180|11|Mariana's Caféteria;b|-2752|695|4|Mariposa Bar;b|-3586|-2911|3|Marshland Burger Shack;b|1676|1322|3|Marzoli Italian Cafe;b|1917|-500|5|Merry Berry;b|-6798|372|10|Mezzasega Espresso - Capri;b|1593|1314|3|Mezzasega Espresso - Ocean Beach;b|-899|-1087|8|Mezzasega Espresso - Tequesta;b|-205|3976|6|Mezzasega Espresso - Waning Sands;b|-204|-86|8|Milk King - Downtown;b|1630|303|3|Milk King - Ocean Beach;b|1822|1349|4|Milk King - Ocean Beach;b|1922|-175|2|Milk King - Ocean Beach;b|-1265|-1654|8|Milk King - Peacock Bay;b|-181|4007|6|Milk King - Waning Sands;b|421|-1959|6|Mojito Mae's;b|-184|-1221|17|Monezza Heights Deck Bar;b|-4989|-3596|3|Nate's Bar;b|-893|-797|23|Neo Paloma Rooftop Bar;b|-684|479|4|NINE1NINE Bar;b|-680|489|8|NINE1NINE Bar;b|-6892|273|18|Nola - Capri;b|-244|2176|3|Nola - Decor District;b|-1303|-1634|8|Nola - Peacock Bay;b|2073|968|56|Ocean Bay Apartments Rooftop Bar;b|1677|392|4|Ocean Beach Liquor;b|1950|635|4|Ocean View Poolside Bar;b|1958|668|21|Ocean View Rooftop Bar;b|2015|28|4|Ocean View Rooftop Bar;b|-3083|-6527|5|One Stop Liquor - Key Lento;b|1776|1394|4|One Stop Liquor - Ocean Beach;b|1777|1777|5|One Stop Liquor - Ocean Beach;b|-1070|1265|6|Palmis Liquor;b|-4092|-3088|6|Paradise RV Park Bar;b|-3351|5342|45|Paradise Wines Vineyard Bar;b|-1778|-82|3|Park N Glow;b|-1373|2876|11|Peewees - Belville;b|-161|-67|4|Peewees - Downtown;b|-1338|528|2|Peewees - Rockridge;b|-1656|-2370|6|Peewees - Southside;b|-381|1537|3|Perkins Deli;b|-247|1800|3|Pith Heads;b|-601|680|3|Pizza Pete;b|1497|856|5|Plantfaced Vegan Burgers;b|-6335|3494|7|Po' Co Po'Boys;b|-217|-40|4|Pollo Diablo - Downtown;b|-2349|-3265|12|Pollo Diablo - Hamlet;b|-1388|6437|43|Pollo Diablo - Millport;b|1641|276|4|Pollo Diablo - Ocean Beach;b|-1625|-494|4|Pollo Diablo - VCIA;b|-4931|-3427|1|Poppers Convenience Store;b|1836|-262|168|Positano Towers Champagne Bar;b|-5823|5279|68|Produce Stall;b|1734|549|3|Promenade Bistro;b|-5224|-3453|5|Queen's Cream;b|-5592|-1430|40|Refreshments Stall;b|-1978|-2004|5|Reggie's Family Soul Food;b|-520|-581|55|Rico Huxley Hotels Poolside Bar;b|-578|-594|184|Rico Huxley Hotels Rooftop Bar;b|-2756|-3364|6|Righto Cash & Carry;b|-1220|-120|2|Riverbank Waterside Bar;b|-300|2299|4|Robinsons Bakery;b|1788|477|4|Robusta Coffee House;b|2015|-54|3|Romeo Cole Beachside Bar;b|2018|-71|3|Romeo Cole Cocktail Hut;b|1988|-88|3|Romeo Cole Ice Cream;b|-2032|1147|6|RON Car Wash - Balsero;b|-56|1934|3|RON Car Wash - Bayside;b|-1985|198|3|RON Car Wash - Salton;b|-76|1937|3|RON Stop'N'Snack - Bayside;b|-1296|410|2|Rosita's Cuban Cafe;b|-3327|2910|10|Rustler's Grill;b|1168|-1505|2|Scoop Daddy;b|-2812|-6321|5|Shrimp & Save;b|-2594|-3286|10|Shrimp & Save;b|-332|2316|3|Sipster;b|-2604|-3890|3|Skeeter's;b|-3573|-2825|4|Snappy's Meat Shack;b|-475|-209|3|Spicy Mermaid Outdoor Bar;b|-302|117|8|Spin-Itch! - Downtown;b|-1066|-1241|3|Spin-Itch! - Tequesta;b|-246|1841|3|Sugar Hook'd;b|-1307|2541|11|Taco Bomb - Belville;b|-5248|3513|65|Taco Bomb - Gellhorn;b|-18|4202|6|Taco Bomb - Waning Sands;b|-4242|7171|66|Taco Bomb - West Kalaga;b|-205|3999|6|Tasty Temaki - Waning Sands;b|-832|-1424|6|Tequesta East Bar;b|-427|-838|44|Tequesta Tides Champagne Bar;b|2085|1152|6|The Atoll;b|-547|52|3|The Baker's Rack;b|1935|488|7|The Banana Hole;b|1940|490|6|The Banana Hole Main Bar;b|-4282|-336|12|The Best Burgers;b|-2530|-5716|3|The Cheeky Mutineer;b|-4078|-2519|20|The Cherry Popper;b|-3292|1457|5|The Chomp Stop;b|-1296|-1940|11|The Fitz-Gerald Rooftop Bar;b|-5403|1154|69|The Hog House Bar;b|-7116|6|7|The Pier Hotel Poolside Bar;b|466|213|3|The Savannah Restaurant & Bar;b|1993|879|46|The Shores Poolside Bar;b|-1884|7996|3|The Steel Drop;b|-2733|4390|28|The Sweetie Pie Cafe;b|-762|462|13|The Vault Bar;b|-2907|-6384|4|The Wonder Whale Picnic Area;b|-2476|-5972|5|Three Sheets Liquor;b|-3870|4975|18|Thrillbilly Mud Club Bar;b|-4092|4711|33|Thrillbilly Mud Club BBQ Tent;b|-508|-812|159|Tides Bar;b|-2472|-5650|3|Tiki Touchdown;b|586|-2105|4|Tipsy Palms Beach Bar;b|-2772|688|4|Tisha-Wocka Soul Food;b|-340|232|3|Torreri Bread - Downtown;b|1414|1273|3|Torreri Bread - Ocean Beach;b|-1295|6393|39|Tropical Juice Stand;b|-1170|222|2|Trouble & Strife;b|-3736|2953|30|Tucker's Citrus Farms Cafe;b|-2072|-2109|4|Two Wheel Fury Motorsports;b|-399|1262|4|Uncle Jack's Liquor - Bayside;b|-820|-973|2|Uncle Jack's Liquor - Tequesta;b|-2639|-4666|3|Under The Bun;b|1500|1346|4|Urban Edge Food Counter;b|1503|346|4|Urban Edge Food Counter;b|-1028|-1014|36|Vesper Rooftop Bar;b|707|-1790|7|Vice Rowing Club Bar;b|-6882|183|17|VIVI'S Vegan Deli & Bakery;b|-6960|461|8|Volcano Coffee Co. - Capri;b|-501|-205|3|Volcano Coffee Co. - Downtown;b|-1519|-194|20|Volcano Coffee Co. - Salton;b|-3267|4254|31|Vortex & Percy's General Store;b|2000|1159|6|VYB Bar;b|-4486|109|11|Watering Hole Coffee;b|106|583|3|Wildland Zoo Beach Bar;b|-5745|4246|26|Wine Stand;b|-1766|-475|38|X Hotel Champagne Bar;b|-596|1886|3|Xero Car Wash - La Perle;b|-1705|-2177|6|Xero Car Wash - Southside;b|-2660|4159|24|Xero Food Mart - Ambrosia;b|-6536|-184|8|Xero Food Mart - Capri;b|1992|1584|4|Y Hotel Indoor Bar;b|2061|1608|5|Y Hotel Outdoor Bar;b|1755|750|3|Yuma Taco;b|1833|2094|6|Zaffre Poolside Bar;b|-753|1783|5|Zak's Liquor;s|-3371|2816|13|247 - Emerald Springs;s|1765|906|4|ACPC;s|-304|93|4|All That Glitters;s|-666|-282|53|Alpha Sports - Downtown;s|1727|1182|5|Alpha Sports - Ocean Beach;s|1816|1315|4|Alpha Sports - Ocean Beach;s|-154|3954|6|Alpha Sports - Waning Sands;s|1576|512|4|Aural Expert;s|-938|1647|14|Best Priced Electrical Supplies;s|1789|1317|4|Beta Audio and Electronics;s|-2388|-5858|9|Billie's Key Lento Gift Shop;s|-6934|326|12|Callus - Capri;s|-212|2244|3|Callus - Decor District;s|1438|1292|3|Callus - Ocean Beach;s|1765|635|4|Callus - Ocean Beach;s|-234|4037|86|Callus - Waning Sands;s|-738|888|3|Cell Phone Zone;s|-344|29|3|Claws N' All;s|-304|-15|3|Dock Ring Souvenirs;s|1843|1201|5|Easy Electronics;s|-372|1557|3|Electric Boulevard;s|-168|-100|5|Endzone - Downtown;s|1732|434|3|Endzone - Ocean Beach;s|1880|1370|4|Endzone - Washington Beach;s|-215|397|12|Eris;s|-2792|4568|24|Florence & Co.;s|-278|3736|9|Frontier Mini Golf;s|-6360|3881|20|Game Horde;s|-2771|788|4|Hard Cell;s|-2849|696|4|J'American Roots;s|-2178|-5768|12|Key Lento Kahuna;s|1845|1312|7|Larry's Lagoon;s|-3171|-6654|8|Leroy's;s|-6250|-690|11|Lost Mines Souvenirs;s|1611|123|4|LTD Food Mart - Ocean Beach;s|-315|117|8|Podium Sports - Downtown;s|-912|-997|3|Podium Sports - Tequesta;s|-280|3963|6|Podium Sports - Waning Sands;s|-310|32|3|Sea Swell Gifts;s|-1239|286|1|Super Friki Inc.;s|1447|1316|3|Tech Point - Ocean Beach;s|-686|-838|3|Tech Point - Tequesta;s|-322|154|8|Telegraphe;s|-787|490|3|The Vault;s|-2942|-6400|6|The Wonder Whale;s|1939|1156|5|VYB;s|1845|1349|10|Waves;s|-565|-65|3|WHS - Downtown;s|-317|243|8|WHS - Downtown;s|-1186|58|1|WHS - Little Cuba;s|1572|1225|4|WHS - Ocean Beach;s|-6361|3890|18|WHS - Port Gellhorn;s|-2586|-3172|9|Zekes Gadgets;g|-4039|7183|66|247 - West Kalaga;g|-1826|2707|20|247 Gas - Belville;g|-321|4232|6|247 Gas - Belville;g|-3357|2798|13|247 Gas - Emerald Springs;g|-2016|-5346|7|247 Gas - Key Lento;g|-4489|224|13|247 Gas - West Vice-Dale County;g|-5295|3565|66|Alpha Gas - Gellhorn;g|-781|2838|8|Arrow Gas - Belville;g|-24|2220|2|Arrow Gas - Decor District;g|-2361|-3481|7|Arrow Gas - Hamlet;g|-985|1599|4|Arrow Gas - La Perle;g|-1592|-666|3|Arrow Gas - VCIA;g|-6331|2775|11|Eager Beaver Gas;g|-7178|82|6|Electric Vehicle Charger;g|-7170|221|6|Electric Vehicle Charger;g|-7102|170|7|Electric Vehicle Charger;g|-7019|33|8|Electric Vehicle Charger;g|-7011|247|12|Electric Vehicle Charger;g|-7007|-25|6|Electric Vehicle Charger;g|-6834|429|9|Electric Vehicle Charger;g|-6738|182|11|Electric Vehicle Charger;g|-6640|2650|15|Electric Vehicle Charger;g|-6560|-171|10|Electric Vehicle Charger;g|-6504|160|9|Electric Vehicle Charger;g|-6396|2587|17|Electric Vehicle Charger;g|-6378|-6414|3|Electric Vehicle Charger;g|-6338|266|9|Electric Vehicle Charger;g|-6335|4016|21|Electric Vehicle Charger;g|-6245|3041|7|Electric Vehicle Charger;g|-5861|5303|68|Electric Vehicle Charger;g|-5292|1127|57|Electric Vehicle Charger;g|-5261|3547|66|Electric Vehicle Charger;g|-5207|-7290|3|Electric Vehicle Charger;g|-5022|-3442|3|Electric Vehicle Charger;g|-4917|1673|24|Electric Vehicle Charger;g|-4198|7161|66|Electric Vehicle Charger;g|-4109|-2336|27|Electric Vehicle Charger;g|-4027|-2416|26|Electric Vehicle Charger;g|-4000|712|4|Electric Vehicle Charger;g|-3819|-2577|16|Electric Vehicle Charger;g|-3770|-2649|14|Electric Vehicle Charger;g|-3596|-2813|6|Electric Vehicle Charger;g|-3383|5308|46|Electric Vehicle Charger;g|-3164|4288|28|Electric Vehicle Charger;g|-2998|4439|24|Electric Vehicle Charger;g|-2950|4383|24|Electric Vehicle Charger;g|-2925|4335|24|Electric Vehicle Charger;g|-2886|4551|25|Electric Vehicle Charger;g|-2802|8061|6|Electric Vehicle Charger;g|-2785|4604|25|Electric Vehicle Charger;g|-2774|-6420|5|Electric Vehicle Charger;g|-2734|-6379|5|Electric Vehicle Charger;g|-2699|-31|5|Electric Vehicle Charger;g|-2663|4170|24|Electric Vehicle Charger;g|-2627|6070|89|Electric Vehicle Charger;g|-2615|-2920|12|Electric Vehicle Charger;g|-2602|-4590|3|Electric Vehicle Charger;g|-2572|-5761|3|Electric Vehicle Charger;g|-2463|-5681|4|Electric Vehicle Charger;g|-2393|-3493|10|Electric Vehicle Charger;g|-2296|395|4|Electric Vehicle Charger;g|-2230|3767|27|Electric Vehicle Charger;g|-2209|-831|9|Electric Vehicle Charger;g|-2126|-685|4|Electric Vehicle Charger;g|-2116|-797|4|Electric Vehicle Charger;g|-2084|7328|41|Electric Vehicle Charger;g|-2014|-5177|5|Electric Vehicle Charger;g|-2007|-5309|6|Electric Vehicle Charger;g|-1877|-3564|6|Electric Vehicle Charger;g|-1847|-3514|6|Electric Vehicle Charger;g|-1827|-3542|6|Electric Vehicle Charger;g|-1790|2719|19|Electric Vehicle Charger;g|-1720|-3574|5|Electric Vehicle Charger;g|-1716|-461|4|Electric Vehicle Charger;g|-1703|-875|3|Electric Vehicle Charger;g|-1698|-673|4|Electric Vehicle Charger;g|-1639|-1817|6|Electric Vehicle Charger;g|-1444|2523|15|Electric Vehicle Charger;g|-1404|1111|4|Electric Vehicle Charger;g|-1381|1111|4|Electric Vehicle Charger;g|-1306|2882|11|Electric Vehicle Charger;g|-1292|2606|12|Electric Vehicle Charger;g|-1286|6297|42|Electric Vehicle Charger;g|-1087|5323|36|Electric Vehicle Charger;g|-1042|-2109|3|Electric Vehicle Charger;g|-965|-1188|5|Electric Vehicle Charger;g|-781|6221|20|Electric Vehicle Charger;g|-780|875|3|Electric Vehicle Charger;g|-773|2713|9|Electric Vehicle Charger;g|-718|74|13|Electric Vehicle Charger;g|-694|-1352|2|Electric Vehicle Charger;g|-651|3197|9|Electric Vehicle Charger;g|-580|4929|25|Electric Vehicle Charger;g|-572|1415|4|Electric Vehicle Charger;g|-508|4789|22|Electric Vehicle Charger;g|-470|775|3|Electric Vehicle Charger;g|-419|1579|9|Electric Vehicle Charger;g|-409|-527|4|Electric Vehicle Charger;g|-336|740|3|Electric Vehicle Charger;g|-249|-939|13|Electric Vehicle Charger;g|-246|3878|7|Electric Vehicle Charger;g|-240|-1196|4|Electric Vehicle Charger;g|-228|1879|4|Electric Vehicle Charger;g|-224|2066|10|Electric Vehicle Charger;g|-189|-1941|5|Electric Vehicle Charger;g|-150|4136|6|Electric Vehicle Charger;g|-139|2224|3|Electric Vehicle Charger;g|-123|1913|4|Electric Vehicle Charger;g|-76|-1795|5|Electric Vehicle Charger;g|-73|-1025|5|Electric Vehicle Charger;g|18|1155|3|Electric Vehicle Charger;g|207|-470|5|Electric Vehicle Charger;g|304|3552|2|Electric Vehicle Charger;g|391|348|5|Electric Vehicle Charger;g|577|-2033|5|Electric Vehicle Charger;g|689|-546|5|Electric Vehicle Charger;g|776|2300|6|Electric Vehicle Charger;g|1260|2118|3|Electric Vehicle Charger;g|1283|451|3|Electric Vehicle Charger;g|1408|921|8|Electric Vehicle Charger;g|1433|1313|8|Electric Vehicle Charger;g|1449|739|5|Electric Vehicle Charger;g|1455|507|12|Electric Vehicle Charger;g|1491|2510|4|Electric Vehicle Charger;g|1508|1254|4|Electric Vehicle Charger;g|1553|1429|12|Electric Vehicle Charger;g|1581|-1521|4|Electric Vehicle Charger;g|1624|436|18|Electric Vehicle Charger;g|1717|-1189|5|Electric Vehicle Charger;g|1757|1215|10|Electric Vehicle Charger;g|1828|681|10|Electric Vehicle Charger;g|1867|-1564|5|Electric Vehicle Charger;g|1977|-4|7|Electric Vehicle Charger;g|2001|1516|4|Electric Vehicle Charger;g|-3987|2123|7|Emerald Springs Country Store Gas;g|-756|670|5|Globe Oil Gas - Crosstown;g|-2806|-3423|5|Globe Oil Gas - Hamlet;g|-4827|-3393|2|Globe Oil Gas - Watson Bay;g|-2584|-3035|10|LTD Gas - Hamlet;g|1625|133|3|LTD Gas - Ocean Beach;g|-6548|3122|2|Oyster Point Gas Stop;g|-2059|1134|7|RON Gas - Balsero;g|-1696|-1755|6|RON Gas - Southside;g|1647|1745|5|RON Gas - Washington Beach;g|-882|884|4|Vargo's Gas;g|-6530|-201|11|Xero Gas - Capri;g|-714|1145|2|Xero Gas - Crosstown;g|-6230|-761|8|Xero Gas - Grassrivers;g|-4100|-2380|26|Xero Gas - Grassrivers;g|-3256|-2954|8|Xero Gas - Hamlet;g|-647|1914|4|Xero Gas - La Perle;g|-1276|6351|69|Xero Gas - Millport;g|-1303|986|3|Xero Gas - Rockridge;g|-1568|-76|3|Xero Gas - Salton;g|-5320|1114|58|Xero Gas - South Kelly County;g|-1672|-2190|5|Xero Gas - Southside;g|-6394|-6404|3|Xero Gas - Southwind;g|-1082|-898|3|Xero Gas - Tequesta;g|939|2909|7|Xero Gas - Washington Beach]==]
local KIND_OF = { s = "shop", g = "gas", b = "bar", k = "bank" }
local PLACES: { any } = {}
local places_loaded = false
local places_rows: { string }? = nil
local places_at = 1
-- a blocchi di 120 righe per tick (budget di istruzioni del tick); true quando ha finito
local function load_places(): boolean
    if places_rows == nil then
        places_rows = string.split(PLACES_DATA, ";")
        return false
    end
    local rows = places_rows :: { string }
    local last = math.min(#rows, places_at + 119)
    for i = places_at, last do
        local f = string.split(rows[i], "|")
        local kind = KIND_OF[f[1]]
        local x, y, z = tonumber(f[2]), tonumber(f[3]), tonumber(f[4])
        if kind ~= nil and x ~= nil and y ~= nil and z ~= nil and f[5] ~= nil then
            table.insert(PLACES, { name = f[5], x = x, y = y, z = z, kind = kind })
        end
    end
    places_at = last + 1
    if places_at > #rows then
        places_loaded = true
        places_rows = nil
        log(#PLACES .. " posti saccheggiabili caricati")
        return true
    end
    return false
end

-- il posto piu' vicino entro `range` metri (2D, quota entro 6 m); ritorna anche la distanza
local function nearest_place(x: number, y: number, z: number, range: number): (number?, any, number)
    local best, best_d = nil, math.huge
    for i, p in PLACES do
        local dx, dy = p.x - x, p.y - y
        local d = math.sqrt(dx * dx + dy * dy)
        if d < best_d and math.abs(p.z - z) < 6 then
            best, best_d = i, d
        end
    end
    if best ~= nil and best_d <= range then
        return best, PLACES[best], best_d
    end
    return nil, nil, best_d
end

local function shop_has_loot(idx: number): boolean
    local s = S.shops[idx]
    return s == nil or #s.box.items > 0 or S.clock - s.t >= C.SHOP_COOLDOWN
end

---------------------------------------------------------------------------------------------------
-- Salvataggio
---------------------------------------------------------------------------------------------------
local function load_state()
    local saved = vise.storage.get("survival")
    if type(saved) == "table" then
        S.hunger = clamp(tonumber(saved.hunger) or 100, 0, 100)
        S.thirst = clamp(tonumber(saved.thirst) or 100, 0, 100)
        S.survived = math.max(0, tonumber(saved.survived) or 0)
        S.best = math.max(0, tonumber(saved.best) or 0)
        S.kills = math.max(0, math.floor(tonumber(saved.kills) or 0))
        S.fatigue = clamp(tonumber(saved.fatigue) or 0, 0, 100)
    end
    local cane = vise.storage.get("cane")
    if type(cane) == "table" and type(cane.model) == "string" then
        S.dog = { model = string.lower(cane.model), hp = clamp(tonumber(cane.hp) or 1, 0.05, 1), outfit = tonumber(cane.outfit) }
    end
    local bag = vise.storage.get("bag")
    local ok_bag = false
    if type(bag) == "table" and type(bag.items) == "table" then
        local level = math.floor(clamp(tonumber(bag.level) or 1, 1, #BAG_LEVELS))
        S.bag = { level = level, items = {} }
        local g = bag_grid()
        for _, it in bag.items do
            if type(it) == "table" and ITEMS[it.id] ~= nil then
                local cand = { id = it.id, x = tonumber(it.x) or -1, y = tonumber(it.y) or -1, r = it.r == true }
                local n = math.floor(clamp(tonumber(it.n) or 1, 1, X.stack_max(it.id)))
                if n > 1 then
                    cand.n = n
                end
                local w, h = size_of(cand)
                if fits(g, w, h, cand.x, cand.y, nil) then
                    table.insert(g.items, cand)
                else
                    X.place_units(g, it.id, n)
                end
            end
        end
        S.bag.items = g.items
        ok_bag = true
    end
    if not ok_bag then
        new_bag()
    end
    local mc = vise.storage.get("mycar")
    if type(mc) == "table" and type(mc.model) == "string" then
        S.my_car_model = mc.model
    end
    for _, pair in { { "stash", S.stash }, { "locker", S.locker } } do
        local st = vise.storage.get(pair[1])
        local box = pair[2]
        if type(st) == "table" and type(st.items) == "table" then
            for _, it in st.items do
                if type(it) == "table" and ITEMS[it.id] ~= nil then
                    local cand = { id = it.id, x = tonumber(it.x) or -1, y = tonumber(it.y) or -1, r = it.r == true }
                    local n = math.floor(clamp(tonumber(it.n) or 1, 1, X.stack_max(it.id)))
                    if n > 1 then
                        cand.n = n
                    end
                    local w, h = size_of(cand)
                    if fits(box, w, h, cand.x, cand.y, nil) then
                        table.insert(box.items, cand)
                    else
                        X.place_units(box, it.id, n)
                    end
                end
            end
        end
    end
    local sf = vise.storage.get("safehouse")
    if type(sf) == "table" and tonumber(sf.x) ~= nil and tonumber(sf.y) ~= nil and tonumber(sf.z) ~= nil then
        S.safe = { x = tonumber(sf.x), y = tonumber(sf.y), z = tonumber(sf.z), interior = tonumber(sf.interior) or 0 }
    end
    local mf = vise.storage.get("mycar_fuel")
    if type(mf) == "number" then
        S.mycar_fuel = clamp(mf, 0, 1)
    end
    local cfg = vise.storage.get("config")
    if type(cfg) == "table" then
        C.MAX_ZOMBIES = math.floor(clamp(tonumber(cfg.max_zombies) or C.MAX_ZOMBIES, 1, 40))
        C.PED_DENSITY = clamp(tonumber(cfg.ped_density) or C.PED_DENSITY, 0.0, 1.0)
        -- velocita', ora, pannello, orde, notte, meteo, blackout, stanchezza, versi, animazioni, incarichi:
        -- non si scelgono piu' dal menu, restano sui valori della mod (anche se un vecchio salvataggio diceva altro)
        if type(cfg.auto_start) == "boolean" then
            C.AUTO_START = cfg.auto_start
        end
    end
end

local function save_state()
    vise.storage.set("survival", { hunger = S.hunger, thirst = S.thirst, survived = S.survived, best = S.best, kills = S.kills,
        fatigue = S.fatigue })
    local items = {}
    for _, it in S.bag.items do
        table.insert(items, { id = it.id, x = it.x, y = it.y, r = it.r, n = it.n })
    end
    vise.storage.set("cane", if S.dog ~= nil then { model = S.dog.model, hp = S.dog.hp or 1, outfit = S.dog.outfit } else false)
    vise.storage.set("bag", { level = S.bag.level, items = items })
    local st = {}
    for _, it in S.stash.items do
        table.insert(st, { id = it.id, x = it.x, y = it.y, r = it.r, n = it.n })
    end
    vise.storage.set("stash", { items = st })
    local lk = {}
    for _, it in S.locker.items do
        table.insert(lk, { id = it.id, x = it.x, y = it.y, r = it.r, n = it.n })
    end
    vise.storage.set("locker", { items = lk })
    vise.storage.set("safehouse", if S.safe ~= nil then S.safe else false)
    vise.storage.set("mycar_fuel", S.mycar_fuel or false)
    vise.storage.set("config", { max_zombies = C.MAX_ZOMBIES, ped_density = C.PED_DENSITY,
        zombie_speed = C.ZOMBIE_SPEED, show_hud = S.show_hud, slowmo = C.SLOWMO_BAG, time_i = S.time_i,
        blackouts = C.BLACKOUTS, auto_start = C.AUTO_START, sounds = C.SOUNDS, hurricanes = C.HURRICANES,
        eat_anim = C.EAT_ANIM, night_hard = C.NIGHT_HARD, hordes = C.HORDES, rise = C.RISE, siege = C.SIEGE,
        fatigue = C.FATIGUE })
end

load_state()

---------------------------------------------------------------------------------------------------
-- Zombie
---------------------------------------------------------------------------------------------------
-- muti: le stesse tre chiamate che fa il gioco per zittire un pedone (database rage.tools)
local function mute(ped: string, on: boolean)
    ai("speech", "AUDIO::_SET_SPEECH_DISABLED_FOR_PED", "h,b->", ped, on)
    ai("speech", "AUDIO::STOP_PED_SPEAKING", "h,b->", ped, on)
    ai("speech", "AUDIO::DISABLE_PED_PAIN_AUDIO", "h,b->", ped, on)
end

-- gruppo "zombie" che odia il giocatore (e il giocatore lui): uccidere un aggressore non e' un omicidio di un civile
local function zombie_group(): number?
    if S.zgroup ~= nil or S.ai_off["group"] then
        return S.zgroup
    end
    local name = buffer.create(16)
    buffer.writestring(name, 0, "LZ_ZOMBIE")
    local out = buffer.create(8)
    local ok, made = ai("group", "PED::ADD_RELATIONSHIP_GROUP", "buf,buf->b", name, out)
    local hash = buffer.readu32(out, 0)
    if not ok or hash == 0 then
        S.ai_off["group"] = true
        log("gruppo zombie non creato (" .. tostring(made) .. "): restano nel loro gruppo")
        return nil
    end
    S.zgroup = hash
    call("PED::SET_RELATIONSHIP_BETWEEN_GROUPS", "i32,u32,u32->", REL_HATE, hash, GROUP_PLAYER)
    call("PED::SET_RELATIONSHIP_BETWEEN_GROUPS", "i32,u32,u32->", REL_HATE, GROUP_PLAYER, hash)
    call("PED::SET_RELATIONSHIP_BETWEEN_GROUPS", "i32,u32,u32->", REL_RESPECT, hash, hash)
    log(string.format("gruppo zombie 0x%08X creato", hash))
    return hash
end

---------------------------------------------------------------------------------------------------
-- Versi degli zombie: file WAV gia' a volume basso (picco -14 dB) in tre versioni per la distanza.
-- vise.audio.play riproduce un file e basta (niente volume): la distanza la fanno i tre file diversi.
---------------------------------------------------------------------------------------------------
X.SOUND_OK = type(vise.audio) == "table" and type((vise.audio :: any).play) == "function"
log(if X.SOUND_OK then "versi: audio di VISE disponibile" else "versi: questa versione di VISE non ha l'audio, versi spenti")
X.sound_fails = 0

function X.play(path: string): boolean
    if not X.SOUND_OK or not C.SOUNDS or X.sound_fails >= 5 then
        return false
    end
    local ok, played = pcall((vise.audio :: any).play, path)
    local good = ok and played ~= false
    if not good then
        X.sound_fails += 1
        log(string.format("versi: %s non riprodotto (%s)", path, tostring(played)))
        if X.sound_fails >= 5 then
            log("versi: troppi errori, li spengo per questa partita")
        end
    elseif not X.sound_logged then
        X.sound_logged = true
        log("versi: primo verso riprodotto (" .. path .. ")")
    end
    return good
end

function X.sound_tag(d: number): string
    return if d < 10 then "vicino" elseif d < 25 then "medio" else "lontano"
end

function X.sound_tick(me: string)
    if not X.SOUND_OK or not C.SOUNDS or C.MOANS <= 0 or S.clock < (S.moan_t or 0) then
        return
    end
    S.moan_t = S.clock + 1.5
    local mx, my, mz = pos(me)
    if mx == nil then
        return
    end
    local best = math.huge
    for ped, z in S.zombies do
        if z.dead_t == nil then
            local px, py, pz = pos(ped)
            if px ~= nil then
                local d = math.sqrt(((px :: number) - (mx :: number)) ^ 2 + ((py :: number) - (my :: number)) ^ 2
                    + ((pz :: number) - (mz :: number)) ^ 2)
                if d < best then
                    best = d
                end
            end
        end
    end
    if best > C.SOUND_RANGE * (if S.horde ~= nil and S.horde.phase == "on" then 1.6 else 1.0) then
        return
    end
    X.play(string.format("leonida_zombie/suoni/verso_%d_%s.wav", rand_int(1, C.MOANS), X.sound_tag(best)))
    if S.horde ~= nil and S.horde.phase == "on" then
        S.moan_t = S.clock + C.HORDE_MOAN_MIN + rand() * (C.HORDE_MOAN_MAX - C.HORDE_MOAN_MIN)
    else
        S.moan_t = S.clock + (C.MOAN_MIN + rand() * (C.MOAN_MAX - C.MOAN_MIN)) * (if best < 10 then 0.7 else 1.0)
    end
end

function X.zombie_kind(): string
    local r = rand()
    local run = C.RUNNER_CHANCE * (if S.night and C.NIGHT_HARD then C.NIGHT_RUNNERS else 1)
    if r < run then
        return "runner"
    elseif r < run + C.ARMORED_CHANCE then
        return "armored"
    elseif r < run + C.ARMORED_CHANCE + C.SCREAMER_CHANCE then
        return "screamer"
    end
    return "normal"
end

-- passo di ogni zombie, a caso: piu' lenti che normali (i veloci sono i corridori, i corazzati a parte)
X.PACES = { { 0.50, 0.30 }, { 0.58, 0.25 }, { 0.75, 0.33 }, { 0.85, 0.12 } } -- { passo, probabilita' }

function X.pick_pace(): number
    local r = rand()
    for _, p in X.PACES do
        if r < p[2] then
            return p[1]
        end
        r -= p[2]
    end
    return 0.58
end

-- velocita' dell'animazione e del passo (1 cammina, 2 corre, 3 scatta) per tipo
function X.kind_speed(kind: string?, z: any?): (number, number)
    if kind == "runner" then
        return 1.0, 3.0
    end
    local base = (if z ~= nil and z.pace ~= nil then z.pace else C.ZOMBIE_SPEED) + (if S.night then C.NIGHT_BONUS else 0)
    if kind == "armored" then
        return base * 0.85, 2.0
    end
    return base, 2.0
end

function X.loud_now(): boolean
    return S.clock - S.loud_t < C.LOUD_SECONDS
end

local function strip_weapons(ped: string)
    for cat = 1, 5 do
        call("WEAPON::_REMOVE_ALL_PED_WEAPONS_OF_CATEGORY", "h,i32,u32->", ped, cat, 0)
    end
    call("WEAPON::_REMOVE_ALL_PED_AMMO", "h->", ped)
end

local function attack(ped: string, me: string)
    ai("combat", "TASK::TASK_COMBAT_PED", "h,h,u32,i32,i32,i32->", ped, me, 0, 16, 0, 0)
end


local function zombify(ped: string, me: string)
    local kind = X.zombie_kind()
    local pace = X.pick_pace()
    local okg, old_group = call("PED::GET_PED_RELATIONSHIP_GROUP_HASH", "h->u32", ped)
    call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, true)
    ai("keep", "PED::SET_PED_KEEP_TASK", "h,b->", ped, true)
    call("PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", ped, (X.kind_speed(kind, { pace = pace })))
    mute(ped, true)
    strip_weapons(ped)
    local grp = zombie_group()
    if grp ~= nil then
        call("PED::SET_PED_RELATIONSHIP_GROUP_HASH", "h,u32->", ped, grp)
    end
    for _, a in COMBAT_ATTRS do
        ai("attrs", "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", ped, a, true)
    end
    ai("attrs", "PED::SET_PED_FLEE_ATTRIBUTES", "h,i32,b->", ped, 0, false)
    -- niente "a terra ferito ma vivo": quando cade, muore (database rage.tools: SET_PED_DIES_WHEN_INJURED, 3 celle)
    ai("injured", "PED::SET_PED_DIES_WHEN_INJURED", "h,b->", ped, true)
    call("TASK::CLEAR_PED_TASKS", "h,b->", ped, true)
    -- sangue e sporco veri del gioco (pacchetti danno provati nel database rage.tools: 0xFA2CAD42 sangue, 0x4FD8E7BF sporco)
    ai("blood", "PED::APPLY_PED_DAMAGE_PACK", "h,u32,f32,f32->", ped, 0xFA2CAD42, 0.0, 1.0)
    ai("blood", "PED::APPLY_PED_DAMAGE_PACK", "h,u32,f32,f32->", ped, 0x4FD8E7BF, 0.0, 1.0)
    local z = { task_t = S.clock, dead_t = nil, box = nil, group = if okg and type(old_group) == "number" then old_group else nil,
        misses = 0, near_t = 0.0, hit_t = 0.0, kind = kind, aware = false, pace = pace }
    S.zombies[ped] = z
    if kind == "armored" then
        -- corazzato: molta piu' vita (database rage.tools: SET_ENTITY_MAX_HEALTH 3 celle, GET_ENTITY_MAX_HEALTH)
        local okm, mh = call("ENTITY::GET_ENTITY_MAX_HEALTH", "h->i32", ped)
        if okm and type(mh) == "number" and mh > 0 then
            local want = math.floor(mh * C.ARMORED_HP)
            local oks = ai("armored", "ENTITY::SET_ENTITY_MAX_HEALTH", "h,i32->", ped, want)
            if oks then
                set_health(ped, want)
                if not S.armored_logged then
                    S.armored_logged = true
                    local okr, now = call("ENTITY::GET_ENTITY_HEALTH", "h->i32", ped)
                    log(string.format("zombie corazzato: vita %d -> %d (letta dopo: %s)", mh, want, tostring(if okr then now else "?")))
                end
            end
        end
    end
    if S.siege ~= nil then
        z.siege = true
        X.become_aware(ped, z, me)
    elseif X.q_zone(ped) then
        z.quest = true
        X.become_aware(ped, z, me) -- covo / salvataggio: ti vengono addosso
    elseif X.loud_now() or (S.horde ~= nil and S.horde.phase == "on") then
        X.become_aware(ped, z, me) -- arrivano richiamati dal rumore: ti stanno gia' cercando
    else
        -- vaga finche' non ti vede o non ti sente
        call("TASK::TASK_WANDER_STANDARD", "h,f32,i32->", ped, 10.0, 10)
    end
end

-- rumore in un punto: gli zombie che lo sentono si svegliano e ti vengono a cercare
function X.make_noise(x: number, y: number, z: number, radius: number, me: string): number
    if S.night and C.NIGHT_HARD then
        radius *= C.NIGHT_HEAR
    end
    local woke = 0
    for ped, zz in S.zombies do
        if zz.dead_t == nil and not zz.aware then
            local px, py, pz = pos(ped)
            if px ~= nil and dist3(px :: number, py :: number, pz :: number, x, y, z) <= radius then
                X.become_aware(ped, zz, me)
                woke += 1
            end
        end
    end
    return woke
end

X.become_aware = function(ped: string, z: any, me: string)
    z.aware = true
    z.lured_until = nil
    z.misses = math.max(z.misses, 1)
    z.chase_t = 0
    call("TASK::CLEAR_PED_TASKS", "h,b->", ped, true)
    local rate, blend = X.kind_speed(z.kind, z)
    call("PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", ped, rate)
    ai("goto", "TASK::TASK_GO_TO_ENTITY", "h,h,i32,f32,f32->", ped, me, -1, 0.2, blend)
    if z.kind == "screamer" and not z.screamed then
        z.screamed = true
        S.loud_t = S.clock
        local px, py, pz = pos(ped)
        local woke = 0
        if px ~= nil then
            woke = X.make_noise(px :: number, py :: number, pz :: number, C.SCREAM_RADIUS, me)
        end
        if S.clock - S.scream_toast_t > 20 then
            S.scream_toast_t = S.clock
            toast(X.T("Un urlatore ti ha visto: arrivano gli altri!"))
        end
        local mx2, my2, mz2 = pos(me)
        if px ~= nil and mx2 ~= nil then
            local d = math.sqrt(((px :: number) - (mx2 :: number)) ^ 2 + ((py :: number) - (my2 :: number)) ^ 2
                + ((pz :: number) - (mz2 :: number)) ^ 2)
            X.play(if d < 20 then "leonida_zombie/suoni/urlo_vicino.wav" else "leonida_zombie/suoni/urlo_lontano.wav")
            S.moan_t = S.clock + 4
        end
        log(string.format("urlatore: svegliati %d zombie", woke))
    end
end

local function unzombify(ped: string)
    if not valid(ped) then
        return
    end
    local z = S.zombies[ped]
    if z ~= nil and z.group ~= nil and z.group ~= 0 then
        call("PED::SET_PED_RELATIONSHIP_GROUP_HASH", "h,u32->", ped, z.group)
    end
    call("PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", ped, 1.0)
    call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, false)
    ai("keep", "PED::SET_PED_KEEP_TASK", "h,b->", ped, false)
    ai("blood", "PED::CLEAR_PED_BLOOD_DAMAGE", "h->", ped)
    ai("blood", "PED::CLEAR_PED_ENV_DIRT", "h->", ped)
    mute(ped, false)
    if not is_dead(ped) then
        call("TASK::CLEAR_PED_TASKS", "h,b->", ped, true)
        call("TASK::TASK_WANDER_STANDARD", "h,f32,i32->", ped, 10.0, 10)
    end
end

local function count_alive(): number
    local n = 0
    for _, z in S.zombies do
        if z.dead_t == nil then
            n += 1
        end
    end
    return n
end

-- Zombie veri: i tre modelli del minigioco Street Trash III (console di Jason), presi dall'elenco del trainer M0ModMenu
-- (trainer/names.json: ag_beuz_m_00, ag_beuz_m_01, ag_beuz_f_00). 4 zombie su 5 sono questi: il passante che sta
-- per diventare zombie viene tolto e al suo posto nasce uno zombie vero (VISE::_CREATE_PED, come mercante e cane), che
-- poi scan_peds trasforma come gli altri. 1 su 5 resta un passante insanguinato. Se i modelli non arrivano mai, la mod
-- torna da sola ai soli passanti e lo scrive nel log.
X.ARCADE = { "0xFBC06C02C6060292", "0x45AB7E764CE674A0", "0xCF33E8150110E5C8" } -- vise-validate: model-hash
X.ARCADE_SET = { fbc06c02c6060292 = true, ["45ab7e764ce674a0"] = true, cf33e8150110e5c8 = true }
X.ARCADE_SHARE = 0.8
function X.norm_model(m: any): string?
    if type(m) ~= "string" then
        return nil
    end
    local s = string.lower(m)
    if string.sub(s, 1, 2) == "0x" then
        s = string.sub(s, 3)
    end
    while #s < 16 do
        s = "0" .. s
    end
    return s
end
function X.is_arcade(ped: string): boolean
    local a = S.arcade
    if a ~= nil and a.known ~= nil and a.known[ped] ~= nil then
        return a.known[ped]
    end
    local okm, model = call("ENTITY::GET_ENTITY_MODEL", "h->u64", ped)
    local m = if okm then X.norm_model(model) else nil
    local yes = m ~= nil and X.ARCADE_SET[m] == true
    if a ~= nil and okm then
        if a.known == nil or (a.nknown or 0) > 600 then
            a.known, a.nknown = {}, 0
        end
        a.known[ped] = yes
        a.nknown = (a.nknown or 0) + 1
    end
    return yes
end
function X.arcade_request()
    for _, m in X.ARCADE do
        call("STREAMING::REQUEST_MODEL", "u64->", m)
    end
end
function X.arcade_release()
    for _, m in X.ARCADE do
        call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", m)
    end
end
-- "swap": passante tolto, zombie vero in arrivo; "arcade": e' gia' uno zombie vero; "normal": resta passante insanguinato
-- (1 su 5, con un tetto); "free": zombie veri spenti, passante senza tetto; "wait": riprova al prossimo giro
function X.arcade_swap(ped: string, px: number, py: number, pz: number): string
    local a = S.arcade
    if X.is_arcade(ped) then
        return "arcade"
    end
    if a == nil or a.off then
        return "free" -- zombie veri spenti: tutti passanti, senza quota
    end
    if a.keep[ped] then
        return "normal"
    end
    if rand() >= X.ARCADE_SHARE then
        a.nkeep += 1
        if a.nkeep > 400 then
            table.clear(a.keep)
            a.nkeep = 0
        end
        a.keep[ped] = true -- questo resta passante insanguinato
        return "normal"
    end
    if a.budget <= 0 then
        return "wait" -- tocca a lui al prossimo giro
    end
    local m = X.ARCADE[rand_int(1, #X.ARCADE)]
    local okl, loaded = call("STREAMING::HAS_MODEL_LOADED", "u64->b", m)
    if not (okl and loaded == true) then
        call("STREAMING::REQUEST_MODEL", "u64->", m)
        a.wait_n = (a.wait_n or 0) + 1
        if a.wait_n > 40 then
            a.off = true -- il modello non si carica mai: restano i passanti
            log("zombie veri: modello mai caricato, li spengo (restano i passanti)")
            return "free"
        end
        return "wait"
    end
    local gz = X.ground_z(px, py, pz) or (pz - 1.0)
    local okc, taken = pcall(vise.native.call, "VISE::_CREATE_PED", "u64,v3,f32->i32", m, px, py, gz + 0.5, rand() * 6.28)
    if not (okc and taken == 1) then
        if not a.refused_logged then
            a.refused_logged = true
            log("zombie veri: creazione rifiutata (" .. tostring(taken) .. "), resto sui passanti")
        end
        a.off = true
        return "free"
    end
    a.budget -= 1
    a.created += 1
    if a.pend ~= nil then
        table.insert(a.pend, S.clock)
    end
    if a.created == 1 then
        log("zombie veri: primo creato")
    end
    -- dopo 10 creati senza vederne nessuno: i modelli non funzionano qui, torno ai soli passanti
    if a.created >= 10 and a.seen == 0 then
        a.off = true
        log("zombie veri: nessuno e' comparso dopo 10 tentativi, li spengo (restano i passanti)")
    end
    delete_entity(ped, "ped")
    return "swap"
end
-- dopo zombify: segno chi e' zombie vero (per la proporzione) e lo rendo visibile
function X.arcade_mark(ped: string, sw: string, _n: number)
    local z = S.zombies[ped]
    if sw == "arcade" then
        X.arcade_seen(ped)
        if z ~= nil then
            z.arcade = true
        end
    end
end
-- appena nato: visibile (chi nasce da _CREATE_PED puo' arrivare trasparente, come il mercante)
function X.arcade_seen(ped: string)
    local a = S.arcade
    if a ~= nil then
        a.seen += 1
        if a.seen == 1 then
            log("zombie veri: il primo e' arrivato")
        end
    end
    call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", ped, true)
    call("ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", ped, 255, false)
end

local function scan_peds(me: string)
    local mx, my, mz = pos(me)
    if mx == nil then
        return
    end
    local alive = count_alive()
    local mer = S.merchant
    if S.arcade == nil then
        S.arcade = { created = 0, seen = 0, off = false, budget = 0, keep = {}, nkeep = 0 }
    end
    S.arcade.budget = 3 -- al massimo 3 zombie veri nuovi ogni giro (mezzo secondo)
    -- zombie veri chiesti e non ancora arrivati: contano gia' nel tetto (scadono dopo 4 s)
    local pend = S.arcade.pend
    if pend == nil then
        pend = {}
        S.arcade.pend = pend
    end
    for i = #pend, 1, -1 do
        if S.clock - pend[i] > 4.0 then
            table.remove(pend, i)
        end
    end
    alive += #pend
    -- passanti insanguinati gia' in giro: al massimo un quinto del tetto, cosi' la proporzione resta 4 a 1
    local n_norm = 0
    for _, z in S.zombies do
        if z.dead_t == nil and not z.arcade then
            n_norm += 1
        end
    end
    local norm_cap = math.max(1, math.floor(zombie_cap() * 0.2 + 0.5))
    for _, ped in nearby_peds(me) do
        local is_merchant = ped == mer.ped or (mer.phase == "find" and mer.known ~= nil and not mer.known[ped]) or X.q_owns(ped)
        -- gli zombie veri li crea lo script: il gioco li segna come "di missione", che altrimenti vuol dire amico
        local arc = not is_merchant and S.zombies[ped] == nil and (S.arcade ~= nil and S.arcade.created > 0) and X.is_arcade(ped)
        local why = if not is_merchant and not arc and S.zombies[ped] == nil then X.cleanup_kind(ped, me) else nil
        if why ~= nil then
            -- eventi casuali e polizia: restano vivi come sopravvissuti. Cancellarli faceva ricreare
            -- l'evento dal suo script (pedoni e auto che ricomparivano a raffica).
            if not S.survivor_seen then
                S.survivor_seen = {}
            end
            if not S.survivor_seen[ped] then
                S.survivor_seen[ped] = true
                S.cleanup_logs = (S.cleanup_logs or 0) + 1
                if S.cleanup_logs <= 12 then
                    log("lasciato come sopravvissuto: " .. why)
                end
            end
        elseif not is_merchant and S.zombies[ped] == nil and not is_dead(ped) and vehicle_of(ped) == nil
            and (arc or not is_friend(ped, me)) then
            local px, py, pz = pos(ped)
            if px ~= nil then
                local d = dist3(px :: number, py :: number, pz :: number, mx :: number, my :: number, mz :: number)
                local human = is_human(ped)
                if human == false and not X.is_arcade(ped) then
                    if not X.dog_claim(ped, px :: number, py :: number, pz :: number) then
                        delete_entity(ped, "ped") -- niente cani, gatti, uccelli... (tranne il tuo)
                    end
                elseif is_cop(ped) then
                    delete_entity(ped, "ped") -- niente polizia
                elseif S.grace and d <= C.GRACE_RADIUS then
                    delete_entity(ped, "ped") -- all'accensione niente zombie gia' addosso
                elseif X.safe_dist(px :: number, py :: number) < C.SAFE_RADIUS then
                    delete_entity(ped, "ped") -- intorno al rifugio non nasce nessuno
                elseif d <= C.SCAN_RADIUS then
                    if arc and S.arcade.pend ~= nil and #S.arcade.pend > 0 then
                        table.remove(S.arcade.pend, 1) -- e' arrivato: il posto che aspettava e' il suo
                        alive -= 1
                    end
                    if alive < zombie_cap() then
                        local sw = X.arcade_swap(ped, px :: number, py :: number, pz :: number)
                        if sw == "swap" then
                            alive += 1 -- il posto e' suo: lo zombie vero arriva tra poco
                        elseif sw == "arcade" or sw == "free" or (sw == "normal" and n_norm < norm_cap) then
                            zombify(ped, me)
                            alive += 1
                            X.arcade_mark(ped, sw, n_norm)
                            if sw == "normal" then
                                n_norm += 1
                            end
                        end
                    elseif arc then
                        delete_entity(ped, "ped") -- zombie vero in piu' rispetto al tetto: via (nel gioco normale non esiste)
                    elseif d > C.EXTRA_DELETE_DIST then
                        delete_entity(ped, "ped")
                    end
                end
            end
        end
    end
end

-- auto con un autista (non tu): via quando sono lontane
local function end_grace()
    S.grace = false
end

local is_my_car: (string) -> boolean

local function scan_traffic(me: string)
    local mine = vehicle_of(me)
    local mx, my, mz = pos(me)
    if mx == nil then
        return
    end
    for _, veh in nearby_vehicles(me) do
        if veh ~= mine and not is_my_car(veh) then
            local okl, law = ai("lawveh", "VEHICLE::_IS_LAW_ENFORCEMENT_VEHICLE", "h->b", veh)
            if okl and law == true then
                -- auto della polizia: lontane da te (oltre 35 m) spariscono con chi c'e' dentro, cosi' non ti
                -- spuntano davanti di continuo; vicine restano (non spariscono sotto i tuoi occhi). I poliziotti
                -- a piedi degli eventi restano come sopravvissuti.
                local vx, vy, vz = pos(veh)
                if vx ~= nil and dist3(vx :: number, vy :: number, vz :: number, mx :: number, my :: number, mz :: number) > C.CAR_DELETE_DIST then
                    local d0 = driver_of(veh)
                    if d0 ~= nil and d0 ~= me then
                        delete_entity(d0, "ped")
                    end
                    delete_entity(veh, "veh")
                    S.law_logs = (S.law_logs or 0) + 1
                    if S.law_logs <= 5 then
                        log("auto della polizia lontana: tolta")
                    end
                end
                continue
            end
        end
        if veh ~= mine then
            local drv = driver_of(veh)
            if drv ~= nil and drv ~= me and not is_dead(drv) then
                local vx, vy, vz = pos(veh)
                if vx ~= nil and dist3(vx :: number, vy :: number, vz :: number, mx :: number, my :: number, mz :: number) > C.CAR_DELETE_DIST then
                    delete_entity(drv, "ped")
                    delete_entity(veh, "veh")
                else
                    -- vicina: niente autista, motore spento, freno a mano: un'auto abbandonata da saccheggiare
                    delete_entity(drv, "ped")
                    call("VEHICLE::SET_VEHICLE_ENGINE_ON", "h,b,b,b->", veh, false, true, false)
                    call("VEHICLE::SET_VEHICLE_HANDBRAKE", "h,b->", veh, true)
                end
            end
        end
    end
end

local function hp_floor(): number
    if S.hp_floor ~= nil then
        return S.hp_floor
    end
    return 0 -- in GTA VI il cerchio segue salute / salute massima; la soglia vera si misura alla prima morte
end

-- testa colpita? Osso della testa cercato per nome (se il nome non esiste il gioco da' -1 e la funzione si spegne)
-- e confrontato con l'osso dell'ultimo danno. Firme dal database rage.tools: GET_ENTITY_BONE_INDEX_BY_NAME 3 celle
-- (h + testo), GET_PED_LAST_DAMAGE_BONE 3 celle (h + puntatore a int), GET_PED_BONE_INDEX 3 celle (h + int).
X.HEAD_BONES = { "SKEL_Head", "skel_head" }
function X.headshot(ped: string): boolean?
    local head = -1
    for _, name in X.HEAD_BONES do
        local okh, idx = ai("bones", "ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME", "h,str->i32", ped, name)
        if okh and type(idx) == "number" and idx >= 0 then
            head = idx
            if not X.head_name_logged then
                X.head_name_logged = true
                log(string.format("osso della testa trovato: %s (indice %d)", name, idx))
            end
            break
        end
    end
    local b = buffer.create(8)
    local okd, got = ai("bones", "PED::GET_PED_LAST_DAMAGE_BONE", "h,buf->b", ped, b)
    if not okd or got ~= true then
        return nil
    end
    local tag = buffer.readi32(b, 0)
    -- osso colpito: per i primi 20 morti lo scrivo nel log (serve a riconoscere il numero della testa)
    S.tag_logs = (S.tag_logs or 0) + 1
    if S.tag_logs <= 20 then
        log(string.format("zombie morto: osso dell'ultimo colpo = %d", tag))
    end
    if C.HEAD_TAG ~= nil then
        return tag == C.HEAD_TAG
    end
    if head < 0 then
        return nil
    end
    local okb, idx = ai("bones", "PED::GET_PED_BONE_INDEX", "h,i32->i32", ped, tag)
    if not okb or type(idx) ~= "number" then
        return nil
    end
    S.death_logs = (S.death_logs or 0) + 1
    if S.death_logs <= 6 then
        log(string.format("zombie morto: osso colpito %d -> indice %d (testa %d): %s", tag, idx, head,
            if idx == head then "alla testa, resta a terra" else "non alla testa"))
    end
    return idx == head
end

function X.on_zombie_death(ped: string, z: any)
    if not C.RISE or (X.rise_fail or 0) >= 3 or z.dog_kill then -- sbranato dal cane: resta giu'
        return
    end
    local hs = X.headshot(ped)
    if hs == nil then
        X.rise_unknown = (X.rise_unknown or 0) + 1
        if X.rise_unknown == 1 then
            log("morti che si rialzano: osso colpito non leggibile, questo morto resta a terra")
        end
        return
    end
    if hs == false and rand() < C.RISE_CHANCE then
        z.rise_at = S.clock + C.RISE_MIN + rand() * (C.RISE_MAX - C.RISE_MIN)
    end
end

-- un morto si rialza: RESURRECT_PED + REVIVE_INJURED_PED (elenco verificato VISE 1.0.2.1), poi torna zombie
function X.rise(ped: string, z: any, me: string, mx: number, my: number, mz: number)
    local px, py, pz = pos(ped)
    if px == nil then
        return
    end
    local d = dist3(px :: number, py :: number, pz :: number, mx, my, mz)
    if d > C.RISE_RANGE then
        return
    end
    call("PED::RESURRECT_PED", "h->", ped)
    call("PED::REVIVE_INJURED_PED", "h->", ped)
    local okm, mh = call("ENTITY::GET_ENTITY_MAX_HEALTH", "h->i32", ped)
    if okm and type(mh) == "number" and mh > 0 then
        set_health(ped, mh)
    end
    if is_dead(ped) then
        X.rise_fail = (X.rise_fail or 0) + 1
        log(string.format("morto che si rialza: non si e' rialzato (tentativo fallito %d di 3)", X.rise_fail))
        if X.rise_fail >= 3 then
            log("morti che si rialzano: spenti, il gioco non li fa rialzare")
        end
        return
    end
    S.zombies[ped] = nil
    zombify(ped, me)
    local nz = S.zombies[ped]
    if nz ~= nil then
        nz.risen = true
        X.become_aware(ped, nz, me)
    end
    S.risen = (S.risen or 0) + 1
    if S.risen <= 3 then
        log(string.format("un morto si e' rialzato a %.0f m", d))
    end
    if d < 35 then
        toast(X.T("Un morto si sta rialzando..."))
        X.play(string.format("leonida_zombie/suoni/verso_%d_%s.wav", rand_int(1, C.MOANS), X.sound_tag(d)))
    end
end

local function update_zombies(me: string, dt: number, in_vehicle: boolean)
    local mx, my, mz = pos(me)
    if mx == nil then
        return
    end
    local remove = {}
    local sight = if S.night then C.SIGHT_NIGHT else C.SIGHT
    for ped, z in S.zombies do
        if not valid(ped) then
            table.insert(remove, ped)
            continue
        end
        if z.dead_t ~= nil then
            if z.rise_at ~= nil and S.clock >= z.rise_at then
                z.rise_at = nil
                X.rise(ped, z, me, mx :: number, my :: number, mz :: number)
                continue
            end
            if S.clock - z.dead_t > C.BODY_FORGET_S then
                table.insert(remove, ped)
            end
            continue
        end
        if zombie_dead(ped) then
            z.dead_t = S.clock
            S.kills += 1
            X.q_on_death(ped, z)
            X.on_zombie_death(ped, z)
            continue
        end
        local px, py, pz = pos(ped)
        if px == nil then
            continue
        end
        local d = dist3(px :: number, py :: number, pz :: number, mx :: number, my :: number, mz :: number)
        if d > C.SCAN_RADIUS + 40 then
            unzombify(ped)
            table.insert(remove, ped)
            continue
        end
        -- il rifugio e' sicuro: chi ci arriva vicino sparisce
        if X.safe_dist(px :: number, py :: number) < C.SAFE_RADIUS * 0.75 then
            delete_entity(ped, "ped")
            table.insert(remove, ped)
            continue
        end
        -- paura: gli spari possono farli scappare o rannicchiare; se succede tornano subito all'attacco
        if z.aware and S.clock - (z.fear_t or 0) >= 0.6 then
            z.fear_t = S.clock
            -- (_IS_PED_COWERING non si usa: nella 1.0.2.1 e' una funzione vuota, lo dice il validatore di VISE)
            local okf, fl = ai("fear", "PED::IS_PED_FLEEING", "h->b", ped)
            if okf and fl == true then
                S.fear_fix = (S.fear_fix or 0) + 1
                if S.fear_fix <= 3 then
                    log("zombie spaventato (scappa): rimandato all'attacco")
                end
                z.chase_t = 0
                X.become_aware(ped, z, me)
            end
        end
        if z.lured_until ~= nil then
            if S.clock >= z.lured_until then
                z.lured_until = nil -- il rumore e' finito: ti hanno perso, tornano a vagare
                call("TASK::TASK_WANDER_STANDARD", "h,f32,i32->", ped, 10.0, 10)
            elseif d <= C.HEAR_ALWAYS then
                z.lured_until = nil
                X.become_aware(ped, z, me)
            end
        elseif not z.aware and (d <= sight or d <= C.HEAR_ALWAYS) then
            X.become_aware(ped, z, me)
        end
        -- colpo: solo se il combattimento del gioco non e' partito e lo zombie ti resta addosso
        if z.aware and not in_vehicle and d <= C.HIT_DIST and z.misses > 0 and zombie_can_hit(ped, pz :: number, mz :: number) then
            z.near_t += dt
            z.hit_t = math.max(0, z.hit_t - dt)
            if z.near_t >= C.HIT_HOLD and z.hit_t <= 0 and S.max_health > 0 then
                z.hit_t = C.HIT_EVERY
                local span = S.max_health - hp_floor()
                set_health(me, S.health - span * C.HIT_DAMAGE)
                S.health -= span * C.HIT_DAMAGE
                S.hits = (S.hits or 0) + 1
                if S.clock - (S.hits_logged or 0) > 20 then
                    S.hits_logged = S.clock
                    log(string.format("colpi degli zombie finora: %d (ultimo da %.1f m, salute %d / %d)", S.hits, d,
                        math.floor(S.health), S.max_health))
                end
            end
        else
            z.near_t = 0
        end
        -- piano B: inseguimento continuo (l'ordine del gioco si ferma a un metro: va ripetuto)
        if z.aware and z.misses > 0 and S.clock - (z.chase_t or 0) >= C.CHASE_EVERY then
            z.chase_t = S.clock
            local _, blend = X.kind_speed(z.kind, z)
            ai("goto", "TASK::TASK_GO_TO_ENTITY", "h,h,i32,f32,f32->", ped, me, -1, 0.2, blend)
        end
        if S.clock - z.task_t > 3.0 then
            z.task_t = S.clock
            if is_human(ped) == false and not z.arcade then
                delete_entity(ped, "ped")
                table.insert(remove, ped)
                continue
            end
            if not z.arcade and is_friend(ped, me) then
                FRIENDS[ped] = true
                unzombify(ped) -- un compagno diventato zombie per sbaglio torna normale
                table.insert(remove, ped)
                continue
            end
            call("PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", ped, (X.kind_speed(z.kind, z)))
            ai("speech", "AUDIO::STOP_PED_SPEAKING", "h,b->", ped, true)
            if not z.aware then
                continue
            end
            local ok, fighting = call("PED::IS_PED_IN_COMBAT", "h,h->b", ped, me)
            if ok and fighting == true then
                z.misses = 0
            else
                z.misses += 1
                if z.misses % 3 == 0 then
                    attack(ped, me) -- ogni tanto si riprova col combattimento del gioco
                end
                if z.misses == 4 and not S.combat_logged then
                    S.combat_logged = true
                    log("il combattimento del gioco non parte sugli zombie: inseguono e colpiscono via script")
                end
            end
        end
    end
    for _, ped in remove do
        S.zombies[ped] = nil
    end
end

---------------------------------------------------------------------------------------------------
-- Mondo apocalittico
---------------------------------------------------------------------------------------------------
local function world_this_frame(me: string)
    call("VEHICLE::SET_VEHICLE_DENSITY_MULTIPLIER_THIS_FRAME", "f32->", 0.0)
    call("VEHICLE::_SET_VEHICLE_DENSITY_MULTIPLIER_ON_ROADS_THIS_FRAME", "f32->", 0.0)
    ai("traffic", "VEHICLE::SET_RANDOM_VEHICLE_DENSITY_MULTIPLIER_THIS_FRAME", "f32->", 0.0)
    local dens = X.density()
    call("PED::SET_PED_DENSITY_MULTIPLIER_THIS_FRAME", "f32->", dens)
    call("PED::SET_SCENARIO_PED_DENSITY_MULTIPLIER_THIS_FRAME", "f32->", 0.0) -- niente scenette (cane, panchina...)
    call("PED::_SET_WANDERING_PED_DENSITY_MULTIPLIER_THIS_FRAME", "f32->", dens)
    if dens ~= S.dens_cap then
        S.dens_cap = dens -- il tetto massimo del gioco segue notte e orde
        ai("peds", "POPULATION::_SET_MAX_AMBIENT_PED_DENSITY_MULTIPLIER", "f32->", dens)
    end
    ai("events", "EVENT::SUPPRESS_SHOCKING_EVENTS_NEXT_FRAME", "->")
    for _, h in BLOCK_ALWAYS do
        call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, h, false)
    end
    local okdr, dr = pcall(vise.input.pad_is_down, "DPAD_RIGHT")
    if okdr and dr == true then
        S.dr_since = S.dr_since or S.clock
        if S.clock - (S.dr_since :: number) > 0.15 then
            for _, h in X.WHEEL_KILL do
                for grp = 0, 2 do
                    call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", grp, h, false)
                end
            end
        end
    else
        S.dr_since = nil
    end
    -- market chiusi: vicino a negozi, distributori, bar e banche niente interazioni del gioco (scaffali, cassa,
    -- bancomat). Il nostro saccheggio legge la Y dal pad e non passa da qui.
    -- anche le pompe di benzina sono senza corrente: la benzina si fa solo con le taniche
    if S.in_shop_zone then
        for _, h in SHOP_BLOCK do
            call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, h, false)
        end
    end
end

-- niente ricarica automatica della vita (database rage.tools: _DISABLE_PED_HEALTH_RECHARGE, 2 celle;
-- SET_PLAYER_HEALTH_RECHARGE_MULTIPLIER, 2 celle). Zombix, farmaci del gioco e bende curano lo stesso.
local function regen_off(me: string, off: boolean)
    local okp, pidx = call("PLAYER::GET_PLAYER_INDEX", "->i32")
    if off then
        ai("regen", "PED::_DISABLE_PED_HEALTH_RECHARGE", "h->", me)
        if okp and type(pidx) == "number" then
            ai("regen", "PLAYER::SET_PLAYER_HEALTH_RECHARGE_MULTIPLIER", "i32,f32->", pidx, 0.0)
        end
    else
        ai("regen", "PED::_RESET_HEALTH_RECHARGE_FOR_PED", "h->", me)
        if okp and type(pidx) == "number" then
            ai("regen", "PLAYER::SET_PLAYER_HEALTH_RECHARGE_MULTIPLIER", "i32,f32->", pidx, 1.0)
        end
    end
end

---------------------------------------------------------------------------------------------------
-- Meteo cupo a cicli, come lo cambia il menu di VISE: SET_CURR_WEATHER_STATE (4 argomenti: meteo di prima,
-- meteo dopo, quanto del secondo, attivo) con i tipi di GTA 6. Il passaggio lo facciamo noi, piano.
-- Ogni nome si controlla da solo: se il gioco non lo prende si prova il successivo (e si scrive nel log).
---------------------------------------------------------------------------------------------------
X.WX = {
    rain = { names = { "RAIN" }, w = 30, min = 6, max = 10, label = "pioggia" },
    storm = { names = { "THUNDERSTORM", "THUNDER" }, w = 22, min = 4, max = 8, label = "temporale" },
    overcast = { names = { "OVERCAST" }, w = 16, min = 5, max = 9, label = "coperto" },
    drizzle = { names = { "DRIZZLE" }, w = 10, min = 5, max = 8, label = "pioggerella" },
    fog = { names = { "FOGGY", "FOG", "MISTY" }, w = 10, min = 4, max = 7, label = "nebbia" },
    clouds = { names = { "CLOUDS", "CLOUDY" }, w = 6, min = 4, max = 6, label = "nuvoloso" },
    hurricane = { names = { "HURRICANE" }, w = 3, min = 3, max = 5, label = "uragano" },
    sun = { names = { "SUNNY", "CLEAR" }, w = 2, min = 3, max = 5, label = "sole" },
}
X.WX_ORDER = { "rain", "storm", "overcast", "drizzle", "fog", "clouds", "hurricane", "sun" }
X.WX_TRANS = 45.0             -- secondi di passaggio da un meteo all'altro
X.WX_HURRICANE_GAP = 40 * 60  -- almeno 40 minuti tra un uragano e l'altro

function X.wx_name(key: string): string?
    local w = X.WX[key]
    return w.names[w.cand or 1]
end

function X.wx_set(prev: number, nxt: number, frac: number)
    call("MISC::SET_CURR_WEATHER_STATE", "u32,u32,f32,b->", prev, nxt, clamp(frac, 0, 1), true)
end

function X.wx_read(): (number?, number?)
    local okp, p = call("MISC::GET_PREV_WEATHER_TYPE_HASH_NAME", "->u32")
    local okn, n = call("MISC::GET_NEXT_WEATHER_TYPE_HASH_NAME", "->u32")
    return if okp and type(p) == "number" then p else nil, if okn and type(n) == "number" then n else nil
end

function X.wx_pick(): string
    local wx = S.wx
    local total, pool = 0, {}
    for _, key in X.WX_ORDER do
        local w = X.WX[key]
        local ok = w.w > 0 and not w.dead and key ~= wx.key
        if key == "hurricane" and (not C.HURRICANES or S.clock - (wx.last_hurricane or -1e9) < X.WX_HURRICANE_GAP) then
            ok = false
        end
        if wx.key == "hurricane" and key ~= "storm" and key ~= "rain" then
            ok = false -- dopo l'uragano viene giu' ancora acqua
        end
        if ok then
            total += w.w
            table.insert(pool, key)
        end
    end
    local r = rand() * total
    for _, key in pool do
        r -= X.WX[key].w
        if r <= 0 then
            return key
        end
    end
    return pool[1] or "rain"
end

function X.wx_go(key: string, instant: boolean)
    local wx = S.wx
    local name = X.wx_name(key)
    if name == nil then
        return
    end
    local w = X.WX[key]
    wx.from = wx.to or wx.orig_next or vise.joaat(name)
    wx.key = key
    wx.to = vise.joaat(name)
    wx.t = if instant then X.WX_TRANS else 0.0
    wx.dur = (w.min + rand() * (w.max - w.min)) * 60
    if key == "hurricane" then
        wx.dur = math.min(wx.dur, 5 * 60) -- l'uragano pesa: al massimo 5 minuti
        wx.last_hurricane = S.clock
    end
    local _, before = X.wx_read()
    wx.before = before
    wx.check_t = if X.WX[key].ok_logged then nil else S.clock + 3
    wx.apply_t = 0
    log(string.format("meteo: %s (%s) per %d min", w.label, name, math.floor(wx.dur / 60 + 0.5)))
    if instant then
        X.wx_set(wx.to, wx.to, 1.0)
    end
end

function X.wx_start()
    local p, n = X.wx_read()
    S.wx = { orig_prev = p, orig_next = n }
    X.wx_go(if rand() < 0.5 then "rain" else "storm", true)
end

function X.wx_tick(dt: number)
    local wx = S.wx
    if wx == nil or wx.to == nil then
        return
    end
    wx.t += dt
    -- controllo del nome: il gioco lo rilegge con un suo codice (non quello del nome), quindi si guarda solo
    -- se il meteo e' cambiato davvero. Se non e' cambiato niente si prova il nome successivo, se c'e'.
    if wx.check_t ~= nil and S.clock >= wx.check_t then
        wx.check_t = nil
        local _, n = X.wx_read()
        local w = X.WX[wx.key]
        if n ~= nil and n == wx.before and wx.from ~= wx.to and w.names[(w.cand or 1) + 1] ~= nil then
            log(string.format("meteo %s: il gioco non e' cambiato (0x%08X), provo un altro nome", tostring(X.wx_name(wx.key)), n))
            w.cand = (w.cand or 1) + 1
            X.wx_go(wx.key, true)
            return
        end
        if n ~= nil and not w.ok_logged then
            w.ok_logged = true
            log(string.format("meteo %s preso dal gioco (lui lo chiama 0x%08X)", tostring(X.wx_name(wx.key)), n))
        end
    end
    -- passaggio graduale, poi lo si tiene fermo (il ciclo del gioco lo cambierebbe)
    wx.apply_t -= dt
    if wx.t < X.WX_TRANS then
        if wx.apply_t <= 0 then
            wx.apply_t = 0.25
            X.wx_set(wx.from, wx.to, wx.t / X.WX_TRANS)
        end
    elseif wx.apply_t <= 0 then
        wx.apply_t = 5.0
        X.wx_set(wx.to, wx.to, 1.0)
    end
    if wx.t >= wx.dur then
        X.wx_go(X.wx_pick(), false)
    end
end

function X.wx_stop()
    local wx = S.wx
    if wx ~= nil and wx.orig_next ~= nil then
        X.wx_set(wx.orig_prev or wx.orig_next, wx.orig_next, 1.0)
    end
    call("MISC::CLEAR_OVERRIDE_WEATHER", "->")
    call("MISC::CLEAR_WEATHER_TYPE_PERSIST", "->")
    call("MISC::_SET_WEATHER_TYPE_FROZEN", "b->", false)
    S.wx = nil
end

local function set_slowmo(on: boolean)
    call("MISC::SET_TIME_SCALE", "f32->", if on then C.SLOWMO_SCALE else 1.0)
end

-- la relazione tra i protagonisti non puo' scendere mentre la mod e' accesa
local function read_relationship(): number?
    local ok, v = ai("relationship", "PLAYER::_GET_RELATIONSHIP_VALUE", "->f32")
    if not ok or type(v) ~= "number" or v ~= v then
        return nil
    end
    if v > 0 and v < 1e-30 then
        -- il valore era un intero letto come float: rileggo come intero
        local ok_i, vi = ai("relationship", "PLAYER::_GET_RELATIONSHIP_VALUE", "->i32")
        if ok_i and type(vi) == "number" then
            return vi
        end
        return nil
    end
    return v
end

local function guard_relationship_start()
    local v = read_relationship()
    if v == nil or v < 0 or v > 100 then
        S.rel_floor = nil
        log("relazione protagonisti: valore non leggibile (" .. tostring(v) .. "), protezione spenta")
        return
    end
    S.rel_floor = math.floor(v)
    ai("relationship", "PLAYER::_SET_RELATIONSHIP_VALUE_LOWER_BOUND", "i32->", S.rel_floor)
    log(string.format("relazione protagonisti protetta a %d", S.rel_floor))
end

local function guard_relationship_tick()
    if S.rel_floor == nil then
        return
    end
    local v = read_relationship()
    if v ~= nil and v < S.rel_floor - 0.5 then
        ai("relationship", "PLAYER::_SET_RELATIONSHIP_VALUE", "i32,u32->", S.rel_floor, RELATIONSHIP_REASON)
        S.rel_fixed += 1
        log(string.format("relazione protagonisti scesa a %.1f: rimessa a %d", v, S.rel_floor))
    end
end

local function guard_relationship_stop()
    if S.rel_floor ~= nil then
        ai("relationship", "PLAYER::_CLEAR_RELATIONSHIP_VALUE_LOWER_BOUND", "->")
        S.rel_floor = nil
    end
end

-- Temperamento dei personaggi della storia (la reputazione che scende se uccidi gente, fino a "senza redenzione").
-- Database rage.tools: float per personaggio (jason / lucia), predefinito 50, livelli 0..6; il gioco lo blocca con
-- _SET_STORY_CHARACTER_TEMPERAMENT_SUPPRESSED (letto anche come "LOCKED"). Mentre la mod e' accesa: bloccato, e se
-- scende comunque viene rimesso al valore di partenza (se sale, resta).
local STORY_CHARACTERS = { "jason", "lucia" }

local function temper_read(hash: number): (number?, number?)
    local ok_v, v = ai("temper", "PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_VALUE", "u32->f32", hash)
    local ok_l, lv = ai("temper", "PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_LEVEL", "u32->i32", hash)
    return (if ok_v and type(v) == "number" and v == v then v else nil), (if ok_l and type(lv) == "number" then lv else nil)
end

local function temper_start()
    table.clear(S.temper)
    for _, name in STORY_CHARACTERS do
        local hash = vise.joaat(name)
        local v, lv = temper_read(hash)
        if v ~= nil and not (v == 0 and lv == 6) then -- 0 con livello 6 = nessun record per quel nome
            table.insert(S.temper, { hash = hash, name = name, start = v })
            ai("temper", "PLAYER::_SET_STORY_CHARACTER_TEMPERAMENT_SUPPRESSED", "u32,b->", hash, true)
            log(string.format("temperamento %s: %.1f (livello %s), bloccato", name, v, tostring(lv)))
        else
            log(string.format("temperamento %s: non trovato (valore %s, livello %s)", name, tostring(v), tostring(lv)))
        end
    end
end

local function temper_tick()
    for _, t in S.temper do
        local v = temper_read(t.hash)
        if v ~= nil and v < t.start - 0.01 then
            ai("temper", "PLAYER::_SET_STORY_CHARACTER_TEMPERAMENT_VALUE", "u32,f32->", t.hash, t.start)
            log(string.format("temperamento %s sceso a %.1f: rimesso a %.1f", t.name, v, t.start))
        elseif v ~= nil and v > t.start then
            t.start = v
        end
    end
end

-- "Profilo criminale: il piu' buono": valore al massimo per Jason e Lucia. Prima si salva il valore attuale
-- (una volta sola), cosi' "annulla" lo rimette com'era.
local TEMPER_BEST = 100.0

local function temper_set_all(values: { [string]: number })
    for _, name in STORY_CHARACTERS do
        local v = values[name]
        if v ~= nil then
            local hash = vise.joaat(name)
            ai("temper", "PLAYER::_SET_STORY_CHARACTER_TEMPERAMENT_VALUE", "u32,f32->", hash, v)
            local now, lv = temper_read(hash)
            log(string.format("profilo %s impostato a %.1f: ora %s (livello %s)", name, v, tostring(now), tostring(lv)))
            for _, t in S.temper do
                if t.hash == hash and now ~= nil then
                    t.start = now -- il blocco tiene il valore nuovo
                end
            end
        end
    end
end

local function profile_best()
    local backup = vise.storage.get("temper_backup")
    if type(backup) ~= "table" then
        backup = {}
        for _, name in STORY_CHARACTERS do
            local v = temper_read(vise.joaat(name))
            if v ~= nil then
                backup[name] = v
            end
        end
        vise.storage.set("temper_backup", backup)
        log("profilo criminale salvato per l'annulla")
    end
    local want = {}
    for _, name in STORY_CHARACTERS do
        want[name] = TEMPER_BEST
    end
    temper_set_all(want)
    toast(X.T("Profilo criminale riportato al piu' buono (Jason e Lucia)"))
end

local function profile_undo()
    local backup = vise.storage.get("temper_backup")
    if type(backup) ~= "table" then
        toast(X.T("Nessun profilo salvato da rimettere"))
        return
    end
    local want = {}
    for _, name in STORY_CHARACTERS do
        local v = tonumber(backup[name])
        if v ~= nil then
            want[name] = v
        end
    end
    temper_set_all(want)
    vise.storage.set("temper_backup", false)
    toast(X.T("Profilo criminale rimesso com'era prima"))
end

local function temper_stop()
    for _, t in S.temper do
        ai("temper", "PLAYER::_SET_STORY_CHARACTER_TEMPERAMENT_SUPPRESSED", "u32,b->", t.hash, false)
    end
    table.clear(S.temper)
end

local function law_off(me: string, on: boolean)
    ai("law", "LAW::_SUPPRESS_WITNESSES_FOR_PED", "h,b->", me, on)
    ai("law", "LAW::_SUPPRESS_WITNESS_REPORTS_FOR_PED", "h,b->", me, on)
    ai("law", "LAW::_SUPPRESS_LAW_DETECTION_FOR_PED", "h,b->", me, on)
    ai("law", "LAW::_SUPPRESS_LAW_REACTIONS_TO_PED", "h,b->", me, on)
    ai("wanted", "LAW::_SET_WANTED_SUPPRESSED", "b->", on)
    call("PLAYER::SET_POLICE_IGNORE_PLAYER", "h,b->", me, on)
    call("PED::SET_CREATE_RANDOM_COPS", "b->", not on)
    if on then
        local ok, mw = call("PLAYER::GET_MAX_WANTED_LEVEL", "->i32")
        S.saved_max_wanted = if ok and type(mw) == "number" and mw > 0 and mw <= 6 then mw else 5
        call("PLAYER::SET_MAX_WANTED_LEVEL", "i32->", 0)
        call("PLAYER::CLEAR_PLAYER_WANTED_LEVEL", "h->", me)
    else
        call("PLAYER::SET_MAX_WANTED_LEVEL", "i32->", S.saved_max_wanted or 5)
        S.saved_max_wanted = nil
    end
end

-- ora fissa (CLOCK::SET_CLOCK_TIME / PAUSE_CLOCK, firme verificate)
local function apply_clock()
    local tc = TIME_CHOICES[S.time_i]
    if tc then
        call("CLOCK::SET_CLOCK_TIME", "i32,i32,i32,b->", tc[1], tc[2], 0, false)
        call("CLOCK::PAUSE_CLOCK", "b->", true)
    else
        call("CLOCK::PAUSE_CLOCK", "b->", false)
    end
end

local function save_clock()
    -- dopo un ricaricamento con la mod accesa l'orologio e' gia' fermo sull'ora della mod: si riusa quella salvata
    local kept = vise.storage.get("saved_clock")
    if S.resuming and type(kept) == "table" and tonumber(kept[1]) ~= nil and tonumber(kept[2]) ~= nil then
        S.saved_clock = { tonumber(kept[1]), tonumber(kept[2]) }
        return
    end
    local okh, hh = call("CLOCK::GET_CLOCK_HOURS", "->i32")
    local okm, mm = call("CLOCK::GET_CLOCK_MINUTES", "->i32")
    S.saved_clock = if okh and okm and type(hh) == "number" and type(mm) == "number" then { hh, mm } else nil
    vise.storage.set("saved_clock", S.saved_clock or false)
end

local function restore_clock()
    call("CLOCK::PAUSE_CLOCK", "b->", false)
    if S.saved_clock ~= nil then
        call("CLOCK::SET_CLOCK_TIME", "i32,i32,i32,b->", S.saved_clock[1], S.saved_clock[2], 0, false)
        S.saved_clock = nil
    end
end

---------------------------------------------------------------------------------------------------
-- Blackout: ogni tanto, quando e' buio, salta la corrente in tutta la citta'
-- (le luci della citta' si spengono, con uno sfarfallio all'inizio e alla fine)
---------------------------------------------------------------------------------------------------
local BLACKOUT_FLICKER = { 0.0, 0.12, 0.3, 0.42, 0.8, 0.95, 1.5 }

local function lights_off(off: boolean)
    ai("blackout", "GRAPHICS::DISABLE_LODLIGHTS", "b->", off)
end

local function blackout_schedule()
    S.bo.next_t = S.clock + 600 + rand() * 1200 -- il prossimo tra 10 e 30 minuti
end

local function is_dark(): boolean
    local ok, hh = call("CLOCK::GET_CLOCK_HOURS", "->i32")
    return not ok or type(hh) ~= "number" or hh >= 19 or hh < 7
end

local function blackout_start()
    local b = S.bo
    b.on = true
    b.end_t = S.clock + 240 + rand() * 300 -- dura tra 4 e 9 minuti
    b.flick = { t = 0.0, i = 1, to = true }
    ai("lightning", "MISC::FORCE_LIGHTNING_FLASH", "->")
    toast(X.T("BLACKOUT: e' saltata la corrente in tutta la citta'"))
    toast(X.T("Al buio ne escono di piu'..."))
    log("blackout iniziato")
end

local function blackout_end(quiet: boolean)
    local b = S.bo
    b.on = false
    blackout_schedule()
    if quiet then
        b.flick = nil
        lights_off(false)
        return
    end
    b.flick = { t = 0.0, i = 1, to = false }
    toast(X.T("La corrente e' tornata... per ora"))
    log("blackout finito")
end

local function blackout_tick(dt: number)
    local b = S.bo
    local f = b.flick
    if f ~= nil then
        f.t += dt
        while f.i <= #BLACKOUT_FLICKER and f.t >= BLACKOUT_FLICKER[f.i] do
            -- alterna spento/acceso; l'ultimo scatto e' quello che resta
            local off = if f.i == #BLACKOUT_FLICKER then f.to else ((f.i % 2 == 1) == f.to)
            lights_off(off)
            f.i += 1
        end
        if f.i > #BLACKOUT_FLICKER then
            b.flick = nil
        end
    end
    if b.on then
        if S.clock >= b.end_t then
            blackout_end(false)
        end
    elseif C.BLACKOUTS and S.clock >= b.next_t then
        if is_dark() then
            blackout_start()
        else
            b.next_t = S.clock + 60 -- di giorno non si vedrebbe: riprova tra un minuto
        end
    end
end

local function drop_prompt()
    if S.prompt_id ~= nil then
        pcall(Prompt.remove, S.prompt_id)
    end
    S.prompt_id, S.prompt_key = nil, nil
end

local close_bag: (boolean) -> ()
local merchant_reset: (number) -> ()
local buy: (any) -> ()

-- acceso/spento ricordato con il timer di gioco: dopo un ricaricamento dello script nella stessa partita la mod
-- si riaccende da sola; a un nuovo avvio del gioco (timer ripartito da capo) resta spenta
local function game_ms(): number
    local ok, ms = call("MISC::GET_GAME_TIMER", "->i32")
    return if ok and type(ms) == "number" then ms else 0
end

local function remember_running(on: boolean)
    vise.storage.set("running", { on = on, ms = game_ms() })
end

local function turn_on(me: string)
    X.arcade_request()
    local okl, raw = pcall(vise.native.call, "LOCALIZATION::GET_CURRENT_LANGUAGE", "->i32")
    log(string.format("lingua all'accensione: %s (preferenza %s, valore del gioco %s)", X.lang(), X.lang_pref(), tostring(if okl then raw else "errore")))
    S.on = true
    if S.dog ~= nil then
        S.dog.fail, S.dog.pending, S.dog.ped, S.dog.retry_t = 0, nil, nil, 0
    end
    remember_running(true)
    law_off(me, true)
    regen_off(me, true)
    guard_relationship_start()
    temper_start()
    ai("traffic", "POPULATION::DISABLE_AMBIENT_ROAD_POPULATION", "b,b->", true, true)
    ai("traffic", "POPULATION::_CLEAR_AMBIENT_ROAD_POPULATION", "->")
    call("VEHICLE::_CLEAR_AMBIENT_VEHICLE_POPULATION", "->")
    ai("peds", "POPULATION::_SET_MAX_AMBIENT_PED_DENSITY_MULTIPLIER", "f32->", clamp(C.PED_DENSITY, 0, 1))
    ai("events", "EVENT::_SET_SUPPRESS_AMBIENT_EVENTS", "b->", true)
    -- niente reazioni "scioccanti" (spari, esplosioni): interruttore fisso del gioco, 1 all'avvio e 0 alla fine
    ai("shock", "EVENT::_DISABLE_SHOCKING_EVENTS", "b->", true)
    ai("melee", "PED::SET_AI_MELEE_WEAPON_DAMAGE_MODIFIER", "f32->", C.ZOMBIE_MELEE)
    X.wx_start()
    ai("trains", "VEHICLE::SET_RANDOM_TRAINS", "b->", false) -- niente treni nuovi; quelli gia' in giro finiscono la corsa
    save_clock()
    S.resuming = false
    apply_clock()
    S.scan_t = 0.0
    S.grace = true
    S.auto_wait = nil
    S.bo.on = false
    S.bo.flick = nil
    lights_off(false) -- un blackout lasciato a meta' da un ricaricamento
    blackout_schedule()
    S.loud_t = -999.0
    X.safe_blip_add()
    toast(X.T("MODALITA' ZOMBIE ACCESA - borsa: RB + D-pad giu'"))
end

local function turn_off(me: string?)
    if S.open then
        close_bag(true)
    end
    S.on = false
    remember_running(false)
    drop_prompt()
    table.clear(FRIENDS)
    for ped in S.zombies do
        if X.is_arcade(ped) then
            delete_entity(ped, "ped") -- gli zombie veri non esistono nel gioco normale
        else
            unzombify(ped)
        end
    end
    table.clear(S.zombies)
    if me ~= nil and S.arcade ~= nil and S.arcade.created > 0 then
        for _, ped in nearby_peds(me) do
            if X.is_arcade(ped) then
                delete_entity(ped, "ped") -- anche quelli appena nati e non ancora zombie
            end
        end
    end
    X.arcade_release()
    if S.arcade ~= nil then
        table.clear(S.arcade.keep)
        S.arcade.nkeep = 0
        S.arcade.known, S.arcade.nknown = {}, 0
        S.arcade.created, S.arcade.seen, S.arcade.off = 0, 0, false -- alla prossima accensione si riprova
    end
    table.clear(S.cars)
    table.clear(S.trunk_was_open)
    table.clear(S.ammo_seen)
    merchant_reset(60)
    if S.bo.on or S.bo.flick ~= nil then
        log("blackout interrotto: luci riaccese")
    end
    blackout_end(true)
    X.safe_blip_remove()
    X.fuel_restore()
    S.in_safe, S.resting = false, false
    S.in_shop_zone = false
    S.target, S.spot_hint = nil, nil
    if me ~= nil then
        law_off(me, false)
        regen_off(me, false)
    end
    guard_relationship_stop()
    temper_stop()
    ai("traffic", "POPULATION::ENABLE_AMBIENT_ROAD_POPULATION", "->")
    ai("peds", "POPULATION::_SET_MAX_AMBIENT_PED_DENSITY_MULTIPLIER", "f32->", 1.0)
    ai("events", "EVENT::_SET_SUPPRESS_AMBIENT_EVENTS", "b->", false)
    ai("shock", "EVENT::_DISABLE_SHOCKING_EVENTS", "b->", false)
    ai("melee", "PED::RESET_AI_MELEE_WEAPON_DAMAGE_MODIFIER", "->")
    S.horde, S.siege, S.dens_cap = nil, nil, nil
    X.dog_store("mod spenta") -- il cane resta adottato: torna quando riaccendi
    S.me_last = nil
    if S.quest ~= nil then
        X.q_end("mod spenta")
    end
    S.quest_next = nil
    S.talk = nil
    if me ~= nil then
        S.fat_level = 0
        X.fatigue_apply(me, 0)
    end
    X.wx_stop()
    ai("trains", "VEHICLE::SET_RANDOM_TRAINS", "b->", true)
    restore_clock()
    set_slowmo(false)
    save_state()
    toast(X.T("Modalita' zombie spenta: il gioco torna normale"))
end

---------------------------------------------------------------------------------------------------
-- Usare gli oggetti
---------------------------------------------------------------------------------------------------
-- munizioni per l'arma selezionata: tipo di munizione dall'arma, + AMMO_ADD colpi, poi ricarica
---------------------------------------------------------------------------------------------------
-- Benzina: il sistema del gioco (database rage.tools: _GET_VEHICLE_PETROL_CAPACITY_AND_LEVEL 4 celle,
-- _SET_PETROL_LEVEL_FRACTION 3 celle). Le auto abbandonate sono quasi a secco; si consuma come nel gioco normale.
---------------------------------------------------------------------------------------------------
function X.petrol(veh: string): (number?, number?)
    local cap_b, lvl_b = buffer.create(16), buffer.create(16)
    local ok = ai("fuel", "VEHICLE::_GET_VEHICLE_PETROL_CAPACITY_AND_LEVEL", "h,buf,buf->", veh, cap_b, lvl_b)
    if not ok then
        return nil, nil
    end
    local cap, lvl = buffer.readf32(cap_b, 0), buffer.readf32(lvl_b, 0)
    if cap ~= cap or lvl ~= lvl or cap <= 0 then -- NaN o niente serbatoio
        return nil, nil
    end
    return cap, lvl
end

function X.set_fuel(veh: string, frac: number): boolean
    return (ai("fuel", "VEHICLE::_SET_PETROL_LEVEL_FRACTION", "h,f32->", veh, clamp(frac, 0, 1)))
end

function X.nearest_car(me: string, range: number): string?
    local mine = vehicle_of(me)
    if mine ~= nil then
        return mine
    end
    local mx, my, mz = pos(me)
    if mx == nil then
        return nil
    end
    local best, best_d = nil, range
    for _, veh in nearby_vehicles(me) do
        local vx, vy, vz = pos(veh)
        if vx ~= nil then
            local d = dist3(vx :: number, vy :: number, vz :: number, mx :: number, my :: number, mz :: number)
            if d < best_d then
                best, best_d = veh, d
            end
        end
    end
    return best
end


function X.fuel_tick(me: string)
    S.fuel_now = nil
    local veh = vehicle_of(me)
    if veh == nil or driver_of(veh) ~= me then
        return
    end
    local f = S.fuel[veh]
    if f == nil then
        local cap, lvl = X.petrol(veh)
        if cap == nil then
            S.fuel[veh] = { none = true }
            return
        end
        f = { orig = (lvl :: number) / (cap :: number) }
        S.fuel[veh] = f
        if is_my_car(veh) then
            if S.mycar_fuel ~= nil then
                X.set_fuel(veh, S.mycar_fuel)
            end
        else
            local frac = C.FUEL_MIN + rand() * (C.FUEL_MAX - C.FUEL_MIN)
            X.set_fuel(veh, frac)
            toast(string.format(X.T("Auto abbandonata: benzina al %d%%"), math.floor(frac * 100 + 0.5)))
        end
        do
            local c2, l2 = X.petrol(veh)
            if c2 ~= nil then
                f.last = (l2 :: number) / (c2 :: number)
            end
        end
        if S.fuel_logs < 6 then
            S.fuel_logs += 1
            local _, after = X.petrol(veh)
            log(string.format("benzina: serbatoio %.1f, era %.1f (%d%%), ora %s", cap :: number, lvl :: number,
                math.floor(f.orig * 100 + 0.5), tostring(after)))
        end
    end
    if f.none then
        return
    end
    local cap, lvl = X.petrol(veh)
    if cap == nil then
        return
    end
    local frac = (lvl :: number) / (cap :: number)
    -- la benzina sale solo con le taniche: se e' salita in un altro modo (pompa del gioco) si torna a prima
    if f.last ~= nil and frac > f.last + 0.02 then
        X.set_fuel(veh, f.last)
        log(string.format("benzina salita senza tanica (%.3f -> %.3f): annullata", f.last, frac))
        if S.clock - (S.pump_undo_t or -999) > 60 then
            S.pump_undo_t = S.clock
            S.pump_toast_t = S.clock
            toast(X.T("Niente corrente alle pompe: la benzina si fa solo con le taniche"))
        end
        frac = f.last
    end
    f.last = frac
    S.fuel_now = frac
    if is_my_car(veh) then
        S.mycar_fuel = frac
    end
    -- per controllare che il gioco consumi davvero: ogni 30 s di guida scrivo il livello nel log (le prime volte)
    f.log_t = (f.log_t or 0) + 1
    if f.log_t % 30 == 0 and S.fuel_logs < 14 then
        S.fuel_logs += 1
        local oke, running = ai("engine", "VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING", "h->b", veh)
        log(string.format("benzina in guida: %.3f (motore acceso: %s)", frac, tostring(if oke then running else "?")))
    end
    if frac <= 0.001 then
        if not f.empty then
            f.empty = true
            toast(X.T("Sei a secco: serve una tanica o una pompa"))
            local oke, running = ai("engine", "VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING", "h->b", veh)
            log("auto a secco, motore acceso secondo il gioco: " .. tostring(if oke then running else "?"))
        end
        call("VEHICLE::SET_VEHICLE_ENGINE_ON", "h,b,b,b->", veh, false, true, true)
    else
        f.empty = false
    end
end

function X.fuel_restore()
    for veh, f in S.fuel do
        if not f.none and f.orig ~= nil and valid(veh) then
            X.set_fuel(veh, f.orig)
        end
    end
    table.clear(S.fuel)
    S.fuel_now = nil
end

function X.use_repair(me: string): boolean
    local veh = X.nearest_car(me, C.CAN_RANGE)
    if veh == nil then
        toast(X.T("Avvicinati a un'auto per ripararla"))
        return false
    end
    local ok = ai("repair", "VEHICLE::SET_VEHICLE_FIXED", "h->", veh)
    if not ok then
        toast(X.T("Non riesco a riparare questa auto"))
        return false
    end
    toast(X.T("Auto riparata"))
    log("kit riparazione usato")
    return true
end

-- esca rumorosa: per un po' gli zombie qui intorno vanno a cercare il rumore invece di te
function X.use_lure(me: string): boolean
    local x, y, z = pos(me)
    if x == nil then
        return false
    end
    S.lure = { x = x, y = y, z = z, until_t = S.clock + C.LURE_SECONDS }
    local n = 0
    for ped, zz in S.zombies do
        if zz.dead_t == nil then
            local px, py, pz = pos(ped)
            if px ~= nil and dist3(px :: number, py :: number, pz :: number, x :: number, y :: number, z :: number) <= C.LURE_RADIUS then
                zz.lured_until = S.lure.until_t
                zz.aware = false
                call("TASK::CLEAR_PED_TASKS", "h,b->", ped, true)
                ai("lure", "TASK::TASK_WANDER_IN_AREA", "h,v3,f32,f32,f32,b->", ped, x, y, z, 3.0, 1.0, 2.0, false)
                n += 1
            end
        end
    end
    toast(string.format(X.T("Esca piazzata: per %d secondi attira gli zombie qui. Allontanati!"), math.floor(C.LURE_SECONDS)))
    log(string.format("esca: %d zombie attirati", n))
    return true
end

function X.use_can(me: string): boolean
    local veh = X.nearest_car(me, C.CAN_RANGE)
    if veh == nil then
        toast(X.T("Avvicinati a un'auto per versare la tanica"))
        return false
    end
    local cap, lvl = X.petrol(veh)
    if cap == nil then
        toast(X.T("Questo veicolo non va a benzina (o non riesco a leggerlo)"))
        return false
    end
    local before = (lvl :: number) / (cap :: number)
    if before >= 0.98 then
        toast(X.T("Il serbatoio e' gia' pieno"))
        return false
    end
    if S.fuel[veh] == nil then
        S.fuel[veh] = { orig = before }
    end
    X.set_fuel(veh, before + C.CAN_FUEL)
    local _, after_l = X.petrol(veh)
    local after = if after_l ~= nil then (after_l :: number) / (cap :: number) else before + C.CAN_FUEL
    S.fuel[veh].last = after
    toast(string.format(X.T("Rifornito: benzina dal %d%% al %d%%"), math.floor(before * 100 + 0.5), math.floor(after * 100 + 0.5)))
    log(string.format("tanica: %.3f -> %.3f", before, after))
    return true
end

---------------------------------------------------------------------------------------------------
-- Rifugio: si registra solo dentro un posto vero del gioco (casa, negozio, garage...)
---------------------------------------------------------------------------------------------------
X.COLOR_WHITE = 0x41DD2EAF

function X.interior_of(me: string): number
    local ok, id = ai("interior", "INTERIOR::GET_INTERIOR_FROM_ENTITY", "h->i32", me)
    if ok and type(id) == "number" then
        return id
    end
    return 0
end

-- segnalino del rifugio col kit GameUI di VISE: scritta "Rifugio" sulla mappa del gioco e stile "casa sicura";
-- se qualcosa non va scende di livello (senza scritta, poi il segnalino semplice) e lo scrive nel log
do
    local okg, gui = pcall(require, "game_ui")
    X.GUI = if okg then gui else nil
    if not okg then
        log("kit GameUI non caricato (" .. tostring(gui) .. "): segnalino del rifugio semplice")
    end
end

function X.safe_blip_remove()
    if S.safe_blip ~= nil then
        if S.safe_blip_gui and X.GUI ~= nil then
            pcall(X.GUI.remove_blip, S.safe_blip)
        else
            local b = buffer.create(4)
            buffer.writei32(b, 0, S.safe_blip)
            pcall(vise.native.call, "MAP::REMOVE_BLIP", "buf->", b)
        end
        S.safe_blip, S.safe_blip_gui = nil, false
    end
end

function X.safe_blip_add()
    X.safe_blip_remove()
    local sf = S.safe
    if sf == nil then
        return
    end
    local gui = X.GUI
    if gui ~= nil then
        if X.safe_style == nil and not X.safe_style_failed then
            local okm, st, err = pcall(gui.map.style, "lz_rifugio", {})
            if okm and type(st) == "number" then
                X.safe_style = st
            else
                X.safe_style_failed = true
                log("stile del rifugio non creato (" .. tostring(if okm then err else st) .. "): uso il segnalino bianco")
            end
        end
        local opts: any = { coords = { x = sf.x, y = sf.y, z = sf.z }, text = X.T("Rifugio") }
        if X.safe_style ~= nil then
            opts.style = X.safe_style
        else
            opts.color = X.COLOR_WHITE
        end
        for attempt = 1, 2 do
            local okb, id, err = pcall(gui.blip, opts)
            if okb and type(id) == "number" then
                S.safe_blip, S.safe_blip_gui = id, true
                if not X.safe_blip_logged then
                    X.safe_blip_logged = true
                    log(string.format("segnalino del rifugio: %s, %s", if opts.text ~= nil then "con la scritta" else "senza scritta",
                        if opts.style ~= nil then "stile casa sicura" else "bianco"))
                end
                return
            end
            log("segnalino del rifugio non creato (" .. tostring(if okb then err else id) .. ")"
                .. (if attempt == 1 then X.T(": riprovo senza scritta") else ""))
            opts.text = nil
        end
    end
    local ok, id = pcall(vise.native.call, "MAP::BLIP_ADD_FOR_COORDS", "u32,v3->i32", 0x85C4987B, sf.x, sf.y, sf.z)
    if ok and type(id) == "number" and id ~= 0 then
        pcall(vise.native.call, "MAP::_BLIP_OVERRIDE_COLOUR", "i32,b,u32->b", id, true, X.COLOR_WHITE)
        S.safe_blip, S.safe_blip_gui = id, false
    end
end

function X.register_safe(me: string)
    local int = X.interior_of(me)
    if S.ai_off["interior"] then
        toast(X.T("Non riesco a capire se sei dentro un edificio: rifugio non registrato"))
        return
    end
    if int == 0 then
        toast(X.T("Il rifugio si registra dentro un posto vero: casa, negozio, garage..."))
        return
    end
    local x, y, z = pos(me)
    if x == nil then
        return
    end
    S.safe = { x = x, y = y, z = z, interior = int }
    if S.on then
        X.safe_blip_add()
    end
    toast(X.T("Rifugio registrato: niente zombie qui intorno, armadietto 10x6, qui riposi"))
    log(string.format("rifugio registrato a %.0f %.0f %.0f, interno %d", x :: number, y :: number, z :: number, int))
end

function X.remove_safe()
    if S.safe == nil then
        toast(X.T("Non hai un rifugio"))
        return
    end
    S.safe = nil
    X.safe_blip_remove()
    toast(X.T("Rifugio tolto (l'armadietto resta: lo ritrovi nel prossimo rifugio)"))
end

-- zombie vivi entro il raggio del rifugio (finche' ce n'e' uno non si riposa)
function X.zombies_near_safe(): number
    local n = 0
    for ped, z in S.zombies do
        if z.dead_t == nil then
            local px, py = pos(ped)
            if px ~= nil and X.safe_dist(px :: number, py :: number) < C.SAFE_RADIUS then
                n += 1
            end
        end
    end
    return n
end

function X.safe_tick(me: string, dt: number)
    local mx, my, mz = pos(me)
    S.in_safe, S.resting = false, false
    if S.safe == nil or mx == nil then
        return
    end
    local sf = S.safe
    local d = dist3(sf.x, sf.y, sf.z, mx :: number, my :: number, mz :: number)
    S.in_safe = d < C.SAFE_RADIUS
    S.safe_threat = X.zombies_near_safe()
    S.resting = d < C.SAFE_INNER and S.interior ~= 0 and S.safe_threat == 0
    local blocked = d < C.SAFE_INNER and S.interior ~= 0 and S.safe_threat > 0
    if blocked and not S.rest_blocked then
        toast(string.format(X.T("Non riesci a riposare: %d zombie intorno al rifugio"), S.safe_threat))
    end
    S.rest_blocked = blocked
    if S.resting and S.max_health > 0 and S.hunger > 20 and S.thirst > 20 then
        S.rest_t += dt
        if S.rest_t >= 3 then
            S.rest_t = 0
            if S.health < S.max_health then
                S.heal_ok_t = 1.0
                set_health(me, math.min(S.max_health, S.health + S.max_health * C.SAFE_HEAL))
            end
        end
    else
        S.rest_t = 0
    end
end

local function give_ammo(me: string): boolean
    local ok_w, weapon = ai("ammo", "WEAPON::GET_SELECTED_PED_WEAPON", "h->u32", me)
    if not ok_w or type(weapon) ~= "number" or weapon == 0 then
        return false
    end
    local ok_t, ammo_type = call("WEAPON::GET_PED_AMMO_TYPE_FROM_WEAPON", "h,u32->u32", me, weapon)
    if not ok_t or type(ammo_type) ~= "number" or ammo_type == 0 then
        return false
    end
    local ok_c, cur = ai("ammo", "WEAPON::GET_PED_AMMO_BY_TYPE", "h,u32->i32", me, ammo_type)
    local have = if ok_c and type(cur) == "number" and cur >= 0 then cur else 0
    local ok_s = call("WEAPON::SET_PED_AMMO_BY_TYPE", "h,u32,i32,u32->", me, ammo_type, have + C.AMMO_ADD, 0)
    if not ok_s then
        return false
    end
    call("WEAPON::_REFILL_AMMO_IN_CURRENT_PED_WEAPON", "h->b", me)
    log(string.format("munizioni: arma 0x%08X, tipo 0x%08X, %d -> %d", weapon, ammo_type, have, have + C.AMMO_ADD))
    local ok_n, now = ai("ammo", "WEAPON::GET_PED_AMMO_BY_TYPE", "h,u32->i32", me, ammo_type)
    S.ammo_seen[ammo_type] = if ok_n and type(now) == "number" then now else have + C.AMMO_ADD
    return true
end

-- munizioni solo dalla borsa: se i colpi di un tipo salgono senza la nostra scatola (scaffali delle armerie,
-- armi raccolte, negozi), tornano a quanti ne avevi. Sparando scendono e il conto scende con loro.
function X.ammo_guard(me: string)
    local ok_w, weapon = ai("ammo", "WEAPON::GET_SELECTED_PED_WEAPON", "h->u32", me)
    if not ok_w or type(weapon) ~= "number" or weapon == 0 then
        return
    end
    local ok_t, ammo_type = call("WEAPON::GET_PED_AMMO_TYPE_FROM_WEAPON", "h,u32->u32", me, weapon)
    if not ok_t or type(ammo_type) ~= "number" or ammo_type == 0 then
        return
    end
    local ok_c, cur = ai("ammo", "WEAPON::GET_PED_AMMO_BY_TYPE", "h,u32->i32", me, ammo_type)
    if not ok_c or type(cur) ~= "number" or cur < 0 then
        return
    end
    local seen = S.ammo_seen[ammo_type]
    if seen == nil or cur <= seen then
        S.ammo_seen[ammo_type] = cur
        return
    end
    call("WEAPON::SET_PED_AMMO_BY_TYPE", "h,u32,i32,u32->", me, ammo_type, seen, 0)
    if S.clock - (S.ammo_toast_t or -99) > 20 then
        S.ammo_toast_t = S.clock
        toast(X.T("Munizioni solo con le scatole nella borsa"))
    end
    if not S.ammo_logged then
        S.ammo_logged = true
        log(string.format("munizioni prese fuori dalla borsa (tipo 0x%08X, %d -> %d): tolte", ammo_type, seen, cur))
    end
end

-- true se l'oggetto e' stato consumato
local function use_item(id: string, me: string): boolean
    local d = ITEMS[id]
    if d.bag then
        if d.bag <= S.bag.level then
            toast(X.T("Hai gia' una borsa grande cosi'"))
            return false
        end
        return true
    end
    if d.cash then
        toast(X.T("I contanti si spendono dal mercante sopravvissuto"))
        return false
    end
    if d.part then
        toast(X.T("Serve per creare oggetti: banco di lavoro con LB/RB nella borsa"))
        return false
    end
    if d.fuel then
        return X.use_can(me)
    end
    if d.repair then
        return X.use_repair(me)
    end
    if d.dog then
        return X.dog_feed(me)
    end
    if d.lure then
        return X.use_lure(me)
    end
    if d.ammo then
        if not give_ammo(me) then
            toast(X.T("Seleziona prima un'arma da fuoco"))
            return false
        end
        toast(string.format(X.T("+%d colpi all'arma"), C.AMMO_ADD))
        return true
    end
    if d.fame then
        S.hunger = clamp(S.hunger + d.fame, 0, 100)
    end
    if d.sete then
        S.thirst = clamp(S.thirst + d.sete, 0, 100)
    end
    if d.salute and S.max_health > 0 then
        S.heal_ok_t = 1.0
        set_health(me, math.min(S.max_health, S.health + S.max_health * d.salute))
    end
    if d.sveglia then
        S.fatigue = clamp(S.fatigue - d.sveglia, 0, 100)
    end
    if d.male and S.max_health > 0 then
        -- acqua sporca: toglie un po' di vita, ma non ti uccide mai
        set_health(me, math.max(hp_floor() + 1, S.health - S.max_health * d.male))
        toast(string.format(X.T("%s: ti gira lo stomaco (vita -%d%%)"), d.nome, math.floor(d.male * 100)))
    else
        toast(X.T("Usato: ") .. d.nome)
    end
    if d.fame or d.sete then
        -- bevande (piu' sete che fame) = bere; il resto = mangiare
        S.anim_req = if (d.sete or 0) > (d.fame or 0) then "drink" else "eat"
    end
    return true
end

-- Lettore di modelli: miri un oggetto e la mod ne dice il codice (strumento di prova, non e' nel menu).
-- GET_ENTITY_PLAYER_IS_FREE_AIMING_AT (database rage.tools: 2 celle, indice giocatore + puntatore all'entita'),
-- GET_ENTITY_MODEL (elenco verificato VISE: h->u64). L'entita' letta si usa solo se DOES_ENTITY_EXIST la conferma.
function X.aim_reader_tick(dt: number)
    local ar = S.aim_reader
    if ar == nil then
        return
    end
    ar.t -= dt
    if ar.t <= 0 then
        S.aim_reader = nil
        toast(X.T("Lettore di modelli spento"))
        return
    end
    ar.step = (ar.step or 0) - dt
    if ar.step > 0 then
        return
    end
    ar.step = 0.3
    local okp, pidx = call("PLAYER::GET_PLAYER_INDEX", "->i32")
    if not okp or type(pidx) ~= "number" then
        return
    end
    local oka, aiming = ai("aimread", "PLAYER::IS_PLAYER_FREE_AIMING", "i32->b", pidx)
    if not oka or aiming ~= true then
        return
    end
    local b = buffer.create(32)
    local okg, got = ai("aimread", "PLAYER::GET_ENTITY_PLAYER_IS_FREE_AIMING_AT", "i32,buf->b", pidx, b)
    if not okg or got ~= true then
        return
    end
    local ent = buffer.readstring(b, 0, 16)
    if not valid(ent) then
        return
    end
    local okt, kind = call("ENTITY::GET_ENTITY_TYPE", "h->u32", ent)
    local okm, model = call("ENTITY::GET_ENTITY_MODEL", "h->u64", ent)
    if not okm or type(model) ~= "string" then
        return
    end
    local what = if okt and kind == 1 then "pedone" elseif okt and kind == 2 then "veicolo" elseif okt and kind == 3 then "oggetto" else "?"
    if model ~= ar.last then
        ar.last = model
        local x, y, z = pos(ent)
        toast(string.format(X.T("Mirato: %s %s"), what, model))
        log(string.format("modello mirato: %s %s a %.1f, %.1f, %.1f", what, model, x or 0, y or 0, z or 0))
    end
end

-- Il cane ------------------------------------------------------------------------------------------
-- Lo adotti a mod spenta vicino a un animale vero (con la mod accesa gli animali spariscono): si salva il
-- suo modello. A mod accesa ne nasce uno uguale accanto a te (VISE::_CREATE_PED, come il mercante), ti segue,
-- morde gli zombie vicini, ha una barra sua. In auto sparisce e ricompare quando scendi. Se muore, lo perdi.
-- Nativi: firme gia' usate in questo script (zombie e mercante) o dal database VISE 1.0.2.1.
function X.dog_model_of(ped: string): string?
    local okm, model = call("ENTITY::GET_ENTITY_MODEL", "h->u64", ped)
    if okm and type(model) == "string" then
        return string.lower(model)
    end
    return nil
end

function X.dog_setup(ped: string)
    local dg = S.dog
    local me = player_ped()
    call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", ped, true, true)
    call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, true)
    ai("keep", "PED::SET_PED_KEEP_TASK", "h,b->", ped, true)
    call("ENTITY::SET_ENTITY_MAX_HEALTH", "h,i32->", ped, 100 + C.DOG_HP)
    set_health(ped, 100 + C.DOG_HP * clamp(dg.hp or 1, 0.05, 1))
    if me ~= nil then
        local okg, grp = call("PED::GET_PED_RELATIONSHIP_GROUP_HASH", "h->u32", me)
        if okg and type(grp) == "number" then
            call("PED::SET_PED_RELATIONSHIP_GROUP_HASH", "h,u32->", ped, grp)
        end
    end
    -- come il mercante: chi nasce da _CREATE_PED puo' arrivare invisibile
    call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", ped, true)
    call("ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", ped, 255, false)
    X.dog_dress_start(ped)
    call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", dg.model)
    FRIENDS[ped] = true
    dg.ped, dg.pending, dg.fail, dg.target, dg.task_t = ped, nil, 0, nil, 0
    log("cane: e' arrivato (" .. tostring(dg.model) .. ")")
end

-- chiamata da scan_peds per ogni animale: true = e' il tuo cane (non va tolto)
function X.dog_claim(ped: string, px: number, py: number, pz: number): boolean
    local dg = S.dog
    if dg == nil then
        return false
    end
    if dg.ped == ped then
        return true
    end
    local pd = dg.pending
    if dg.ped == nil and pd ~= nil and pd.phase == "find" and not pd.known[ped] and dist3(px, py, pz, pd.x, pd.y, pd.z) < 15
        and X.dog_model_of(ped) == dg.model then
        X.dog_setup(ped)
        dg.fail = 0
        return true
    end
    return false
end

-- il manto salvato: VISE::_REQUEST_MODEL_OUTFIT (ricettario VISE, "Dressing a Ped in a Model's Outfit"),
-- poi MISC::_HAS_OUTFIT_REQUEST_LOADED e INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED; nel frattempo resta trasparente
X.NO_REQ = string.rep("\0", 16)
function X.dog_dress_start(ped: string)
    local dg = S.dog
    if dg == nil or dg.outfit == nil then
        return
    end
    local okc, cur = pcall(vise.native.call, "PED::_GET_EQUIPPED_OUTFIT_FOR_PED", "h->u32", ped)
    if okc and cur == dg.outfit then
        return -- e' gia' lui
    end
    local okr, req = pcall(vise.native.call, "VISE::_REQUEST_MODEL_OUTFIT", "u64,u32->h", dg.model, dg.outfit)
    if not okr or type(req) ~= "string" or req == X.NO_REQ then
        log("cane: il manto salvato non si carica (" .. tostring(req) .. ")")
        return
    end
    call("ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", ped, 0, false)
    dg.dress = { req = req, t = S.clock, ped = ped }
end

function X.dog_dress_tick()
    local dg = S.dog
    local d = if dg ~= nil then dg.dress else nil
    if d == nil then
        return
    end
    local done, why = false, nil
    if not valid(d.ped) then
        done = true
    else
        local okl, loaded = pcall(vise.native.call, "MISC::_HAS_OUTFIT_REQUEST_LOADED", "h->b", d.req)
        if okl and loaded == true then
            pcall(vise.native.call, "INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED", "h,h,b->b", d.ped, d.req, false)
            local okc, cur = pcall(vise.native.call, "PED::_GET_EQUIPPED_OUTFIT_FOR_PED", "h->u32", d.ped)
            why = if okc and cur == (dg :: any).outfit then "manto rimesso" else "manto applicato, il gioco dice " .. tostring(cur)
            done = true
        elseif not okl or S.clock - d.t > 4 then
            why = "manto non caricato in tempo"
            done = true
        end
        if done then
            call("ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", d.ped, 255, false)
        end
    end
    if done then
        pcall(vise.native.call, "MISC::_RELEASE_OUTFIT_REQUEST", "h->", d.req)
        ;(dg :: any).dress = nil
        if why ~= nil and not (dg :: any).dress_logged then
            (dg :: any).dress_logged = true
            log("cane: " .. why)
        end
    end
end

function X.dog_fail()
    local dg = S.dog
    if dg == nil then
        return
    end
    dg.pending = nil
    dg.fail = (dg.fail or 0) + 1
    -- dopo 3 tentativi non si arrende: riprova piu' piano (ogni 45 s), cosi' torna da solo
    dg.retry_t = S.clock + (if dg.fail >= 3 then 45 else 10)
    call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", dg.model)
    if dg.fail == 3 then
        toast(X.T("Il cane non riesce ad arrivare: prova ad adottarne un altro (modello non supportato?)"))
    end
end

function X.dog_store(why: string)
    local dg = S.dog
    if dg == nil then
        return
    end
    local ped = dg.ped
    if ped ~= nil then
        local okh, h = call("ENTITY::GET_ENTITY_HEALTH", "h->i32", ped)
        if okh and type(h) == "number" and h > 100 then
            dg.hp = clamp((h - 100) / C.DOG_HP, 0.05, 1)
        end
        FRIENDS[ped] = nil
        delete_entity(ped, "ped")
    end
    dg.ped, dg.pending, dg.target = nil, nil, nil
    log("cane: messo via (" .. why .. ")")
    save_state()
end

function X.dog_died()
    local dg = S.dog
    if dg ~= nil and dg.ped ~= nil then
        FRIENDS[dg.ped] = nil
    end
    S.dog = nil
    X.banner(X.T("IL TUO CANE E' MORTO"), X.T("Ti ha difeso fino alla fine"))
    log("cane: morto")
    save_state()
end

function X.dog_adopt(me: string)
    if S.on then
        toast(X.T("Spegni la modalita' zombie e avvicinati a un cane vero: con la mod accesa gli animali spariscono"))
        return
    end
    local mx, my, mz = pos(me)
    if mx == nil then
        return
    end
    local best, best_d = nil, 6.0
    for _, ped in nearby_peds(me) do
        if is_human(ped) == false and not is_dead(ped) then
            local px, py, pz = pos(ped)
            if px ~= nil then
                local d = dist3(px :: number, py :: number, pz :: number, mx :: number, my :: number, mz :: number)
                if d < best_d then
                    best, best_d = ped, d
                end
            end
        end
    end
    if best == nil then
        toast(X.T("Nessun animale entro 6 metri: avvicinati di piu' al cane"))
        return
    end
    local model = X.dog_model_of(best)
    if model == nil then
        toast(X.T("Non riesco a leggere questo animale"))
        return
    end
    local had = S.dog ~= nil
    -- il manto (colore del pelo) e' un "outfit" del modello: lo salvo per rimetterlo uguale ogni volta
    local oko, outfit = pcall(vise.native.call, "PED::_GET_EQUIPPED_OUTFIT_FOR_PED", "h->u32", best)
    S.dog = { model = model, hp = 1.0, outfit = if oko and type(outfit) == "number" and outfit ~= 0 then outfit else nil }
    log("cane: manto " .. (if S.dog.outfit then string.format("0x%08X", S.dog.outfit) else "non letto"))
    save_state()
    toast(if had then X.T("Nuovo cane adottato: accendi la mod e ti seguira'")
        else X.T("Cane adottato! Accendi la mod: ti segue e morde gli zombie"))
    log("cane adottato: modello " .. model)
end

function X.dog_release()
    if S.dog == nil then
        toast(X.T("Non hai un cane"))
        return
    end
    X.dog_store("lasciato andare")
    S.dog = nil
    save_state()
    toast(X.T("Hai lasciato andare il cane"))
end

function X.dog_feed(me: string): boolean
    local dg = S.dog
    if dg == nil then
        toast(X.T("Non hai un cane: adottalo a mod spenta (F4)"))
        return false
    end
    local ped = dg.ped
    if ped == nil or not valid(ped) then
        toast(X.T("Il cane non e' qui"))
        return false
    end
    local mx, my, mz = pos(me)
    local px, py, pz = pos(ped)
    if mx == nil or px == nil or dist3(px :: number, py :: number, pz :: number, mx :: number, my :: number, mz :: number) > 8 then
        toast(X.T("Chiama il cane vicino a te per dargli da mangiare"))
        return false
    end
    local okh, h = call("ENTITY::GET_ENTITY_HEALTH", "h->i32", ped)
    local cur = if okh and type(h) == "number" then clamp((h - 100) / C.DOG_HP, 0, 1) else (dg.hp or 1)
    if cur >= 0.98 then
        toast(X.T("Il cane e' gia' in forma"))
        return false
    end
    dg.hp = math.min(1, cur + C.DOG_FOOD)
    set_health(ped, 100 + C.DOG_HP * dg.hp)
    toast(string.format(X.T("Il cane mangia: vita %d%%"), math.floor(dg.hp * 100 + 0.5)))
    return true
end

function X.dog_tick(me: string, dt: number, in_vehicle: boolean)
    local dg = S.dog
    if dg == nil or not C.DOG then
        return
    end
    X.dog_dress_tick()
    dg.t = (dg.t or 0) - dt
    if dg.t > 0 then
        return
    end
    dg.t = 0.4
    if in_vehicle or is_dead(me) then
        if dg.ped ~= nil then
            X.dog_store(if in_vehicle then "sei in auto" else "sei morto")
        end
        dg.pending = nil
        dg.fail = 0 -- scendendo dall'auto riprova subito, anche se prima non era arrivato
        dg.retry_t = 0
        return
    end
    local mx, my, mz = pos(me)
    if mx == nil then
        return
    end
    local ped = dg.ped
    if ped == nil then
        -- come il mercante: prima carico il modello, poi lo creo, poi lo cerco tra i pedoni vicini
        local pd = dg.pending
        if pd == nil then
            if S.clock < (dg.retry_t or 0) then
                return
            end
            call("STREAMING::REQUEST_MODEL", "u64->", dg.model)
            dg.pending = { phase = "load", t = S.clock }
            return
        end
        if pd.phase == "load" then
            local okl, loaded = call("STREAMING::HAS_MODEL_LOADED", "u64->b", dg.model)
            if okl and loaded == true then
                local okh, hd = call("ENTITY::GET_ENTITY_HEADING", "h->f32", me)
                local a = math.rad(if okh and type(hd) == "number" then hd else 0)
                local x, y = (mx :: number) + math.sin(a) * 2.5, (my :: number) - math.cos(a) * 2.5 -- dietro di te
                local gz = X.ground_z(x, y, mz :: number) or ((mz :: number) - 1.0)
                local known = {}
                for _, p in nearby_peds(me) do
                    known[p] = true
                end
                local okc, taken = pcall(vise.native.call, "VISE::_CREATE_PED", "u64,v3,f32->i32", dg.model, x, y, gz + 0.5,
                    (if okh and type(hd) == "number" then hd else 0))
                if okc and taken == 1 then
                    dg.pending = { phase = "find", x = x, y = y, z = gz, t = S.clock, known = known }
                else
                    log("cane: creazione rifiutata (" .. tostring(taken) .. ")")
                    X.dog_fail()
                end
            elseif S.clock - pd.t > 8 then
                log("cane: modello non caricato (" .. tostring(dg.model) .. ")")
                X.dog_fail()
            end
            return
        end
        -- find: lo cerco io (lo stesso fa scan_peds, che non lo cancella)
        for _, p in nearby_peds(me) do
            if not pd.known[p] then
                local px, py, pz = pos(p)
                if px ~= nil and X.dog_claim(p, px :: number, py :: number, pz :: number) then
                    return
                end
            end
        end
        if S.clock - pd.t > 6 then
            local seen = {}
            for _, p in nearby_peds(me) do
                if not pd.known[p] and #seen < 5 then
                    table.insert(seen, (X.dog_model_of(p) or "?") .. (if is_human(p) == false then X.T(" animale") else X.T(" umano")))
                end
            end
            log("cane: non trovato dopo la creazione (" .. tostring(dg.model) .. "); nuovi vicini: "
                .. (if #seen > 0 then table.concat(seen, ", ") else "nessuno"))
            X.dog_fail()
        end
        return
    end
    if not valid(ped) then
        FRIENDS[ped] = nil
        dg.ped = nil
        return
    end
    if is_dead(ped) then
        X.dog_died()
        return
    end
    local px, py, pz = pos(ped)
    if px == nil then
        return
    end
    local dme = dist3(px :: number, py :: number, pz :: number, mx :: number, my :: number, mz :: number)
    -- vita: gli zombie che gli stanno addosso lo consumano (resistente, ma non immortale)
    local okh, h = call("ENTITY::GET_ENTITY_HEALTH", "h->i32", ped)
    local hp = if okh and type(h) == "number" then clamp((h - 100) / C.DOG_HP, 0, 1) else (dg.hp or 1)
    local near, best, best_d = 0, nil, C.DOG_RANGE
    for zp, z in S.zombies do
        if z.dead_t == nil then
            local zx, zy, zz = pos(zp)
            if zx ~= nil then
                if dist3(zx :: number, zy :: number, zz :: number, px :: number, py :: number, pz :: number) < 1.8 then
                    near += 1
                end
                local dz = dist3(zx :: number, zy :: number, zz :: number, mx :: number, my :: number, mz :: number)
                if dz < best_d then
                    best, best_d = zp, dz
                end
            end
        end
    end
    if near > 0 then
        hp = math.max(0, hp - near * C.DOG_WEAR * 0.4 / C.DOG_HP)
        if hp <= 0 then
            set_health(ped, 0)
            X.dog_died()
            return
        end
        set_health(ped, 100 + C.DOG_HP * hp)
        if hp < 0.3 and (dg.warned or 0) < S.clock - 60 then
            dg.warned = S.clock
            toast(X.T("Il cane e' ferito: dagli le crocchette"))
        end
    end
    dg.hp = hp
    -- incastrato: tu ti allontani e lui non si avvicina da 3 secondi (porte, scale, ostacoli), o e' su un altro piano
    local stuck = false
    if dme > 7 and dg.target == nil then
        if dg.stuck_d == nil or dme < dg.stuck_d - 1.0 then
            dg.stuck_d, dg.stuck_t = dme, S.clock
        elseif S.clock - (dg.stuck_t or S.clock) > 3.0 then
            stuck = true
        end
    else
        dg.stuck_d, dg.stuck_t = nil, nil
    end
    if math.abs((pz :: number) - (mz :: number)) > 3.5 and dme > 5 then
        stuck = true
    end
    if dme > C.DOG_TELEPORT or stuck then
        dg.stuck_d, dg.stuck_t = nil, nil
        local okd, hd = call("ENTITY::GET_ENTITY_HEADING", "h->f32", me)
        local a = math.rad(if okd and type(hd) == "number" then hd else 0)
        local x, y = (mx :: number) + math.sin(a) * 1.2, (my :: number) - math.cos(a) * 1.2
        local gz = X.ground_z(x, y, mz :: number) or ((mz :: number) - 1.0)
        if math.abs(gz - ((mz :: number) - 1.0)) > 1.5 then
            gz = (mz :: number) - 1.0 -- in casa il terreno sotto puo' essere un altro piano: resto alla tua quota
        end
        call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, x, y, gz, false, false, false, 0.0)
        dg.target, dg.task_t = nil, 0
        return
    end
    if best ~= nil then
        -- all'attacco: corre addosso allo zombie e lo morde (il morso lo fa lo script: il combattimento
        -- del gioco sugli animali fa solo abbaiare e saltellare)
        local z = S.zombies[best]
        local zx, zy, zz = pos(best)
        local dz = if zx ~= nil then dist3(zx :: number, zy :: number, zz :: number, px :: number, py :: number, pz :: number) else 99
        call("PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", ped, 1.35)
        if best ~= dg.target or S.clock - (dg.task_t or 0) > 1.5 then
            dg.target, dg.task_t = best, S.clock
            if dz > C.DOG_BITE_DIST then
                ai("dog", "TASK::TASK_GO_TO_ENTITY", "h,h,i32,f32,f32->", ped, best, -1, 0.5, 3.0)
            else
                ai("dogcharge", "TASK::TASK_COMBAT_ANIMAL_CHARGE_PED", "h,h->", ped, best)
            end
        end
        if dz <= C.DOG_BITE_DIST and z ~= nil and S.clock - (dg.bite_t or 0) >= C.DOG_BITE_EVERY then
            dg.bite_t = S.clock
            local okz, zh = call("ENTITY::GET_ENTITY_HEALTH", "h->i32", best)
            local okzm, zmax = call("ENTITY::GET_ENTITY_MAX_HEALTH", "h->i32", best)
            if okz and type(zh) == "number" then
                local span = math.max(100, (if okzm and type(zmax) == "number" then zmax else 200) - 100)
                local nh = zh - math.max(40, span * C.DOG_BITE)
                z.dog_kill = true
                set_health(best, if nh <= 100 then 0 else nh)
                if not dg.bit_logged then
                    dg.bit_logged = true
                    log(string.format("cane: primo morso (vita zombie %d -> %d)", zh, math.max(0, math.floor(nh))))
                end
            end
        end
    else
        local far = dme > 4
        call("PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", ped, if far then 1.4 else 1.1)
        if dg.target ~= nil or S.clock - (dg.task_t or 0) > 5 or (far and S.clock - (dg.task_t or 0) > 1.0) then
            dg.target, dg.task_t = nil, S.clock
            ai("dog", "TASK::TASK_FOLLOW_TO_OFFSET_OF_ENTITY", "h,h,v3,f32,i32,f32,u64,u64,b,u64,b->", ped, me,
                -0.7, -1.0, 0.0, 3.0, -1, 1.0, "0x0000000000000000", "0x0000000000000000", true, "0x0000000000000000", false)
        end
    end
end

-- cambio personaggio a mod accesa: si sconsiglia (si fa a mod spenta), ma se succede borsa, depositi e barre
-- restano gli stessi e le impostazioni del pedone si rifanno sul nuovo personaggio
function X.switch_check(me: string)
    if S.me_last == me then
        return
    end
    local first = S.me_last == nil
    S.me_last = me
    if first then
        return
    end
    regen_off(me, true)
    law_off(me, true)
    table.clear(S.ammo_seen)
    S.fat_level = nil
    toast(X.T("Hai cambiato personaggio: fallo a mod spenta (borsa e depositi restano)"))
    log("cambio personaggio a mod accesa: impostazioni rifatte sul nuovo personaggio")
end

-- Orde ------------------------------------------------------------------------------------------
X.HORDE_WARN_TXT = { X.T("Un'orda ti ha visto"), X.T("Un'orda ti ha fiutato"), X.T("Senti dei passi... tanti passi"),
    X.T("Qualcosa si muove all'orizzonte"), X.T("Le urla si avvicinano"), X.T("Non sei piu' solo"), X.T("Hanno sentito il tuo odore"),
    X.T("La strada si riempie di ombre"), X.T("Arrivano. Tutti quanti") }
X.HORDE_ON_TXT = { X.T("L'ORDA E' QUI"), X.T("SONO ARRIVATI"), X.T("CORRI O COMBATTI"), X.T("TIENI DURO"), X.T("NON FARTI CIRCONDARE") }
X.HORDE_WIN_TXT = { X.T("Orda respinta"), X.T("Sei ancora vivo"), X.T("Silenzio, per ora"), X.T("Ce l'hai fatta") }

function X.pick(t: { string }): string
    return t[rand_int(1, #t)]
end

-- scritta grande in alto, con un po' di stile (l'orda), mentre i toast restano in basso
function X.banner(title: string, sub: string?)
    S.banner = { title = title, sub = sub, t = S.clock }
end

function X.horde_schedule()
    S.horde_next = S.clock + (C.HORDE_EVERY_MIN + rand() * (C.HORDE_EVERY_MAX - C.HORDE_EVERY_MIN)) * 60
end

function X.horde_start(now: boolean)
    if S.horde ~= nil then
        return
    end
    S.horde = { phase = "warn", t = if now then 8.0 else C.HORDE_WARN, call_t = 0, died = false }
    X.banner(X.pick(X.HORDE_WARN_TXT), X.T("Preparati: arriva un'orda"))
    X.play("leonida_zombie/suoni/urlo_lontano.wav")
    log("orda: avviso")
end

function X.horde_end(why: string)
    local h = S.horde
    S.horde = nil
    X.horde_schedule()
    if why == "fine" and h ~= nil and not h.died then
        local g = bag_grid()
        local got = {}
        for _ = 1, rand_int(2, 3) do
            local id = pick_weighted(HORDE_REWARD)
            if id ~= "-" and auto_place(g, id) then
                table.insert(got, ITEMS[id].nome)
            end
        end
        S.bag.items = g.items
        X.banner(X.pick(X.HORDE_WIN_TXT), X.T("L'orda e' finita"))
        toast(if #got > 0 then X.T("Tra i corpi trovi: ") .. table.concat(got, ", ")
            else X.T("Tra i corpi c'era roba, ma la borsa e' piena"))
        save_state()
    elseif why == "rifugio" and not C.SIEGE then
        toast(X.T("Ti sei chiuso nel rifugio: l'orda si disperde"))
    end
    log("orda finita: " .. why)
end

function X.horde_tick(me: string, dt: number)
    if not C.HORDES then
        if S.horde ~= nil then
            X.horde_end("spenta")
        end
        return
    end
    if S.horde_next == nil then
        X.horde_schedule()
    end
    local h = S.horde
    if h == nil then
        if S.clock >= (S.horde_next :: number) then
            if vehicle_of(me) ~= nil or S.in_safe then
                S.horde_next = S.clock + 60 -- riprova tra un minuto
            else
                X.horde_start(false)
            end
        end
        return
    end
    if is_dead(me) then
        h.died = true
        X.horde_end("morto")
        return
    end
    if S.in_safe then
        -- al rifugio l'orda non si disperde: diventa un assalto al rifugio, ti cercano e basta
        local left = if h.phase == "on" then h.t else C.HORDE_SECONDS
        X.horde_end("rifugio")
        if C.SIEGE and S.siege == nil then
            X.siege_begin(math.max(60, left), X.T("L'orda ti ha seguito al rifugio: difenditi!"))
            X.banner(X.T("TI HANNO SEGUITO"), X.T("L'orda e' al rifugio"))
        end
        return
    end
    h.t -= dt
    if h.phase == "warn" then
        if h.t <= 0 then
            h.phase = "on"
            h.t = C.HORDE_SECONDS
            X.banner(X.pick(X.HORDE_ON_TXT), X.T("Resisti ") .. math.floor(C.HORDE_SECONDS / 60 + 0.5) .. X.T(" minuti"))
            S.loud_t = S.clock
        end
        return
    end
    h.call_t -= dt
    if h.call_t <= 0 then
        h.call_t = 5
        local mx, my, mz = pos(me)
        if mx ~= nil then
            X.make_noise(mx :: number, my :: number, mz :: number, C.HORDE_CALL, me)
        end
    end
    if h.t <= 0 then
        X.horde_end("fine")
    end
end

-- Assedio al rifugio ---------------------------------------------------------------------------
function X.siege_begin(seconds: number, msg: string)
    S.siege = { t = seconds, spawned = 0, spawn_t = 2.0, model = MERCHANT_MODELS[rand_int(1, #MERCHANT_MODELS)] }
    call("STREAMING::REQUEST_MODEL", "u64->", S.siege.model)
    for _, z in S.zombies do
        if z.dead_t == nil then
            z.siege = true -- chi ti stava gia' inseguendo resta all'assedio (non sparisce vicino al rifugio)
        end
    end
    toast(msg)
    X.play("leonida_zombie/suoni/urlo_lontano.wav")
    log(string.format("assalto al rifugio (%.0f s)", seconds))
end

function X.siege_tick(me: string, dt: number)
    local sg = S.siege
    if sg == nil then
        -- un tiro solo per ogni arrivo al rifugio (2 su 10), poi parte entro 30 s - 5 min se resti li'
        local here = S.in_safe and S.safe ~= nil
        if here and not S.siege_visit then
            S.siege_visit = true
            S.siege_at = nil
            local chance = S.siege_chance or (C.SIEGE_CHANCE_MIN + C.SIEGE_CHANCE_MAX) / 2
            if C.SIEGE and S.horde == nil and S.clock >= S.siege_next and rand() < chance then
                S.siege_chance = C.SIEGE_CHANCE_MIN
                S.siege_at = S.clock + C.SIEGE_DELAY_MIN + rand() * (C.SIEGE_DELAY_MAX - C.SIEGE_DELAY_MIN)
                log(string.format("rifugio: assalto tra %.0f s se resti qui", S.siege_at - S.clock))
            else
                S.siege_chance = math.min(C.SIEGE_CHANCE_MAX, chance + C.SIEGE_CHANCE_STEP)
            end
        elseif not here and S.siege_visit then
            -- conta come uscita solo se ti allontani davvero (niente tiri nuovi entrando e uscendo dalla porta)
            S.siege_out = (S.siege_out or 0) + dt
            if S.siege_out >= 60 then
                S.siege_visit, S.siege_at, S.siege_out = nil, nil, 0
            end
            return
        end
        S.siege_out = 0
        if here and S.siege_at ~= nil and S.clock >= S.siege_at then
            S.siege_at = nil
            if C.SIEGE and S.horde == nil then
                X.siege_begin(C.SIEGE_SECONDS, X.T("Ti hanno fiutato: un gruppo sta arrivando al rifugio!"))
            end
        end
        return
    end
    sg.t -= dt
    -- pochi zombie intorno? ne nasce uno ogni 4 s a 40 m dal rifugio (VISE::_CREATE_PED, come il mercante)
    sg.spawn_t -= dt
    if sg.spawn_t <= 0 and S.safe ~= nil and sg.spawned < C.SIEGE_MAX_SPAWN then
        sg.spawn_t = 4.0
        local n = 0
        for _, z in S.zombies do
            if z.dead_t == nil and z.siege then
                n += 1
            end
        end
        if n < C.SIEGE_TARGET then
            local okl, loaded = call("STREAMING::HAS_MODEL_LOADED", "u64->b", sg.model)
            if okl and loaded == true then
                local sf = S.safe :: any
                local a = rand() * 6.2832
                local x, y = sf.x + math.cos(a) * C.SIEGE_SPAWN_DIST, sf.y + math.sin(a) * C.SIEGE_SPAWN_DIST
                local gz = X.ground_z(x, y, sf.z)
                if gz ~= nil then
                    local okc, taken = pcall(vise.native.call, "VISE::_CREATE_PED", "u64,v3,f32->i32", sg.model, x, y, gz + 1.0, rand() * 6.28)
                    if okc and taken == 1 then
                        sg.spawned += 1
                        if sg.spawned == 1 then
                            log("assedio: zombie creati intorno al rifugio")
                        end
                    elseif not sg.create_logged then
                        sg.create_logged = true
                        log("assedio: creazione rifiutata (" .. tostring(taken) .. ")")
                    end
                end
            else
                call("STREAMING::REQUEST_MODEL", "u64->", sg.model)
            end
        end
    end
    if sg.t <= 0 or S.safe == nil then
        S.siege = nil
        S.siege_next = S.clock + C.SIEGE_COOLDOWN
        call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", sg.model)
        for ped, z in S.zombies do
            if z.siege then
                z.siege = nil
                if z.dead_t == nil then
                    -- se ne vanno a vagare; chi e' entrato ti rivede e va ucciso
                    z.aware = false
                    call("TASK::TASK_WANDER_STANDARD", "h,f32,i32->", ped, 10.0, 10)
                end
            end
        end
        toast(X.T("L'assalto e' finito: i rimasti se ne vanno"))
        log("assalto finito")
        save_state()
    end
end

-- Stanchezza (stamina: _SET_STAMINA_DEPLETION/RECHARGE_MULTIPLIER e SET_PED_MOVE_RATE_OVERRIDE, elenco verificato VISE)
function X.fatigue_level(): number
    local f = S.fatigue
    if not C.FATIGUE or f < 60 then
        return 0
    elseif f < 80 then
        return 1
    elseif f < 92 then
        return 2
    end
    return 3
end

X.FATIGUE_FX = { [0] = { 1.0, 1.0, 1.0 }, [1] = { 1.3, 0.8, 1.0 }, [2] = { 1.7, 0.6, 0.95 }, [3] = { 2.3, 0.4, 0.9 } }

function X.fatigue_apply(me: string, level: number)
    local fx = X.FATIGUE_FX[level]
    ai("stamina", "PED::_SET_STAMINA_DEPLETION_MULTIPLIER", "h,f32->", me, fx[1])
    ai("stamina", "PED::_SET_STAMINA_RECHARGE_MULTIPLIER", "h,f32->", me, fx[2])
    if fx[3] >= 1.0 then
        call("PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", me, 1.0)
    end
end

function X.fatigue_tick(me: string, dt: number)
    if not C.FATIGUE then
        if (S.fat_level or 0) ~= 0 then
            S.fat_level = 0
            X.fatigue_apply(me, 0)
        end
        return
    end
    if S.resting then
        S.fatigue = clamp(S.fatigue - dt * 100 / (C.SLEEP_MINUTES * 60), 0, 100)
    else
        S.fatigue = clamp(S.fatigue + dt * 100 / (C.FATIGUE_MINUTES * 60), 0, 100)
    end
    local lv = X.fatigue_level()
    S.fat_apply_t = (S.fat_apply_t or 0) - dt
    if lv ~= (S.fat_level or 0) or S.fat_apply_t <= 0 then
        if lv > (S.fat_level or 0) then
            toast(({ X.T("Sei stanco: il fiato dura meno"), X.T("Sei molto stanco: dormi al rifugio"),
                X.T("Sei sfinito: ti trascini") })[lv])
        elseif lv == 0 and (S.fat_level or 0) > 0 then
            toast(X.T("Ti sei riposato"))
        end
        S.fat_level = lv
        S.fat_apply_t = 5
        X.fatigue_apply(me, lv)
    end
end

-- passo piu' lento quando sei sfinito (il gioco lo vuole ogni frame)
function X.fatigue_frame(me: string)
    local lv = S.fat_level or 0
    if lv >= 2 and C.FATIGUE then
        call("PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", me, X.FATIGUE_FX[lv][3])
    end
end

-- Animazioni di mangiare e bere: scenari del gioco verificati sulla 1.0.2.1 (elenco del menu VISE),
-- avviati con TASK_START_SCENARIO_IN_PLACE_HASH (firma della libreria npc_director di VISE).
-- Lo scenario e' solo animazione: non tocca vita, stamina o focus del gioco.
X.ANIM_SCENARIO = { eat = "stand_eat_handheldfood", drink = "stand_drink" }

function X.anim_danger(me: string, radius: number): boolean
    local mx, my, mz = pos(me)
    if mx == nil then
        return true
    end
    for zp, z in S.zombies do
        if z.aware and z.dead_t == nil then
            local zx, zy, zz = pos(zp)
            if zx ~= nil and dist3(zx :: number, zy :: number, zz :: number, mx :: number, my :: number, mz :: number) < radius then
                return true
            end
        end
    end
    return false
end

function X.anim_tick(me: string, dt: number)
    local req = S.anim_req
    if req ~= nil then
        S.anim_req = nil
        if C.EAT_ANIM and S.anim == nil and vehicle_of(me) == nil and not X.anim_danger(me, C.ANIM_SAFE) then
            local ok_r, rag = call("PED::IS_PED_RAGDOLL", "h->b", me)
            if not (ok_r and rag == true) then
                if S.open then
                    close_bag(false)
                end
                local name = X.ANIM_SCENARIO[req]
                local ok = call("TASK::TASK_START_SCENARIO_IN_PLACE_HASH", "h,u32,i32,b,u32,f32,b->", me,
                    vise.joaat(name), C.ANIM_MS, true, 0, 0.0, false)
                S.anim = { t = C.ANIM_MS / 1000 + 2.0, check = 1.2, name = name, called = ok }
            end
        end
    end
    local a = S.anim
    if a == nil then
        return
    end
    a.t -= dt
    a.check -= dt
    if a.check <= 0 and not a.checked then
        a.checked = true
        local ok, active = ai("scenario", "TASK::IS_PED_ACTIVE_IN_SCENARIO", "h,b->b", me, false)
        X.anim_logged = X.anim_logged or {}
        if not X.anim_logged[a.name] then
            X.anim_logged[a.name] = true
            log(string.format("animazione %s: chiamata %s, in corso %s", a.name, tostring(a.called),
                if ok then tostring(active) else "non leggibile"))
        end
    end
    -- uno zombie ti arriva addosso: interrompi e ridai il controllo
    if a.checked and X.anim_danger(me, C.ANIM_BREAK) then
        call("TASK::CLEAR_PED_TASKS", "h,b->", me, true)
        S.anim = nil
        return
    end
    if a.t <= 0 then
        S.anim = nil
    end
end

---------------------------------------------------------------------------------------------------
-- Borsa
---------------------------------------------------------------------------------------------------
local function grid_of(panel: string): any
    if panel == "box" and S.box ~= nil then
        return S.box
    end
    return bag_grid()
end

local function open_bag(box: any?)
    S.box = box
    S.open = true
    S.held = nil
    S.panel = if box ~= nil and #box.items > 0 then "box" else "bag"
    S.cx, S.cy = 0, 0
    table.clear(S.rep)
    if C.SLOWMO_BAG then
        set_slowmo(true)
    end
end

close_bag = function(silent: boolean)
    local h = S.held
    if h ~= nil then
        local w, hh = size_of(h.it)
        h.it.r = h.r
        w, hh = size_of(h.it)
        if fits(h.from, w, hh, h.x, h.y, nil) then
            h.it.x, h.it.y = h.x, h.y
            table.insert(h.from.items, h.it)
        elseif X.place_units(h.from, h.it.id, X.qty(h.it)) < X.qty(h.it) then
            toast(X.T("Buttato: ") .. ITEMS[h.it.id].nome)
        end
        S.held = nil
    end
    S.open = false
    S.box = nil
    S.close_block = 0.35
    set_slowmo(false)
    if not silent then
        save_state()
    end
end

local function held_dir(dir: string): boolean
    local pad = { up = "DPAD_UP", down = "DPAD_DOWN", left = "DPAD_LEFT", right = "DPAD_RIGHT" }
    local key = { up = "UP", down = "DOWN", left = "LEFT", right = "RIGHT" }
    local okp, p = pcall(vise.input.pad_is_down, pad[dir])
    if (okp and p == true) or vise.input.is_down(key[dir]) then
        return true
    end
    local okx, lx = pcall(vise.input.pad_axis, "LX")
    local oky, ly = pcall(vise.input.pad_axis, "LY")
    lx = if okx and type(lx) == "number" then lx else 0
    ly = if oky and type(ly) == "number" then ly else 0
    return (dir == "up" and ly > 0.6) or (dir == "down" and ly < -0.6) or (dir == "left" and lx < -0.6)
        or (dir == "right" and lx > 0.6)
end

local function dir_pressed(dir: string, dt: number): boolean
    if not held_dir(dir) then
        S.rep[dir] = nil
        return false
    end
    local t = S.rep[dir]
    if t == nil then
        S.rep[dir] = -0.35
        return true
    end
    t += dt
    if t >= 0.09 then
        S.rep[dir] = 0
        return true
    end
    S.rep[dir] = t
    return false
end

local function btn(pad: string, key: string): boolean
    local ok, p = pcall(vise.input.pad_just_pressed, pad)
    return (ok and p == true) or vise.input.just_pressed(key)
end

local function block_game()
    for _, h in BLOCK_BAG do
        call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, h, false)
    end
end
X.block_game = block_game
X.dir_pressed = dir_pressed
X.btn = btn

local function take_all()
    if S.box == nil then
        return
    end
    local g = bag_grid()
    local moved, left = 0, 0
    for i = #S.box.items, 1, -1 do
        local it = S.box.items[i]
        local q = X.qty(it)
        local put = X.place_units(g, it.id, q)
        moved += put
        if put >= q then
            table.remove(S.box.items, i)
        else
            it.n = q - put
            left += q - put
        end
    end
    S.bag.items = g.items
    if left > 0 then
        toast(string.format(X.T("Presi %d oggetti, %d non ci stanno"), moved, left))
    elseif moved > 0 then
        toast(string.format(X.T("Presi %d oggetti"), moved))
    end
end

---------------------------------------------------------------------------------------------------
-- Banco di lavoro (crafting): ingredienti presi dalla borsa
---------------------------------------------------------------------------------------------------
function X.count_in_bag(id: string): number
    local n = 0
    for _, it in S.bag.items do
        if it.id == id then
            n += X.qty(it)
        end
    end
    return n
end

-- il banco di lavoro sta nel rifugio: si usa quando ci riposi dentro o hai aperto l'armadietto
function X.at_bench(): boolean
    return S.resting or (S.open and S.box ~= nil and S.box == S.locker)
end

-- al banco gli ingredienti si prendono dalla borsa e dall'armadietto del rifugio
function X.count_avail(id: string): number
    local n = X.count_in_bag(id)
    if X.at_bench() then
        for _, it in S.locker.items do
            if it.id == id then
                n += X.qty(it)
            end
        end
    end
    return n
end

function X.can_craft(r: any): boolean
    for _, need in r.need do
        if X.count_avail(need[1]) < need[2] then
            return false
        end
    end
    return true
end

function X.craft(r: any)
    if not X.at_bench() then
        toast(X.T("Il banco di lavoro e' nel rifugio"))
        return
    end
    local g = bag_grid()
    -- copie di borsa e armadietto: si toglie dalle copie (prima la borsa), e solo se tutto torna si tengono
    local function copy(list: any): any
        local out = {}
        for _, it in list do
            table.insert(out, { id = it.id, x = it.x, y = it.y, r = it.r, n = it.n })
        end
        return out
    end
    local bag_left, lock_left = copy(g.items), copy(S.locker.items)
    for _, need in r.need do
        local id, n = need[1], need[2]
        for _, left in { bag_left, lock_left } do
            for i = #left, 1, -1 do
                if n <= 0 then
                    break
                end
                local it = left[i]
                if it.id == id then
                    local take = math.min(n, X.qty(it))
                    n -= take
                    if take >= X.qty(it) then
                        table.remove(left, i)
                    else
                        it.n = X.qty(it) - take
                    end
                end
            end
        end
        if n > 0 then
            toast(X.T("Ti manca: ") .. ITEMS[id].nome)
            return
        end
    end
    local tmp = { w = g.w, h = g.h, items = bag_left }
    local tlk = { w = S.locker.w, h = S.locker.h, items = lock_left }
    local in_locker = 0
    for _ = 1, r.n do
        if not auto_place(tmp, r.out) then
            if auto_place(tlk, r.out) then
                in_locker += 1
            else
                toast(X.T("Non c'e' posto per ") .. ITEMS[r.out].nome .. X.T(" (ne' in borsa ne' nell'armadietto)"))
                return
            end
        end
    end
    S.bag.items = tmp.items
    S.locker.items = tlk.items
    if in_locker > 0 then
        toast(X.T("Borsa piena: messo nell'armadietto"))
    end
    toast(string.format(X.T("Creato: %s%s"), ITEMS[r.out].nome, if r.n > 1 then " x" .. tostring(r.n) else ""))
    log("banco di lavoro: creato " .. r.out)
end

function X.craft_input(dt: number)
    if dir_pressed("up", dt) then
        S.craft_i = if S.craft_i > 1 then S.craft_i - 1 else #X.RECIPES
    end
    if dir_pressed("down", dt) then
        S.craft_i = if S.craft_i < #X.RECIPES then S.craft_i + 1 else 1
    end
    if btn("A", "RETURN") then
        X.craft(X.RECIPES[S.craft_i])
    elseif btn("B", "BACKSPACE") then
        S.panel = "bag"
        S.cx, S.cy = 0, 0
    end
end

local function bag_input(me: string, dt: number)
    block_game()
    local g = grid_of(S.panel)
    local lb, rb = btn("LB", "Q"), btn("RB", "E")
    if (lb or rb) and S.held == nil then
        -- LB/RB: loot <-> borsa <-> banco di lavoro
        local list = if S.box ~= nil then { "box", "bag" } else { "bag" }
        if X.at_bench() then
            table.insert(list, "craft")
        elseif S.box == nil and S.clock - (S.bench_toast_t or -99) > 8 then
            S.bench_toast_t = S.clock
            toast(X.T("Il banco di lavoro e' nel rifugio: aprilo li' dentro (o dall'armadietto)"))
        end
        local i = table.find(list, S.panel) or 1
        i = if rb then i % #list + 1 else (i - 2) % #list + 1
        S.panel = list[i]
        if S.panel ~= "craft" then
            g = grid_of(S.panel)
            S.cx, S.cy = math.min(S.cx, g.w - 1), math.min(S.cy, g.h - 1)
        end
        return
    elseif (lb or rb) and S.box ~= nil then
        S.panel = if S.panel == "bag" then "box" else "bag"
        g = grid_of(S.panel)
        S.cx, S.cy = math.min(S.cx, g.w - 1), math.min(S.cy, g.h - 1)
    end
    if S.panel == "craft" then
        X.craft_input(dt)
        return
    end
    if dir_pressed("left", dt) then
        if S.cx > 0 then
            S.cx -= 1
        elseif S.panel == "bag" and S.box ~= nil then
            S.panel = "box"
            g = grid_of("box")
            S.cx, S.cy = g.w - 1, math.min(S.cy, g.h - 1)
        end
    end
    if dir_pressed("right", dt) then
        if S.cx < g.w - 1 then
            S.cx += 1
        elseif S.panel == "box" then
            S.panel = "bag"
            g = grid_of("bag")
            S.cx, S.cy = 0, math.min(S.cy, g.h - 1)
        end
    end
    if dir_pressed("up", dt) and S.cy > 0 then
        S.cy -= 1
    end
    if dir_pressed("down", dt) and S.cy < g.h - 1 then
        S.cy += 1
    end

    local h = S.held
    local shop = S.box ~= nil and S.box.shop == true and S.panel == "box"
    if shop and h == nil and btn("A", "RETURN") then
        local it = item_at(g, S.cx, S.cy)
        if it ~= nil then
            buy(it)
        end
        return
    elseif shop and h == nil and (btn("X", "R") or btn("Y", "U") or btn("VIEW", "DELETE")) then
        toast(X.T("Dal mercante si compra con A"))
        return
    end
    if btn("A", "RETURN") then
        if h == nil then
            local it = item_at(g, S.cx, S.cy)
            if it ~= nil and S.panel == "box" and S.box ~= nil then
                -- dal loot: dritto nella borsa, nel primo posto libero; se non c'e' posto lo prendi in mano
                local bg = bag_grid()
                local q = X.qty(it)
                local put = X.place_units(bg, it.id, q)
                S.bag.items = bg.items
                if put >= q then
                    remove_item(g, it)
                    toast(X.T("Nella borsa: ") .. ITEMS[it.id].nome .. (if q > 1 then " x" .. tostring(q) else ""))
                elseif put > 0 then
                    it.n = q - put
                    toast(string.format(X.T("Nella borsa %d %s: per gli altri %d non c'e' posto"), put, ITEMS[it.id].nome, q - put))
                else
                    remove_item(g, it)
                    S.held = { it = it, from = g, x = it.x, y = it.y, r = it.r }
                    toast(X.T("Borsa piena: sistemalo tu (frecce, A per posare)"))
                end
            elseif it ~= nil then
                remove_item(g, it)
                S.held = { it = it, from = g, x = it.x, y = it.y, r = it.r }
            end
        else
            local w, hh = size_of(h.it)
            local under = item_at(g, S.cx, S.cy)
            local cap = X.stack_max(h.it.id)
            if under ~= nil and under.id == h.it.id and cap > 1 and X.qty(under) < cap then
                -- sopra una pila dello stesso oggetto: si uniscono
                local move = math.min(cap - X.qty(under), X.qty(h.it))
                under.n = X.qty(under) + move
                if move >= X.qty(h.it) then
                    S.held = nil
                else
                    h.it.n = X.qty(h.it) - move
                end
            elseif fits(g, w, hh, S.cx, S.cy, nil) then
                h.it.x, h.it.y = S.cx, S.cy
                table.insert(g.items, h.it)
                S.held = nil
            else
                toast(X.T("Non ci sta li': ruotalo (X) o spostati"))
            end
        end
    elseif btn("X", "R") then
        if h ~= nil then
            local d = ITEMS[h.it.id]
            if d.w ~= d.h then
                h.it.r = not h.it.r
            end
        else
            take_all()
        end
    elseif btn("Y", "U") then
        local it = if h ~= nil then h.it else item_at(g, S.cx, S.cy)
        if it ~= nil and use_item(it.id, me) then
            local empty = ITEMS[it.id].empty_to
            if empty ~= nil then
                it.id = empty -- la tanica non sparisce: resta vuota (stesse caselle)
            elseif h ~= nil then
                if X.qty(h.it) > 1 then
                    h.it.n = X.qty(h.it) - 1
                else
                    S.held = nil
                end
            else
                X.take_one(g, it)
            end
            local d = ITEMS[it.id]
            if d.bag then
                upgrade_bag(d.bag)
            end
        end
    elseif btn("VIEW", "DELETE") then
        -- butta un pezzo alla volta
        if h ~= nil then
            toast(X.T("Buttato: ") .. ITEMS[h.it.id].nome)
            if X.qty(h.it) > 1 then
                h.it.n = X.qty(h.it) - 1
            else
                S.held = nil
            end
        else
            local it = item_at(g, S.cx, S.cy)
            if it ~= nil then
                X.take_one(g, it)
                toast(X.T("Buttato: ") .. ITEMS[it.id].nome)
            end
        end
    elseif btn("B", "BACKSPACE") then
        if h ~= nil then
            h.it.r = h.r
            local w, hh = size_of(h.it)
            if fits(h.from, w, hh, h.x, h.y, nil) then
                h.it.x, h.it.y = h.x, h.y
                table.insert(h.from.items, h.it)
            else
                X.place_units(h.from, h.it.id, X.qty(h.it))
            end
            S.held = nil
        else
            close_bag(false)
        end
    end
end

---------------------------------------------------------------------------------------------------
-- Saccheggio
---------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------
-- Mercante sopravvissuto: compare a un distributore vicino, non e' uno zombie, non si puo' uccidere
---------------------------------------------------------------------------------------------------
local function cash_in_bag(): number
    local n = 0
    for _, it in S.bag.items do
        if it.id == "contanti" then
            n += X.qty(it)
        end
    end
    return n
end

local function ground_z(x: number, y: number, z: number): number?
    local out_z, out_n = buffer.create(16), buffer.create(16)
    local ok, found = call("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD", "v3,buf,buf->b", x, y, z + 3, out_z, out_n)
    if ok and found == true then
        local gz = buffer.readf32(out_z, 0)
        if gz == gz and math.abs(gz - z) < 8 then
            return gz
        end
    end
    return nil
end

X.ground_z = ground_z -- usata dall'assedio, che sta piu' in alto nel file

local COLOR_YELLOW = 0x96085F9C
local BLIP_STYLE_WAYPOINT = 0x85C4987B

local function blip_remove(id: number?)
    if id == nil then
        return
    end
    local b = buffer.create(4)
    buffer.writei32(b, 0, id)
    pcall(vise.native.call, "MAP::REMOVE_BLIP", "buf->", b)
end

local function blip_style(id: number)
    pcall(vise.native.call, "MAP::_BLIP_OVERRIDE_COLOUR", "i32,b,u32->b", id, true, COLOR_YELLOW)
end

local function blip_at(x: number, y: number, z: number): number?
    local ok, id = pcall(vise.native.call, "MAP::BLIP_ADD_FOR_COORDS", "u32,v3->i32", BLIP_STYLE_WAYPOINT, x, y, z)
    if ok and type(id) == "number" and id ~= 0 then
        blip_style(id)
        return id
    end
    return nil
end

local function blip_on(ent: string): number?
    local ok, id = pcall(vise.native.call, "MAP::BLIP_ADD_FOR_ENTITY", "u32,h,u32,i32,v3,b->i32", BLIP_STYLE_WAYPOINT, ent,
        0, 0, 0, 0, 0, false)
    if ok and type(id) == "number" and id ~= 0 then
        blip_style(id)
        return id
    end
    return nil
end

merchant_reset = function(wait_s: number)
    local m = S.merchant
    blip_remove(m.blip)
    if m.ped ~= nil and valid(m.ped) then
        call("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", m.ped, false)
        delete_entity(m.ped, "ped")
    end
    if m.model ~= nil then
        call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", m.model)
    end
    S.merchant = { phase = "idle", next_t = S.clock + wait_s }
end

local function merchant_stock(): any
    local box = { name = X.T("Mercante sopravvissuto"), w = 6, h = 4, items = {}, shop = true }
    for _ = 1, rand_int(4, 6) do
        auto_place(box, pick_weighted(MERCHANT_STOCK))
    end
    return box
end

local function merchant_tick(me: string)
    local m = S.merchant
    local mx, my = pos(me)
    if mx == nil then
        return
    end
    if m.phase == "idle" then
        if S.clock < (m.next_t or 0) or #PLACES == 0 then
            return
        end
        local cands = {}
        for _, p in PLACES do
            if p.kind == "gas" and not string.find(string.lower(p.name), "charger", 1, true) then
                local d = math.sqrt((p.x - (mx :: number)) ^ 2 + (p.y - (my :: number)) ^ 2)
                if d >= 150 and d <= 600 then
                    table.insert(cands, p)
                end
            end
        end
        if #cands == 0 then
            m.next_t = S.clock + 60
            return
        end
        local place = cands[rand_int(1, #cands)]
        S.merchant = { phase = "wait", place = place, t = 0, model = MERCHANT_MODELS[rand_int(1, #MERCHANT_MODELS)] }
        S.merchant.blip = blip_at(place.x, place.y, place.z)
        toast(string.format(X.T("Un mercante sopravvissuto aspetta al %s (segnato sulla mappa)"), place.name))
        return
    end
    local place = m.place
    local d = math.sqrt((place.x - (mx :: number)) ^ 2 + (place.y - (my :: number)) ^ 2)
    m.t = (m.t or 0) + 0.5
    if m.phase == "wait" then
        if d > 900 then
            merchant_reset(120)
        elseif d < 150 then
            call("STREAMING::REQUEST_MODEL", "u64->", m.model)
            m.phase, m.t = "load", 0
        end
    elseif m.phase == "load" then
        local ok, loaded = call("STREAMING::HAS_MODEL_LOADED", "u64->b", m.model)
        if ok and loaded == true then
            m.known = {}
            for _, p in nearby_peds(me) do
                m.known[p] = true
            end
            local gz = ground_z(place.x, place.y, place.z) or place.z
            m.x, m.y, m.z = place.x, place.y, gz + 1.0
            local okc, taken = pcall(vise.native.call, "VISE::_CREATE_PED", "u64,v3,f32->i32", m.model, m.x, m.y, m.z, rand() * 6.28)
            if okc and taken == 1 then
                m.phase, m.t = "find", 0
            elseif not okc or taken ~= 0 then
                log("mercante: creazione rifiutata (" .. tostring(taken) .. ")")
                merchant_reset(180)
            end
        elseif m.t > 8 then
            log("mercante: modello non caricato")
            merchant_reset(180)
        end
    elseif m.phase == "find" then
        for _, p in nearby_peds(me) do
            if not m.known[p] then
                local okm, model = call("ENTITY::GET_ENTITY_MODEL", "h->u64", p)
                if okm and type(model) == "string" and string.upper(model) == string.upper(m.model) then
                    local px, py = pos(p)
                    if px ~= nil and ((px :: number) - m.x) ^ 2 + ((py :: number) - m.y) ^ 2 < 15 * 15 then
                        m.ped = p
                        break
                    end
                end
            end
        end
        if m.ped ~= nil then
            local p = m.ped
            S.zombies[p] = nil
            call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", p, true, true)
            call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", p, true)
            call("ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", p, 255, false)
            call("ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY", "h,b->b", p, false)
            call("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", p, true)
            call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", p, true)
            call("TASK::CLEAR_PED_TASKS", "h,b->", p, true)
            call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", p, true)
            mute(p, true)
            strip_weapons(p)
            call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", m.model)
            m.box = m.keep_box or merchant_stock()
            m.keep_box = nil
            FRIENDS[p] = true -- mai zombie, mai tolto dalla pulizia
            m.phase = "ready"
            -- il segnalino passa dal distributore al mercante vero
            blip_remove(m.blip)
            m.blip = blip_on(p) or blip_at(m.x, m.y, m.z)
            log("mercante pronto al " .. place.name)
        elseif m.t > 6 then
            log("mercante: non trovato dopo la creazione")
            merchant_reset(180)
        end
    elseif m.phase == "ready" then
        if m.ped == nil or not valid(m.ped) or is_dead(m.ped) then
            -- sparito (lo ha tolto il gioco): se sei vicino lo rimetto al suo posto, con la stessa merce
            m.lost = (m.lost or 0) + 1
            log(string.format("mercante sparito al %s (volta %d): %s", place.name, m.lost, if m.lost <= 3 and d < 300 then "lo rimetto" else "riparte altrove"))
            if m.lost <= 3 and d < 300 then
                if m.ped ~= nil then
                    FRIENDS[m.ped] = nil
                end
                m.ped = nil
                blip_remove(m.blip)
                m.blip = blip_at(place.x, place.y, place.z)
                local keep = m.box
                m.phase, m.t, m.keep_box = "wait", 0, keep
            else
                merchant_reset(300)
            end
        elseif d > 300 then
            merchant_reset(600)
        end
    end
end

-- Incarichi --------------------------------------------------------------------------------------
-- Un sopravvissuto (immortale, come il mercante) compare ogni 30-40 minuti in un posto della mappa.
-- Ci parli con Y: dialogo con A / B. Quattro tipi: scambio, portami qualcosa, ripulisci il covo
-- (zombie creati apposta in un altro posto, poi torni da lui), salva il sopravvissuto (circondato).
-- La ricompensa va in borsa; se non c'e' posto, nell'armadietto del rifugio.
X.Q_NAMES = { "Marco", "Giulia", "Rosa", "Dario", "Elena", "Tommaso", "Sara", "Nico", "Ines", "Bruno", "Lia", "Pietro" }
X.Q_TRADE_WANT = { { "bende", 2, 3 }, { "acqua", 2, 2 }, { "scatoletta", 2, 3 }, { "stracci", 3, 4 }, { "rottami", 4, 6 },
    { "snack", 3, 4 }, { "alcol", 1, 2 }, { "bibita", 2, 3 } }
X.Q_TRADE_GIVE = { { "kit", 1, 1 }, { "munizioni", 2, 2 }, { "razione", 1, 1 }, { "energetica", 2, 2 }, { "contanti", 3, 5 },
    { "attrezzi", 1, 1 }, { "medicine", 2, 2 }, { "tanica", 1, 1 }, { "crocchette", 2, 2 } }
X.Q_FETCH_WANT = { { "medicine", 2, 2 }, { "alcol", 3, 3 }, { "nastro", 2, 2 }, { "polvere", 2, 3 }, { "attrezzi", 1, 1 },
    { "kit", 1, 1 }, { "tanica_vuota", 1, 1 }, { "crocchette", 2, 2 }, { "stufato", 1, 1 } }
X.Q_BIG_GIVE = { { "kit", 1, 2 }, { "munizioni", 2, 3 }, { "razione", 1, 2 }, { "contanti", 4, 8 }, { "energetica", 2, 3 },
    { "tanica", 1, 1 }, { "attrezzi", 1, 1 }, { "medicine", 2, 3 }, { "polvere", 2, 3 } }

function X.q_pick(list: { any }): any
    local e = list[rand_int(1, #list)]
    return { id = e[1], n = rand_int(e[2], e[3]) }
end

function X.q_text(r: any): string
    if r.n == 1 then
        return ITEMS[r.id].nome
    end
    return string.format("%s x%d", ITEMS[r.id].nome, r.n)
end

function X.q_list_text(list: { any }): string
    local parts = {}
    for _, r in list do
        table.insert(parts, X.q_text(r))
    end
    return table.concat(parts, ", ")
end

function X.q_bundle(k: number): { any }
    local out, used = {}, {}
    while #out < k do
        local r = X.q_pick(X.Q_BIG_GIVE)
        if not used[r.id] then
            used[r.id] = true
            table.insert(out, r)
        end
    end
    return out
end

-- quanti di quell'oggetto hai in borsa / toglierne n
function X.bag_count(id: string): number
    local n = 0
    for _, it in S.bag.items do
        if it.id == id then
            n += X.qty(it)
        end
    end
    return n
end

function X.bag_remove(id: string, n: number)
    for i = #S.bag.items, 1, -1 do
        local it = S.bag.items[i]
        if n > 0 and it.id == id then
            local q = X.qty(it)
            if q <= n then
                n -= q
                table.remove(S.bag.items, i)
            else
                it.n = q - n
                n = 0
            end
        end
    end
end

-- ricompensa: in borsa, poi armadietto del rifugio; ritorna quello che non e' entrato
function X.q_give(list: { any }): { any }
    local left, to_locker = {}, {}
    local g = bag_grid()
    for _, r in list do
        local miss = 0
        for _ = 1, r.n do
            if not auto_place(g, r.id) then
                if S.safe ~= nil and auto_place(S.locker, r.id) then
                    to_locker[r.id] = (to_locker[r.id] or 0) + 1
                else
                    miss += 1
                end
            end
        end
        if miss > 0 then
            table.insert(left, { id = r.id, n = miss })
        end
    end
    S.bag.items = g.items
    if next(to_locker) ~= nil then
        local parts = {}
        for id, n in to_locker do
            table.insert(parts, X.q_text({ id = id, n = n }))
        end
        toast(X.T("Borsa piena: messo nell'armadietto del rifugio ") .. table.concat(parts, ", "))
    end
    save_state()
    return left
end

-- un posto della mappa tra lo e hi metri da (x, y), lontano dal rifugio
function X.q_place(x: number, y: number, lo: number, hi: number): any
    local cands = {}
    for _, p in PLACES do
        if not string.find(string.lower(p.name), "charger", 1, true) then
            local d = math.sqrt((p.x - x) ^ 2 + (p.y - y) ^ 2)
            local far_safe = S.safe == nil or math.sqrt((p.x - S.safe.x) ^ 2 + (p.y - S.safe.y) ^ 2) > C.SAFE_RADIUS * 3
            if d >= lo and d <= hi and far_safe then
                table.insert(cands, p)
            end
        end
    end
    if #cands == 0 then
        return nil
    end
    return cands[rand_int(1, #cands)]
end

-- personaggio immortale fermo in un punto: caricato, creato, ritrovato (come il mercante)
function X.npc_tick(n: any, me: string, mx: number, my: number)
    local d = math.sqrt((n.x - mx) ^ 2 + (n.y - my) ^ 2)
    if n.ped ~= nil then
        if not valid(n.ped) or is_dead(n.ped) then
            log("incarico: " .. n.name .. " sparito, lo rimetto")
            FRIENDS[n.ped] = nil
            n.ped, n.phase = nil, nil
            blip_remove(n.blip)
            n.blip = blip_at(n.x, n.y, n.z)
        end
        return
    end
    if d > 180 then
        if n.phase ~= nil then
            n.phase = nil
            call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", n.model)
        end
        return
    end
    n.t = (n.t or 0) + 0.5
    if n.phase == nil then
        call("STREAMING::REQUEST_MODEL", "u64->", n.model)
        n.phase, n.t = "load", 0
    elseif n.phase == "load" then
        local ok, loaded = call("STREAMING::HAS_MODEL_LOADED", "u64->b", n.model)
        if ok and loaded == true then
            n.known = {}
            for _, p in nearby_peds(me) do
                n.known[p] = true
            end
            local gz = ground_z(n.x, n.y, n.z) or n.z
            n.gz = gz + 1.0
            local okc, taken = pcall(vise.native.call, "VISE::_CREATE_PED", "u64,v3,f32->i32", n.model, n.x, n.y, n.gz, rand() * 6.28)
            if okc and taken == 1 then
                n.phase, n.t = "find", 0
            else
                n.phase, n.t = nil, 0
                n.fail = (n.fail or 0) + 1
            end
        elseif n.t > 8 then
            n.phase = nil
            n.fail = (n.fail or 0) + 1
        end
    elseif n.phase == "find" then
        for _, p in nearby_peds(me) do
            if not n.known[p] then
                local okm, model = call("ENTITY::GET_ENTITY_MODEL", "h->u64", p)
                if okm and type(model) == "string" and string.upper(model) == string.upper(n.model) then
                    local px, py = pos(p)
                    if px ~= nil and ((px :: number) - n.x) ^ 2 + ((py :: number) - n.y) ^ 2 < 15 * 15 then
                        n.ped = p
                        break
                    end
                end
            end
        end
        if n.ped ~= nil then
            local p = n.ped
            S.zombies[p] = nil
            FRIENDS[p] = true
            call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", p, true, true)
            call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", p, true)
            call("ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", p, 255, false)
            call("ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY", "h,b->b", p, false)
            call("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", p, true)
            call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", p, true)
            call("TASK::CLEAR_PED_TASKS", "h,b->", p, true)
            call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", p, true)
            mute(p, true)
            strip_weapons(p)
            call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", n.model)
            blip_remove(n.blip)
            n.blip = blip_on(p) or blip_at(n.x, n.y, n.z)
            n.phase = "ready"
            log("incarico: " .. n.name .. " e' al suo posto (" .. n.where .. ")")
        elseif n.t > 6 then
            n.phase = nil
            n.fail = (n.fail or 0) + 1
        end
    end
end

function X.npc_remove(n: any?)
    if n == nil then
        return
    end
    blip_remove(n.blip)
    n.blip = nil
    if n.ped ~= nil and valid(n.ped) then
        FRIENDS[n.ped] = nil
        call("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", n.ped, false)
        delete_entity(n.ped, "ped")
    end
    n.ped = nil
end

function X.npc_new(place: any, name: string): any
    return { x = place.x, y = place.y, z = place.z, where = place.name, name = name,
        model = MERCHANT_MODELS[rand_int(1, #MERCHANT_MODELS)], blip = blip_at(place.x, place.y, place.z) }
end

-- e' un personaggio degli incarichi (o sta per diventarlo)? la pulizia non lo tocca
function X.q_owns(ped: string): boolean
    local q = S.quest
    if q == nil then
        return false
    end
    for _, n in { q.npc, q.victim } do
        if n ~= nil and (n.ped == ped or (n.phase == "find" and n.known ~= nil and not n.known[ped])) then
            return true
        end
    end
    return false
end

function X.q_end(why: string, msg: string?)
    local q = S.quest
    if q ~= nil then
        X.npc_remove(q.npc)
        X.npc_remove(q.victim)
        blip_remove(q.target_blip)
        if q.fight ~= nil then
            call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", q.fight.model)
        end
        log("incarico finito: " .. why)
    end
    S.quest = nil
    S.talk = nil
    S.quest_next = S.clock + 60 * (C.QUEST_EVERY_MIN + rand() * (C.QUEST_EVERY_MAX - C.QUEST_EVERY_MIN))
    if msg ~= nil then
        toast(msg)
    end
end

function X.q_start(me: string): boolean
    local mx, my = pos(me)
    if mx == nil then
        return false
    end
    local kinds = { "trade", "fetch", "covo", "save" }
    local kind = kinds[rand_int(1, #kinds)]
    local place = X.q_place(mx :: number, my :: number, 150, 550)
    if place == nil then
        return false
    end
    local name = X.Q_NAMES[rand_int(1, #X.Q_NAMES)]
    local q: any = { kind = kind, t0 = S.clock, state = "offer", name = name }
    if kind == "save" then
        q.victim = X.npc_new(place, name)
        q.state = "rescue"
        q.fight = { x = place.x, y = place.y, z = place.z, need = rand_int(6, 8), kills = 0, spawned = 0, r = 45,
            model = MERCHANT_MODELS[rand_int(1, #MERCHANT_MODELS)] }
        q.reward = X.q_bundle(2)
        X.banner(X.T("QUALCUNO URLA AIUTO"), name .. X.T(" e' circondato al ") .. place.name)
        toast(X.T("Segnato sulla mappa: hai ") .. math.floor(C.QUEST_SAVE_MIN) .. X.T(" minuti per salvarlo"))
    else
        q.npc = X.npc_new(place, name)
        if kind == "trade" then
            q.want = { X.q_pick(X.Q_TRADE_WANT) }
            q.reward = { X.q_pick(X.Q_TRADE_GIVE) }
        elseif kind == "fetch" then
            q.want = { X.q_pick(X.Q_FETCH_WANT) }
            q.reward = X.q_bundle(2)
        else
            q.reward = X.q_bundle(3)
        end
        X.banner(X.T("UN SOPRAVVISSUTO"), name .. X.T(" ti cerca al ") .. place.name)
        toast(X.T("Un sopravvissuto ha bisogno di te: segnato sulla mappa, parlaci con Y"))
    end
    S.quest = q
    log(string.format("incarico: %s da %s al %s", kind, name, place.name))
    return true
end

-- dialogo a schermo: A / B
function X.say(who: string, text: string, a: string?, on_a: any, b: string?, on_b: any)
    S.talk = { who = who, text = text, a = a, on_a = on_a, b = b or X.T("Chiudi"), on_b = on_b, t = S.clock }
end

function X.talk_input(me: string, in_vehicle: boolean)
    local tk = S.talk
    X.block_game()
    if in_vehicle or S.clock - tk.t > 90 then
        S.talk = nil
        return
    end
    if S.clock - tk.t < 0.25 then
        return
    end
    if tk.a ~= nil and X.btn("A", "RETURN") then
        S.talk = nil
        S.close_block = 0.4
        if tk.on_a then
            tk.on_a()
        end
    elseif X.btn("B", "BACKSPACE") then
        S.talk = nil
        S.close_block = 0.4
        if tk.on_b then
            tk.on_b()
        end
    end
end

function X.q_reward_now()
    local q = S.quest
    local left = X.q_give(q.reward)
    if #left > 0 then
        q.reward = left
        X.say(q.name, X.T("Non hai posto per tutto. Fai spazio (o torna al rifugio) e ripassa: ti tengo da parte ") .. X.q_list_text(left) .. ".")
        return
    end
    X.banner(X.T("INCARICO COMPLETATO"), X.T("Hai ricevuto: ") .. X.q_list_text(q.reward))
    q.state = "done"
    q.done_t = S.clock
    blip_remove(q.npc ~= nil and q.npc.blip or (q.victim and q.victim.blip))
    if q.npc ~= nil then
        q.npc.blip = nil
    end
    if q.victim ~= nil then
        q.victim.blip = nil
    end
end

-- parli con il personaggio (Y)
function X.q_talk()
    local q = S.quest
    if q == nil or S.talk ~= nil then
        return
    end
    local who = q.name
    if q.state == "done" then
        X.say(who, X.T("Grazie ancora. Stai attento la' fuori."))
        return
    end
    if q.kind == "save" then
        if q.state == "rescue" then
            X.say(who, X.T("Sono ancora qui intorno... ammazzali, ti prego!"))
        else
            X.say(who, X.T("Pensavo di morire qui... Grazie. Tieni, e' tutto quello che ho: ") .. X.q_list_text(q.reward) .. ".",
                X.T("Prendi"), X.q_reward_now)
        end
        return
    end
    if q.kind == "trade" or q.kind == "fetch" then
        local w = q.want[1]
        local have = X.bag_count(w.id)
        local deal = function()
            if X.bag_count(w.id) < w.n then
                toast(X.T("Non ne hai abbastanza: ") .. X.q_text(w))
                return
            end
            X.bag_remove(w.id, w.n)
            X.q_reward_now()
        end
        if q.state == "offer" then
            local intro = if q.kind == "trade" then X.T("Ehi, abbassa l'arma. Non sono uno di loro. Mi servono ") .. X.q_text(w)
                .. X.T(". In cambio ti do ") .. X.q_list_text(q.reward) .. X.T(". Affare?")
                else X.T("Mi serve ") .. X.q_text(w) .. X.T(", e in fretta. Portamelo entro ") .. math.floor(C.QUEST_FETCH_MIN)
                .. X.T(" minuti e ti do ") .. X.q_list_text(q.reward) .. "."
            if have >= w.n then
                X.say(who, intro .. string.format(X.T(" (ne hai %d)"), have), X.T("Scambia"), deal, X.T("Non ora"))
            else
                X.say(who, intro .. string.format(X.T(" (ne hai %d su %d)"), have, w.n), X.T("Te li porto"), function()
                    q.state = "active"
                    q.deadline = if q.kind == "fetch" then S.clock + 60 * C.QUEST_FETCH_MIN else nil
                    toast(if q.kind == "fetch" then X.T("Incarico accettato: hai ") .. math.floor(C.QUEST_FETCH_MIN) .. X.T(" minuti")
                        else X.T("Incarico accettato: ti aspetta qui"))
                end, X.T("No"))
            end
        else
            if have >= w.n then
                X.say(who, X.T("Ce l'hai fatta! Dammi ") .. X.q_text(w) .. X.T(" e la roba e' tua."), X.T("Consegna"), deal, X.T("Non ora"))
            else
                X.say(who, string.format(X.T("Me ne servono ancora: %s (ne hai %d)."), X.q_text(w), have))
            end
        end
        return
    end
    -- covo
    if q.state == "offer" then
        local tp = X.q_place(q.npc.x, q.npc.y, 150, 450)
        if tp == nil then
            X.say(who, X.T("Lascia perdere, non e' niente."))
            return
        end
        X.say(who, X.T("Al ") .. tp.name .. X.T(" c'e' un covo pieno di quelle cose. Ripuliscilo e torna da me: ti do ")
            .. X.q_list_text(q.reward) .. ".", X.T("Accetta"), function()
            q.state = "active"
            q.fight = { x = tp.x, y = tp.y, z = tp.z, need = rand_int(7, 10), kills = 0, spawned = 0, r = 50,
                model = MERCHANT_MODELS[rand_int(1, #MERCHANT_MODELS)], where = tp.name }
            q.target_blip = blip_at(tp.x, tp.y, tp.z)
            toast(X.T("Il covo e' segnato sulla mappa: ") .. tp.name)
            log("incarico covo: " .. tp.name)
        end, X.T("No"))
    elseif q.state == "active" then
        X.say(who, string.format(X.T("Il covo e' al %s. Ne hai fatti fuori %d su %d."), q.fight.where, q.fight.kills, q.fight.need))
    elseif q.state == "reward" then
        X.say(who, X.T("L'hai ripulito davvero? Sei matto... Ecco quello che ti avevo promesso: ") .. X.q_list_text(q.reward) .. ".",
            X.T("Prendi"), X.q_reward_now)
    end
end

-- zombie morto: conta per il covo / il salvataggio se e' nella zona
function X.q_on_death(ped: string, z: any)
    local q = S.quest
    if q == nil or q.fight == nil or not q.fight.started then
        return
    end
    local f = q.fight
    local px, py = pos(ped)
    if z.quest or (px ~= nil and math.sqrt(((px :: number) - f.x) ^ 2 + ((py :: number) - f.y) ^ 2) < f.r) then
        f.kills += 1
    end
end

-- chi nasce nella zona del combattimento ti viene subito addosso
function X.q_zone(ped: string): boolean
    local q = S.quest
    if q == nil or q.fight == nil or not q.fight.started then
        return false
    end
    local px, py = pos(ped)
    return px ~= nil and math.sqrt(((px :: number) - q.fight.x) ^ 2 + ((py :: number) - q.fight.y) ^ 2) < q.fight.r + 20
end

function X.q_fight_tick(me: string, f: any, mx: number, my: number)
    local d = math.sqrt((f.x - mx) ^ 2 + (f.y - my) ^ 2)
    if not f.started then
        if d < 80 then
            f.started = true
            call("STREAMING::REQUEST_MODEL", "u64->", f.model)
            X.banner(X.T("IL COVO"), X.T("Uccidili tutti: ") .. f.need)
            log("incarico: combattimento iniziato")
        end
        return
    end
    -- ne creo finche' ce ne sono abbastanza da uccidere (al massimo need + 3)
    local alive = 0
    for _, z in S.zombies do
        if z.quest and z.dead_t == nil then
            alive += 1
        end
    end
    if f.kills + alive < f.need and f.spawned < f.need + 3 and d < 150 then
        local okl, loaded = call("STREAMING::HAS_MODEL_LOADED", "u64->b", f.model)
        if okl and loaded == true then
            local a = rand() * 6.2832
            local r = 10 + rand() * 18
            local x, y = f.x + math.cos(a) * r, f.y + math.sin(a) * r
            local gz = ground_z(x, y, f.z)
            if gz ~= nil then
                local okc, taken = pcall(vise.native.call, "VISE::_CREATE_PED", "u64,v3,f32->i32", f.model, x, y, gz + 1.0, rand() * 6.28)
                if okc and taken == 1 then
                    f.spawned += 1
                end
            end
        else
            call("STREAMING::REQUEST_MODEL", "u64->", f.model)
        end
    end
end

function X.quest_tick(me: string)
    if not C.QUESTS or not S.on then
        return
    end
    local mx, my = pos(me)
    if mx == nil then
        return
    end
    local q = S.quest
    if q == nil then
        if S.quest_next == nil then
            S.quest_next = S.clock + 60 * (C.QUEST_FIRST_MIN + rand() * (C.QUEST_FIRST_MAX - C.QUEST_FIRST_MIN))
        end
        if S.clock >= S.quest_next and S.horde == nil and not S.in_safe and vehicle_of(me) == nil then
            if not X.q_start(me) then
                S.quest_next = S.clock + 120
            end
        end
        return
    end
    for _, n in { q.npc, q.victim } do
        if n ~= nil and q.state ~= "done" then
            X.npc_tick(n, me, mx :: number, my :: number)
        end
    end
    local npc = q.npc or q.victim
    local dn = math.sqrt((npc.x - (mx :: number)) ^ 2 + (npc.y - (my :: number)) ^ 2)
    if q.state == "offer" and S.clock - q.t0 > 60 * C.QUEST_WAIT then
        X.q_end("ignorato", q.name .. X.T(" non ti ha aspettato: e' sparito"))
    elseif q.state == "active" and q.deadline ~= nil and S.clock > q.deadline then
        X.q_end("tempo scaduto", X.T("Troppo tardi: ") .. q.name .. X.T(" non c'e' piu'"))
    elseif q.kind == "save" and q.state == "rescue" and S.clock - q.t0 > 60 * C.QUEST_SAVE_MIN then
        X.banner(X.T("TROPPO TARDI"), q.name .. X.T(" non ce l'ha fatta"))
        X.q_end("salvataggio fallito")
    elseif q.state == "done" and (dn > 120 or S.clock - (q.done_t or 0) > 90) then
        X.q_end("completato")
    elseif q.fight ~= nil and (q.state == "active" or q.state == "rescue") then
        X.q_fight_tick(me, q.fight, mx :: number, my :: number)
        if q.fight.kills >= q.fight.need then
            if q.kind == "save" then
                q.state = "reward"
                X.banner(X.T("LIBERO"), X.T("Parla con ") .. q.name)
            else
                q.state = "reward"
                blip_remove(q.target_blip)
                q.target_blip = nil
                X.banner(X.T("COVO RIPULITO"), X.T("Torna da ") .. q.name .. X.T(" per la ricompensa"))
            end
            for _, z in S.zombies do
                z.quest = nil
            end
            call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", q.fight.model)
            log("incarico: zona ripulita")
        end
    end
end

-- testo sotto all'HUD
function X.quest_hud(): string?
    local q = S.quest
    if q == nil or q.state == "done" then
        return nil
    end
    if q.kind == "save" then
        if q.state == "rescue" then
            local left = math.max(0, 60 * C.QUEST_SAVE_MIN - (S.clock - q.t0))
            local f = q.fight
            return string.format(X.T("Salva %s: %d/%d zombie - %d:%02d"), q.name, f.kills, f.need, math.floor(left / 60), math.floor(left % 60))
        end
        return X.T("Parla con ") .. q.name
    end
    if q.state == "offer" then
        return q.name .. X.T(" ti cerca (segnato sulla mappa)")
    elseif q.kind == "covo" and q.state == "active" then
        return string.format(X.T("Covo al %s: %d/%d zombie"), q.fight.where, q.fight.kills, q.fight.need)
    elseif q.state == "reward" then
        return X.T("Torna da ") .. q.name .. X.T(" per la ricompensa")
    elseif q.state == "active" then
        local w = q.want[1]
        local base = string.format(X.T("Porta %s a %s (%d/%d)"), X.q_text(w), q.name, math.min(X.bag_count(w.id), w.n), w.n)
        if q.deadline ~= nil then
            local left = math.max(0, q.deadline - S.clock)
            base ..= string.format(" - %d:%02d", math.floor(left / 60), math.floor(left % 60))
        end
        return base
    end
    return nil
end

-- acquisto dal mercante: paga in mazzette, l'oggetto va nella borsa
buy = function(it: any)
    local price = PRICES[it.id] or 1000
    local need = math.ceil(price / CASH_VALUE)
    local have = cash_in_bag()
    if have < need then
        toast(string.format(X.T("%s costa %d $: ti servono %d mazzette, ne hai %d"), ITEMS[it.id].nome, price, need, have))
        return
    end
    local paid = 0
    for i = #S.bag.items, 1, -1 do
        local c = S.bag.items[i]
        if paid < need and c.id == "contanti" then
            local take = math.min(need - paid, X.qty(c))
            paid += take
            if take >= X.qty(c) then
                table.remove(S.bag.items, i)
            else
                c.n = X.qty(c) - take
            end
        end
    end
    local bg = bag_grid()
    if auto_place(bg, it.id) then
        S.bag.items = bg.items
        X.take_one(S.box, it)
        toast(string.format(X.T("Comprato: %s (%d $)"), ITEMS[it.id].nome, price))
    else
        for _ = 1, paid do
            auto_place(bg, "contanti")
        end
        S.bag.items = bg.items
        toast(X.T("Non c'e' posto nella borsa per ") .. ITEMS[it.id].nome)
    end
end

local function model_of(veh: string): string?
    local ok, m = call("ENTITY::GET_ENTITY_MODEL", "h->u64", veh)
    if ok and type(m) == "string" then
        return string.upper(m)
    end
    return nil
end

is_my_car = function(veh: string): boolean
    if S.my_car ~= nil and veh == S.my_car then
        return true
    end
    if S.my_car_model ~= nil and model_of(veh) == S.my_car_model then
        S.my_car = veh -- da qui la riconosco per handle
        return true
    end
    return false
end

-- l'auto in cui sei seduto, o l'ultima in cui sei salito
local function register_my_car(me: string)
    local veh = vehicle_of(me)
    if veh == nil then
        local ok, last = call("PLAYER::GET_PLAYERS_LAST_VEHICLE", "->h")
        if ok and valid(last) then
            veh = last
        end
    end
    if veh == nil then
        toast(X.T("Sali sulla tua auto, poi registrala"))
        return
    end
    local m = model_of(veh)
    if m == nil then
        toast(X.T("Non riesco a leggere il modello di quest'auto"))
        return
    end
    S.my_car, S.my_car_model = veh, m
    vise.storage.set("mycar", { model = m })
    toast(X.T("Auto registrata: il suo bagagliaio e' il tuo deposito (8x6, resta anche se muori)"))
    log("auto personale registrata, modello " .. m)
end

local function trunk_open(veh: string): boolean
    local ok, open = ai("trunk", "VEHICLE::IS_VEHICLE_DOOR_FULLY_OPEN", "h,i32->b", veh, C.TRUNK_DOOR)
    return ok and open == true
end

local function find_target(me: string): any
    local mx, my, mz = pos(me)
    if mx == nil then
        return nil
    end
    local mer = S.merchant
    if mer.phase == "ready" and mer.ped ~= nil then
        local qx, qy, qz = pos(mer.ped)
        if qx ~= nil and dist3(qx :: number, qy :: number, qz :: number, mx :: number, my :: number, mz :: number) < 2.6 then
            return { kind = "merchant", key = "mer", ent = mer.ped, name = X.T("Mercante") }
        end
    end
    local qq = S.quest
    if qq ~= nil then
        for _, n in { qq.npc, qq.victim } do
            if n ~= nil and n.ped ~= nil and n.phase == "ready" then
                local qx, qy, qz = pos(n.ped)
                if qx ~= nil and dist3(qx :: number, qy :: number, qz :: number, mx :: number, my :: number, mz :: number) < 2.6 then
                    return { kind = "npc", key = "npc" .. n.name, ent = n.ped, name = n.name }
                end
            end
        end
    end
    if S.safe ~= nil then
        local sf = S.safe
        if dist3(sf.x, sf.y, sf.z, mx :: number, my :: number, mz :: number) < C.LOCKER_RANGE then
            return { kind = "locker", key = "locker", name = X.T("Armadietto del rifugio"), x = sf.x, y = sf.y, z = sf.z }
        end
    end
    local best, best_d = nil, C.BODY_RANGE
    for ped, z in S.zombies do
        if z.dead_t ~= nil and (z.box == nil or #z.box.items > 0) then
            local px, py, pz = pos(ped)
            if px ~= nil then
                local d = dist3(px :: number, py :: number, pz :: number, mx :: number, my :: number, mz :: number)
                if d < best_d then
                    best, best_d = { kind = "body", key = "b" .. ped, ent = ped, name = "Zombie" }, d
                end
            end
        end
    end
    if best ~= nil then
        return best
    end
    best_d = C.TRUNK_RANGE
    for _, veh in nearby_vehicles(me) do
        local mine = (S.my_car_model ~= nil or S.my_car ~= nil) and is_my_car(veh)
        local box = S.cars[veh]
        if (mine or box == nil or #box.items > 0) and driver_of(veh) == nil then
            local ok, tx, ty, tz = call("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3", veh, 0, -C.TRUNK_BACK, 0)
            if ok and type(tx) == "number" then
                local d = dist3(tx, ty, tz, mx :: number, my :: number, mz :: number)
                if d < best_d then
                    if mine then
                        best, best_d = { kind = "car", stash = true, key = "m" .. veh, ent = veh, name = X.T("Il tuo bagagliaio") }, d
                    else
                        best, best_d = { kind = "car", key = "c" .. veh, ent = veh, name = X.T("Bagagliaio") }, d
                    end
                end
            end
        end
    end
    if best ~= nil then
        return best
    end
    local idx, place = nearest_place(mx :: number, my :: number, mz :: number, C.SPOT_RANGE)
    if idx ~= nil and shop_has_loot(idx) then
        return { kind = "shop", key = "s" .. tostring(idx), idx = idx, place = place, name = place.name }
    end
    return nil
end

local function prompt_text(t: any): string
    if t.kind == "npc" then
        return X.T("PARLA CON ") .. string.upper(t.name)
    elseif t.kind == "merchant" then
        return X.T("COMMERCIA")
    elseif t.kind == "locker" then
        return X.T("ARMADIETTO DEL RIFUGIO")
    elseif t.kind == "body" then
        return X.T("PERQUISISCI")
    elseif t.kind == "car" then
        return X.T("APRI IL BAGAGLIAIO")
    end
    local name = string.upper(t.name)
    if #name > 28 then
        name = string.sub(name, 1, 28)
    end
    return X.T("SACCHEGGIA ") .. name
end

local function open_target(t: any)
    local box
    if t.kind == "npc" then
        X.q_talk()
        return
    end
    if t.kind == "merchant" then
        if S.merchant.box ~= nil then
            open_bag(S.merchant.box)
        end
        return
    elseif t.kind == "locker" then
        open_bag(S.locker) -- si apre anche vuoto
        return
    elseif t.kind == "body" then
        local z = S.zombies[t.ent]
        if z == nil then
            return
        end
        if z.box == nil then
            z.box = new_box("Zombie", "body")
        end
        box = z.box
    elseif t.kind == "car" and t.stash then
        open_bag(S.stash) -- il deposito si apre anche vuoto: e' dove lasci la roba
        return
    elseif t.kind == "car" then
        if S.cars[t.ent] == nil then
            S.cars[t.ent] = new_box(X.T("Bagagliaio"), "car")
        end
        box = S.cars[t.ent]
    else
        local s = S.shops[t.idx]
        if s == nil or (S.clock - s.t >= C.SHOP_COOLDOWN and #s.box.items == 0) then
            s = { t = S.clock, box = new_box(t.place.name, t.place.kind) }
            s.box.name = (KIND_NAME[t.place.kind] or X.T("Posto")) .. ": " .. t.place.name
            S.shops[t.idx] = s
        end
        box = s.box
    end
    if #box.items == 0 then
        toast(box.name .. X.T(": niente di utile"))
        return
    end
    open_bag(box)
end

local function update_target(me: string)
    -- zona di negozi e distributori: anche in auto (alla pompa ci arrivi guidando)
    do
        local zx, zy, zz = pos(me)
        local zi, zp = nil, nil
        if zx ~= nil then
            zi, zp = nearest_place(zx :: number, zy :: number, zz :: number, SHOP_ZONE)
        end
        S.in_shop_zone = zi ~= nil
        S.zone_kind = if zp ~= nil then zp.kind else nil
        -- avviso delle pompe: una volta per visita; si riarma solo lontano (oltre 55 m) e dopo 2 minuti
        if S.in_shop_zone and S.zone_kind == "gas" then
            if not S.pump_toasted and S.clock - (S.pump_toast_t or -999) > 120 then
                S.pump_toasted = true
                S.pump_toast_t = S.clock
                toast(X.T("Le pompe sono senza corrente: la benzina solo con le taniche"))
            end
        elseif S.pump_toasted and zx ~= nil then
            local far_i = nearest_place(zx :: number, zy :: number, zz :: number, SHOP_ZONE + 20)
            if far_i == nil then
                S.pump_toasted = false
            end
        end
    end
    if S.open or vehicle_of(me) ~= nil or is_dead(me) then
        S.target = nil
        drop_prompt()
        if not S.open then
            S.interior = 0
        end
        return
    end
    local t = find_target(me)
    S.target = t
    do
        local int = X.interior_of(me)
        if int ~= S.interior and S.interior_logs < 12 then
            S.interior_logs += 1
            log(string.format("interno: %d -> %d", S.interior, int))
        end
        S.interior = int
    end
    -- indizio: un posto con provviste qui vicino
    S.spot_hint = nil
    if t == nil then
        local mx, my, mz = pos(me)
        if mx ~= nil then
            local idx, place, d = nearest_place(mx :: number, my :: number, mz :: number, C.SPOT_HINT)
            if idx ~= nil and shop_has_loot(idx) then
                S.spot_hint = string.format(X.T("%s: provviste a %d m"), place.name, math.floor(d + 0.5))
            end
            local mer = S.merchant
            if S.spot_hint == nil and mer.place ~= nil and mer.phase ~= "idle" then
                local tx, ty = mer.place.x, mer.place.y
                if mer.ped ~= nil then
                    local qx, qy = pos(mer.ped)
                    if qx ~= nil then
                        tx, ty = qx :: number, qy :: number
                    end
                end
                local md = math.sqrt((tx - (mx :: number)) ^ 2 + (ty - (my :: number)) ^ 2)
                S.spot_hint = string.format(X.T("Mercante (giallo in mappa): %d m"), math.floor(md + 0.5))
            end
        end
    end
    -- bagagliaio: si usa quello del gioco; quando lo apri, si apre la roba dentro
    if t ~= nil and t.kind == "car" then
        drop_prompt()
        local open = trunk_open(t.ent)
        if open and not S.trunk_was_open[t.ent] then
            S.trunk_was_open[t.ent] = true
            open_target(t)
        elseif not open then
            S.trunk_was_open[t.ent] = nil
        end
        return
    end
    if t == nil then
        drop_prompt()
        return
    end
    if S.prompt_key == t.key and S.prompt_id ~= nil and Prompt.exists(S.prompt_id) then
        return
    end
    drop_prompt()
    local id, err
    if t.kind == "shop" then
        id, err = Prompt.at(t.place.x, t.place.y, t.place.z + 0.5, prompt_text(t))
    elseif t.kind == "locker" then
        id, err = Prompt.at(t.x, t.y, t.z + 0.3, prompt_text(t))
    else
        id, err = Prompt.on(t.ent, prompt_text(t), 0, 0, 0.3)
    end
    if id ~= nil then
        S.prompt_id, S.prompt_key = id, t.key
    elseif not S.prompt_warned then
        S.prompt_warned = true
        log("prompt non creato (" .. tostring(err) .. "): usa RB + D-pad giu' per saccheggiare")
    end
end

---------------------------------------------------------------------------------------------------
-- Sopravvivenza
---------------------------------------------------------------------------------------------------
local function update_survival(me: string, dt: number)
    local k = if S.resting then 0.5 else 1.0 -- al rifugio fame e sete calano piano
    S.hunger = clamp(S.hunger - k * dt * 100 / (C.HUNGER_MINUTES * 60), 0, 100)
    S.thirst = clamp(S.thirst - k * dt * 100 / (C.THIRST_MINUTES * 60), 0, 100)
    if (S.hunger <= 0 or S.thirst <= 0) and S.max_health > 0 then
        S.starve_t += dt
        if S.starve_t >= 3.0 then
            S.starve_t = 0
            set_health(me, S.health - S.max_health * C.STARVE_DAMAGE)
        end
    else
        S.starve_t = 0
    end
    S.survived += dt
    if S.survived > S.best then
        S.best = S.survived
    end
end

---------------------------------------------------------------------------------------------------
-- Menu F4 (Extensions & Custom Menus): i clic mettono solo richieste, il lavoro lo fa il tick
---------------------------------------------------------------------------------------------------
local bridge: any = nil
local page: any = nil
local raw_seen: any = nil

local function next_in(list: { number }, cur: number): number
    for i, v in list do
        if math.abs(v - cur) < 0.001 then
            return list[i % #list + 1]
        end
    end
    return list[1]
end

local function menu_labels()
    if page == nil then
        return
    end
    page:set_label("toggle", if S.on then X.T("Modalita' zombie: ACCESA (premi per spegnere)") else X.T("Modalita' zombie: SPENTA (premi per accendere)"))
    page:set_label("max", X.T("Zombie massimi intorno a te: ") .. tostring(C.MAX_ZOMBIES))
    page:set_label("density", string.format(X.T("Pedoni in giro: %d%%"), math.floor(C.PED_DENSITY * 100 + 0.5)))
    page:set_label("autostart", X.T("Riaccendi da sola all'avvio del gioco: ") .. (if C.AUTO_START then X.T("si'") else X.T("no")))
    page:set_label("mycar", if S.my_car_model ~= nil then X.T("La mia auto: registrata (premi per cambiarla)") else X.T("Registra la mia auto (deposito)"))
    page:set_label("safe", if S.safe ~= nil then X.T("Rifugio: registrato (premi dentro un altro posto per spostarlo)")
        else X.T("Registra il rifugio qui (dentro una casa o un negozio)"))
    page:set_label("lang", "Lingua / Language: " .. (if X.lang_pref() == "auto" then "Auto (" .. (if X.lang() == "it" then "Italiano" else "English") .. ")"
        elseif X.lang_pref() == "it" then "Italiano" else "English"))
    page:set_label("reset", if S.reset_armed > 0 then X.T("SICURO? Premi di nuovo per ricominciare da zero") else X.T("Ricomincia da zero (barre, borsa, depositi, record)"))
end

local function menu_build()
    if bridge ~= nil or vise.menu == nil then
        return
    end
    bridge = MenuBridge.new()
    pcall(function()
        raw_seen = vise.menu.poll_cmd()
    end)
    page = bridge:add_menu("leonida_zombie", "Leonida Zombie", X.T("Apocalisse zombie: accendi, borsa, impostazioni."))
    local function act(id: string, label: string, about: string, what: string)
        page:add_action(id, label, about, function()
            table.insert(S.pending, what)
        end)
    end
    act("toggle", X.T("Modalita' zombie"), X.T("Alt+Z. Spenta, il gioco torna normale."), "toggle")
    act("max", X.T("Zombie massimi"), "6 / 12 / 20 / 30.", "max")
    act("density", X.T("Pedoni in giro"), X.T("Quanti pedoni fa nascere il gioco: 10 / 25 / 50 / 100%."), "density")
    act("autostart", X.T("Riaccendi da sola all'avvio del gioco"), X.T("Se chiudi il gioco con la mod accesa, alla partita dopo si riaccende da sola appena sei in gioco. Borsa, deposito e barre restano salvati comunque."), "autostart")
    act("controls", X.T("Mostra i comandi"), X.T("Chiudi il menu per leggerli."), "controls")
    act("dog_adopt", X.T("Adotta il cane qui vicino"), X.T("Con la mod SPENTA, vicino a un cane vero (entro 6 m): diventa il tuo. Con la mod accesa ti segue ovunque, morde gli zombie entro 25 m, ha la sua barra di vita (crocchette per curarlo). In auto sparisce e torna quando scendi. Se muore, lo perdi."), "dog_adopt")
    act("dog_release", X.T("Lascia andare il cane"), X.T("Il cane non ti segue piu'."), "dog_release")
    act("mycar", X.T("Registra la mia auto"), X.T("Seduto nella tua auto (o appena sceso): il suo bagagliaio diventa il tuo deposito 8x6, che resta anche se muori."), "mycar")
    act("safe", X.T("Registra il rifugio qui"), X.T("Dentro un posto vero del gioco (casa, negozio, garage...): zona sicura: niente zombie nel raggio di 40 m e chi ti segue sparisce, l'orda si disperde. Armadietto 10x6 che resta anche se muori, e li' riposi: la vita torna piano, fame e sete calano meno, dormi."), "safe")
    act("safe_off", X.T("Togli il rifugio"), X.T("Il rifugio sparisce dalla mappa; l'armadietto resta e lo ritrovi nel prossimo rifugio."), "safe_off")
    act("lang", "Lingua / Language", "Auto: italiano se il gioco e' in italiano, altrimenti inglese. Auto: Italian if the game is in Italian, otherwise English.", "lang")
    act("reset", X.T("Ricomincia da zero"), X.T("Azzera fame, sete, borsa, deposito dell'auto, armadietto del rifugio e record. Va premuto due volte."), "reset")
    menu_labels()
    bridge:sync(true)
    log(string.format("lingua: %s (preferenza %s, valore del gioco %s)", X.lang(), X.lang_pref(), tostring(X.LANG_RAW)))
    log("pagina F4 'Leonida Zombie' pronta")
end

local function menu_tick(dt: number)
    if bridge == nil then
        return
    end
    local ok, raw = pcall(vise.menu.poll_cmd)
    if ok and type(raw) == "string" and #raw > 0 and raw ~= raw_seen then
        raw_seen = raw
        bridge._last_seq = 0
        bridge:dispatch_command_json(raw)
    end
    S.menu_t += dt
    if S.menu_t >= 0.25 then
        S.menu_t = 0
        menu_labels()
        if bridge:is_dirty() then
            bridge:sync(false)
        end
    end
end

local function do_pending()
    while #S.pending > 0 do
        local what = table.remove(S.pending, 1)
        if what == "toggle" then
            S.auto_wait = nil
            S.want_on = not S.on
        elseif what == "bag" then
            if S.on then
                S.open_req = true
            else
                toast(X.T("Prima accendi la modalita' zombie"))
            end
        elseif what == "hud" then
            S.show_hud = not S.show_hud
        elseif what == "max" then
            C.MAX_ZOMBIES = math.floor(next_in(MAX_CHOICES, C.MAX_ZOMBIES))
        elseif what == "density" then
            C.PED_DENSITY = next_in(DENSITY_CHOICES, C.PED_DENSITY)
            if S.on then
                ai("peds", "POPULATION::_SET_MAX_AMBIENT_PED_DENSITY_MULTIPLIER", "f32->", clamp(C.PED_DENSITY, 0, 1))
            end
        elseif what == "speed" then
            local list = {}
            for _, s in SPEED_CHOICES do
                table.insert(list, s[1])
            end
            C.ZOMBIE_SPEED = next_in(list, C.ZOMBIE_SPEED)
        elseif what == "clock" then
            S.time_i = S.time_i % #TIME_CHOICES + 1
            if S.on then
                apply_clock()
            end
        elseif what == "slowmo" then
            C.SLOWMO_BAG = not C.SLOWMO_BAG
        elseif what == "sounds" then
            C.SOUNDS = not C.SOUNDS
        elseif what == "eat_anim" then
            C.EAT_ANIM = not C.EAT_ANIM
        elseif what == "night_hard" then
            C.NIGHT_HARD = not C.NIGHT_HARD
        elseif what == "hordes" then
            C.HORDES = not C.HORDES
        elseif what == "horde_now" then
            if not S.on then
                toast(X.T("Prima accendi la modalita' zombie"))
            elseif S.in_safe and not C.SIEGE then
                toast(X.T("Esci dal rifugio: li' dentro l'orda non arriva"))
            elseif C.HORDES then
                X.horde_start(true)
            else
                toast(X.T("Le orde sono spente: accendile prima"))
            end
        elseif what == "aim_reader" then
            S.aim_reader = { t = 60 }
            toast(X.T("Lettore di modelli acceso (60 s): mira l'oggetto con l'arma"))
        elseif what == "rise" then
            C.RISE = not C.RISE
        elseif what == "siege" then
            C.SIEGE = not C.SIEGE
        elseif what == "fatigue" then
            C.FATIGUE = not C.FATIGUE
        elseif what == "quests" then
            C.QUESTS = not C.QUESTS
            if not C.QUESTS and S.quest ~= nil then
                X.q_end("spenti dal menu")
            end
        elseif what == "hurricanes" then
            C.HURRICANES = not C.HURRICANES
            if not C.HURRICANES and S.wx ~= nil and S.wx.key == "hurricane" then
                X.wx_go("storm", false) -- l'uragano in corso passa a temporale
            end
        elseif what == "blackout" then
            C.BLACKOUTS = not C.BLACKOUTS
        elseif what == "blackout_now" then
            if not S.on then
                toast(X.T("Prima accendi la modalita' zombie"))
            elseif S.bo.on then
                blackout_end(false)
            else
                blackout_start()
            end
        elseif what == "lang" then
            local nxt = ({ auto = "it", it = "en", en = "auto" })[X.lang_pref()]
            local okd, d = pcall(vise.storage.get, "lingua")
            pcall(vise.storage.set, "lingua", { pref = nxt, det = if okd and type(d) == "table" then d.det else nil })
            X.LANG = nil
            toast(X.T("Lingua: ") .. (if nxt == "auto" then "Auto" elseif nxt == "it" then "Italiano" else "English")
                .. X.T(" (nomi degli oggetti al prossimo avvio)"))
        elseif what == "autostart" then
            C.AUTO_START = not C.AUTO_START
        elseif what == "controls" then
            toast(X.T("Borsa RB+giu' | A prendi/posa | X ruota o prendi tutto | Y usa"))
            toast(X.T("View butta | LB/RB cambia lato | B chiudi | Y sul prompt saccheggia"))
        elseif what == "profile" then
            if (S.profile_armed or 0) > 0 then
                S.profile_armed = 0
                profile_best()
            else
                S.profile_armed = 5.0
            end
        elseif what == "dog_adopt" then
            local me = player_ped()
            if me ~= nil then
                X.dog_adopt(me)
            end
        elseif what == "dog_release" then
            X.dog_release()
        elseif what == "mycar" then
            local me = player_ped()
            if me ~= nil then
                register_my_car(me)
            end
        elseif what == "profile_undo" then
            profile_undo()
        elseif what == "safe" then
            local me = player_ped()
            if me ~= nil then
                X.register_safe(me)
            end
        elseif what == "safe_off" then
            X.remove_safe()
        elseif what == "reset" then
            if S.reset_armed > 0 then
                S.reset_armed = 0
                S.hunger, S.thirst = 100, 100
                S.fatigue = 0
                S.siege_visit, S.siege_at = nil, nil
                S.survived, S.best, S.kills = 0, 0, 0
                new_bag()
                table.clear(S.stash.items)
                table.clear(S.locker.items)
                toast(X.T("Si ricomincia da zero"))
            else
                S.reset_armed = 5.0
            end
        end
        save_state()
    end
end

---------------------------------------------------------------------------------------------------
-- Tick
---------------------------------------------------------------------------------------------------
-- rumore del giocatore: spari (col silenziatore molto meno), clacson, auto in corsa
function X.noise_tick(me: string)
    local mx, my, mz = pos(me)
    if mx == nil then
        return
    end
    local oks, shooting = ai("noise", "PED::IS_PED_SHOOTING", "h->b", me)
    if oks and shooting == true and S.clock - S.shot_t > 0.5 then
        S.shot_t = S.clock
        local oksil, sil = ai("silencer", "WEAPON::_IS_PED_CURRENT_WEAPON_SILENCED", "h->b", me)
        local silenced = oksil and sil == true
        local woke = X.make_noise(mx :: number, my :: number, mz :: number,
            if silenced then C.SHOT_NOISE_SILENCED else C.SHOT_NOISE, me)
        if S.shot_logs < 8 then
            S.shot_logs += 1
            log(string.format("sparo: silenziatore %s (lettura %s), zombie svegliati %d", tostring(silenced),
                if oksil then "ok" else "fallita", woke))
        end
        if not silenced then
            S.loud_t = S.clock
            if S.clock - S.loud_toast_t > 40 then
                S.loud_toast_t = S.clock
                toast(X.T("Lo sparo si e' sentito lontano: ne arrivano altri"))
            end
        end
    end
    local veh = vehicle_of(me)
    if veh ~= nil then
        local okh, horn = call("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, 0x63A0D258)
        if okh and horn == true and S.clock - S.horn_t > 1.0 then
            S.horn_t = S.clock
            S.loud_t = S.clock
            X.make_noise(mx :: number, my :: number, mz :: number, C.HORN_NOISE, me)
        end
        if S.clock - (S.car_noise_t or 0) > 0.5 then
            S.car_noise_t = S.clock
            local okv, v = call("ENTITY::GET_ENTITY_SPEED", "h->f32", veh)
            if okv and type(v) == "number" and v > 4 then
                X.make_noise(mx :: number, my :: number, mz :: number, C.CAR_NOISE, me)
            end
        end
    end
end

local function alt_key(k: string): boolean
    return vise.input.just_pressed(k) and vise.input.is_down("ALT") and not vise.input.is_down("CTRL")
end

local function pad_combo_bag(): boolean
    -- a piedi soltanto: in macchina RB + D-pad giu' e' la sirena di Leonida Patrol
    local ok_rb, rb = pcall(vise.input.pad_is_down, "RB")
    local ok_dn, dn = pcall(vise.input.pad_just_pressed, "DPAD_DOWN")
    local ok_lb, lb = pcall(vise.input.pad_is_down, "LB")
    return ok_rb and rb == true and ok_dn and dn == true and not (ok_lb and lb == true)
end

local menu_built = false

local function me_ok_for_resume(): boolean
    return player_ped() ~= nil
end

-- partita davvero in corso: personaggio vivo, niente schermata di caricamento, schermo non nero
local function world_ready(me: string?): boolean
    if me == nil or is_dead(me) then
        return false
    end
    local okl, loading = ai("ready", "DLC::GET_IS_LOADING_SCREEN_ACTIVE", "->b")
    if okl and loading == true then
        return false
    end
    local okf, faded = ai("ready", "CAMERA::IS_SCREEN_FADED_OUT", "->b")
    if okf and faded == true then
        return false
    end
    return true
end

vise.on_tick(function(dt: number)
    if not vise.native.available() then
        return
    end
    dt = clamp(if dt > 0 then dt else 1 / 60, 0.001, 0.25)
    S.clock += dt
    rng_state = (rng_state + math.floor(dt * 1e6)) % 2147483646 + 1
    if S.reset_armed > 0 then
        S.reset_armed = math.max(0, S.reset_armed - dt)
    end
    if (S.profile_armed or 0) > 0 then
        S.profile_armed = math.max(0, S.profile_armed - dt)
    end

    if not menu_built then
        menu_built = true
        local ok, err = pcall(menu_build)
        if not ok then
            log("menu F4 non creato: " .. tostring(err))
        end
        return
    end
    if not places_loaded then
        load_places()
    end
    if not S.resume_checked and me_ok_for_resume() then
        S.resume_checked = true
        local run = vise.storage.get("running")
        if type(run) == "table" and run.on == true and type(run.ms) == "number" then
            if game_ms() >= run.ms then
                log("script ricaricato con la mod accesa: la riaccendo")
                S.want_on = true
                S.resuming = true
            elseif C.AUTO_START then
                -- nuovo avvio del gioco, ma all'ultima chiusura la mod era accesa
                log("all'ultima chiusura la mod era accesa: si riaccende appena sei in gioco")
                S.auto_wait = 0.0
            end
        end
    end
    if S.auto_wait ~= nil and not S.on then
        if world_ready(player_ped()) then
            S.auto_wait += dt
        else
            S.auto_wait = 0.0
        end
        if S.auto_wait >= 6 then
            S.auto_wait = nil
            S.want_on = true
            S.resuming = true -- l'ora "normale" da rimettere e' quella salvata l'altra volta
            toast(X.T("Modalita' zombie riaccesa: era accesa quando hai chiuso il gioco"))
        end
    end
    local ok_m, err_m = pcall(menu_tick, dt)
    if not ok_m then
        log("menu F4: " .. tostring(err_m))
    end

    local me = player_ped()
    do_pending()
    if S.on then
        blackout_tick(dt)
    end

    if not S.open then
        if alt_key("Z") then
            S.auto_wait = nil
            S.want_on = not S.on
        end
        if alt_key("J") then
            S.show_hud = not S.show_hud
            save_state()
        end
    end

    if S.want_on ~= nil then
        local want = S.want_on
        S.want_on = nil
        if want and not S.on and me ~= nil then
            turn_on(me)
        elseif not want and S.on then
            turn_off(me)
        end
    end

    if not S.on or me == nil then
        return
    end

    world_this_frame(me)
    temper_tick() -- ogni frame: il calo viene annullato prima che il gioco lo mostri
    if not S.open then
        X.noise_tick(me)
    end

    local ok_h, hp = call("ENTITY::GET_ENTITY_HEALTH", "h->i32", me)
    local ok_mh, mhp = call("ENTITY::GET_ENTITY_MAX_HEALTH", "h->i32", me)
    S.health = if ok_h and type(hp) == "number" then hp else 0
    S.max_health = if ok_mh and type(mhp) == "number" then mhp else 0
    -- market chiusi anche per la vita: dentro la zona di un market una cura che non viene dalla borsa si annulla
    S.heal_ok_t = math.max(0, S.heal_ok_t - dt)
    if S.in_shop_zone and S.last_hp ~= nil and S.health > S.last_hp + 1 and S.heal_ok_t <= 0 and S.last_hp > 0 then
        set_health(me, S.last_hp)
        S.health = S.last_hp
        S.shop_heals += 1
        if S.shop_heals == 1 or S.shop_heals % 10 == 0 then
            toast(X.T("Il market e' chiuso: quella roba non ti cura"))
        end
    end
    S.last_hp = S.health

    if not S.hp_logged and S.max_health > 0 then
        S.hp_logged = true
        log(string.format("salute giocatore %d / %d", S.health, S.max_health))
    end
    if is_dead(me) then
        if not S.was_dead then
            S.was_dead = true
            if S.health > 0 and S.health < S.max_health then
                S.hp_floor = S.health
                log(string.format("morto con salute %d: soglia della vita %d", S.health, S.health))
            end
            if S.open then
                close_bag(true)
            end
            drop_prompt()
            log(string.format("giocatore morto dopo %s", fmt_time(S.survived)))
        end
        return
    elseif S.was_dead then
        S.was_dead = false
        S.hunger, S.thirst = 100, 100
        toast(string.format(X.T("Sopravvissuto %s (record %s). Si riparte, la borsa e' persa."), fmt_time(S.survived), fmt_time(S.best)))
        S.survived = 0
        new_bag()
        for ped in S.zombies do
            unzombify(ped)
        end
        table.clear(S.zombies)
        save_state()
    end

    local in_vehicle = vehicle_of(me) ~= nil

    if S.talk ~= nil then
        if S.open then
            close_bag(false)
        end
        X.talk_input(me, in_vehicle)
    elseif S.open then
        if in_vehicle then
            close_bag(false)
        else
            bag_input(me, dt)
        end
    else
        if S.close_block > 0 then
            S.close_block -= dt
            block_game()
        end
        if (alt_key("I") or pad_combo_bag() or S.open_req) and not in_vehicle then
            S.open_req = nil
            if S.target ~= nil then
                open_target(S.target)
            end
            if not S.open and S.talk == nil then
                open_bag(nil)
            end
        elseif S.open_req then
            S.open_req = nil
            toast(X.T("Scendi dal veicolo per aprire la borsa"))
        end
        if S.prompt_id ~= nil and S.target ~= nil and S.target.key == S.prompt_key and Prompt.pressed(S.prompt_id) then
            open_target(S.target)
        elseif not S.open and S.target ~= nil and S.target.kind ~= "car" and not in_vehicle then
            -- Y letta direttamente: il prompt del gioco a volte non compare (punto del negozio dentro un muro)
            local okp, y = pcall(vise.input.pad_just_pressed, "Y")
            if (okp and y == true) or (vise.input.just_pressed("E") and not vise.input.is_down("ALT")) then
                open_target(S.target)
            end
        end
    end

    -- ricarica della vita: rispenta ogni 5 s (una missione o la morte la possono riaccendere)
    S.regen_t += dt
    if S.regen_t >= 5 then
        S.regen_t = 0
        regen_off(me, true)
    end

    -- ora fissa: ricontrollata ogni 20 s (missioni o il gioco possono spostarla)
    S.clock_t += dt
    if S.clock_t >= 20 then
        S.clock_t = 0
        if TIME_CHOICES[S.time_i] then
            apply_clock()
        end
    end

    -- meteo cupo a cicli
    X.wx_tick(dt)
    -- niente treni nuovi: ogni 30 s si ripete lo spegnimento dei treni casuali. Nessuna cancellazione:
    -- cancellarli vicino a te li faceva ricomparire doppi.
    S.train_t = (S.train_t or 0) - dt
    if S.train_t <= 0 then
        S.train_t = 30
        ai("trains", "VEHICLE::SET_RANDOM_TRAINS", "b->", false)
    end
    X.sound_tick(me)
    X.anim_tick(me, dt)
    X.switch_check(me)
    X.dog_tick(me, dt, in_vehicle)
    S.ammo_t = (S.ammo_t or 0) - dt
    if S.ammo_t <= 0 then
        S.ammo_t = 0.25
        X.ammo_guard(me)
    end
    X.fatigue_frame(me)
    X.aim_reader_tick(dt)

    -- lavori a turno, per non superare il budget del tick
    S.scan_t -= dt
    S.veh_t -= dt
    S.merch_t -= dt
    S.target_t -= dt
    S.upd_t -= dt
    S.fuel_t -= dt
    if S.scan_t <= 0 then
        S.scan_t = 0.5
        scan_peds(me)
        end_grace()
        call("PLAYER::CLEAR_PLAYER_WANTED_LEVEL", "h->", me)
        ai("law", "LAW::_CLEAR_CRIME_RECORD_FOR_PED", "h,b->", me, true)
        guard_relationship_tick()
        local okn, night = call("CLOCK::_IS_NIGHT_TIME", "->b")
        local was = S.night
        S.night = okn and night == true
        if S.night and not was then
            toast(if C.NIGHT_HARD then X.T("E' notte: piu' zombie, piu' corridori, ti sentono da lontano")
                else X.T("E' notte: gli zombie sono piu' svegli"))
        end
    elseif S.veh_t <= 0 then
        S.veh_t = 0.5
        scan_traffic(me)
    elseif S.merch_t <= 0 then
        S.merch_t = 0.5
        merchant_tick(me)
        X.quest_tick(me)
    elseif S.target_t <= 0 then
        S.target_t = 0.3
        update_target(me)
    elseif S.upd_t <= 0 then
        local step = 0.2 - S.upd_t
        S.upd_t = 0.2
        update_zombies(me, step, in_vehicle)
        update_survival(me, step)
        S.alive_n = count_alive()
    elseif S.fuel_t <= 0 then
        S.fuel_t = 1.0
        X.fuel_tick(me)
        X.safe_tick(me, 1.0)
        X.horde_tick(me, 1.0)
        X.siege_tick(me, 1.0)
        X.fatigue_tick(me, 1.0)
    end

    S.save_t += dt
    if S.save_t >= 10 then
        S.save_t = 0
        save_state()
        remember_running(true)
    end
end)

-- il kit grafico disegna nel suo tick (budget suo)
vise.on_tick(function(dt: number)
    if X.GUI ~= nil and S.safe_blip_gui then
        pcall(X.GUI.update) -- serve al kit per i suoi segnalini (rimozioni ritentate)
    end
    local ok, err = pcall(UI.tick, dt)
    if not ok and not S.ui_warned then
        S.ui_warned = true
        log("kit grafico: " .. tostring(err))
    end
end)

if type(vise.on_unload) == "function" then
    pcall(vise.on_unload, function(_reason: any)
        if vise.native.available() then
            pcall(Prompt.remove_all)
            if S.on then
                pcall(turn_off, player_ped())
            end
        end
    end)
end

vise.events.on("vise.mods.restore_all", function()
    if S.on then
        S.want_on = false
    end
end)

log("caricata (spenta). F4 -> Extensions & Custom Menus -> Leonida Zombie, oppure Alt+Z")

---------------------------------------------------------------------------------------------------
-- Disegno col kit VISE (font del gioco, unita' su 1080 di altezza; colori 0..255)
---------------------------------------------------------------------------------------------------
local WHITE = { 255, 255, 255, 1 }
local SOFT = { 215, 222, 215, 1 }
local DIM = { 150, 160, 150, 1 }
local GOLD = { 226, 202, 172, 1 } -- osso: le scritte d'aiuto (prima erano gialle)
local GREEN = { 115, 217, 64, 1 }
local BG = { 10, 13, 10, 0.88 }
local CELL_BG = { 34, 37, 34, 0.95 }

local function txt(s: string, x: number, y: number, size: number, c: any, opts: any?)
    local o = opts or {}
    o.size = size
    o.color = c
    Draw.text(s, x, y, o)
end

-- immagini degli oggetti (scripts/leonida_zombie/icone64/<oggetto>.png: 64 px per casella, perche' il kit grafico
-- ha circa 2 MB per tutte le immagini e a 128 px non ci stavano;, "_r" = girato); se mancano, il riquadro colorato
-- tutte le icone stanno in UN solo foglio (scripts/leonida_zombie/atlas_icone.png, 64 px per casella):
-- VISE carica al massimo una quindicina di immagini in tutto, quindi una per oggetto non ci stava.
-- Qui sotto: dove sta ogni icona nel foglio (angoli in proporzione: u1, v1, u2, v2).
local ICON_UV: { [string]: { number } } = {
    acqua = { 0.258789, 0.492898, 0.381836, 0.613163 },
    acqua_r = { 0.641602, 0.616004, 0.889648, 0.675663 },
    acqua_sporca = { 0.387695, 0.492898, 0.510742, 0.613163 },
    acqua_sporca_r = { 0.004883, 0.739110, 0.252930, 0.798769 },
    alcol = { 0.516602, 0.492898, 0.639648, 0.613163 },
    alcol_r = { 0.258789, 0.739110, 0.506836, 0.798769 },
    assi = { 0.262695, 0.616004, 0.635742, 0.675663 },
    assi_r = { 0.258789, 0.186080, 0.381836, 0.366951 },
    attrezzi = { 0.512695, 0.739110, 0.760742, 0.798769 },
    attrezzi_r = { 0.645508, 0.492898, 0.768555, 0.613163 },
    barricata = { 0.004883, 0.002367, 0.377930, 0.183239 },
    bende = { 0.766602, 0.801610, 0.889648, 0.861269 },
    bibita = { 0.004883, 0.864110, 0.127930, 0.923769 },
    borsone = { 0.387695, 0.186080, 0.760742, 0.306345 },
    borsone_r = { 0.004883, 0.186080, 0.252930, 0.366951 },
    cancello = { 0.383789, 0.002367, 0.756836, 0.183239 },
    contanti = { 0.133789, 0.864110, 0.256836, 0.923769 },
    crocchette = { 0.774414, 0.492898, 0.897461, 0.613163 },
    crocchette_r = { 0.004883, 0.801610, 0.252930, 0.861269 },
    energetica = { 0.262695, 0.864110, 0.385742, 0.923769 },
    esca = { 0.391602, 0.864110, 0.514648, 0.923769 },
    kit = { 0.004883, 0.369792, 0.252930, 0.490057 },
    medicine = { 0.520508, 0.864110, 0.643555, 0.923769 },
    munizioni = { 0.258789, 0.801610, 0.506836, 0.861269 },
    munizioni_r = { 0.004883, 0.616004, 0.127930, 0.736269 },
    nastro = { 0.649414, 0.864110, 0.772461, 0.923769 },
    polvere = { 0.778320, 0.864110, 0.901367, 0.923769 },
    razione = { 0.512695, 0.801610, 0.760742, 0.861269 },
    razione_r = { 0.133789, 0.616004, 0.256836, 0.736269 },
    rottami = { 0.004883, 0.926610, 0.127930, 0.986269 },
    scatoletta = { 0.133789, 0.926610, 0.256836, 0.986269 },
    snack = { 0.262695, 0.926610, 0.385742, 0.986269 },
    stracci = { 0.391602, 0.926610, 0.514648, 0.986269 },
    stufato = { 0.520508, 0.926610, 0.643555, 0.986269 },
    tanica = { 0.258789, 0.369792, 0.506836, 0.490057 },
    tanica_vuota = { 0.512695, 0.369792, 0.760742, 0.490057 },
    zaino = { 0.004883, 0.492898, 0.252930, 0.613163 },
}

local function item_picture(id: string, rotated: boolean): (any, any)
    local key = if rotated then id .. "_r" else id
    local uv = ICON_UV[key]
    if uv == nil then
        return nil, nil
    end
    if X.atlas == nil then
        local okp, pic = pcall(Draw.picture, "leonida_zombie/atlas_icone.png")
        X.atlas = if okp and pic ~= nil then pic else false
    end
    if X.atlas == false then
        return nil, nil
    end
    return X.atlas, uv
end

local function draw_item(it: any, gx: number, gy: number, cell: number, alpha: number)
    local d = ITEMS[it.id]
    local w, h = size_of(it)
    local x, y = gx + it.x * cell + 4, gy + it.y * cell + 4
    local c = d.col
    local rotated = it.r == true and d.w ~= d.h
    local pic, uv = item_picture(it.id, rotated)
    local q = it.n or 1
    if pic ~= nil then
        -- fondo appena colorato, poi l'immagine senza sfondo
        Draw.rect(x, y, w * cell - 8, h * cell - 8, { c[1] * 0.25, c[2] * 0.25, c[3] * 0.25, 0.55 * alpha })
        Draw.image(pic, x + 2, y + 2, w * cell - 12, h * cell - 12, { 255, 255, 255, alpha }, uv)
        if q > 1 then
            txt("x" .. tostring(q), x + w * cell - 14, y + h * cell - 38, 20, { 255, 230, 160, alpha }, { face = "bold", align = "right" })
        end
        return
    end
    Draw.rect(x, y, w * cell - 8, h * cell - 8, { c[1] * 0.6, c[2] * 0.6, c[3] * 0.6, 0.95 * alpha })
    if not S.crowded or w * h > 1 then -- troppi oggetti: niente scritta sui pezzi da 1 cella (budget di disegno)
        txt(d.lab, x + 6, y + 12, 22, { 255, 255, 255, alpha }, { face = "bold", max_width = w * cell - 18 })
    end
end

local function draw_grid(g: any, gx: number, gy: number, cell: number, title: string, active: boolean)
    txt(title, gx, gy - 40, 28, if active then GOLD else DIM, { face = "condensed" })
    Draw.rect(gx, gy, g.w * cell, g.h * cell, CELL_BG)
    for x = 1, g.w - 1 do
        Draw.rect(gx + x * cell - 1, gy, 2, g.h * cell, { 0, 0, 0, 0.9 })
    end
    for y = 1, g.h - 1 do
        Draw.rect(gx, gy + y * cell - 1, g.w * cell, 2, { 0, 0, 0, 0.9 })
    end
    for _, it in g.items do
        draw_item(it, gx, gy, cell, 1.0)
    end
end

local CRAFT_W = 560
local CRAFT_ROW = 96
local CRAFT_VISIBLE = 5

local function draw_craft(x: number, y: number)
    txt(X.T("Banco di lavoro"), x, y - 40, 28, GOLD, { face = "condensed" })
    local first = math.clamp(S.craft_i - 2, 1, math.max(1, #X.RECIPES - CRAFT_VISIBLE + 1))
    if first > 1 then
        txt("^", x + CRAFT_W - 24, y - 34, 22, GOLD, { face = "bold" })
    end
    if first + CRAFT_VISIBLE - 1 < #X.RECIPES then
        txt("v", x + CRAFT_W - 24, y + CRAFT_VISIBLE * CRAFT_ROW - 4, 22, GOLD, { face = "bold" })
    end
    for i = first, math.min(#X.RECIPES, first + CRAFT_VISIBLE - 1) do
        local r = X.RECIPES[i]
        local ry = y + (i - first) * CRAFT_ROW
        local ok = X.can_craft(r)
        local d = ITEMS[r.out]
        Draw.rect(x, ry, CRAFT_W, CRAFT_ROW - 8, if i == S.craft_i then { 48, 52, 44, 0.95 } else CELL_BG)
        local pic, uv = item_picture(r.out, false)
        if pic ~= nil then
            local sc = 76 / math.max(d.w, d.h)
            local iw, ih = d.w * sc, d.h * sc
            Draw.image(pic, x + 6 + (76 - iw) / 2, ry + 6 + (76 - ih) / 2, iw, ih, { 255, 255, 255, if ok then 1 else 0.45 }, uv)
        end
        -- poche scritte (ogni lettera e' un pezzo del budget di disegno): nome corto, ingredienti come icone + "ho/servono"
        txt(d.lab .. (if r.n > 1 then " x" .. tostring(r.n) else ""), x + 96, ry + 8, 24, if ok then WHITE else DIM, { face = "bold" })
        local ix = x + 96
        for _, need in r.need do
            local nd = ITEMS[need[1]]
            local have = X.count_avail(need[1])
            local ipic, iuv = item_picture(need[1], false)
            if ipic ~= nil then
                local s2 = 38 / math.max(nd.w, nd.h)
                Draw.image(ipic, ix + (38 - nd.w * s2) / 2, ry + 44 + (38 - nd.h * s2) / 2, nd.w * s2, nd.h * s2, WHITE, iuv)
            end
            txt(string.format("%d/%d", have, need[2]), ix + 42, ry + 52, 20,
                if have >= need[2] then { 140, 220, 120, 1 } else { 230, 130, 110, 1 }, { face = "bold" })
            ix += 112
        end
        if i == S.craft_i then
            Draw.frame(x, ry, CRAFT_W, CRAFT_ROW - 8, 4, GOLD)
        end
    end
end

local function draw_bag()
    local sw, sh = Draw.width(), Draw.height()
    S.crowded = #S.bag.items + (if S.box ~= nil then #S.box.items else 0) > 22
    local cell = 84
    local bagg = bag_grid()
    local box = S.box
    local craft = S.panel == "craft"
    local gap = 70
    local left_w = if craft then CRAFT_W elseif box ~= nil then box.w * cell else 0
    local total_w = bagg.w * cell + (if left_w > 0 then left_w + gap else 0)
    local x0 = math.floor((sw - total_w) / 2)
    local craft_rows = math.ceil(math.min(#X.RECIPES, CRAFT_VISIBLE) * CRAFT_ROW / cell)
    local rows = math.max(bagg.h, if craft then craft_rows elseif box ~= nil then box.h else 0)
    local y0 = math.floor((sh - rows * cell) / 2) - 40
    -- il riquadro e' largo almeno quanto le scritte sotto (con le tasche 4x3 uscivano)
    local panel_w = math.max(total_w + 72, 760)
    local px = math.floor((sw - panel_w) / 2)
    local text_w = panel_w - 72
    local tx = px + 36
    Draw.rect(px, y0 - 80, panel_w, rows * cell + 250, BG)
    Draw.rect(px, y0 - 80, panel_w, 5, GREEN)
    local bx = x0
    if craft then
        draw_craft(x0, y0)
        bx = x0 + CRAFT_W + gap
    elseif box ~= nil then
        draw_grid(box, x0, y0, cell, box.name, S.panel == "box")
        bx = x0 + box.w * cell + gap
    end
    local lv = BAG_LEVELS[S.bag.level]
    draw_grid(bagg, bx, y0, cell, string.format(X.T("La tua borsa: %s %dx%d"), lv.nome, lv.w, lv.h), S.panel == "bag")

    local info_y = y0 + rows * cell + 26
    if craft then
        txt(ITEMS[X.RECIPES[S.craft_i].out].nome, tx, info_y, 26, GOLD, { face = "bold" })
        txt(X.T("A crea   B borsa   LB/RB pannelli"), tx, info_y + 50, 22, SOFT)
        return
    end
    local g = if S.panel == "box" and box ~= nil then box else bagg
    local gx = if S.panel == "box" and box ~= nil then x0 else bx
    local h = S.held
    if h ~= nil then
        local cw, ch = size_of(h.it)
        local ok = fits(g, cw, ch, S.cx, S.cy, nil)
        draw_item({ id = h.it.id, x = S.cx, y = S.cy, r = h.it.r }, gx, y0, cell, 0.75)
        Draw.frame(gx + S.cx * cell, y0 + S.cy * cell, cw * cell, ch * cell, 5, if ok then { 90, 240, 90, 1 } else { 240, 70, 70, 1 })
    else
        local it = item_at(g, S.cx, S.cy)
        if it ~= nil then
            local w2, h2 = size_of(it)
            Draw.frame(gx + it.x * cell, y0 + it.y * cell, w2 * cell, h2 * cell, 5, GOLD)
        else
            Draw.frame(gx + S.cx * cell, y0 + S.cy * cell, cell, cell, 5, GOLD)
        end
    end

    local focus = if h ~= nil then h.it else item_at(g, S.cx, S.cy)
    if focus ~= nil then
        local d = ITEMS[focus.id]
        local eff = {}
        if d.fame then table.insert(eff, X.T("fame +") .. d.fame) end
        if d.sete then table.insert(eff, X.T("sete +") .. d.sete) end
        if d.salute then table.insert(eff, string.format(X.T("energia +%d%%"), math.floor(d.salute * 100))) end
        if d.male then table.insert(eff, string.format(X.T("vita -%d%% (filtrala al banco)"), math.floor(d.male * 100))) end
        if d.sveglia then table.insert(eff, string.format(X.T("stanchezza -%d"), d.sveglia)) end
        if d.ammo then table.insert(eff, string.format(X.T("+%d colpi all'arma selezionata"), C.AMMO_ADD)) end
        if d.bag then table.insert(eff, X.T("Y per usarla come borsa")) end
        if d.part then table.insert(eff, X.T("si usa al banco di lavoro del rifugio")) end
        if d.repair then table.insert(eff, X.T("Y vicino a un'auto: la ripara")) end
        if d.dog then table.insert(eff, string.format(X.T("Y col cane vicino: vita del cane +%d%%"), math.floor(C.DOG_FOOD * 100))) end
        if d.lure then table.insert(eff, X.T("Y: attira gli zombie qui per 30 s")) end
        if d.fuel then table.insert(eff, string.format(X.T("Y vicino a un'auto: +%d%% di benzina"), math.floor(C.CAN_FUEL * 100))) end
        if box ~= nil and box.shop and S.panel == "box" and h == nil then
            local price = PRICES[focus.id] or 1000
            table.insert(eff, string.format(X.T("PREZZO %d $ (%d mazzette, ne hai %d)"), price, math.ceil(price / CASH_VALUE), cash_in_bag()))
        end
        local qn = focus.n or 1
        txt(d.nome .. (if qn > 1 then string.format(" (x%d)", qn) else "") .. (if #eff > 0 then "   " .. table.concat(eff, ", ") else ""), tx, info_y, 26, GOLD,
            { face = "bold", wrap = text_w })
    end
    local hints = { if box ~= nil and box.shop and S.panel == "box" and h == nil then X.T("A compra")
        elseif S.panel == "box" and h == nil then X.T("A metti in borsa") else X.T("A prendi/posa") }
    if h ~= nil then
        table.insert(hints, X.T("X ruota"))
    elseif box ~= nil then
        table.insert(hints, X.T("X prendi tutto"))
    end
    table.insert(hints, X.T("Y usa"))
    table.insert(hints, X.T("View butta"))
    table.insert(hints, if box ~= nil then X.T("LB/RB lato e banco") else X.T("LB/RB banco di lavoro"))
    table.insert(hints, X.T("B chiudi"))
    txt(table.concat(hints, "    "), tx, info_y + 70, 22, SOFT, { wrap = text_w })
end

local function draw_banner()
    local b = S.banner
    if b == nil then
        return
    end
    local age = S.clock - b.t
    if age > 4.5 then
        S.banner = nil
        return
    end
    local a = math.min(1, age / 0.35, (4.5 - age) / 0.8)
    local sw = Draw.width()
    local y = 150 + (1 - math.min(1, age / 0.35)) * -20
    Draw.rect(sw / 2 - 360, y - 14, 720, if b.sub then 112 else 82, { 12, 3, 3, 0.72 * a })
    Draw.rect(sw / 2 - 360, y - 14, 720, 3, { 190, 30, 25, 0.95 * a })
    Draw.rect(sw / 2 - 360, y + (if b.sub then 95 else 65), 720, 3, { 190, 30, 25, 0.95 * a })
    local pulse = 0.85 + 0.15 * math.sin(age * 6)
    txt(b.title, sw / 2, y, 44, { 235, 70 * pulse, 55 * pulse, a }, { align = "center", face = "condensed", max_width = 690 })
    if b.sub then
        txt(b.sub, sw / 2, y + 56, 22, { 225, 215, 205, 0.9 * a }, { align = "center", max_width = 690 })
    end
end

function X.draw_talk()
    local tk = S.talk
    local sw, sh = Draw.width(), Draw.height()
    local w = 900
    local x, y = sw / 2 - w / 2, sh - 400
    local al = math.min(1, (S.clock - tk.t) / 0.2)
    Draw.rect(x, y, w, 196, { 12, 4, 4, 0.9 * al })
    Draw.shape("fade_right", x + w, y, 80, 196, { 12, 4, 4, 0.9 * al })
    Draw.shape("fade_right", x - 80, y, 80, 196, { 12, 4, 4, 0.9 * al }, 180)
    Draw.rect(x, y, w, 2, { 160, 22, 18, al })
    Draw.rect(x, y + 194, w, 2, { 160, 22, 18, 0.6 * al })
    txt(string.upper(tk.who), x + 28, y + 14, 30, { 214, 52, 40, al }, { face = "condensed", tracking = 2 })
    txt(tk.text, x + 28, y + 56, 23, { 228, 214, 194, al }, { wrap = w - 56 })
    local hint = (if tk.a ~= nil then "A  " .. tk.a .. "        " else "") .. "B  " .. tk.b
    txt(hint, x + w - 28, y + 158, 22, { 200, 186, 166, al }, { align = "right", face = "condensed", tracking = 1 })
end

local function draw_toasts()
    -- fascia scura che sfuma ai lati, filo rosso sangue sopra e sotto, testo color osso che trema appena
    local sw, sh = Draw.width(), Draw.height()
    local y = sh - 158
    local first = if S.open or S.talk ~= nil then math.max(1, #S.toasts) else math.max(1, #S.toasts - 1)
    for i = #S.toasts, first, -1 do
        local t = S.toasts[i]
        local age = S.clock - t[2]
        if age < 5.0 then
            local al = math.min(1, age / 0.22, (5.0 - age) / 0.7)
            al *= 0.93 + 0.07 * math.sin(S.clock * 11 + i * 1.7)
            local tw = Draw.text(t[1], 0, 0, { size = 26, face = "condensed", measure = true, max_width = 800, tracking = 1 })
            local w = math.min(860, (tw or 400) + 110)
            local x = sw / 2 - w / 2
            local lift = (1 - math.min(1, age / 0.22)) * 12
            Draw.rect(x, y - 8 + lift, w, 46, { 16, 4, 4, 0.82 * al })
            Draw.shape("fade_right", x + w, y - 8 + lift, 70, 46, { 16, 4, 4, 0.82 * al })
            Draw.shape("fade_right", x - 70, y - 8 + lift, 70, 46, { 16, 4, 4, 0.82 * al }, 180)
            Draw.rect(x, y - 8 + lift, w, 2, { 150, 20, 16, 0.85 * al })
            txt(t[1], sw / 2 + 4, y + lift, 26, { 228, 214, 194, al }, { align = "center", face = "condensed", max_width = 800, tracking = 1 })
            y -= 54
        end
    end
end

-- Indicatori animati in colonna: anello di puntini che si accende fino al valore (con una scia che gira),
-- liquido scuro e trasparente con la superficie chiara, onda e bollicine, numero che scorre, lampo quando cala.
local METER = {} -- [nome] = { shown, last, flash }
local DOTS = 22

local function meter_state(key: string, target: number, dt: number): any
    local m = METER[key]
    if m == nil then
        m = { shown = target, last = target, flash = 0 }
        METER[key] = m
    end
    if target < m.last - 0.02 then
        m.flash = 0.6 -- calo improvviso (colpo, fame, sete)
    end
    m.last = target
    m.shown += (target - m.shown) * math.min(1, dt * 4)
    m.flash = math.max(0, m.flash - dt)
    return m
end

local function round_meter(cx: number, cy: number, d: number, m: any, col: any, label: string, phase: number)
    local f = clamp(m.shown, 0, 1)
    local t = S.clock
    local r = d / 2
    local x, y = cx - r, cy - r
    local low = f < 0.25
    local beat = if low then 0.55 + 0.45 * math.abs(math.sin(t * 4 + phase)) else 1
    local fl = m.flash / 0.6
    -- alone che respira
    local glow = 0.10 + 0.06 * math.sin(t * 1.6 + phase) + (if low then 0.12 * beat else 0) + 0.25 * fl
    Draw.shape("soft", x - d * 0.35, y - d * 0.35, d * 1.7, d * 1.7, { col[1], col[2], col[3], glow })
    -- vetro
    Draw.shape("circle", x, y, d, d, { 6, 8, 10, 0.78 })
    -- liquido: corpo scuro e trasparente, poi la fascia della superficie piu' chiara
    if f > 0.01 then
        local fill_h = d * f
        local top = y + d - fill_h
        Draw.clip({ x, top, d, fill_h })
        Draw.shape("circle", x + 3, y + 3, d - 6, d - 6, { col[1] * 0.45, col[2] * 0.45, col[3] * 0.45, 0.75 })
        Draw.clip({ x, top, d, math.min(fill_h, d * 0.16) })
        Draw.shape("circle", x + 3, y + 3, d - 6, d - 6, { col[1], col[2], col[3], 0.55 * beat })
        Draw.clip(nil)
        -- onda e bollicine dentro la parte piena
        local dy = top - cy
        local half = math.sqrt(math.max(0, (r - 4) ^ 2 - dy * dy))
        if half > 4 and f < 0.97 then
            for i = 0, 1 do
                local wx = cx + math.sin(t * 1.3 + phase + i * 2.4) * half * 0.6
                Draw.shape("soft", wx - 7, top - 4, 14, 8, { 255, 255, 255, 0.22 })
            end
        end
        if fill_h > d * 0.25 then
            for i = 0, 1 do
                local k = (t * 0.35 + i * 0.5 + phase * 0.13) % 1
                local by = y + d - 6 - k * (fill_h - 10)
                local bx = cx + math.sin(t * 2 + i * 3 + phase) * r * 0.35
                Draw.shape("circle", bx - 2, by - 2, 4, 4, { 255, 255, 255, 0.35 * (1 - k) })
            end
        end
    end
    -- anello di puntini: accesi fino al valore, una scia che gira, bianchi nel lampo
    local ring = r + 6
    local head = math.floor((t * 9 + phase * 3) % DOTS)
    for i = 0, DOTS - 1 do
        local ang = -math.pi / 2 + (i / DOTS) * math.pi * 2
        local px, py = cx + math.cos(ang) * ring, cy + math.sin(ang) * ring
        local lit = (i + 0.5) / DOTS <= f
        local c
        if fl > 0 and lit then
            c = { 255, 255, 255, 0.6 + 0.4 * fl }
        elseif lit then
            local trail = (head - i) % DOTS
            local boost = if trail < 4 then (4 - trail) / 4 else 0
            c = { col[1] + (255 - col[1]) * boost * 0.6, col[2] + (255 - col[2]) * boost * 0.6, col[3] + (255 - col[3]) * boost * 0.6,
                (0.75 + 0.25 * boost) * beat }
        else
            c = { 255, 255, 255, 0.10 }
        end
        local sz = if lit then 4 else 3
        Draw.shape("circle", px - sz / 2, py - sz / 2, sz, sz, c)
    end
    txt(tostring(math.floor(f * 100 + 0.5)), cx, cy - 9, 17, WHITE, { face = "bold", align = "center" })
    txt(label, cx + ring + 12, cy - 8, 15, { 220, 225, 230, 0.85 }, { face = "condensed" })
end

-- versione leggera per quando la borsa e' aperta: niente puntini (budget di disegno), con l'anteprima di quanto
-- salirebbe la barra usando l'oggetto sotto il cursore
local function mini_meter(cx: number, cy: number, d: number, f: number, add: number, col: any, label: string)
    f = clamp(f, 0, 1)
    local after = clamp(f + add, 0, 1)
    local x, y = cx - d / 2, cy - d / 2
    Draw.shape("circle", x, y, d, d, { 6, 8, 10, 0.85 })
    if after > f + 0.005 then
        local h2 = d * after
        Draw.clip({ x, y + d - h2, d, d * (after - f) })
        Draw.shape("circle", x + 3, y + 3, d - 6, d - 6, { col[1], col[2], col[3], 0.25 + 0.2 * math.abs(math.sin(S.clock * 3)) })
        Draw.clip(nil)
    end
    if f > 0.01 then
        local fill_h = d * f
        Draw.clip({ x, y + d - fill_h, d, fill_h })
        Draw.shape("circle", x + 3, y + 3, d - 6, d - 6, { col[1] * 0.5, col[2] * 0.5, col[3] * 0.5, 0.85 })
        Draw.clip(nil)
    end
    Draw.shape("ring", x, y, d, d, { col[1], col[2], col[3], 0.9 })
    txt(tostring(math.floor(f * 100 + 0.5)), cx, cy - 9, 17, WHITE, { face = "bold", align = "center" })
    local tail = if after > f + 0.005 then string.format("  %d > %d", math.floor(f * 100 + 0.5), math.floor(after * 100 + 0.5)) else ""
    txt(label .. tail, cx + d / 2 + 10, cy - 8, 15, if tail ~= "" then GOLD else { 220, 225, 230, 0.85 }, { face = "condensed" })
end

local function draw_mini_meters(focus_id: string?)
    local d = 38
    local cx, y0 = 30 + d / 2, 300
    local add_v, add_f, add_s, add_r = 0, 0, 0, 0
    if focus_id ~= nil then
        local it = ITEMS[focus_id]
        add_v = it.salute or 0
        add_f = (it.fame or 0) / 100
        add_s = (it.sete or 0) / 100
        add_r = (it.sveglia or 0) / 100
    end
    local span = S.max_health - hp_floor()
    local life = if span > 0 then (S.health - hp_floor()) / span else 0
    mini_meter(cx, y0, d, life, add_v, { 235, 72, 88 }, X.T("VITA"))
    mini_meter(cx, y0 + 56, d, S.hunger / 100, add_f, { 247, 170, 50 }, X.T("FAME"))
    mini_meter(cx, y0 + 112, d, S.thirst / 100, add_s, { 70, 175, 255 }, X.T("SETE"))
    if C.FATIGUE then
        mini_meter(cx, y0 + 168, d, 1 - S.fatigue / 100, add_r, { 165, 140, 235 }, X.T("RIPOSO"))
    end
end

local function draw_hud()
    local dt = clamp(S.hud_dt or (1 / 30), 0, 0.1)
    local d = 40
    local step = 68
    local x0, y0 = 30, 250
    local cx = x0 + 14 + d / 2 + 6
    local span = S.max_health - hp_floor()
    local life = if span > 0 then (S.health - hp_floor()) / span else 0
    local dogbar = C.DOG and S.dog ~= nil
    local n = 3 + (if C.FATIGUE then 1 else 0) + (if S.fuel_now ~= nil then 1 else 0) + (if dogbar then 1 else 0)
    Draw.round_rect(x0, y0, 150, step * n + 10, 16, { 6, 8, 10, 0.42 })
    round_meter(cx, y0 + 6 + step * 0.5, d, meter_state("vita", life, dt), { 235, 72, 88 }, X.T("VITA"), 0)
    round_meter(cx, y0 + 6 + step * 1.5, d, meter_state("fame", S.hunger / 100, dt), { 247, 170, 50 }, X.T("FAME"), 2.1)
    round_meter(cx, y0 + 6 + step * 2.5, d, meter_state("sete", S.thirst / 100, dt), { 70, 175, 255 }, X.T("SETE"), 4.2)
    local row = 3.5
    if C.FATIGUE then
        round_meter(cx, y0 + 6 + step * row, d, meter_state("riposo", 1 - S.fatigue / 100, dt), { 165, 140, 235 }, X.T("RIPOSO"), 8.4)
        row += 1
    end
    if dogbar then
        round_meter(cx, y0 + 6 + step * row, d, meter_state("cane", (S.dog :: any).hp or 1, dt), { 196, 150, 98 },
            if (S.dog :: any).ped ~= nil then X.T("CANE") else X.T("CANE (via)"), 7.1)
        row += 1
    end
    if S.fuel_now ~= nil then
        round_meter(cx, y0 + 6 + step * row, d, meter_state("benzina", S.fuel_now, dt), { 224, 196, 74 }, X.T("BENZINA"), 6.3)
    end
    local ty = y0 + step * n + 18
    local hz = S.horde
    local extra = if hz ~= nil and hz.phase == "on" then string.format(X.T("  -  ORDA %d:%02d"), math.floor(hz.t / 60), math.floor(hz.t % 60))
        elseif hz ~= nil then X.T("  -  arriva un'orda")
        elseif S.siege ~= nil then X.T("  -  ASSALTO AL RIFUGIO")
        elseif X.loud_now() then X.T("  -  ti hanno sentito") elseif S.night then X.T("  -  notte") else ""
    txt(string.format(X.T("%d zombie%s"), S.alive_n, extra), x0 + 4, ty, 15,
        if X.loud_now() or hz ~= nil or S.siege ~= nil then { 240, 120, 100, 1 } else DIM)
    local hint = if S.target ~= nil and S.target.stash then X.T("Il tuo bagagliaio: aprilo (o RB + giu')")
        elseif S.target ~= nil and S.target.kind == "locker" then X.T("Y: armadietto del rifugio")
        elseif S.target ~= nil and S.target.kind == "car" then X.T("Apri il bagagliaio")
        elseif S.target ~= nil then ("Y: " .. string.lower(prompt_text(S.target)))
        elseif S.resting then X.T("Rifugio: sei al sicuro e riposi")
        elseif S.in_safe and (S.safe_threat or 0) > 0 then string.format(X.T("Rifugio: %d zombie intorno"), S.safe_threat)
        elseif S.in_safe then X.T("Rifugio: zona sicura")
        elseif S.spot_hint ~= nil then S.spot_hint
        else nil
    if hint ~= nil then
        txt(hint, x0 + 4, ty + 19, 15, GOLD, { max_width = 360 })
    end
    local qh = X.quest_hud()
    if qh ~= nil then
        txt(qh, x0 + 4, ty + (if hint ~= nil then 38 else 19), 15, { 222, 90, 72, 1 }, { max_width = 380 })
    end
end

local function draw_all(dt: number)
    S.hud_dt = dt
    if not S.on then
        return
    end
    if S.open then
        local focus_id = nil
        if S.panel == "craft" then
            focus_id = X.RECIPES[S.craft_i].out
        else
            local g = if S.panel == "box" and S.box ~= nil then S.box else bag_grid()
            local focus = if S.held ~= nil then S.held.it else item_at(g, S.cx, S.cy)
            focus_id = if focus ~= nil then focus.id else nil
        end
        draw_mini_meters(focus_id)
        draw_bag()
    elseif S.show_hud and S.talk == nil then
        draw_hud()
    end
    if not S.open then
        draw_banner()
    end
    if S.talk ~= nil then
        X.draw_talk()
    end
    draw_toasts()
end

-- protetto: se il disegno va in errore lo scrivo nel log (una volta) e la grafica continua invece di spegnersi
UI.hud(function(dt: number)
    local ok, err = pcall(draw_all, dt)
    if not ok and not S.draw_warned then
        S.draw_warned = true
        log("errore nel disegno: " .. tostring(err))
    end
end)
