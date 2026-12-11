# Two issue drafts for jmpsec/osctrl (2026-12-11)

**Not posted.** These are drafts for the author to read, change and post himself, or drop.

javuto asked for them in [jmpsec/osctrl#1294 (comment)](https://github.com/jmpsec/osctrl/issues/1294#issuecomment-7635618424) on 2026-12-11. He wants one issue for each problem we noticed while packaging osctrl for Arch Linux.

What was checked before writing:
- **The code.** A clone of jmpsec/osctrl at the tag v0.7.1, which is commit [`8921eea`](https://github.com/jmpsec/osctrl/commit/8921eea6adb4567882e117e95473f76aeb93b359). On 2026-12-11 that is also the tip of `main`. Every osctrl link below is pinned to that commit.
- **osctrl-arch.** Its links are pinned to [`be256c7`](https://github.com/grenudi/osctrl-arch/commit/be256c71880157d22acd4647c3daf75a54b9089c), the current `main`.
- **Earlier issues and PRs.** I searched osctrl's issues and PRs for: stats.osctrl.net, version check, air-gapped, airgap, offline, latest release, query dispatch cache, cli --db query, query pending, QueryDispatch.
  - No issue covers either problem.
  - Related PRs are linked in each draft: #786, #788, #957 and #990.
- **Titles.** They follow osctrl's own style. Changes are named with a verb ("Add …", as in #1297–#1302). Bugs are written as a sentence saying what happens ("… does X, so Y", as in #1248 and #1249).
- **Issue 1's log lines.** I ran `osctrl-tls` from the osctrl 0.7.1-2 Arch package in a container to capture them. That package builds osctrl's v0.7.1 source unchanged.
- **Issue 2's timings.** They come from four CI runs of osctrl-arch, linked in the draft.

Each body is in a fence, ready to paste. The fence lines themselves are not part of the body.

---

## Issue 1

**Title:**

```text
Add a flag to turn off the startup release check against stats.osctrl.net
```

**Body:**

````markdown
When `osctrl-tls` and `osctrl-api` start, they request `https://stats.osctrl.net/version_data.json` to see whether a newer release exists. I could not find a flag or an environment variable that turns this off.

On a host that is not allowed to reach the internet, every start logs an error. When a firewall drops the packets, the request waits 10 seconds before it gives up. The check runs in its own goroutine, so it does not delay startup. The only effects are the outbound request and the error line. On locked-down and air-gapped installs, an outbound request can still raise an alert or need an exception.

### Where it is (v0.7.1)

- The URL and the 10-second timeout: [`pkg/version/version.go#L20-L22`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/pkg/version/version.go#L20-L22).
- `osctrl-tls` starts the check at [`cmd/tls/main.go#L1075`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/cmd/tls/main.go#L1075). The check itself is at [`cmd/tls/main.go#L177-L190`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/cmd/tls/main.go#L177-L190).
- `osctrl-api` starts the same check at [`cmd/api/main.go#L2118`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/cmd/api/main.go#L2118). The check itself is at [`cmd/api/main.go#L284-L297`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/cmd/api/main.go#L284-L297).
- With `--health-enabled`, `osctrl-api` also fetches the same URL at start and then every 24 hours: [`cmd/api/main.go#L467-L483`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/cmd/api/main.go#L467-L483).
- The check was added in #786 and #788.
- `osctrl-tls --help` and `osctrl-api --help` in 0.7.1 list no option for it. I searched the output for "version", "release", "check" and "stats".

<details><summary>What osctrl-tls 0.7.1 logs when a firewall drops the request (10 seconds)</summary>

```
{"level":"info","time":"2026-12-11T22:33:27Z","caller":"github.com/jmpsec/osctrl/cmd/tls/main.go:178","message":"Checking for the latest release..."}
{"level":"error","error":"Get \"https://stats.osctrl.net/version_data.json\": context deadline exceeded","time":"2026-12-11T22:33:37Z","caller":"github.com/jmpsec/osctrl/cmd/tls/main.go:181","message":"Error retrieving latest release information"}
```

</details>

<details><summary>What it logs with no network at all (it fails at once)</summary>

```
{"level":"info","time":"2026-12-11T22:33:47Z","caller":"github.com/jmpsec/osctrl/cmd/tls/main.go:178","message":"Checking for the latest release..."}
{"level":"error","error":"Get \"https://stats.osctrl.net/version_data.json\": dial tcp: lookup stats.osctrl.net: Temporary failure in name resolution","time":"2026-12-11T22:33:47Z","caller":"github.com/jmpsec/osctrl/cmd/tls/main.go:181","message":"Error retrieving latest release information"}
```

</details>

### Steps to reproduce

No database is needed to see the check. I used `osctrl-tls` 0.7.1 in a container and pointed `stats.osctrl.net` at an address that does not answer:

```
docker run --rm --add-host stats.osctrl.net:10.255.255.1 \
  -v /path/to/osctrl-0.7.1/bin:/b:ro archlinux:latest \
  timeout 20 /b/osctrl-tls --db-host 127.0.0.1
```

With `--network none` in place of `--add-host …`, you get the second log above.

- **What I saw:** "Checking for the latest release..." and, 10 seconds later, "Error retrieving latest release information". The service keeps starting meanwhile; here it keeps retrying the missing database.
- **What I expected:** a way to start without the request.

### What would help

This is only a suggestion; please shape it as you see fit. One option that skips the request is enough, for example a flag `--release-check` with an environment variable, defaulting to on so that nothing changes for current installs. When it is off, both services would skip `checkLatestRelease`. `osctrl-api` would also skip the health refresh. The health page could then show the upgrade block as not checked: `UpgradeInfo` already has a `Checked` field ([`pkg/health/version.go#L16`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/pkg/health/version.go#L16)).

Today the Arch package in [grenudi/osctrl-arch](https://github.com/grenudi/osctrl-arch) blocks the request with systemd: `IPAddressDeny=any` and `IPAddressAllow=localhost` in [`osctrl-tls.service#L19-L20`](https://github.com/grenudi/osctrl-arch/blob/be256c71880157d22acd4647c3daf75a54b9089c/packaging/arch/osctrl-tls.service#L19-L20) and [`osctrl-api.service#L20-L21`](https://github.com/grenudi/osctrl-arch/blob/be256c71880157d22acd4647c3daf75a54b9089c/packaging/arch/osctrl-api.service#L20-L21). That stops the request, but the error is still logged on every start.

<details><summary>How this was found</summary>

I found this with the help of Claude Code (Claude Opus 5.5), using an agent setup that is public as [ideal-agent](https://github.com/grenudi/ideal-agent), while packaging osctrl for Arch Linux in [grenudi/osctrl-arch](https://github.com/grenudi/osctrl-arch). I read and checked everything above myself before posting.

</details>
````

---

## Issue 2

**Title:**

```text
`osctrl-cli --db query run` does not clear the query dispatch cache, so the node gets the query up to 2 minutes late
```

**Body:**

````markdown
A query started with `osctrl-cli --db query run` reaches the node only after the node's "no pending queries" entry in osctrl-tls's query dispatch cache expires. That takes 2 minutes by default. A query started through `osctrl-api` (the web UI, or `osctrl-cli` in its default `--api` mode) clears that entry, so the node should get it at its next check-in.

### Where it is (v0.7.1)

- `Queries.CreateNodeQueries` clears the cache for the targeted nodes only when `q.Cache` is set: [`pkg/queries/queries.go#L545-L549`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/pkg/queries/queries.go#L545-L549).
- `osctrl-tls` sets `Cache` at [`cmd/tls/main.go#L426-L430`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/cmd/tls/main.go#L426-L430). `osctrl-api` sets it at [`cmd/api/main.go#L542`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/cmd/api/main.go#L542). The API's query handler also clears the cache itself, at [`cmd/api/handlers/queries.go#L302`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/cmd/api/handlers/queries.go#L302).
- In `--db` mode, `osctrl-cli` creates the queries manager without a cache: [`cmd/cli/main.go#L2533`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/cmd/cli/main.go#L2533). The `--db` path of `runQuery` then calls `CreateNodeQueries` at [`cmd/cli/query.go#L310`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/cmd/cli/query.go#L310). Nothing clears the entry.
- While the entry is there, osctrl-tls answers the node with no queries: [`pkg/queries/query-dispatch-cache.go#L71-L73`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/pkg/queries/query-dispatch-cache.go#L71-L73). The entry lives for `DefaultQueryDispatchTTL`, which is 2 minutes: [`#L29-L32`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/pkg/queries/query-dispatch-cache.go#L29-L32).
- The `--db` path of `carve run` makes the same call, at [`cmd/cli/carve.go#L430`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/cmd/cli/carve.go#L430). I did not test carves.
- The help text of `--db` already warns about the same delay for environment edits (up to 5 minutes): [`cmd/cli/main.go#L120`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/cmd/cli/main.go#L120). It does not mention queries.
- #990 fixed the same kind of missing cache clear for the console and the file explorer.

<details><summary>The part of runQuery that runs in --db mode (cmd/cli/query.go, shortened)</summary>

```go
if dbFlag {
	// ...
	if err := queriesmgr.Create(&newQuery); err != nil { /* ... */ }
	// ...
	if len(targetNodesID) != 0 {
		if err := queriesmgr.CreateNodeQueries(targetNodesID, newQuery.ID); err != nil { /* ... */ }
	}
```

`queriesmgr` here comes from `queries.CreateQueries(db.Conn)`, so its `Cache` is nil.

</details>

### What we saw

The CI of [grenudi/osctrl-arch](https://github.com/grenudi/osctrl-arch) boots a clean Arch system and enrolls the local `osqueryd` in the environment `local`, which uses the default 60-second query interval. Its test, [`smoke.sh#L51-L55`](https://github.com/grenudi/osctrl-arch/blob/be256c71880157d22acd4647c3daf75a54b9089c/packaging/test/smoke.sh#L51-L55), starts one query with `osctrl-cli --db query run`. It then waits until `distributed_queries.executions` is above 0. In each of four runs that took about 120 seconds, not one interval of 60 seconds or less:

| CI run | Node enrolled | Query answered | Wait |
|---|---|---|---|
| [48315109333](https://github.com/grenudi/osctrl-arch/actions/runs/48315109333) | 13:47:43.5 | 13:49:43.6 | 120.2 s |
| [47761098956](https://github.com/grenudi/osctrl-arch/actions/runs/47761098956) | 06:12:37.6 | 06:14:37.5 | 119.9 s |
| [47743447779](https://github.com/grenudi/osctrl-arch/actions/runs/47743447779) | 03:43:31.2 | 03:45:30.6 | 119.3 s |
| [47738920890](https://github.com/grenudi/osctrl-arch/actions/runs/47738920890) | 03:01:30.9 | 03:03:30.7 | 119.8 s |

The query is started right after the "enrolled" line, so the wait is measured from just before `osctrl-cli` runs. We did not time a query started through the API in the same setup.

<details><summary>The test's lines in one run (48315109333)</summary>

```
2026-12-09T13:47:43.4686079Z   ok  osqueryd enrolled as f21783cd91b6 (EC22F312-AC7C-B6DE-9EE3-5A40EB3F89C6)
2026-12-09T13:49:43.6189963Z   ok  the on-demand query was answered
```

</details>

### Steps to reproduce

1. Run `osctrl-tls` with Redis, and enroll one node in an environment with the default query interval (60 s). Let it check in once.
2. Start a query in DB mode:
   `osctrl-cli --db query run --env ENV --uuid UUID --query "SELECT version FROM osquery_info;"`
3. Watch `executions` for that query in `distributed_queries`.

- **What I saw:** the node answers about 2 minutes later.
- **What I expected:** the node answers at its next check-in, as it does when the query is started through the API.

Two things work around it today: using `--api` mode, or lowering the TTL with `osctrl-tls --query-dispatch-ttl` (`QUERY_DISPATCH_TTL`), [`pkg/config/flags.go#L107-L112`](https://github.com/jmpsec/osctrl/blob/8921eea6adb4567882e117e95473f76aeb93b359/pkg/config/flags.go#L107-L112).

### What would help

This is only a suggestion; please choose what fits. In `--db` mode, `osctrl-cli` could connect to the same Redis as `osctrl-tls` and set `queriesmgr.Cache`, so `CreateNodeQueries` clears the entries as it does in the API. If `--db` mode should stay database-only, a sentence in the `--db` help, like the one about environment edits, would at least explain the delay.

<details><summary>How this was found</summary>

I found this with the help of Claude Code (Claude Opus 5.5), using an agent setup that is public as [ideal-agent](https://github.com/grenudi/ideal-agent), while packaging osctrl for Arch Linux in [grenudi/osctrl-arch](https://github.com/grenudi/osctrl-arch). I read and checked everything above myself before posting.

</details>
````
