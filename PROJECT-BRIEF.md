# Project Brief — <project name>

> Fill in what you know and write `UNKNOWN` for the rest. The AI investigates and asks.
> Never paste passwords, tokens or keys here. Say only *where* they are kept.

## 1. Description

A few sentences on what the service or project is and what you need to do.
Example: "DUEMS is a service in our company's infrastructure. My manager handed it to me. I
must keep it healthy, fix it when it breaks, and make changes when asked. I have only heard
its name."

## 2. Type of work (tick every one that applies) → modules to load

- [ ] Build something new → `engineering`
- [ ] Operate or maintain a service → `infra-ops`, `engineering`
- [ ] Fix an incident → `infra-ops`
- [ ] Change or improve a service → `infra-ops`, `engineering`
- [ ] Data analysis or AI → `ai-and-data`, `engineering`

## 3. Goal and definition of done

What must be true when the work is finished? Use numbers where you can, or write `UNKNOWN`
and the AI will propose them at G1.

## 4. Original requirements

Paste every message from your manager or the requester here, word for word, with its date
and how it reached you. The AI moves them into `docs/requirements/REQUIREMENTS.md`.

## 5. People

| Role | Name |
|---|---|
| Owner | Milad Sheikh (Technical Support, company) |
| Manager / approver for production changes | <> |
| Human reviewer for sign-offs | <> |
| Teammates also working on this | <> |
| Who ran this service before (ask for a 15-minute handover) | <> |

## 6. Where it lives (any one entry is enough)

- Hostname, IP or URL:
- Git repo or config location:
- VM, container or namespace name:
- Monitoring sensor or dashboard name:
- How I reach it from my laptop (VPN? jump host?): Windows, Git Bash and PowerShell

## 7. What "healthy" means

- How users notice that it is broken:
- Known problems or recent incidents:
- Test or staging copy: yes (where?) / none / UNKNOWN
- My on-call duty for it:

## 8. Systems, access and data

| System | Prod or test (who confirmed?) | My access (read / write / none) | Where the credential is kept | Data class (public / internal / confidential / personal) | Approved model providers for this data |
|---|---|---|---|---|---|
| <> | prod | read | `.env` / vault | personal | <ask security> |

- Rate limit for production APIs: <e.g. 5 requests/s>

## 9. Money (only if this project uses AI or paid resources)

| Paid resource | Hard budget | Spend cap set at the provider? | Model allowlist on the key? |
|---|---|---|---|
| AI gateway key (one per project) | $<> | yes / no | yes / no |

**Approved model families** (the defaults the owner chose on 2026-09-27). The AI reads
the exact ids and prices from the gateway catalog at G1, then ranks them by measured cost
per valid output. `[verify-live]`
- GLM (`z-ai/…`)
- Gemma (`google/gemma…`)
- DeepSeek (`deepseek/…`)
- Qwen (`qwen/…`)

Rule: use the cheapest model that meets the quality bar, and prove that nothing cheaper
does. Spend only where plain code can't do the job.
Independent judge or escalation model (outside these families): <decided at G2>.

- Auto-allowance: $0.50 per step, $2 per project (the defaults)
- Review-board threshold: any spend above $<5>, and every production change
- Who pays for the coding agent (Claude Code): <>
- Eval-set size (R-ID): <or UNKNOWN>
- Quality bar (R-ID): <or UNKNOWN>

## 10. Constraints

- Deadline:
- Company change process (CAB / ManageEngine Change / none):
- Maintenance windows:
- Change freezes (Nowruz, sale campaigns…):
- Out-of-band access (console, iLO, hypervisor):
- Network: VPN needed for company; pypi.org is blocked, so use the mirror
- Data language: <e.g. Persian, RTL HTML>

## 11. Out of scope

What this project must NOT do:

## 12. Open questions (the AI fills this in)

| # | Question | What it blocks | Answer |
|---|---|---|---|
