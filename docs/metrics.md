# Metrics

Four numbers, all of them derived from a compiler exit code or a token counter.
None of them depends on a judgement call, which is the whole point: the
experiment is only interesting if a sceptic can rerun it and get the same
numbers.

## Statement acceptance rate

The fraction of targets whose `theorem` header elaborates on its own, with the
proof left as `sorry`. Isolates the translation step from the search step: if
a header does not elaborate, the statement was misread, and no amount of proof
search fixes that.

## Proof success rate

The fraction of targets that compile with no `sorry` and no `admit`, within a
fixed attempt budget `k`. Reported per area, because the areas were chosen to
span a difficulty range rather than to be uniformly hard.

A target is counted as solved exactly once. Re-running the loop on an
already-solved target does not change the denominator.

## Attempts to solution

Mean number of compiler-checked attempts before success, over solved targets
only. Targets that exhaust the budget are excluded from this mean and reported
separately as a count — averaging them in as `k` would quietly flatter the
result.

## Token cost per target

Prompt plus completion tokens, summed over all attempts on that target,
including failed ones. This is the number that determines what an API budget
actually buys, so failed attempts must be paid for in the accounting.

## Ablations

Two, run over the same target list with the same attempt budget:

- **no retrieval** — the prompt omits any Mathlib context, so the model has to
  recall declaration names instead of reading them;
- **no feedback** — each retry is a fresh sample, with the compiler error
  withheld.

The gap between the full loop and each ablation is the claim being tested. If
the gaps are small, the elaborate scaffolding is not earning its keep and
should be removed.

## What is *not* measured

Wall-clock time per attempt, since it depends on machine and network more than
on the method. Human edit distance, since there is only one human here and the
measurement would not generalise. Both are recorded in commit messages when
they seem informative, but they are not part of the reported table.
