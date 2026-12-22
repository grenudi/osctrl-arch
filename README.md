# osctrl-arch — osctrl for Arch Linux, now upstream

[osctrl](https://github.com/jmpsec/osctrl) ships its own Arch Linux packages since v0.7.2, built from
this repository's design: a signed pacman repository at **<https://packages.osctrl.net/arch/>**, kept
current by `pacman -Syu`. Install from there, following the setup steps and key fingerprint that page
gives. This repository's own package (osctrl 0.7.1-2) is no longer updated.

## Moving from this repository's package

Your database, environment, nodes and admin user stay; so does this machine's certificate, if you
keep its key, which matters for any other machine enrolled with it. Tested on 2026-12-22 from
osctrl-arch 0.7.1-2 to osctrl 0.7.2-1 in a clean Arch system: the same node and certificate, a query
answered afterwards.

Turn it off, and back the database up:

```sh
sudo systemctl disable --now osctrl.target
```
```sh
sudo -u postgres pg_dump osctrl > ~/osctrl-$(date +%F).sql
```

Keep the TLS key and certificate, then remove this package (the database is kept):

```sh
sudo install -d -m 0700 /root/osctrl-arch-keep && sudo cp -a /etc/osctrl/tls/osctrl.key /etc/osctrl/tls/osctrl.crt /root/osctrl-arch-keep/
```
```sh
sudo pacman -R osctrl
```

Take this repository's `[osctrl]` section out of `/etc/pacman.conf`: the three lines from `[osctrl]`
with `Server = https://grenudi.github.io/osctrl-arch/arch/$arch`. This removes exactly them:

```sh
sudo sed -i '/^\[osctrl\]$/{N;N;/grenudi\.github\.io\/osctrl-arch/d}' /etc/pacman.conf
```

Then add osctrl's repository and install, following [packages.osctrl.net/arch](https://packages.osctrl.net/arch/),
with osquery for this machine's own agent:

```sh
sudo pacman -S osctrl osquery
```

Before turning it on, put the kept key and certificate where osctrl's package uses them, so it keeps
serving the certificate your environment hands out instead of making a new one:

```sh
sudo install -m 0640 -o root -g osctrl /root/osctrl-arch-keep/osctrl.key /opt/osctrl/config/osctrl.key
```
```sh
sudo install -m 0644 /root/osctrl-arch-keep/osctrl.crt /opt/osctrl/config/osctrl.crt
```
```sh
sudo systemctl enable --now osctrl.target
```

The UI is at <https://localhost:8444> as before, and your admin user logs in. Settings you changed in
`/etc/osctrl/*.env` are not carried over: osctrl's package keeps its own in `/opt/osctrl/config/`.
When all works, `sudo rm -r /root/osctrl-arch-keep /etc/osctrl` removes what is left of this package.

## History

What was posted to jmpsec/osctrl about this work, the research behind it and the changes offered
are in [grenudi/contributing-jmpsec-osctrl](https://github.com/grenudi/contributing-jmpsec-osctrl).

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
  verifies, then ran the README's install snippet on a clean Arch system (until the package moved upstream).
- **Release packages**: after each release the conveyor's `arch-release.yml` builds the release's
  PKGBUILD in a clean Arch container and attaches the unsigned package, with its sha256 in
  `arch-packages.sha256`, to the release, for the shared repository `[grenudi]`
  ([grenudi/arch-repository](https://github.com/grenudi/arch-repository)) to take, sign and serve.
- **Upstream**: the history of what was posted to jmpsec/osctrl about this work lives in
  [grenudi/contributing-jmpsec-osctrl](https://github.com/grenudi/contributing-jmpsec-osctrl).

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
   marked `snippet:repo-pacman` against the live repository (that snippet left with the move upstream).
8. The signing key, made by the author, never by an agent: a separate packaging key (ed25519,
   2 years), certified once by the author's offline primary key; private half straight into the
   secret `REPO_SIGNING_KEY` (`gpg --export-secret-keys … | gh secret set`), an offline copy at
   mode 600; the public half with its certification committed as
   `packaging/repo/osctrl-arch-repo.asc`, its fingerprint in the declaration and the README.
9. Repository settings: GitHub Pages built by GitHub Actions; Actions allowed to create pull
   requests (for the upstream watch).
10. Land the first pull request; the release and the conveyor publish it; the conveyor's verify job
    runs the README's snippet on a clean Arch system.
