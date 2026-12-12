# Module — Acceptance: what the reviewing teams check

> Read at G1 and before every G5. The company's DevOps/SRE, security, ML and data teams judge the finished
> work. They see the result, not the prompt. Build to their checklists from day one, not at
> the end.

## How to use this

1. At G1, mark which sections apply to the project and why. Record this in
   `docs/REVIEW-PACK.md`.
2. Each applicable item becomes a line in the review pack, with its evidence: a link, a
   command with its output, or a file. An item without evidence is "not done".
3. Items marked **[R]** are the ones the teams reject for outright. They are blockers at
   G5.
4. If an item doesn't apply, write one line saying why. A reviewer will ask.

Sources: Google SRE Production Readiness Review and Launch Checklist; DORA; 12-Factor;
ITIL 4 change enablement; OWASP Top 10 and ASVS; OWASP Top 10 for LLM Applications 2025;
NIST SSDF SP 800-218; CIS Benchmarks; the Google ML Test Score; Rules of ML; Model Cards
and Datasheets; DAMA data-quality dimensions. `[verify-live]` for version-specific items.

---

## A. The ten reasons for outright rejection

1. A secret is committed, logged, or pasted into a prompt.
2. A production change has no ticket, backup or rollback.
3. Broken access control: a user can reach another user's data (IDOR).
4. It runs as root, or with admin or write credentials it doesn't need.
5. There are no tests or CI, so it can't be reproduced.
6. A critical service has no monitoring or alerting.
7. Personal data is sent to a model or stored unprotected.
8. A known Critical CVE exists in a dependency.
9. An AI component can write or act without human approval.
10. **The author cannot explain the code.** This is why `docs/EXPLAINED.md` exists.

---

## B. DevOps / SRE

**Change safety**
- [R] Every change goes through git: a branch and a reviewed MR. No hand edits on
  production.
- [R] A production change has a change record plus the company's official change ticket:
  risk, window, approver.
- [R] A backup is taken before the change, and the rollback is written down. It is tested,
  or marked `ROLLBACK UNTESTED`.
- The change is tried in test or on one canary host before the full rollout. The blast
  radius is stated.

**Reproducibility**
- Config and infrastructure are code (Ansible, compose, scripts) and idempotent. A re-run
  shows "no changes".
- Dependencies are pinned and lock files are committed. Images are pinned by version or
  digest.
- 12-factor: config comes from environment or config files, not code. The same artifact
  runs in every environment. Logs go to stdout.
- [R] A stranger can build, run, configure and test it from the README alone, in about 30
  minutes.

**CI/CD**
- [R] The pipeline runs lint, tests, type checks, a secret scan and a dependency scan. It
  fails on errors. Evidence: a green run.
- Tests cover failure paths, not only the happy path.

**Observability** (for services)
- Structured logs with time, level and a correlation ID, with no secrets or personal data.
- Metrics for the four golden signals: latency, traffic, errors, saturation.
- [R] A critical service has a health check and a monitoring sensor (e.g. PRTG), and its
  alerts are actionable and linked to a runbook.
- User-facing services have a defined SLO (e.g. 99.5% availability).

**Operability**
- [R] There is a runbook covering start and stop, common failures, how to diagnose, the
  escalation contact and the owner.
- Every external call has timeouts, retries with backoff, and rate limits.
- Anything that holds state has a backup and a tested restore, with RPO and RTO stated.
- Changes are small and frequent. There is a blameless post-mortem template.

---

## C. Security

**Secrets and access**
- [R] A secret scan over the full git history (gitleaks) is clean.
- Secrets live in a vault or a protected env and can be rotated.
- [R] Least privilege: each account has only what it needs, and investigation accounts are
  read-only. There are no shared admin accounts.
- Linux: services don't run as root, SSH uses keys only, sudo is scoped. A CIS level-1 or
  Lynis scan is attached where relevant.

**Web applications** (e.g. the self-service portal) — OWASP Top 10 and ASVS L1–L2
- [R] Authorization is checked server-side on every request. Tests try to reach another
  user's objects.
- Authentication uses company SSO or AD. Sessions are secure, HttpOnly and SameSite, with a
  timeout. CSRF protection is on.
- Input is validated and output encoded, and queries are parameterised. Persian/RTL input
  is tested.
- TLS everywhere, with security headers (CSP, HSTS). Errors shown to users are generic.
  Debug mode is off.
- The app never fetches URLs that users supply (SSRF).
- For self-service installs: only an approved software catalogue, signed packages, an
  approval workflow, and an audit log of who installed what.

**AI features** — OWASP Top 10 for LLM Applications 2025
- [R] LLM01, prompt injection: untrusted text is kept separate from instructions.
  Injection test cases exist.
- [R] LLM02, sensitive information: personal data is masked before it reaches the model,
  and the provider's retention is known.
- LLM05, output handling: output is schema-validated and never executed or rendered as raw
  HTML.
- [R] LLM06, excessive agency: nothing writes or acts without human approval.
- LLM07: no secrets in prompts. LLM10: token, cost and rate caps.

**Supply chain and threat model**
- An SBOM (Syft or CycloneDX) and a dependency scan with no unaddressed High or Critical
  findings.
- SAST (Semgrep or Bandit) is run and its findings triaged.
- A one-page STRIDE threat model with a data-flow diagram, trust boundaries and
  mitigations.
- A data inventory: what personal data is stored where, who can see it, whether it is
  encrypted, and when it is deleted.
- Security events are logged: logins, failed authentication, permission denials, admin
  changes.

**Infrastructure services**
- Management interfaces sit behind the admin network or VPN, and default credentials are
  changed.
- Patch level and a port or service inventory are attached.

---

## D. ML / LLM

- [R] **The gold set is frozen and versioned** (hash). It is sampled with stratification
  and a recorded seed, and split into dev and test. It never overlaps few-shot examples.
- [R] **Humans verify the gold set.** Agreement is measured (Cohen's kappa or alpha) per
  taxonomy level, and disagreements are adjudicated in writing. An LLM-only "gold" set is
  rejected.
- [R] **Metrics carry uncertainty:** accuracy or macro-F1 with 95% confidence intervals and
  n. Model differences count only if the intervals don't overlap (or McNemar is
  significant).
- A per-class confusion matrix, with classes that have fewer than about 20 gold items
  flagged.
- [R] **Judge bias is controlled:** the judge is from a different model family, it is
  validated against human labels, and position and length bias are checked.
- **Baselines:** a majority-class or keyword-rules baseline, and a cheaper model, each with
  cost per 1,000 items.
- [R] **Reproducible:** model id as returned, prompt hash, parameters, seed, taxonomy
  version and code commit are in every output row or run manifest. A re-run reproduces
  within the confidence interval.
- Prompts are versioned files with a changelog. Every change re-runs the eval, with before
  and after scores.
- Output contract: schema validated; the parse-failure, retry and "unknown" rates are
  reported; nothing is silently coerced.
- Routing confidence is calibrated. Accuracy vs coverage is shown at the escalation
  threshold.
- Error analysis: 30–50 errors grouped by cause and linked to actions.
- A model card (intended use, limits, metrics by slice, Persian caveats) and a datasheet
  (provenance, time range, known gaps, personal-data handling).
- A monitoring plan: label drift, cost per run, and the eval re-run schedule.
- Cost justified: actual vs estimate, cache ratio, batch usage, and the cascade trade-off.

---

## E. Data engineering

- [R] **Raw data is immutable,** with a manifest (source query, window, time, count,
  checksum). Everything downstream rebuilds from raw with zero API calls.
- [R] **Idempotent:** running a stage twice gives identical output (count and hash). Writes
  are atomic (temp file, then rename). Retries create no duplicates.
- [R] **Counts reconcile** across stages: source = extracted = transformed = classified,
  with rejects counted and explained.
- Checkpoint and resume are proven by a test or log of a killed run.
- Explicit schemas for every layer, versioned (additive vs breaking).
- A data contract with the source: fields, types, nullability, freshness, owner, and
  measured fill-rates.
- [R] **Automated data-quality tests** (pandera or Great Expectations style) cover
  completeness, uniqueness, validity, consistency and timeliness, with failing thresholds.
- Lineage: each derived row traces back to its raw id, run id, commit, and prompt, taxonomy
  and model versions.
- A backfill and incremental strategy (watermark, late edits, re-processing a range).
- An offline test suite on a small fixture. Parsers and HTML/RTL cleaning are covered.
- Personal-data inventory, redaction before any external model, and a retention policy.
- Orchestration-ready: stages are separate CLI commands with clear inputs and outputs, exit
  codes and structured logs.
- Output in columnar format (Parquet), sensibly partitioned, with a data dictionary.
- A runbook for re-running, backfilling, recovering, and verifying the output.
