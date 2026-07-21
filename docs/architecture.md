# Architecture

Native iOS, SwiftUI shell, **feature-modular** as independent Swift packages so
the engine is testable without the UI or camera. An Xcode app target/workspace
composes them (not built yet — see [`continue.md`](continue.md)).

```
rubik/
  DESIGN.md                 original brainstorm
  docs/                     this documentation
  .github/workflows/ci.yml  swift test per package on macOS
  Packages/
    CubeKit/     ✅ cube model, moves, facelet converters, validation, rotations
    CubeRender/  ✅ SceneKit 3D cube, animated moves + rotations, SwiftUI CubeView
    SolverKit/   ✅ human CFOP solver -> staged, annotated Solution
    ScanKit/     ⬜ camera capture, sticker detection, color classification
    TutorKit/    ⬜ F2L case DB, lessons, drills, progress
```

## Dependency graph

```
CubeKit  ─────────────┐
   ▲                  │
   │                  ▼
CubeRender        SolverKit
   ▲                  ▲
   └──── TutorKit ────┘   (planned)
ScanKit ─► CubeKit        (planned)
```

CubeKit is the foundation everything depends on; nothing depends on the UI
packages.

## Load-bearing design decisions

### 1. Cubie model is the source of truth (CubeKit)

State is stored at the **cubie level** — corner/edge permutation + orientation
(`cp/co/ep/eo`), the canonical Kociemba representation. The flat **54-facelet**
form (what the scanner produces and the renderer consumes) is *derived*. Moves
are defined once, at the cubie level, from the canonical Kociemba tables; the
whole move engine is one permute-and-add-orientation step.

Correctness is pinned by **external-truth tests** a wrong table can't satisfy by
accident: `R`⁴ = identity, sexy-move⁶ = identity, `(R U)`¹⁰⁵ = identity, Reid's
superflip algorithm, scramble∘inverse, facelet round-tripping.

### 2. Body frame + orientation (CubeKit rotations)

To support whole-cube rotations (`x y z`) without breaking the model, `cp/co/ep/eo`
are the **body frame** (relative to the cube's own centers) and a separate
`Orientation` (the 24-rotation group) records how the cube is held. A rotation
changes only the orientation; a face turn resolves through it to the body face
actually in that space position. **At the identity grip everything behaves
exactly as before**, so the Phase-0 invariants are untouched.

Deferred: wide (`Rw`/`r`) and slice (`M E S`) turns — groundwork only; nothing on
the critical path needs them yet.

### 3. Fixed slots, repaint from facelets (CubeRender)

The 3D cube is 26 cubie nodes in **fixed grid positions**; they never permanently
move. A face turn animates cosmetically (spin the layer, snap back) and then
**repaints every sticker from the post-move `CubeState.facelets`** — zero
transform drift over long sequences, and CubeKit stays the single source of
truth. Rotations spin a container node that carries the orientation. Pure
geometry/color logic is SceneKit-free and unit-tested; the SceneKit/SwiftUI code
is guarded by `#if canImport(...)`.

### 4. Search-derived solving (SolverKit)

The solver is **search-based** wherever a hand-authored table would be a
correctness liability (no toolchain was available while writing it):

- **Cross** — IDA\* over all faces, admissible heuristic = max single-edge
  pattern-database distance.
- **F2L** — per pair, IDA\* over the five non-D faces; the goal preserves the
  cross and every already-solved pair (so it extracts buried pieces and restores
  what it disturbs); heuristic = max of cross / solved-pair / current-pair PDBs.
- **Last layer** — 2-look in shape, driven by a handful of first-two-layers-
  preserving macro algorithms (OLL edge alg, Sune/Anti-Sune, A-perm, U-perm) via
  a small deduplicated BFS over AUF + macro. No 57/21-case recognition to get
  wrong.

Output is an ordered list of annotated `SolveStage`s (Cross → F2L×4 → OLL edges →
OLL corners → permute). Correctness is anchored by an end-to-end property test
(random scrambles solve) plus macro-property tests.

## Testing philosophy

Every package leans on **external-truth / property tests** rather than
golden-value assertions, because those catch real bugs a self-consistent typo
would slip past. (Case in point: two `edgeFacelet` typos survived the round-trip
tests but were caught immediately by the per-face-uniformity and geometry
cross-check tests — see [`decisions.md`](decisions.md).) CI runs `swift test` for
all three packages on every push.
