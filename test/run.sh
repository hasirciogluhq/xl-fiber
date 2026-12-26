#!/usr/bin/env bash
# The tests at -O0, -O2 and -O3, one file at a time because they measure time, then the examples: those that end by themselves run.
set -u
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail=0

xl pkg install || exit 1
for opt in -O0 -O2 -O3; do
  echo "== xl test $opt"
  timeout 600 xl test -j 1 "$opt" || fail=1
done
for src in examples/*.xl; do
  name=$(basename "$src" .xl)
  xl build "$src" -o "$work/$name.exe"; ok=$?
  case $name in
    echo) ;;                                            # a server: built only
    *) [ $ok = 0 ] && { timeout 60 "$work/$name.exe" >"$work/log" 2>&1 || { ok=1; cat "$work/log"; }; } ;;
  esac
  if [ $ok = 0 ]; then echo "ok   [$src]"; else echo "FAIL [$src]"; fail=1; fi
done
exit $fail
