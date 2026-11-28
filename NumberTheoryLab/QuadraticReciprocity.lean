import Mathlib

/-!
# Quadratic reciprocity

The long-term target. The route we want is the elementary one — Gauss's lemma,
then the reciprocity law by a counting argument on half-intervals — rather
than the algebraic number theory proof, because the elementary route reuses
the counting machinery already needed for the finite-field material.

The statement below is written in the symmetric form, which is the form the
pipeline is scored against. It is not yet proved.
-/

namespace NumberTheoryLab

/-- Quadratic reciprocity, symmetric form.

TODO: prove via Gauss's lemma plus the lattice-point count. The two
`Fact p.Prime` instances are needed for `legendreSym` to behave; the `≠ 2`
hypotheses exclude the degenerate case.

Note that Mathlib already contains a proof of this theorem. The point of
re-proving it here is not to duplicate Mathlib but to have a target whose
difficulty is well understood, so that model performance on it can be
interpreted.
-/
theorem quadratic_reciprocity (p q : ℕ) [Fact p.Prime] [Fact q.Prime]
    (hp : p ≠ 2) (hq : q ≠ 2) (hpq : p ≠ q) :
    legendreSym q (p : ℤ) * legendreSym p (q : ℤ) =
      (-1 : ℤ) ^ ((p - 1) / 2 * ((q - 1) / 2)) := by
  sorry

/-- Euler's criterion: the Legendre symbol is a power of the residue.

TODO: this is the lemma Gauss's lemma is built on top of. Worth proving before
attempting the reciprocity law, since it is the first place where the
character of the symbol becomes computationally usable.
-/
theorem euler_criterion (p : ℕ) [Fact p.Prime] (hp : p ≠ 2) (a : ℤ)
    (ha : ¬ (p : ℤ) ∣ a) :
    legendreSym p a ≡ a ^ ((p - 1) / 2) [ZMOD p] := by
  sorry

end NumberTheoryLab
