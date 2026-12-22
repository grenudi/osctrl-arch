# Pull-request description: readme-single-machine (not opened)

Title: Document the osctrl package on one machine and moving onto it
Base: develop. Head: grenudi:osctrl:readme-single-machine, one commit (`c3b78e13`, on main `dbd3c6b`). Compare: https://github.com/jmpsec/osctrl/compare/main...grenudi:osctrl:readme-single-machine

---

A README addition, in case it's handy.

**What it adds,** under "Release binaries and packages":
- an "On one machine" part: `pacman -S osctrl osquery`, `osctrl.target`, the admin user, the UI on `127.0.0.1:8444`, and how to open it to other machines;
- how to move an existing install (from `deploy/provision.sh`, a source build or another package) onto the `osctrl` package without changing its certificate;
- the Arch key's fingerprint written in the README, as a second place to check it. It is a placeholder, `<FINGERPRINT>`, until the key is published.

**Why the move needs a step, as I see it.** `osctrl-env` keeps an environment already in the database, with the certificate stored in it. `make-keys` makes a new key and certificate when `/opt/osctrl/config/osctrl.key` is missing. Without copying the old ones first, the certificate served no longer matches the one enroll scripts for other nodes carry.

**What I tested.** I ran the README's commands as written, in Arch containers with systemd, on snapshot packages of main (the repository isn't live yet):
- on one machine, the UI answered, the admin logged in, and the machine's own osqueryd enrolled;
- for a move over an environment made as `provision.sh` makes it, the certificate served was the one stored. Without the two `install` lines, the two differ.

Logs: [grenudi/osctrl-arch, research/2026-12-22](https://github.com/grenudi/osctrl-arch/tree/main/research/2026-12-22).

<details><summary>How this was done</summary>

I'm not an expert in any of these fields and don't claim to be. For each subject, whether a language, a piece of software, a package or a concept, I first do a small to extended research with LLMs (here Claude Code, Claude Opus 5.5, with an agent setup that is public as [ideal-agent](https://github.com/grenudi/ideal-agent)), then a design and tests built on that research, and only then the change. The level of detail in my work comes from that approach, not from knowing a lot. The approach isn't perfect, and it's no substitute for hands-on experience.

This is one person's view, from my own tests and reading, and I'm happy to be corrected.

</details>
