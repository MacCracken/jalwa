# Changelog

## [1.6.4] - 2027-01-01 - the notices of the codecs

jalwa's own code has not changed.

### Added

- **`LICENSE-THIRD-PARTY` and `COPYING`,** in the repository and as files of the release. jalwa holds shravan's audio codecs,
  which are
  ported in part from libopus, libFLAC, FFmpeg and others, and their licenses ask that the notices go along with each copy of
  the
  program. `COPYING` is the text of the GPL, version 3, which shravan and the other libraries are under. ⚠ They were missing in
  every
  release since 1.0.0: whoever passes jalwa on takes the two files with it, beside `LICENSE` and `LICENSE-CMUDICT`.
- **`LICENSE`, jalwa's own license (the AGPL), is a file of the release too.** It was in the source archive only, and beside
  `COPYING` alone the program would look as if it were under the GPL.
- `scripts/check-notices.sh`, in CI: `LICENSE-THIRD-PARTY` is that of the shravan in `lib/`, word for word.

### Changed

- **shravan 2.12.7 → 2.12.11.** AAC with noise in it plays the same each time, and with other noise than in 1.6.3; every other
  file
  plays as before, to the sample. An AAC stream of many channels that runs out of memory is an error and no crash. An MP3 or
  an `.aac` file leaves about 1% less memory behind.

### Fixed

- **The source archive no longer holds `build/`:** four old programs, in git since the port began, and since 1.6.1 a second copy
  of most
  of `lib/`. 44 MB in all.

### Tests

1,840 assertions in 39 suites, as in 1.6.3. 96 files (WAV, FLAC, MP3, AAC, M4A, Opus, Vorbis, and damaged copies) went through
1.6.3 and this version, with the samples taken where jalwa hands them to the mixer: 89 give the same answers and the same
samples, and the other 7 are AAC with noise. The Linux binary is 9,387,184 B (9,370,432), the AGNOS one 9,384,552 B (9,367,800).

## [1.6.3] - 2026-12-31 - the window while it is resized

### Fixed

- **On AGNOS the window keeps its content while it is resized.** It could be empty for a frame at any step of a dragged edge.
- jalwa tells aethersafha that it is done when it ends, so that it is not taken for a crash on Linux either.

### Changed

- setu 0.10.0 → 0.13.0 and cylander 0.2.1 → 0.4.1. Nothing in jalwa's own source moved.

## [1.6.2] - 2026-12-30 - the program for AGNOS

### Added

- **The release has `jalwa-agnos`, the program for AGNOS**, and `SHA256SUMS` lists it. It had the one for Linux alone, so a
  package of jalwa could not be made for AGNOS.

## [1.6.1] - 2026-12-29 - the window comes from cylander

jalwa had a Wayland client and a setu window of its own. [cylander](https://github.com/MacCracken/cylander) is both, for every
application, and `jalwa gui` uses it now. `src/gui/wayland.cyr` and `src/gui/setu_present.cyr`, 782 lines, are gone.

### Added

- **On AGNOS the window takes the size the desktop gives it**, when it is maximized or dragged. It stayed at 800 by 600.
- **A held key repeats**, on both desktops, where that makes sense: moving the selection, the volume, and typing in the search
  box. Space, Enter and the others act once, however long they are down.
- **`jalwa gui` on Linux opens in aethersafha** where `$SETU_SOCKET` names it.

### Changed

- **The window is not torn, and nothing is drawn into a frame that is on the screen**: cylander has two buffers, where jalwa's
  Wayland window had one.
- **A desktop that hangs no longer hangs jalwa.** What cannot be sent within two seconds ends the window.
- **Without a desktop `jalwa gui` says which one it looked for.**
- cylander 0.2.1 and takhti 0.1.0 are dependencies, and setu 0.9.2 → 0.10.0. The Linux binary is 9,362,112 B (9,320,472), the
  AGNOS one 9,359,464 B (9,330,376).

### Removed

- The table of USB key numbers in `src/gui/input.cyr`: cylander gives every key by Linux's number on both desktops.
- `bump-version.sh` and `scripts/version-bump.sh`, which wrote the version into `Cargo.toml`. There is none since 1.0.0.

### Tests

1,840 assertions in 39 suites (1,762 in 40). `tests/gui_present.tcyr` runs the window and its loop over a real setu connection, as
the desktop: the end of a track without a key, one frame for a whole drag, every view at six sizes from 1 by 1 to 1920 by
1080, typing with Shift, and held keys. It takes the place of `tests/gui_setu.tcyr`.

Seen on 2026-12-29 on Hyprland 0.57.2 without a screen, where the library, the search, the themes, the covers and `q` were
tried, and on agnos 1.59.0 with aethersafha 0.18.7 in QEMU, where the window opened at 890 by 593, was maximized, searched with
capitals and quit. Not on real AGNOS hardware.

## [1.6.0] - 2026-12-26 - AGNOS repairs, AAC, ALAC and Opus, cyrius 6.7.24

jalwa works on AGNOS: its library, its terminal UI, its window and its sound were each broken there by a
system call made under the wrong number, or by a card that takes one format only. It plays three more
formats, and the terminal UI gives the terminal back when a signal ends it. "Before" is 1.5.2, built with
its own cyrius 6.7.18.

### License

- **jalwa is AGPL-3.0-only**, version 3 of the License only, like the other desktop applications of AGNOS. Through 1.5.2
  the manifest, the README and `CLAUDE.md` said GPL-3.0-only and `CONTRIBUTING.md` GPL-3.0, while `LICENSE` named the
  AGPL and linked to it. They say the same now, and `LICENSE` holds the whole text.
- **The CMU Pronouncing Dictionary's copyright notice** (`LICENSE-CMUDICT`, named in the README). The program holds,
  through dhvani, shabdakosh's word list, which comes from that dictionary. Its licence asks a program's
  documentation to carry the notice. No release so far did; from this one on it is published beside the
  program.

### Fixed - AGNOS

- **Four places made a system call by its Linux number**, which is another call on AGNOS (the issue is
  `docs/development/issues/archived/2026-08-03-agnos-raw-syscall-wrong-numbers.md`):
  - making the library's directory was a GPU call. No library was made, and every command that needs one failed;
  - the MCP server's read was `exit`;
  - the wait for a key in the terminal UI, and for the desktop in the window, was `open`. The terminal UI took no key
    and repainted as fast as it could: 17,674 times in eight seconds under mirshi, now about 20 times a second.
- **Sound had the wrong pitch and length.** AGNOS plays 48 kHz stereo and nothing else, and jalwa handed it whatever the
  file held. A mono FLAC file of one second at 44.1 kHz and 440 Hz was heard as 0.92 s of 502 Hz. It is converted now,
  by mishran's mixer inside jalwa: 1.00 s, 439 Hz. The same goes for a card on Linux that refuses a file's rate or
  channel count; jalwa did not look at the refusal. A file with more than two channels is mixed down to stereo on the
  way, as the Rust version did: 5.1 by ITU-R BS.775, the centre and the surround channels at -3 dB.
- **The window took 21 keys.** `/`, `t`, `z`, `g`, `e`, `m`, `-`, `=` and most letters did nothing, so there was no
  search, no theme and no volume. It takes the letters, digits and signs of a US keyboard now, with Shift.
- **The window's close button** left jalwa running without a window. It ends jalwa.

Seen on agnos 1.58.2 in QEMU, an ordinary kernel with the emulated sound card: `jalwa scan`, `stats` and `play` from the
shell, with 5.1 and four-channel files among those played; the terminal UI from the keyboard; and the window on
aethersafha 0.18.3. The same scan with 1.5.2 added nothing, and its window never appeared. jalwa has not run on real
AGNOS hardware.

### Fixed

- **A signal left the terminal raw.** SIGTERM, SIGHUP or a SIGINT from outside ended `jalwa tui` before it had put the
  terminal back: raw mode on, the alternate screen up, no cursor, and the shell needed a `reset`. They end the loop as
  `q` does now.
- **The terminal UI's memory grew while it idled**, by 14 MB in 100 seconds with twelve tracks. It stays at 5.6 MB.
- **The window did not notice the end of a track** until the next key, so the queue stood still. It goes on by itself
  now, and its clock moves on every second. It moved with a key only.
- **The end of a track was cut off when the mishran mixer played it.** Closing the connection drops what the mixer still
  holds, up to 16,383 frames, a third of a second at 48 kHz. jalwa waits for it now.
- **5.1 did not play while the mishran mixer ran.** The mixer takes two channels at most and refused the file, so jalwa
  turned to the card, which the mixer holds, and said that there is no audio device. It is mixed down to stereo now.
- **The equalizer reached the first two channels only.** In a 5.1 file the centre and the surround channels went past it
  unchanged. It filters all of them.
- **One damaged sample could silence a track.** A WAV file of 64-bit floats can hold a sample that is no number, or
  infinite. With the loudness normalization on, one that is no number silenced the whole track; with the equalizer on,
  either silenced all that came after it. Such a sample is read as 0 now, and so is one of 2^32 or more: after one of
  1e300 the equalizer's 31 Hz band gave full scale to the end of the test file, half a second later
  (`docs/adr/005-damaged-samples-and-refused-buffers.md`).
- **A stereo WAV that broke off after the left sample of a frame played nothing** with the equalizer on, and neither did
  any file of more than 768 kHz. The first loses its unfinished frame. The second plays without the equalizer and the
  normalization, and so does a track for whose copy there is no memory. That ended the program.
- **A stopped track played on** when jalwa had the card itself: until all that the card had queued was heard. A stop
  drops it. (Found in the code, and tested on a stand-in card.)
- **A track ended where the card ran dry**, which happens on a busy machine, and where the machine went to sleep, when
  jalwa had the card itself. The card is started again and the track goes on. (Tested on a stand-in card, like the
  next one.)
- **A paused track kept a processor busy** once its card had been pulled out. It ends.
- **A stop, a pause or a seek could wait long at a very low sample rate**, for up to 1,024 frames: ten seconds at 100 Hz.
  It waits a tenth of a second or so.
- **`jalwa mcp` wrote a line that is no JSON to its output** when a track started ("audio routed through ..."). Those
  notes go to stderr.
- **`jalwa mcp` lived on when its input had closed**, until the track was over: 6.2 s for the rest of a track of
  eight. It stops the track and ends.
- **A library that cannot be opened** ends the command with a message and exit code 1. It was a crash (139).
- **A scan could all but never end.** Links are followed, and one that leads back up was followed again at each level: a
  directory with two of them had not been scanned after 20 seconds. A link to a directory above it is left out now, and
  a scan goes 20 levels deep at most, both as in the Rust version.
- `jalwa info` and the library call an Opus file Opus. It said Vorbis.

### Added

- **Opus** (in Ogg), **AAC** (ADTS) and **M4A / MP4** with AAC-LC or ALAC play. shravan's decoders for them were not
  usable when jalwa was ported. Vorbis and HE-AAC still do not play: shravan has no decoder for either.
- **M4A / MP4 files show their duration and codec** when the index is at the front of the file (the first megabyte is
  read).
- **CMYK covers** are shown, with the colours the Rust version gave them. Progressive JPEG covers have been since 1.5.1;
  there is a test now.
- `scripts/check-raw-syscalls.sh` fails on a system call made by number, outside the file that only Linux uses. CI runs
  it, and builds jalwa for AGNOS too.

### Changed

- **`jalwa tui` does nothing when its output is no terminal.** It wrote escapes into the file or the pipe.
- **A new library file can be read by its owner only** (patra 1.17). One that exists keeps its mode.
- **Toolchain: cyrius 6.7.18 -> 6.7.24.**
- **Dependencies**, each at the newest release a 6.7.24 program can use:

  | dep | was | now | | dep | was | now |
  |---|---|---|---|---|---|---|
  | abaco | 2.8.0 | 2.11.0 | | rupa | 0.2.1 | 0.2.2 |
  | chitra | 1.4.1 | 1.4.2 | | sankoch | 2.8.9 | 2.10.2 |
  | darshana | 1.7.0 | 1.8.1 | | setu | 0.9.1 | 0.9.2 |
  | dhvani | 2.7.2 | 2.11.6 | | shravan | 2.12.6 | 2.12.7 |
  | kashi | 1.3.0 | 1.5.0 | | vani | 1.2.10 | 1.3.2 |
  | mishran | 0.5.8 | 0.6.0 | | | | |

  dhvani was held at 2.7.2 by cyrius's limit of 512 `#derive` registrations in one program, which went in 6.7.19.
- **Faster**, by the toolchain and the libraries. Twenty seconds of 44.1 kHz stereo noise, with three bands of the
  equalizer in use, and 50 frames of the window at 900x600; the best of seven alternating runs or more, on a busy
  machine:

  | | 1.5.2 | 1.6.0 | |
  |---|---:|---:|---:|
  | decode FLAC | 391 ms | 282 ms | -28 % |
  | decode MP3 (192 kbit/s) | 3,336 ms | 2,069 ms | -38 % |
  | decode WAV | 35.1 ms | 34.0 ms | -3 % |
  | equalizer | 176 ms | 137 ms | -22 % |
  | loudness normalization | 177 ms | 102 ms | -42 % |
  | 50 frames | 295 ms | 203 ms | -31 % |
  | 20 searches of 5,000 tracks | 46.0 ms | 17.8 ms | -61 % |

  The check for damaged samples takes most of what decoding a WAV file had gained. The samples of the first five rows are
  those of 1.5.2, bit for bit.

- **The program is smaller**: 11,197,280 -> 9,320,472 B on Linux, 11,128,640 -> 9,330,376 B for AGNOS.
- CI and the release workflow download the toolchain's installer and then run it. Piped into `sh`, a failed download is
  an empty script that succeeds.
- **`sha256sum -c SHA256SUMS` works beside the files of a release.** The list named the program `build/jalwa`, and it is
  downloaded as `jalwa`, so the check failed although the checksum was right.
- `SECURITY.md` and `CONTRIBUTING.md` describe the Cyrius program. They still described the Rust one.

### Tests

- **40 suites, 1,762 assertions** (35 and 1,331 before). New: `main` starts the program itself, command by command, and
  reads what it prints and its exit code; `tui_pty` runs the terminal UI on a pseudo-terminal and asks the kernel for the
  terminal's mode afterwards; `gui_present` runs the window's loop over a stand-in window; `gui_setu` sends the AGNOS
  window real setu messages; `audio_sink` plays into a stand-in sound card, alone and through mishran's own server.
- About 140 changes to the new code, each made alone, fail a suite. What only AGNOS runs has no test on Linux, but was
  run in QEMU: reading the console's scancodes, and telling a directory by its inode.
- The suites leave nothing behind in `/tmp`; three of them did. They end in `SYS_EXIT` or `sys_exit_group`: all of them
  ended in call 60, which is `exit` on Linux only.

### Still open

- **`jalwa import` and `jalwa devices` do not do their work**, and have not since 1.0.0, whose entry below lists them among
  the ported commands. `import` counts the tracks of the playlist file, prints "Imported 2 tracks" and stores nothing.
  `devices` always answers that there are none, and so does the window's Devices view. The README and the roadmap said
  that both work; they say now that they do not, and the roadmap says what each needs.
- **A played track stays in memory**: 960 KB for each second of 48 kHz stereo, so 230 MB for four minutes. It was so
  before. The roadmap says what it takes.
- **On AGNOS a track that is started from the terminal UI or the window holds the screen until it is over.** Threads run
  one after another there until cyrius 6.8.1.

## [1.5.2] - 2026-12-10 - mishran 0.5.8

**mishran 0.5.7 → 0.5.8**, its toolchain-pin release onto cyrius 6.7.18, so every dependency now pins
6.7.18. No source change; mishran's code is unchanged too. Only `lib/mishran.cyr` and its two
`cyrius.lock` rows move.

Checks, before → after: host build OK → OK (11,197,280 B both times, the same 18 warnings); `--agnos`
build OK → OK; `cyrius test` 35 suites, 1,331 assertions → the same; fuzz 1 → 1.

## [1.5.1] - cyrius 6.7.18, newest deps, dhvani held at 2.7.2

Toolchain `cyrius` 6.7.9 → **6.7.18**. No source change.

Every dependency moves to its newest release, each pinned to 6.7.18, except **dhvani, which is held at 2.7.2** (2.11.2 is current). The cause is a compiler limit, not an incompatibility; see the next section.

### dhvani held at 2.7.2: the 512 `#derive` limit

- **The error.** On 6.7.18 the newest set fails to build: `error: too many #derive structs in one file (max 512)`.
- **What counts.** The compiler counts `#derive` registrations across the whole compile unit (entry file, stdlib and every dependency bundle), not per file. Each derived struct or enum counts once.
- **Where they come from.**
  - jalwa's `src/` has 46.
  - dhvani's bundle brings its whole synthesis stack (garjan, naad, goonj, svara, varna, prani, …) in through its own `[deps.*]`, although jalwa calls none of it.
  - dhvani 2.11.2 with those dependencies registers **478**, so the newest set totals **524**.
- **Why 2.7.2.**
  - dhvani 2.7.2 pins the same sibling tags as 2.11.2, so only dhvani's own code is older.
  - Measured total: **510 registrations, 2 to spare**. 1.5.0 measured 456.
  - Measured by adding synthetic `#derive` structs until the build failed; counting `#derive` lines in the source is off by one and misses `#ifdef` branches.
  - dhvani 2.8.0 and later don't fit: 514 by count. 2.11.2 is the release that was built and seen to fail.
- **What jalwa gives up.**
  - dhvani 2.8.3's graphic-EQ fix, which restarts the bands when the EQ is switched back on. jalwa skips `dhvani_geq_process` while its EQ is off rather than switching dhvani's EQ off, so that fix may not reach it anyway (unverified).
  - The 2.9–2.11 additions (MIDI, DoP, ambisonics, G.711), none of which jalwa calls.
- **Gained from 2.3.3–2.7.2**, in the graphic-EQ path jalwa does call:
  - a NaN or Inf no longer latches the filters for good;
  - `set_band` no longer allocates on every change;
  - non-finite filter designs pass audio through unchanged.
- **Upstream:** filed as cyrius `docs/development/issues/2026-12-04-derive-cap-is-per-compile-unit-and-dhvani-fills-it.md`, with a repro and a proposed fix (grow the tables). The full account, and what to re-measure before the next bump, is in `docs/development/roadmap.md`, "Moving the cyrius pin to 6.7.18".
- ⚠ **Two to spare.** Adding three `#derive` structs to `src/`, or a dhvani or sibling bump that adds some, breaks the build. Re-measure first.

### Dependencies

| dep | was | now | note |
|---|---|---|---|
| abaco | 2.5.0 | **2.8.0** | newest; dhvani 2.7.2 pins the same |
| chitra | 1.1.3 | **1.4.1** | newest; decodes progressive JPEG since 1.4.0; declares sankoch 2.8.9 |
| darshana | 1.3.0 | **1.7.0** | newest |
| dhvani | 2.3.0 | **2.7.2** | **held**: 2.11.2 is newest (see above) |
| kashi | 1.2.0 | **1.3.0** | newest |
| mishran | 0.5.7 | 0.5.7 | unchanged: still its newest release |
| rupa | 0.2.0 | **0.2.1** | newest |
| sankoch | 2.8.3 | **2.8.9** | newest; the version 6.7.18's stdlib ships |
| setu | 0.9.0 | **0.9.1** | newest |
| shravan | 2.9.0 | **2.12.6** | newest |
| vani | 1.2.10 | 1.2.10 | unchanged: still its newest release, and what 6.7.18's stdlib ships |

The dependencies that come in through dhvani are each at their newest release:

| hisab | goonj | naad | svara | nidhi | ghurni | garjan | prani | varna | shabdakosh | shabda |
|---|---|---|---|---|---|---|---|---|---|---|
| 3.5.0 | 2.3.2 | 2.3.5 | 3.14.0 | 2.3.0 | 2.8.0 | 2.8.0 | 2.3.3 | 2.6.0 | 3.2.0 | 3.2.0 |

The folds 6.7.18's stdlib ships are sakshi 2.5.10, patra 1.16.6 and yukti 2.3.18, plus bayan 1.11.1 from jalwa's stdlib list.

**1.5.0's sankoch split is gone.** chitra 1.4.1 declares sankoch 2.8.9, the same as jalwa's root and 6.7.18's stdlib. So sankoch 2.8.6's DEFLATE hardening is now in, which matters because jalwa inflates PNG covers embedded in media files.

### `lib/` and `cyrius.lock`

- `lib/` is the full 6.7.18 snapshot (113 files, byte-identical) plus 20 dependency bundles, each byte-identical to its tag.
- The five folds (vani, sakshi, patra, yukti, sankoch) also match their tags. Nothing stale, nothing missing.
- `cyrius.lock` was regenerated from scratch (`rm cyrius.lock`, `cyrius lib sync --full`, `cyrius deps`): 133 locked, 26 commit pins, `cyrius deps --verify` 133 / 0.
- Two new resolver notes, both harmless:
  - shravan's `bayan-json` profile is not vendored, because jalwa's stdlib `bayan` provides it (both 1.11.1).
  - nidhi asks for shravan 2.12.4, and the root's 2.12.6 is used.

### 6.7.10 – 6.7.18 language audit

I read the 6.7.10–6.7.18 changelogs for changes that alter what existing source means, or newly refuse it, and grepped `src/`, `tests/` and the bundles for each shape. Nothing in jalwa is affected:

- **A value builtin as a whole statement is now an error:** `load8(p);`, the scalar `f64_*` builtins, `bitget` and others. None in jalwa or the bundles.
- **Separators:** enum members now need `,` or `;`, and struct fields `;`. All of jalwa's already have them.
- **Global redeclaration** now warns on conflicting values, and an int/bool type clash is refused. jalwa's duplicate globals are still split by `#ifdef` or by which file `main.cyr` includes. The window sizes (below) confirm it.
- **Constant global initializers** are now baked into the binary instead of stored at startup. No jalwa global is set by a call before `main`.
- **Directive lines:** `include`, `#assert` and `use` must end cleanly. All of jalwa's do.
- **Top-level `return`** is now refused. jalwa has none.
- **No new reserved words**; the builtin table is identical to 6.7.9's.

### Verified

- **Builds.** `cyrius build` host **and** `--agnos` are both clean.
  - Host: 8,060,136 → 11,197,280 B. AGNOS: 7,987,296 → 11,128,640 B.
  - Most of the growth is unreachable code from the larger dependency bundles: unreachable functions went from 6.1 MB to 8.7 MB (the build's own note). `CYRIUS_DCE` stays off, as before.
- **Tests.** `cyrius test`: **35/35** suites, **1,331** assertions, 0 failed.
- **Window sizes.** The AGNOS binary carries 800×600 and the host 900×600.
- **O_TRUNC.** A 3-track playlist rewritten as 1 track leaves exactly the short file (53 B).
- **Output.** `jalwa info` prints byte-identical output to 1.5.0 on all five audio fixtures. MCP `serverInfo.version` reports `1.5.1`.
- **Symbol audit, 1.5.0 → 1.5.1, over all of `lib/`.**
  - Across the library, 227 functions were removed and 83 changed parameter count.
  - jalwa references 186 library functions. None was removed, none changed parameter count, and no jalwa function collides with one.
  - None of the 26 library constants jalwa references changed value.
- **Changed bodies among the library functions jalwa calls: 33.** All were read; the five large ones were checked against their changelogs.
  - **Guards and NaN checks:**
    - `dhvani_gs_new` and `dhvani_gs_smooth` skip NaN/Inf input;
    - `dhvani_buffer_*` refuse negative sizes;
    - `patra_bind_text` refuses a negative length;
    - `patra_result_*` return 0 on a bad row/column;
    - `tty_isatty` / `tty_cooked` add AGNOS console paths.
  - **Refactors:**
    - `file_open` now uses `strlen`;
    - `file_read_all` and `getenv` loops rewritten;
    - `vec_*` abort through one helper;
    - `chitra_image_decode` moved into a helper with the same per-format dispatch.
  - **Other targets only:** `alloc`, `alloc_init` and `sleep_ms` change for the cx target; on Linux they are unchanged.
  - **Return values jalwa ignores:** `args_init` now returns a negative errno on failure (jalwa never reads its return), and `patra_close` returns an error code (jalwa never calls it).
  - **`thread_create`** claims a per-thread TLS slot, part of 6.7.18's thread-local fix.
  - **patra 1.16.6:**
    - `patra_exec` / `patra_exec_prepared` track the transaction so a failed commit rolls back;
    - `patra_init` returns an error when its allocations fail;
    - `patra_open` refuses to run before `patra_init` and handles out-of-memory. A header that fails verification for any reason other than its magic is now judged after the file lock is taken rather than up front; a corrupt header is still refused.
    - jalwa initialises before opening and already returns 0 when `patra_open` fails. `db.tcyr` passes.
  - **shravan 2.9.x–2.12.x:**
    - `tag_read_id3v2` now inflates compressed frames and undoes unsynchronisation, where before compressed frames came back as garbage text;
    - `flac_decode` gets a range-seek fix;
    - `wav_decode` runs about 80% faster;
    - `mp3_parse_frame_header` accepts free-format streams.
  - **shravan's `f64_to_i16`** now rounds and scales by 32768. Only shravan's `wav_encode` calls it, and jalwa never does, so no output changes. jalwa converts samples with its own `jlw_audio_f64_to_i16`.

### Notes

- **Warnings that went away upstream:**
  - the `DH_SIZE` collision (goonj 2.3.2 no longer uses yukti's 24);
  - prani's duplicate `DcBlocker_*` functions (garjan renamed its struct `GarjanDcBlocker`);
  - shravan's duplicate `silk_bwexpander_32` / `silk_div32_varq` (shravan 2.12.x). The one duplicate left is `detect_format` (sankoch / shravan), which jalwa does not call;
  - most `#inline ignored` warnings (52 → 5).
- **New:** one upstream `#must_use result of 'dh_str_feed' is discarded` inside dhvani.
- **Unchanged:** the stdlib-leaf "refusing to overwrite" notes for vani, sakshi, patra and yukti, and the two TUI test builds that warn `undefined function 'jlw_widgets_render'` (caused by their include set, not a dependency).
- `src/gui/art_cache.cyr`'s comment "PNG / baseline-JPEG only" is now conservative: chitra 1.4 also decodes progressive JPEG.

## [1.5.0] - cyrius 6.7.9, aligned to dhvani 2.3.0

Toolchain `cyrius` 6.6.20 → **6.7.9**, cyrius's 6.7 language minor. No source change.

Every dep moves to its release pinned to 6.7.9. dhvani 2.3.0 is dhvani's 6.7.9 release, and the
deps jalwa shares with it — `abaco`, `sankoch`, `shravan`, `vani` — match it exactly. A minor
rather than a patch because the toolchain crosses a language minor and four deps take minor steps
of their own.

### Dependencies

| dep | was | now | pinned by |
|---|---|---|---|
| abaco | 2.4.13 | **2.5.0** | its 6.7.9 tag |
| chitra | 1.0.4 | **1.1.3** | its newest 6.7.9 tag |
| darshana | 1.2.1 | **1.3.0** | its 6.7.9 tag (the release that needs cyrius ≥ 6.7.2) |
| dhvani | 2.2.7 | **2.3.0** | its 6.7.9 tag |
| kashi | 1.1.1 | **1.2.0** | its 6.7.9 tag |
| mishran | 0.5.7 | 0.5.7 | unchanged — its latest release (pins 6.6.2); there is no 6.7.9 tag |
| rupa | 0.1.9 | **0.2.0** | its 6.7.9 tag |
| sankoch | 2.8.1 | **2.8.3** | 6.7.9 stdlib snapshot (fold), = dhvani 2.3.0 |
| setu | 0.8.14 | **0.9.0** | its 6.7.9 tag |
| shravan | 2.8.2 | **2.9.0** | its 6.7.9 tag |
| vani | 1.2.9 | **1.2.10** | 6.7.9 stdlib snapshot (fold), = dhvani 2.3.0 |

The transitive deps that come in through dhvani follow its batch: hisab **3.4.0**, goonj **2.1.0**,
naad **2.3.0**, svara **3.6.0**, nidhi **2.2.0**, ghurni **2.7.0**, garjan **2.6.0**, prani
**2.1.0**, varna **2.5.0**, shabdakosh **3.1.0**, shabda **3.1.0**, and the snapshot folds
sakshi **2.5.8**, patra **1.16.0**, yukti **2.3.16**.

**sankoch stays on 2.8.3 although chitra asks for 2.8.7.** Every 6.7.9-pinned chitra (1.1.0 –
1.1.3) declares sankoch 2.8.7, its `zlib` profile, and 2.8.4 – 2.8.7 all pin 6.7.10. jalwa's root
`[deps.sankoch]` wins, and the resolver says so: `sankoch 2.8.7 (wanted by chitra) not used; 2.8.3
(the root) resolved first`. chitra calls three sankoch functions — `crc32`, `crc32_init_table`,
`zlib_decompress` — and all three have the same arity in 2.8.3 and 2.8.7. ⚠ What waits:
**sankoch 2.8.6's DEFLATE hardening** (bounded work on long codes, five classes of invalid stream
now rejected like zlib, inflate locking fixes). jalwa inflates embedded PNG covers from media
files, so that arrives with the first pin whose snapshot carries it. 1.4.6 (sankoch 2.8.1) did
not have it either, so nothing regresses.

### `lib/` and `cyrius.lock`

- `lib/` is the full 6.7.9 snapshot (113 files, byte-identical) plus 20 dep bundles, each
  byte-identical to its tag's `dist/`. The five folds (vani, sakshi, patra, yukti, sankoch) are
  also byte-identical to their tags. No stale file is left over, and none is missing.
- `cyrius.lock` was regenerated from scratch with `rm cyrius.lock` → `cyrius lib sync --full` →
  `cyrius deps`: 133 locked, 25 commit pins, `cyrius deps --verify` 133 / 0. That sequence ran
  clean in one pass, unlike 1.4.6's.

### 6.7 language audit

6.7.x changes how some source means things, and some of those changes are silent:

- **Unary `-` / `~` before a constant** (fixed in 6.7.9; wrong from 6.6.10 through 6.7.8, which
  covers 1.4.6's 6.6.20): `-K + 10` was folded as if the minus were not there. `src/`, `tests/`
  and the mishran bundle (a 6.6.2 release that 6.7.9 now compiles) have **no unary minus or `~`
  at all**. jalwa writes `(0 - 1)`. So 1.4.6 was not affected, and 1.5.0 changes no value.
- **Lone `!`** (a real operator since 6.7.3), **`>>>`**, the reserved words **`dyn`** and
  **`do`**, and typed pointers / slices: none in `src/`, `tests/` or mishran.
- Each check ran with strings and comments stripped, and the detector was confirmed to fire on a
  planted sample (four constant-unary shapes, one non-constant, `!`, `~`, `>>>`, `dyn`).

### Verified

- `cyrius build` host **and** `--agnos`: both clean. Host binary 7,710,976 → 8,060,136 B; agnos
  7,638,120 → 7,987,296 B.
- `cyrius test`: **35/35** suites, **1,331** assertions, 0 failed.
- The AGNOS binary carries 800×600 and the host 900×600, so the window-size `#ifdef` still holds.
- `O_TRUNC`: a 3-track playlist rewritten as 1 track leaves exactly the short file (53 B).
- `jalwa info` prints byte-identical output to 1.4.6 on all five audio fixtures. MCP
  `serverInfo.version` reports `1.5.0`.
- Symbol audit over all of `lib/`, 1.4.6 vs 1.5.0: 102 functions left and 18 changed arity. jalwa
  references 186 lib functions; none left, none changed arity, and no jalwa function collides with
  one. No lib constant or enum member jalwa references changed value.
- **Changed bodies** among the lib functions jalwa calls: 11. Each was read:
  - `chitra_image_{width,height,pixels,channels}`: the offset constants gained a `_CHITRA_` prefix
    (chitra 1.1.2) and keep the values 0 / 8 / 16 / 24.
  - `fncall1` / `fncall3` / `fncall4` (the engine's audio-backend seam): a CX-target arm only.
  - `thread_create`: its TLS window is sized by `const _TLOCAL_MAX_SLOTS` (still 128).
  - `tty_raw`: an internal rename.
  - `patra_open`: WAL recovery moved into a shared helper that every locked statement and
    `patra_begin` now repeat (patra 1.16.0). jalwa opens its library DB through it; `db.tcyr`
    passes.
  - `run`: matched by name only; jalwa never calls it.

### Notes

- **Correction to the 1.4.6 audit.** It matched `fn` but not `pub fn`, so it counted 162 called
  lib functions and 48 arity changes. Re-run with `pub fn` it is 186 and 52. The finding is
  unchanged: `f64_ge` was the only function that left, and none of jalwa's changed arity.
- darshana 1.3.0 is the release the roadmap held back for the 6.7.2 floor. It is additive for
  consumers.
- chitra 1.1.2 / 1.1.3 prefix chitra's private globals and functions, so a consumer name can no
  longer replace one of them.
- Unchanged from 1.4.6: the `DH_SIZE` collision (yukti 24 / goonj 88, harmless; dhvani 2.3.0
  records it as still open upstream), the duplicate-fn warnings inside upstream bundles, the
  stdlib-leaf "refusing to overwrite" notes, and two TUI test builds warning
  `undefined function 'jlw_widgets_render'` (their include set, not a dep).

## [1.4.6] - cyrius 6.6.20, aligned to dhvani 2.2.7

Toolchain `cyrius` 6.6.3 → **6.6.20**. No source change.

Every dep moves to its release pinned to 6.6.20. dhvani 2.2.7 is dhvani's 6.6.20 release and
holds the stack's versions, so the deps jalwa shares with it — `abaco`, `sankoch`, `shravan`,
`vani` — match it exactly again.

### Dependencies

| dep | was | now | pinned by |
|---|---|---|---|
| abaco | 2.4.6 | **2.4.13** | its 6.6.20 tag |
| chitra | 1.0.3 | **1.0.4** | its 6.6.20 tag |
| darshana | 1.1.2 | **1.2.1** | its newest 6.6.20 tag (1.3.0+ needs cyrius ≥ 6.7.2) |
| dhvani | 2.2.4 | **2.2.7** | its 6.6.20 tag |
| kashi | 1.0.7 | **1.1.1** | its 6.6.20 tag |
| mishran | 0.5.7 | 0.5.7 | unchanged — its latest release (pins 6.6.2); there is no 6.6.20 tag |
| rupa | 0.1.7 | **0.1.9** | its 6.6.20 tag |
| sankoch | 2.7.15 | **2.8.1** | 6.6.20 stdlib snapshot (fold), = dhvani 2.2.7 |
| setu | 0.8.9 | **0.8.14** | its 6.6.20 tag |
| shravan | 2.8.1 | **2.8.2** | its 6.6.20 tag |
| vani | 1.2.5 | **1.2.9** | 6.6.20 stdlib snapshot (fold), = dhvani 2.2.7 |

sankoch 2.8.2 exists (pinned to 6.6.18), but 6.6.20's snapshot ships 2.8.1 and both shravan 2.8.2
and dhvani 2.2.7 pin 2.8.1. The transitive deps that come in through dhvani follow its batch:
hisab 2.11.2 → **3.3.7**, sakshi 2.5.2 → **2.5.7**, patra 1.14.2 → **1.15.2**, yukti 2.3.11 →
**2.3.15**, and one patch step each for goonj, naad, svara, nidhi, ghurni, garjan, prani, varna,
shabdakosh and shabda.

### `lib/` and `cyrius.lock`

- `lib/` is the full 6.6.20 snapshot — 113 files, byte-identical, now including `alloc_cx`,
  `poison` and `tls_hostid` — plus 20 dep bundles, each byte-identical to its tag's `dist/`. The
  five folds kept as stdlib leaves (vani, sakshi, patra, yukti, sankoch) are also byte-identical
  to the dep tags.
- 41 stdlib files outside `[deps].stdlib` (`async`, `sigil`, `regex`, `tls_native*`, …) had been
  carrying content from **older pins**, some from before 6.6.3: `cyrius lib sync` rewrites only
  the declared subset, so they were never refreshed, and the lock recorded their old hashes.
  `cyrius lib sync --full --relock` replaced them.
- `cyrius.lock` was regenerated from scratch: 133 locked, 25 commit pins, `cyrius deps --verify`
  133 / 0. `cyrius deps --relock` over the old lock had kept all 24 superseded commit rows next to
  the new ones.

### Verified

- `cyrius build` host **and** `--agnos`: both clean. Host binary 7,069,344 → 7,710,976 B; agnos
  7,638,120 B.
- `cyrius test`: **35/35** suites, **1,331** assertions, 0 failed.
- 6.6.6's global-redeclaration rule against the duplicate `JLW_GUI_WIN_W/H`: the AGNOS binary
  carries 800×600 and the host binary 900×600, so the `#ifdef` split still holds.
- `O_TRUNC`: a 3-track playlist rewritten as a 1-track one leaves exactly the short file (53 B,
  1 entry), with no stale tail.
- Symbol audit over all of `lib/`, old vs new: 695 functions left and 48 changed arity. jalwa calls
  162 lib functions; none changed arity, and one left: **`f64_ge`** (`src/gui/draw.cyr:490`, the EQ
  bar direction), which became a cycc builtin at 6.6.13. A throwaway probe compared the builtin with
  the retired `lib/math.cyr` body on 16 boundary values (±0, ±0.5, ±1, ±3.75, ±inf, ±NaN, ± the
  smallest subnormal, 2^52, the largest finite): 256 comparisons, **0 differences**. A `gt`-for-`ge`
  mutant is caught.
- No jalwa function collides with a lib function. The leaves that only a sidecar asks for (`http`
  for abaco, `mmap` for shabdakosh) resolve, and neither build has an `undefined function`.
- MCP `serverInfo.version` reports `1.4.6`.

### Notes

- The four abaco `http_*` undefined warnings from 1.4.5 are **gone**: abaco 2.4.13's sidecar
  declares `http`.
- setu 0.8.14 trimmed its sidecar to six leaves: `result`, `net` and `args` left it. jalwa
  declares all three itself, and mishran 0.5.7 still needs `net` and `result`. The `cyrius.cyml`
  comment that said setu needed `net` is corrected.
- kashi 1.1.0 names jalwa among the consumers that hand CP437 cells to `kashi_glyph_row`. jalwa
  folds UTF-8 itself, so it is in the "no glyph change" group, and `gui_raster`'s pixel tests
  agree.
- Pre-existing, warned on every build: `DH_SIZE` is defined by both yukti (DeviceHealth, 24) and
  goonj (88). goonj's comes later and wins everywhere. Both use it only as an `alloc()` size, so
  yukti's DeviceHealth is over-allocated, which is harmless. Both definitions were already in
  1.4.5's `lib/`. It belongs to yukti/goonj (dhvani links the same pair).
- Unchanged from 1.4.5: the duplicate-fn warnings inside upstream bundles (`detect_format` in
  sankoch/shravan, shravan's two `silk_*` copies, `DcBlocker_*` in garjan/prani), and
  `cyrius deps`'s "refusing to overwrite stdlib leaf" for vani, sakshi, patra and yukti.

## [1.4.5] - cyrius 6.6.3, aligned to dhvani 2.2.4

Toolchain `cyrius` 6.5.36 → **6.6.3**. No source change.

jalwa could not build on 6.6.x: four vendored bundles — `abaco`, `dhvani`, `mishran`, `vani` —
still used the pre-6.6.0 Result shape (single-value binds and one-argument `result_unwrap`),
and all 35 test files failed to compile. Every one of those is fixed at its current release,
so this is a pin move, not a code change.

### Dependencies

| dep | was | now |
|---|---|---|
| abaco | 2.4.5 | **2.4.6** |
| chitra | 1.0.1 | **1.0.3** |
| darshana | 1.0.0 | **1.1.2** |
| dhvani | 2.2.1 | **2.2.4** |
| kashi | 1.0.6 | **1.0.7** |
| mishran | 0.5.6 | **0.5.7** |
| rupa | 0.1.6 | **0.1.7** |
| sankoch | 2.7.10 | **2.7.15** |
| setu | 0.8.8 | **0.8.9** |
| shravan | 2.8.0 | **2.8.1** |
| vani | 1.2.2 | **1.2.5** |

dhvani is the all-purpose sound library and holds the stack's versions, so the deps jalwa
shares with it — `abaco`, `sankoch`, `shravan`, `vani` — now match dhvani 2.2.4 exactly.

Verified the way CI builds it (no sibling checkouts, every dep — dhvani
2.2.4 included — cloned from its tag): build clean, **35/35** tests pass.

### Notes

- Four `undefined function` warnings (`http_get`, `http_status`, `http_body`, `http_body_len`)
  come from abaco's `CurrencyCache_fetch`, which calls `lib/http.cyr` without abaco's bundle
  sidecar declaring `http`. jalwa never calls it — the DCE pass lists it dead — and it predates
  this release (abaco 2.4.5 carried it too). It is abaco's to fix.
- `cyrius deps` reports "refusing to overwrite stdlib leaf" for `vani`, `sakshi`, `patra` and
  `yukti`: jalwa declares them as stdlib leaves and also receives them as packages. The kept
  copies are byte-identical to the pinned releases, so the build is unaffected.

## [1.4.4] - 2026-09-01

### Changed — cyrius pin 6.5.5 -> 6.5.36; every dep to its latest release

Ten of eleven deps move: **mishran 0.5.4 -> 0.5.6**, **setu 0.7.4 -> 0.8.8**, **rupa 0.1.2 -> 0.1.6**,
**abaco 2.3.3 -> 2.4.5**, **darshana 0.9.0 -> 1.0.0**, **sankoch 2.4.9 -> 2.7.10**,
**shravan 2.6.7 -> 2.8.0**, **chitra 0.3.0 -> 1.0.1**, **vani 1.1.3 -> 1.2.2**,
**kashi 1.0.4 -> 1.0.6**. dhvani stays at **2.2.1** — already latest. 117 deps locked (was 108).

⛔ **The tree did not build before this cut — 0 of 35 suites compiled.** The 1.4.3 pin-drift note
("benign; bump when convenient") had stopped being benign: cyrius 6.5.x made **`f64_round` a
compiler builtin**, and vendored **abaco 2.3.3** defines `fn f64_round(x)`, so every compile died at
`lib/abaco.cyr:578: expected identifier, got reserved keyword 'f64_round'`. abaco **2.4.5** renames
it `f64_round_half_away`. ⚠ The drift was invisible in the ledger because the pin-drift warning it
emitted looks identical whether the snapshot is merely stale or actually unbuildable.

⚠ **`[deps.sankoch]`'s deliberate 2.4.9 hold from 1.4.3 is released** — three minors then, six now,
and this is the bite that was deferred to.

### Fixed — `jalwa mcp` advertised a version five releases stale

`serverInfo.version` was a frozen `"2026.3.22"` literal — the last **Rust** calendar version, from
before the port's own versioning scheme existed. Every MCP client that asked jalwa to identify itself
got that answer, while `VERSION` said 1.4.3.

The oracle uses `env!("CARGO_PKG_VERSION")` (`rust-old/src/mcp.rs:75`), and the port now has the same
facility: `CYRIUS_PKG_VERSION`, injected from `[package].version` (which resolves `${file:VERSION}`).
⭐ **This bump is what makes it usable.** The constant landed at 6.5.21 but did **not** resolve from
an *included* file until **6.5.34** — and `src/mcp_serve.cyr` is included by `src/main.cyr`, which is
exactly the case that was silently omitted. A `VERSION` bump now reaches the wire with no second edit.
The regression test asserts against the injected constant, not a literal, so it cannot rot the way
the value it replaces did.

### Fixed — the agnos setu backend dialed a name nothing binds any more

⛔ **`src/gui/setu_present.cyr` passed its own `/tmp/aethersafha-setu.sock` literal.** setu **0.8.5**
moved the rendezvous into setu itself and renamed the default to `/tmp/setu-display.sock`, so that
literal is now a *different name from the one the compositor binds* — it would have failed every
connect with ENOENT, and `$SETU_SOCKET` would not have been honoured either. `setu_client_connect(0)`
means "ask setu": explicit path > `$SETU_SOCKET` > `SETU_UNIX_PATH`.

⭐ **The transport this backend was waiting on has landed.** The retired TCP-on-loopback path is gone
from setu entirely (**0.8.4**: Linux speaks AF_UNIX/SOCK_SEQPACKET; **0.8.0**: the agnos client dials
nothing at all, using the `#97` channel band it is endowed at spawn — the `anu` shape agnos
`docs/development/planning/ipc.md` §9/§10 called for). The stale "RETIRED / what it dials is not
[fine]" headers in `cyrius.cyml` and `setu_present.cyr` are rewritten to match.
⛔ **jalwa's agnos standing is still UNPROVEN and stays retracted** — the transport landing does not
re-prove it. The only run that ever showed jalwa as a window was a false green under the deleted
`AETHERSAFHA_SETU_SELFTEST` kernel hook. This backend needs a live aethersafha on real AGNOS.
⚠ `net` is **not** vestigial after the TCP retirement, contrary to what both headers claimed: setu's
own `dist/setu.deps` still declares it, as does mishran's.

### Verification

Build green (3.3 MB). **35 suites, 1331 assertions, 0 failed** (was 1329 — the 2 new version
assertions). Upgrade cleared for breakage the way it should be, not by hoping: the exported symbol
surface of each dep was diffed old-tag vs new-tag, and every symbol removed across the ten bumps
(setu 1, abaco 3, darshana 5, chitra 7, vani 1) was confirmed **unreferenced by jalwa**, with the
arity of all 71 dep symbols jalwa *does* call unchanged. Every dep's `dist/*.deps` stdlib
requirement is already covered by the declared `[deps].stdlib` — no additions needed.
Smoke: `stats`, `library`, `search`, `info` (FLAC + MP3 probe/tags via shravan 2.8.0), `play`
(clean no-device degrade), `gui` (clean no-compositor degrade), `mcp` (`initialize` + `tools/list`).

⚠ **Warning surface is much cleaner** — abaco's `MAX_TOKENS`/`ERR_INVALID` duplicates, the
shravan/sankoch `detect_format` duplicate, bayan's typed-pointer warnings, and the lib-shadow and
pin-drift warnings are all gone. ⚠ **One new benign pair:** shravan 2.8.0 ships two definitions each
of `silk_bwexpander_32` and `silk_div32_varq` (2.6.7 had one each). Verified semantically equivalent
— the winning second copy only avoids mutating its `chirp_Q16` parameter — and jalwa reaches neither:
its Opus/SILK path is deliberately excluded (`src/playback/audio.cyr:48`).

## [1.4.3] - 2026-08-02

### Changed — cyrius pin 6.4.71 -> 6.5.5; mishran 0.5.3, setu 0.7.1, rupa 0.1.2, vani 1.1.3, kashi 1.0.4

Part of the whole-desktop-stack toolchain catch-up cut on this date.

⭐ **This bump clears a real P0 for this repo specifically.** cyrius **6.4.75** fixed *"`fn_table`
growth past 8192 silently corrupted six fn-indexed side tables"*, and jalwa's compiled unit is the
largest in the desktop stack. Every build at 6.4.71 was made with those tables corrupted, silently.
⚠ The exact function count was never established — a `grep`-based estimate is unsound because
`lib/` carries modules the compiler never prepends, and only `CYRIUS_STATS=1` answers it. The bump
makes the question moot rather than answering it.

⚠ **`[deps.sankoch]` deliberately held at 2.4.9** while 2.7.6 is on disk — three minors, and this
repo is not the sweep's to decide. Its own bite.

### Verification

Host build green; **35 suites** pass.

## [1.4.2] - 2026-07-23

### Changed — setu 0.7.0 (`SETU_SURF_PREMULTIPLIED`) + dep refresh

No behaviour change: the flag is opt-in and this client does not set it.

## [1.4.1] - 2026-07-23

### Changed — setu 0.6.0: client buffers are GPU-visible on agnos

Picks up `setu` **0.6.0**, whose `setu_buf_create` now asks for `shm_create_gpu` **#86** before falling back
to `shm_create` **#71**.

⚠ **Why this matters beyond a version number.** `#71` allocates **system RAM**, which the agnos GPU cannot
reach at all — bus-master is off by design and the engines see only the framebuffer aperture. The kernel
rejects a `#71` slot at both GPU entry points (`gpu_blit_shm` #87: `src_mc == 0 ⇒ the GPU cannot read it`;
`gpu_shader_op` #92: `GPO_E_BADSLOT`). Every shared surface in the desktop was allocated that way, so the
whole iron-proven ring-3 GPU band had **no reachable consumer**. Buffers from this release are eligible for
a hardware blit.

No API change and no call-site change here — the buffer id behaves identically, and `#86` falls back to
`#71` automatically on a machine with no GPU carveout (every QEMU boot).

### Changed — cyrius pin → 6.4.71

## 1.4.0 — "System (Desktop)" theme: follow the shared desktop theme (2026-07-12)

jalwa keeps its own Aurora / Caustic / Sacred identity and gains a **fourth theme option,
"System (Desktop)"**, that pulls in the shared AGNOS desktop theme (**rupa**) so the player can
match the compositor and every other app. Founder-directed; additive only — the existing themes
and the ~50 draw call sites are untouched.

### Added
- **`[deps.rupa]` (0.1.0)** — the shared desktop theme-token core (MUDRA / SHANTA).
- **`JLW_GUI_THEME_SYSTEM` (id 3)** — a new selectable theme (COUNT 3 → 4). Selecting it (the
  `t` cycle, `JALWA_THEME=system`, or `jlw_gui_theme_apply`) reseats the active `JLW_GUI_*`
  palette from rupa's active theme (bg/panel/widget/accent/text ← rupa tokens, packed logical
  `0xRRGGBB` → jalwa's `0xRRGGBBAA`; `ACCENT_DIM` derived as a dimmed accent). Re-apply to
  re-sync if the desktop theme changes at runtime. `jlw_gui_theme_from_name("system")` +
  `jlw_gui_theme_name` → "System (Desktop)".
- **`tests/gui_theme.tcyr`** — asserts System pulls rupa's MUDRA · Carbon default (and follows a
  SHANTA switch); suite 50 → **64**. `tests/gui_control.tcyr`'s theme-cycle test updated for the 4th
  theme (3 cycles → System, 4 → Aurora). Both targets build (host 2.66 MB / agnos 2.60 MB); full
  test suite **1364/1364** across 36 files.

### Note
jalwa is a parallel-agent repo; this change was founder-directed (2026-07-12) and is deliberately
additive (only the SYSTEM branch of `gui/theme.cyr` + the rupa dep) to avoid conflicting with
in-flight work.

## 1.3.0 — Real album art (2026-07-12)

Embedded cover art now renders in the GUI ([ADR 0004](docs/adr/004-real-album-art-via-chitra.md),
reversing [ADR 0002](docs/adr/002-audio-probe-via-shravan-no-album-art.md)'s art drop) — the
P4 backlog item.

### Added
- **`chitra` dependency** (`[deps.chitra]` → `dist/chitra.cyr`, v0.3.0) — a pure-Cyrius CPU
  image decoder (PNG + baseline JPEG → RGBA8).
- **Embedded cover extraction** (`src/core/scanner.cyr`) — jalwa-owned FLAC
  `METADATA_BLOCK_PICTURE` (type 6) and ID3v2 `APIC` parsers (`jlw_extract_cover_art`);
  shravan has no picture API. FLAC + MP3.
- **Real album-art blit** — a new alloc-free `jlw_gui_fb_blit_rgba` (nearest-neighbor scale
  + integer alpha-over, clip-aware) renders decoded covers in Now-Playing, the Library grid,
  and the Mini-player; the lettered placeholder remains the no-art fallback.
- **Decoded-art cache** — `gui/art_cache.cyr` now stores decoded RGBA (LRU by Uuid) and
  `jlw_gui_art_get(id, path)` extracts+decodes **on demand from the file path**, once per
  cover (never per frame). Art is **not** persisted in the DB (no schema change, no bloat;
  re-derived from the path across restarts).

### Notes
- Baseline JPEG + 8-bit PNG covers only; progressive/CMYK JPEG and interlaced PNG fall back
  to the placeholder. WAV/OGG/MP4 cover extraction is deferred.

## 1.2.3 — Mini-player (design→code arc complete) (2026-07-12)

Final step of the [design→code arc](docs/development/roadmap.md): the **Mini-player**
(from `docs/development/design/Jalwa Mini-Player.dc.html`). With this, every non-visualizer
surface of the "Jalwa Visual Language" is in code.

### Added
- **Compact mini-player window mode** — press **`z`** to collapse the full
  sidebar│content│transport frame into a single compact player: album art (framed),
  title/artist/album, transport glyphs (prev/play/next), and a luminous seek + `M:SS / M:SS`.
  Press `z` again to return to the full frame. New render-mode flag `jlw_gui_mini_mode`
  (toggled by `JLW_GUI_ACT_TOGGLE_MINI`); `jlw_gui_build_frame` renders `build_mini`
  instead of the full split when it's on. Picks up all three themes via the active palette.

## 1.2.2 — Queue and Search views (2026-07-12)

Third step of the [design→code arc](docs/development/roadmap.md): the **Queue** and
**Search** screens adopt the visual language (from
`docs/development/design/Jalwa Queue & Search.dc.html`).

### Added
- **Queue header + chrome** — an accent `QUEUE` eyebrow and a `N tracks` count; the
  current-position row reads in accent and the selected row gets an accent edge bar.
- **Search screen** — entering search (`/`) now presents the Library as a dedicated
  Search view: a `SEARCH` eyebrow, a focused query field showing the live query with a
  cursor (`> vela_`) and an `esc` affordance, a `N matches` count, and footer hints
  (`Up/Down navigate · Enter play · Esc clear`). Previously the typed query was invisible.

### Changed
- Queue rows render below the header (virtualization adjusts). Both screens pick up all
  three themes automatically via the active palette.

## 1.2.1 — Library view (2026-07-12)

Second step of the [design→code arc](docs/development/roadmap.md): the **Library view**
adopts the visual language (from `docs/development/design/Jalwa Library.dc.html`).

### Added
- **Library header** — an accent `LIBRARY` eyebrow and a live, search-aware count
  (`N tracks`, or `N matches` while filtering) above the list/grid.
- **Consistent selection chrome** — the selected list row gets an accent edge bar
  (matching the sidebar and Settings), and the selected grid cell gets an accent frame.

### Changed
- The list/grid now renders in the region **below** the header (virtualization row count
  adjusts accordingly). All three themes apply automatically via the active palette.

## 1.2.0 — Visual language: themes, settings, luminous chrome (2026-07-12)

The start of the **design→code arc** (see the 1.2.x plan in
[`roadmap.md`](docs/development/roadmap.md)): jalwa's GUI adopts the "Jalwa Visual
Language" north-star. This release lands the color system, an in-app theme switcher,
and the first restyled surfaces (Now-Playing hero + shared chrome); subsequent 1.2.x
releases port the remaining per-view designs.

### Added
- **Settings view with a theme picker** (`Tab` to it, or the `Settings` sidebar entry).
  Up/Down select a theme, `Enter` applies it; each row previews the theme's accent as a
  swatch and tags the active one. `t` still cycles from anywhere. New view
  `JLW_GUI_VIEW_SETTINGS`; the picker reseats the active palette via `jlw_gui_theme_apply`.
- **Now-Playing hero restyle** — an accent `NOW PLAYING` eyebrow, a framed album-art
  panel, the primary/secondary/muted type hierarchy, and a luminous in-view seek line
  (glowing accent fill + playhead knob + `M:SS / M:SS` readout).
- **Luminous shared chrome** — the active sidebar row gains an accent edge bar; the
  transport seek bar glows with an accent playhead knob and shows an elapsed/total time
  readout.

### Changed
- **Visual-language redesign of the GUI palette** ([ADR 0003](docs/adr/003-visual-language-redesign.md),
  from the "Jalwa Visual Language" north-star). `src/gui/theme.cyr` keeps jalwa's
  dark-and-cyan soul but deepens the base to a near-black **void** the accent glows
  against, and brightens primary text to ~#F2F3F7. This intentionally diverges from the
  rust-old egui palette, so `tests/gui_theme.tcyr` is now a design-spec test (not a
  parity test).

### Added
- **Three selectable dark themes**, colors taken from the designer's per-view mockups
  in `docs/development/design/`. **Aurora Void** (default — luminous cyan `#3DE7FF`),
  **Caustic Glass** (bright cyan `#6FE6FF`), and **Sacred Bloom** (gold core `#FFD76B`
  over a warm void), all over a near-black void with `#F2F3F7` text. They reseat the
  same 8 `JLW_GUI_*` slots every view
  builder already reads, so switching is free downstream. Press **`t`** in the running
  GUI to cycle themes; set **`JALWA_THEME=aurora|caustic|sacred`** to pick one at launch
  (`jlw_gui_theme_apply` / `jlw_gui_theme_cycle` / `jlw_gui_theme_init_from_env`).

## 1.1.0 — AGNOS desktop window (2026-07-10)

jalwa now runs as a **window on the sovereign AGNOS desktop** — composited by the
aethersafha compositor over the setu display protocol, alongside crab and cyrius-doom.
All AGNOS changes are `#ifdef CYRIUS_TARGET_AGNOS`-gated; Linux/Wayland behavior is
byte-unchanged.

> ⛔ **RETRACTED 2026-08-03 — this headline is a FALSE GREEN.** jalwa never ran as a window on an
> ordinary AGNOS boot. The only run that showed it was `aethersafha-jalwa-smoke.sh`, whose kernel was
> built with `AETHERSAFHA_SETU_SELFTEST=1` — the hook assigned `net_ip = 0x7F000001`, which on the
> agnos of that date (**before `net_src_for`, agnos 1.56.34**) was the sole reason a setu-over-TCP
> connect could match its 4-tuple. Hook and script are deleted. ⚠ Scope note: after `net_src_for`
> un-rigged setu clients did connect and present (QEMU `-smp 1`, 2026-08-02); jalwa was not one of
> them, so this headline stays void. TCP-on-loopback is retired as the desktop transport for being
> the **wrong primitive**, not for being broken (replacement: the agnos socket `anu`, agnos
> `docs/development/planning/ipc.md` §9/§10). The `#ifdef`-gated backend code stands; the AGNOS
> desktop claim does not, and must be re-proven on `anu`.

### Added
- **AGNOS desktop launch.** Spawned bare on AGNOS (no args — how the compositor launches
  a resident as `/bin/puka`), `main()` defaults to the GUI window instead of printing usage,
  mirroring a desktop app booting its own window. The existing `src/gui/setu_present.cyr`
  backend presents each frame through the `sys_shm` shared-buffer path
  (`setu_buf_create → buf_write → attach_buf fmt=1 → commit`) — the same path cyrius-doom
  uses. ~~Validated: `agnos scripts/aethersafha-jalwa-smoke.sh` (QEMU; gnoboot+OVMF+NVMe) —
  jalwa **and** crab both present surfaces in one run (a real multi-window desktop).~~
  ⛔ **RETRACTED 2026-08-03 — FALSE GREEN.** `aethersafha-jalwa-smoke.sh` built its kernel with
  `AETHERSAFHA_SETU_SELFTEST=1`, a hook that assigned `net_ip = 0x7F000001` so a setu client's
  TCP connect to the compositor could match a 4-tuple that, **before `net_src_for` (agnos
  1.56.34)**, it otherwise could not. On an ordinary boot of that era jalwa could not have
  connected at all. (`net_src_for` later fixed that defect and un-rigged clients did connect —
  QEMU `-smp 1`, 2026-08-02 — but jalwa was not among them.) Hook and script are **deleted**. The
  `setu_present.cyr` backend code is not withdrawn — only the claim that it was proven on agnos,
  and the TCP transport under it. See agnos `docs/development/planning/ipc.md` §9-§10.
- **`jlw_plib_new_empty()`** — an in-memory empty-library fallback (`src/core/db.cyr`). A
  fresh desktop with no on-disk library db (`jlw_open_library()` returns 0) now opens an
  empty library instead of faulting on a null handle at first paint.

### Changed
- **AGNOS GUI window is 800×600** (was 900×600). The AGNOS setu present copies each whole
  frame through a single 2 MB shm page (kernel `SHM_MAX_SIZE`); 900×600×4 = 2.06 MB
  overflowed it, so present failed. 800×600 = 1.92 MB fits (and sits inside the 1280-wide
  desktop). Linux/Wayland keeps the 900×600 default.
- Audio deps bumped to the two-proc mixer stack: **mishran 0.4.1** (cooperative-yield pump)
  + **vani 1.1.0** (non-blocking sink API).

### Notes
- GUI startup touches **no audio** (audio fires only on a play action), so the compositing
  path needs no mishran daemon resident.

## 1.0.0 — Rust → Cyrius port

Complete port of the 5-crate Rust workspace (frozen at `rust-old/` as the parity
oracle) to pure **Cyrius**. Every non-video subsystem is ported and green against the
oracle; the binary builds and every non-blocked subcommand runs end-to-end.

### Core (jalwa-core → `src/core`)
- Domain types, enums→int codes, Uuid/Playlist/PlayQueue/MediaItem/Library (ADR 0001: linear-scan indexes)
- DB over **patra**, playlist I/O (M3U), inotify watcher, hardware (**yukti**) + `jalwa devices`
- **Real audio scanner** — header-only WAV/FLAC/MP3 duration + FLAC-Vorbis / MP3-ID3v2 tags via **shravan** (ADR 0002)

### Playback (jalwa-playback → `src/playback`)
- **Real decode → output**: shravan `wav/flac/mp3_decode` → f64→i16 → **vani** ALSA/agnos output (not PipeWire)
- **Threaded engine** over an fnptr audio-backend seam; full transport: play/pause/resume/stop/seek/live-volume
- **DSP chain** via **dhvani**: 10-band graphic EQ + loudness normalize (per-track)
- OGG/AAC/MP4 excluded (shravan decoders broken); mid-track-live EQ + gapless deferred

### AI (jalwa-ai → `src/ai`)
- Recommendations, daimon, fingerprint scaffold (network + kernel stubbed)

### Terminal UI (jalwa-ui → `src/ui`)
- Interactive `jalwa tui` run loop over **darshana** — raw/alt-screen, poll(2) tick, hand-rolled CSI/SS3 decoder, live background playback + queue auto-advance

### Desktop GUI (jalwa-gui → `src/gui`)
- Headless-testable **draw-command IR** → **CPU rasterizer** (kashi VGA 8x16 font, UTF-8-aware, XRGB8888 wl_shm buffer) → **control layer** (action → app/engine mutation) → evdev input map
- All views: sidebar, transport, library (list + grid), now-playing, queue, equalizer, devices; interactive search text-entry; clip-stack; lettered album-art placeholder
- `jalwa gui` — a real Wayland present shell over a puka-forked sovereign client (smoke-only headless; validate on real AGNOS). CPU framebuffer path, not GPU
- Real album-art blit + mouse input backlogged

### Binary + MCP (jalwa-mcp → `src/mcp*`, `src/main.cyr`)
- `jalwa mcp` — real stdio JSON-RPC 2.0 server (8 tools), hand-rolled, no bote dep
- Full-assembly `main` with CLI dispatch (scan/play/info/search/stats/library/export/import/devices/tui/gui/mcp)

### Quality
- 35 `.tcyr` suites, 1200+ assertions, green in CI (`cyrius test`)
- Two adversarial-review passes (audio/threading/parsing; GUI draw+raster) — real bugs found + fixed

### Blocked
- **Video (P1)** — tarang + aethersafta are still Rust; video decode/surface deferred (see `docs/development/roadmap.md`)
- MPRIS export deferred (samvada is D-Bus client-only)

---

> Entries below are the **pre-port Rust history** (calendar-versioned), kept for provenance.

## 2026.3.22

Hardware device integration, full engineering backlog resolution, and audit/refactoring pass.

### Phase 7 — Hardware Media Sources (complete)
- Integrated **yukti 0.22.3** (AGNOS device abstraction layer) for USB, optical, and udev hotplug
- New `jalwa-core::hardware` module: `HardwareManager` wraps yukti with media-player-specific events
- USB auto-detect: mounted USB storage emits `UsbMounted` event, auto-adds mount point as scan path
- Optical drives: disc insert/eject detection, TOC reading (`read_toc`), tray control (`open_tray`/`close_tray`)
- Hotplug: raw udev events translated to `HardwareEvent` variants (UsbMounted, UsbRemoved, DiscInserted, DiscEjected, PlaybackDeviceRemoved, DeviceError)
- Graceful device removal: detects when a playing device is removed, stops playback and notifies UI
- `is_on_removable_device()` helper for checking file paths against mounted devices
- New CLI command: `jalwa devices` lists detected USB storage and optical drives
- New GUI view: Devices panel in sidebar with hardware notifications and device listing

### Playback engine refactoring
- `Arc<Mutex<DecodeStatus>>` replaced with `Arc<RwLock<DecodeStatus>>` — readers no longer block the decode thread
- Engine command channel changed from unbounded to `sync_channel(32)` with backpressure
- `state()` now reads from RwLock instead of stale local field
- Decode errors: skip up to 10 consecutive bad frames before stopping (was: stop immediately)
- PipeWire output: retry once on write failure before giving up (was: fail immediately)
- `smooth_gain` reset on seek to prevent normalization artifacts
- New `PrepareNextFailed(String)` event for gapless transition errors (was: silent drop)
- Paused decode thread uses `recv_timeout(1s)` instead of indefinite blocking
- Section-header comments added to the 250-line `decode_loop()` function

### Scanner + database improvements
- Scanner WalkDir capped at `max_depth(20)` to prevent symlink loop infinite traversal
- New `ScanResult` struct returns `files`, `errors`, and `dirs_walked` (was: just `Vec<ScannedFile>`)
- DB error messages include table/operation context (e.g. "prepare media_items select" instead of "prepare")
- Unknown codec fallback values now log `tracing::warn!`

### TUI improvements
- Engine errors shown in status bar as `[ERR: message]` in bold red, auto-clears after 5 seconds
- "Library is empty" help text shown when no items
- Search query input capped at 256 characters
- EQ band access via `.get()` for bounds safety

### GUI improvements
- Search results use `std::mem::take` instead of `.clone()` per frame — zero-cost move
- `no_art` HashSet clears at 1000 entries to prevent unbounded memory growth
- EQ band access via `.get().copied().unwrap_or(0.0)` for bounds safety

### MCP + DSP fixes
- Malformed JSON input now returns proper JSON-RPC `-32700` parse error response (was: silently skipped)
- `chunks_exact(4)` guarded with alignment check and `tracing::warn!` on non-aligned buffers

### Production safety
- 3 `.unwrap()` calls removed from production code (video_decode_thread, PlaybackEngine)
- PlayQueue `advance()`/`go_back()` use `.get()` instead of direct indexing
- `detect_optical_type()` correctly maps iso9660 to CdData, udf to DvdRom
- MPRIS server probes channel every 5s and shuts down cleanly when receiver drops
- `#[inline]` on trivial getters (`is_audio`, `is_video`, `current`, `len`, `is_empty`, `progress`)

### Testing
- 411 tests (was 337), +74 new tests (+22%)
- 7 new integration tests in `tests/integration.rs` (hardware lifecycle, library persistence, playlist I/O)
- 6 new playlist_io tests (roundtrip, empty, comments, nonexistent, creates file, empty playlist)
- 27 unit tests in `hardware.rs`
- Tests for TUI error display, search cap, MPRIS shutdown, optical detection, DSP alignment

### Benchmarks
- 18 benchmarks across 4 suites (was 6 across 2)
- New `benches/hardware.rs`: event processing, device lookup, removable device check, display formatting
- New `benches/video.rs`: frame creation, clone, RGB conversion at 720p and 1080p

### Infrastructure
- `VERSION` bumped to 2026.3.22
- `Makefile` expanded: audit, deny, coverage, doc targets; `check` = fmt + clippy + test + audit
- `scripts/bench-history.sh`: CSV benchmark tracking + 3-point trend markdown generation
- `scripts/version-bump.sh`: version sync across workspace
- Engineering backlog from 2026-03-19 audit: 23 of 25 items resolved, completed items removed from roadmap
- Phase 7 items removed from roadmap (complete)

## 2026.3.19

Tarang crates.io migration, aarch64 build fix, and full security/performance audit.

### Tarang crates.io migration
- Replaced 5 git-pinned subcrate dependencies (`tarang-core`, `tarang-demux`, `tarang-audio`, `tarang-video`, `tarang-ai` from `github.com/MacCracken/tarang` tag `2026.3.16-1`) with a single `tarang = "0.19.3"` from crates.io
- Tarang is now an optional feature (`tarang`) included in `default` — build with `--no-default-features` to compile without it
- Feature propagates through workspace: `jalwa/tarang` enables `jalwa-core/tarang`, `jalwa-playback/tarang`, `jalwa-ai/tarang`, `jalwa-ui/tarang`
- Updated all import paths from subcrate style (`tarang_core::`, `tarang_audio::`, `tarang_ai::`) to umbrella module style (`tarang::core::`, `tarang::audio::`, `tarang::ai::`)
- Adapted to published API: `MediaInfo::audio_streams()` returns an iterator (`.next()`) instead of a slice (`.first()`)

### aarch64 build fix
- Gated tarang usage behind `cfg(feature = "tarang")` across all crates — aarch64 release builds with `--no-default-features` now compile cleanly
- Defined fallback `ContainerFormat`, `AudioCodec`, `VideoCodec` enums (with `Display`) when tarang feature is disabled
- Gated `scanner`, `fingerprint`, `decode_loop`, DSP functions, and `MediaItem::from_probe` behind feature flag
- Added stub `open`/`play`/`scan`/`info` implementations that return helpful errors when tarang is unavailable

### Security hardening
- **MCP mutex safety**: Replaced all `.lock().unwrap()` in MCP tool functions with error-returning match — prevents server crash on poisoned mutex
- **MCP path validation**: Added `validate_path()` with `canonicalize()` for all file/directory inputs from MCP clients — prevents path traversal
- **API key redaction**: Manual `Debug` impls on `DaimonConfig` and `HooshConfig` redact `api_key` as `[REDACTED]` — prevents credential leakage in logs
- **Safe JSON access**: Replaced unsafe `result["content"][0]["text"]` array indexing in daimon.rs with `.get()` chains — prevents panic on malformed API responses
- **Album art size limits**: Scanner rejects embedded art >5MB; GUI rejects art images >2048×2048 before RGBA conversion — prevents memory exhaustion from malformed media

### Performance
- **O(1) library lookups**: Added `HashMap<Uuid, usize>` and `HashMap<PathBuf, usize>` indexes to `Library` — `find_by_id` and `find_by_path` are now O(1) instead of O(n)
- **Audio buffer reuse**: Added reusable scratch buffer to `Equalizer`; new `apply_volume_in_place` avoids allocating a new `AudioBuffer` per decode loop iteration
- **Parallel fingerprinting**: `find_similar_local` now uses `rayon::par_iter()` for concurrent fingerprint computation across library items
- **MCP response pagination**: Library list capped at 200 items, search results at 100 — prevents multi-MB JSON responses

### Data integrity
- **SQLite transactions**: `save_playlist` and `delete_item` now wrapped in BEGIN/COMMIT/ROLLBACK — prevents inconsistent state on crash
- **Corruption logging**: UUID parse failures and datetime parse failures in database loading now emit `tracing::warn!` with raw values instead of silently falling back

### Version bump
- All crates bumped to 2026.3.19

## 2026.3.18

Polish release: MCP stdio integration tests, GUI headless tests, library grid view, lru advisory tracking.

### MCP stdio integration tests
- Refactored `mcp::run()` to delegate to generic `run_on<R, W>()` accepting any `AsyncBufRead` + `AsyncWrite` — enables testing the full JSON-RPC loop without a real terminal
- 6 new async integration tests: `run_initialize`, `run_tools_list`, `run_tool_call_status`, `run_unknown_method`, `run_malformed_json_skipped`, `run_multiple_requests`
- Covers protocol handshake, tool listing, tool dispatch, error handling, malformed input resilience, and multi-request sequencing

### GUI headless integration tests
- Added `GuiApp::new_headless()` constructor (test-only) that bypasses MPRIS D-Bus and filesystem watcher — no display server or D-Bus daemon required
- 10 new tests using `egui::Context::default()` + `ctx.run()` for headless frame simulation
- Tests: `headless_library_view_empty`, `headless_now_playing_view`, `headless_queue_view`, `headless_equalizer_view`, `update_search_empty_query`, `update_search_filters`, `list_len_library`, `play_item_valid_index`, `play_item_invalid_index`, `view_switching`

### Library grid view
- New `LibraryViewMode` enum (`List` / `Grid`) with toggle buttons in library search bar
- Grid view renders 120x120 album art thumbnails with title/artist text in a responsive wrapping grid
- Album art loaded via existing `ArtCache` (LRU texture cache); placeholder music note for items without art
- 4-directional arrow key navigation in grid mode (left/right within row, up/down between rows)
- Click to select, double-click to play, Enter to play, A to enqueue — same bindings as list view

### ratatui lru advisory tracking (RUSTSEC-2026-0002)
- Added `deny.toml` with `cargo-deny` configuration
- `RUSTSEC-2026-0002` (lru 0.12.5 Stacked Borrows unsoundness in `IterMut`) documented and ignored pending upstream ratatui fix
- License allowlist, ban policy, and source policy configured for CI integration

### Version bump
- All crates bumped to 2026.3.18 (calendar versioning)

## 2026.3.16-1

Audio pipeline security audit, tarang upgrade, MCP fixes, fingerprint integration, test coverage push.

### Security & Correctness (audit: 2 HIGH, 3 MEDIUM, 2 LOW)

#### HIGH severity
- **jalwa-playback/dsp.rs**: Unsafe `from_raw_parts` cast from `*const u8` → `*const f32` without alignment check (UB on unaligned `Bytes`) — replaced with `bytemuck::try_cast_slice` + fallback copy via `buf_to_f32_safe()`
- **jalwa-playback/decode_thread.rs**: `apply_volume` same alignment UB — now uses `bytemuck::cast_slice`
- **jalwa-ai/fingerprint.rs**: Decoded audio blindly cast to F32 regardless of actual sample format — added `decode_samples_to_f32()` with I16/I32/F32 dispatch

#### MEDIUM severity
- **jalwa-playback/decode_thread.rs**: EQ biquad state not reset on seek or track change — click/pop transients at seek points. Now calls `equalizer.reset()` on Seek command and gapless transition
- **jalwa-playback/dsp.rs**: EQ hardcoded to 2 channels — channels 3+ passed through unfiltered. Expanded state to `MAX_EQ_CHANNELS = 8`
- **jalwa-playback/decode_thread.rs**: Resample/channel-mix errors silently passed wrong-format buffers to PipeWire — now skips buffer and sends error event instead of outputting at wrong rate/channel count

#### LOW severity
- **jalwa-playback/decode_thread.rs**: Per-buffer normalization gain caused pumping/breathing — added exponential moving average smoothing (fast attack 0.3, slow release 0.05)
- **jalwa-playback/decode_thread.rs**: Volume unity check used `f32::EPSILON` (~1.19e-7) — widened to `1e-4` to avoid unnecessary per-sample multiply from float drift after repeated UI adjustments

### Tarang upgrade: 2026.3.16 → 2026.3.16-1
- Picks up 26 upstream security fixes (18 HIGH, 8 MEDIUM) including: MP3 magic byte panic, `bytes_to_f32` assert panics, unsafe alignment in PipeWire output, NaN panics, MP4 OOM on size-0 boxes, dav1d plane slicing
- Lock-free PipeWire SPSC ring buffer (replaces sleep-based loop)
- openh264 0.6 → 0.9 (fixes RUSTSEC-2025-0008 heap overflow)
- libvpx-sys → env-libvpx-sys 5.1 (eliminates RUSTSEC-2023-0018, RUSTSEC-2018-0017)
- 110+ new upstream tests (200 → 310)

### MCP server fixes
- `jalwa_play`, `jalwa_pause`, `jalwa_status` now use shared `Arc<Mutex<PlaybackEngine>>` — no longer create throwaway engines per call
- `jalwa_pause` actually calls `engine.pause()` and returns real playback status
- `jalwa_status` polls events and returns live engine state
- `jalwa_queue list` reports currently playing track from shared engine
- `jalwa_queue clear` stops playback via shared engine

### Local audio fingerprinting (jalwa-ai)
- New `fingerprint.rs` module: `fingerprint_file()` and `find_similar_local()`
- Decodes first 30s of audio via tarang, downmixes to mono, computes Chromaprint-style hash
- `find_similar_local()` compares seed file against all library items by Hamming distance
- Format-aware: handles I16, I32, F32 decoded buffers correctly
- Dependencies added: `tarang-audio`, `bytes`, `bytemuck`

### Test coverage: 235 tests (was 167)
- **widgets.rs** +14: TestBackend rendering for Library, NowPlaying, Queue, Equalizer views, status bar, keybinds, search mode
- **tui.rs** +28: `handle_normal_input` (quit, tab, nav, volume, mute, search, repeat, shuffle, enqueue, EQ, normalize, delete, clear), `handle_search_input` (type, backspace, escape, enter, nav), `handle_mpris_command` (all 7 MPRIS command variants)
- **decode_thread.rs** +8: play-to-end integration, stop command, volume command, nonexistent file, pause/resume, defaults, debug/clone
- **fingerprint.rs** +3: serialization, nonexistent file, empty library

### Refactoring
- **Shared test fixtures**: Consolidated 5 copies of `make_item()` and 3 copies of `make_test_wav()` into `jalwa_core::test_fixtures` module, used by all crate test suites
- **MCP tool handlers**: Extracted 254-line `handle_tool_call()` into 8 focused functions (`tool_play`, `tool_pause`, `tool_status`, `tool_search`, `tool_recommend`, `tool_queue`, `tool_library`, `tool_playlist`) + `mcp_ok()`/`mcp_err()` response helpers
- **Dead code removed**: `VectorSearchResponse`, `VectorSearchResult` structs and unused `Context` import from `daimon.rs`
- Zero compiler warnings workspace-wide

### Dependencies added
- `bytemuck = "1"` (features: derive) — safe transmute for audio buffer alignment

### Roadmap updates
- Test coverage tiers 1-3 marked complete
- Phase 8 audio fingerprinting marked done
- Phase 6 (Video) annotated as prerequisites-met, planned not started

## 2026.3.16

### Audio Gap Closure

**MPRIS2 D-Bus Media Key Support**
- Hardware media keys: play/pause, next, previous, stop via D-Bus
- Desktop integration: visible to KDE/GNOME/Sway media controls
- MPRIS2 Player interface: PlayPause, Play, Pause, Stop, Next, Previous, Seek, Volume
- Runs on dedicated background thread, non-blocking

**Play Count Tracking**
- Wired into TUI: play count increments on track finish and gapless transition
- Persists to SQLite via `PersistentLibrary::update_play_count()`
- Tracks `last_played` timestamp for recently-played queries

**File Watcher (Auto-Rescan)**
- `LibraryWatcher` now wired into TUI event loop
- New media files in library directories auto-added on creation
- Removed files auto-cleaned from library
- Filters to media extensions only (no false triggers on non-audio files)

**EQ Presets**
- 9 named presets: Rock, Pop, Jazz, Classical, Bass, Treble, Vocal, Electronic, Acoustic
- `Enter` in EQ view cycles through presets
- `EqSettings::preset("rock")` API for programmatic access
- `EqSettings::preset_names()` lists all available presets
- All presets validated to ±12 dB range

### Audio Polish (Phase 5)

**Volume Normalization / ReplayGain**
- Loudness analysis: RMS + peak measurement per buffer
- Normalization gain computation targeting -18 dBFS reference level
- Peak limiter prevents clipping when applying positive gain
- Gain clamped to 0.1x–10x range for safety

**10-Band Graphic Equalizer**
- ISO standard center frequencies: 31, 62, 125, 250, 500, 1k, 2k, 4k, 8k, 16k Hz
- Peaking EQ biquad filters with configurable ±12 dB gain per band
- Per-channel filter state (stereo-aware)
- DSP chain: decode → resample → mix → EQ → normalize → volume → output

**Album Art Extraction**
- `MediaItem` carries `art_mime` and `art_data` fields
- Scanner extracts embedded album art via lofty (prefers CoverFront)
- Supports JPEG, PNG from ID3v2, Vorbis Comment, MP4 atoms

**File Watcher (inotify)**
- `LibraryWatcher` monitors directories for create/modify/remove events
- Cross-platform via `notify` crate

**Testing**
- 146 tests across workspace (46.6% line coverage)

### MVP Release

**Audio Playback (MVP-1)**
- Decode thread with `FileDecoder` → resample → channel mix → volume → PipeWire output
- Channel-based engine commands: Play, Pause, Resume, Stop, Seek, Volume, Mute
- Engine events: StateChanged, PositionUpdate, TrackFinished, NearEnd, TrackChanged, Error
- Real-time position tracking via shared decode status
- `jalwa play <file>` produces audible sound through PipeWire with Ctrl+C handling

**Library Management (MVP-2)**
- Directory scanner: recursive walk, extension filtering, tarang probe + lofty tag extraction
- SQLite persistence: media_items, playlists, playlist_items, scan_paths tables
- PersistentLibrary wrapper: write-through to both in-memory Library and SQLite
- M3U playlist import/export
- CLI: `jalwa scan`, `jalwa library`, `jalwa search`, `jalwa stats`, `jalwa export`, `jalwa import`
- MCP `jalwa_recommend` now returns actual AI-scored recommendations from library

**Interactive TUI (MVP-3)**
- ratatui + crossterm terminal UI launched via `jalwa` (default) or `jalwa tui`
- Four views: Library, Now Playing, Queue, Equalizer (Tab to cycle)
- Library browser with live search filtering (/ to search, Esc to cancel)
- Playback controls: Space (play/pause), Left/Right (seek ±10s), +/- (volume), m (mute)
- Queue management: a (enqueue), d (remove), c (clear), n/p (next/prev), r (repeat), s (shuffle)
- EQ controls: e (toggle/open), Left/Right (adjust band), Enter (cycle presets), N (normalize)

**Gapless Playback (MVP-4)**
- PrepareNext command pre-opens next decoder in decode thread
- NearEnd event fired with <2s remaining for pre-buffering
- Seamless decoder swap on EndOfStream without closing audio output
- Queue-driven auto-advance with gapless transitions

**Bug Fixes**
- Fixed FK constraint order in playlist deletion (children before parent)

### Initial Scaffold

- Core types: media library, playlists, play queue, playback state, search
- Playback engine: tarang-based decode, open/play/pause/stop/seek/volume
- UI layer: TUI status bar, progress bar, queue summary, library browser
- AI features: recommendations (artist/album/tag/duration matching), smart playlists, library insights
- CLI: play, info, search, stats, mcp subcommands
- MCP server: 5 tools (jalwa_play, jalwa_pause, jalwa_status, jalwa_search, jalwa_recommend)
