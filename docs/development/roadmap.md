# jalwa — Roadmap

> Milestone/wave sequencing for the Rust → Cyrius port. Live status lives in
> [`state.md`](state.md); the full plan + module ledger in
> [`port-audit.md`](port-audit.md). This file is the *order* and the *gates*.

## Status: **1.6.0 — parts of the Rust version are still missing**

jalwa-core, jalwa-playback (real audio), jalwa-ai, jalwa-ui, jalwa-gui, and the binary + MCP
server are ported to Cyrius, but not all that they did. `jalwa import` and `jalwa devices` do not
do their work yet ([below](#commands-that-do-not-do-their-work-yet)), video (P1) and MPRIS (P2) are
blocked, and the calls to daimon and the fingerprint kernel are stubs (`src/ai/daimon.cyr`,
`src/ai/fingerprint.cyr`).

**v1.1.0** shipped jalwa's **window backend for the sovereign AGNOS desktop** (aethersafha over setu).
**It runs as a window on AGNOS**, seen in QEMU for 1.6.0 (2026-12-26): an ordinary agnos 1.58.2
kernel, the desktop aethersafha 0.18.3, jalwa started by the desktop over setu's channel, the
keyboard, search, themes, mini-player and close button, and sound from the emulated card. It has
not run on real hardware. The claim that 1.1.0 made stays retracted: its only evidence was a kernel
built with the `AETHERSAFHA_SETU_SELFTEST` hook. The **v1.2.x design→code arc** (below) is
**complete**: the "Jalwa Visual Language" color system, three switchable dark themes, an in-app
Settings picker, and every restyled surface (Now-Playing, Library, Queue, Search, Mini-player) are
in code. What remains of the design is the **GPU-era visualizer** layer (aurora/caustic/mandala, glass
blur, 60fps bloom), backlogged with **video** — both hard-blocked on still-Rust
dependencies (see P1 below).

## v1.2.x — design → code arc

Port the [`docs/development/design/`](design/README.md) mockups (the designer's
per-view `.dc.html` files) into the CPU-raster GUI, one surface per release. Scope is
the **color/layout/typography** layer only — the GPU-era visualizers (aurora/caustic/
mandala), frosted-glass blur, and 60fps bloom in the north-star need a GPU path jalwa
doesn't have yet and stay backlogged with video (P1).

| Release | Surface | Source design | Status |
|---|---|---|---|
| **1.2.0** | Palette + 3 themes, Settings/theme-switcher, Now-Playing hero, sidebar + transport chrome | `Jalwa Visual Language` + `Jalwa Now-Playing` | ✅ shipped ([ADR 0003](../adr/003-visual-language-redesign.md)) |
| **1.2.1** | Library view (header + eyebrow + count, list/grid selection chrome) | `Jalwa Library.dc.html` | ✅ shipped |
| **1.2.2** | Queue view + Search screen (eyebrow/count/chrome, focused query field + hints) | `Jalwa Queue & Search.dc.html` | ✅ shipped |
| **1.2.3** | Mini-player (compact window mode, `z` toggle) | `Jalwa Mini-Player.dc.html` | ✅ shipped |

**Arc complete.** All five design mockups are ported (color/layout/typography). The only
un-ported design content is the GPU-era **visualizer** (aurora/caustic/mandala shaders,
glass blur, 60fps bloom) — it needs a GPU path jalwa doesn't have and is backlogged with
video (P1).

> The 8-slot active-palette contract (`src/gui/theme.cyr`) means each per-view port is
> layout/typography work only — colors already resolve through the active theme, so all
> three themes come free with every ported view.

## v1.0 criteria

- [ ] Every non-blocked module ported and green vs `rust-old/` (function-level parity). Ticked for
      1.0.0 by mistake: `src/core/hardware.cyr` does not look for devices, and `src/ai/daimon.cyr`
      makes no call.
- [x] `.tcyr` suites cover the ported surface; `cyrius test` green in CI
- [x] `jalwa` binary builds; these subcommands run end-to-end:
      `scan · play · info · search · stats · library · export · tui · gui · mcp`
- [ ] `import` and `devices` too. They were ticked with the others for 1.0.0, by mistake.
- [ ] `.bcyr` hot-path benchmarks — deferred (dhvani carries the DSP benches)
- [ ] CHANGELOG complete from v0.1.0 — pending
- [ ] Security audit pass — pending

## Shipped waves (v0.1.0 → v1.0.0)

| Wave | Delivered |
|---|---|
| M0 — scaffold | `cyrius port`; 5-crate Rust workspace frozen at `rust-old/`; toolchain pinned |
| M1 — foundations | `error.cyr`, `core/types.cyr` (domain types, enums→codes) |
| M2 — core services | DB (patra), playlist_io, **scanner (real audio probe + tags via shravan)**, watcher, hardware (device list and events; it does not look for devices) |
| M3 — playback + AI | **real decode→output** (shravan→dhvani→vani), threaded engine, transport, EQ + normalize; reco/daimon/fingerprint |
| M4 — terminal UI | renderers, widgets, `jalwa tui` interactive run loop over darshana |
| M5 — desktop GUI | draw-command IR → CPU rasterizer (kashi font) → control layer → **`jalwa gui`** Wayland present shell (smoke-only) |
| M6 — binary + MCP | `jalwa mcp` (8-tool stdio JSON-RPC), full-assembly `main` |

## Commands that do not do their work yet

Both have been so since 1.0.0, and nothing blocks either. The usage line of `jalwa` lists
both among the commands and does not say so.

### `jalwa import` stores nothing
`jlw_cmd_import` (`src/main.cyr`) counts the tracks of an M3U file, prints `Imported 2 tracks` and
ends. The library is as before: `jalwa library` and `stats` show no track and no playlist, and
`jalwa export` does not find one.

The Rust version (`rust-old/src/main.rs`, `cmd_import`) made a playlist with the file's name
without its extension. For each path that the library did not have, it scanned the path's directory
and added the file. It put every path that the library then had into the playlist, saved it, and
printed the name and the number of tracks.

The functions are there: `jlw_load_m3u`, `jlw_library_find_by_path`, `jlw_scanner_scan_file`,
`jlw_scanner_scanned_to_media_item`, `jlw_plib_add_item`, `jlw_playlist_new`, `jlw_playlist_add` and
`jlw_plib_save_playlist`. A trial program that used all of them but the lookup, on an empty library, made
a playlist of two files that `jalwa export` wrote out again. Two things to mind:
- `main` hands `import` whatever `jlw_open_library` returns, which is 0 when the library cannot be
  opened. It needs `jlw_need_library`, like the other commands.
- `jlw_load_m3u` reads the first 65,536 bytes of a file and drops the rest without a word. The Rust
  version read all of it.

Until then no command makes a playlist with tracks that lasts: `jalwa_playlist`'s `add` in the MCP
server changes the running server's copy only, as it did in the Rust version.

### `jalwa devices` lists nothing
`jlw_cmd_devices` (`src/main.cyr`) returns the fixed line `No media devices detected.`, whatever is
plugged in. The window's Devices view (`jlw_gui_build_devices`) shows the same.

The Rust version (`rust-old/src/main.rs`, `cmd_devices`) looked for devices and listed the mounted
USB storage with name, size and mount point, and the optical drives with their state. Its window
listed the same, told of a stick or a disc that came or went, added a mounted stick to the scan
paths, and stopped a track whose device had gone.

`src/core/hardware.cyr` has the device list, the events and the two filters
(`jlw_hw_handle_device_info`, `jlw_hw_mounted_usb_devices`, `jlw_hw_optical_drives`), with tests. What
looks for devices is stubs: `jlw_hw_start_monitoring`, `jlw_hw_enumerate`, `jlw_hw_poll`, the disc's
table of contents, the tray and the eject. yukti, which the stdlib carries, has the functions for them:
`linux_dm_enumerate` over a made-up `/sys` with a USB stick and a disc drive gave both, and the two
filters found them. One thing to mind: yukti gives a device id, a mount point and a file system name as a
`Str`, and `hardware.cyr` and its tests take them for C strings. In that trial
`jlw_hw_is_on_removable_device` said no to a file on the stick, and with an id as a `Str` a second event for
the same device added it again.

## Post-v1 backlog (priority order)

### P1 — **Video playback** — blocked on tarang + aethersafta (both still Rust) — *top of the roadmap*
The single largest remaining parity gap vs `rust-old/`. Deferred modules:
`jalwa-playback/video_decode_thread.rs`, `jalwa-gui/views/video.rs`, and the video branch
of the scanner probe. **Unblock sequence:**
1. **tarang → Cyrius** — a demux/decode path (tarang is currently the only video codec dep, still Rust).
2. **Video surface** — a linkable Cyrius video output: either `aethersafta` ported (it's Rust;
   `aethersafha` is a compositor *app*, not a lib), or a `wl_shm` video-buffer path added to
   `src/gui/wayland.cyr` (the present shell already owns an XRGB8888 wl_shm buffer).
3. **Port the deferred modules** — `video_decode_thread`, `view_video`, the scanner's video-probe branch.
4. **Wire the GUI** — replace the `jlw_gui_build_video` placeholder (draw.cyr) with a real frame
   blit; restore the engine's auto-switch-to-Video-view on video playback (app.rs:371 in rust-old).

### P2 — MPRIS / desktop media control — blocked on server-side D-Bus
`samvada` is D-Bus **client-only**. Options: extend samvada with object export, or adopt an
AGNOS-native media-control convention (`majra` pub/sub or a `bote`/`setu` endpoint). Decision pending.

### P3 — Mouse / pointer input — GUI interaction parity
rust-old's egui GUI was **mouse-first** (clickable sidebar nav, list rows + grid cells, transport
play/prev/next buttons, drag seek bar + volume + EQ band sliders, scroll-wheel list scroll). jalwa's
Wayland shell is currently **keyboard-only** — `gui/wayland.cyr` binds `wl_keyboard` but not
`wl_pointer`. To add:
1. **Bind `wl_pointer`** off `wl_seat` and handle `enter`/`leave`/`motion`/`button`/`axis` events in
   `gui/wayland.cyr`, alongside the keyboard ring (smoke-only, like the rest of the Wayland backend).
2. **A testable hit-test layer** — `jlw_gui_hit_test(app, x, y, win_w, win_h) → (action, payload)`
   mapping a click coordinate to a GUI action (select sidebar entry / library row|cell / transport
   play·prev·next / seek-to-ratio / EQ-band-set / grid·list toggle), reusing the same layout math as
   the draw builders. Headless-testable exactly like `jlw_gui_key_to_action` — no display needed.
3. **Route** pointer events through `hit_test → apply_action` in the present loop; add hover highlight
   and scroll-wheel list scroll. The hit-test + action layers are unit-tested; only the `wl_pointer`
   wire handling is smoke-only.

### P4 — GUI real album-art blit — ✅ **SHIPPED v1.3.0** ([ADR 0004](../adr/004-real-album-art-via-chitra.md))
Done: `[deps.chitra]` decodes PNG/baseline-JPEG → RGBA8; jalwa-owned FLAC `PICTURE` + ID3v2
`APIC` extraction (`scanner.cyr jlw_extract_cover_art`); `jlw_gui_fb_blit_rgba` (nearest scale +
alpha-over) blits decoded covers, cached load-on-demand by Uuid in `art_cache.cyr` (no DB
persistence). Placeholder remains the no-art fallback. Progressive JPEG covers decode since
1.5.1 (chitra 1.4), CMYK ones since 1.6.0. *Deferred:* WAV/OGG/MP4 covers. Original analysis:

The image decoder is **no longer the blocker**: **`chitra`** (sibling Cyrius pkg, v0.3.0,
`dist/chitra.cyr`) decodes PNG **and** JPEG bytes → canonical RGBA8 on the CPU —
`chitra_image_decode(src, len, err_out)` (format-agnostic) + `chitra_image_{width,height,pixels,channels}`.
So a real blit is now three concrete steps, none GPU-bound:
1. **Extract** the embedded cover bytes from tags — *the actual remaining gap*. Scanner `extract_art`
   is a STUB (ADR 0002 dropped art: shravan has no picture parser). Add FLAC `PICTURE` + ID3 `APIC`
   parsing to recover the raw PNG/JPEG bytes into `art_mime` / `art_data`.
2. **Decode** those bytes → RGBA8 via `chitra_image_decode` (add `[deps.chitra]` → `dist/chitra.cyr`).
3. **Blit** in `gui/raster.cyr`'s IMAGE command (today a lettered placeholder): nearest/bilinear
   downscale + alpha composite into the now-playing + grid art slots; cache via `gui/art_cache.cyr`.

Reversing ADR 0002's art drop warrants a follow-up ADR. The decoded RGBA8 also feeds **P7**'s
adaptive-album-palette (cover → k-means dominant) — the CPU-feasible slice of the visualizer work.

### P5 — GUI + audio polish
- Clip-stack → multi-level (scroll viewports currently use one clip level; fine today).
- Mid-track-live EQ + gapless playback (device-untestable / complex — decode/output/transport/EQ/normalize all done).
- ✅ AAC, M4A/MP4 (AAC-LC, ALAC) and Opus play since 1.6.0. **Vorbis** (`.ogg`) waits on shravan,
  which has no decoder for it, and so does **HE-AAC**, which shravan refuses.
- **A track's samples stay in memory.** `jlw_audio_decode` decodes a whole file into the bump heap,
  which gives nothing back: 960 KB for each second of 48 kHz stereo (measured on a WAV file, 1.6.0),
  so 230 MB for a track of four minutes, and the EQ and the normalizer each make a copy. A long
  session runs the machine out of memory. The stdlib's allocation scopes (`alloc_push`) are no way
  out, because they are refused once a thread runs. shravan's stream decoders are: decode block by
  block, with the EQ on each block, which "mid-track-live EQ" wants as well.
- **7.1 has no mix of its own.** `jlw_audio_mix_down` treats it by the Rust version's rule for any count but 5.1: half the
  average of the other channels on both sides, which leaves the centre 22 dB down. ITU-style gains need an ADR.
- **The mishran mixer takes 8,000 to 192,000 Hz** (`MSH_MIN_RATE` and `MSH_MAX_RATE` in mishran 0.6.0). While it runs, a file
  outside of that, such as one of 352.8 or 384 kHz, does not play: the mixer refuses it, and jalwa turns to the card, which
  the mixer holds, and says that there is no audio device. jalwa has to convert such a file before it hands it over.
- **On AGNOS a track holds the screen until it is over.** The threads of cyrius 6.7.24 run one after
  another there. 6.8.1 has real ones, on agnos 1.58.0 and later; it comes with the next move of the pin.
- **On AGNOS the terminal UI asks the console for keys every 10 ms**, because cyrius 6.7.24 cannot
  wait for them (`fd_wait_ready` answers -9 for the console until 6.8.1). Then
  `jlw_tui_console_key` can wait like the rest.
- The setu window keeps its 800×600; a resize from the desktop is ignored.
- The window's seek bar stays empty, and the clock reads `0:01 / ?:??`: `jlw_engine_open` does not look up how long
  the track is, although the library knows. With the length set, `jlw_engine_seek` also refuses to go past the end.

### P6 — Later features (carried from the Rust roadmap)
- Streaming-service adapters (Apple Music, Spotify, Tidal, YouTube Music, SoundCloud, Bandcamp,
  local/NAS, podcasts) — OAuth2/PKCE, unified search, library merge.
- Subtitle rendering, A/V sync (post-video). *(Audio visualizer → P7.)*
- Playlist editor, tray/notification, shortcut help dialog.
- AGNOS integration: an entry in the desktop's launcher (aethersafha registers puka, crab and
  thoth), daimon MCP tools, agnoshi intents, compositor-level mini-player window (the in-app
  compact mode shipped in v1.2.3). The zugot recipe exists (`marketplace/jalwa.cyml`).

### P7 — GPU visualizer / "theophany mode" — needs a GPU render path
The philosophical center of the "Jalwa Visual Language" north-star (see
[`design/`](design/README.md) — `Jalwa Visual Language.dc.html`, section 05) and the **only**
un-ported design content after the v1.2.x arc. jalwa's GUI is a **CPU-framebuffer rasterizer**
(`gui/raster.cyr`), so the shader/blur/bloom pieces are blocked on a GPU path that doesn't exist yet
(mabda or equivalent; dhancha was a design template, not a dep). Deferred:
- **Full-screen visualizers** mapping the live audio pipeline (PCM · FFT · DSP bands · optional AI mood)
  to light:
  - *Manifest* — volumetric aurora: bass → curtain height/bloom, mids → hue rotation, treble → shimmer, beat → global bloom pulse.
  - *Caustic* — refractive water-light: spectrum → caustic density/warp, loudness → surface brightness, beat → ripple from core, stereo → refraction drift.
  - *Mandala* — sacred particle bloom: FFT bins → radial petal radius, rms → bloom radius, onset → rotation snap, beat → center supernova.
- **Frosted-glass depth** (GPU-composited backdrop blur on chrome panels) and a **per-beat 60fps bloom** pulse.
- **Adaptive album palette** (sample cover → k-means dominant + brightest accent → WCAG-safe glow, eased over a
  ~600 ms spring on track change). *Pure pixel math, AI-optional* — the extraction/easing is CPU-feasible and
  could land ahead of the GPU work, feeding the existing 8-slot active palette (`gui/theme.cyr`).
- **Calm mode** (halve motion, dim bloom ~60%, freeze particles) as an accessibility toggle over the above.

---

## Moving the cyrius pin to 6.6.6

✅ **Done in 1.4.6, past 6.6.6 to `cyrius = "6.6.20"`.** No source change was needed. The checks
below all passed: host and `--agnos` both build, the AGNOS binary carries 800×600 (host 900×600),
35/35 suites are green, and a 3-track playlist rewritten as 1 track leaves no stale tail. See the
1.4.6 CHANGELOG entry. **1.5.0** moved on to `cyrius = "6.7.9"` and re-ran the same checks, all
passing, plus a 6.7 language audit.

### O_TRUNC: two sites, both Linux/AGNOS-only

jalwa writes with `O_TRUNC` in two places, both as the literal `577`
(`O_WRONLY|O_CREAT|O_TRUNC`):

- `src/core/playlist_io.cyr:33` — M3U playlist write
- `src/gui/raster.cyr:344` — album-art / raster dump

Before 6.6.6, a PE build's `O_TRUNC` did not truncate: rewriting a shorter playlist over a
longer one would have left the old tail behind, producing a playlist with stale trailing
entries and no error anywhere. **jalwa is not exposed** — checked, not assumed: CI is
`ubuntu-latest` only, the sole conditional in `src/` is `CYRIUS_TARGET_AGNOS`, there is no
`CYRIUS_TARGET_WIN` / `_TARGET_PE` branch and no PE cross-bin in `cyrius.cyml`. jalwa is an
AGNOS/Linux player.

Worth noting anyway because **playlist_io is a rewrite-in-place path**, which is the exact
shape the defect ate. If a Windows target is ever proposed, these two lines are the first to
re-check.

### The duplicate globals are `#ifdef`-guarded — verified, not waved through

6.6.6 changes global redeclaration: a global redeclared later now wins **everywhere from
program start** (the old "last definition wins" warning was false), and a global declared in
two co-linked files with a different type or size is now a **compile error**. jalwa has five
names declared twice, so this was checked line by line:

- `JLW_GUI_WIN_W` / `JLW_GUI_WIN_H` — `src/gui/present.cyr:21–26`, and the two `W` values
  **differ** (`800` vs `900`). They sit in mutually exclusive `#ifdef CYRIUS_TARGET_AGNOS` /
  `#ifndef CYRIUS_TARGET_AGNOS` arms, so exactly one reaches the compiler per build.
- `jlw_win_w` / `jlw_win_h` / `jlw_shm_ptr` — declared in both `src/gui/wayland.cyr` and
  `src/gui/setu_present.cyr`. `src/main.cyr:44–47` includes **exactly one** of those two
  backends per target, so they are never co-linked.

**Conclusion: no change needed.** But this is the repo in the slice where that rule could
have bitten, and the guard that saves it is a `#ifdef` in one file and an `include` choice in
another — so after the bump, build **both** arms (host and `--agnos`) rather than only the
host one, and confirm the window width the AGNOS build uses is 800 and not 900. That single
number is the cheapest proof the guard still holds.

### What else was checked

- **No shape the new refusals catch.** jalwa declares 46 `Jlw*` structs and **not one** is a
  by-value fn parameter, a fn return type, or a `var x: JlwT = …` declaration — all are
  heap-offset layouts behind raw pointers, so neither the struct-copy refusal nor the
  by-value deep-copy change touches a line. No `async fn`, no `operator` fn, no
  SIMD-returning fn, no fn mixing pair and scalar returns, no `var` inside a top-level block
  (zero top-level `{` / `if (` / `while (` at column 0), no raw `SYS_STATFS`, no
  `lib/regression.cyr` consumer, no `vec_*` of jalwa's own, no symlink in `lib/`.
- `file_exists` is used at `src/mcp.cyr:121`, `src/main.cyr:113/124` and
  `src/playback/engine.cyr:210`. 6.6.6 stops `file_exists` requesting write access so it
  succeeds on read-only files and volumes — that is the **PE** access-mode decode, so not a
  behaviour change for jalwa's builds, but it is the right semantics for a media player
  probing files on read-only mounts if a port ever happens.

### What it gains

6.6.4's ≥64 KB string-literal read-back fix (jalwa's longest literal is 5,111 B in
`src/gui/raster.cyr` — not reachable today, but raster/GUI blobs are the part that grows);
6.6.5's aggregate-layout fix, silently wrong since 5.8.17, which for 46 struct layouts is the
headline; the three corrected ENTRY stack bases; and 6.6.6's nine new refusals.

### Verify after bumping

`cyrius deps` → `cyrius build` **and** `cyrius build --agnos` → `cyrius test` → the Rust
oracle parity runs (`rust-old/`) → the playlist round-trip specifically: write a long
playlist, rewrite it with a shorter one, and confirm no stale tail. That is a 30-second
check and it is the one that would have caught the `O_TRUNC` class on any target.

### darshana ≥ 1.3.0 raises the floor further

✅ **Cleared in 1.5.0**: the pin is `cyrius = "6.7.9"` and jalwa ships darshana 1.3.0.

**darshana 1.3.0 needs cyrius ≥ 6.7.2** (found by darshana 1.3.0, 2026-10-12). Its
bundle declares private constants with `const` (cyrius 6.7.2), so under a 6.6.x pin a
darshana ≥ 1.3.0 bundle fails to compile (`expected '=', got identifier` — measured under
6.6.20 and 6.7.1; 1.2.1's bundle compiles under both, and 1.4.6 shipped it). darshana 1.3.0 is
tested on 6.7.9.

### darshana ≥ 1.8.0 wants cyrius ≥ 6.7.22 on AGNOS

✅ **Cleared in 1.6.0**: the pin is `cyrius = "6.7.24"` and jalwa ships darshana 1.8.1.

## Moving the cyrius pin to 6.7.18 (1.5.1)

✅ **Done in 1.5.1, with dhvani held at 2.7.2** (2026-12-04), and ✅ **dhvani is free again since
1.6.0**, which has 2.11.6, the newest. cyrius 6.7.18 refused a program with more than 512 `#derive`
registrations, counted over the whole compile unit; dhvani brings its synthesis stack through its own
`[deps.*]`, and with the newest dhvani jalwa came to 524. cyrius 6.7.19 dropped the limit. The next
one is 1,024 struct definitions in one program.

## Moving the cyrius pin to 6.7.24 (1.6.0)

✅ **Done in 1.6.0**, with every dependency at the newest release that a 6.7.24 program can use. See
the 1.6.0 CHANGELOG entry. The order that ran clean in one pass: set `[package].cyrius` and the tags,
`rm cyrius.lock`, `cyrius lib sync --full`, `cyrius deps`, `cyrius deps --verify`.
