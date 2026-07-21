# CubeKit

The foundation package for **CubeCoach** (see `../../DESIGN.md`). Pure Swift, no
UIKit/SceneKit — fully unit-testable and usable on iOS, macOS, and Linux.

CubeKit models a 3×3×3 Rubik's cube and knows how to:

- represent a cube state at the **cubie level** (corner/edge permutation +
  orientation) — the canonical model the solver will reason about;
- represent a cube state at the **facelet level** (54 stickers) — what the
  camera scanner produces and what the 3D renderer consumes;
- convert losslessly between the two;
- apply **moves** in Singmaster notation (`R`, `U'`, `F2`, …);
- generate **scrambles**;
- **validate** a state (is this a physically solvable cube?).

## Why the cubie model is the source of truth

Moves are defined once, at the cubie level, using the canonical tables from
Herbert Kociemba's cube theory (permutation + orientation deltas per basic
turn). Facelets are *derived*. This keeps move logic tiny and easy to verify:
the whole move engine is one permute-and-add-orientation step, and correctness
is pinned by external-truth tests (e.g. the move `R U` has order 105).

## Facelet indexing (Kociemba layout)

54 stickers, faces in the order **U R F D L B**, each 0–8 row-major:

```
            U0 U1 U2
            U3 U4 U5
            U6 U7 U8
 L0 L1 L2   F0 F1 F2   R0 R1 R2   B0 B1 B2
 L3 L4 L5   F3 F4 F5   R3 R4 R5   B3 B4 B5
 L6 L7 L8   F6 F7 F8   R6 R7 R8   B6 B7 B8
            D0 D1 D2
            D3 D4 D5
            D6 D7 D8
```

Absolute indices: U = 0–8, R = 9–17, F = 18–26, D = 27–35, L = 36–44, B = 45–53.
Center stickers (4, 13, 22, 31, 40, 49) are fixed and define each face's color.

## Usage

```swift
import CubeKit

var cube = CubeState.solved
cube = cube.applying(sequence: "R U R' U'")   // a "sexy move"
print(cube.isSolved)                            // false

let facelets = cube.facelets                    // [Face] of length 54 for rendering
let recovered = try CubeState(facelets: facelets)   // parse a scan back
print(recovered == cube)                        // true

let scramble = CubeState.scramble(length: 25)   // (state, moves)
print(scramble.state.isValid)                   // true
```

## Scope (Phase 0)

Included: the 6 face turns (`U R F D L B`) with `'` and `2` modifiers, the
cubie/facelet models and converters, scrambling, and validation.

Deferred to later phases (documented extension points): whole-cube rotations
(`x y z`) and wide moves (`u`, `r`, …) — needed by the F2L solver — and the
human CFOP solver itself (SolverKit).

## Tests

```
cd Packages/CubeKit && swift test
```

Correctness is anchored to external truths that a wrong move table cannot
satisfy by accident: `R`⁴ = identity, sexy move⁶ = identity, `(R U)`¹⁰⁵ =
identity (and not for proper divisors), scramble∘inverse = identity, and
facelet round-tripping.
