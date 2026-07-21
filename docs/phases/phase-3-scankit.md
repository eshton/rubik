# Phase 3 — ScanKit ⬜ (plan)

Camera scanning: point the phone at a real cube, capture its state, load it into
a `CubeState` for the solver. **Color-detection MVP** (decision D4).

## Deliverable

A new `Packages/ScanKit` (depends on CubeKit) plus the SwiftUI capture/confirm
screens. Produces a validated `CubeState` (or a clear error) for SolverKit.

## Flow

1. **Guided capture** — on-screen 3×3 grid overlay; the user presents each face
   in a fixed order (e.g. keep white on bottom; rotate through F→R→B→L, then U,
   then D). Fixed orientation removes ambiguity about which center is which.
2. **Sampling** — AVFoundation frame → sample the 9 grid-cell centers → average a
   small patch per cell (noise reduction) → convert to a hue/lightness space.
3. **Calibration** — the six center stickers are known-unique; use them as
   anchors so classification is **relative to this cube under this lighting**,
   not absolute RGB. *(Biggest robustness win.)*
4. **Confirmation** — show the detected net (unfolded cube); let the user tap any
   sticker to correct its color. Run `CubeState.isValid` (via
   `CubeState(facelets:)` then `validate()`) and **highlight impossible states**
   so a misread never silently produces a wrong solve.
5. **Hand-off** — build the `CubeState` and pass it to `CFOPSolver`.

Include a **manual-entry fallback** (tap colors onto a net) — also doubles as an
"enter a scramble" path.

## Architecture notes

- Keep the pipeline boundary **patch → color label** clean so a CoreML classifier
  can replace the color-clustering step later without touching capture/confirm.
- The color→`Face` mapping is the inverse of `CubeColorScheme`; reuse the Western
  scheme's anchors, but classify relative to the scanned centers.
- ScanKit outputs facelets in CubeKit's `U R F D L B` layout; be careful mapping
  physical capture orientation → facelet indices (write tests with saved sample
  frames).

## Testing

- Feed saved sample images / synthetic facelet arrays through the classifier and
  assert the recovered `CubeState`.
- Assert the confirmation flow + validator reject a deliberately corrupted net
  (mirror CubeKit's `testCorruptedNetIsCaught`).

## Risks & mitigations

- **Lighting** → relative (calibrated) classification + mandatory
  human-confirmation + validity checking.
- **Impossible states** → `CubeState.validate()` flags before solving; UI guides
  the user to the offending sticker.
- **On-screen vs in-hand orientation confusion** → fixed capture order + a
  persistent "keep this face toward you" hint.
