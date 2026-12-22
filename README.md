# osctrl-arch — osctrl for Arch Linux

[![CI](https://github.com/grenudi/osctrl-arch/actions/workflows/ci.yml/badge.svg)](https://github.com/grenudi/osctrl-arch/actions/workflows/ci.yml)
[![Package repository](https://github.com/grenudi/osctrl-arch/actions/workflows/repos.yml/badge.svg)](https://github.com/grenudi/osctrl-arch/actions/workflows/repos.yml)
[![Release](https://img.shields.io/github/v/release/grenudi/osctrl-arch?label=package)](https://github.com/grenudi/osctrl-arch/releases/latest)
[![Upstream](https://img.shields.io/github/v/release/jmpsec/osctrl?label=upstream%20osctrl)](https://github.com/jmpsec/osctrl/releases/latest)

[osctrl](https://github.com/jmpsec/osctrl) — fleet management for [osquery](https://osquery.io) — as an
Arch Linux package (also CachyOS and EndeavourOS), from a signed pacman repository, so
`pacman -Syu` keeps it current. Set up for one machine that watches itself: everything listens on
127.0.0.1 only. A web UI at <https://localhost:8444>, osqueryd enrolled, SQL queries against your own system.

**Quick start:** [add the repository](#install) → [turn it on](#turn-it-on) → [check it works](#check-it-works).
Copy each grey block whole, paste it, press Enter. They work in bash and fish.

## Install

Add the repository once, then updates come with the rest of your system:

<!-- snippet:repo-pacman -->
```sh
curl -fsSL https://grenudi.github.io/osctrl-arch/key.asc -o /tmp/osctrl-arch-repo.asc
sudo pacman-key --add /tmp/osctrl-arch-repo.asc
sudo pacman-key --lsign-key B56544700E568C00613D8C329ACDD0882B1B1821
printf '[osctrl]\nServer = https://grenudi.github.io/osctrl-arch/arch/$arch\nSigLevel = Required\n' | sudo tee -a /etc/pacman.conf
sudo pacman -Sy --needed osctrl osquery
```

This installs osctrl and osquery, the agent, from Arch's own repository. The package lists osquery only
as optional: an osctrl server usually watches other machines and does not need it itself.

Installing changes nothing else: like every Arch package, it does not set up a database or start
services by itself. That is the next step, one command.

## Turn it on

```sh
sudo systemctl enable --now osctrl.target
```

`osctrl.target` is the whole local osctrl as one systemd switch. Starting it runs these steps in
order, each a unit you can read with `systemctl cat` and follow in the journal; a step already done
is skipped, so running it again is safe:

| Step | Unit | What it does |
|---|---|---|
| 1/6 | `osctrl-initdb.service` | creates the PostgreSQL cluster, only if this machine has none (socket logins `peer`, TCP logins need a password) |
| — | `postgresql`, `valkey` | started (Arch's own units) |
| 2/6 | `osctrl-db.service` | PostgreSQL role and database `osctrl`, skipped if they exist |
| — | `osctrl-keys.service` | the JWT secret and a self-signed certificate for localhost, only if missing |
| 3/6 | `osctrl-migrate.service` | brings the database schema up to this osctrl version |
| — | `osctrl-tls`, `osctrl-api`, `osctrl-web` | the services (table below) |
| 4/6 | `osctrl-env.service` | the osquery environment `local` for this machine, skipped if it exists |
| 5/6 | `osctrl-enroll.service` | the enroll secret (mode 600) and osquery flags, in `/run/osctrl-enroll` |
| 6/6 | `osctrl-osqueryd.service` | osqueryd for this machine, enrolled with osctrl; skipped without osquery |

The environment's name and address are in `/etc/osctrl/setup.env`. This machine's osqueryd is a
unit of osctrl's own: the system `osqueryd.service` and `/etc/osquery` are left as they are.
Enabled, the target comes back at every boot.

Then the admin user, once. It asks for the password without showing it (the command gets it on its
line, so it is briefly visible to `ps` on this machine):

```sh
sudo -u osctrl osctrl-cli-db user add --admin --username admin --fullname admin --environment local --password "$(systemd-ask-password 'osctrl admin password:')"
```

Without a prompt (a script, `-y` style): put the password in place of `"$(systemd-ask-password …)"`.

Open <https://localhost:8444>, accept the self-signed certificate, log in as `admin`. This machine is
listed under Nodes within a minute; run a query on it from there.

What runs:

| Service | What it is for | Listens |
|---|---|---|
| `osctrl-tls.service` | the endpoint osqueryd enrolls with and reports to | 127.0.0.1:9000 |
| `osctrl-api.service` | the API behind the web UI and `osctrl-cli --api` | 127.0.0.1:9002 |
| `osctrl-web.service` | its own nginx: HTTPS for osquery and the web UI | 127.0.0.1:8443 (osquery), 127.0.0.1:8444 (UI) |
| `osctrl-osqueryd.service` | this machine's osquery agent | — |
| `osctrl-cli`, `osctrl-cli-db` | the operator CLI; `-db` runs it on the database with the services' settings | — |

It uses Arch's own `postgresql` (all data; osctrl logs in over the local socket as system user
`osctrl`, no password), `valkey` (cache) and `nginx` (the program; the system `nginx.service` and
`/etc/nginx` are not touched). The osctrl services may reach nothing but localhost.

## Check it works

Every step and service, green or skipped:

```sh
systemctl list-dependencies osctrl.target
```

This machine is enrolled (its hostname is listed):

```sh
sudo -u osctrl osctrl-cli-db node list
```

## Update

Comes with the rest of the system. Back the database up first when osctrl's version changes:

```sh
sudo -u postgres pg_dump osctrl > ~/osctrl-$(date +%F).sql
```
```sh
sudo pacman -Syu
```

Then restart, which brings the schema up to the new version first:

```sh
sudo systemctl restart osctrl.target
```

## Turn it off

The reverse of [turn it on](#turn-it-on): stops osqueryd, the osctrl services and the setup steps,
removes the enrollment files, and no longer starts at boot. PostgreSQL and valkey keep running;
the data stays, so turning it on again picks up where it was.

```sh
sudo systemctl disable --now osctrl.target
```

## Uninstall

After [turn it off](#turn-it-off):

```sh
sudo pacman -Rns osctrl
```

The data stays. To remove it too, each line undoes one step of turning it on, and none can be undone:

| Undoes | Command |
|---|---|
| 2/6, the database and everything in it | `sudo -u postgres dropdb osctrl && sudo -u postgres dropuser osctrl` |
| the keys and settings (pacman keeps changed settings as `.pacsave`) | `sudo rm -r /etc/osctrl` |
| 6/6, osqueryd's own state | `sudo rm -r /var/lib/osctrl-osquery` |

Step 1/6, the PostgreSQL cluster, stays: other programs on the machine may use it.

## Troubleshooting

- A step or service failed: `systemctl list-dependencies osctrl.target` shows which;
  `journalctl -u 'osctrl*' -e` says why.
- The machine does not show up: `journalctl -u osctrl-osqueryd -e`. "Failed enrollment request" means
  osqueryd cannot reach `https://localhost:8443`, or the environment was recreated:
  `sudo systemctl restart osctrl-enroll osctrl-osqueryd`.
- Enrolled twice: if the system `osqueryd.service` was pointed at osctrl by hand earlier, turn it off:
  `sudo systemctl disable --now osqueryd`.
- A query run with `osctrl-cli-db` can take up to two minutes to reach osqueryd; from the web UI it is immediate.

## Hardening (recommended)

PostgreSQL clusters made before (by hand, not by step 1/6) often still say `trust` in `pg_hba.conf`:
anyone on the machine can log in to postgres as anyone, no password. Make socket logins `peer` and TCP
logins need a password. Afterwards use `sudo -u postgres psql`. The old file is kept as
`pg_hba.conf.trust-backup`.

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
sudo systemctl restart valkey osctrl.target
```

## Operate

- State: `systemctl list-dependencies osctrl.target`, `systemctl status 'osctrl*'`
- Logs: `journalctl -u 'osctrl*' -e`
- CLI: `sudo -u osctrl osctrl-cli-db node list`, `… env list`, `… user list`
- Database: `sudo -u postgres psql osctrl`; back it up before an upgrade: `sudo -u postgres pg_dump osctrl > osctrl-$(date +%F).sql`
- Settings: `/etc/osctrl/tls.env`, `/etc/osctrl/api.env`, `/etc/osctrl/nginx.conf`, `/etc/osctrl/setup.env` (kept on upgrade), then `sudo systemctl restart osctrl.target`.
- Secrets: `/etc/osctrl/jwt.env` (root, 600), `/etc/osctrl/tls/osctrl.key` (osctrl, 600), `/run/osctrl-enroll/osctrl.secret` (osctrl, 600).

## How it is made

- [`packaging/arch/PKGBUILD`](packaging/arch/PKGBUILD) builds osctrl-tls, osctrl-api, osctrl-cli and
  the web UI from the upstream release tag; the files beside it are the units and settings.
- **CI** builds it in a clean Arch container and proves it end to end in another, booted with systemd
  ([`packaging/test/smoke.sh`](packaging/test/smoke.sh)): install, turn on, osqueryd enrolled,
  a query answered, turn off, on again, uninstall.
- **Upstream watch**: once a day, a newer jmpsec/osctrl release becomes a branch with the new
  `pkgver`, is built and proven by CI, and only then proposed as a pull request.
- **Release**: merging a change to the package tags `v$pkgver-$pkgrel` and attaches the PKGBUILD.
- **Package repository**: the
  [package conveyor](https://github.com/linux-package-distribution-oco/conveyor) builds the release,
  signs it with the repository key (a CI secret), deploys to GitHub Pages only if every signature
  verifies, then runs the snippet above on a clean Arch system.
- **Release packages**: after each release the conveyor's `arch-release.yml` builds the release's
  PKGBUILD in a clean Arch container and attaches the unsigned package, with its sha256 in
  `arch-packages.sha256`, to the release, for the shared repository `[grenudi]`
  ([grenudi/arch-repository](https://github.com/grenudi/arch-repository)) to take, sign and serve.
- **Upstream**: what was posted to jmpsec/osctrl about this work is logged in
  [`actions-taken/`](actions-taken/README.md).
- **Research and contributions**: what was learned checking osctrl's own packages, and what was decided, is in
  [`research/`](research/README.md); the changes offered to jmpsec/osctrl, as patches with where each
  stands, are in [`contributions/`](contributions/README.md).

## How this repository was set up

The steps, in order, done for this repository. They were the specification for the conveyor's
`init-repo` command ([v1.4.0](https://github.com/linux-package-distribution-oco/conveyor)), which now does them for any package; step 8 was its first use.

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
