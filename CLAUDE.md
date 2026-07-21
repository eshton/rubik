# CLAUDE.md

Guidance for AI agents (and humans) working in this repo. Read
[`docs/`](docs/README.md) for depth; this file is the fast orientation.

## What this is

**CubeCoach** — an iOS app that *teaches the F2L method* of solving a Rubik's
cube: interactive 3D cube, camera scanning, and a human-CFOP solve built around
learning F2L. Tutor-first: learning is the goal, solving serves it.

## Structure

Modular Swift packages under `Packages/` (an app target composes them — not built
yet):

- **`CubeKit`** ✅ — cube model (cubie-level `cp/co/ep/eo` is the source of
  truth), moves + rotations, 54-facelet converters, validation. Pure Swift.
- **`CubeRender`** ✅ — SceneKit 3D cube, animated moves/rotations, SwiftUI
  `CubeView`. Apple-only bits guarded by `#if canImport(...)`.
- **`SolverKit`** ✅ — `CFOPSolver` → staged `Solution` (Cross → F2L → OLL → PLL).
- **`ScanKit`** ⬜ — camera → `CubeState` (planned).
- **`TutorKit`** ⬜ — F2L case DB, coach, drills; the teaching layer (planned).

## Build & test

```sh
cd Packages/<Name> && swift test    # per package; mirrors CI
```

- Needs macOS/Xcode 15+ (CubeRender uses SceneKit/SwiftUI). CubeKit & SolverKit
  also build on Linux Swift 5.9+.
- CI (`.github/workflows/ci.yml`) runs `swift test` for all three on `macos-14`
  every push. **Keep it green.**
- **SolverKit tests are slow** (minutes) — the F2L search is CPU-bound.

## Key design decisions (don't relitigate silently)

- **Cubie model is authoritative; facelets are derived.** Moves defined once from
  Kociemba tables. UI packages never become a source of truth.
- **Body frame + `Orientation`** for whole-cube rotations: pieces are body-frame;
  a 24-element grip tracks orientation. Identity grip == no-rotation behavior.
- **Fixed-slot rendering:** cubie nodes never move; turns animate then repaint
  from `CubeState.facelets`.
- **Solver is search-derived** (IDA\* + pattern DBs for cross/F2L; BFS over a few
  macros for the last layer), *not* hand-authored alg tables — chosen because it
  was written with no compiler available, so correctness rides on property tests.

## Deferred / not yet done

- Intuitive **`y`-rotation presentation** of F2L and the real **41-case names**
  (→ Phase 4 / TutorKit). Solver currently emits fixed-frame moves + a config
  descriptor per F2L stage.
- **Wide/slice turns** (`Rw`, `M`, …) in CubeKit (groundwork only).

## Testing conventions

- Favor **external-truth / property tests** over golden values (`(R U)¹⁰⁵`,
  superflip, scramble∘inverse, "random scrambles actually solve").
- Keep at least one **absolute-truth** assertion per data table — round-trips
  hide self-consistent typos (a two-index `edgeFacelet` typo did exactly this;
  see `docs/decisions.md` D8).
- Always `CubeState.isValid`-check constructed/scanned states before solving.

## Where to resume

See [`docs/roadmap.md`](docs/roadmap.md) and [`docs/continue.md`](docs/continue.md).
Suggested first move: a SwiftUI **app target** (scramble → play the staged
solution in 3D via `MovePlayer` + `CubeView`) to prove the stack integrates.

## Workflow

- Branch, commit with clear messages, push; ensure CI is green before merging.
- Don't add an app store identity, real branding, or credentials to committed
  files.
