# What can a witness recover?

Take the [six-site prism](../../../formal/README.md). Write R for turning around a triangle and P for crossing to the other pole. Words below run in execution order. At each step the system stores **two** positions, witness w and target x. The readout can compare x with positions reached from w by specified moves. The roles must occupy different polar pairs. This uses D3 separation and a multi-step comparison. It does not require a direct witness edge from w to x.

## How much history can a pair carry?

From any w, the endpoints of RR, RP and PR are mutually distinct and outside the starting polar pair. PP returns to w. Consequently a witness holding the position two steps back can read both moves from the current pair, without an absolute label. A stationary witness cannot stay separate for every walk. For any initially separate witness at least one of RP and PR reaches its pair.

**Two is the unique universally safe fixed delay** if every walk without PP must be supported. Delays 0, 1, 3, 4 and 5 fail on the empty word, P, RRR, RRRP and RRPRR respectively. Prefixing RRR gives all larger failures. This statement assumes the walk restriction.

For the converse experiment, start with w = R(x), equivalent to padding the past with RR. Let w repeat the older decoded move while x proposes either move. Keep the step if separation survives. [Witness.generate](../../../formal/Proofs/Witness.lean) proves that exactly the finite words without PP survive. The witness position supplies memory and the initial relation supplies a boundary condition.

## Remove the first moment

The three decoded cases leave one separate input unspecified, x = R(w). If the witness turns there, an all-turn target can remain one step ahead forever. Separation alone therefore fails to fix the delay.

Require the decision whether to cross to be unchanged when only the witness pole is exchanged. For x = R(w), starting from P(w) would give the two-step history PR. Its older move is P. Hence the missing decision must be P. In full, cross if x equals R(w) or R(P(w)), otherwise turn. [Timeline.forcedController](../../../formal/Proofs/Timeline.lean) proves uniqueness on separate inputs given correct echo on RR, RP, PR and this extra symmetry. The echo specification already refers to two-step histories. This is a conditional design result.

On all integer indices, let x take either move while w follows that rule. Lean proves an equivalence for such target walks.

- Separation at every index and the stated witness rule hold.
- The target never crosses twice in succession and w(t+2) = x(t) everywhere.

In particular a complete trajectory of either role determines the other. The joint equations also admit reversal of the index combined with exchanging roles and flipping poles. There is no first index, though order and a unit step remain assumptions.

## What the equations leave open

Two solutions agree on both roles through time zero and disagree at time one. Even knowing both positions every six steps can leave an arbitrary binary sequence unresolved. Independently concatenate RRRRRR or PRRPRR on each block. Every boundary has target A and witness B. One step later, asking whether the two positions lie on different triangles reads the chosen bit. [Articulation](../../../formal/Proofs/Articulation.lean) proves this for every integer-indexed sequence.

Thus a record can distinguish alternatives after they diverge. The equations supply neither a selection mechanism nor probabilities. They imply no physical backward signal and settle no question about which histories exist in nature.
