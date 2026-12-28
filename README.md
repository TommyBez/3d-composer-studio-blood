# Orbita Blood

Orbita is a 3D music studio for Mac written in [Blood](https://blood-lang.org/). Press **Space** to watch the notes in *Night Drive* move in time with the music. Click an object to select a part, press **S** to hear it solo, or double-click to open the piano roll. You can edit notes, switch instruments and adjust effects while the song plays.

![Night Drive on the Orbita Blood stage](docs/Stage.png)

Open [Orbita.app](dist/Orbita.app) in `dist` if you have a local build. From a fresh checkout, [build the app](#build-from-source) first.

Orbita requires an Apple Silicon Mac running macOS 15 or later. The ad hoc signed app includes the Blood runtime, samples and local models. It opens *Night Drive* on first launch and restores your last session on subsequent launches.

## Compose with AI

Press **⌘N** to start with an empty score, then **⌘K** to type. Try these requests one at a time.

> Create two bars in 4/4 at 122 BPM, first Dm7 and then G7. Use only a grand piano, with a chord on beats one and three of each bar.

> Change this piano to an organ with a rotary speaker and a subtle phaser. Keep all notes exactly as written.

Press **V** and say “Set the tempo to one hundred and thirty-two beats per minute.” Each change becomes a single step in the project history. Press **⌘Z** to undo or **⇧⌘Z** to redo. If you speak while Orbita is working on a request, it queues the next command. Press **Esc** to cancel.

The interface is in English. You can compose in English or Italian, choose from 142 instruments or start with one of 86 examples under *Examples & Starting Points*. Edit generated notes just as you would notes you entered by hand.

**Privacy and cost.** Composition and command transcription use Vercel AI Gateway and consume credit. The composer receives your text and musical context, including names, notes, selection and mix. *Voice Command* and *Hands-Free Commands* send detected phrases, including background sounds, to the transcription service. Turn off continuous listening before private conversations. Recording, singing analysis, editing, MIDI, playback and export run on your Mac. Audio embedded in a project stays local.

**Setup.** Orbita looks for `AI_GATEWAY_API_KEY` in the environment, then in the project root’s `.env.local` when running from `dist`, then in Keychain. If you move the app, open *Orbita → Settings* and save the key in Keychain. The key stays outside the bundle. Orbita Blood keeps its Keychain entry and recovery data separate from the original desktop app. It saves the last session in `~/Library/Application Support/Orbita Blood/Last Session.orbita`. Press **⌘S** to keep a separate copy.

## Play, record and export

| Action | Shortcut |
| --- | --- |
| Play or pause, stop and rewind | Space, ⇧Space |
| Show tracks, editor or part controls | T, E, I |
| Open arrangement, piano roll or mixer | 1, 2, 3 |
| Solo or mute a part | S, M |
| Add an instrument, edit chords and song length | ⌘T, ⌘J |
| Open a project, browse examples, import audio | ⌘O, ⇧⌘O, ⌘I |
| Type, dictate, toggle continuous voice commands | ⌘K, V, ⇧V |
| Record audio, singing or MIDI | R |
| Hide controls, open projection | F, ⇧⌘P |
| Save, export, open the guide | ⌘S, ⌘E, ⌘/ |

![Piano roll and instrument controls](docs/Piano.png)

If *Hands-Free Commands* was on before you started recording, press **R** to end the take and resume listening. Listening also resumes when recording ends automatically. To leave it off, choose *Finish*, pause or move the playhead during recording.

Wear headphones when singing. Press **R**, choose *Sing a melody*, *Sing a rhythm* or *Sing a bass line*, and wait for the count-in. Correct the notes in the piano roll. To keep the recording too, choose *Record → Add last take as audio* before recording again or switching projects. *Record vocals* saves the original audio with its effect settings. For existing files, use *File → Import Audio* or *File → Extract MIDI from Audio*. An isolated voice singing one note at a time works best.

Save as `.orbita` to keep notes, sounds, effects, recordings and curves. Export a WAV mix, stems, MIDI or MP4 to share your work. To recreate the mix in another DAW, align all stems at the same starting point, include *Shared FX* and leave every fader at unity gain.

Run `make showcase` to generate [six editable songs](dist/Examples/Examples.md) with WAV and MIDI files, three videos and three sets of stems. Open [Backlit](dist/Examples/Backlit.orbita) with **⌘O** to hear the [recorded vocal](Benchmarks/Fixtures/README.md) in bar one and its three-part harmony in bar five. You can also [watch the video](dist/Examples/Backlit.mp4). [After Hours](dist/Examples/After%20Hours.orbita) reconstructs an arrangement from responses to eleven spoken commands and synthetic singing samples.

## Build from source

Install Xcode and its command line tools. On first use, [Scripts/blood](Scripts/blood) downloads Blood 0.0.22 for Apple Silicon, verifies its SHA-256 digest and installs it under `.build`. Alternatively, set `BLOOD` to the absolute path of a compiler of the same version. Once the compiler is available, you can build offline without an AI key.

```sh
make app
open dist/Orbita.app
```

[main.blood](Blood/Mac/main.blood) starts the app. [Blood](Blood) calls macOS APIs for windows, devices, networking and media formats. [Audio](Audio), [PCM](PCM), [Vocal](Vocal) and [Neural](Neural) handle synthesis, sample decoding, vocal processing and local inference. The build generates the GPU program from [Lighting](Lighting). See the [architecture guide](docs/architecture.md) for a tour of the code.

| Command | What it does |
| --- | --- |
| `make engine` | Tests synthesis, decoding and vocals without windows or devices |
| `make test` | Runs the Blood release suite with AppKit, Metal, muted audio and local networking |
| `make verify` | Checks the release suite, signed bundle, windows, scene, offline composer and exports |
| `make launch-check` | Opens an identical app copy in an isolated session, verifies recovery and quits |
| `make verify-audio` | Checks instruments, mixes and exports against reference measurements and tests real-time playback |
| `make compare-models` | Runs the Blood and Core ML implementations of Silero and SwiftF0 on the same Mac |
| `make showcase` | Builds six songs in `dist/Examples`, verifies the manifest and keeps the previous version in `dist` |
| `make lint` | Checks the workspace and compiler launcher. Requires ShellCheck |

Graphics and audio tests need a macOS desktop session with Metal and an audio output. None of the commands in the table contacts the AI service.

**Paid online test only.** `make ai-check` sends two typed requests, one synthetic spoken phrase and the context of a test song to the gateway. It uses the key from the environment or `.env.local`.

See [verification results and limitations](docs/verification.md) and [component and sample credits](Resources/Licenses/Attribution.txt).
