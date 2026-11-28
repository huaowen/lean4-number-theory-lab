# Lean 4 Number Theory Lab

A work-in-progress formalization of elementary number theory in Lean 4, built
around one question: **how much of the cost of going from a textbook
proposition to a compiled proof can be handed to a language model, and how do
you measure that honestly?**

The premise is that the mathematics is rarely the bottleneck. Locating the
right Mathlib declaration, getting implicit arguments to line up, and
recovering from a failed `simp` call takes far longer than knowing why a
theorem is true. That work is repetitive, it is verifiable by a compiler, and
it is therefore the right thing to automate first.

## Status

Early. This is a scaffold plus a growing list of targets, not a finished
library.

| Area | File | State |
| --- | --- | --- |
| Congruences | `NumberTheoryLab/Basic.lean` | complete, no `sorry` |
| Finite fields | `NumberTheoryLab/FiniteField.lean` | statements in place, proofs open |
| Primitive roots | `NumberTheoryLab/PrimitiveRoot.lean` | statements in place, proofs open |
| Quadratic reciprocity | `NumberTheoryLab/QuadraticReciprocity.lean` | statement under review |

Every open proof is marked `sorry` and carries a `TODO` note recording the
intended route. Nothing in this repository is claimed to be finished, and the
target list in `data/propositions.jsonl` tracks exactly what is done and what
is not.

## Building

Requires [elan](https://github.com/leanprover/elan). The toolchain version is
pinned in `lean-toolchain`.

```bash
lake exe cache get   # fetch Mathlib oleans, otherwise the first build takes hours
lake build
```

Open proofs produce `declaration uses 'sorry'` warnings. The build still
succeeds; that is intentional at this stage.

## Layout

```
lean-toolchain                     pinned Lean version
lakefile.toml                      Mathlib dependency
NumberTheoryLab.lean               root module
NumberTheoryLab/Basic.lean         congruences, fully proved
NumberTheoryLab/FiniteField.lean   ZMod p as a field, unit group order
NumberTheoryLab/PrimitiveRoot.lean primitive roots, cyclicity
NumberTheoryLab/QuadraticReciprocity.lean   Gauss's lemma, reciprocity
data/propositions.jsonl            target list with per-item status
scripts/pipeline.py                proof-search loop (model + compiler)
docs/metrics.md                    what gets measured, and how
```

## The pipeline

The loop is deliberately boring:

```
natural-language statement
        │
        ▼
  Lean `theorem` header          ← model drafts, elaborated by Lean
        │
        ▼
  tactic block                   ← model drafts
        │
        ▼
  lake env lean                  ← compiler, exit code is the reward
        │
        ├── success → record attempt count and token cost
        └── failure → feed the error message and goal state back, retry
```

Nothing is accepted on the model's say-so. A target counts as solved only when
the compiler accepts it with no `sorry` and no `admit`. See
`scripts/pipeline.py` for the reference implementation and `docs/metrics.md`
for the definitions.

## Target list

`data/propositions.jsonl` holds one record per proposition:

```json
{"id": "NT-009", "area": "finite_field", "status": "proved", "attempts": 3, "lean": "NumberTheoryLab.pow_card_sub_one"}
```

`status` is one of `proved`, `stated` (statement elaborates, proof open) or
`todo` (not yet attempted). `attempts` counts compiler-checked tries by the
model, not human edits.

## Roadmap

- Congruence layer is closed; keep it as a regression baseline.
- Finish the finite-field layer (unit group order, Fermat).
- Cyclicity of `(ZMod p)ˣ` and existence of primitive roots.
- Gauss's lemma, then quadratic reciprocity by the elementary route.
- Re-run the whole list under two ablations: no Mathlib retrieval, no error
  feedback.

## Author

Hu Aowen, School of Mathematical Sciences, Xiamen University.
19020261153980@stu.xmu.edu.cn

## License

MIT
