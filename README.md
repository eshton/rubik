# rubik — CubeCoach

An iOS app that **teaches the F2L method** of solving a Rubik's cube: 3D
visualization, camera scanning of a real cube, and a human-readable CFOP solve
built around learning F2L.

- **Documentation:** [`docs/`](docs/README.md) — vision, architecture, decisions,
  per-phase notes, and a "continue on your machine" guide.
- **Design / brainstorm:** [`DESIGN.md`](DESIGN.md) — the original vision.
- **For agents:** [`CLAUDE.md`](CLAUDE.md).
- **Current status:** Phases 0–2 built and green in CI (model, 3D render, solver).

## Packages

| Package | Status | Purpose |
|---|---|---|
| [`Packages/CubeKit`](Packages/CubeKit) | ✅ Phase 0 | Cube state model, move engine, facelet converters, validation |
| [`Packages/CubeRender`](Packages/CubeRender) | ✅ Phase 1 | SceneKit 3D cube, animated moves + rotations, SwiftUI `CubeView` |
| [`Packages/SolverKit`](Packages/SolverKit) | ✅ Phase 2 | Human CFOP solver → staged, annotated moves |
| `ScanKit` | ⬜ planned | Camera capture, sticker detection, color classification |
| `TutorKit` | ⬜ planned | F2L case DB, lessons, practice/drills, progress |

Each package is a standalone SwiftPM module so the engine is testable without
the UI or camera, and an Xcode app target/workspace can compose them later.

## Building & testing CubeKit

```sh
cd Packages/CubeKit
swift test
```

Requires a Swift 5.9+ toolchain (Xcode 15+ on macOS, or the Swift toolchain on
Linux). See [`Packages/CubeKit/README.md`](Packages/CubeKit/README.md) for the
model design and the external-truth invariants the tests are anchored to.
