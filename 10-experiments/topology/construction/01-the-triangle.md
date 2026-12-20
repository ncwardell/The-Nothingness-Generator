# 01. The Triangle

## Construction

Apply the [cycle bound](../../dynamics/construction/03-minimum-cycle-requirement.md). On three pairwise non-complement vertices require at least one incoming and one outgoing witness edge per vertex. Three edges are necessary by counting outgoing edges. With exactly three, every vertex has indegree and outdegree one. The resulting permutation has no fixed point, hence it is a three-cycle.

Write $A\to B\to C\to A$, where the arrow points from witness to witnessed. Each node has an internal way to tell the other two apart, as successor and predecessor. No node is globally privileged. Rotating all names preserves the graph.

This relative distinction explains the no-return rule in this model. If predecessor and successor coincide, the two roles cease to distinguish neighbors. Other kinds of observation may admit other minimal structures. See [chirality](02-chirality.md).
