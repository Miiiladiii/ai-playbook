#!/usr/bin/env bash
# Builds dist/MASTER-PROMPT.md: the whole playbook as ONE file to paste into any AI tool.
# Never edit the dist file by hand — edit the sources and re-run this script.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p dist
out=dist/MASTER-PROMPT.md
{
  cat dist-header.md
  echo "# MASTER PROMPT — AI Playbook (single-file build of $(head -1 CORE.md | sed 's/.*· v/v/'))"
  echo
  echo "> Paste this whole file at the start of a conversation, then paste your filled-in"
  echo "> PROJECT BRIEF (at the end of this file). In Claude Code, prefer templates/install.sh:"
  echo "> it also installs the guards, which a pasted prompt cannot do."
  echo ">"
  echo "> If you (the AI) cannot read or write files or run subagents: keep REQUIREMENTS,"
  echo "> PLAN and SPEND_LOG content in your replies and ask the owner to save them, and give"
  echo "> review-board prompts for the owner to paste into a fresh chat. In a tool without"
  echo "> guards, the only hard protections are read-only credentials and spend-capped keys —"
  echo "> never accept write credentials."
  for f in CORE.md modules/infra-ops.md modules/ai-and-data.md modules/engineering.md \
           modules/acceptance.md modules/failure-modes.md PROJECT-BRIEF.md; do
    echo; echo; echo "<!-- ===== $f ===== -->"; echo
    cat "$f"
  done
} > "$out"
echo "built $out: $(wc -l < "$out") lines"
cat >> "$out" <<'KICK'


---

# شروع پروژه — Project kickoff

Session 0. Follow every rule above. Below is my short description (and my manager's
messages, if any). Draft the project brief yourself from it, do read-only discovery only
(no production changes, no spend), and stop at G1. At G1, give me in short, simple
Persian: your understanding of the task, a roadmap (phases, rough time, what I must do and
when), the top risks, and at most 5 questions, each with your recommended answer.

**About my service / task:**

<اینجا چند خط درباره‌ی سرویس یا کارت بنویس>

**My manager's messages (verbatim, with date), if any:**

<اینجا بچسبون>
KICK
echo "appended kickoff: $(wc -l < "$out") lines"
