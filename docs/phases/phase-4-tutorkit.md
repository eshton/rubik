# Phase 4 — TutorKit ⬜ (plan)

The teaching layer — the actual point of the app. Turns SolverKit's staged output
into a coaching experience, and is where the **intuitive F2L presentation** and
**real case names** deferred from Phase 2 finally land.

## Deliverable

`Packages/TutorKit` (depends on CubeKit, SolverKit, and CubeRender for previews)
plus the SwiftUI Coach / Trainer / Library screens.

## Core pieces

### 1. F2L case database (the deferred catalog)
All 41 cases, each with: id, name, recognition pattern, the **intuitive**
algorithm (pair-up → insert), a short "why it works", and the efficient alg where
relevant. Recognition computes a config key from the pieces' positions/orientations
relative to the target slot (the solver already computes a stable `caseId`
descriptor to build on).

### 2. Intuitive `y`-rotation presentation
Re-present each F2L stage as "do a `y`, then insert," using the CubeKit rotation
machinery (already built in Phase 2a and animatable in 2b). Two options:
- attach the named intuitive alg from the case DB (preferred for teaching), or
- post-process the solver's fixed-frame moves into a rotation-decorated form.
Keep SolverKit's search as the verified correctness fallback.

### 3. Modes
- **Coach my solve** — scan (Phase 3) → step through Cross, then F2L pair by pair.
  For each pair: name the case, highlight the pair on the 3D cube
  (`CubeSceneController.setHighlight`), play the moves slowly, then "do it on your
  cube" and confirm. Nudge the learner to recognize the case first.
- **F2L trainer / drill** — generate a scramble that leaves a specific F2L case
  (cross solved), solve just that case, repeat. **Spaced repetition** over weak
  cases.
- **Algorithm library** — browse the 41 cases with 3D previews.

### 4. Progress tracking
Per-case mastery, recognition speed, an "intuitive F2L ready" milestone. Local
persistence (SwiftData / Core Data).

## Reuse
- `CFOPSolver` staged `Solution` + `caseId` (SolverKit).
- `CubeSceneController.setHighlight(slots:dimOthers:)` — the teaching hook stubbed
  in Phase 1.
- `MovePlayer` for stepped playback; CubeKit rotations for the y-form.

## Teaching principle
Teach case **recognition** and the intuitive principle over rote recall; drill
weak cases; surface the "ready for full intuitive F2L" milestone rather than
pushing all 41 algs.
