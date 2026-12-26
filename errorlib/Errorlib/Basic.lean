/-!
# Errorlib.Basic

First checked artifact for Mathlib-as-Function / Errorlib, 2026-12-18.

Interpretation, not revolution: reuse Mathlib's structure and naming discipline,
change only what the objects mean.

* a type is a class of possible errors in a context;
* a term is a witnessed occurrence;
* a proof is a detector, bound, repair, or exclusion argument;
* drift is measured here in natural-number units so this file needs no Mathlib
  import and can be checked by the smallest local Lean toolchain.

No admitted gaps.
-/

namespace Errorlib

/-- A witnessed occurrence: trace, frame, log line, counterexample. -/
structure Witness (α : Type) where
  occurrence : α
  context : String

/-- An invariant is a predicate that should survive a transformation. -/
def Invariant (α : Type) : Type :=
  α → Prop

/-- Drift budget in discrete units. Real-valued drift belongs in a later
    measure module; the basic composition law already appears over `Nat`. -/
abbrev Drift : Type :=
  Nat

/-- An error is a witnessed occurrence together with the invariant it puts at
    risk and a drift budget. -/
structure Error (α : Type) where
  witness : Witness α
  invariant : Invariant α
  drift : Drift

/-- Anything that can report drift. -/
class HasDrift (E : Type) where
  drift : E → Drift

instance {α : Type} : HasDrift (Error α) where
  drift e := e.drift

/-- A repair is a transformation that does not increase drift. -/
structure Repair (E : Type) [HasDrift E] where
  apply : E → E
  drift_nonincreasing : ∀ e, HasDrift.drift (apply e) ≤ HasDrift.drift e

/-- Detectable errors can be recognized by a boolean detector. -/
class Detectable (E : Type) where
  detect : E → Bool

/-- Repairable errors carry a chosen repair operation with a drift bound. -/
class Repairable (E : Type) [HasDrift E] where
  repair : E → E
  drift_nonincreasing : ∀ e, HasDrift.drift (repair e) ≤ HasDrift.drift e

/-- Identity repair: doing nothing never increases drift. -/
def Repair.id (E : Type) [HasDrift E] : Repair E where
  apply e := e
  drift_nonincreasing _ := Nat.le_refl _

/-- Repairs compose: two drift-nonincreasing steps remain drift-nonincreasing.
    This is the shard-composition law in miniature. -/
def Repair.comp {E : Type} [HasDrift E] (r₂ r₁ : Repair E) : Repair E where
  apply e := r₂.apply (r₁.apply e)
  drift_nonincreasing e :=
    Nat.le_trans (r₂.drift_nonincreasing (r₁.apply e)) (r₁.drift_nonincreasing e)

/-- Drift budgets compose subadditively under bounded transformations:
    if each step stays inside its budget, the composed step stays inside the
    sum of budgets. -/
theorem drift_compose_le {a b x y : Drift}
    (ha : a ≤ x) (hb : b ≤ y) :
    a + b ≤ x + y :=
  Nat.add_le_add ha hb

/-- Re-authentication reset, abstract form: replacing drift by `0` is always
    drift-nonincreasing. Keyframe density is re-authentication frequency. -/
theorem reauthenticate_drift_le (d : Drift) :
    0 ≤ d :=
  Nat.zero_le d

/-- A concrete re-authentication repair on errors: keep the witness and the
    invariant, reset the drift budget to zero. -/
def Error.reauthenticate {α : Type} (e : Error α) : Error α where
  witness := e.witness
  invariant := e.invariant
  drift := 0

theorem Error.reauthenticate_drift {α : Type} (e : Error α) :
    (e.reauthenticate).drift = 0 :=
  rfl

theorem Error.reauthenticate_drift_le {α : Type} (e : Error α) :
    (e.reauthenticate).drift ≤ e.drift :=
  Nat.zero_le _

end Errorlib
