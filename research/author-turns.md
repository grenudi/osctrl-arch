# The author's turns on the osctrl packaging work (2026-12-21 and 2026-12-22)

His words as he said them, each with its moment, in order. They answer javuto's questions on [jmpsec/osctrl#1294](https://github.com/jmpsec/osctrl/issues/1294) about the Arch packages of [#1319](https://github.com/jmpsec/osctrl/pull/1319), and led to the research in this folder, the branches in [`contributions/`](../contributions/README.md) and the post in [`actions-taken/2-…`](../actions-taken/2-short-reply-on-1294.md). Each says what it led to.

## 2026-12-21T13:23:53+01:00

Led to: [the research of 2026-12-21](2026-12-21/README.md)

> yes. lets ask lighthouse or other agent with this context to analyze each point , and compose a research where each point is analyzed like the author of osctrl asks, and the research researches (reuses previous research for arch if it was written somewhere) the best proper way for each distro family that are concern here , and compares how it was properly done for arch package without sideffect-scripts that touch/init system outside packaging/distro ways, and if there something similar going on with the osctrl or its already done the best way possible, the proper distro way. and the research goes to possible courses of actions, where we might propose some pr's if needed, or just form some replies and test if his arch package can be already used like from [grenudi] repo meaning we can archive it. and so on. what i may have forgot ? do you get the direction ?

## 2026-12-21T13:58:44+01:00

Led to: [the research of 2026-12-21](2026-12-21/README.md)

> on the draft . "pre_remove: your reading is right" - " looks right to me" . we never claim anything global, like "thats how it is in the world. thats what the world is" and so on, we only have our small perspective and we are always open and prominent that this is only a perspective

## 2026-12-21T14:02:01+01:00

Led to: [the research of 2026-12-21](2026-12-21/README.md)

> also a collapsable note on how it was done, would be appropriate as we did before, enchanced that, im not an expert in any of these fields and dont claim to be

## 2026-12-21T14:03:25+01:00

Led to: [the research of 2026-12-21](2026-12-21/README.md)

> the parts where we refference some knowledge can be made into actual references to where did we got that picture, instead of just wordings "looks right to me. As far as I know, pacman "

## 2026-12-21T14:16:52+01:00

Led to: [the research of 2026-12-21](2026-12-21/README.md)

> "What worked for me was copying the old key and certificate ..." does that part makes sense regardless of our arch package ? i mean, no one is using our arch package instead of us, if this talks only about scenario of moving from our package to his this can be dropped, if its universal and talks about any previous installment of osctrl and how it can move to a proper packaged installment than it fits. which is it, do i get it right, what am i missing ?

## 2026-12-22T00:27:20+01:00

Led to: [the research of 2026-12-21](2026-12-21/README.md)

> "* `osctrl-initdb.service`: compared with osctrl-arch's [unit](...), [yours](...) is the same step with two extra conditions, so it looks tighter than mine. In my test it made the cluster with C.UTF-8, UTF8 and data checksums.
> * `post_install`/`post_upgrade`" can we make mentions of files like these into links onto real code exerpts of his own pr on github or something ?
> 
> "* a `tmpfiles.d` file with `d /opt/osctrl/config 0750 root osctrl`, and a `z` `… 0640 root osctrl` line per config;
> * a `sysusers.d` file for the user."
> 
> and parts like this being real collapseble code exerpts, if these files arent too big we can depict them in full in collapsed element.
> and think of the rest of the message in that way. how also we can make it visually more readable, less dense without losing detail

## 2026-12-22T00:35:28+01:00

Led to: [the research of 2026-12-21](2026-12-21/README.md)

> [quoting the note's bullets: what was tested (run 50747090712 at 79dde56 against 724caf1), how (four container runs), the public script and logs, "the sources are linked where each point uses them"]
> 
> this doesnt belong in how it was done. this "how it was done" is aimed to be more general, and these are too project specific .
> ", building on what I learned packaging osctrl for Arch in grenudi/osctrl-arch." in that sense this part can also be replaced with something like: . for each subject, programming language, software, package, concept, i make a small-to extended research before acting with llms, then design/tests based on the research, then action based on the research->design/tests. i say that so its perfectly clear that im not an expert, that level of detail that comes from my works comes from such approach and not from me knowing a lot of things, and the approach isnt perfect, it still not better that hands on experience. Giving all that, thank you for communicating with me.
> 
> what do you think ?

## 2026-12-22T00:44:12+01:00

Led to: the decision [2026-12-22-osctrl-suggestions-as-branches](README.md#2026-12-22-osctrl-suggestions-as-branches)

> can we prepare a series of pr's based on his latest code so that we dont just hang suggestions like this in the air ?
> "On Arch I think it could be declared instead of scripted." and does it make sense or it perceives as awkward and rude ? i mean, we dont want to suggest like it matters for us that the author will take it in, it doesnt, im just weighing would it be a more convenient way to read the suggestion, it will be in the flash in the actual code base, and if he needs it he has a convenient way of taking it. what do you think ?
> 
> another point about "[quoting draft 5's answers: initdb, chgrp, pre_remove, dependencies, /opt, hardening, .sig, the certificate move, small things, From here, the author-only notes]" if it all basically "looks good to me" no need for such exess detail, code exerpts and prases why its even better, just looks good to me, we havent noticed any friction, we have nothing to add of value
> 
> ## His turn, 2026-12-22 (why DEB and RPM untouched?)
> 
> "with DEB and RPM untouched" why they are untouched, is it because it is already established codebase of the author ? i mean, if its easy for us giving that we already have some context, research, have links to the proper ways of those distros, and already have some pipelines for testing in containers, isnt it the same as arch, just a contribution where we can help and where it will help and will not be unasked stepping on his foot ?

## 2026-12-22T00:48:53+01:00

Led to: the decision [2026-12-22-osctrl-declared-account-for-every-family](README.md#2026-12-22-osctrl-declared-account-for-every-family)

> "with DEB and RPM untouched" why they are untouched, is it because it is already established codebase of the author ? i mean, if its easy for us giving that we already have some context, research, have links to the proper ways of those distros, and already have some pipelines for testing in containers, isnt it the same as arch, just a contribution where we can help and where it will help and will not be unasked stepping on his foot ?

## 2026-12-22T02:54:07+01:00

Led to: the decision [2026-12-22-osctrl-1294-answered-with-the-short-reply](README.md#2026-12-22-osctrl-1294-answered-with-the-short-reply)

> what is the absolute minimum that is asked of me by the author ?

## 2026-12-22T02:56:09+01:00

Led to: the decision [2026-12-22-osctrl-1294-answered-with-the-short-reply](README.md#2026-12-22-osctrl-1294-answered-with-the-short-reply)

> post this short reply for now

## 2026-12-22T02:58:40+01:00

Led to: the decision [2026-12-22-osctrl-1294-answered-with-the-short-reply](README.md#2026-12-22-osctrl-1294-answered-with-the-short-reply)

> "in case it's handy: sysusers-tmpfiles, or Arch alone: arch-sysusers-tmpfiles." is this supposed to be a link to the actual branches and code ? dont we have fork and branches as a new repo under grenudi so we can have actual links, or how do we have it ? also lets rework the draft given that we already made a short comment, now what we have in the draft is basically the same contribution work, and we make it where it fits, and rework the draft accordingly

## 2026-12-22T02:59:41+01:00

Led to: the decision [2026-12-22-osctrl-1294-answered-with-the-short-reply](README.md#2026-12-22-osctrl-1294-answered-with-the-short-reply)

> Fork and push

## 2026-12-22T03:13:52+01:00

Led to: moving this work here, out of linux-phone-oco

> what is this info doing in linux-phone-oco ? "What I tested is in each commit message, with the logs in [linux-phone-oco/docs](https://github.com/linux-phone-oco/docs/tree/913232c/research/osctrl-upstream-packaging/2026-12-22)." it has nothing to do with it. what is more appropriate place that we have where we can move it and clean up the lpoco git history from this ?

## 2026-12-22T03:14:54+01:00

Led to: rewinding linux-phone-oco/docs main to its state before this work. Answering "How should linux-phone-oco/docs drop the osctrl work?", the options being to rewind main to #1398 or to land a removal commit only:

> Rewind main to #1398
