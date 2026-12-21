# Shared origins and separate perspectives

Two siblings can name the same parents. Each can also say “my sibling” and mean a different person. The second observation depends on where the speaker stands. Can the model distinguish standpoints without assigning personal names?

Here is one precise interpretation of that analogy. Take two consecutive acts, A → B → C. Write [A] for the pair containing A and its mate PA. Treat [A] and [B] as the two inputs. Compare the course that begins [A] → [B] with the one that begins [B] → [A]. The order is relational and can be read without a clock. This choice tests opposite traversals of one relationship. Real siblings need not reverse a relationship, and a family can have more than two children.

## What separates the paths?

Take a deterministic advance R and fixed-point-free pairing P on any set. Assume only two local tests at every site.

1. Each two-act record visits three distinct **pair addresses**. This is the shared-participant test after hiding poles.
2. Some member of the destination pair can answer the starting pair in one act. This is [pair-level reciprocity](loshi.md).

These tests already imply the global exclusion used in the [earlier Syn model](syn.md). In that sense we can remove an assumption without weakening the model.

The first test rules out an immediate return from B to [A]. So PB must supply the reply. If PB advanced to A, the record PB → A → B would repeat a pair. The only answer is PB → PA. This gives RPR = P, which also makes R invertible.

Now suppose a directed path led from X to PX. Its first step goes to RX. Its last step must come from P(RX), the unique predecessor of PX. Remove both steps and the shorter path still connects a site to its mate. Repeating would leave either a fixed point of P or a single step inside one pair. Both are excluded. This argument uses the length of a hypothetical path and works on an infinite set.

The ordered addresses [A] → [B] identify a unique starting site. Otherwise both poles of [A] would advance to [B], and the reply would force a two-step return. Reversing the addresses therefore determines the other course uniquely.

| Reading | First site | Second site | Third site |
|---|---|---|---|
| Forward | A | B | C = RB |
| Reverse | PB | PA | D = R(PA) |

**No individual site occurs on both directed paths**, even at different step counts. A common site would let us cancel the same number of steps on both sides by invertibility. The leftover path, extended by one step, would take a site to its mate.

The paths are connected through P. Separation here means advancing by R alone cannot take one perspective onto the other's path. It implies nothing about communication, consciousness or psychological isolation.

## What do the two paths share?

On the open line the pair addresses read 0 → 1 → 2 and 1 → 0 → −1. The two inputs are the same. The third addresses differ. Distinct perspectives are possible before Syn.

Now ask whether the **unordered** two inputs suffice to determine the third **pair**. By the [meeting equation](syn.md) with lengths two and one,

$$
[C]=[D] \quad\Longleftrightarrow\quad R^3 A=A.
$$

If the two outputs share a pair, they must occupy opposite poles because the paths are disjoint. Under the two local tests, order independence of the output pair for every input is equivalent to the [endpoint proposal](../10-experiments/language/construction/16-syn-and-closure.md). It is an alternative statement of the remaining commitment. The open line rules out deriving it from separation alone.

In the prism, retaining the order selects one pole. Forgetting the order still determines the pair. This gives a possible reading of [Lo](../10-experiments/language/construction/05-lo.md) as the particular perspective taken within a shared structure. It leaves open why exchanging the inputs should preserve that structure.

## A control with four sites

Let R advance around a square and P exchange opposite corners. Each two-step window contains three distinct sites and every pair can answer. Yet the record visits only two distinct pair addresses. The paths starting at 0 and 1 read the same first two addresses in opposite orders and both reach site 2. Distinguishing individuals in a record is too weak to guarantee separation.

[Lean proofs](Proofs/Origins.lean) include the local equivalence (localModel), uniqueness (ordered and reversed), disjointness (separate), the output test (sameOutputIff, oppositeOutputs and dependenceIff) and both controls (openLine and Control.confluent).
