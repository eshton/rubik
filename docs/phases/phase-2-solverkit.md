# Phase 2 — SolverKit ✅ (with deferrals)

Turns a scrambled `CubeState` into an annotated, staged human-CFOP `Solution`
(Cross → F2L → OLL → PLL). Depends on CubeKit. Split into three sub-phases:

- **2a — CubeKit:** orientation model + rotations (see
  [`phase-0-cubekit.md`](phase-0-cubekit.md) and
  [`../architecture.md`](../architecture.md) §2).
- **2b — CubeRender:** animate rotations (see
  [`phase-1-cuberender.md`](phase-1-cuberender.md)).
- **2c — SolverKit:** the solver itself.

## Public API

```swift
let solution = CFOPSolver().solve(scramble)          // scramble: CubeState
// or: CFOPSolver().solve(scramble: [Move])
for stage in solution.stages {
    print(stage.kind, stage.explanation, stage.turns.notation, stage.caseId as Any)
}
assert(scramble.applying(solution.turns).isSolved)
```

`SolveStage.Kind` = `.cross | .f2l(pair:) | .ollEdges | .ollCorners | .permutation`.

## How it solves (search-derived — see decision D7)

- **Cross** (`CrossSolver`) — IDA\* over all six faces; heuristic = max exact
  single-edge distance for the four D-cross edges.
- **F2L** (`F2LSolver`) — each pair inserted by IDA\* over the five non-D faces;
  goal requires the cross **and** every already-solved pair to stay intact (so it
  extracts buried pieces and restores disturbances); heuristic = max of exact
  pattern-database distances for the cross, solved pairs, and current pair.
- **Last layer** (`LastLayerSolver`) — 2-look in shape, driven by
  first-two-layers-preserving macros (`F R U R' U' F'`, Sune, Anti-Sune, A-perm
  corner 3-cycle, U-perm edge 3-cycle) via a deduplicated BFS over AUF + macro.
  No 57/21-case recognition to mis-transcribe.

Pattern databases are tiny (24 states/edge, ≤576/pair) and built once at
`CFOPSolver()` init.

## Verified

- **End-to-end anchor:** many seeded random scrambles solve
  (`scramble.applying(solution.turns).isSolved`) — **green in CI**.
- **Stage invariants:** cross stage leaves the D-cross solved; four F2L stages
  leave the first two layers complete.
- **Macro properties:** every last-layer macro preserves the first two layers;
  A-/U-perms are pure 3-cycles; Sune never flips an edge.

## Deferred (→ Phase 4 / TutorKit)

- **Intuitive `y`-rotation presentation** of F2L. Engine emits correct
  fixed-frame moves; the rotation machinery exists to re-present them.
- **The 41-case F2L name catalog** (+ "why it works"). Stages carry a stable
  config descriptor (`caseId`/`caseName`) for now.
- **Optimal (Kociemba) mode** — a future alternative behind the same `Solution`
  interface.

## Known characteristics / gotchas

- The F2L search is **CPU-bound**; the end-to-end test over ~40 scrambles takes
  minutes in CI. Fine for correctness; if you need speed, add stronger
  heuristics/PDBs or the authored F2L catalog.
- The solver assumes a standard solvable cube; validate scanned states with
  `CubeState.isValid` before solving.
