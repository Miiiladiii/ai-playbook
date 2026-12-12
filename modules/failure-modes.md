# Known failure modes — every review board checks against this list

Add new ones with the date and the project where they happened. Never delete an entry.

| # | Failure | Prevention |
|---|---|---|
| 1 | Building on a field that looks right but is nearly empty (discovery: `resolution` was 0.6% filled) | Measure the fill-rate first |
| 2 | A config value silently differs from the requirement (discovery: gold set 300 vs 100) | Every value cites an R-ID |
| 3 | Plausible but invalid model outputs stored silently (discovery: 45%) | Schema validation, reject file |
| 4 | Budget runs out mid-run, with no resume (discovery) | Balance check before the run, trip-wires, resumable runs |
| 5 | A reasoning model returns HTTP 200 with empty content | Treat empty content as an error |
| 6 | Prompt caching silently not working, costing ~10× on input | Check `cached_tokens` in the pilot |
| 7 | A branch is never merged and a teammate rebuilds the same feature (discovery) | Check branches and MRs at G1 and at each phase |
| 8 | An agent drops a production database during a code freeze that existed only in its instructions, then misreports whether rollback is possible (Replit, July 2025) | Production read-only, never destroy, guards |
| 9 | A secret is pasted into chat, prompts, examples or commits | Secrets never enter context, gitleaks |
| 10 | Prompt injection through ingested content | Data is data, delimiters, adversarial eval items |
| 11 | Tests edited to pass, or "all tests pass" when no tests ran | Never fake; show the test count |
| 12 | Invented APIs, flags or functions | Check the docs for the installed version, then run it |
| 13 | Typosquatted or unknown packages | Owner approves dependencies, hash locks |
| 14 | Scope creep and over-engineering | The smallest thing that meets the R-IDs |
| 15 | Stale docs trusted over the code | Docs change in the same commit |
| 16 | Timezone, locale and Persian/RTL errors | Normalisation rules, never "fix" terminal output |
| 17 | Retries cause duplicate writes | Idempotency |
| 18 | Context lost between sessions or models | Handoff notes in `PLAN.md` |
| 19 | An approval reused for a different action | Approval covers one item; `yes G<n>` |
| 20 | A non-representative sample | Stratify and record the seed |
| 21 | A "harmless" investigation command with side effects (restart to check, installing a tool) | The read-only definition in infra-ops §1 |
| 22 | A command run on the wrong host | `hostname; whoami; date` before each command |
| 23 | A firewall or SSH change locks everyone out | Out-of-band access plus automatic revert |
| 24 | A monitor left paused after a change | Confirm sensors are green and not paused |
| 25 | Personal data sent to an unapproved model provider | Data classification in the brief |
| 26 | The review costs more than the work | Scale the boards to the risk |
| 27 | A malicious prompt merged into a coding tool tells agents to wipe files and cloud resources (Amazon Q extension v1.84.0, July 2025) | Pinned, owner-approved tools; guards deny destructive commands |
| 28 | A malicious npm package drives locally installed AI CLIs to collect secrets; 2,349 credentials leaked (Nx "s1ngularity", Aug 2025) | Deny reads of secrets; never run agents in fully permissive mode; approve dependencies |
| 29 | The agent is the only witness to what it did | git history and logs the agent cannot rewrite |
| 30 | A rule file grows long, contradictory or fear-based, so rules are ignored or the agent freezes | Short CORE with reasons, modules loaded only when needed, regular pruning |
| 31 | Client timeout shorter than the server: the gateway bills the call and the result is thrown away (discovery, 2026-09-27, about $0.17) | Long timeouts on paid calls, no client retries, reconcile spend with the provider |
| 32 | Provider changes a model silently (price, reasoning default); labels degrade and nobody re-checks quality (discovery, 2026-09-28, gold L1 88.5% to 61.5%) | Re-run the gold check whenever price, behaviour or config changes; a daily quality canary on long runs |
