# Pull-request description: arch-config-dir-mode (not opened)

Title: Ship /opt/osctrl/config as 0750 in the Arch Linux packages
Base: develop. Head: grenudi:osctrl:arch-config-dir-mode, one commit (`25aa7cfb`, on main `dbd3c6b`). Compare: https://github.com/jmpsec/osctrl/compare/main...grenudi:osctrl:arch-config-dir-mode

---

This is for the pacman warning I mentioned on #1294, in case it's handy.

**What it changes.** The Arch packages that ship files in `/opt/osctrl/config` (osctrl-tls, osctrl-api, osctrl-frontend and osctrl) now list the folder as `0750`, the mode `pre_install` gives it. DEB and RPM are unchanged.

**Why, as I see it.** pacman compares only a folder's mode with the package's; its ownership check is turned off ([add.c#L258-L284](https://gitlab.archlinux.org/pacman/pacman/-/blob/v7.1.0/lib/libalpm/add.c#L258-L284)). So `0755` in the packages against `0750` on disk printed `directory permissions differ on /opt/osctrl/config/` once per package, on every install and upgrade.

**What I tested,** on goreleaser snapshots of this branch and of main:
- `install-test.sh` passes on Arch, fresh and over main's packages;
- main's packages print the warning 4 times per transaction; these print it on no install, reinstall or upgrade from main, alone or merged with arch-sysusers-tmpfiles;
- the DEB and RPM packages are the same as main's.

Logs: [grenudi/osctrl-arch, research/2026-12-22](https://github.com/grenudi/osctrl-arch/tree/main/research/2026-12-22).

<details><summary>How this was done</summary>

I'm not an expert in any of these fields and don't claim to be. For each subject, whether a language, a piece of software, a package or a concept, I first do a small to extended research with LLMs (here Claude Code, Claude Opus 5.5, with an agent setup that is public as [ideal-agent](https://github.com/grenudi/ideal-agent)), then a design and tests built on that research, and only then the change. The level of detail in my work comes from that approach, not from knowing a lot. The approach isn't perfect, and it's no substitute for hands-on experience.

This is one person's view, from my own tests and reading, and I'm happy to be corrected.

</details>
