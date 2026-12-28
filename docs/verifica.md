# Verifiche di Orbita Blood

Il 27 dicembre 2026 ho confrontato Orbita Blood con 3D Composer Studio Desktop alla revisione `8b425db787aa887ce6b9143dab838d5f02becdc0`. Ho usato un Mac con Apple M5, 32 GB di memoria, macOS 27.2.1, Xcode 26.2 e Blood 0.0.22. I confronti con il sorgente desktop sono stati eseguiti in una copia temporanea. Le prove ordinarie usano i riferimenti conservati in questo progetto.

**Sono passati 135 test in Blood in modalità release.** Ho ripetuto l'intera verifica in una cartella nuova, senza cache del progetto, senza credenziali e con il compilatore già disponibile offline. Tra questi ci sono i controlli dell'editor con eventi AppKit, del motore audio, delle reti locali, della codifica video e delle richieste al compositore. I test sull'IA distinguono la disponibilità del servizio dal comportamento dell'app.

## IA nella versione attuale

Con [14 richieste musicali](../Benchmarks/requests.json) ho fatto preparare al desktop il corpo della chiamata a `/v1/messages`, fermando l'esecuzione prima dell'invio. Il [test Blood](../Blood/Lab/request_tests.blood) ricostruisce le sessioni e confronta i [digest dei corpi JSON](../Benchmarks/results/desktop-requests.sha256). Coincidono tutti i byte, compresi modello, istruzioni, catalogo, mix, parti, parole del musicista e punti di cache. Anche una quindicesima richiesta con 64 tracce, 32.768 note e una selezione di 33 note coincide. In questo caso il limite di spazio del messaggio entra in gioco e hanno priorità le parti su cui si sta lavorando.

Il [collaudo della rete](../Blood/Mac/transport_tests.blood) apre due connessioni di prova su `127.0.0.1` con credenziali fittizie. Il client dell'app invia una frase sintetica via WebSocket, riceve la trascrizione in più frammenti, invia la richiesta HTTP e applica il cambio di tempo. Un'altra prova verifica il rifiuto dei reindirizzamenti. Le risposte sono programmate localmente. Questo collaudo non misura l'autenticazione, la disponibilità o la qualità dei servizi esterni.

Il [ricevitore audio](../Blood/Mac/input_tests.blood) riceve blocchi Core Media sintetici. Durante una modifica in attesa, due comandi in modalità continua restano in coda. La richiesta successiva vede l'esito della precedente. [Annulla, ripristina e riapertura](../Blood/Studio/conductor_tests.blood) conservano il brano. Un [test sui controlli](../Blood/Studio/controller_tests.blood) verifica quando l'ascolto può riprendere dopo una registrazione.

### Confronto delle reti locali

Silero e SwiftF0 eseguono l'inferenza in [Blood](../Neural). Solo il [programma di confronto](../Blood/Lab/neural.blood) carica anche i modelli Core ML.

| Prova | Risultato sul Mac di prova |
| --- | --- |
| Silero su silenzio, rumore, frase sintetica e vocali | 585 blocchi di 512 campioni. Stessa decisione a entrambe le soglie, 0,55 e 0,32. Scarto massimo di probabilità 0,00000543 |
| SwiftF0 su vocali, parlato e canto sintetico | Stessa altezza più probabile su 1.333 fotogrammi su 1.333. Scarto massimo della confidenza 0,00000644 |
| Audio pronto per la trascrizione | Per la frase sintetica e per [Backlit](../Benchmarks/Fixtures/README.md), il PCM mono a 16 kHz coincide byte per byte con quello desktop in modalità singola e continua |

La prova PCM include l'anticipo e la coda di silenzio. Il file FLAC è fisso. Per la frase generata da `say` il confronto byte per byte si applica alla stessa versione della voce Samantha usata sul Mac di prova. Il test locale WebSocket usa sempre la voce disponibile sul sistema.

### Risposte archiviate

- Le [94 risposte di dieci modelli](../Benchmarks/results/desktop-replay.txt) producono gli stessi esiti nelle due app. Sono inclusi quattro errori e nove esiti musicali diversi dall'obiettivo. In questa serie, le 14 risposte di `anthropic/claude-sonnet-5.6` soddisfano i criteri. I [17 WAV prodotti](../Benchmarks/results/desktop-replay.sha256) sono identici byte per byte.
- Nella [serie di qualità separata](../Benchmarks/results/quality.json) **13 risposte su 14** soddisfano il criterio musicale. In `rhythm` la risposta archiviata chiede `tr909`, il criterio richiede `machine`. Tutti i 14 esiti coincidono con quelli registrati nel desktop, compreso questo caso.
- La [sessione After Hours](../Benchmarks/results/session-messages.json) riproduce 11 interventi su 11. Le cifre di costo e di latenza delle registrazioni sono storiche.

### Prova online di Orbita Blood con Vercel AI Gateway

Il 27 dicembre 2026 **tutti e tre i comandi sono riusciti sul gateway reale**. Ho eseguito una volta `.build/Lab/Audit ai-check` con la chiave configurata e conservato il [risultato del test](../Benchmarks/results/blood-gateway-2026-12-27.txt).

Il [collaudo in Blood](../Blood/Lab/gateway_check.blood) usa un eseguibile di prova firmato separatamente. Condivide con `dist/Orbita.app` le risorse, il [client di rete](../Blood/Mac/network.blood) e il [compositore](../Blood/Studio/conductor.blood). La partitura iniziale era vuota. Ho usato la voce Samantha di macOS per generare la frase. Nessun progetto personale o suono dal microfono è stato inviato.

| Comando | Risultato osservato |
| --- | --- |
| Due battute in 4/4 a 122 BPM, Dm7 e G7 | Una traccia di pianoforte con 16 note distribuite sulle due battute |
| Cambia il pianoforte in organo con rotary e phaser | Stessa traccia e stesse note, inclusi gli identificatori. Rotary al 65% e phaser al 22%. Riproduzione attiva al campione 38.400 |
| Frase sintetica in inglese per portare il tempo a 132 BPM | Trascrizione in streaming e modifica del solo tempo. Dopo annulla e ripristina, il progetto riaperto in memoria conteneva esattamente la partitura attesa a 132 BPM |

La prova ha richiesto tre chiamate di composizione a `anthropic/claude-sonnet-5.6` e una trascrizione via WebSocket con `google/gemini-transcribe-live-1`. Il resoconto del collaudo non riporta il costo addebitato. La prova del 24 dicembre era stata eseguita sulla precedente versione con componenti Swift.

## Libreria e progetti

- Le [86 esecuzioni MIDI](../Blood/Lab/catalog_tests.blood) in ordine di catalogo producono lo stesso digest del desktop. I file MIDI senza variazioni esecutive tornano nell'editor con gli stessi strumenti, accordi, metro e numero di note. La modifica del tempo conserva tutte le 24.838 note. La stessa prova su 64 tracce e 128 battute conserva le 131.072 note della sessione più grande e il relativo mix.
- I [test del formato](../Blood/Studio/project_tests.blood) salvano e riaprono gli 86 progetti. Controllano anche un documento desktop preesistente, curve espressive, testo Unicode, PCM e documenti incompleti.
- Per i 1.406 cambi verso strumenti a percussione sono stati confrontati tutti i 128 tasti MIDI. Con una tastiera virtuale privata [Core MIDI](../Blood/Mac/midi_input_tests.blood) ha consegnato alla porta dell'app note e pedale di sustain. Una prova separata copre la registrazione a cavallo del loop e il distacco del dispositivo.
- La [ricostruzione del banco](../Factory) dai 557 file originali in cache riproduce esattamente i 22 FLAC e l'indice `Bank.json`. Il motore conserva 112.866.594 campioni PCM a 16 bit, circa 215 MiB. Grand piano e House piano condividono la stessa registrazione.

## Audio e video esportati

Il [confronto dei sei brani](../Blood/Lab/compare_examples.blood) esclude soltanto gli UUID generati separatamente per note e registrazioni. Partitura, mix, curve e registrazioni incorporate coincidono. I 6 MIDI, i 6 mix WAV e i 28 WAV delle parti separate sono identici byte per byte. Il manifesto copre tutti i 51 file del pacchetto di esempi.

Ho fatto anche la prova inversa. Il lettore originale del desktop ha aperto i sei progetti e i sei MIDI prodotti da Orbita Blood. Ha recuperato le tre registrazioni incorporate, rigenerato tutti i MIDI con gli stessi byte e ricostruito ciascun mix dalla partitura. Il massimo scarto tra l'audio in virgola mobile ricostruito e i WAV a 24 bit è stato −144,49 dBFS.

I tre MP4 sono Full HD a 60 fotogrammi al secondo. Durate e formati coincidono e i flussi AAC sono identici. Il video H.264 può cambiare anche tra due esportazioni del desktop. Per questo la [verifica video](../Checks/movies.blood) decodifica ogni fotogramma e misura la somiglianza strutturale, o SSIM. Un valore di 1 indica immagini identiche. I valori qui sotto usano come riferimento gli esempi già esportati dal desktop.

| Video | Fotogrammi | SSIM media | SSIM minima |
| --- | ---: | ---: | ---: |
| Night Drive | 977 | 0,999994 | 0,999521 |
| After Hours | 473 | 1,000000 | 1,000000 |
| Backlit | 930 | 0,995606 | 0,983861 |

Il controllo richiede una media di almeno 0,985 e un valore di almeno 0,90 per ogni fotogramma. In una seconda prova ho esportato i tre video anche dal sorgente desktop aggiornato. Le medie rispetto a Orbita Blood sono state 0,990673, 0,995410 e 0,985407. Il controllo esamina anche l'ultimo fotogramma codificato di *Backlit*, che copre solo gli ultimi 26 campioni audio.

Le misure dei [142 strumenti](../Benchmarks/results/balance.tsv), degli [86 mix](../Benchmarks/results/library.tsv) e delle [86 esportazioni normalizzate](../Benchmarks/results/deliveries.tsv) coincidono alla precisione delle tabelle desktop. Con obiettivo −14 LUFS, le esportazioni vanno da −14,031 a −14,000 LUFS. Il picco vero massimo misurato è −1,050 dBTP. In sei prove di ricomposizione delle parti separate, incluso *Shared FX*, il residuo massimo rispetto al mix è stato −151,85 dBFS.

## Tempo reale e scena

Ho misurato il [motore in tempo reale](../Blood/Lab/realtime.blood) durante la riproduzione su Core Audio a 48 kHz. Un blocco di 512 campioni dura 10,67 ms. Il programma misura il segnale prima di azzerare l'uscita verso gli altoparlanti.

| Esecuzione | Tracce | Blocchi | Mediana | 99º percentile | Tempo massimo | Blocchi oltre 10,67 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Prima | 8 | 1.549 | 1,558 ms | 2,063 ms | 2,173 ms | 0 |
| Prima | 64 | 1.549 | 2,185 ms | 5,005 ms | 5,656 ms | 0 |
| Dopo la ricompilazione | 8 | 1.549 | 1,563 ms | 2,051 ms | 2,137 ms | 0 |
| Dopo la ricompilazione | 64 | 1.549 | 3,940 ms | 5,153 ms | 5,594 ms | 0 |

In ciascuna prova le 1.548 coppie di blocchi consecutivi hanno tempi di campionamento contigui. Queste misure descrivono il tempo di calcolo. La latenza tra un ingresso fisico e l'ascolto dipende anche dai dispositivi.

Ho confrontato [geometria e interazione](../Blood/Lab/geometry.blood) con i [riferimenti desktop](../Benchmarks/results/desktop-geometry.sha256) in *Night Drive*, *After Hours* e un progetto a 64 tracce. In 7.200 fotogrammi coincidono tutti i dati delle istanze e della luce inviati alla GPU. Per 193.344 posizioni del puntatore coincidono traccia, nota e battuta selezionate, inclusi i clic che non colpiscono alcun oggetto.

Tutti e 36 i [fotogrammi Metal](../Benchmarks/results/desktop-stage.sha256) a 1.440 × 740 corrispondono al riferimento RGB. Su questa GPU, anche con il desktop originale, alcuni pixel sui bordi possono variare tra disegni successivi. La [prova](../Blood/Lab/stage.blood) richiede una corrispondenza esatta in al massimo tre tentativi a parità di dati. Salva le varianti e fallisce anche se una di queste differisce per più dello 0,1% dei valori dei canali.

In due brevi esecuzioni con il display a 120 Hz la scena ha inviato in media 119,7 e 119,8 fotogrammi al secondo, il piano roll 117,9 e 115,0 e il mixer a 64 tracce 118,6 e 116,8. Il [monitor](../Blood/Lab/frame_monitor.blood) ha misurato anche gli intervalli effettivi tra le presentazioni a schermo. Il 95º percentile è stato 8,33 ms in tutte e tre le viste. I tempi dipendono dal carico del Mac e dallo schermo.

## App in esecuzione

Le [prove AppKit](../Blood/Mac/interaction_tests.blood) inviano eventi di tastiera e mouse alle finestre dello studio. Coprono fra l'altro la composizione da tastiera con risposte locali, il piano roll, le curve, gli accordi, lo scorrimento dei pannelli, i fader e i controlli dell'esportazione. Una [prova di accessibilità](../Blood/Mac/accessibility_tests.blood) legge e aziona i controlli mediante le interfacce di macOS. Le immagini del [palco](Stage.png) e del [piano roll](Piano.png) provengono dalle finestre dell'app durante la riproduzione.

Per il [collaudo dell'eseguibile firmato](../Checks/launch.blood) ho avviato una copia identica in una cartella utente temporanea. Orbita ha conservato il documento di recupero volutamente incompleto con il prefisso `Unopened` e ha risposto alla richiesta di uscita. Una prova separata con chiavi fittizie verifica la precedenza della variabile d'ambiente e che il progetto aperto non possa scegliere la chiave tramite la propria cartella.

Restano da provare un microfono e una tastiera MIDI fisici. La firma è ad hoc per l'uso locale. Non ho eseguito la distribuzione con Developer ID o la notarizzazione.

## Ripetere le prove

Dalla radice del progetto, con una sessione grafica macOS e un'uscita audio disponibile, esegui i comandi che ti interessano.

| Comando | Cosa controlla |
| --- | --- |
| `make lint` | Tipi, analisi statica di Blood e ShellCheck |
| `make engine` | 20 prove di sintesi, PCM e voce, senza finestre |
| `make verify` | Suite release, firma, finestre, IA offline, sessioni archiviate, voce, scena e modifica |
| `make launch-check` | Avvio e uscita dell'eseguibile firmato in una cartella isolata |
| `make verify-audio` | Strumenti, livelli, stem e riproduzione in tempo reale |
| `make compare-models` | Confronto con le due reti Core ML di riferimento |
| `make bank-check` | Confronto del banco con i [sorgenti in cache](strumenti.md). Richiede libsndfile |
| `make showcase` | Rigenerazione degli esempi e verifica di tutti i file del manifesto |
| `make compare compare-video` | Confronto con gli esempi desktop. Per i video servono FFmpeg e ffprobe |

Per scegliere un'altra cartella di esempi desktop usa `make compare compare-video REFERENCE="/percorso/Examples"`. Le prove della tabella non richiedono credenziali IA. `make lint` è terminato senza errori o avvisi di livello `warning`. Il compilatore ha emesso 62 suggerimenti `large_copy_struct` sulle strutture copiabili di grandi dimensioni, tra cui i buffer a dimensione fissa utilizzati nell'interfaccia audio.

**Solo per il collaudo a pagamento**, `make ai-check` esegue i tre comandi sul gateway con la chiave configurata. È separato dalle prove offline.
