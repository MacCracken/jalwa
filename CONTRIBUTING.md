# Contributing to jalwa

Thank you for your interest in contributing to jalwa.

## Development workflow

1. Fork and clone the repository
2. Create a feature branch from `main`
3. Make your changes, with a test for each
4. Run what CI runs (below)
5. Open a pull request

## Prerequisites

- The [Cyrius](https://github.com/MacCracken/cyrius) toolchain, at the version `cyrius.cyml` names (`cyrius = "…"`)
- To hear something: a sound card ALSA knows, or a running `mishrand`
- For the GUI: a Wayland desktop, or aethersafha

## What CI runs

```sh
cyrius deps                                              # resolve the dependencies into lib/
./scripts/check-notices.sh                               # LICENSE-THIRD-PARTY is that of the shravan in lib/
cyrius build src/main.cyr build/jalwa                    # Linux
cyrius build --agnos src/main.cyr build/jalwa-agnos      # AGNOS
sh scripts/check-raw-syscalls.sh                         # no system calls by number
cyrius test                                              # every tests/*.tcyr
```

## Code

- [`CLAUDE.md`](CLAUDE.md) has the rules of the port, and [`docs/architecture.md`](docs/architecture.md) the module map
- `rust-old/` is the frozen Rust original: compare with it, never change it
- Never change files in `lib/`: they are vendored copies
- Every symbol starts with `jlw_`, `Jlw` or `JLW_`

## Tests

Each module has a suite in `tests/`. A suite needs no sound card, no compositor and no network, and leaves nothing
behind in `/tmp`.

## Commits

- Use conventional-style messages
- One logical change per commit

## License

By contributing, you agree that your contributions will be licensed under AGPL-3.0-only (version 3 of the License only).
