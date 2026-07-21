# Phase 0 — CubeKit ✅

The pure-Swift foundation: model a 3×3×3 cube, apply moves, convert to/from
facelets, validate solvability. No UIKit/SceneKit.

## Delivered

- **`CubeState`** — cubie model: `cp`/`co` (corner permutation/orientation),
  `ep`/`eo` (edge permutation/orientation). Corners indexed
  `URF UFL ULB UBR DFR DLF DBL DRB`, edges `UR UF UL UB DR DF DL DB FR FL BL BR`.
- **`Move`** — Singmaster notation (`U D L R F B` with `'`/`2`), parsing,
  `notation`, `inverse`, sequence helpers (`[Move](sequence:)`).
- **`BasicMove`** — the canonical Kociemba per-face permutation/orientation
  tables; `'` and `2` come from repeating the quarter turn.
- **Facelet model** — 54-sticker representation and lossless `facelets` /
  `init(facelets:)` converters (Kociemba layout, faces `U R F D L B`).
- **Validation** — `validate()` / `isValid`: corner twist, edge flip, permutation
  parity, malformed/non-permutation states.
- **Scrambling** — seedable RNG so tests are deterministic.

## Facelet layout (index reference)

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

Absolute indices: U 0–8, R 9–17, F 18–26, D 27–35, L 36–44, B 45–53. Centers
(4,13,22,31,40,49) are fixed.

## Tests (external-truth anchors)

`R`⁴ = identity; sexy-move⁶ = identity; **`(R U)`¹⁰⁵ = identity** (and not at
proper divisors); Reid's superflip algorithm; scramble∘inverse; facelet
round-trip; validation rejects illegal states.

> Note: a two-entry `edgeFacelet` typo slipped past the round-trip tests and was
> caught by the per-face-uniformity test on the first CI run — see
> [`../decisions.md`](../decisions.md) D8.

## Phase 2a addition (orientation + rotations)

Later extended with a body-frame + `Orientation` model and `Rotation` (`x y z`)
/ unified `Turn` types, so whole-cube rotations are first-class. Face turns
resolve through the grip; rotations change only the grip; `isSolved` is
piece-based and `isHomeOriented` checks the grip. See
[`../architecture.md`](../architecture.md) §2 and [`phase-2-solverkit.md`](phase-2-solverkit.md).
