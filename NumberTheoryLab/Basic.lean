import Mathlib

/-!
# Congruences

A small base library. The results here are textbook-level, and they serve two
purposes: they give the rest of the project a stable footing, and they act as
a calibration set — everything in this file was written by hand, so it fixes
what "human baseline" means for the pipeline.

No `sorry` remains in this file. If that changes, the build will say so.
-/

namespace NumberTheoryLab

namespace Congruence

/-- Congruence is reflexive. -/
theorem refl (a n : ℤ) : a ≡ a [ZMOD n] :=
  Int.ModEq.refl a

/-- Congruence is compatible with addition. -/
theorem add {a b c d n : ℤ} (h₁ : a ≡ b [ZMOD n]) (h₂ : c ≡ d [ZMOD n]) :
    a + c ≡ b + d [ZMOD n] :=
  h₁.add h₂

/-- Congruence is compatible with subtraction. -/
theorem sub {a b c d n : ℤ} (h₁ : a ≡ b [ZMOD n]) (h₂ : c ≡ d [ZMOD n]) :
    a - c ≡ b - d [ZMOD n] :=
  h₁.sub h₂

/-- Congruence is compatible with multiplication. -/
theorem mul {a b c d n : ℤ} (h₁ : a ≡ b [ZMOD n]) (h₂ : c ≡ d [ZMOD n]) :
    a * c ≡ b * d [ZMOD n] :=
  h₁.mul h₂

/-- Congruence is compatible with negation. -/
theorem neg {a b n : ℤ} (h : a ≡ b [ZMOD n]) : -a ≡ -b [ZMOD n] :=
  h.neg

/-- Congruence is symmetric. -/
theorem symm {a b n : ℤ} (h : a ≡ b [ZMOD n]) : b ≡ a [ZMOD n] :=
  h.symm

/-- Congruence is transitive. -/
theorem trans {a b c n : ℤ} (h₁ : a ≡ b [ZMOD n]) (h₂ : b ≡ c [ZMOD n]) :
    a ≡ c [ZMOD n] :=
  h₁.trans h₂

/-!
## TODO

The next layer needs divisibility rather than bare congruence:

* `a ≡ b [ZMOD n] ↔ (n : ℤ) ∣ (a - b)`
* from `a ≡ b` and `n ∣ a`, conclude `n ∣ b`
* congruence modulo a multiple implies congruence modulo the divisor

These are routine but the `dvd`/`ModEq` conversions are exactly the kind of
step the proof-search loop is meant to handle, so they are left to it rather
than closed by hand.
-/

end Congruence

end NumberTheoryLab
