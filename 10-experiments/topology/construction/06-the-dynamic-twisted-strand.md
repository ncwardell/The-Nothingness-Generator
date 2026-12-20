# 06. The Dynamic Twisted Strand

## What does iteration trace?

Use the two moves of the [prism](05-the-static-prism.md). Synchronous application of $R$ to the two cogs gives three paired states before returning.

| Step | Occupied positions | Matched rung? |
|---|---|---|
| 0 | A, −A | yes |
| 1 | B, −C | no |
| 2 | C, −B | no |
| 3 | A, −A | yes |

The simultaneous positions $(-C,B)$ and $(-B,C)$ cannot be traversed as edges of the static prism. The paired state has period three.

## A six-step traversal

One admissible schedule repeats “advance, advance, cross” twice.

$$A\to B\to C\to -C\to -B\to -A\to A.$$

All six vertices occur once before return. Each step uses an existing edge. The schedule needs a phase specifying when to cross. The six transition permutations in Topic 05 have orders one, two or three. Repeating one fixed group element cannot generate this six-cycle.

## The twisted strand as a construction

To realize a geometric strand choose a radius $r>0$, rise per step $h$ and an initial angular origin. For each cog separately lift its successive positions to $(r\cos(2\pi s n/3),r\sin(2\pi s n/3),hn)$ for integer $n$. Continuous interpolation in the parameter gives oppositely wound helices when $h\ne0$. They meet at repeated phases in this particular embedding. A pair of disjoint physical strands would require more geometry. Setting $h=0$ removes the axial progression while leaving the cyclic indexing intact.

The prism describes configuration. An update specifies a history and an embedding supplies spatial form. [Bisection](07-the-bisection.md) addresses the separate question of numerical interpretation.
