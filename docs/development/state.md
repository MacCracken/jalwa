# jalwa — Current State

> Refreshed every wave. CLAUDE.md is preferences/process/procedures (durable);
> this file is **state** (volatile). Plan of record: [`port-audit.md`](port-audit.md).

## Version

**1.6.4** (2027-01-01), shravan 2.12.11 and the notices of what it is ported from; 1.6.3 (2026-12-31), the newest cylander and setu; 1.6.2 (2026-12-30), whose release has the program for AGNOS too; 1.6.1 (2026-12-29); 1.6.0 (2026-12-26) — cyrius 6.7.24, every dependency at the newest release a 6.7.24 program can use,
the AGNOS call numbers repaired, AAC/ALAC/Opus. The Rust → Cyrius port shipped as **1.0.0** (2026-07-10), and the
[roadmap](roadmap.md) has what is still missing;
scaffolded 2026-07-09 via `cyrius port`. License: AGPL-3.0-only since 1.6.0.

**1.6.1:** the window is [cylander](https://github.com/MacCracken/cylander)'s on both desktops;
jalwa's own Wayland client and its setu window are gone. It takes the size the desktop gives it on AGNOS too, and a held key
repeats. Seen on headless Hyprland 0.57.2, and on agnos 1.59.0 with aethersafha 0.18.7 in QEMU.

## Toolchain

- **Cyrius pin**: `6.7.24` (in `cyrius.cyml [package].cyrius`). `lib/` = the full 6.7.24 snapshot
  (124 files, byte-identical) + 22 dep bundles. `cyrius.lock`: 146 locked, 28 commit pins,
  `--verify` and `--locked` clean.
- **Pin-move sequence** (clean in one pass at 1.5.0, 1.5.1 and 1.6.0): bump `[package].cyrius` + the tags →
  `rm cyrius.lock` → `cyrius lib sync --full` → `cyrius deps` → `cyrius deps --verify`, and with a new shravan
  `./scripts/check-notices.sh`, which says when `LICENSE-THIRD-PARTY` has to be written anew (`--write`). Without
  `--full`, `lib sync` rewrites only the declared `[deps].stdlib` subset and undeclared leaves keep
  the old pin's content (41 did until 1.4.6). `cyrius deps --relock` over an old lock keeps the
  superseded commit rows, so regenerate the lock instead.
- **6.7 language audit** (repeat on any pin crossing a language change): with strings and comments
  stripped, `src/`, `tests/` and mishran's 6.6.2 bundle have no unary `-` / `~` (the 6.6.10 – 6.7.8
  constant-fold bug), no lone `!`, no `>>>`, no `dyn` / `do` names, and no typed pointers or slices.
  jalwa writes `(0 - 1)`, never unary minus. 1.5.1 repeated the audit for 6.7.10 – 6.7.18
  (value builtins as statements, enum and struct separators, redeclaration warnings, baked constant
  initializers, directive-line tails, top-level `return`); nothing in jalwa is affected.
- The limit of 512 `#derive` registrations that held dhvani at 2.7.2 went in cyrius 6.7.19.
- **Builds print one warning about jalwa's own compile unit**: `duplicate fn 'detect_format'`, which
  sankoch and shravan both define. jalwa calls neither; it has its own detector.

## Source / oracle

- **Rust oracle**: 15,355 LOC (40 `.rs` files, full 5-crate workspace) frozen at `rust-old/`. Do not edit.
- **Cyrius port**: `src/error.cyr` + all jalwa-core (incl. **real audio scan/probe**) + all jalwa-playback (incl. **real audio decode+output** `src/playback/audio.cyr`) + all jalwa-ai + all jalwa-ui (incl. TUI run loop) + jalwa-gui portable logic + `src/mcp.cyr` + `src/mcp_serve.cyr` (**real stdio JSON-RPC server**) — green. `src/main.cyr` = full assembly + CLI dispatch — build/jalwa builds and runs. **Working commands: scan, play, search, stats, library, info, export, tui, gui, mcp. Not working yet: `import` (stores nothing) and `devices` (always answers that there are none).** (`jlw_format_duration` in `core/types.cyr`.)

## Port progress

| Wave | Status |
|---|---|
| 0 — scaffold + oracle freeze + `error.cyr` | ✅ done |
| A — core types | ✅ done — all 7 types (6 enums, PlaybackStatus, Uuid, Playlist, PlayQueue, MediaItem, Library); 72 tests. ADR 0001 (linear-scan indexes) |
| B — core services | ✅ done — `playlist_io`, `db`, `scanner` (**real audio probe + tags via shravan** — header-only WAV/FLAC/MP3 duration + FLAC-Vorbis/MP3-ID3v2 tags; no tarang), `watcher`, `hardware` (yukti: device list and events; the functions that look for devices are stubs, so `jalwa devices` lists nothing). `jalwa scan` + MCP scan are live. **jalwa-core ported but for those stubs.** ADR 0002. |
| C — playback + DSP | ✅ done — `dsp`, `decode_thread`, `engine`, `mpris`, **`audio` (real decode→output)**. `jalwa play` produces sound: shravan decode (WAV, FLAC, MP3; Opus, AAC and ALAC since 1.6.0) → volume → f64→i16 → the **mishran** mixer when it runs, else **vani** ALSA/agnos out, converted to 48 kHz stereo for a card that does not take the file's rate or channel count, and mixed down from 5.1 and the like for both (1.6.0). **Threaded engine playback**: `jlw_engine_play` spawns a background decode thread via an **fnptr audio-backend seam** (keeps engine.cyr free of a compile-time shravan/vani dep — the 9 engine-including unit tests stay on the no-op path); `poll_events`→`TrackFinished`, `stop`→cancel, `position`→live. **Transport control during play**: `pause`/resume (thread writes silence to avoid ALSA underrun), live `set_volume`, and `seek` (jump the sample index + `audio_drop`/prepare to flush queued audio) reach the thread via atomic handle flags (`ctl` seam). **Full transport works live** — the TUI plays in the background, advances the queue, and its play/pause/stop/seek/volume keys all take effect. **DSP chain** (dhvani `jlw_dsp`, upfront per-track via the play seam): graphic **EQ** + loudness-**normalize** — the TUI EQ view's band adjustments + `N` normalize toggle affect playback (per-track). Mid-track-live EQ + gapless deferred (device-only / complex). D-Bus stubbed; video tarang-blocked. |
| D — AI (reco/daimon/fingerprint) | ✅ done — `reco`, `daimon`, `fingerprint` (network + fingerprint kernel stubbed). **jalwa-ai fully ported.** |
| E — terminal UI | ✅ **done** — `renderers`, `app`, `widgets`, `tui` incl. the **interactive run loop over darshana** (`jlw_tui_run`: tty raw/alt-screen, a signalfd for HUP/INT/TERM, a 50ms tick on `fd_wait_ready`, console scancodes on agnos, full-screen repaint, hand-rolled CSI/SS3 key decoder, real inotify watcher auto-remove, engine-event handler now fed by **real background playback** — Enter plays a track in a thread, the loop polls `TrackFinished` and advances the queue). Reviewed adversarially (2 confirmed bugs fixed: stdin-EOF busy-loop, non-arrow-CSI search wipe). **jalwa-ui fully ported.** |
| F — desktop GUI | ✅ **done** — portable logic done (`theme`, `art_cache`, `app`, `views`). **Draw layer Phase 1 ~DONE (`gui/draw.cyr`)**: a pure headless-testable **draw-command IR** (`JlwDrawCmd` + `JLW_DRAW_*`) + `color_to_xrgb` bridge + ALL view builders — **sidebar, transport, library** (own scroll/virtualization + search + selection/playing highlight), **now_playing, queue, equalizer** (10-band gain bars), **devices, video** (these two show a fixed line) — plus **`build_frame`** (screen split sidebar\|content\|transport + view dispatch) and **`key_to_action`** (input map). 65 headless asserts. **Phase 2 DONE (`gui/raster.cyr`)**: CPU rasterizer executing the command list into an XRGB8888 buffer (wl_shm layout) — `fill_rect`/`border`/glyph primitives (bounds-clipped), **UTF-8-aware text** over kashi's VGA 8x16 font (codepoint decode + CP437 fold, 1 cell/codepoint), the `jlw_gui_raster` executor, and a PPM dumper. 40 pixel-level asserts + a full-frame render verified visually. **Phase-3 input seam DONE (`gui/input.cyr`)**: pure `jlw_gui_evdev_to_key(code, shift)` (raw evdev keycode → jalwa key space, US QWERTY, ported from puka) feeding `key_to_action` — the full keyboard path (evdev→key→action) is unit-tested (39 asserts) with no display. **Phase 1/2 adversarially reviewed (2026-07-10, 5 confirmed / 5 refuted)** — fixed a UTF-8 over-read past NUL + 3 rust-old parity gaps (library empty-state / "No matches", two-line now_playing+queue guidance, `a`=enqueue / `d`=remove bindings). **Control layer DONE (`gui/control.cyr`)**: `jlw_gui_apply_action(app, action)` — every GUI action → a concrete, view-aware app/engine mutation (nav-clamp, view-cycle, enqueue/remove, Enter-play, volume, mute, EQ toggle/±1dB nudge, next/prev, normalize, quit), grounded in rust-old's per-view handlers + tui.cyr semantics; plus `jlw_gui_handle_key_event` (the full evdev→key→action→apply path). 37 asserts covering every action's effect. **Phase 3 present shell DONE (`gui/present.cyr`)**: `jalwa gui` runs a real render loop (open→paint→wait→take keys/resize/close→engine events→repaint; it wakes four times a second while a track plays, and repaints when another second is over) in a window of **cylander**'s, on Wayland and on AGNOS's aethersafha. `gui_present.tcyr` runs it over a real setu connection. Path: **CPU framebuffer** (puka `fb` + kashi font dep), NOT mabda GPU; **dhancha = design template, not a dep**. **Polish DONE**: grid-mode library (+ grid nav / `g` toggle), clip-stack (raster honors CLIP_PUSH/POP; list+grid emit it), interactive search text-entry (`/` → live filter, Esc/Enter), lettered album-art placeholder. **Visual-language redesign DONE (2026-07-12, [ADR 0003](../adr/003-visual-language-redesign.md))**: `gui/theme.cyr` now ships a deep near-black "void" palette + **three selectable dark themes** — **Aurora Void** (default, luminous cyan→violet), **Caustic Glass** (aqua→teal), **Sacred Bloom** (gold core) — as the 8-slot active palette every builder already reads; `jlw_gui_theme_apply/cycle`, **`t`** cycles live, **`$JALWA_THEME`** picks at launch. Diverges from rust-old's egui palette by design; `gui_theme.tcyr` is now a 51-assert design-spec test. **Settings view + design→code arc DONE (v1.2.0)**: a new `JLW_GUI_VIEW_SETTINGS` theme picker (Up/Down select · Enter apply · accent swatches + active tag; `Tab`/sidebar reachable), plus the first restyled surfaces — **Now-Playing hero** (accent `NOW PLAYING` eyebrow, framed art, type hierarchy, luminous in-view seek + `M:SS / M:SS`) and **shared chrome** (accent edge-bar on the active nav row, glowing transport playhead + time). **Library view DONE (v1.2.1)**: an accent `LIBRARY` eyebrow + live search-aware count header, list-row accent edge bar + grid-cell accent frame (region shifts below the header). **Queue + Search DONE (v1.2.2)**: `QUEUE` eyebrow + count + edge-bar selection; search mode presents as a `SEARCH` screen (eyebrow, focused query field `> q_` + `esc`, `N matches`, footer hints). **Mini-player DONE (v1.2.3)** — the **design→code arc is COMPLETE**: `z` toggles a compact `jlw_gui_mini_mode` (art + title/artist/album + transport glyphs + luminous seek), `build_frame` renders `build_mini` instead of the full split. All 5 design mockups now in code; only the GPU visualizer remains (backlogged with video). See [`roadmap.md`](roadmap.md). **Real album art DONE (v1.3.0, [ADR 0004](../adr/004-real-album-art-via-chitra.md))**: embedded covers now render — jalwa-owned FLAC `PICTURE` + ID3v2 `APIC` extraction (`scanner.cyr`) → `chitra` decode (`[deps.chitra]`, PNG/JPEG→RGBA8, CMYK included since 1.6.0) → alloc-free `jlw_gui_fb_blit_rgba` (nearest scale + alpha-over) in the raster IMAGE branch, cached load-on-demand by Uuid in `art_cache.cyr` (no DB persistence); lettered placeholder is the no-art fallback. **Backlog (P3): mouse/pointer input.** video still aethersafta-blocked. |
| G — binary + MCP | ✅ **done** — `mcp` (8 tools), `mcp_serve` (**real stdio JSON-RPC 2.0 loop** — `jalwa mcp` is a working MCP server; hand-rolled in pure Cyrius mirroring rust-old `run_on`, no bote dep, byte-faithful envelopes incl. serverInfo name=jalwa / protocolVersion 2024-11-05), `main` (args dispatch), **full assembly builds & runs**. |

**Modules: all jalwa-core (`hardware` with stubs) + all non-video jalwa-playback + all jalwa-ai + all jalwa-ui (incl. TUI run loop) + jalwa-gui full stack (draw→raster→control→input→Wayland present) + `mcp` + `mcp_serve` + `main` (full assembly) ✅. 31 `.cyr` modules; ~30 / 33 rust modules ported.**
Backlogged (post-v1, in [`roadmap.md`](roadmap.md)): **`jalwa import` and `jalwa devices`**, which do not do their work yet; then, in priority order, **P1 video** (`video_decode_thread`, `view_video`, video probe — tarang + aethersafta both still Rust); **P2 MPRIS export** (samvada is D-Bus client-only); **P3 mouse/pointer input** (GUI is keyboard-only; needs `wl_pointer` + a hit-test layer); **~~P4 real album-art blit~~ SHIPPED v1.3.0** (chitra decode + FLAC/APIC extraction + raster blit, [ADR 0004](../adr/004-real-album-art-via-chitra.md)); **P5/P6 GUI/audio polish + later features** — mid-track-live EQ + gapless (device-untestable), Vorbis (shravan has no decoder), a decoder that does not keep the whole track in memory; **P7 GPU visualizer / "theophany mode"** (aurora/caustic/mandala + glass blur + 60fps bloom + adaptive-palette — the only un-ported design content; needs a GPU path, jalwa's GUI is a CPU framebuffer).

## Tests

- 39 `.tcyr` suites, **1,840 assertions, all green** (2026-12-29). Bare `cyrius test` (CI) runs them. What needs hardware or a
  desktop runs over stand-ins: the terminal UI on a pseudo-terminal (`tui_pty`), the window and its loop over a setu
  connection with the test as the desktop (`gui_present`), the sound card and the mixer (`audio_sink`). `main` starts the program's commands, each as a process of its own. No test draws on a Wayland
  desktop; cylander has tests of its own for that half. Fixtures: `tests/fixtures/`.
- On agnos 1.58.2 in QEMU (2026-12-26): `scan`, `stats`, `play` with the sound captured (5.1 too), `tui` from the keyboard,
  and the window on aethersafha 0.18.3. Under mirshi 1.14.0: `mcp`. Not on hardware.
- **Adversarial correctness review (2026-07-10)** of the audio/threading/parsing code fixed 5 confirmed bugs: (high) `open()` while PLAYING orphaned the decode thread + spawned a second — restored rust-old's `open()→stop()`; (med) MP3 frame-probe `foff<n`→`foff+4<=n` (3-byte over-read); (low) tools/call tool-name now a depth-aware top-level scan (nested `arguments.name` can't shadow it); (low) JSON string scans made escape-aware; (low) `jalwa_recommend` now honors `max`. `main`: assembly builds & runs; `jalwa scan`/`play`/`info`/`mcp` end-to-end smoke-tested (`info` shows real Format/Duration/Codec/tags; `play` decodes real audio, falls back cleanly when no ALSA device).
- **Adversarial GUI review (2026-07-10)** of the new draw+raster layer (5-dimension fan-out, 3-skeptic verify per finding) fixed 5 confirmed / rejected 5 false-positives: (med) `jlw_gui__utf8_at` over-read past NUL on a truncated 3/4-byte lead — now validates each continuation byte before loading the next; (med) library view drew a blank panel when empty — restored rust-old's "Library is empty…" / "No matches"; (low) `now_playing`/`queue` empty states dropped rust-old's 2nd guidance line; (low) `key_to_action` was missing `a`=enqueue / `d`=remove. All 4 have regression tests.

> ⛔ **Treat toolchain drift as unknown-state.** Calling it benign once cost a red tree: cyrius
> 6.5.x made `f64_round` a **compiler builtin** and vendored abaco 2.3.3 defined `fn f64_round(x)`, so
> **0 of 35 suites compiled** until abaco 2.4.5 (which renames it `f64_round_half_away`). A pin-drift
> warning reads identically whether the snapshot is stale or unbuildable.
- Per-module `.tcyr` suites land with each ported module, cross-checked against `rust-old/` `#[test]` blocks.

## Dependencies

- **stdlib** (via `cyrius lib sync`): string, fmt, alloc, vec, str, syscalls, io, args, assert, math, random, chrono, patra, fs, yukti, hashmap, tagged, process, **ganita, thread, fnptr, bayan** (last 4 added for shravan)
- **dist repos** (`[deps.X]` via `cyrius deps`) — all 13 at the newest release that a cyrius 6.7.24 program can
  use. **mishran 0.6.0 · cylander 0.4.1 (with setu 0.13.0 and takhti 0.1.0) · rupa 0.2.2 · dhvani 2.11.6 · abaco 2.11.0 ·
  darshana 1.8.1 · sankoch 2.10.2 · shravan 2.12.11 · chitra 1.4.2 · vani 1.3.2 · kashi 1.5.0**. sankoch, vani,
  patra, yukti and sakshi have newer releases, which need cyrius 6.8.
  (dep order matters: sankoch before shravan and chitra, which call into it). ai-hwaccel / bote /
  dhancha remain unwired. vani needs stdlib freelist/sakshi/atomic/sync/thread_local (declared).
  - **kashi stays on the freestanding core** (`modules = ["src/font_data.cyr"]`), NOT the `dist/`
    bundle 1.0.6 added. Upstream measured the full face at **+50% binary** (+183,360 bytes on
    dhancha) for a font registry no desktop consumer calls, and `CYRIUS_DCE=1` reclaims none of it.
    jalwa's three calls (`kashi_font_init` / `kashi_font_is_ready` / `kashi_glyph_row`) are all in
    the core.
  - **darshana's API is frozen** since 1.0.0, and jalwa calls nothing outside it.
  - note: darshana pulls transitive vani/acoustic externals (DCE-pruned)
  - **Upgrade check that cleared the 1.4.4 bump** (repeat it on the next one): diff each dep's
    exported symbols old-tag vs new-tag, confirm every *removed* symbol is unreferenced by jalwa
    (setu 1, abaco 3, darshana 5, chitra 7, vani 1 — all unused), and confirm unchanged arity on the
    71 dep symbols jalwa does call. Then check each `dist/*.deps` against `[deps].stdlib`.
    **At 1.4.6** it ran over all of `lib/` (stdlib included): 695 fns left and 52 changed arity
    (1.4.6's own notes say 48 / 162; that pass missed `pub fn`). jalwa references 186 lib fns; none
    changed arity, and the one that left, `f64_ge` (`src/gui/draw.cyr:490`), is a cycc builtin since
    6.6.13, probed equal to the retired body on 256 boundary comparisons. Sidecars: only `http`
    (abaco) and `mmap` (shabdakosh) sit outside `[deps].stdlib`, both resolved transitively.
    **At 1.5.0**: 102 fns left and 18 changed arity, and none is one jalwa references. No referenced
    lib constant changed value. 11 called fns changed body, all read: renames, a CX-only
    `fncall` arm, and patra 1.16.0 repeating WAL recovery on every locked statement.
    **At 1.5.1**: 227 fns left and 83 changed arity, and none is one jalwa references. No referenced
    lib constant changed value. 33 called fns changed body. All were read, and the five large ones
    were checked against their changelogs: input guards, refactors, CX-only arms, patra 1.16.6's
    transaction tracking and init/open checks, and shravan's ID3v2 / FLAC / WAV fixes. The one
    numeric change, shravan's `f64_to_i16` rounding, is reached only from `wav_encode`, which
    jalwa never calls.
    **At 1.6.0**: 276 fns left and 157 changed arity, and none is one jalwa references. 49 called fns
    changed body; those of vani, dhvani, patra, yukti and darshana were read, and the rest are held by
    the suites and by `jalwa info` and `library`, which answer the same as 1.5.2 but for what 1.6.0
    changed. What reached jalwa: vani no longer plays on a card that refused the format, which is why
    1.6.0 converts.
  - note: the MCP server needs NO dep — the JSON-RPC loop is hand-rolled in pure Cyrius (rust-old used bote only for the ToolDef *types*, hand-rolling the loop itself)
- **Audio stack (unblocked)**: **shravan** (codecs: decode/probe/tags), **dhvani** (DSP), **mishran** (mixer), **vani** (output) — audio is NOT tarang-gated.
- **Blocked (still Rust) — VIDEO ONLY**: **tarang** (video decode/encode), **aethersafta** (video surface). Audio needs neither.

## Next

The backlog, in order, is in [`roadmap.md`](roadmap.md). At the top of what jalwa can do by itself:

- **`jalwa import`**, which stores nothing, and **`jalwa devices`**, which always answers that there are none. What each
  needs is there already.
- **A decoder that works block by block.** A track is decoded whole, and its samples stay on the bump heap: 960 KB
  for each second of 48 kHz stereo. The mid-track EQ and gapless playback wait for the same change.
- **The mouse** (P3).
- **The next move of the pin, to cyrius 6.8**, which brings threads and a wait for the console to AGNOS.

Blocked on others: video (**tarang** and **aethersafta**, both still Rust), MPRIS (**samvada** is D-Bus client-only),
Vorbis (**shravan** has no decoder).
