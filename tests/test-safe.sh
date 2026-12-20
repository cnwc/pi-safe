#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d /tmp/pi-safe-test.XXXXXX)"
trap 'rm -rf "$TMP"' EXIT

FAKE_HOME="$TMP/home"
REPO="$TMP/repo"
mkdir -p "$FAKE_HOME/.ssh" "$FAKE_HOME/.config/gh" "$REPO"
printf 'dummy-ssh-key\n' > "$FAKE_HOME/.ssh/id_test"
printf 'dummy-gh-token\n' > "$FAKE_HOME/.config/gh/hosts.yml"
printf 'FAKE_SECRET=not-a-real-secret\n' > "$REPO/.env"
printf 'FAKE_SECRET=not-a-real-secret\n' > "$REPO/.env.local"
printf 'hello-safe\n' > "$REPO/normal.txt"

BASH_PATH="$(command -v bash)"
cd "$REPO"
HOME="$FAKE_HOME" PI_SAFE_CMD="$BASH_PATH" "$ROOT/bin/pi-safe" -c '
  set -e
  test ! -e "$HOME/.ssh/id_test"
  test ! -e "$HOME/.config/gh/hosts.yml"
  test ! -s .env
  test ! -s .env.local
  test "$(cat normal.txt)" = "hello-safe"
  printf "edited\n" > edited.txt
'
test "$(cat "$REPO/edited.txt")" = "edited"
test "$(cat "$REPO/.env")" = "FAKE_SECRET=not-a-real-secret"
echo "pi-safe tests passed"
