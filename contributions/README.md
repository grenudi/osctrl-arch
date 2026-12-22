# contributions/ — changes offered to jmpsec/osctrl

Changes to osctrl itself that came out of [the research](../research/README.md) on its own Arch packages. Each is one commit on jmpsec/osctrl's main (`dbd3c6b`, v0.7.2), pushed to our fork [grenudi/osctrl](https://github.com/grenudi/osctrl) (forked 2026-12-22 on the author's word) and kept here as a patch. No pull request is open; a comment linking them is drafted, and posting it is the author's call. Each commit message carries its own explanation and test results.

| Branch | Compare | Patch | What it does |
|---|---|---|---|
| `arch-config-dir-mode` | [main...grenudi:osctrl:arch-config-dir-mode](https://github.com/jmpsec/osctrl/compare/main...grenudi:osctrl:arch-config-dir-mode) | [arch-config-dir-mode.patch](arch-config-dir-mode.patch) | Ship /opt/osctrl/config as 0750 in the Arch Linux packages (ends pacman's directory permissions warning) |
| `arch-sysusers-tmpfiles` | [main...grenudi:osctrl:arch-sysusers-tmpfiles](https://github.com/jmpsec/osctrl/compare/main...grenudi:osctrl:arch-sysusers-tmpfiles) | [arch-sysusers-tmpfiles.patch](arch-sysusers-tmpfiles.patch) | Declare the osctrl account and config group on Arch Linux (sysusers.d, tmpfiles.d instead of install scripts) |
| `readme-single-machine` | [main...grenudi:osctrl:readme-single-machine](https://github.com/jmpsec/osctrl/compare/main...grenudi:osctrl:readme-single-machine) | [readme-single-machine.patch](readme-single-machine.patch) | README: the osctrl package on one machine, moving an existing install onto it, the Arch key's fingerprint |
| `sysusers-tmpfiles` | [main...grenudi:osctrl:sysusers-tmpfiles](https://github.com/jmpsec/osctrl/compare/main...grenudi:osctrl:sysusers-tmpfiles) | [sysusers-tmpfiles.patch](sysusers-tmpfiles.patch) | Declare the osctrl account and config folder with sysusers.d and tmpfiles.d, applied each family's way (Arch hooks, DEB postinst, RPM's compat script) |

`sysusers-tmpfiles` and `arch-sysusers-tmpfiles` are alternatives (the first for every family, the second for Arch alone) and conflict with each other; either one merges cleanly with the other two.

## Where each stands

### arch-config-dir-mode

- Ship /opt/osctrl/config as 0750 in the Arch Linux packages (ends pacman's directory permissions warning)
- State: ready, carried in grenudi-osctrl/arch-config-dir-mode; https://github.com/jmpsec/osctrl/compare/main...grenudi:osctrl:arch-config-dir-mode
- Waits on: the author posting draft 7 (reply-1294-follow-up), then javuto's choice
- Pushed to the fork grenudi/osctrl on 2026-12-22 as 25aa7cfb (one commit on main dbd3c6b, 0 behind; compare checked). No PR opened; a ready pull-request description is in [arch-config-dir-mode.pr.md](arch-config-dir-mode.pr.md).

### arch-sysusers-tmpfiles

- Declare the osctrl account and config group on Arch Linux (sysusers.d, tmpfiles.d instead of install scripts)
- State: ready, carried in grenudi-osctrl/arch-sysusers-tmpfiles; https://github.com/jmpsec/osctrl/compare/main...grenudi:osctrl:arch-sysusers-tmpfiles
- Waits on: the author posting draft 7 (reply-1294-follow-up), then javuto's choice
- Pushed to the fork grenudi/osctrl on 2026-12-22 as 2565ebad (one commit on main dbd3c6b, 0 behind; compare checked). No PR opened; a ready pull-request description is in [arch-sysusers-tmpfiles.pr.md](arch-sysusers-tmpfiles.pr.md).

### readme-single-machine

- README: the osctrl package on one machine, moving an existing install onto it, the Arch key's fingerprint
- State: ready, carried in grenudi-osctrl/readme-single-machine; https://github.com/jmpsec/osctrl/compare/main...grenudi:osctrl:readme-single-machine
- Waits on: the author posting draft 7 (reply-1294-follow-up), then javuto's choice
- Pushed to the fork grenudi/osctrl on 2026-12-22 as c3b78e13 (one commit on main dbd3c6b, 0 behind; compare checked). No PR opened; a ready pull-request description is in [readme-single-machine.pr.md](readme-single-machine.pr.md).

### reply-1294

- The short reply to javuto on #1294: initdb, chgrp, pre_remove, dependencies and .sig files look right; the pacman folder-mode warning
- State: sent; https://github.com/jmpsec/osctrl/issues/1294#issuecomment-7933679636
- Sent: 2026-12-22
- Waits on: javuto's release ping, for archiving grenudi/osctrl-arch
- Posted on the author's word; he chose this minimum reply over a longer draft. Its text: [actions-taken/2](../actions-taken/2-short-reply-on-1294.md). Next: at javuto's release ping, archive osctrl-arch with the move steps ([decision](../research/README.md#2026-12-21-osctrl-arch-is-archived-after-the-next-release-with-move-steps)). v0.7.2 published no packages.

### reply-1294-follow-up

- A follow-up comment on #1294: the four branches, one line each with its compare link, and the v0.7.2 note
- State: draft
- Waits on: the author's word to post draft 7
- Drafted (237 words, kept outside this repository until posted); its four compare links are live since the fork and push of 2026-12-22.

### sysusers-tmpfiles

- Declare the osctrl account and config folder with sysusers.d and tmpfiles.d, applied each family's way (Arch hooks, DEB postinst, RPM's compat script)
- State: ready, carried in grenudi-osctrl/sysusers-tmpfiles; https://github.com/jmpsec/osctrl/compare/main...grenudi:osctrl:sysusers-tmpfiles
- Waits on: the author posting draft 7 (reply-1294-follow-up), then javuto's choice
- Pushed to the fork grenudi/osctrl on 2026-12-22 as f6f59b07 (one commit on main dbd3c6b, 0 behind; compare checked). No PR opened; a ready pull-request description is in [sysusers-tmpfiles.pr.md](sysusers-tmpfiles.pr.md).

