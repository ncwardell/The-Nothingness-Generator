# Topology

The experiment separates the relations that balance an element from the relations that witness it. What can a runner recover from that distinction alone?

## Commitments

The construction below starts with a witness policy. An [alternative proof in Lean](../../formal/README.md) derives the minimum prism from equal status, detectable order and a fork in a finite two-operation system. A [second proof](../../formal/paired-witness.md) replaces equal status with a matching, two spacing rules and one readable pair. The table describes the original construction.

| Rule | Admitted structure | Consequence |
|---|---|---|
| T1 | Directed witness edges under the [D3 policy](../dynamics/construction/03-minimum-cycle-requirement.md) | A shortest witness cycle has length three |
| T2 | The combined graph is connected, counting both kinds of edge | No disconnected components in the model |
| T3 | Each member of a minimal triangle has a distinct matched opposite. Matching reverses the witness order. Use just these relations. | Six nodes and a triangular prism |
| T4 | Count histories from a fixed start, with one directed advance or one polar crossing available and no immediate retracing | A two-state counting rule |
| T5 | Optionally attach the algebraic roots and unit to one triangle | An explicit representation of the four-structure |

## Construction

1. [The triangle](construction/01-the-triangle.md) and [chirality](construction/02-chirality.md) distinguish direction from relative orientation.
2. [The double triangle](construction/03-the-double-triangle.md), [node polarity](construction/04-polarity-at-node-level.md) and [static prism](construction/05-the-static-prism.md) specify the two kinds of edge.
3. [The dynamic twisted strand](construction/06-the-dynamic-twisted-strand.md) tests candidate trajectories.
4. [Bisection](construction/07-the-bisection.md) and [bootstrap](construction/08-the-bootstrap.md) track the imported labels.
5. [Counting walks](construction/09-walks.md) recovers the recurrence directly from transition choices. It can be read immediately after Topic 05 with the labels hidden.

## Status

The graph and walk count are conditional mathematical results. Spatial embedding, pitch, time scale, a torus and physical persistence remain open. The [verification script](../../checks/verify.py) checks the finite examples and controls.
