# Security Policy

## Scope

jalwa is a media player written in Cyrius. It reads local media files, keeps a library file, plays sound, opens a window
or a terminal screen, and can serve MCP on its standard input and output. It opens no connection to the network: the
only sockets are local, to the mishran mixer on `127.0.0.1:7701` and to the desktop.

## Attack surface

| Area | Risk | What is done about it |
|------|------|------------|
| Media files | A damaged or hostile file meets a decoder or a tag reader | Decoding is shravan's, fuzzed there. jalwa's own readers (WAV header, FLAC and ID3v2 pictures, Ogg first page) check each length against the bytes they have. A decoded sample that is no number, infinite, or absurdly large is read as 0 |
| Cover art | A small image that unpacks to a huge one | chitra limits what a header may ask for; jalwa keeps no cover over 2048 x 2048 |
| Memory | A long track, or many | ⚠ A track is decoded whole and its samples are not given back (see the roadmap). A very long file can use up the memory there is |
| Library file | Text from tags in SQL | Every value is bound to a placeholder. The file (patra) is created readable by its owner only |
| MCP server | Malformed JSON-RPC on standard input | A line is read up to 65,535 bytes. Whoever writes to that input can play and scan any path the user can read |
| Scanning | Links that lead in a circle | Links are followed, but never to a directory above them, and no deeper than 20 levels |

## Supported versions

The latest release.

## Reporting a vulnerability

Please report security issues to **security@agnos.dev**.

- You will receive acknowledgement within 48 hours
- We follow a 90-day coordinated disclosure timeline
- Please do not open public issues for security vulnerabilities
