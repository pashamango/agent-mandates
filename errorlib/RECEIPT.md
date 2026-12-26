# Errorlib Basic receipt — 2026-12-18

Mathlib-as-Function / Errorlib.

## Artifact

- File: `Errorlib/Basic.lean`
- Size: 3508 bytes
- SHA-256: `bb0ceab45fd860f4baad4690e730c66bb398068f7b18be2445e1f140fd29acb1`
- Imports: none. Core Lean only; no Mathlib import.

## Contents

Definitions and shapes:
- `Witness`
- `Invariant`
- `Drift` (`Nat` units in Basic)
- `Error`
- `HasDrift`
- `Repair`
- `Detectable`
- `Repairable`
- `Repair.id`
- `Repair.comp`
- `Error.reauthenticate`

Proved lemmas:
- `drift_compose_le`: drift budgets compose by addition of bounds.
- `reauthenticate_drift_le`: resetting drift to zero is drift-nonincreasing.
- `Error.reauthenticate_drift`: re-authentication sets drift to `0`.
- `Error.reauthenticate_drift_le`: concrete error re-authentication does not
  increase drift.

## Compile evidence

Toolchain:

```text
Lean (version 4.37.1, x86_64-unknown-linux-gnu, commit 6be762c4573d467cf3159beda61a8e74cc269a36, Release)
```

Command:

```bash
time lean Errorlib/Basic.lean; echo EXIT:$?; grep -nE '\bsorry\b|\badmit\b' Errorlib/Basic.lean || echo 'NO_SORRY_ADMIT'; sha256sum Errorlib/Basic.lean; wc -c Errorlib/Basic.lean
```

Output:

```text
EXIT:0
NO_SORRY_ADMIT
bb0ceab45fd860f4baad4690e730c66bb398068f7b18be2445e1f140fd29acb1  Errorlib/Basic.lean
3508 Errorlib/Basic.lean

real	0m1.294s
user	0m0.295s
sys	0m0.149s
```

First compile in the same session took 8.923s wall, mostly toolchain startup;
second compile 1.294s wall. No warnings were emitted.

## Honest limits

- This proves the basic shapes compile and two small laws hold. It does not yet
  prove keyframe-density bounds, resonance divergence, partition invariance, or
  any Mathlib-as-function runtime claim.
- Drift is `Nat` in Basic by design: smallest checker surface first. Real-valued
  drift belongs in a later measure module.
- No Mathlib fork.
