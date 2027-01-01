# jalwa

**AI-native media player for AGNOS** — written in [Cyrius](https://github.com/MacCracken/cyrius).

jalwa (Persian: *manifestation / display*) is a media library + player: index, search,
smart playlists, real audio playback with a DSP chain (EQ + loudness normalization), a
terminal UI, a desktop GUI (Wayland on Linux, the aethersafha desktop on AGNOS), AI
recommendations, and an MCP server. It decodes with **shravan**, drives **dhvani** for audio
DSP and plays through **mishran** or **vani**.

> **Status:** the port shipped as 1.0.0, and parts of the Rust version are still missing.
> `jalwa import` and `jalwa devices` do not do their work yet, **video** is blocked on
> dependencies that are still Rust, and there is no D-Bus media control (see
> [the roadmap](docs/development/roadmap.md)). The live state is in
> [`state.md`](docs/development/state.md).

## Formats

| Plays | Not yet |
|---|---|
| WAV, FLAC, MP3, Opus (Ogg), AAC (ADTS), M4A / MP4 with AAC-LC or ALAC | Vorbis, HE-AAC, video |

A file with more than two channels, such as 5.1, plays in stereo, unless jalwa has the sound card
to itself and the card takes all of them.

Album art comes from FLAC and MP3 files: PNG and JPEG covers (progressive and CMYK too), BMP
and GIF.

## The port

jalwa is a **Rust → Cyrius port**. The original 5-crate Rust workspace is frozen at
[`rust-old/`](rust-old/) as a read-only **parity oracle** — the port's bar is "matches
what Rust did". See [`docs/development/port-audit.md`](docs/development/port-audit.md) for
the plan and the per-module ledger.

## Architecture

Pure-Cyrius modules under `src/` (no crates; the entry file / `cyrius.cyml` imposes order):

```
src/core       — library, playlists, play queue, playback state, search;
                 scanner (real audio probe + tags via shravan), DB (patra),
                 watcher (inotify), hardware (yukti; does not look for devices yet)
src/playback   — real decode → output pipeline (shravan decode → dhvani EQ/normalize
                 → the mishran mixer when it runs, else vani ALSA/agnos out), threaded
                 engine, transport (play/pause/seek/vol)
src/ai         — recommendations, daimon, fingerprint scaffold
src/ui         — terminal UI (interactive run loop over darshana)
src/gui        — desktop GUI: draw-command IR → CPU rasterizer (kashi VGA 8x16 font,
                 XRGB8888 buffer) → control layer → present loop in a window of cylander's
src/mcp*       — MCP stdio JSON-RPC 2.0 server (8 tools)
```

Key deps (resolved via `cyrius.cyml`): **dhvani** (audio DSP), **shravan** (codecs),
**mishran** (audio mixer), **vani** (audio out), **patra** (DB), **darshana** (TUI),
**kashi** (font), **chitra** (cover art), **cylander** (the window, on Wayland and on AGNOS's desktop), **rupa**
(theme colours), plus **yukti**, **abaco**, **sankoch**.

## Build

```sh
cyrius lib sync                          # vendor stdlib modules from the pin
cyrius deps                              # resolve repo deps (dhvani/shravan/…) into lib/
cyrius build src/main.cyr build/jalwa    # compile the binary
cyrius test                              # run all tests/*.tcyr (what CI runs)
cyrius build --agnos src/main.cyr build/jalwa-agnos   # the same program for AGNOS
```

On AGNOS the window needs kernel 1.57.18 or later. A track that is started from the window or
the terminal UI holds the screen there until it is over, because threads run one after another
until cyrius 6.8.1.

## Usage

```sh
jalwa scan ~/Music              # index a directory (real probe + tags)
jalwa play ~/Music/song.flac    # decode → audio out (EQ and normalizer: tui and gui)
jalwa info song.flac            # probe: format, duration, codec, tags
jalwa search "coltrane blue"    # search the library
jalwa stats                     # library statistics
jalwa library                   # list the library
jalwa export <playlist> out.m3u # export a playlist
jalwa import in.m3u             # not working yet: counts the tracks and stores nothing
jalwa devices                   # not working yet: always answers that there are none
jalwa tui                       # interactive terminal UI
jalwa gui                       # desktop GUI (needs a compositor)
jalwa mcp                       # run as an MCP server (stdio JSON-RPC)
```

## MCP server

`jalwa mcp` is a working stdio JSON-RPC 2.0 server (protocol `2024-11-05`), hand-rolled in
pure Cyrius. Tools: `jalwa_play`, `jalwa_pause`, `jalwa_status`, `jalwa_search`, `jalwa_library`,
`jalwa_queue`, `jalwa_playlist`, `jalwa_recommend`. See [`docs/mcp-tools.md`](docs/mcp-tools.md).

## Documentation

- [`docs/development/state.md`](docs/development/state.md) — live status
- [`docs/development/roadmap.md`](docs/development/roadmap.md) — wave sequencing + backlog (video = P1)
- [`docs/development/port-audit.md`](docs/development/port-audit.md) — the port plan + module ledger
- [`docs/adr/`](docs/adr/) — architecture decision records

## License

AGPL-3.0-only: version 3 of the License only. The text is in [LICENSE](LICENSE).

The jalwa program holds shabdakosh's English word list (through dhvani), which comes from the
[CMU Pronouncing Dictionary](https://github.com/cmusphinx/cmudict), Copyright (C) 1993-2015
Carnegie Mellon University. Its licence asks a program's documentation to carry the notice: it is in
[LICENSE-CMUDICT](LICENSE-CMUDICT), and has to stay with every copy of the program.

It also holds the audio codecs of shravan, which are ported in part from libopus, libFLAC, FFmpeg and others. Their
notices are in [LICENSE-THIRD-PARTY](LICENSE-THIRD-PARTY). The file is shravan's: where it says `LICENSE`, it means
shravan's own and not jalwa's.

shravan and the other libraries in `lib/` are GPL-3.0-only, and that license's text is in [COPYING](COPYING). Section 13 of
both licenses allows them in a program under the AGPL. `LICENSE`, `LICENSE-CMUDICT`, `LICENSE-THIRD-PARTY` and `COPYING` have
to stay with every copy of the program.
