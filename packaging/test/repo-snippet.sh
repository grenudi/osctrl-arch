#!/usr/bin/env bash
# The README's repo-pacman snippet, run as written on a clean Arch system against the live repository
# (the conveyor's verify job): it installs the newest release, and a system update leaves it there.
#
# usage: repo-snippet.sh
# env:   SNIPPET_REF  git ref whose README to test (default: main)
set -euo pipefail
repo=grenudi/osctrl-arch; ref="${SNIPPET_REF:-main}"
work="$(mktemp -d)"; cd "$work"
fail() { echo "FAIL: $*" >&2; exit 1; }
ok() { echo "  ok  $*"; }

latest="$(curl -fsS "https://api.github.com/repos/$repo/releases/latest" | grep -o '"tag_name": *"v[^"]*"' | grep -o 'v[^"]*' | sed 's/^v//')"
echo "newest release: $latest"

for _ in $(seq 1 30); do curl -fsS -o /dev/null https://grenudi.github.io/osctrl-arch/key.asc && break; sleep 10; done
curl -fsSL "https://raw.githubusercontent.com/$repo/$ref/README.md" -o README.md
snippet="$(awk -v id="repo-pacman" '
  $0 == "<!-- snippet:" id " -->" { want = 1; next }
  want && /^```/ { if (inblock) exit; inblock = 1; next }
  inblock { print }' README.md)"
[ -n "$snippet" ] || fail "no snippet marked repo-pacman in the README at $ref"

have() { pacman -Q osctrl 2>/dev/null | awk '{print $2}' || true; }

out="$(bash -euo pipefail -c "$snippet" < <(yes) 2>&1)" || { echo "$out" | tail -25 >&2; fail "the snippet failed"; }
[ "$(have)" = "$latest" ] || { echo "$out" | tail -15 >&2; fail "after the snippet expected $latest, got '$(have)'"; }
ok "the snippet installs osctrl $latest from the repository"

pacman -Si osctrl | grep -q "^Repository *: osctrl-arch" || fail "osctrl does not come from the osctrl-arch repository"
pacman -Syu --noconfirm >/dev/null 2>&1
[ "$(have)" = "$latest" ] || fail "a system update changed the version: '$(have)'"
ok "a system update (pacman -Syu) leaves it at $latest, from the osctrl-arch repository"
echo "PASS: the README's pacman repository snippet"
