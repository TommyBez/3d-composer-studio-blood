# Dentro Orbita Blood

La versione di riferimento è 3D Composer Studio Desktop alla revisione `8b425db787aa887ce6b9143dab838d5f02becdc0`. Orbita Blood legge e scrive lo stesso formato di progetto. Ha un identificatore distinto, `studio.orbita.blood`, e custodisce a parte il recupero automatico e la chiave del compositore.

## Dall'avvio al primo suono

[main.blood](../Blood/Mac/main.blood) apre le risorse del pacchetto e avvia lo [studio](../Blood/Mac/application.blood). Il programma è un eseguibile nativo per Apple Silicon. Il codice applicativo, le prove e i programmi di preparazione delle risorse sono in [Blood](https://blood-lang.org/). I componenti comunicano nello stesso processo.

1. Il [controller](../Blood/Studio/controller.blood) carica il catalogo e recupera l'ultima sessione. Se il file di recupero è illeggibile ne conserva una copia con il prefisso `Unopened`.
2. Il [caricatore](../Blood/Studio/bank.blood) distribuisce i 22 FLAC tra più code di lavoro. Il [decoder](../Audio/flac.blood) verifica ciascun flusso. Il [banco](../Audio/library.blood) conserva i 112.866.594 campioni come PCM a 16 bit, per un totale di circa 215 MiB di dati sonori.
3. Il [lettore](../Blood/Studio/player.blood) pubblica le parti pronte e avvia anche un eventuale comando di riproduzione dato durante il caricamento. Il [nodo audio](../Blood/Mac/output.blood) fornisce blocchi a 48 kHz al dispositivo. Usa memoria già predisposta e non aspetta file, rete o analisi delle registrazioni.
4. Ad ogni aggiornamento, lo studio applica gli eventi in arrivo e sincronizza finestre e partitura. Ogni finestra segue il proprio schermo. La proiezione ha una coda grafica indipendente.

Il [workspace](../workspace.blood) separa l'app dagli strumenti di sviluppo. [Lab](../Lab/main.blood) esercita il codice reale con dati di prova. [Checks](../Checks/main.blood) prepara le risorse, firma l'app e la verifica. [Factory](../Factory/main.blood) ricostruisce il banco dai campioni originali.

## Una richiesta al compositore

Con **⌘K** scrivi il cambiamento desiderato. Il [compositore](../Blood/composer.blood) prepara il contesto musicale. Le [istruzioni](../Resources/Composer.txt) e il catalogo permettono al modello di scegliere strumenti e scrivere nuove parti anche da una sessione vuota. Gli esempi di stile sono facoltativi.

Con **V** o **⇧V** il percorso inizia dal [microfono](../Blood/Mac/input.blood). [Silero](../Neural/silero.blood) rileva la voce sul Mac. Il [rilevatore](../Blood/Studio/speech.blood) mantiene un breve tratto prima dell'attacco per preservare le consonanti iniziali. La [coda dei comandi](../Blood/Studio/dialogue.blood) invia le frasi al trascrittore `google/gemini-transcribe-live-1` via WebSocket. Il testo trascritto segue lo stesso percorso di quello digitato.

Il [client](../Blood/Mac/network.blood) parla con Vercel AI Gateway usando una sessione effimera e rifiuta i reindirizzamenti. [keychain.blood](../Blood/Mac/keychain.blood) cerca `AI_GATEWAY_API_KEY` nell'ambiente, nel file `.env.local` accanto alla cartella `dist` e infine nel Portachiavi. Il percorso del progetto aperto non influenza la ricerca.

Il modello di composizione è `anthropic/claude-sonnet-5.6`. Riceve il testo e lo stato musicale inclusi nomi, note, selezione e mix. L'audio delle registrazioni incorporate resta sul Mac. I comandi vocali includono invece il suono della frase e gli eventuali rumori sovrapposti. Composizione e trascrizione sul gateway consumano credito.

[editing.blood](../Blood/editing.blood) applica le istruzioni strutturate a una copia. [merge.blood](../Blood/Studio/merge.blood) controlla le modifiche intervenute durante l'attesa. Il [coordinatore](../Blood/Studio/conductor.blood) scarta le risposte cancellate o superate e registra l'intervento accettato come un unico passo nella [cronologia](../Blood/Studio/book.blood).

## Registrazioni, strumenti ed effetti

**R** registra sul Mac. Il [conteggio](../Blood/Studio/recording.blood) compensa la latenza del dispositivo. Per mantenere la voce originale dopo aver ricavato le note, scegli *Record → Add last take as audio* prima di registrare di nuovo o aprire un altro progetto.

- [PCM](../PCM/containers.blood) legge WAV, AIFF, AIFC e FLAC mono o stereo. [audio_file.blood](../Blood/Mac/audio_file.blood) conserva il supporto di macOS per altri codec, configurazioni multicanale e file sopra i 256 MiB. Usa il convertitore di sistema per frequenze diverse da 48 kHz e l'unità di variazione della durata per adeguare il tempo di una registrazione.
- [SwiftF0](../Neural/swift_f0.blood) stima l'altezza del canto. Il nome identifica il modello. Entrambe le reti locali eseguono convoluzioni, analisi spettrale e inferenza in Blood sulla CPU. [singing.blood](../Blood/singing.blood) ricava le note e le curve espressive. [Vocal](../Vocal) implementa in Blood l'analisi e la risintesi WORLD, comprese le trasformate di Fourier, l'accordatura e l'armonizzazione.
- [Audio](../Audio) contiene gli oscillatori, i modelli fisici, la lettura dei campioni, il mixer e gli effetti. Il [rendering offline](../Blood/Studio/render.blood) e la [riproduzione](../Audio/device.blood) condividono il motore. I 142 timbri comprendono sintesi e campionamento. Il banco ha 557 regioni.
- [levels.blood](../Blood/Studio/levels.blood) misura il picco vero con interpolazione 4×. [loudness.blood](../Blood/loudness.blood) calcola il livello e il guadagno. Quando si sceglie un obiettivo, il tetto è −1 dBTP per l'audio e −2 dBTP prima della codifica video. Con dinamiche estreme il risultato può restare sotto il livello desiderato.

## Editor e scena

[Views](../Blood/Views) contiene le viste, le aree interattive e la gestione dei gesti. [Mac](../Blood/Mac) collega il codice Blood alle finestre AppKit, ai controlli di testo, ai menu, al trascinamento dei file, all'accessibilità, a Core Audio e a Core MIDI. I livelli del mixer aggiornano la parte illuminata dei misuratori senza ridisegnare tutte le manopole. La barra di riproduzione usa un livello separato.

[stage.blood](../Blood/stage.blood) e [scene.blood](../Blood/Stage/scene.blood) trasformano la partitura in una scena di massimo 3.400 istanze. La selezione usa la stessa prospettiva del disegno. [live.blood](../Blood/Stage/live.blood) limita a due i fotogrammi in elaborazione per mantenere reattivi i controlli quando la GPU è occupata. Un aggiornamento successivo riparte dalla posizione audio attuale.

[Lighting](../Lighting) raccoglie i calcoli di luce, forme, sfondo e composizione finale. Il compilatore Blood controlla questi sorgenti. Un [generatore in Blood](../Checks/shader.blood) traduce il sottoinsieme utilizzato in Metal Shading Language e aggiunge le dichiarazioni richieste dalla GPU. Il pacchetto contiene il file generato `Stage.metal`. Per modificare la resa intervieni sui file `.blood`. L'app usa Metal e il filtro gaussiano di Metal Performance Shaders. La [scena live](../Blood/Stage/frame.blood) e il [video](../Blood/Stage/movie.blood) condividono il disegno.

## Progetti ed esportazioni

| Formato | Contenuto |
| --- | --- |
| [Progetto .orbita](../Blood/Studio/project_read.blood) | Partitura, impostazioni, curve e registrazioni incorporate. Compatibile con la versione 1 desktop |
| [WAV del mix](../Blood/Studio/wav.blood) | Stereo a 24 bit e 48 kHz. *Keep mix* mantiene i livelli impostati |
| [WAV delle tracce](../Audio/stems.blood) | Stereo a 32 bit in virgola mobile. Allinea tutti i file dall'inizio e includi *Shared FX* |
| [MIDI](../Blood/midi_write.blood) | Tracce nominate, accordi e griglia a 960 tick per quarto. *MIDI with feel* include le variazioni esecutive |
| [MP4](../Blood/Stage/encoder.blood) | H.264 Rec.709 con audio AAC stereo a 48 kHz. 720p, 1080p o 4K a 24, 30 o 60 fps |

Ogni sessione arriva a 64 tracce, 128 battute e 131.072 note complessive con un massimo di 32.768 per parte. Il tempo è costante tra 30 e 260 BPM. L'[importazione MIDI](../Blood/midi_read.blood) legge file 0 e 1 a divisione metrica e prende il primo tempo e il primo metro. In MIDI 1.0 pitch bend ed espressione agiscono su tutto il canale. Per conservare le curve delle singole note salva anche il progetto. Una singola importazione audio dura da 50 ms a 10 minuti. La consegna audio copre al massimo 30 minuti.

## Ricostruire le risorse

La build ordinaria usa i file inclusi. [weights.blood](../Checks/weights.blood) verifica i digest delle due reti e ne estrae i pesi FP32. Solo il confronto facoltativo con Core ML richiede la compilazione dei modelli Apple.

- `make icon` ridisegna l'icona e scrive [Orbita.icns](../Bundle/Orbita.icns) usando [icon.blood](../Blood/Lab/icon.blood) e [icns.blood](../Blood/Lab/icns.blood).
- `make bank-check` richiede i [557 file originali](../Factory/samples.json) nella cache e verifica il banco senza scaricare o sostituire i suoni inclusi. Imposta `ORBITA_SAMPLE_CACHE` sul percorso della cache se necessario.
- `make bank` scarica dalle revisioni fissate i file mancanti e riscrive il banco. [Factory](../Factory) verifica ogni file prima di calcolare tagli, accordatura, conversione di frequenza e punti di loop. Per i sorgenti Ogg Vorbis e Opus e la scrittura FLAC serve libsndfile. Se la libreria si trova fuori dal percorso Homebrew standard imposta `SNDFILE_DYLIB` sul suo percorso assoluto. L'app non carica questa libreria.

Per le origini dei suoni, dei modelli e del codice di terze parti consulta i [crediti](../Resources/Licenses/Attribution.txt). Le due dipendenze incluse nel workspace sono i componenti Blood per i [blocchi Objective-C](../Vendor/objc) e per la [decodifica FLAC](../Vendor/flac).
