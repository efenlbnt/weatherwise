#!/usr/bin/env bash
# Line coverage from coverage/lcov.info, ignoring generated files.
# Usage: tool/coverage.sh [threshold]
#   Run `flutter test --coverage --exclude-tags golden` first.
#   Exits 1 if the total is below [threshold] (percent) or if
#   lib/features/outfit/domain/ is not at 100%.
set -euo pipefail

threshold="${1:-0}"
lcov="coverage/lcov.info"
domain_path="lib/features/outfit/domain/"

if [ ! -f "$lcov" ]; then
  echo "$lcov not found; run: flutter test --coverage --exclude-tags golden" >&2
  exit 2
fi

awk -v threshold="$threshold" -v domain="$domain_path" '
function skip(f) {
  return f ~ /\.g\.dart$/ || f ~ /\.freezed\.dart$/ || f ~ /^lib\/l10n\/generated\//
}
/^SF:/ { file = substr($0, 4); next }
/^DA:/ {
  if (skip(file)) next
  split(substr($0, 4), p, ",")
  found[file]++
  total_found++
  if (p[2] + 0 > 0) { hit[file]++; total_hit++ }
  if (index(file, domain) == 1) { dfound++; if (p[2] + 0 > 0) dhit++ }
  next
}
END {
  for (f in found) printf "%6.1f%%  %4d/%-4d  %s\n", 100 * hit[f] / found[f], hit[f], found[f], f | "sort -n"
  close("sort -n")
  if (total_found == 0) { print "no coverage data"; exit 2 }
  pct = 100 * total_hit / total_found
  printf "\nTotal: %.2f%% (%d/%d lines)\n", pct, total_hit, total_found
  if (dfound > 0) printf "Outfit domain: %.2f%% (%d/%d lines)\n", 100 * dhit / dfound, dhit, dfound
  status = 0
  if (dfound == 0 || dhit != dfound) { print "FAIL: " domain " must be 100%"; status = 1 }
  if (pct < threshold) { printf "FAIL: total %.2f%% is below threshold %s%%\n", pct, threshold; status = 1 }
  exit status
}' "$lcov"
