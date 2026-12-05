# jalwa — Roadmap

> Milestone/wave sequencing for the Rust → Cyrius port. Live status lives in
> [`state.md`](state.md); the full plan + module ledger in
> [`port-audit.md`](port-audit.md). This file is the *order* and the *gates*.

## Status: **v1.3.0 — visual-language arc complete + real album art (P4 shipped)** ✅

All of jalwa-core, jalwa-playback (real audio), jalwa-ai, jalwa-ui, jalwa-gui, and
the binary + MCP server are ported to Cyrius and green against `rust-old/`. **v1.1.0**
shipped jalwa's **window backend for the sovereign AGNOS desktop** (aethersafha over setu).
⛔ **The "runs as a window on AGNOS" claim is RETRACTED (2026-08-03)** — its only evidence was
`aethersafha-jalwa-smoke.sh`, a FALSE GREEN: that smoke built its kernel with the
`AETHERSAFHA_SETU_SELFTEST` hook, whose `net_ip = 0x7F000001` assignment is the sole reason that
run's setu-over-TCP connect completed — on the agnos of that date, **before `net_src_for` (agnos
1.56.34)** fixed the source-address defect. Hook and script are deleted. ⚠ Do not over-read this:
after `net_src_for`, un-rigged setu clients *did* connect and present (QEMU `-smp 1`, 2026-08-02);
jalwa simply was not among them. TCP-on-loopback is nonetheless retired as the display transport —
as the **wrong primitive**, not for being broken — in favour of the agnos socket `anu` (agnos
`planning/ipc.md` §9-§10). The backend code stands and awaits a valid proof there. The **v1.2.x design→code arc** (below) is now **complete**:
the "Jalwa Visual Language" color system, three switchable dark themes, an in-app Settings
picker, and every restyled surface (Now-Playing, Library, Queue, Search, Mini-player) are
in code. What remains is the **GPU-era visualizer** layer (aurora/caustic/mandala, glass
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

- [x] Every non-blocked module ported and green vs `rust-old/` (function-level parity)
- [x] `.tcyr` suites cover the ported surface; `cyrius test` green in CI
- [x] `jalwa` binary builds; non-blocked subcommands run end-to-end
      (`scan · play · info · search · stats · library · export · import · devices · tui · gui · mcp`)
- [ ] `.bcyr` hot-path benchmarks — deferred (dhvani carries the DSP benches)
- [ ] CHANGELOG complete from v0.1.0 — pending
- [ ] Security audit pass — pending

## Shipped waves (v0.1.0 → v1.0.0)

| Wave | Delivered |
|---|---|
| M0 — scaffold | `cyrius port`; 5-crate Rust workspace frozen at `rust-old/`; toolchain pinned |
| M1 — foundations | `error.cyr`, `core/types.cyr` (domain types, enums→codes) |
| M2 — core services | DB (patra), playlist_io, **scanner (real audio probe + tags via shravan)**, watcher, hardware |
| M3 — playback + AI | **real decode→output** (shravan→dhvani→vani), threaded engine, transport, EQ + normalize; reco/daimon/fingerprint |
| M4 — terminal UI | renderers, widgets, `jalwa tui` interactive run loop over darshana |
| M5 — desktop GUI | draw-command IR → CPU rasterizer (kashi font) → control layer → **`jalwa gui`** Wayland present shell (smoke-only) |
| M6 — binary + MCP | `jalwa mcp` (8-tool stdio JSON-RPC), full-assembly `main` |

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
persistence). Placeholder remains the no-art fallback. *Deferred:* WAV/OGG/MP4 covers;
progressive/CMYK JPEG. Original analysis:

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
- OGG / AAC / MP4 decode (shravan's `ogg_decode` errors, `mp4_decode` segfaults — excluded in v1).

### P6 — Later features (carried from the Rust roadmap)
- Streaming-service adapters (Apple Music, Spotify, Tidal, YouTube Music, SoundCloud, Bandcamp,
  local/NAS, podcasts) — OAuth2/PKCE, unified search, library merge.
- Subtitle rendering, A/V sync (post-video). *(Audio visualizer → P7.)*
- Playlist editor, tray/notification, shortcut help dialog.
- AGNOS integration: zugot marketplace recipe, daimon MCP tools, agnoshi intents, compositor-level
  mini-player window (the in-app compact mode shipped in v1.2.3).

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
`CYRIUS_TARGET_WIN` / `_TARGET_PE` branch and no PE cross-bin in `cyrius.cyml`, and the 22
raw `syscall(N, …)` sites in `src/` are Linux numbers. jalwa is an AGNOS/Linux player.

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

## Moving the cyrius pin to 6.7.18 (1.5.1)

✅ **Done in 1.5.1, with dhvani held at 2.7.2** (2026-12-04). The pin is `cyrius = "6.7.18"` and every other dependency is at its newest release. The fallback described below is what shipped; see the 1.5.1 CHANGELOG entry.

⏸ **Still open: dhvani ≥ 2.8.0.** It waits on the cyrius limit below, or on dhvani letting consumers skip its synthesis dependencies.

**The blocker: cycc's 512 `#derive` limit.**

- cyrius 6.7.18 refuses a compile unit's 513th `#derive` registration (`too many #derive structs in one file (max 512)`).
- The counter spans the whole unit: the entry file, the stdlib prepend and every dep bundle. Each derived struct or enum counts once.
- jalwa's own `src/` has 46.
- dhvani's bundle brings its entire synthesis stack (garjan, naad, goonj, svara, varna, prani, …) through its `[deps.*]`, although jalwa calls none of it. dhvani 2.11.2 and its deps register **478**.
- So jalwa at the newest tags comes to **524** and the host build fails.
- jalwa 1.5.0 measures 456 (56 to spare).

Filed upstream: cyrius `docs/development/issues/2026-12-04-derive-cap-is-per-compile-unit-and-dhvani-fills-it.md`.

**What was checked, ready for when it clears.** The attempt used:

| dep | setu | rupa | dhvani | abaco | darshana | sankoch | shravan | chitra | vani | kashi | mishran |
|---|---|---|---|---|---|---|---|---|---|---|---|
| tag | 0.9.1 | 0.2.1 | 2.11.2 | 2.8.0 | 1.7.0 | 2.8.9 | 2.12.6 | 1.4.1 | 1.2.10 | 1.3.0 | 0.5.7 |

Each of these pins 6.7.18 and matches dhvani 2.11.2's own set; mishran has no newer release.

- **`lib/` and the lock.** The clean sequence resolved in one pass: 26 deps, 133 locked, `--verify` 133/0. `lib/` was byte-identical to the snapshot (113 files) and the bundles to their tags.
- **New notes from `cyrius deps`, both harmless:**
  - shravan's `bayan-json` profile is served by jalwa's stdlib `bayan`. Both are 1.11.1.
  - nidhi asks for shravan 2.12.4; the root's 2.12.6 is used.
- **6.7.10–6.7.18 language audit: nothing in jalwa's `src/` or `tests/` is affected.** It covered:
  - value builtins as statements, now an error;
  - enum and struct separators;
  - global-redeclaration warnings;
  - constant initializers baked into the image;
  - directive-line tails;
  - top-level `return`;
  - new reserved words (none).

**The fallback, which 1.5.1 shipped: hold only dhvani, at 2.7.2.**

- dhvani 2.7.2 pins the same deps as 2.11.2, so everything else stays at its newest tag.
- Checked in a scratch copy on 2026-12-04, all passing:
  - host and `--agnos` both build;
  - 35/35 suites, 1331 assertions;
  - the window sizes hold (800 AGNOS, 900 host);
  - `jalwa info` prints what 1.5.0 prints on all five fixtures.
- It measures **510 registrations: 2 to spare.** Three new derived structs in jalwa, or a dhvani patch that adds some, breaks it again.
- It gives up dhvani 2.8.3's graphic-EQ "restart bands on re-enable" fix and the 2.9–2.11 features (MIDI, DoP, ambisonics, G.711), none of which jalwa calls. The 2.8.3 fix may not reach jalwa anyway: jalwa skips `dhvani_geq_process` while its EQ is off rather than toggling dhvani's enabled flag (not verified).
- dhvani 2.8.0 onward does not fit, by count.
- 2.3.1 also fits, but needs abaco 2.7.0, because abaco 2.8.0 and naad 2.3.3 define `power_spectrum` with different parameter counts. It is strictly worse.

**When it clears (dhvani to its newest):**
- bump dhvani's tag, and the pin if the fix needs a newer cyrius;
- `rm cyrius.lock`, `cyrius lib sync --full`, `cyrius deps`, `cyrius deps --verify`;
- build host and `--agnos`, and run the suites;
- re-check the window width (800/900), the O_TRUNC round-trip and `jalwa info`.

The headroom is worth re-measuring at every dhvani bump. Add synthetic `#derive(accessors)` structs to `src/main.cyr` in a scratch copy and binary-search the largest number that still builds. Counting `#derive` lines in the source is off by one and misses `#ifdef` branches.
