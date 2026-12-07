#!/usr/bin/env bash
# The package, proven end to end in a clean Arch container with systemd running, the way the README
# says to use it: install with osquery, `systemctl enable --now osctrl.target`, the admin user, then
# osqueryd enrolled and one on-demand query answered; undo with `systemctl disable --now osctrl.target`;
# init again over the kept data; uninstall.
#
# usage, inside a container booted with systemd:
#   id=$(docker run -d --privileged --cgroupns=private --tmpfs /run --tmpfs /tmp \
#          -v "$PWD/packaging/test:/t:ro" -v "$PWD/out:/p:ro" archlinux:latest /usr/lib/systemd/systemd)
#   docker exec "$id" bash /t/smoke.sh /p/osctrl-*.pkg.tar.zst
set -euo pipefail
pkg="$1"
fail() {
  echo "FAIL: $*" >&2
  systemctl --no-pager list-dependencies osctrl.target >&2 || true
  journalctl --no-pager -n 80 -u 'osctrl*' >&2 || true
  exit 1
}
ok() { echo "  ok  $*"; }
# wait up to N seconds for a command to succeed
until_ok() { local n="$1"; shift; for _ in $(seq "$n"); do "$@" >/dev/null 2>&1 && return 0; sleep 1; done; return 1; }
active() { for u in "$@"; do systemctl is-active -q "$u" || return 1; done; }
inactive() { for u in "$@"; do ! systemctl is-active -q "$u" || return 1; done; }
services=(osctrl-tls osctrl-api osctrl-web osctrl-osqueryd)

systemctl is-system-running --wait >/dev/null || true
pacman -Syu --noconfirm --needed osquery sudo >/dev/null
pacman -U --noconfirm "$pkg" >/dev/null
id osctrl >/dev/null || fail "the package made no osctrl user"
ok "installed $(pacman -Q osctrl) with $(pacman -Q osquery)"

# README: init
systemctl enable --now osctrl.target || fail "osctrl.target did not start"
active osctrl.target postgresql valkey "${services[@]}" || fail "not everything is active"
test "$(stat -c '%U %a' /etc/osctrl/jwt.env)" = "root 600" || fail "jwt.env not root 600"
test "$(stat -c '%U %a' /etc/osctrl/tls/osctrl.key)" = "osctrl 600" || fail "TLS key not osctrl 600"
test "$(stat -c '%U %a' /run/osctrl-enroll/osctrl.secret)" = "osctrl 600" || fail "enroll secret not osctrl 600"
grep -q '^--tls_hostname=localhost:8443' /run/osctrl-enroll/osquery.flags || fail "osquery.flags does not point at localhost:8443"
until_ok 20 curl -fsSk https://127.0.0.1:8444/ || fail "the web UI did not answer"
ok "osctrl.target: database, keys, schema, environment, enrollment, services and osqueryd active"

sudo -u osctrl osctrl-cli-db user add --admin --username admin --fullname admin --environment local --password "$(openssl rand -hex 16)" >/dev/null
ok "admin user"

host="$(cat /proc/sys/kernel/hostname)"
enrolled() { sudo -u postgres psql -d osctrl -Atc "SELECT count(*) FROM osquery_nodes WHERE hostname = '$host'" | grep -qx 1; }
until_ok 120 enrolled || fail "osqueryd did not enroll"
uuid="$(sudo -u postgres psql -d osctrl -Atc "SELECT uuid FROM osquery_nodes WHERE hostname = '$host'")"
ok "osqueryd enrolled as $host ($uuid)"

sudo -u osctrl osctrl-cli-db query run --env local --uuid "$uuid" --query "SELECT version FROM osquery_info;" >/dev/null || fail "osctrl-cli could not start the query"
answered() { sudo -u postgres psql -d osctrl -Atc "SELECT count(*) FROM distributed_queries WHERE executions > 0" | grep -qv '^0$'; }
# osctrl-cli --db does not clear osctrl-tls's cached "no query pending" (2 minutes); the web UI and API do
until_ok 240 answered || fail "the on-demand query was not answered"
ok "the on-demand query was answered"

# README: undo
systemctl disable --now osctrl.target
# disable --now returns once the target is stopped; its services stop right after
until_ok 30 inactive osctrl.target "${services[@]}" || fail "something of osctrl is still running"
test ! -e /run/osctrl-enroll || fail "/run/osctrl-enroll was left behind"
! systemctl is-enabled -q osctrl.target || fail "osctrl.target still enabled"
active postgresql || fail "undo stopped postgresql"
ok "undo: osctrl services and osqueryd stopped, enrollment files gone, postgresql untouched"

# init again over the kept data: the environment step is skipped, the rest comes back
systemctl enable --now osctrl.target || fail "osctrl.target did not start a second time"
active "${services[@]}" || fail "not everything is active the second time"
journalctl --no-pager -u osctrl-env | grep -q "Skipped due to 'exec-condition'" || fail "osctrl-env did not skip the existing environment"
ok "init again: the existing environment kept, everything active"

systemctl disable --now osctrl.target
pacman -Rns --noconfirm osctrl >/dev/null || fail "pacman -Rns osctrl failed"
test ! -e /usr/lib/systemd/system/osctrl.target || fail "osctrl.target left behind"
ok "uninstalled"
echo "PASS: osctrl.target sets up and runs osctrl, enrolls osqueryd, answers a query, undoes and comes back"
