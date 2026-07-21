# Phase 1 — CubeRender ✅

A SceneKit-backed 3D cube that renders any `CubeState`, animates `Move`s and
rotations, and is exposed as a SwiftUI `CubeView`. Depends on CubeKit.

## Design: fixed slots, repaint from facelets

26 cubie nodes in fixed grid positions, all under a **container** node that
carries the cube's orientation. A **face turn** spins the resolved body layer
under the container, then repaints every sticker from `CubeState.facelets`
(drift-free, CubeKit stays authoritative). A **rotation** spins the whole
container. See [`../architecture.md`](../architecture.md) §3.

## Files

| File | Platform | Role |
|---|---|---|
| `CubeGeometry.swift` | any | Facelet→slot map, layer membership, rotation axes |
| `CubeColorScheme.swift` | any | `Face`→RGB; default Western scheme |
| `CubeAnimating.swift` | any | Protocol the player drives (no SceneKit types) |
| `MovePlayer.swift` | Apple | Turn-queue driver: play/pause/step/speed |
| `CubeSceneController.swift` | Apple | Builds the scene; `repaint`/`animate`/`setHighlight` |
| `CubeView.swift` | Apple | `UIViewRepresentable`/`NSViewRepresentable` + Previews |

Geometry and color logic are SceneKit-free (unit-tested anywhere); SceneKit /
SwiftUI files are guarded by `#if canImport(...)`.

## Default color scheme

Western: U white, D yellow, F green, B blue, R red, L orange.

## Verified

- **Pure-logic tests:** the facelet→slot map is a valid covering (corner slots
  get 3 stickers, edges 2, centers 1), every corner/edge's stickers resolve to a
  single slot **consistent with CubeKit's cubie tables**, layers are 9 cubies,
  colors distinct.
- **Visual (Xcode Previews):** solved renders correctly; `R` then `R'` returns to
  the same image; scramble then inverse returns to solved; drag orbits the camera.

## Usage

```swift
CubeView(state: .solved)                       // static

let player = MovePlayer(moves: [Move](sequence: "R U R' U'")!)
CubeView(player: player)                       // player.play()/stepForward()/…
```

## Phase 2b addition (rotation animation)

`animate` handles `Turn` (face move or rotation): rotations spin the container in
world space and pin the exact transform; face turns resolve through the resulting
state's orientation to the body layer that moves. `MovePlayer`/`CubeAnimating`
speak `Turn`; a face-only `MovePlayer(moves:)` convenience remains.
