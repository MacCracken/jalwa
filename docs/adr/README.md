# Architecture Decision Records

Decisions about jalwa — what we chose, the context, and the consequences we accept. Use these when a future reader would reasonably ask *"why did we do it this way?"*

## Conventions

- **Filename**: `NNNN-kebab-case-title.md`, zero-padded to four digits. Never renumber.
- **One decision per ADR.** If a decision supersedes a prior one, add a new ADR and set the old one's status to `Superseded by NNNN`.
- **Status lifecycle**: `Proposed` → `Accepted` → (optionally) `Superseded` or `Deprecated`.
- Use [`template.md`](template.md) as the starting point.

## ADR vs. architecture note vs. guide

| Kind | Lives in | Answers |
|---|---|---|
| ADR | `docs/adr/` | *Why did we choose X over Y?* |
| Architecture note | `docs/architecture/` | *What non-obvious constraint is true about the code?* |
| Guide | `docs/guides/` | *How do I do X?* |

## Index

- [0001 — Linear-scan library indexes](001-linear-scan-library-indexes.md)
- [0002 — Audio probe/tags via shravan (tarang is video-only); album art dropped](002-audio-probe-via-shravan-no-album-art.md)
- [0003 — Visual-language redesign: deep-void palette + three selectable dark themes](003-visual-language-redesign.md)
- [0004 — Real album art: extract from tags, decode via chitra, blit (reverses 0002's art drop)](004-real-album-art-via-chitra.md)
- [0005 — A damaged sample costs itself, and a buffer dhvani refuses keeps its sound](005-damaged-samples-and-refused-buffers.md)
