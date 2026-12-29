# Jalwa Architecture

jalwa is a Cyrius port of a Rust media player. The full Rust
workspace is frozen at `rust-old/` as a read-only parity oracle; jalwa itself
is flat `src/*.cyr` modules — no crates, no cargo. Build with
`cyrius build src/main.cyr build/jalwa`; test with `cyrius test`.

## Module Map

```
main.cyr            CLI dispatch (scan/play/info/search/stats/library/
  │                 export/import/devices/tui/gui/mcp) + full assembly
error.cyr           shared error type
  │
core/               library: types, db (patra), scanner (real probe+tags
  │                 via shravan), playlist_io, watcher (inotify), hardware
  │                 (device events; nothing looks for devices yet)
  │
playback/           audio (decode→output), engine (threaded transport via
  │                 fnptr seam), decode_thread, dsp (dhvani EQ+normalize),
  │                 mpris (D-Bus stub)
  │
ai/                 reco, daimon, fingerprint (network + kernel stubbed)
  │
ui/                 TUI over darshana: app, renderers, widgets, tui (run loop)
  │
gui/                draw (IR) → raster (CPU framebuffer) → control (actions) →
  │                 present (the render loop, in a window of cylander's); theme,
  │                 app, views, art_cache, input (evdev codes and console
  │                 scancodes → key)
  │
mcp.cyr / mcp_serve.cyr   stdio JSON-RPC 2.0 server (8 tools, hand-rolled)
```

## Dependency Graph

```
shravan (decode/probe/tags) ─┐
dhvani  (DSP: EQ, loudness)  ─┼─→ playback ─┐
mishran (mixer) / vani (card) ┘             │
darshana (terminal render)  ────→ ui ───────┼─→ main (CLI + MCP)
kashi   (VGA 8x16 font)     ────→ gui ───────┘

tarang (video) — still Rust — VIDEO ONLY, P1-blocked
```

Deps are declared in `cyrius.cyml` and resolved with `cyrius deps`
(mishran, cylander with setu and takhti, rupa, dhvani, abaco, darshana,
sankoch, shravan, chitra, vani, kashi); stdlib via `cyrius lib sync`. The MCP server needs no dep — its loop is pure Cyrius.

## Design Principles

1. **Cross-check against `rust-old/`** — the bar is "matches what Rust did".
   Diverge only with an ADR.

2. **Library-first** — media is indexed, searchable, and analyzed
   (`core/db.cyr` on patra), not just a file opener.

3. **Real audio pipeline** — shravan decode (WAV, FLAC, MP3, Opus, AAC,
   ALAC) → dhvani DSP (graphic EQ + loudness normalize) → the mishran mixer
   when one runs, else vani's ALSA/agnos output, converted to 48 kHz stereo
   for a card that does not take the file's rate or channel count. More than
   two channels are mixed down for the mixer and for such a card. Threaded
   engine drives full transport (play/pause/stop/seek/live-volume) over an
   fnptr backend seam. No ffmpeg, no GStreamer; ALSA/agnos, not PipeWire.

4. **AI-integrated** — recommendations, smart playlists, fingerprinting are
   built in (`ai/`), not plugins (network + kernel currently stubbed).

5. **Desktop GUI** — the shell rasterizes a draw-command IR to an XRGB8888
   framebuffer (kashi font) and presents it in a window of cylander's: on
   a Wayland desktop, or on AGNOS's aethersafha. CPU path, not GPU.

## Blocked / Backlog

- **Video (P1)** — `tarang` and `aethersafta` are still Rust, so video
  decode/surface (`video_decode_thread`, `view_video`, video probe) is the
  one blocked feature. Audio needs neither.
- **MPRIS export** — deferred; samvada is D-Bus client-only.
- **`jalwa import` and `jalwa devices`** — neither does its work yet: the first
  stores nothing, the second always answers that there are no devices.
- **Polish backlog** — mouse input, mid-track-live EQ + gapless
  (device-only), Vorbis (shravan has no decoder); see
  [`development/roadmap.md`](development/roadmap.md).
