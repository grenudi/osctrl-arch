#!/usr/bin/env bash
# The package, proven end to end in a clean Arch container (as root, no systemd running):
# install it with osquery, start postgres, valkey, osctrl-tls, osctrl-api and osctrl-web the way their
# units do, follow the README's first-start steps, enroll osqueryd, and get one on-demand query answered.
#
# usage: smoke.sh PACKAGE.pkg.tar.zst
#   docker run --rm -v "$PWD:/w" -w /w archlinux:latest bash packaging/test/smoke.sh osctrl-*.pkg.tar.zst
set -euo pipefail
pkg="$1"
fail() { echo "FAIL: $*" >&2; for l in /tmp/*.log; do echo "--- $l"; tail -20 "$l"; done >&2; exit 1; }
ok() { echo "  ok  $*"; }
# wait up to N seconds for a command to succeed
until_ok() { local n="$1"; shift; for _ in $(seq "$n"); do "$@" >/dev/null 2>&1 && return 0; sleep 1; done; return 1; }

pacman -Syu --noconfirm --needed osquery sudo >/dev/null
pacman -U --noconfirm "$pkg" >/dev/null
id osctrl >/dev/null || fail "the package made no osctrl user"
ok "installed $(pacman -Q osctrl) with $(pacman -Q osquery)"

# what systemd would start: postgres, valkey (stock config), then the units' ExecStart lines
mkdir -p /run/postgresql && chown postgres:postgres /run/postgresql
sudo -u postgres initdb -D /var/lib/postgres/data >/dev/null
sudo -u postgres pg_ctl -D /var/lib/postgres/data -l /tmp/postgres.log -w start >/dev/null
sudo -u valkey valkey-server /etc/valkey/valkey.conf --daemonize yes --logfile /tmp/valkey.log
/usr/lib/osctrl/make-keys
test -s /etc/osctrl/jwt.env && test "$(stat -c %a /etc/osctrl/jwt.env)" = 600 || fail "jwt.env missing or not mode 600"
test "$(stat -c '%U %a' /etc/osctrl/tls/osctrl.key)" = "osctrl 600" || fail "TLS key not osctrl 600"
ok "first start made the JWT secret and the TLS key (mode 600)"

# README first-start: the database
sudo -u postgres createuser osctrl
sudo -u postgres createdb -O osctrl osctrl

# like systemd: the environment files are read as root, the program runs as osctrl
start() { bash -c "cd /usr/share/osctrl; set -a; for f in $2; do . \$f; done; set +a; exec setpriv --reuid=osctrl --regid=osctrl --init-groups $1" > "/tmp/$(basename "$1").log" 2>&1 & }
start /usr/bin/osctrl-tls /etc/osctrl/tls.env
until_ok 60 curl -fsS http://127.0.0.1:9000/livez || fail "osctrl-tls did not come up"
start /usr/bin/osctrl-api "/etc/osctrl/api.env /etc/osctrl/jwt.env"
until_ok 60 curl -fsS http://127.0.0.1:9002/livez || fail "osctrl-api did not come up"
mkdir -p /run/osctrl-web && chown osctrl:osctrl /run/osctrl-web
sudo -u osctrl nginx -e stderr -c /etc/osctrl/nginx.conf
until_ok 20 curl -fsSk https://127.0.0.1:8444/ || fail "osctrl-web (UI) did not answer"
ok "osctrl-tls, osctrl-api and osctrl-web answer"

# README first-start: environment, admin, osquery secret and flags
sudo -u osctrl osctrl-cli-db env add --name local --hostname localhost:8443 --certificate /etc/osctrl/tls/osctrl.crt >/dev/null
sudo -u osctrl osctrl-cli-db user add --admin --username admin --fullname admin --environment local --password "$(openssl rand -hex 16)" >/dev/null
sudo -u osctrl osctrl-cli-db env node-actions secret --name local | install -m600 /dev/stdin /etc/osquery/osctrl.secret
sudo -u osctrl osctrl-cli-db env node-actions gen-flags --name local --certificate /etc/osctrl/tls/osctrl.crt --secret /etc/osquery/osctrl.secret | install -m644 /dev/stdin /etc/osquery/osquery.flags
ok "environment local, admin user, /etc/osquery/osctrl.secret and osquery.flags"

# what osqueryd.service runs (plus a pid and database path of its own, as there is no /var/osquery here)
mkdir -p /var/osquery
osqueryd --flagfile /etc/osquery/osquery.flags --config_path /etc/osquery/osquery.conf \
  --pidfile /var/osquery/osqueryd.pidfile --database_path /var/osquery/osquery.db \
  --distributed_interval 3 --config_refresh 10 > /tmp/osqueryd.log 2>&1 &
host="$(cat /proc/sys/kernel/hostname)"
enrolled() { sudo -u postgres psql -d osctrl -Atc "SELECT count(*) FROM osquery_nodes WHERE hostname = '$host'" | grep -qx 1; }
until_ok 90 enrolled || fail "osqueryd did not enroll"
uuid="$(sudo -u postgres psql -d osctrl -Atc "SELECT uuid FROM osquery_nodes WHERE hostname = '$host'")"
ok "osqueryd enrolled as $host ($uuid)"

sudo -u osctrl osctrl-cli-db query run --env local --uuid "$uuid" --query "SELECT version FROM osquery_info;" > /tmp/query-run.log 2>&1 || fail "osctrl-cli could not start the query"
answered() {
  sudo -u postgres psql -d osctrl -Atc "SELECT count(*) FROM distributed_queries WHERE executions > 0" | grep -qv '^0$'
}
# osctrl-cli --db does not clear osctrl-tls's cached "no query pending" (2 minutes); the web UI and API do
until_ok 240 answered || fail "the on-demand query was not answered"
ok "the on-demand query was answered"
echo "PASS: osctrl installs, enrolls osqueryd and answers a query"
