# Inside Orbita Blood

Orbita Blood reads and writes the same project format as 3D Composer Studio Desktop at revision `8b425db787aa887ce6b9143dab838d5f02becdc0`. Its bundle ID is `studio.orbita.blood`. It stores session recovery data and the composer key separately.

## From launch to playback

[main.blood](../Blood/Mac/main.blood) opens the bundle resources and starts the [studio](../Blood/Mac/application.blood). The native Apple Silicon executable runs all components in one process. The application, tests and resource preparation tools use [Blood](https://blood-lang.org/).

1. The [controller](../Blood/Studio/controller.blood) loads the catalog and restores the last session. It preserves unreadable recovery files with the prefix `Unopened`.
2. The [loader](../Blood/Studio/bank.blood) distributes 22 FLAC files across worker queues. The [decoder](../Audio/flac.blood) checks each stream. The [bank](../Audio/library.blood) holds 112,866,594 samples as 16-bit PCM, about 215 MiB of audio.
3. The [player](../Blood/Studio/player.blood) publishes parts as they become ready and honors play requests made during loading. The [audio node](../Blood/Mac/output.blood) feeds the device 48 kHz blocks using preallocated memory. It never waits for files, networking or recording analysis.
4. On each update, the studio processes incoming events and synchronizes the windows with the score. Each window follows its own display. Projection has an independent rendering queue.

The [workspace](../workspace.blood) separates the app from development tools. [Lab](../Lab/main.blood) runs production code on test data. [Checks](../Checks/main.blood) prepares resources, signs the app and verifies the bundle. [Factory](../Factory/main.blood) rebuilds the bank from the original samples.

## How a composer request works

Press **⌘K** and describe a change. The [composer](../Blood/composer.blood) assembles the musical context. The [instructions](../Resources/Composer.txt) and catalog let the model choose instruments and write new parts, even from an empty session. Style examples are optional.

For **V** or **⇧V**, input starts at the [microphone](../Blood/Mac/input.blood). [Silero](../Neural/silero.blood) detects speech on the Mac. The [detector](../Blood/Studio/speech.blood) keeps a short lead-in to preserve initial consonants. The [command queue](../Blood/Studio/dialogue.blood) sends phrases to `google/gemini-transcribe-live-1` over WebSocket. Transcribed text then follows the same path as typed input.

The [client](../Blood/Mac/network.blood) connects to Vercel AI Gateway using an ephemeral session and rejects redirects. [keychain.blood](../Blood/Mac/keychain.blood) looks for `AI_GATEWAY_API_KEY` in the environment, in `.env.local` next to the `dist` folder, then in Keychain. The open project’s location cannot influence this search.

The composition model, `anthropic/claude-sonnet-5.6`, receives text and musical state, including names, notes, selection and mix. Embedded recordings stay on the Mac. Spoken commands include audio of the phrase and any overlapping sounds. Both gateway services consume credit.

[editing.blood](../Blood/editing.blood) applies structured instructions to a copy. [merge.blood](../Blood/Studio/merge.blood) checks for edits made while waiting. The [coordinator](../Blood/Studio/conductor.blood) discards canceled or superseded responses and records each accepted edit as one step in the [project history](../Blood/Studio/book.blood).

## Recording, instruments and effects

Press **R** to record locally. The [count-in](../Blood/Studio/recording.blood) compensates for device latency. To keep the original vocal after extracting notes, choose *Record → Add last take as audio* before recording again or opening another project.

- [PCM](../PCM/containers.blood) reads mono and stereo WAV, AIFF, AIFC and FLAC. [audio_file.blood](../Blood/Mac/audio_file.blood) uses macOS for other codecs, multichannel audio and files over 256 MiB. It uses the system converter for rates other than 48 kHz and the time-stretch unit to adjust a recording’s tempo.
- [SwiftF0](../Neural/swift_f0.blood) estimates vocal pitch. SwiftF0 is the model name. Both local networks run convolution, spectral analysis and inference in Blood on the CPU. [singing.blood](../Blood/singing.blood) extracts notes and expression curves. [Vocal](../Vocal) implements WORLD analysis and resynthesis in Blood, including Fourier transforms, tuning and harmonization.
- [Audio](../Audio) contains oscillators, physical models, sample playback, mixing and effects. [Offline rendering](../Blood/Studio/render.blood) and [playback](../Audio/device.blood) share the same engine. The 142 sounds include synthesized and sampled instruments. The bank contains 557 regions.
- [levels.blood](../Blood/Studio/levels.blood) measures true peak with 4× interpolation. [loudness.blood](../Blood/loudness.blood) computes loudness and gain. With a target selected, the ceiling is −1 dBTP for audio and −2 dBTP before video encoding. Extreme dynamics can leave the result below target.

## Editors and scene

[Views](../Blood/Views) handles drawing, hit areas and gestures. [Mac](../Blood/Mac) connects Blood to AppKit windows, text controls, menus, file drops, accessibility, Core Audio and Core MIDI. Mixer meters update their illuminated segments without redrawing every knob. The playhead has a separate layer.

[stage.blood](../Blood/stage.blood) and [scene.blood](../Blood/Stage/scene.blood) turn the score into a scene of up to 3,400 instances. Picking uses the same perspective as rendering. [live.blood](../Blood/Stage/live.blood) limits the GPU to two frames in flight to keep controls responsive. Each update uses the current audio position.

[Lighting](../Lighting) defines lighting, shapes, background and final compositing. The Blood compiler checks these sources. A [Blood generator](../Checks/shader.blood) translates the subset in use into Metal Shading Language and adds GPU declarations. The bundle contains the generated `Stage.metal`. Edit the `.blood` sources to change the visuals. The app uses Metal and the Metal Performance Shaders Gaussian filter. The [live scene](../Blood/Stage/frame.blood) and [video export](../Blood/Stage/movie.blood) share the renderer.

## Projects and exports

| Format | Contents |
| --- | --- |
| [.orbita project](../Blood/Studio/project_read.blood) | Score, settings, curves and embedded recordings. Compatible with desktop version 1 |
| [WAV mix](../Blood/Studio/wav.blood) | 24-bit stereo at 48 kHz. *Keep mix* preserves current levels |
| [WAV stems](../Audio/stems.blood) | 32-bit floating-point stereo. Align all files from the start and include *Shared FX* |
| [MIDI](../Blood/midi_write.blood) | Named tracks, chords and 960 ticks per quarter note. *MIDI with feel* includes performance variations |
| [MP4](../Blood/Stage/encoder.blood) | H.264 Rec.709 with 48 kHz stereo AAC. 720p, 1080p or 4K at 24, 30 or 60 fps |

A session supports 64 tracks, 128 bars and 131,072 notes in total, with up to 32,768 per part. Tempo stays constant between 30 and 260 BPM. [MIDI import](../Blood/midi_read.blood) reads type 0 and 1 files with metrical time division and uses the first tempo and meter. MIDI 1.0 pitch bend and expression apply to the entire channel. Save the project to preserve per-note curves. Individual audio imports can last from 50 ms to 10 minutes. Audio exports can run up to 30 minutes.

## Rebuild resources

The standard build uses bundled files. [weights.blood](../Checks/weights.blood) verifies both network digests and extracts FP32 weights. Only the optional Core ML comparison requires compiling the Apple models.

- `make icon` redraws [Orbita.icns](../Bundle/Orbita.icns) using [icon.blood](../Blood/Lab/icon.blood) and [icns.blood](../Blood/Lab/icns.blood).
- `make bank-check` requires all [557 original files](../Factory/samples.json) in the cache. It verifies the bank without downloading or replacing bundled sounds. Set `ORBITA_SAMPLE_CACHE` to the cache path if needed.
- `make bank` downloads missing files from pinned revisions and rewrites the bank. [Factory](../Factory) verifies each file before trimming, tuning, resampling and calculating loop points. Reading Ogg Vorbis and Opus and writing FLAC require libsndfile. If it is outside the standard Homebrew location, set `SNDFILE_DYLIB` to its absolute path. The app does not load this library.

See the [credits](../Resources/Licenses/Attribution.txt) for the sources of sounds, models and third-party code. The workspace vendors Blood components for [Objective-C blocks](../Vendor/objc) and [FLAC decoding](../Vendor/flac).
