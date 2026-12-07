# osctrl-arch

[osctrl](https://github.com/jmpsec/osctrl) — fleet management for [osquery](https://osquery.io) — as an
Arch Linux package, from a signed pacman repository, so `pacman -Syu` keeps it current. Set up for one
machine that watches itself: everything listens on 127.0.0.1 only.

What you get:

| Piece | What it is for | Listens |
|---|---|---|
| `osctrl-tls.service` | the endpoint osqueryd enrolls with and reports to | 127.0.0.1:9000 |
| `osctrl-api.service` | the API behind the web UI and `osctrl-cli --api` | 127.0.0.1:9002 |
| `osctrl-web.service` | its own nginx: HTTPS for osquery and the web UI | 127.0.0.1:8443 (osquery), 127.0.0.1:8444 (UI) |
| `osctrl-keys.service` | first start only: makes the JWT secret and a self-signed certificate | — |
| `osctrl-cli`, `osctrl-cli-db` | the operator CLI; `-db` runs it on the database with the services' settings | — |

It uses Arch's own `postgresql` (all data; osctrl logs in over the local socket as system user
`osctrl`, no password), `valkey` (cache) and `nginx` (the program; the system `nginx.service` and
`/etc/nginx` are not touched). The three osctrl services may reach nothing but localhost.

## Install

Add the repository once, then updates come with the rest of your system:

<!-- snippet:repo-pacman -->
```sh
curl -fsSL https://grenudi.github.io/osctrl-arch/key.asc -o /tmp/osctrl-arch-repo.asc
sudo pacman-key --add /tmp/osctrl-arch-repo.asc
sudo pacman-key --lsign-key B56544700E568C00613D8C329ACDD0882B1B1821
printf '[osctrl-arch]\nServer = https://grenudi.github.io/osctrl-arch/arch/$arch\nSigLevel = Required\n' | sudo tee -a /etc/pacman.conf
sudo pacman -Sy osctrl
```

You also need osquery, the agent, from Arch's own repository: `sudo pacman -S osquery`.

## First start

Run once, in order. Each block is one command.

The database (if postgres is new: `sudo -u postgres initdb -D /var/lib/postgres/data` first):

```sh
sudo systemctl enable --now postgresql valkey
```
```sh
sudo -u postgres createuser osctrl
```
```sh
sudo -u postgres createdb -O osctrl osctrl
```

The services:

```sh
sudo systemctl enable --now osctrl-tls osctrl-api osctrl-web
```

An environment for this machine:

```sh
sudo -u osctrl osctrl-cli-db env add --name local --hostname localhost:8443 --certificate /etc/osctrl/tls/osctrl.crt
```

The admin user. You type the password; it is passed to the command on its line, briefly visible
to `ps` on this machine (fish shown; in bash use `read -rsp 'osctrl admin password: ' pw`):

```fish
read -s -P 'osctrl admin password: ' pw; and sudo -u osctrl osctrl-cli-db user add --admin --username admin --fullname admin --environment local --password "$pw"; set -e pw
```

osquery: the enroll secret (mode 600, never printed) and the flags that point it at osctrl:

```sh
sudo -u osctrl osctrl-cli-db env node-actions secret --name local | sudo install -m600 /dev/stdin /etc/osquery/osctrl.secret
```
```sh
sudo -u osctrl osctrl-cli-db env node-actions gen-flags --name local --certificate /etc/osctrl/tls/osctrl.crt --secret /etc/osquery/osctrl.secret | sudo install -m644 /dev/stdin /etc/osquery/osquery.flags
```
```sh
sudo systemctl enable --now osqueryd
```

Open <https://localhost:8444>, accept the self-signed certificate, log in as `admin`. This machine is
listed under Nodes within a minute; run a query on it from there.

## Hardening (recommended)

If `pg_hba.conf` still says `trust` (anyone on the machine can log in to postgres as anyone, no
password), make socket logins `peer` and TCP logins need a password. Afterwards use
`sudo -u postgres psql`. The old file is kept as `pg_hba.conf.trust-backup`.

```sh
sudo sed -i.trust-backup -E 's/^(local[[:space:]].*[[:space:]])trust[[:space:]]*$/\1peer/; s/^(host[[:space:]].*[[:space:]])trust[[:space:]]*$/\1scram-sha-256/' /var/lib/postgres/data/pg_hba.conf
```
```sh
sudo systemctl reload postgresql
```

Valkey on a unix socket only osctrl and valkey can use, and off TCP (only if nothing else uses valkey):

```sh
sudo install -Dm644 /usr/share/osctrl/valkey-socket.conf /etc/systemd/system/valkey.service.d/socket.conf
```
```sh
sudo sed -i 's|^REDIS_CONNECTION_STRING=.*|REDIS_CONNECTION_STRING=unix:///run/valkey/valkey.sock?db=0|' /etc/osctrl/tls.env /etc/osctrl/api.env
```
```sh
sudo systemctl daemon-reload
```
```sh
sudo systemctl restart valkey osctrl-tls osctrl-api
```

## Operate

- State: `systemctl status osctrl-tls osctrl-api osctrl-web osqueryd postgresql valkey`
- Logs: `journalctl -u osctrl-tls -u osctrl-api -u osctrl-web -u osqueryd -e`
- CLI: `sudo -u osctrl osctrl-cli-db node list`, `… env list`, `… user list`
- Database: `sudo -u postgres psql osctrl`; back it up before an upgrade: `sudo -u postgres pg_dump osctrl > osctrl-$(date +%F).sql`
- Settings: `/etc/osctrl/tls.env`, `/etc/osctrl/api.env`, `/etc/osctrl/nginx.conf` (kept on upgrade), then restart the service.
- Secrets: `/etc/osctrl/jwt.env` (root, 600), `/etc/osctrl/tls/osctrl.key` (osctrl, 600), `/etc/osquery/osctrl.secret` (root, 600).

## How it is made

- [`packaging/arch/PKGBUILD`](packaging/arch/PKGBUILD) builds osctrl-tls, osctrl-api, osctrl-cli and
  the web UI from the upstream release tag; the files beside it are the units and settings.
- **CI** builds it in a clean Arch container and proves it there end to end
  ([`packaging/test/smoke.sh`](packaging/test/smoke.sh)): install, services up, osqueryd enrolled,
  a query answered.
- **Upstream watch**: once a day, a newer jmpsec/osctrl release becomes a branch with the new
  `pkgver`, is built and proven by CI, and only then proposed as a pull request.
- **Release**: merging a change to the package tags `v$pkgver-$pkgrel` and attaches the PKGBUILD.
- **Package repository**: the
  [package conveyor](https://github.com/linux-package-distribution-oco/conveyor) builds the release,
  signs it with the repository key (a CI secret), deploys to GitHub Pages only if every signature
  verifies, then runs the snippet above on a clean Arch system.

## How this repository was set up

The steps, in order, done by hand for this repository. They are the specification for the
conveyor's coming `init-repo` command (Rust), which will do them for any package.

1. Create the public repository: `gh repo create grenudi/osctrl-arch --public --description …`.
2. Give the empty repository its first commit on `main` (a README through the contents API), so
   branches have a base.
3. Work on a branch of its own; every later change lands through a pull request.
4. `packaging/arch/`: the PKGBUILD, building from the upstream release tag; the files beside it are
   fetched at this repository's tag `v$pkgver-$pkgrel` (the conveyor gets only the PKGBUILD) and
   used from beside it in a local or CI build. Checksums with `updpkgsums`.
5. `packaging/test/smoke.sh`: the package proven in a clean Arch container (install, services up,
   agent enrolled, a query answered). Run locally with docker before the first push.
6. Workflows: `ci.yml` (build + smoke on every pull request, callable), `release.yml` (tag and
   release a new `pkgver`/`pkgrel` merged to main, PKGBUILD attached), `repos.yml` (calls the
   conveyor's `publish.yml@v1` after each release), `upstream.yml` (daily: newer upstream release →
   branch with new `pkgver` and checksum → CI → pull request).
7. `packaging/conveyor.toml` (name, tag prefix, fingerprint, public key path, PKGBUILD,
   site title, install test) and `packaging/test/repo-snippet.sh`, which runs the README block
   marked `<!-- snippet:repo-pacman -->` against the live repository.
8. The signing key, made by the author, never by an agent: a separate packaging key (ed25519,
   2 years), certified once by the author's offline primary key; private half straight into the
   secret `REPO_SIGNING_KEY` (`gpg --export-secret-keys … | gh secret set`), an offline copy at
   mode 600; the public half with its certification committed as
   `packaging/repo/osctrl-arch-repo.asc`, its fingerprint in the declaration and the README.
9. Repository settings: GitHub Pages built by GitHub Actions; Actions allowed to create pull
   requests (for the upstream watch).
10. Land the first pull request; the release and the conveyor publish it; the conveyor's verify job
    runs the README's snippet on a clean Arch system.
