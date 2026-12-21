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

## Does reversing the inputs recover the original pair?

**The two local tests force a unique pairing of the outputs. They leave open whether it is the original pairing.** This distinction matters for the [internality of relations](../03-the-grammar/04-internality-of-relations.md). Both pairings can be built inside the system from the same operations.

Let P be the original mate operation and R the advance. Call the induced pairing Q. Given a starting site A, the forward output is C = R²A. The reverse path starts at P(RA), goes to PA and ends at D = R(PA). We require Q(C) = D. Using RPR = P twice gives

$$
R^3 P (R^2 A) = R(PA), \qquad \boxed{Q = R^3 P}.
$$

Every site occurs as C because R is invertible. This proves uniqueness for the specified reversal operation. Q respects every renaming preserving R and P. It pairs distinct sites, applying it twice restores the input, and switching from P to Q preserves both local tests. None of this uses the endpoint law. The Lean type named `Syn.Model` means the earlier observation assumptions, equivalent here to those two tests given pairing.

For **the same original pair**, we need D = P(C), since the two paths cannot reach the same site. So over the whole system we need Q = P. Cancelling P gives exactly R³ = I. Calling both outputs a pair under Q would silently change the meaning of the original question.

### A finite counterexample with a working witness

Take two opposite four-cycles. The positive sites advance by one and the negative sites retreat by one, with indices modulo four. P changes the sign at the same index. The signs and indices are just names.

| Order | First site | Second site | Output | Original pair index of output |
|---|---|---|---|---|
| 0 then 1 | (0, +) | (1, +) | (2, +) | 2 |
| 1 then 0 | (1, −) | (0, −) | (3, −) | 3 |

The original mate of (2, +) is (2, −). Its partner under reversal is (3, −). The system is connected by advances and mate exchanges, every site returns, and the two signs balance under either matching. Yet no original pair survives reversal.

Even the [orbit witness](../10-experiments/topology/construction/08-the-bootstrap.md#what-can-the-third-node-actually-read) succeeds for both matchings. Every observer reaches exactly one member of each pair. In general, whenever this survey works for P, it works for Q. Advancing the mate three places leaves it on the same orbit. In fact the two structures then agree up to relabeling. Fix every site reachable from a reference and advance the other sites by three. This bijection preserves R and carries P to Q. An observer comparing both matchings on the **same named sites** can still tell them apart.

The [independent enumeration](../checks/homogeneous.py) groups outputs by reversed input addresses before comparing with the formula. It fixes P by naming and tests every permutation R, which suffices because the local tests imply invertibility. These are labeled counts.

| Sites | Pass both local tests | Also preserve P |
|---:|---:|---:|
| 2 | 0 | 0 |
| 4 | 0 | 0 |
| 6 | 8 | 8 |
| 8 | 48 | 0 |

Thus eight sites suffice for the smallest nonempty finite counterexample.

### What would close the gap?

Requiring R alone to admit only one compatible pairing rules out even the prism. Every shifted pairing RⁿP passes the same two tests, and RP differs from P everywhere. The uniqueness proved above refers specifically to reversing the inputs.

There is a smaller proof obligation. **One** reversed encounter with the same original output address forces a three-step return at its starting site. The return propagates along R by advancing both sides and along P by R³PR³ = P. Thus a single such encounter forces agreement throughout its connected component. Separate components need their own justification.

This gives a stopping point for the derivation. A reason to preserve one specific pair must come from an independent commitment. Pairing, local recognition, reciprocity, the orbit witness and agreement up to renaming all survive the square. Requiring one exact match in a connected system is already equivalent to the desired conclusion under these assumptions.

[Lean proofs](Proofs/OutputPair.lean) include outputs, unique, shifted, fixedIff, sameSurvey, sameShape, squareCounterexample and connected.

[One separation, many contacts](seam.md) distinguishes preserving the whole cut from preserving each individual mate.
