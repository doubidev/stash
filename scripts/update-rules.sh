#!/usr/bin/env bash
# Refresh the vendored rule sets under rules/ from their upstream sources.
#
# This repository only carries the Stash (Clash-format) rule sets. The Surge
# rule sets live in https://github.com/doubidev/surge.
#
# Usage:
#   bash scripts/update-rules.sh            # fetch, show what changed
#   bash scripts/update-rules.sh --apply    # fetch and overwrite rules/
#   bash scripts/update-rules.sh --check    # verify rules/ is in sync (CI)
#
# Hand-maintained files (MANUAL below) are never downloaded, but they are
# recorded in rules/SOURCES.lock too, so --check catches accidental edits.
# Use --relock to re-record their hashes after an intentional edit.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RULES="$ROOT/rules"
LOCK="$RULES/SOURCES.lock"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# target path in repo | upstream URL
MAP=(
  "cn-domain.txt|https://raw.githubusercontent.com/Loyalsoldier/surge-rules/release/direct.txt"
  "apple-domain.txt|https://raw.githubusercontent.com/Loyalsoldier/surge-rules/release/apple.txt"
  "advertising.txt|https://raw.githubusercontent.com/Loyalsoldier/surge-rules/release/reject.txt"
  "lan-cidr.yaml|https://raw.githubusercontent.com/Loyalsoldier/clash-rules/release/lancidr.txt"
  "cn-cidr.txt|https://cdn.jsdelivr.net/gh/17mon/china_ip_list@master/china_ip_list.txt"
)

MODE="${1:-diff}"

# Files maintained by hand. They are NOT downloaded, but they DO belong in
# SOURCES.lock so the CI check catches accidental edits.
MANUAL=(
  "muse-domain.txt"
)

fetch() {
  local url="$1" out="$2"
  mkdir -p "$(dirname "$out")"
  curl -fsSL --retry 3 --max-time 120 "$url" -o "$out"
}

case "$MODE" in
  --check)
    python3 - "$RULES" "$LOCK" <<'PY'
import sys, hashlib, pathlib
rules, lock = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
if not lock.exists():
    sys.exit('rules/SOURCES.lock is missing')
pairs = [l.split('  ', 1) for l in lock.read_text().splitlines() if l.strip()]
bad = []
for h, rel in pairs:
    p = rules / rel
    if not p.exists():
        bad.append(f'{rel}: missing'); continue
    got = hashlib.sha256(p.read_bytes()).hexdigest()
    if got != h:
        bad.append(f'{rel}: sha256 mismatch')
    if p.stat().st_size == 0:
        bad.append(f'{rel}: empty')
if bad:
    sys.exit('rule files out of sync with SOURCES.lock:\n  ' + '\n  '.join(bad))
print(f'rules OK: {len(pairs)} files match SOURCES.lock')
PY
    ;;
  --apply)
    for entry in "${MAP[@]}"; do
      rel="${entry%%|*}"; url="${entry##*|}"
      fetch "$url" "$TMP/$rel"
      mkdir -p "$RULES/$(dirname "$rel")"
      [ -s "$TMP/$rel" ] || { echo "empty download: $url" >&2; exit 1; }
      if cmp -s "$TMP/$rel" "$RULES/$rel"; then
        echo "unchanged  $rel"
      else
        echo "updated    $rel"
        cp "$TMP/$rel" "$RULES/$rel"
      fi
    done
    ( cd "$RULES" && find . -type f ! -name SOURCES.lock | sort | xargs sha256sum | sed 's#  \./#  #' ) > "$LOCK"
    echo "wrote $LOCK"
    ;;
  --relock)
    python3 - "$RULES" "$LOCK" "${MANUAL[@]}" <<'PY'
import sys, hashlib, pathlib
rules, lock = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
manual = sys.argv[3:]
lines = [l for l in lock.read_text().splitlines() if l.strip()]
keep = [l for l in lines if l.split('  ', 1)[1] not in manual]
for rel in manual:
    p = rules / rel
    if not p.exists():
        sys.exit(f'{rel}: missing, cannot relock')
    keep.append(f'{hashlib.sha256(p.read_bytes()).hexdigest()}  {rel}')
keep.sort(key=lambda l: l.split('  ', 1)[1])
lock.write_text('\n'.join(keep) + '\n')
print(f'relocked {len(manual)} manual files')
PY
    ;;
  *)
    for entry in "${MAP[@]}"; do
      rel="${entry%%|*}"; url="${entry##*|}"
      fetch "$url" "$TMP/$rel"
      if cmp -s "$TMP/$rel" "$RULES/$rel"; then
        echo "unchanged  $rel"
      else
        echo "would change $rel ($(wc -c < "$RULES/$rel" 2>/dev/null || echo 0) -> $(wc -c < "$TMP/$rel") bytes)"
      fi
    done
    echo "(dry run; use --apply to write)"
    ;;
esac
