# Continue on your machine

Everything is committed and on the repo's default branch. Here's how to pick it
up locally.

## Prerequisites

- **macOS with Xcode 15+** (SceneKit/SwiftUI in CubeRender are Apple-only).
- CubeKit and SolverKit are pure Swift and also build under a Linux Swift 5.9+
  toolchain if you prefer.

## Get it running (a couple of minutes)

```sh
git clone https://github.com/eshton/rubik.git
cd rubik

# Test each package (mirrors CI)
cd Packages/CubeKit    && swift test && cd -
cd Packages/CubeRender && swift test && cd -
cd Packages/SolverKit  && swift test && cd -   # slow (minutes) — F2L search is CPU-bound
```

CI runs exactly this on macOS for every push (`.github/workflows/ci.yml`).

## Open in Xcode

There's **no app target yet** — each package opens on its own:

```sh
open Packages/CubeRender/Package.swift   # then use Xcode Previews on CubeView
```

The fastest way to *see* it working is the suggested next step below.

## Where to resume

Read [`roadmap.md`](roadmap.md) first, then:

1. **Suggested first move — a SwiftUI app target** composing CubeKit +
   CubeRender + SolverKit: scramble → play the staged solution in 3D via
   `MovePlayer` + `CubeView`. Flushes out integration gaps and gives you
   something runnable.
   ```swift
   let scramble = CubeState.scramble(length: 25).state
   let solution = CFOPSolver().solve(scramble)
   let player = MovePlayer(initialState: scramble, turns: solution.turns)
   // CubeView(player: player); player.play()
   ```
2. **Phase 3 — ScanKit:** [`phases/phase-3-scankit.md`](phases/phase-3-scankit.md).
3. **Phase 4 — TutorKit:** [`phases/phase-4-tutorkit.md`](phases/phase-4-tutorkit.md)
   — where the intuitive F2L presentation and real case names land.

## Gotchas worth knowing

- **SolverKit tests are slow** (F2L IDA\* is CPU-bound; ~minutes for the full
  property test). Correct, not fast — see [`phases/phase-2-solverkit.md`](phases/phase-2-solverkit.md).
- **Solver output is fixed-frame moves**, not `y`-rotations, and F2L stages carry
  a config descriptor rather than real case names — both intentional deferrals to
  Phase 4 (decision [D7](decisions.md)).
- **Wide/slice turns** (`Rw`, `M`, …) aren't implemented in CubeKit yet
  (groundwork only).
- **Always `CubeState.isValid`-check** a scanned/constructed state before solving.
- Keep at least one **absolute-truth** test per data table — round-trips alone
  hide self-consistent typos (see [D8](decisions.md)).

## Conventions

- Develop on a feature branch; CI must be green before merging.
- Tests favor **external-truth / property** assertions over golden values.
- Model changes go through CubeKit; UI packages never become a source of truth.
