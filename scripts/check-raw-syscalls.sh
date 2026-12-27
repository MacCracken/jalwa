#!/bin/sh
# check-raw-syscalls.sh -- no system call by number in code that also runs on AGNOS.
#
# AGNOS numbers its system calls differently from Linux: 0 is exit there, 7 is open and 83 a
# GPU dispatch. A number written by hand compiles without a word for both and calls something
# else on one of them, so the sources use the stdlib's names (sys_read, xmkdir_p,
# fd_wait_ready, ...), which each target defines for itself.
#
# src/gui/wayland.cyr is left out: src/main.cyr includes it on Linux only.
# Exits 1 and prints the lines when it finds one.
set -eu
cd "$(dirname "$0")/.."

for dir in src programs tests; do
    [ -d "$dir" ] || { echo "check-raw-syscalls: no $dir/ here"; exit 1; }
done
hits=$(grep -rnE 'syscall\([[:space:]]*(0x)?[0-9]' src programs tests | grep -v '^src/gui/wayland\.cyr:' || true)
if [ -n "$hits" ]; then
    echo "$hits"
    echo "check-raw-syscalls: use the stdlib's name instead of a number (see the top of $0)"
    exit 1
fi
echo "check-raw-syscalls: ok"
