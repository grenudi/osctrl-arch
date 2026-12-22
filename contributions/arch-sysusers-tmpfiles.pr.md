# Pull-request description: arch-sysusers-tmpfiles (not opened)

Title: Declare the osctrl account and config group on Arch Linux
Base: develop. Head: grenudi:osctrl:arch-sysusers-tmpfiles, one commit (`2565ebad`, on main `dbd3c6b`). Compare: https://github.com/jmpsec/osctrl/compare/main...grenudi:osctrl:arch-sysusers-tmpfiles

---

This is a small idea from trying the Arch packages of #1319, in case it's handy. Take it or leave it.

**What it changes.** On Arch, osctrl-tls, osctrl-api and osctrl ship a `sysusers.d` file for the `osctrl` account and a `tmpfiles.d` file for `/opt/osctrl/config` and their configs' group. They no longer run `pre-install.sh`, `post-install.sh` or `post_upgrade`. The install scripts move into the `deb` and `rpm` overrides, so the DEB and RPM packages come out the same as before.

**Why, as I see it.** Arch's systemd package applies those files itself, through its pacman hooks `20-systemd-sysusers.hook` and `21-systemd-tmpfiles.hook`. They run after the transaction, in file-name order ([alpm-hooks(5)](https://man.archlinux.org/man/alpm-hooks.5)), so the account exists before the files get its group. Each package has its own file names, because pacman lets only one package own a path.

**What I tested,** on goreleaser snapshots of this branch and of main:
- `install-test.sh` passes on Arch, fresh and over main's packages, and on Debian 12;
- the DEB and RPM packages are the same as main's (scripts, control, file list);
- on a fresh Arch install the account, the folder (`root:osctrl 0750`) and the configs (`root:osctrl 0640`) come from these files alone.

pacman's "directory permissions differ" warning still shows on an upgrade; arch-config-dir-mode ends it. If you'd rather have DEB and RPM done the same way, sysusers-tmpfiles is that alternative. Logs: [grenudi/osctrl-arch, research/2026-12-22](https://github.com/grenudi/osctrl-arch/tree/main/research/2026-12-22).

<details><summary>How this was done</summary>

I'm not an expert in any of these fields and don't claim to be. For each subject, whether a language, a piece of software, a package or a concept, I first do a small to extended research with LLMs (here Claude Code, Claude Opus 5.5, with an agent setup that is public as [ideal-agent](https://github.com/grenudi/ideal-agent)), then a design and tests built on that research, and only then the change. The level of detail in my work comes from that approach, not from knowing a lot. The approach isn't perfect, and it's no substitute for hands-on experience.

This is one person's view, from my own tests and reading, and I'm happy to be corrected.

</details>
