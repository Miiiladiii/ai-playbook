# Module — Operating production and infrastructure services

> Load for any project that touches servers, network services (DHCP, DNS, AD), monitoring
> (PRTG), ticketing (ManageEngine) or any service other people depend on.
> CORE.md always takes precedence.

## 1. What "read-only" means

**Read-only means no state change of any kind, side effects included.**

On production you may only:
- view files and directories: `cat`, `less`, `ls`, `stat`, `head`, `tail`;
- view status: `systemctl status`, `ss -tlnp`, `ip a`, `df`, `free`, `ps`, and `journalctl`
  with `-n` or `--since`;
- run config **syntax tests** that never load the config: `dhcpd -t -cf`, `nginx -t`,
  `named-checkconf`, `sshd -t`;
- make HTTP GET calls, rate-limited, that don't trigger workflows or notifications.

**Everything else is a write:**
- any start, stop, restart, reload or `kill -HUP`;
- installing, upgrading or removing any package, even a "harmless tool";
- creating, editing or moving any file, including temp files, `.bak` copies and editor swap
  files;
- `crontab`, `at` and timers;
- firewall, route or interface commands other than listing;
- forcing a log rotation or a vacuum;
- acknowledging, pausing or editing monitors;
- any API call other than GET;
- network scans.

**Unbounded reads need a limit.** `find /`, `grep -r` over logs, `tcpdump` and full-table
SQL each need one of `-n`, `--since`, `LIMIT`, `-c` or `timeout 30`. Never run them on a
server under load.

**If you are not sure whether a command has side effects, treat it as a write.**

## 2. Enforced, not promised

At G1, before any production access:

- **(a)** Investigation uses an account with **no sudo** and no write access to service
  config. The owner verifies this.
- **(b)** The agent never holds write credentials. No write-capable key, SSH key or
  forwarded agent can be reached from its environment. For an approved change, either the
  owner runs the write steps, or the owner issues a short-lived credential and revokes it
  afterwards.
- **(c)** The project settings deny these, except through an allowlisted wrapper:
  - `ssh`, `scp` and remote PowerShell sessions;
  - `sudo`;
  - `systemctl` (anything but `status`);
  - package managers;
  - `crontab`;
  - `iptables`, `nft`, `netsh` and `firewall-cmd`;
  - `Set-*`, `Remove-*` and `Restart-*` on remote sessions.

If (a), (b) or (c) is missing, say so at G1 and don't touch production.

**Rate-limit every production API call,** at the rate stated in the brief. Prevent account
lockout: never retry an authentication failure.

## 3. Discover before touching

For a service that is new to the owner, write `docs/services/<name>.md` using read-only
investigation only. It covers:
- what the service does and who depends on it;
- its upstream and downstream dependencies;
- its hosts, how it is deployed, and where its config lives;
- its logs, metrics and monitoring sensors;
- its backups, and whether a restore was ever tested;
- the owner, escalation contact and on-call;
- the safe restart procedure;
- known issues, and a snapshot of the current healthy state.

Write `UNKNOWN` for anything you don't know, and never guess. Ask the owner to book a
15-minute handover with whoever ran the service before.

Before reading a config or log, locate secrets with counts only (`grep -c` or `grep -l`,
never printing the matched text), then **read it only through a masking filter**, e.g.
`sed -E "s/(pass|secret|token|key)([^=:]*)[=:].*/\1\2=***MASKED***/I" file`.
Never read credential stores, private keys, `shadow` or dumps. Keep log extracts to the
lines you need, with personal data masked.

**Configuration drift.** Keep a redacted read-only snapshot of each service's config in the
repo (`configs/<host>/…`). **Never create a git repo on a production host.** Before any
change, compare the live config with the snapshot. If they differ, someone changed it by
hand, so stop and find out who and why.

## 4. Changes (G3)

**The approver.** A change is approved only when the record names the **service owner or
manager as approver** and, where a company change process exists (CAB, ManageEngine
Change), links the official ticket. The owner's "yes" alone is never enough.

**The change record, `docs/changes/CHANGE-NNN.md`, contains:**
- the goal and the exact steps;
- the target hosts, by full name;
- the blast radius;
- pre-checks and a capture of the pre-change state (status, ports, key metrics — for
  example free DHCP leases per scope);
- a backup, taken **and verified restorable**;
- the validation command to run before reload (`dhcpd -t`, `nginx -t`), and reload vs
  restart, with the reason;
- the rollback steps, marked tested or `ROLLBACK UNTESTED`;
- the point of no return (for example leases handed out, DNS TTLs cached);
- the success check;
- abort criteria with a time box ("not healthy within 10 minutes → roll back");
- which alerts will fire, and the monitoring maintenance window;
- who is informed.

**When a change may run:**
- One change at a time, the smallest possible.
- Test or staging first. If there is none, the record says so.
- No start unless the owner **and** the escalation contact are reachable for the whole
  watch period.
- Never near the end of a workday, before the weekend (Thursday or Friday) or a holiday, or
  during a freeze (Nowruz, sale campaigns).

**How to execute:**
- Run **one command at a time**, show its output, and wait for the owner's "next". Never
  chain production commands with `;`, `&&`, scripts or loops.
- Before each production command, run `hostname; whoami; date` and check them against the
  record.
- Never act on several hosts at once unless the record lists every host and a **canary**
  goes first and passes.

**Changes that can cut access.** These are firewall, sshd, network, routing, DNS or DHCP on
the management network, VPN, and AD auth.
- Before starting, name and **test** out-of-band access (console, iLO/iDRAC, hypervisor).
- Keep a second session open.
- Validate the config first.
- Arm an automatic revert (`iptables-apply`, or `at now + 5 min` restoring the saved
  config). Cancel it only after the success check passes from a **new** session.

**After the change:**
- Verify health with evidence, and diff it against the captured pre-change state.
- Watch it for the stated period.
- If the success check fails, **roll back first**; don't debug live.
- Update the config snapshot in the same commit as the record.

## 5. Monitoring is the safety net

- Pausing, acknowledging, muting, editing or deleting a sensor, alert or notification is a
  production change (G3).
- After a change, confirm the affected sensors are green **and not paused**, with evidence.
- Before trusting that a service is healthy, confirm its sensor has recent data.

## 6. Incidents

1. **Within 5 minutes,** tell the service's escalation contact, even if the cause is
   unknown.
2. **Investigate read-only.** Never restart "to see if it helps" without approval.
3. **Time box.** If the cause isn't clear within 15 minutes, escalate and hand over.
4. **The fix** is a shortened change record, approved by the service owner. The only
   pre-approved actions are the ones already written in that service's runbook.
5. **Afterwards:** a blameless post-mortem and one preventive action.

**Outside a change,** "something unexpected in production" means: stop changing things,
continue read-only, and report.

## 7. Cleanup

Before the session ends, list and remove everything this session started or created on any
server:
- background processes;
- scheduled jobs;
- temp files;
- `.bak` files (keep the ones a change record lists);
- open SSH sessions.

Then report "Left running on production: none" or give the list.
