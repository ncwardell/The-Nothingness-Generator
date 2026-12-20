# 04. Polarity at the Node Level

## Construction

The first triangle has three distinct nodes and no complementary neighbors. Every pair of its nodes is adjacent. A fixed-point-free involution pairing opposites therefore sends all three outside that triangle. It is injective because applying it twice recovers the original. Its images are three more distinct nodes. Six suffice under [T3](../topology.md#commitments).

## Witnessing and balance

| Node | Witnessed by | Matched to |
|---|---|---|
| A | C | −A |
| B | A | −B |
| C | B | −C |
| −A | −B | A |
| −B | −C | B |
| −C | −A | C |

Each pole has an incoming witness within its own cycle. Each matching pair has zero net weight if $w(PX)=-w(X)$. Witness edges and matching edges thus do different work. References close without having to create a fresh witness for every registration. Aggregate compensation alone would leave the matching undetermined.

The [prism](05-the-static-prism.md) records the two relations together.
