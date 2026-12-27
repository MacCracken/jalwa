# 0005 — A damaged sample costs itself, and a buffer dhvani refuses keeps its sound

**Status**: Accepted
**Date**: 2026-12-26

## Context

The Rust version ran the equalizer and the normalizer on each decoded block. The port decodes the
whole track first and hands it over in one piece, so what cost a block there costs the track here:

- **Samples that are no sound.** A WAV of 64-bit floats can hold a NaN or an infinity, and shravan
  hands both on. (In 32-bit files it reads them as 0.) With the equalizer on, all from that sample to
  the end was silent. With the normalizer on, one NaN silenced the whole track. A finite sample can be
  as bad: after one of 1e300, the 31 Hz band rang at full scale to the end of the test file, half a
  second later.
- **Buffers dhvani refuses.** `jlw_dsp_to_dhvani` made an empty buffer of a refusal, as `to_dhvani` did
  in Rust. dhvani refuses a buffer over 768 kHz, and one that ends in a part of a frame. A stereo WAV
  whose download or recording broke off can end so, and with the equalizer on it played nothing at all.

## Decision

- **`jlw_audio_mend` goes over what every decoder gives, once.** A sample that is not a number, is
  infinite, or is 2^32 or more in size is read as 0. A last frame that is cut off is dropped.
- **When dhvani refuses a buffer, or there is no memory for the copy, the sound stays as it is**: no
  equalizer or no normalizer, but the track is heard.

2^32 is above the usual ways of writing audio as floats: ±1.0, and integers of up to 32 bits written as
floats, which reach 2^31. The test looks at the exponent alone, and takes in NaN and infinity.

## Consequences

- **Positive** — one bad sample is one sample of silence. A file that breaks off plays with the
  equalizer as it does without.
- **Negative** — this leaves the Rust version, whose DSP had no check for such samples and made silence
  of a refused buffer. Decoding goes over the samples once more.
- **Neutral** — a decoder that works block by block (see the roadmap) has to keep both rules.

## Alternatives considered

- **A check in each DSP function** — rejected: there are three loops to guard, and the next user of the
  samples would need a fourth. The decoder's end is the one place all samples pass.
- **Only NaN and infinity** — rejected: 1e300 is finite, and does as much harm behind a filter.
- **Leave it to dhvani** — its 2.11.6 answers a gain of 1 for a track with a NaN in it, which repairs
  the normalizer's case and not the equalizer's.
