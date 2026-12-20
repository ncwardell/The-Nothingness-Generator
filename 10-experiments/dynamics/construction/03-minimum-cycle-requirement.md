# 03. Minimum Cycle Requirement

## Two lower bounds

**For a specified pair.** Under [D3](../dynamics.md#commitments), a witness for $A,-A$ is distinct from both. Hence at least three positions are needed. This counts roles realized by separate nodes. It gives no cycle yet.

**For a closed witnessing chain.** Take finitely many nodes, each with an outgoing witness edge. Forbid self-witnessing, complement edges and immediate reciprocal edges. Following outgoing edges eventually revisits a node. The first repetition closes a cycle. Lengths one and two are excluded, so the minimum length is three. A directed triangle of three pairwise non-complement nodes attains it.

## Why the two counts differ

A triangle containing $A$ and $-A$ would have to join them by an edge. That would violate the witness policy. The minimum witness cycle instead uses $A,B,C$, whose compensators can lie elsewhere in the totality. [Topology](../../topology/topology.md) supplies matching partners for all three.

## Control

If mutual witnessing between non-complements is allowed, $A\leftrightarrow B$ and $-A\leftrightarrow -B$ satisfy incoming and outgoing witnessing while all contributions balance. That countermodel isolates the no-return rule. The triangle is minimal for the stated policy. Its dynamical stability still depends on an update and an observable.
