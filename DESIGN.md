# CubeCoach — an iOS app that teaches the F2L method

> Design / brainstorm document. Naming ("CubeCoach") is a placeholder.

An iOS app that **teaches you the F2L method** of solving a Rubik's cube.
Three pillars:

1. **3D visualization** — an interactive, animated cube you can rotate and
   watch execute moves.
2. **Camera scan** — point the camera at your real cube, capture its state,
   and load it into the app.
3. **Guided solve** — show the moves to solve, framed around learning F2L.

Decisions locked in:

- **Focus:** *tutor-first* — the goal is that you learn F2L, not just get an
  answer. Solving is in service of teaching.
- **Solver:** *human CFOP* — Cross → F2L → OLL → PLL, human-readable moves
  grouped by stage, with F2L case recognition (~50–60 moves, follows the way
  a person actually solves, unlike a 20-move optimal machine solution).
- **Scan:** *color detection* (Vision + color clustering with a calibration
  step). Robust enough with guided capture, works offline, ML upgrade later.

---

## The core idea

Most cube apps are *solvers* — scan, get 20 cryptic moves, done. They don't
make you better. CubeCoach is a **coach**: it meets you at your cube, sees
what you're holding, and walks you through the F2L thought process — pairing a
corner with its edge and inserting it — until the pattern recognition becomes
yours. The scanner and 3D cube exist to serve that teaching loop.

The emotional target: the moment F2L "clicks" and you stop memorizing 41
algorithms and start *seeing* the pairs. The app should push you toward
intuitive F2L, not rote recall.

---

## Understanding the domain

CFOP has four stages:

1. **Cross** — solve the 4 bottom edges around one center (intuitive).
2. **F2L** (First Two Layers) — insert 4 corner+edge *pairs* to finish the
   bottom two layers simultaneously. This is the heart of the app.
3. **OLL** (Orient Last Layer) — make the top face one color.
4. **PLL** (Permute Last Layer) — position the last-layer pieces.

**Why F2L is hard to learn and where the app adds value:**
- F2L is *pair-based*: find a corner and its matching edge, join them, insert.
- There are 41 canonical cases, but good solvers do it *intuitively* by
  understanding a handful of principles rather than memorizing all 41.
- The classic beginner failure is not recognizing which case you're in and
  which pair to work on next. **Case recognition is the skill to teach.**

So the teaching engine must: identify the current F2L case, name it, explain
*why* the algorithm works (pair on top → hide → insert), and let you drill it.

---

## Proposed architecture

Native iOS, SwiftUI shell, feature-modular. Suggested Swift Package layout so
the engine is testable without the UI or camera:

```
CubeCoach/                     App target (SwiftUI)
Packages/
  CubeKit/         Cube state model, move engine, validation
  SolverKit/       Human CFOP solver → staged, annotated move list
  ScanKit/         Camera capture, sticker detection, color classification
  TutorKit/        F2L case DB, lessons, practice/drill logic, progress
  CubeRender/      SceneKit scene, move animation, highlighting
```

### 1. CubeKit — state model & move engine
- **Representation:** 54-facelet model (6 faces × 9 stickers) plus a
  cubie-level model (corner/edge permutation + orientation) for the solver.
  Facelet ↔ cubie converters both ways.
- **Moves:** standard Singmaster notation — `U D L R F B` with `'` and `2`,
  plus wide/rotations (`u`, `x y z`) needed for F2L.
- **Apply/undo/scramble**, and a **validity checker** (corner/edge parity,
  no duplicate/impossible stickers) — essential because scans will be wrong
  sometimes and we must fail gracefully.
- Pure value types, no UIKit — fully unit-testable.

### 2. SolverKit — human CFOP solver
- Produce a solution *the way a person solves*, as an ordered list of
  **annotated stages**: `Cross`, `F2L pair 1..4`, `OLL`, `PLL`.
- Each stage carries: the moves, a plain-English description, and (for F2L)
  the **recognized case id + name** so TutorKit can attach a lesson.
- Approach:
  - **Cross:** heuristic/BFS-based cross solver on the chosen bottom color.
  - **F2L:** locate each corner+edge pair, classify into one of the 41 cases,
    emit the human algorithm for that case (from the F2L case DB). Prefer the
    "conceptual" solution (bring pair to top, then insert) so the explanation
    matches the moves.
  - **OLL/PLL:** 2-look by default (simpler to learn: 2-look OLL = 10 algs,
    2-look PLL = 6), with full 1-look as an optional advanced setting.
- Keep the last-layer solver behind a protocol so we can later drop in a
  Kociemba/min2phase port for an optional "just solve it optimally" mode
  without touching the teaching path.

### 3. ScanKit — camera scanning (color detection MVP)
- **Guided capture flow:** on-screen 3×3 grid overlay; user presents each face
  in a prescribed order (e.g. keep white on bottom, rotate through
  F→R→B→L, then U, then D). Fixed orientation removes ambiguity about which
  center is which.
- **Pipeline:** AVFoundation capture → sample the 9 grid-cell centers →
  average color in a small patch per cell (reduces noise) → convert to a
  hue/lightness space → cluster the 54 samples into 6 groups.
- **Calibration step:** the 6 centers are known-unique colors; use them as
  anchors so classification is *relative* to this cube under this lighting,
  not absolute RGB. This is the single biggest robustness win for color
  detection.
- **Confirmation UI:** show the detected net (unfolded cube), let the user tap
  any sticker to correct its color before solving. Run CubeKit's validity
  checker and highlight impossible states.
- Manual-entry fallback (tap colors onto a net) for when the camera struggles
  or the user prefers it — also doubles as the "enter a scramble" path.
- **ML upgrade path (later):** swap the color classifier for a small CoreML
  model; the pipeline boundary (patch → color label) stays the same.

### 4. TutorKit — the teaching layer (the point of the app)
- **F2L case database:** all 41 cases, each with id, name, the recognition
  pattern, the algorithm(s), a short "why it works" explanation, and the
  intuitive alternative where relevant.
- **Modes:**
  - **Coach my solve:** scan your cube → step through Cross, then F2L pair by
    pair. For each pair the app names the case, shows the pair highlighted on
    the 3D cube, plays the moves slowly, then asks you to do it on your real
    cube and tap "done." Nudges toward recognizing the case yourself first.
  - **F2L trainer / drill:** app generates a scramble that leaves a specific
    F2L case (cross already solved), you solve just that case, repeat.
    Spaced-repetition over cases you're slow/weak on.
  - **Algorithm library:** browsable 41 cases with 3D previews.
- **Progress tracking:** per-case mastery, recognition speed, a "you're ready
  for intuitive F2L" milestone. Local persistence (SwiftData/Core Data).

### 5. CubeRender — 3D visualization
- **SceneKit** (recommended over RealityKit for MVP): mature, simpler for a
  procedurally-built cube, good enough animation, less overhead than AR.
- Build 26 cubies as rounded boxes with per-face sticker materials driven by
  CubeKit state. Rotate whole cube via gesture (pan → camera orbit).
- **Move animation:** rotate the affected layer's cubies about the face axis
  with easing; queue moves for playback with speed control, step
  forward/back, and pause.
- **Teaching affordances:** highlight/dim pieces (glow the target pair, fade
  the rest), ghost arrows for the next turn, and a mini "keep this face
  toward you" orientation hint so on-screen moves match the cube in hand.
- Keep RealityKit/AR (project moves onto the *real* cube through the camera)
  as an explicit future stretch, not MVP.

---

## Screen flow (MVP)

1. **Home** — Scan a cube · Learn F2L · Practice · Algorithm library.
2. **Scan** — guided 6-face capture → detected net confirmation/correction.
3. **Cube view** — 3D cube + move list grouped by stage; play/step controls.
4. **Coach** — Cross summary, then one screen per F2L pair (case name,
   highlighted pair, animation, "try it on your cube"), then 2-look OLL/PLL.
5. **Trainer** — pick/auto-select an F2L case, scramble, drill, track speed.
6. **Library** — 41 F2L cases with 3D previews and explanations.

---

## Phased build roadmap

- **Phase 0 — Foundations:** Xcode workspace + Swift packages; `CubeKit` model,
  moves, validation with unit tests. No UI yet.
- **Phase 1 — See & move:** `CubeRender` 3D cube from state + animated moves +
  gesture rotation. Feed it a hardcoded scramble.
- **Phase 2 — Solve:** `SolverKit` human CFOP (Cross + F2L + 2-look LL) with
  staged, annotated output; wire the move list + playback into the cube view.
- **Phase 3 — Scan:** `ScanKit` guided capture, color detection with
  calibration, net confirmation/correction, validity checks → feed a real
  scanned state into the solver.
- **Phase 4 — Teach:** `TutorKit` F2L case DB, Coach mode, Trainer/drill,
  algorithm library, progress tracking.
- **Phase 5 — Polish:** onboarding, haptics/sound on moves, accessibility
  (color-blind-safe sticker labels), left-handed/orientation options.
- **Later stretch:** Kociemba optimal mode, CoreML scanner, AR overlay on the
  real cube, timer/stats, iCloud sync.

---

## Key risks & how the design handles them

- **Scan accuracy under bad lighting** → relative (calibrated) color
  classification + a mandatory human confirmation/correction step + validity
  checking, so a misread never silently produces a wrong solve.
- **Impossible cube states** (miscount, illegal parity) → CubeKit validator
  flags before solving; UI guides the user to the offending sticker.
- **On-screen vs in-hand orientation confusion** (the #1 beginner frustration)
  → fixed capture orientation + persistent "keep this face toward you" hint so
  app moves map to the physical cube.
- **F2L feels like memorizing 41 algs** → teach case *recognition* and the
  intuitive principle, drill weak cases, and surface an "intuitive F2L ready"
  milestone rather than pushing rote recall.
- **Scope creep** → AR, optimal solver, and ML scanner are all explicitly
  post-MVP; the package boundaries (solver protocol, scan classifier boundary)
  are drawn so they slot in without rework.

---

## Open questions to settle before building

- Target iOS version & device floor (affects SceneKit vs RealityKit, camera
  APIs). Suggest iOS 17+ / recent iPhones.
- Color-neutral cross (any color) vs always white cross — white-only is far
  simpler to teach first; recommend white-only for MVP.
- 2-look vs full OLL/PLL as the default teaching depth (recommend 2-look).

---

## Verification criteria (per phase, when built)

- **CubeKit:** unit tests — apply a known scramble then its inverse returns to
  solved; sexy-move ×6 returns to solved; validator rejects a hand-crafted
  illegal state.
- **SolverKit:** for N random scrambles, the emitted CFOP moves applied to the
  scrambled state reach solved; every F2L stage reports a valid case id.
- **ScanKit:** test the classifier against saved sample images; confirm the
  correction UI + validator catch a deliberately corrupted net.
- **End-to-end:** scan a real cube → confirm net → get a staged solution →
  follow it on the physical cube to solved.
