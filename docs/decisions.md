# Decision log

Short ADR-style notes on the choices that shaped the build and their trade-offs.

## D1 — Native iOS, SwiftUI, modular Swift packages
Testable engine independent of UI/camera; an app target composes them later.
Packages compile on Linux too (except the SceneKit/SwiftUI parts of CubeRender).

## D2 — Cubie model as source of truth; facelets derived
Canonical Kociemba corner/edge permutation+orientation. Moves defined once at the
cubie level. Facelets (scanner input / renderer output) are derived. Keeps the
move engine tiny and verifiable.

## D3 — Tutor-first, human CFOP, white cross, 2-look LL
Product is about *learning F2L*. Solve output is human CFOP grouped by stage, not
an optimal 20-move machine solution. White cross + 2-look OLL/PLL are the
simplest teaching defaults. (Solver internally solves the D-layer cross; which
color sits on the bottom is a render-scheme choice.)

## D4 — Color-detection scanning for the MVP
Vision + color clustering with a calibration step and a manual-correction net,
over an ML model — faster to build, works offline. CoreML is an upgrade path
behind the same pipeline boundary. *(Phase 3, not built.)*

## D5 — Body frame + orientation for rotations
**User choice:** emit natural `y`-rotations in teaching output → CubeKit must
understand rotations. Chosen model: `cp/co/ep/eo` are body-frame; a separate
24-element `Orientation` tracks the grip. Rotations change only the grip; face
turns resolve through it. Identity grip == pre-rotation behavior, so Phase-0
tests are untouched. Wide/slice turns deferred (not on the critical path).

## D6 — Fixed slots, repaint from facelets (renderer)
Cubie nodes never permanently move; turns animate cosmetically then repaint from
the post-move facelets. No transform drift; CubeKit stays authoritative.

## D7 — Search-derived solving, not hand-authored tables
**Trade-off, made under "no compiler available."** Hand-transcribing 41 F2L algs
(+ OLL/PLL) unrun was too risky. Instead: cross & F2L via IDA\* with
pattern-database heuristics; last layer via a small BFS over ~5 standard
first-two-layers-preserving macros. The moves are *derived* from the
Phase-0-validated move tables, so correctness rides on the end-to-end property
test rather than transcription accuracy.

**Consequences (deferred to Phase 4):**
- F2L output is efficient-ish fixed-frame moves, **not** the intuitive "pair-up
  then insert" form the product wants.
- The solver emits fixed moves, **not** `y`-rotations, despite D5 — the rotation
  machinery is built and used by the renderer, and re-presenting F2L in
  rotation form is a teaching-layer concern.
- F2L stages carry a lightweight config descriptor instead of real 41-case names.

If you want the authored intuitive catalog instead, do it with a running
`swift test` and keep the search as a verified fallback.

## D8 — External-truth / property tests over golden values
Every package is anchored to invariants a self-consistent bug can't satisfy:
`(R U)¹⁰⁵`, superflip, scramble∘inverse, rotation conjugation identities, and the
solver's "random scrambles actually solve." This paid off directly:

> **The `edgeFacelet` bug.** Two sticker indices pointed at face *centers*
> instead of the intended stickers. The facelet↔cubie **round-trip tests passed**
> (both directions used the same wrong table), but the per-face-uniformity test
> (CubeKit) and the geometry cross-check (CubeRender) failed on the first real CI
> run and pinned it exactly. Lesson: round-trips prove consistency, not
> correctness — always keep at least one absolute-truth assertion.

## D9 — CI on macOS
SceneKit/SwiftUI are Apple-only, so `swift test` runs on `macos-14` for all three
packages on every push. This was the first real compile and immediately earned
its keep (see D8).
