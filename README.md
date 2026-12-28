# Orbita Blood

Studio musicale 3D per Mac. Premi **Spazio** e le note di *Night Drive* si muovono a tempo con la musica. Fai clic su un oggetto per selezionare la parte, premi **S** per ascoltarla da sola o fai doppio clic per aprire il piano roll. Puoi cambiare note, timbro ed effetti mentre il brano suona.

![La scena 3D di Night Drive in Orbita Blood](docs/Stage.png)

Lo studio è scritto in [Blood](https://blood-lang.org/). Include il motore sonoro, il mixer, gli editor, la scena 3D e il compositore. Per iniziare apri [Orbita.app](dist/Orbita.app) dalla cartella `dist`. Se parti dai sorgenti, segui le [istruzioni di compilazione](#compilare-dai-sorgenti).

Serve un Mac Apple Silicon con macOS 15 o successivo. L'eseguibile contiene già il runtime Blood. Campioni e modelli locali sono inclusi nel pacchetto, firmato ad hoc per l'uso sul Mac. Al primo avvio si apre *Night Drive*. Agli avvii successivi Orbita recupera l'ultima sessione.

## Comporre con l'IA

Premi **⌘N** per iniziare da una sessione vuota, poi **⌘K** per scrivere. Prova queste richieste una alla volta.

> Crea due battute in 4/4 a 122 BPM, prima Dm7 e poi G7. Aggiungi soltanto un pianoforte a coda, con un accordo sul primo e sul terzo movimento di ciascuna battuta.

> Change this piano to an organ with a rotary speaker and a subtle phaser. Keep all notes exactly as written.

Premi **V** e pronuncia «Porta il tempo a 132 battiti al minuto». Ogni modifica entra nella cronologia del progetto. **⌘Z** annulla l'ultima e **⇧⌘Z** la ripristina. Se parli mentre il sistema elabora una richiesta, la successiva resta in coda. Premi **Esc** per interrompere.

L'interfaccia è in inglese. Puoi comporre liberamente in italiano e inglese, usare uno dei 142 strumenti o partire da uno degli 86 esempi di *Examples & Starting Points*. Le note generate sono modificabili come quelle inserite a mano.

**Connessione e dati.** La composizione e la trascrizione dei comandi vocali usano Vercel AI Gateway e consumano credito. Il compositore riceve il testo e il contesto musicale del progetto, inclusi nomi, note, selezione e mix. *Voice Command* e *Hands-Free Commands* inviano le frasi rilevate, con gli eventuali rumori di fondo, al servizio di trascrizione. Disattiva l'ascolto continuo prima di parlare in privato. *Record*, analisi del canto, editor, MIDI, riproduzione ed esportazioni funzionano sul Mac. L'audio delle registrazioni salvate nel progetto resta locale.

**Configurazione.** L'app cerca `AI_GATEWAY_API_KEY` nell'ambiente, poi nel file `.env.local` alla radice del progetto quando è in `dist`, infine nel Portachiavi. Se la sposti, apri *Orbita → Settings* e salva la chiave nel Portachiavi. La chiave resta fuori dal pacchetto. Il Portachiavi e il ripristino di Orbita Blood sono separati da quelli dell'app desktop originale. L'ultima sessione viene salvata in `~/Library/Application Support/Orbita Blood/Last Session.orbita`. Per conservare una versione usa **⌘S**.

## Suonare, registrare ed esportare

| Azione | Tasti |
| --- | --- |
| Avvia o metti in pausa, ferma e torna all'inizio | Spazio, ⇧Spazio |
| Mostra tracce, editor o controlli della parte | T, E, I |
| Apri arrangiamento, piano roll o mixer | 1, 2, 3 |
| Isola o silenzia una parte | S, M |
| Aggiungi uno strumento, modifica accordi e lunghezza | ⌘T, ⌘J |
| Apri un progetto, sfoglia gli esempi, importa audio | ⌘O, ⇧⌘O, ⌘I |
| Scrivi, detta, attiva i comandi vocali continui | ⌘K, V, ⇧V |
| Registra audio, canto o MIDI | R |
| Nascondi i controlli, apri la proiezione | F, ⇧⌘P |
| Salva, esporta, apri la guida | ⌘S, ⌘E, ⌘/ |

![Piano roll e controlli dello strumento](docs/Piano.png)

Se *Hands-Free Commands* era attivo prima di registrare, termina la registrazione con **R** per riprendere l’ascolto dei comandi. Anche la fine automatica della registrazione ripristina l’ascolto. Per disattivarlo, scegli *Finish*, metti in pausa o sposta la posizione di riproduzione durante la registrazione.

Per cantare usa le cuffie. Premi **R**, scegli *Sing a melody*, *Sing a rhythm* o *Sing a bass line* e aspetta il conteggio. Puoi correggere le note nel piano roll. Per conservare anche la registrazione usa *Record → Add last take as audio* prima di registrare di nuovo o cambiare progetto. *Record vocals* conserva l'audio originale insieme ai parametri degli effetti. Per un file esistente usa *File → Import Audio* oppure *File → Extract MIDI from Audio*. Una voce isolata, con una nota per volta, dà i risultati più affidabili.

Salva in formato `.orbita` per conservare note, suoni, effetti, registrazioni e curve. Per condividere il risultato puoi esportare WAV, tracce separate, MIDI o video MP4. Per ricostruire il mix in un'altra DAW importa tutti gli stem, incluso *Shared FX*, allineati allo stesso punto e con guadagno unitario.

In [dist/Examples](dist/Examples/Examples.md) trovi sei brani modificabili con WAV e MIDI, tre video e tre cartelle di stem. Apri [Backlit](dist/Examples/Backlit.orbita) con ⌘O per sentire la [voce registrata](Benchmarks/Fixtures/README.md) nella prima battuta e il suo arrangiamento a tre voci nella quinta. Puoi anche [guardare il video](dist/Examples/Backlit.mp4). [After Hours](dist/Examples/After%20Hours.orbita) mostra un arrangiamento ricostruito dalle risposte a undici comandi parlati e da esempi di canto sintetico.

## Compilare dai sorgenti

Servono Xcode e i suoi strumenti a riga di comando. Al primo avvio [Scripts/blood](Scripts/blood) scarica il compilatore 0.0.22 per Apple Silicon, ne verifica il digest SHA-256 e lo installa in `.build`. Puoi anche impostare `BLOOD` sul percorso assoluto di un compilatore della stessa versione. Una volta disponibile il compilatore, la build funziona offline e senza chiave IA.

```sh
make app
open dist/Orbita.app
```

[main.blood](Blood/Mac/main.blood) avvia direttamente l'app. Il codice in [Blood](Blood) chiama le API di macOS per finestre, dispositivi, rete e formati multimediali. [Audio](Audio), [PCM](PCM), [Vocal](Vocal) e [Neural](Neural) contengono la sintesi, la lettura dei campioni, l'elaborazione vocale e l'inferenza locale. La build genera il programma per la GPU dai sorgenti [Lighting](Lighting). La [mappa del codice](docs/strumenti.md) spiega dove intervenire.

| Comando | Risultato |
| --- | --- |
| `make engine` | Test Blood di sintesi, decodifica e voce, senza finestre o dispositivi |
| `make test` | Suite Blood in modalità release, inclusi AppKit, Metal, audio silenziato e rete locale |
| `make verify` | Suite, pacchetto firmato, controlli delle finestre e della scena, prove offline del compositore e delle esportazioni |
| `make launch-check` | Apre per pochi secondi una copia identica dell'app con una sessione di prova isolata, verifica il recupero e la chiude |
| `make verify-audio` | Confronta strumenti, mix ed esportazioni con le misure di riferimento e prova il motore in tempo reale |
| `make compare-models` | Confronta Silero e SwiftF0 in Blood con le due reti eseguite da Core ML sullo stesso Mac |
| `make showcase` | Genera i sei brani in `dist/Examples` e verifica il manifesto dei file. Conserva la versione precedente in `dist` |
| `make lint` | Controlla il workspace e lo script di avvio del compilatore. Richiede anche ShellCheck |

Per le prove grafiche e audio usa una sessione macOS con Metal e un'uscita audio. I comandi della tabella funzionano senza contattare il servizio IA.

**Solo per il collaudo online a pagamento**, `make ai-check` invia al gateway due richieste scritte, una frase sintetica e il contesto di un brano di prova. Usa la chiave dell'ambiente o di `.env.local`.

Consulta i [risultati e i limiti delle verifiche](docs/verifica.md) e i [crediti dei componenti e dei suoni](Resources/Licenses/Attribution.txt).
