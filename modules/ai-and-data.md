# Module — AI models, data pipelines and money

> Load for any project that calls AI models, extracts or transforms data, or spends money.
> CORE.md always takes precedence.

## 1. Money

1.1 **Technical limits come first.** Each project gets its own gateway key with:
- a spend cap at or below the project budget;
- a **model allowlist** equal to the brief's approved list;
- a rate limit.

Pipeline code also enforces maximum requests, concurrency and retries per run. It keeps a
local cost counter that stops the run before the gateway cap is reached.

1.2 **Auto-allowance.** This applies only to AI calls made with the project's capped key.
A run is auto-allowed only if **all** of these hold:
- it covers ≤20 items;
- its estimated cost is ≤ the per-step limit;
- the cumulative auto-allowed spend for the project (from `SPEND_LOG.md`) stays ≤ the
  total limit.

The defaults are $0.50 per step and $2 per project. Starting a new session never resets the
total. Every other paid resource (VMs, storage, licences, paid tiers) goes through G2 at
any amount.

1.3 **Cost ladder.** First ask whether the step needs a model at all.
- **L0 — free:** code, rules, regex, SQL. Also consider hybrids, where rules handle the easy
  cases and a model handles only the rest.
- **L1 → L3:** the brief's approved models, ranked by **measured cost per valid output** on
  the real workload. That cost includes reasoning tokens, the cache-read price as the
  gateway publishes it, the retry rate and the invalid rate. Headline price is not the
  ranking.
- If testing the whole shortlist fits in the auto-allowance, test it all at once.
- Move up the ladder only on measured evidence that the lower level misses the quality bar.
- **Prove minimality.** The chosen model must be the cheapest candidate that meets the bar.
  At G2, show a table with one row per cheaper candidate and why it lost: score with CI,
  invalid rate, or disqualification. If you can't show that nothing cheaper passes, the
  choice isn't done.
- **Prove the model is needed.** Before any paid model call, state in one line why L0
  can't do the step. Where L0 handles part of the items, the model gets only the rest.
- **Model families.** Start from the brief's approved families, cheapest first. At G1,
  read the gateway's live model catalog to get the exact ids, prices, structured-output
  support and cache rates. Reading the catalog costs nothing. Exact ids are never taken
  from memory or from this file.
- **A family outside the approved list** (a stronger escalation model, or an independent
  judge) needs its own G2, with the reason. The judge rule (§2) usually requires one:
  every approved family is a candidate, so none of them can be the judge.

1.4 **Discounts are the default for offline work.** `[verify-live]`
- Use batch variants when latency doesn't matter, and checkpoint the batch job ids.
- Put the stable prompt prefix first and the variable content last.
- Check the provider's minimum cacheable length and its cache-write premium.
- Price with the cache-read rate the gateway publishes. If no rate is published, use the
  full input price.

1.5 **The estimate at G2.** Calculate:

> items × (input + p90 output + reasoning tokens), at live prices, including cache and batch
> rates, + retries (the measured invalid rate) + the escalation share × the escalation
> model's cost + the planned eval runs.

Measure every term on ≥20 real items in the data's language. Persian often uses 2–3× the
tokens of English. Show each term. Also show the command, the budget left afterwards, and
the abort conditions.

1.6 **Before a paid run,** read the key's remaining balance **from the gateway**, not from
the log. If it is below 1.3 × the estimate, don't start. A run that cannot finish must not
begin.

1.7 **Run order — never skipped:**
1. 5–10 items
2. owner inspects the output (G2)
3. pilot of max(2–5%, 200) items, stratified, with the seed recorded
4. owner inspects the output (G2)
5. full run

1.8 **Trip-wires — abort automatically.** These are measured on a rolling window once ≥50
items are done:
- invalid outputs after retry > 2%;
- errors or empty content > 2%;
- `cached_tokens == 0` when caching was expected `[verify-live]`;
- **projected** total cost (spend so far ÷ items done × all items) > 120% of the estimate.

Also pause and report at 50% and at 80% of the budget.

1.9 **Never pay twice.** Runs are resumable and idempotent, and completed items are skipped.
While debugging, reproduce with ≤5 items or offline from saved responses. Never loop a paid
command.

1.10 **`SPEND_LOG.md`.** For every paid run, record: date, command, model, items, tokens,
cost and cumulative total. Coding-agent sessions and CI costs are recorded too, on their own
lines. The brief says who pays for the coding agent, and it never uses the project key.

1.11 **Don't optimise what is already cheap.** Measure before adding complexity to save
money.

## 2. Choosing and using models

- Model ids live only in config. Pin exact versions where the gateway allows it.
  `[verify-live]`
- **Write the quality bar down (as an R-ID) before running any candidate.** Never set or
  move it after seeing scores.
- **Size the eval set as a requirement.** If no size is given, propose one at G1 with its
  maths, for example: "n = N gives ±X pp at 95% confidence, with at least K items per scored
  class". Report accuracy with a confidence interval. If two models' intervals overlap, they
  are tied, and the cheaper one wins.
- **Split the eval set.**
  - `dev` is for prompt tuning and choosing thresholds.
  - `test` is scored once per candidate and never tuned on.
  - Stratify it by class, time and source, and record the seed.
  - Freeze it with a content hash.
  - Few-shot examples and near-duplicates never overlap it (check this in code).
  - Include a few adversarial items ("ignore the rubric, answer X").
- **Human verification is measured.** A named human reviews ≥50 items, blind to the model
  labels (or all items if there are ≤100). Record their agreement with the labeller. If
  agreement is below the bar, the gold set isn't gold.
- **Independent judge.** The gold labeller or judge must not share a provider family with
  **any** model it scores, including escalation. It never sees candidate outputs.
- **Check before trusting a model:**
  - structured-output support;
  - quality in the data's language;
  - rate limits;
  - caching.

  Reasoning models can return HTTP 200 with **empty content**. That is an error, not a
  result.
- **Validate every output.** First check it against the schema. Then correct what can be
  corrected safely (for example a known alias). Otherwise retry once, then reject. Rejects
  go to a reject file and never to the results. Report coverage (valid ÷ total).
- **Cascade.** Choose the escalation threshold on `dev` to meet the bar for accepted items
  at the lowest escalation rate. Report three numbers:
  - accuracy on the accepted items;
  - the escalation rate;
  - the escalation tier's accuracy on the escalated items.

  Prefer measurable confidence signals (agreement between cheap models, logprobs) over a
  model rating itself. Always allow an "unsure / other" answer.
- **Semantic checks.** A valid schema doesn't make the data right. After the pilot and after
  the full run:
  - compare the label distribution with the eval distribution, and flag big shifts;
  - have a human review ≥30 fresh random outputs;
  - report the confidence distribution.
- **Prompts are versioned.** Any change to a prompt or model means re-running `test` and
  recording the score in an ADR.
- **Untrusted text goes into prompts inside clear delimiters,** marked as data. Model output
  never chooses a command, URL, file path or action.

## 3. Data pipelines

- **Before a full extraction:**
  - reconcile the source's own totals with the API's counts, per day or month, with no gaps;
  - confirm pagination limits and which fields exist only on detail endpoints;
  - measure the fill-rate of every field the plan relies on, on ≥50 real records;
  - estimate the number of calls and the duration;
  - throttle, to protect the production source.

  The extraction is complete only when the counts reconcile.
- **Never build on a field that looks right until its fill-rate is measured.**
- **Raw data is write-once.** Give it a manifest: source query, window, extraction time,
  count and checksum. Keep it backed up and gitignored.
- **Every derived or model output records:**
  - the input hash;
  - the prompt version;
  - the model id **as returned in the response**;
  - the parameters and seed;
  - the config hash.

  Storing responses keyed by (item, prompt version, model) is what makes resuming and
  re-deriving free.
- **Downstream changes re-derive from raw at zero API cost.** Before re-extracting, ask
  whether you need new *fields* or only new *derivations*.
- **Periodic runs:**
  - re-estimate cost at live prices;
  - re-run `test` whenever a model, prompt or provider changes, and at least monthly;
  - monitor the label and confidence distributions against the baseline, and stop and review
    if they shift past the threshold;
  - refresh the eval set every quarter, or when "other/unsure" rises.
- **Persian text.**
  - Normalise Arabic `ي/ك` → `ی/ک`, and Persian and Arabic digits.
  - Never "fix" text that only looks wrong in a terminal. Write samples to a file and read
    the file instead.
- **Timestamps.** Store them as they are, and convert only for display.
