# CubeCoach — documentation

An iOS app that **teaches the F2L method** of solving a Rubik's cube: an
interactive 3D cube, camera scanning of a real cube, and a human-readable CFOP
solve built around learning F2L.

This folder is the durable record of *what we're building, why, and how far we've
got*. Start here, then follow the links.

## Map

| Doc | What it covers |
|---|---|
| [`vision.md`](vision.md) | The product idea, the F2L domain, and the emotional target |
| [`architecture.md`](architecture.md) | Package layout, the dependency graph, and the load-bearing design decisions |
| [`roadmap.md`](roadmap.md) | Phase-by-phase status and what's left |
| [`next-steps.md`](next-steps.md) | **Actionable, prioritized suggestions to continue** (with checklists) |
| [`decisions.md`](decisions.md) | Decision log — the choices made and the trade-offs behind them |
| [`continue.md`](continue.md) | **How to pick this up on your own machine** (build, test, Xcode, where to resume) |
| [`phases/phase-0-cubekit.md`](phases/phase-0-cubekit.md) | ✅ Cube model, moves, validation |
| [`phases/phase-1-cuberender.md`](phases/phase-1-cuberender.md) | ✅ SceneKit 3D cube + animation |
| [`phases/phase-2-solverkit.md`](phases/phase-2-solverkit.md) | ✅ Human CFOP solver (as built + what's deferred) |
| [`phases/phase-3-scankit.md`](phases/phase-3-scankit.md) | ⬜ Camera scanning (plan) |
| [`phases/phase-4-tutorkit.md`](phases/phase-4-tutorkit.md) | ⬜ The F2L teaching layer (plan) |

## Status at a glance

- **Phases 0–2 are built, compiled, and green in CI** (macOS `swift test`).
- The solver **solves random cubes end-to-end**; the 3D cube renders and animates
  moves and rotations.
- **Deferred** (intentionally): the intuitive `y`-rotation *presentation* of F2L
  and the real 41-case F2L names — both land in Phase 4 (TutorKit).
- **Not started:** camera scanning (Phase 3) and the teaching layer (Phase 4).

See [`continue.md`](continue.md) to get running locally in a couple of minutes.
