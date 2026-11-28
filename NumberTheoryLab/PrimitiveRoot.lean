import Mathlib

/-!
# Primitive roots modulo a prime

Existence of a primitive root is the first genuinely non-trivial target in the
list. It rests on the cyclicity of the multiplicative group of a finite field,
which in turn rests on the structure theory of finite subgroups of a field —
a statement about polynomials having at most as many roots as their degree.

Two things are worth separating here, because the pipeline treats them
differently:

* the *statement* of cyclicity, which is cheap to write once the definitions
  are in place;
* the *proof*, which needs a counting argument and is where the model is
  expected to struggle first.

Both are recorded below so the failure mode is visible.
-/

namespace NumberTheoryLab

/-- The multiplicative group of `ZMod p` is cyclic.

TODO: Mathlib has the finite-subgroup-of-a-field result under
`FiniteField`; the intended route is to instantiate it for `(ZMod p)ˣ` and
then invoke the classification of cyclic groups to produce a generator.
-/
theorem units_zmod_isCyclic (p : ℕ) [Fact p.Prime] : IsCyclic (ZMod p)ˣ := by
  sorry

/-- Consequently there is an element of order `p - 1`, i.e. a primitive root.

TODO: unfold `IsCyclic` to `∃ g, orderOf g = Nat.card _`, then rewrite the
cardinality with `card_units_zmod`.
-/
theorem exists_primitive_root (p : ℕ) [Fact p.Prime] :
    ∃ g : (ZMod p)ˣ, orderOf g = p - 1 := by
  sorry

/-- A primitive root generates every nonzero residue.

This is the form the quadratic reciprocity argument actually consumes: given
`g` of maximal order, every `a ≠ 0` is some power of `g`.
-/
theorem exists_pow_eq_of_ne_zero (p : ℕ) [Fact p.Prime] {g : (ZMod p)ˣ}
    (hg : orderOf g = p - 1) {a : ZMod p} (ha : a ≠ 0) :
    ∃ k : ℕ, (g : ZMod p) ^ k = a := by
  sorry

end NumberTheoryLab
