# CubeRender

The 3D visualization package for **CubeCoach** (see `../../DESIGN.md`). Renders
any `CubeKit.CubeState` as an interactive SceneKit cube, animates `Move`s, and
exposes a SwiftUI `CubeView`. Depends on `CubeKit`.

## Design: fixed slots, repaint from facelets

The cube is **26 cubie nodes in fixed grid positions** (slots). They never
permanently move. A turn is animated cosmetically — the 9 layer nodes are
reparented under a pivot, rotated 90°, then snapped back — and on completion
every sticker is **repainted from the post-move `CubeState.facelets`**.

The payoff: zero transform drift over long sequences, and `CubeKit` stays the
single source of truth. Any move the model gets right, the view shows right.

## What's here

| File | Platform | Role |
|---|---|---|
| `CubeGeometry.swift` | any | Facelet → slot map, layer membership, rotation axes |
| `CubeColorScheme.swift` | any | `Face` → RGB; default Western scheme |
| `CubeAnimating.swift` | any | Protocol the player drives (no SceneKit types) |
| `MovePlayer.swift` | Apple | Move-queue driver: play/pause/step/speed |
| `CubeSceneController.swift` | Apple | Builds the scene; `repaint` / `animate` / `setHighlight` |
| `CubeView.swift` | Apple | `UIViewRepresentable`/`NSViewRepresentable` + Previews |

The geometry and color logic are deliberately free of SceneKit/UIKit so they
compile and unit-test anywhere; the SceneKit/SwiftUI files are guarded by
`#if canImport(...)`.

## Usage

```swift
import SwiftUI
import CubeKit
import CubeRender

// Static state
CubeView(state: .solved)

// Animated playback
let player = MovePlayer(moves: [Move](sequence: "R U R' U'")!)
CubeView(player: player)
// player.play() / player.stepForward() / player.stepBackward()
```

`CubeView` enables SceneKit camera control, so drag to orbit.

## Tests

```
cd Packages/CubeRender && swift test
```

Tests cover the platform-free logic: the facelet→slot map is a valid covering
(corner slots get 3 stickers, edges 2, centers 1), every corner/edge's stickers
resolve to a single slot **consistent with CubeKit's cubie tables**, each layer
has 9 cubies, and the color scheme is complete and distinct. The SceneKit
rendering itself is verified visually via Xcode Previews (solved renders
correctly; `R` then `R'` returns to the same image; scramble then inverse
returns to solved).

> **Note:** SceneKit is Apple-only, so `swift test` runs the pure-logic suite;
> the visual layer requires Xcode 15+/a simulator or device.
