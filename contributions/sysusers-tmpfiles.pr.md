# Pull-request description: sysusers-tmpfiles (not opened)

Title: Declare the osctrl account and config folder with sysusers.d and tmpfiles.d
Base: develop. Head: grenudi:osctrl:sysusers-tmpfiles, one commit (`f6f59b07`, on main `dbd3c6b`). Compare: https://github.com/jmpsec/osctrl/compare/main...grenudi:osctrl:sysusers-tmpfiles An alternative to arch-sysusers-tmpfiles (the two conflict).

---

This is a small idea from trying the Arch packages of #1319, carried over to DEB and RPM, in case it's handy. Take it or leave it.

**What it changes.** osctrl-tls, osctrl-api and osctrl ship `/usr/lib/sysusers.d/<package>.conf` for the `osctrl` account and `/usr/lib/tmpfiles.d/<package>.conf` for `/opt/osctrl/config` and their configs' group, in all three formats. Each family applies them its own way, as far as I can tell from its sources:
- **Arch:** no install scripts. systemd's pacman hooks apply the files after the transaction ([alpm-hooks(5)](https://man.archlinux.org/man/alpm-hooks.5)).
- **DEB:** no preinst. A new `postinst-deb.sh` runs `systemd-sysusers` and `systemd-tmpfiles --create` on the package's own files, which is what debhelper's `dh_installsysusers` and `dh_installtmpfiles` write ([postinst-sysusers](https://salsa.debian.org/debian/debhelper/-/blob/96da787f56fc851de580e219ee43cbe809574401/autoscripts/postinst-sysusers), [postinst-init-tmpfiles](https://salsa.debian.org/debian/debhelper/-/blob/96da787f56fc851de580e219ee43cbe809574401/autoscripts/postinst-init-tmpfiles)). It adds the dependency `dh_installsysusers` adds.
- **RPM:** `pre-install.sh` and `post-install.sh` stay. rpm 4.19+ creates users itself, but only from `user()` provides that rpmbuild generates ([rpm: Users and Groups](https://rpm.org/docs/4.20.x/manual/users_and_groups.html)); nfpm doesn't make them, and EL8/EL9's rpm is older. Fedora's recipe for that case, `%sysusers_create_compat`, is a `useradd` script in `%pre` ([Fedora: Users and Groups](https://docs.fedoraproject.org/en-US/packaging-guidelines/UsersAndGroups/)), which is what `pre-install.sh` already is. The RPM packages only gain the two files, as Fedora's guideline asks.

**What I tested,** on goreleaser snapshots of this branch and of main:
- `install-test.sh` passes on Arch (fresh, over main), Debian 13 (fresh; over main with `osctrl.target` running; over v0.7.1), Debian 12, Fedora 45 (fresh, over v0.7.1) and AlmaLinux 9;
- upgrading from the v0.7.1 release packages with osctrl-tls and osctrl-api running, on Debian 13, Fedora 45 and AlmaLinux 9: the account and group (same uid/gid), the folder and config owners, and the running services (same PIDs) came through unchanged;
- the RPM packages differ from main's only by the two files; the DEB ones by the postinst, the missing preinst and the dependency.

Logs: [grenudi/osctrl-arch, research/2026-12-22](https://github.com/grenudi/osctrl-arch/tree/main/research/2026-12-22).

<details><summary>How this was done</summary>

I'm not an expert in any of these fields and don't claim to be. For each subject, whether a language, a piece of software, a package or a concept, I first do a small to extended research with LLMs (here Claude Code, Claude Opus 5.5, with an agent setup that is public as [ideal-agent](https://github.com/grenudi/ideal-agent)), then a design and tests built on that research, and only then the change. The level of detail in my work comes from that approach, not from knowing a lot. The approach isn't perfect, and it's no substitute for hands-on experience.

This is one person's view, from my own tests and reading, and I'm happy to be corrected.

</details>
