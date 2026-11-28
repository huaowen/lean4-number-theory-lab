import Mathlib

/-!
# Finite fields

`ZMod p` is where the first real friction shows up: the statements are one
line of mathematics, but pinning down the right instance and the right Mathlib
name takes most of the wall-clock time. These are the first targets in the
pipeline, and the file doubles as a record of which ones the compiler has
already accepted.

Open goals are marked `sorry` with a `TODO` giving the intended route.
-/

namespace NumberTheoryLab

/-- `ZMod p` is a field when `p` is prime. This one is cheap: the instance
already exists, and the work is finding it. -/
theorem zmod_isField (p : ℕ) [Fact p.Prime] : Field (ZMod p) := by
  infer_instance

/-- The unit group of `ZMod p` has order `p - 1`.

TODO: derive from `Fintype.card_units` together with `Fintype.card (ZMod p) = p`
and `Nat.card_zmod`. The subtraction needs `p ≠ 0`, which follows from
`Fact p.Prime`.
-/
theorem card_units_zmod (p : ℕ) [Fact p.Prime] :
    Fintype.card (ZMod p)ˣ = p - 1 := by
  sorry

/-- Fermat's little theorem, in the form used downstream: every nonzero residue
has multiplicative order dividing `p - 1`.

TODO: this is a special case of `ZMod.pow_card_sub_one_eq_one` once the
nonzero hypothesis is converted into the unit group. Prefer proving it through
the unit group rather than by induction, so the result composes with the
cyclicity material.
-/
theorem pow_card_sub_one (p : ℕ) [Fact p.Prime] (a : ZMod p) (ha : a ≠ 0) :
    a ^ (p - 1) = 1 := by
  sorry

/-- A nonzero residue is a unit. -/
theorem isUnit_of_ne_zero (p : ℕ) [Fact p.Prime] {a : ZMod p} (ha : a ≠ 0) :
    IsUnit a := by
  sorry

end NumberTheoryLab
