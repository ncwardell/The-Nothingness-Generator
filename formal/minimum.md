# Which assumptions do the work?

Three questions often get bundled together. Can a system keep a distinction readable? How many positions does it need? How many histories does it allow? Here are separate tests. All counts of positions refer to sites, even when more than one role is stored.

## Keep a distinction readable

Use the same update on a reference w and two alternatives x and y. At **every** nonnegative step, including zero, a fixed comparison with the current reference must give different readings for the two evolved alternatives. This is the operational definition in [Persistence](Proofs/Persistence.lean). It tests retention, not a demand for endlessly new information. The comparison is supplied as part of the system. Its physical implementation and cost are open.

| Requirement | Sharp lower bound | Example attaining it |
|---|---:|---|
| The reference can be one alternative | 2 | Flip both signs. Compare for equality with the evolving reference. One sign stays equal to it and the other stays different. The charges sum to zero. |
| Every site has a distinct reciprocal mate, and the reference lies outside the tested pair | 4 | On a four-cycle, the mate is two steps ahead. Compare whether the target is one step ahead of the reference. Advance all roles together. |

The second bound counts w, its mate, x and its mate. The cycle also gives each site an incoming witness edge and prohibits immediate reciprocal witness edges. Opposite weights cancel. Rotating the comparison preserves its answer. No absolute pole is picked out. A nonzero balance contribution by itself supplies neither the pairing nor the comparison.

## When a pair stays readable after hiding the signs

[Persistence counterexamples](self-reference.md) separate lasting internal comparisons from what survives when the pole is hidden.

There is a [second route to the prism](paired-witness.md) that needs no equal-status assumption. Require one and two advances to stay outside the starting pair everywhere. If advancing the two poles of even one pair reaches two different pairs, the smallest such model forces opposite turns. Dropping that last requirement leaves Fibonacci counting intact under the no-return rule.

## Detect order

For a different question, take a finite set with two total moves. Require equal status of positions under maps preserving both operations. Ask that at some origin doing the two moves in opposite orders yields different positions. [Core.sixWithoutFork](Proofs/Commitments.lean) forces at least six sites. The fork assumption can be deleted from that bound.

If a move can be repeated without returning, the [original proof](README.md#how-it-works) applies. Otherwise both moves undo themselves. Call them A and B. The composite AB and B still detect order. If AB also undid itself, A and B would commute. Apply the original bound to AB and B on the same set of sites. This use of a composite only counts sites.

At six there are two possibilities up to renaming sites and moves.

- **A fork exists.** Two oppositely directed triangles are matched by reversible rungs. Three length-two histories survive at each position.
- **No fork exists.** Both original moves undo themselves. They give two alternating edge labels around a hexagon. The composite and one original move recover the prism coordinates, but the original walks have only two histories at every positive length under the no-return rule.

Removing equal status allows a three-site counterexample. Removing order detection allows the four-cycle above. These are concrete Lean examples. The four-cycle even gives the same history counts as the prism.

## Count histories

Take any set, with exactly two labeled deterministic total moves. Reject a step if it returns to the position just left on the preceding step. Count different words separately, even if their endpoints coincide. [LocalCount.exactly](Proofs/LocalCount.lean) proves the following statements equivalent.

1. Exactly three of the four two-step histories survive **from every site**.
2. At each site exactly one outgoing move has an edge back.
3. From every site the number of length n histories is F(n+2), for every n ≥ 0.

To see why, one rejected two-step word picks out a unique reversible outgoing edge. The other has no way back. Conversely, if only one outgoing move has a return at every site, the two moves cannot have the same destination. So there is exactly one way back. Arriving on a reversible edge leaves only the non-reversing choice, while arriving on the other leaves both choices. This gives the Fibonacci recurrence from initial counts one and two. No finiteness, symmetry, polarity or numeric weights enter.

A single origin can mislead. On two sites, let one move do nothing and the other always go to site 1. Starting at 0 gives counts **1, 2, 3, 2**. Starting at 1 already fails the two-step test. Conversely, a directed three-cycle with the identity as its other move passes everywhere.

## What remains to explain

The [moving witness](../10-experiments/dynamics/construction/04-the-internal-witness.md) can reconstruct recent moves under stronger conditions. A readable difference alone does not imply a record of order. A history count does not identify the underlying geometry. Any physical application must independently identify the two moves, the observable and how immediate reversals are treated before comparing counts to observations.
