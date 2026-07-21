# SolverKit

The human-CFOP solver for **CubeCoach** (see `../../DESIGN.md`). Turns a
scrambled `CubeKit.CubeState` into an annotated, staged `Solution`:
**Cross → F2L → OLL → PLL**. Depends on `CubeKit`.

```swift
import CubeKit
import SolverKit

let scramble = CubeState.solved.applying(sequence: "R U R' U' F2 L' B D2")
let solution = CFOPSolver().solve(scramble)

for stage in solution.stages {
    print(stage.explanation, stage.turns.notation)   // e.g. "Insert F2L pair 1 of 4.  R U R'"
}
assert(scramble.applying(solution.turns).isSolved)
```

## How it solves (and why it's built this way)

Correctness is the priority, and nothing here can be compiled in the dev
environment, so the solver is **search-based** wherever a mistake would be
costly — the moves are *derived*, not transcribed:

- **Cross** — IDA\* over all six faces, guided by the exact single-edge
  distance of each of the four D-cross edges (max = admissible heuristic).
- **F2L** — each pair inserted by IDA\* over the five non-D faces, with the goal
  requiring the cross *and* every already-solved pair to stay intact (so the
  search can extract a buried piece and restore anything it disturbs). The
  heuristic is the max of exact pattern-database distances for the cross edges,
  the solved pairs, and the pair being placed.
- **Last layer** — 2-look in shape, but driven by a handful of well-known,
  first-two-layers-preserving macro algorithms (OLL edge alg, Sune/Anti-Sune,
  A-perm corner 3-cycle, U-perm edge 3-cycle) with a small deduplicated BFS over
  AUF + macro. No 57/21-case recognition to get wrong — correctness needs only
  that the macros are transcribed correctly (checked in isolation) and that the
  set reaches every case within the search depth.

Pattern databases are tiny (24 states per edge, ≤576 per pair) and built once at
`CFOPSolver()` init.

## What's deliberately deferred

- **Intuitive presentation with `y`-rotations.** The engine emits correct
  fixed-frame face moves; re-presenting F2L in the natural "do a `y`, then
  insert" form (the rotation machinery for which now exists in CubeKit) is a
  teaching-layer concern for Phase 4.
- **The full 41-case F2L catalog** (names + "why it works"). Each F2L stage
  currently carries a lightweight, stable configuration descriptor
  (`caseId`/`caseName`) — enough to key drills — with the human names to follow
  as a data task.
- Optimal (Kociemba) mode remains a future alternative behind this same
  `Solution` interface.

## Tests

```
cd Packages/SolverKit && swift test
```

- **End-to-end anchor:** many seeded random scrambles are solved
  (`scramble.applying(solution.turns).isSolved`).
- **Stage invariants:** the cross stage leaves the D-cross solved; the four F2L
  stages leave the first two layers complete.
- **Macro properties:** every last-layer macro preserves the first two layers;
  the A-/U-perms are pure corner/edge 3-cycles; Sune never flips an edge — so a
  transcription slip fails loudly and locally.
