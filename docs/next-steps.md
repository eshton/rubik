# Next steps

Actionable suggestions for continuing in your own session, roughly in priority
order. Each has a concrete definition of done so you (or an agent) can pick one up
cold. See [`roadmap.md`](roadmap.md) for the big picture.

## 1. Runnable SwiftUI app target (recommended first)

Prove the whole stack integrates and get something you can *watch*. **This is the
prerequisite for running anything in the iOS Simulator** — there is no app target
in the repo yet, so the app cannot be launched until this exists. (Until then,
use Xcode Previews on `CubeView`; see [`continue.md`](continue.md) →
"Running in the iOS Simulator".)

**Before you can run in the Simulator:**

- [ ] Xcode ▸ File ▸ New ▸ Project ▸ **iOS App** (SwiftUI), saved in the repo
      (e.g. `App/`).
- [ ] Set **iOS Deployment Target 17.0**. Simulator needs no paid signing account
      (a physical device needs a free Apple ID).
- [ ] Add local packages via **Add Package Dependencies ▸ Add Local**:
      `Packages/CubeKit`, `Packages/CubeRender`, `Packages/SolverKit`; attach each
      product to the app target.
- [ ] (For Phase 3 camera later: add `NSCameraUsageDescription` to Info.plist;
      the camera only works on a **real device**, not the Simulator.)

**Then build the screen:**

- [ ] Add an iOS app target (Xcode) or an `App/` SwiftPM executable that depends
      on CubeKit + CubeRender + SolverKit.
- [ ] A single screen: **Scramble** button → `CubeState.scramble()` →
      `CFOPSolver().solve()` → `MovePlayer(initialState:turns:)` → `CubeView`.
- [ ] Playback controls (play/pause/step) and a stage list showing each
      `SolveStage.explanation` + `turns.notation`.
- [ ] Verify on device/simulator: scramble → the cube visibly solves itself.

```swift
let scramble = CubeState.scramble(length: 25).state
let solution = CFOPSolver().solve(scramble)
let player = MovePlayer(initialState: scramble, turns: solution.turns)
// CubeView(player: player); player.play()
```

**Done when:** you can scramble and watch a staged solve animate in 3D.

## 2. Resolve the Phase-2 deferrals (in TutorKit or CubeKit)

These are the intentional shortcuts from decision [D7](decisions.md); addressing
them is what makes the app actually *teach*.

- [ ] **Intuitive `y`-rotation presentation of F2L.** Re-present each F2L stage as
      "do a `y`, then insert." The CubeKit rotation model (Phase 2a) and its
      animation (Phase 2b) already exist; you need either the authored intuitive
      alg per case or a fixed-moves→rotation-form post-processor. Keep SolverKit's
      search as the verified fallback.
- [ ] **The 41-case F2L name catalog** (+ "why it works"). Replace the current
      `caseId`/`caseName` config descriptor with real case names/explanations.
      Build the recognizer keyed on the pair's config relative to the target slot.
- [ ] **Do it with `swift test` running** so each authored alg is verified
      (per-case: setup = inverse of alg from solved → alg solves it).

**Done when:** F2L stages read like a human teacher's steps, with named cases.

## 3. Phase 3 — ScanKit (camera → cube)

Full plan in [`phases/phase-3-scankit.md`](phases/phase-3-scankit.md).

- [ ] Guided 6-face capture with a 3×3 overlay.
- [ ] Color sampling + **calibrated** (relative-to-this-cube) classification.
- [ ] Net-confirmation UI with tap-to-correct + `CubeState.isValid` gating.
- [ ] Manual-entry fallback.

**Done when:** you can scan a real cube and get a validated `CubeState` into the
solver.

## 4. Phase 4 — TutorKit (the teaching layer)

Full plan in [`phases/phase-4-tutorkit.md`](phases/phase-4-tutorkit.md). Coach
mode, F2L trainer/drills with spaced repetition, algorithm library, progress
tracking. This is where items in #2 naturally live.

## 5. Polish & performance

- [ ] **Speed up F2L search** (SolverKit tests take minutes). Options: stronger
      admissible heuristics, a bigger pattern database, memoization, or the
      authored F2L catalog from #2 (O(1) per pair) with the search as fallback.
- [ ] **Wide/slice turns** (`Rw`, `M E S`) in CubeKit — groundwork noted in
      [`architecture.md`](architecture.md) §2; add tables + tests when a use case
      needs them.
- [ ] Onboarding, haptics on moves, color-blind-safe sticker labels, left-handed
      / orientation options.

## 6. Later stretch

- [ ] **Optimal (Kociemba) solve mode** behind the existing `Solution` interface
      (a "just solve it" toggle alongside the teaching CFOP path).
- [ ] CoreML sticker classifier (swap in behind ScanKit's patch→label boundary).
- [ ] AR overlay projecting moves onto the real cube.
- [ ] Timer/stats, iCloud sync.

## Guardrails (carry these forward)

- Keep at least one **absolute-truth** test per data table (round-trips hide
  self-consistent typos — see [D8](decisions.md)).
- `CubeState.isValid`-check any scanned/constructed state before solving.
- CubeKit stays the single source of truth; UI packages never own state.
- Keep CI green (`swift test` per package on macOS).
