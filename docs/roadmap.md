# Roadmap

| Phase | Package | Status | Summary |
|---|---|---|---|
| 0 | CubeKit | ✅ built, green | Cube state model, move engine, facelet converters, validation |
| 1 | CubeRender | ✅ built, green | SceneKit 3D cube, animated moves, gesture rotation |
| 2a | CubeKit | ✅ built, green | Orientation model + whole-cube rotations |
| 2b | CubeRender | ✅ built, green | Animate rotations; resolve face layers through the grip |
| 2c | SolverKit | ✅ built, green | Human CFOP solver → staged, annotated moves |
| — | CI | ✅ | `swift test` per package on macOS, every push |
| 3 | ScanKit | ⬜ planned | Camera capture → color detection → confirm net → solver |
| 4 | TutorKit | ⬜ planned | F2L case DB, coach mode, drills, progress; intuitive presentation |
| 5 | — | ⬜ planned | Polish: onboarding, haptics, accessibility, left-handed options |
| — | App target | ⬜ suggested | Wire the packages into a runnable SwiftUI app |

## Done (Phases 0–2)

The engine is complete and validated: a cube you can model, mutate, validate,
rotate, render, animate, and **solve** (cross + F2L + 2-look last layer),
end-to-end, proven by CI.

## Deferred from Phase 2 (land in Phase 4)

- **Intuitive `y`-rotation presentation** of F2L. The solver emits correct
  fixed-frame moves today; the CubeKit rotation machinery is in place to
  re-present F2L as "do a `y`, then insert."
- **The 41-case F2L name catalog** (+ "why it works"). Each F2L stage currently
  carries a lightweight, stable configuration descriptor (`caseId`/`caseName`)
  good enough to key drills.
- **Wide/slice turns** (`Rw`, `M`, …) in CubeKit — groundwork, not yet needed.

## Remaining phases

- **Phase 3 — ScanKit:** see [`phases/phase-3-scankit.md`](phases/phase-3-scankit.md).
- **Phase 4 — TutorKit:** see [`phases/phase-4-tutorkit.md`](phases/phase-4-tutorkit.md).
- **Later stretch:** Kociemba optimal-solve mode (behind the existing `Solution`
  interface), CoreML scanner, AR overlay on the real cube, timer/stats, iCloud
  sync.

## Suggested immediate next step

A small **SwiftUI app target** that composes CubeKit + CubeRender + SolverKit:
scramble → watch the staged solution play in 3D. It's a satisfying way to see the
whole stack working before adding scanning or the teaching layer, and it flushes
out any integration gaps early.

➡️ **Full actionable list with checklists:** [`next-steps.md`](next-steps.md).
