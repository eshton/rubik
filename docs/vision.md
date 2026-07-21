# Vision

> Working name **CubeCoach** (placeholder). Root [`DESIGN.md`](../DESIGN.md) holds
> the original brainstorm; this is the distilled version.

## The idea

Most cube apps are *solvers* — scan, get 20 cryptic moves, done. They don't make
you better. **CubeCoach is a coach.** It meets you at your cube, sees what you're
holding, and walks you through the F2L thought process — pairing a corner with
its edge and inserting it — until the pattern recognition becomes *yours*.

The scanner and the 3D cube exist to serve that teaching loop, not the other way
around.

The emotional target: the moment F2L "clicks" and you stop memorizing 41
algorithms and start *seeing* the pairs.

## Three pillars

1. **3D visualization** — an interactive, animated cube you can rotate and watch
   execute moves. *(Built — CubeRender.)*
2. **Camera scan** — point the camera at your real cube, capture its state, load
   it. *(Planned — ScanKit.)*
3. **Guided solve** — show the moves to solve, framed around learning F2L.
   *(Engine built — SolverKit; teaching presentation planned — TutorKit.)*

## The F2L domain (why this is worth an app)

CFOP has four stages:

1. **Cross** — solve the four bottom edges around one center.
2. **F2L** (First Two Layers) — insert four corner+edge *pairs* to finish the
   bottom two layers simultaneously. **This is the heart of the app.**
3. **OLL** (Orient Last Layer) — make the top face one color.
4. **PLL** (Permute Last Layer) — position the last-layer pieces.

F2L is hard to learn because it's *pair-based* and there are 41 canonical cases —
but good solvers do it **intuitively** from a handful of principles, not by
memorizing all 41. The classic beginner failure is not recognizing which case
you're in and which pair to work next. **Case recognition is the skill to teach.**

So the teaching engine must: identify the current F2L case, name it, explain
*why* the algorithm works (pair on top → hide → insert), and let you drill it.

## Locked-in product decisions

- **Tutor-first** — learning is the goal; solving serves it.
- **Human CFOP** solve output (grouped by stage), not a 20-move machine solution.
- **White cross** and **2-look OLL/PLL** as the teaching defaults (simplest first).
- **Color-detection** scanning for the MVP (calibrated, with a manual-correction
  step), with a CoreML upgrade path later.

See [`decisions.md`](decisions.md) for the full rationale and the trade-offs that
came up during the build.
