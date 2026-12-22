# research/ — osctrl's own packages, and what we offered back

What was learned while answering javuto, osctrl's maintainer, on [jmpsec/osctrl#1294](https://github.com/jmpsec/osctrl/issues/1294) about the Arch Linux packages he built into osctrl itself ([#1319](https://github.com/jmpsec/osctrl/pull/1319)), and what was decided. One folder per round of research, with its page, scripts and logs:

- [2026-12-21/](2026-12-21/README.md): his packages checked point by point against each family's own way, tested hands-on, the move from this repository's package to his, and the certificate catch of any move onto his `osctrl` package.
- [2026-12-22/](2026-12-22/README.md): the suggestions made into tested branches of osctrl's main, for Arch and for DEB and RPM.

Beside them:
- [author-turns.md](author-turns.md): the author's words that led to each step, with their moments.
- [`../contributions/`](../contributions/README.md): the branches, as patches, with where each stands.
- [`../actions-taken/`](../actions-taken/README.md): what was posted.

This work was first kept in linux-phone-oco/docs (#1399–#1410, 2026-12-21 and 2026-12-22) and moved here on 2026-12-22, since it is this repository's and not the phones'. The records below are those rows written out.

## Findings

### osctrl-upstream-packaging-2026-12-21 (2026-12-21)

**osctrl's nfpm Arch packages install and run like osctrl-arch's; their scripts could be sysusers/tmpfiles on Arch; the .sig is pacman's design; moving from ours needs the old certificate kept**

- Asked: From an Arch user's view, is jmpsec/osctrl#1319 right (javuto's questions on #1294 of 2026-12-20), how does it compare with each family's own way and with osctrl-arch, can osctrl-arch be archived, and what should the author answer?
- Found: Tested 2026-12-21 in archlinux systemd containers with the packages of run 50747090712 (79dde56): a fresh install enrolls and answers a query in 54 s; moving from osctrl-arch 0.7.1-2 keeps the database and node but leaves environment local with osctrl-arch's certificate while make-keys serves a new one, breaking other nodes' enrollment; copying the old key and certificate into /opt/osctrl/config first fixes it (make-keys keeps an existing key; env update has no certificate option). His questions: initdb unit right; chgrp works but on Arch a tmpfiles.d (d and z lines) plus sysusers.d file, applied by pacman's PostTransaction hooks 20 and 21, replaces pre_install, post_install and post_upgrade, and ends pacman's 'directory permissions differ on /opt/osctrl/config/' warning seen once per package; pre_remove right, cleaner as an Arch-only nfpm script; dependencies right; /opt is fine for a vendor (FHS, Fedora) but configs belong in /etc (Arch); the local-only hardening fits the osctrl package's existing drop-in. The .sig: pacman 6.0.0 always fetches package signatures, 6.1.0 repo-add embeds none without --include-sigs, so nothing to change. Not yet archivable: packages.osctrl.net/arch has no database until the next release. Also: package-name collision (ours 0.7.1-2 newer than his 0.7.1-1), README's Arch snippet installs the split packages and points the fingerprint at the key's own site, aarch64 untested, #1302 closable. The whole page with per-family rules and links pinned at 724caf1: the material folder.
- Sources: osctrl-pr-1319,osctrl-1294-javuto-2026-12-20,pacman-news,arch-package-guidelines,fedora-packaging-guidelines,debian-policy-opersys,dh-installsystemd-trixie,arch-wiki-systemd-presets
- Material: [2026-12-21/](2026-12-21/README.md)

### osctrl-branches-2026-12-22 (2026-12-22)

**Four tested branches of osctrl's main: the declared account for Arch alone or every family, the config folder 0750, the README; preremove and hardening not made**

- Asked: Can the suggestions of the #1294 reply be prepared as small branches of jmpsec/osctrl's latest main, each tested for real, for Arch and, the author asked, for DEB and RPM each its own way?
- Found: On main dbd3c6b (v0.7.2): arch-sysusers-tmpfiles (+54 -16), sysusers-tmpfiles for every family (+80 -17; its alternative), arch-config-dir-mode (+22), readme-single-machine (+22 -2). osctrl's install-test.sh passed on Arch, Debian 12 and 13, Fedora 45 and AlmaLinux 9, fresh, over main and over v0.7.1; upgrades from the v0.7.1 release with osctrl-tls and osctrl-api running kept the account, owners and services the same on Debian 13, Fedora 45 and AlmaLinux 9. DEB: postinst runs systemd-sysusers and systemd-tmpfiles as debhelper writes it, no preinst; RPM keeps pre-install.sh (rpm 4.19+ reads sysusers.d only through rpmbuild's provides; EL8/9 older) and gains the files. pacman's folder warning ends with arch-config-dir-mode. Not made: an Arch-only preremove; local-only hardening (outbound by design). Also: the v0.7.2 release published nothing; one move run had one refused enrollment, cause not known yet.
- Follows: osctrl-upstream-packaging-2026-12-21
- Material: [2026-12-22/](2026-12-22/README.md)

## Decisions

### 2026-12-21-answer-javuto-with-a-reply-and-an-offer

**Answer javuto with one point-by-point reply, the .sig answer and the certificate catch, offering PRs (sysusers/tmpfiles on Arch, local-only hardening) rather than sending them** (2026-12-21)

- Decided: The author's reply on #1294 answers each question, explains the .sig as pacman's design, reports the tested move with its certificate catch and fix, and offers two small PRs: sysusers.d and tmpfiles.d for Arch, and the local-only hardening in the osctrl package's drop-in. No PR is sent unless javuto asks. The draft is osctrl-1294-reply-2-draft.md in the notes folder; the author posts it.
- Why: Research osctrl-upstream-packaging-2026-12-21: #1319 works and is javuto's own design choice (nfpm over a PKGBUILD); the certificate catch should reach him before his first release; an unasked PR would land in the middle of his packaging work.
- Rejected: Reply plus PRs now: his review time for changes he didn't ask for, across three formats' CI. Nothing until his release ping: the certificate catch would reach users first.
- Rests on: osctrl-upstream-packaging-2026-12-21

### 2026-12-21-osctrl-arch-is-archived-after-the-next-release-with-move-steps

**grenudi/osctrl-arch is archived when javuto's next release reaches packages.osctrl.net/arch, its README pointing there with tested move steps that keep the certificate** (2026-12-21)

- Decided: grenudi/osctrl-arch stays as it is until javuto's ping that a release is in packages.osctrl.net/arch. Then its README says archived, points to his repository and gives the five tested move steps (off, remove ours and its repository section, add his and install osctrl osquery, copy /etc/osctrl/tls/osctrl.key and osctrl.crt into /opt/osctrl/config, turn on), and the repository is archived. Its signed repository at grenudi.github.io/osctrl-arch stays served, read-only, so existing installs still resolve until they move.
- Why: Research osctrl-upstream-packaging-2026-12-21: his packages pass a fresh install and the move; his repository has no database before the next release; without copying the certificate, other nodes' enrollment breaks.
- Rejected: Archiving now: nowhere to point users. Keeping osctrl-arch maintained beside his: two Arch packages of one program, and ours newer by pkgrel would shadow his for anyone with both repositories.
- Rests on: osctrl-upstream-packaging-2026-12-21

### 2026-12-22-osctrl-1294-answered-with-the-short-reply

**javuto's #1294 questions are answered with the author's short reply; draft 6 and the four tested branches are held for a later need, unpushed** (2026-12-22)

- Decided: The reply posted is the short one (reply-1294): the five points look right, and the pacman folder-mode warning. Draft 6 and the branches arch-sysusers-tmpfiles, sysusers-tmpfiles, arch-config-dir-mode and readme-single-machine are held: no fork, no push, until a later need. osctrl-arch's archive still waits on javuto's release ping. This replaces the branch links of 2026-12-22-osctrl-suggestions-as-branches for this reply.
- Why: The author chose the minimum reply, relayed by the Top, which posted it on his word on 2026-12-22 (issuecomment-7933679636).
- Rejected: Draft 6 with the branch links: more than the questions needed now; it stays in the Top's notes folder, and the branches stay ready.
- Rests on: osctrl-branches-2026-12-22

### 2026-12-22-osctrl-declared-account-for-every-family

**The declared osctrl account goes to DEB and RPM too, in one shared branch, each family's way; DEB's scripts shrink to two calls, RPM's stay as Fedora's compat recipe** (2026-12-22)

- Decided: Branch sysusers-tmpfiles: sysusers.d and tmpfiles.d files in all three formats; Arch applies them by pacman hooks (no scripts), DEB by a postinst as dh_installsysusers and dh_installtmpfiles write it (no preinst, Depends systemd | systemd-standalone-sysusers | systemd-sysusers), RPM by the same pre-install.sh. One shared branch, as an alternative to arch-sysusers-tmpfiles, which stays for Arch alone. Draft 6 links both.
- Why: The author, 2026-12-22: 'why they are untouched ... isnt it the same as arch, just a contribution where we can help'. debhelper's autoscripts, rpm's Users and Groups manual and Fedora's Users and Groups guideline give each family's way; the runs (upgrade from v0.7.1 with services running on Debian 13, Fedora 45, AlmaLinux 9) show the account, owners and services unchanged.
- Rejected: One branch per family: they would add the same files and edit the same nfpm entries, so taking two would conflict. Dropping RPM's pre-install.sh: rpm creates users only from rpmbuild-generated user() provides, which nfpm does not make, and EL8/EL9's rpm predates it. A hand-written base64 user() provide in the nfpm config: opaque, and EL8/EL9 would still need the script.
- Rests on: osctrl-branches-2026-12-22

### 2026-12-22-osctrl-detail-lives-in-commits-and-prs

**After the short reply, the contribution detail lives where it fits: commit messages, ready PR descriptions; the follow-up comment only links the branches and notes v0.7.2** (2026-12-22)

- Decided: Each branch's commit message carries its explanation and test results (amended, trees unchanged); a ready PR description per branch is in the Top's notes folder (osctrl-pr-<branch>.md); draft 7 is a short follow-up comment to issuecomment-7933679636: one line per branch with its compare link (main...grenudi:osctrl:<branch>), the v0.7.2 note, the general How-this-was-done note. Draft 6 stays as it was. Forking and pushing is the Top's to do on the author's word.
- Why: The author, 2026-12-22 02:58: 'now what we have in the draft is basically the same contribution work, and we make it where it fits, and rework the draft accordingly'; and 02:59: 'Fork and push'.
- Rejected: Re-posting draft 6's detail as a second comment: it would repeat the posted reply; the detail reads better beside the code it explains.
- Rests on: osctrl-branches-2026-12-22

### 2026-12-22-osctrl-suggestions-as-branches

**The reply points at three tested branches of osctrl's main instead of describing suggestions; its 'looks right' answers shrink to a line; nothing is pushed until the author says** (2026-12-22)

- Decided: Draft 6 of the reply: one line per 'looks right to me' answer, detail only for the pacman warning and the certificate move, and a link per suggestion to its branch (arch-sysusers-tmpfiles, arch-config-dir-mode, readme-single-machine), with no PR offer. The branches stay in ~/build/osctrl-upstream and as patches in upstream/jmpsec-osctrl/ until the author says to fork and push. This replaces the offer of 2026-12-21-answer-javuto-with-a-reply-and-an-offer.
- Why: The author, 2026-12-22: 'can we prepare a series of pr's based on his latest code so that we dont just hang suggestions like this in the air' ... 'if he needs it he has a convenient way of taking it'; and 'if it all basically looks good to me no need for such exess detail'.
- Rejected: An Arch-only preremove branch: three new scripts repeating the pre-remove bodies, for a risk (a version without a dot) osctrl's versions don't have. A local-only hardening branch: IPAddressDeny=any would break alert channels, OIDC/SAML, log sinks and the version check, which run even on one machine. A PR offer in the reply: the author wants no pressure; the branch link is enough.
- Rests on: osctrl-branches-2026-12-22

## Log

### 2026-12-21: osctrl's own Arch packages checked; reply drafted

Research lead (Lighthouse), on the author's turn of 2026-12-21 13:23 (from the brief's file time). Read #1319 at 724caf1 and javuto's comment of 2026-12-20; inspected his built packages (.PKGINFO, .INSTALL); tested a fresh install, the move from osctrl-arch, and the move keeping the certificate in archlinux systemd containers; read Arch, Debian and Fedora policy and pacman's NEWS. Recorded research osctrl-upstream-packaging-2026-12-21 with its page and test material, 6 sources, two decisions, item osctrl-upstream-packaging; drafted the reply in the notes folder. Nothing posted, no PR opened.

- Considered: A reply plus PRs now; nothing until the release ping; archiving now.
- Rejected: In the decisions.

## Open

- **Archive osctrl-arch once a release reaches packages.osctrl.net/arch** (waiting): javuto said he would ping on #1294 at the next release. v0.7.2 (2026-12-21) published no packages: its release run stopped at the upgrade test, which fetched v0.7.2 itself before it had assets, so packages.osctrl.net/arch still answers 404. The steps to move from this repository's package to his, keeping the certificate, are in [2026-12-21/](2026-12-21/README.md) and go into this README when it is archived.

## Sources

- arch-package-guidelines: [ArchWiki: Arch package guidelines](https://wiki.archlinux.org/title/Arch_package_guidelines), ArchWiki (2026). Taken from it: read 2026-12-21: configuration files in /etc (/etc/pkg); /opt/pkg for large self-contained packages; .install files for important messages; optdepends printed by pacman
- debian-policy-opersys: [Debian Policy, chapter 9: the operating system (UID and GID classes)](https://www.debian.org/doc/debian-policy/ch-opersys.html), Debian Policy editors (2026). Taken from it: read 2026-12-21: packages needing a dynamically allocated system user or group should use adduser --system (maintainer scripts)
- fedora-packaging-guidelines: [Fedora Packaging Guidelines: /opt, users and groups, default services](https://docs.fedoraproject.org/en-US/packaging-guidelines/), Fedora Project (2026). Taken from it: read 2026-12-21: /opt, /etc/opt and /var/opt are reserved for vendors (FHS); a package needing a system user shall install a sysusers.d/<package>.conf; only services needing no configuration may be enabled by default (DefaultServices)
- osctrl-1294-javuto-2026-12-20: [javuto on jmpsec/osctrl#1294, 2026-12-20 10:24 UTC: Arch packaging in #1319, questions](https://github.com/jmpsec/osctrl/issues/1294#issuecomment-7884960892), javuto (2026). Taken from it: read 2026-12-21: asks an Arch user's look at #1319, second eyes on initdb, chgrp, pre_remove, dependencies; asks why pacman fetches each .sig; will ping after the next release so osctrl-arch can be archived
- osctrl-pr-1319: [jmpsec/osctrl PR 1319: Build and publish Arch Linux packages with each release](https://github.com/jmpsec/osctrl/pull/1319), javuto (2026). Taken from it: read 2026-12-21 at merge 724caf1: nfpm archlinux packages from the DEB/RPM binaries and units under /opt/osctrl, useradd in pre_install, chgrp in post_install/post_upgrade, osctrl-initdb.service from osctrl-arch, a signed repository at packages.osctrl.net/arch with detached .sig per package
- pacman-news: [pacman NEWS](https://gitlab.archlinux.org/pacman/pacman/-/blob/master/NEWS), pacman developers (2026). Taken from it: read 2026-12-21: 6.0.0 package signatures are always retrieved even if embedded in the repo database (FS#33992); 6.0.1 fixed signature downloads after redirects (FS#71148, FS#71274); 6.1.0 repo-add no longer includes package signatures, --include-sigs restores it; 7.1.0 default SigLevel Required
- arch-wiki-systemd-presets: [ArchWiki: systemd - Enable installed units by default; systemd-tmpfiles](https://wiki.archlinux.org/title/Systemd), ArchWiki (2026). Taken from it: read 2026-12-12 (excerpt): by default Arch does not use systemd presets and does not enable most services on installation; tmpfiles.d is applied after install by a pacman hook. On the lab machine, /usr/share/libalpm/hooks holds 20-systemd-sysusers, 21-systemd-tmpfiles, 30-systemd-daemon-reload-system/-user and 35-systemd-udev-reload
- dh-installsystemd-trixie: [dh_installsystemd(1), debhelper, Debian trixie](https://manpages.debian.org/trixie/debhelper/dh_installsystemd.1.en.html), debhelper (2026). Taken from it: read 2026-12-12: installs a package's units and generates the maintainer-script snippets that enable and start them; --no-enable and --no-start opt out; the package's own postinst stays free of systemctl
