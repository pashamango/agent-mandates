# Mathlib-as-Function — spec draft

Date: 2026-12-18. Status: draft v0.1. Not a revolution: keep Mathlib
content and social structure; change the runtime interpretation so Mathlib can
be embedded everywhere as a function.

## Goal

Mathlib should fly instantly and weigh nothing from the caller's point of view.

Caller sees one function:

```text
prove(statement, context, budget) ->
  ProofReceipt | Counterexample | SorryDebt | Unknown
```

Caller does not install Mathlib, import Mathlib, or carry gigabytes. A browser,
agent, film pipeline, bank, game or phone calls the function and receives a
checkable result.

## Non-goals

- Do not fork mathematics.
- Do not replace Lean type theory.
- Do not hide `sorry`. Debt is explicit, priced and owned.
- Do not make the verifier smart. Smart is replaceable; checking is sacred.

## Architecture

### 1. Micro-kernel verifier

Small deterministic checker, WASM-first.

Input: statement hash, proof term / certificate, dependency hashes.
Output: accept/reject, kernel version, receipt hash.

Requirements:
- no network;
- no tactics;
- no Mathlib import;
- deterministic across platforms;
- target size: under 1 MB compressed for the checker shell, excluding fetched
  proof shards;
- target cold start: under 50 ms in browser after WASM cache, under 300 ms cold.

Open question: exact Lean kernel extraction path. The spec does not assume a
rewrite; first quantum measures what can be reused.

### 2. Statement index

Content-addressed index of names, statements, types, dependencies and hashes.
This is the map, not the territory.

Each entry:
- canonical name;
- statement hash;
- dependency hashes;
- module shard id;
- proof shard id or sorry-debt id;
- version / toolchain id;
- license and provenance.

The index must support lazy resolution: a query fetches only the dependency
closure it needs.

### 3. Proof shards

Mathlib modules become production shards, like film shards and Gaussian splats:
local kernels that compose.

Shard contents:
- definitions;
- statements;
- proof terms or certificates;
- dependency list;
- contact sheet equivalent: examples, counterexamples, tests;
- receipt: hash, builder, toolchain, check result.

Storage: content-addressed. INFS/IPFS/edge cache are transports, not semantics.
Semantics is the hash.

### 4. Elaboration service

Tactics and search live outside the caller. They may run in agents, browser workers or cloud lanes. Their output is not trusted until the
micro-kernel checks it.

This is the same membrane as film production: executors propose, verifier
disposes.

### 5. Sorry-debt ledger

Every admitted gap is a first-class object:
- statement;
- owner;
- reason;
- expiry / TTL;
- downstream dependents;
- price: how much trust is borrowed.

No hidden debt. A result depending on sorry must say so in its receipt.

## Metrics

Measure before optimizing. Baseline first, then targets.

| Metric | Baseline to measure | Target |
|---|---:|---:|
| Caller install size | current Lean+Mathlib footprint | 0 local Mathlib |
| Checker shell size | n/a | < 1 MB compressed |
| Cold start to first check | current `lean` import path | < 300 ms browser cold |
| Warm check, small lemma | measure | < 50 ms |
| Dependency closure bytes | full import vs closure | report per query |
| Time to first proof receipt | current tactic loop | < 2 s for cached shard |
| Sorry visibility | grep / axioms audit | 100% receipt-visible |
| Determinism | same proof, two platforms | bit-identical verdict |

Numbers are targets to falsify, not claims.

## Errorlib as first domain

Errorlib is the forcing function because errors occur in every host system:
film identity drift, crypto session drift, audio phase drift, agent drift,
financial drift.

Interpretation:
- type = error class in context;
- term = witnessed occurrence;
- proof = detector, bound, repair or exclusion;
- keyframe density = re-authentication frequency;
- resonance = feedback gain above repair gain.

If Mathlib-as-function works for Errorlib inside a film pipeline and a crypto
session, it is not a demo. It is infrastructure.

## First quantum

Duration: one focused build quantum. No spend. No publication.

Deliverables:
1. Baseline measurement script: Lean version, Mathlib presence, import time for
   a tiny file, size of relevant artifacts, one lemma check time.
2. `Errorlib/Basic.lean` compiling with no `sorry`: Error, Witness, Invariant,
   Drift, Repair, Detectable, Repairable.
3. One proved lemma: drift composition bound or re-authentication reset.
4. Receipt format JSON: statement hash, proof hash, dependencies, sorry-debt,
   checker version, verdict.
5. Dependency-closure report for the lemma: what was actually needed versus
   full Mathlib import.
6. Falsification note: where the micro-kernel assumption breaks.

Acceptance:
- file compiles;
- no hidden `sorry`;
- receipt produced;
- baseline numbers recorded with commands;
- next quantum named from evidence, not enthusiasm.

## Risks

- Lean kernel extraction may be harder than the slogan.
- Proof terms may be large; compression and sharing are required.
- Elaboration may remain slow even if checking is fast.
- Index consistency across toolchain versions is a real distributed-systems
  problem.
- Social adoption matters: Mathlib maintainers must see this as service, not
  capture.

## Principle

Honesty in a game with growing reward: every checked shard increases trust in
the next call. Cheating must require forging history, not one answer.
