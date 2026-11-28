#!/usr/bin/env python3
"""Proof-search loop for the Lean 4 number theory targets.

Design constraint: the only signal we trust is a compiler exit code. A target
counts as solved when ``lake env lean`` accepts the file with no ``sorry`` and
no ``admit``, regardless of what the model claims about its own output. Every
number in ``docs/metrics.md`` is derived from that rule.

The loop itself is boring on purpose:

    statement -> model drafts a theorem header
              -> Lean elaborates it, or rejects it
              -> model drafts a tactic block
              -> Lean compiles it, or rejects it
              -> on rejection, the error message goes back in

Usage
-----
    python scripts/pipeline.py --dry-run
    python scripts/pipeline.py --limit 5 --attempts 8

Environment
-----------
``MOONSHOT_API_KEY`` for the reference model endpoint. Any OpenAI-compatible
endpoint works; change ``BASE_URL`` and ``MODEL`` below.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
import tempfile
from dataclasses import dataclass, field
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
TARGETS = REPO_ROOT / "data" / "propositions.jsonl"

BASE_URL = "https://api.moonshot.cn/v1"
MODEL = "kimi-latest"

IMPORTS = "import Mathlib\n\n"

SYSTEM_PROMPT = """You are assisting with a Lean 4 formalization of elementary \
number theory against Mathlib. You are given a natural-language proposition and, \
optionally, the compiler error from a previous attempt.

Rules:
- Output only a Lean 4 code block, no prose.
- Do not use `sorry`, `admit`, or `native_decide`.
- Prefer short tactic proofs. If a `simp` call is plausible, try it before \
  reaching for a longer argument.
- If a previous error is shown, address that specific error rather than \
  rewriting the whole proof.
"""


@dataclass
class Attempt:
    """One model call plus one compiler run."""

    index: int
    code: str
    ok: bool
    error: str = ""
    prompt_tokens: int = 0
    completion_tokens: int = 0


@dataclass
class Result:
    """Everything recorded for one target."""

    target_id: str
    solved: bool = False
    attempts: list[Attempt] = field(default_factory=list)
    final_error: str = ""


def load_targets(path: Path = TARGETS) -> list[dict]:
    """Read the target list, skipping anything already proved."""
    rows = []
    with path.open(encoding="utf-8") as fh:
        for line in fh:
            line = line.strip()
            if not line:
                continue
            row = json.loads(line)
            if row.get("status") != "proved":
                rows.append(row)
    return rows


def build_prompt(target: dict, previous_error: str = "") -> str:
    """Compose the user message for one attempt."""
    parts = [
        f"Proposition ({target['id']}, area: {target['area']}):",
        target["statement"],
        "",
        "Write the Lean 4 theorem (header and proof) for this proposition.",
    ]
    if target.get("lean"):
        parts.append(f"Use the name `{target['lean']}`.")
    if previous_error:
        parts += ["", "The previous attempt failed with:", "```", previous_error, "```"]
    return "\n".join(parts)


def call_model(prompt: str) -> tuple[str, int, int]:
    """Send one prompt to an OpenAI-compatible endpoint.

    Returns the raw text plus token counts, so token cost per target can be
    reported without a second accounting pass.
    """
    from openai import OpenAI  # imported lazily so --dry-run needs no deps

    client = OpenAI(
        api_key=os.environ["MOONSHOT_API_KEY"],
        base_url=BASE_URL,
    )
    resp = client.chat.completions.create(
        model=MODEL,
        messages=[
            {"role": "system", "content": SYSTEM_PROMPT},
            {"role": "user", "content": prompt},
        ],
        temperature=0.2,
    )
    text = resp.choices[0].message.content or ""
    usage = resp.usage
    return text, usage.prompt_tokens, usage.completion_tokens


def extract_code(text: str) -> str:
    """Pull the Lean block out of a fenced response, or take the raw text."""
    match = re.search(r"```(?:lean4?|)\s*\n(.*?)```", text, re.DOTALL)
    return (match.group(1) if match else text).strip()


def check_with_lean(code: str) -> tuple[bool, str]:
    """Compile a snippet and return (accepted, diagnostics).

    A snippet is accepted only when the compiler exits cleanly *and* no
    trusted-but-unfinished placeholder survives in the source we sent. The
    second condition is checked on the source rather than the output because
    Lean reports those as warnings, not errors.
    """
    if "sorry" in code or "admit" in code:
        return False, "rejected before compiling: source contains sorry/admit"

    with tempfile.NamedTemporaryFile(
        "w", suffix=".lean", dir=REPO_ROOT, delete=False, encoding="utf-8"
    ) as fh:
        fh.write(IMPORTS + code + "\n")
        tmp = Path(fh.name)

    try:
        proc = subprocess.run(
            ["lake", "env", "lean", str(tmp)],
            cwd=REPO_ROOT,
            capture_output=True,
            text=True,
            timeout=600,
        )
        return proc.returncode == 0, (proc.stdout + proc.stderr).strip()
    finally:
        tmp.unlink(missing_ok=True)


def run_target(target: dict, max_attempts: int = 8) -> Result:
    """Drive one target through the retry loop."""
    result = Result(target_id=target["id"])
    error = ""

    for i in range(1, max_attempts + 1):
        prompt = build_prompt(target, error)
        text, ptok, ctok = call_model(prompt)
        code = extract_code(text)
        ok, error = check_with_lean(code)
        result.attempts.append(
            Attempt(i, code, ok, "" if ok else error, ptok, ctok)
        )
        if ok:
            result.solved = True
            return result

    result.final_error = error
    return result


def summarise(results: list[Result]) -> dict:
    """Aggregate the numbers that go into docs/metrics.md."""
    total = len(results)
    solved = sum(r.solved for r in results)
    tries = sum(len(r.attempts) for r in results)
    ptok = sum(a.prompt_tokens for r in results for a in r.attempts)
    ctok = sum(a.completion_tokens for r in results for a in r.attempts)
    return {
        "targets": total,
        "solved": solved,
        "solve_rate": round(solved / total, 3) if total else 0.0,
        "mean_attempts": round(tries / total, 2) if total else 0.0,
        "prompt_tokens": ptok,
        "completion_tokens": ctok,
        "tokens_per_target": round((ptok + ctok) / total) if total else 0,
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--limit", type=int, default=0, help="cap the number of targets")
    ap.add_argument("--attempts", type=int, default=8, help="attempts per target")
    ap.add_argument("--dry-run", action="store_true", help="print prompts, call nothing")
    args = ap.parse_args()

    targets = load_targets()
    if args.limit:
        targets = targets[: args.limit]

    if args.dry_run:
        for t in targets:
            print(f"=== {t['id']} ({t['area']}) ===")
            print(build_prompt(t))
            print()
        print(f"{len(targets)} targets, nothing called.")
        return 0

    results = [run_target(t, args.attempts) for t in targets]
    print(json.dumps(summarise(results), indent=2))

    out = REPO_ROOT / "results" / "latest.json"
    out.parent.mkdir(exist_ok=True)
    out.write_text(
        json.dumps(
            [
                {
                    "id": r.target_id,
                    "solved": r.solved,
                    "attempts": [(a.index, a.ok) for a in r.attempts],
                    "final_error": r.final_error,
                }
                for r in results
            ],
            indent=2,
        ),
        encoding="utf-8",
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
