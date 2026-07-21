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

## Running in the iOS Simulator

⚠️ **Important:** you **cannot run the app in a Simulator yet — there is no app
target in the repo.** The packages ship with unit tests and Xcode Previews only.
To get a runnable Simulator build you must first create an app target (this is
[`next-steps.md`](next-steps.md) item #1). Concretely:

1. **See the cube with zero setup (no app target):** open
   `Packages/CubeRender/Package.swift` in Xcode, open `CubeView.swift`, and show
   the **Canvas** (⌥⌘↩) — the `#Preview`s render the solved/scrambled cube. Good
   for quick visual checks, but it's not the app.

2. **Create the app target** to actually run in the Simulator:
   1. Xcode → **File ▸ New ▸ Project… ▸ iOS ▸ App** (SwiftUI, Swift). Name it
      e.g. `CubeCoach`. Save it inside the repo (e.g. `App/`).
   2. Set **iOS Deployment Target = 17.0** (matches the packages).
   3. **Signing:** Simulator builds don't need a paid account — leave
      *Automatically manage signing* on; any/no team is fine. (A *physical
      device* needs at least a free Apple ID.)
   4. **Add the local packages:** *File ▸ Add Package Dependencies… ▸ Add Local…*
      and add `Packages/CubeKit`, `Packages/CubeRender`, `Packages/SolverKit`.
      Add each library product to the app target's *Frameworks, Libraries, and
      Embedded Content*.
   5. Put a `CubeView` + `CFOPSolver` + `MovePlayer` in `ContentView` (snippet in
      [`next-steps.md`](next-steps.md) #1).
   6. Pick an iOS Simulator (e.g. *iPhone 15*) and **⌘R**.

3. **For camera scanning later (Phase 3):** the camera is **not available in the
   Simulator** — test `ScanKit` on a real device, and add an
   `NSCameraUsageDescription` string to the app's Info.plist first.

The fastest way to *see* it working is the app-target step above (next-steps #1).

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
