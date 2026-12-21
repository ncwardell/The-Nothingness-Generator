# 08. The Bootstrap

## Bootstrap check

Withhold the numerical assignments in [Topic 07](07-the-bisection.md).

- The matched pairs still provide a zero sum under every antisymmetric weighting. This checks Conservation given the matching rule.
- Each triangle still distinguishes successor from predecessor relative to an internal node. Its nodes remain equivalent under common rotation. The graph alone does not identify an absolute first node.
- The witness and matching relations stay inside the six positions. The returns $R^3=P^2=I$ and the relative orientation relation are exact.
- The individual root labels disappear. The bisection transfers an interpretation from algebra.

## What can the third node actually read?

Let the internal witness be $w=B$ and the pair be $A,-A$. Suppose the witness can follow directed witness edges and recognize a return. Define the readout $H(w,x)$ to be 1 when $x$ lies in the orbit $\{w,Rw,R^2w\}$ and 0 otherwise. Starting at $B$ the orbit visits $B,C,A$. Thus $H(B,A)=1$ and $H(B,-A)=0$. This uses only the graph's two kinds of relation. It needs no absolute designation of a positive side.

For every $w,x$, exactly one of $x,Px$ belongs to the witness's cycle. Consequently

$$H(w,Px)=1-H(w,x),\qquad H(Pw,Px)=H(w,x).$$

Advancing both roles also preserves $H$ because each stays in its cycle. By induction any common sequence of advances and crossings preserves this distinction. The witness stays separate from the pair when all three undergo the same move, since the moves are permutations. If the witness must remain a non-complement through arbitrary changes, check that constraint separately. In this example a common advance can bring $w$ to the position opposite one member when the two original poles cease to be matched.

There is a simpler evolution that keeps the pair matched throughout. Track $x_t=R^t A$, its mate $P x_t$ and $w_t=R^t B$. Then the witness is always distinct from both and its two readings stay 1 and 0. On the opposite cycle the mate advances by $R^{-1}$ because $PR=R^{-1}P$. This is a concrete persistence law for **relative identity**.

As a control, allow the witness to read only the degree of the target. Every node has the same degree. Even a third node then fails to distinguish the poles. The choice of comparison does essential work. See [observational persistence](../../dynamics/construction/01-collapse-pressure.md).

[Repeatable reference](../../../formal/repeatable-reference.md) tests this orbit comparison before assuming triangles. It separates keeping up with moving targets from recovering the original reference, and asks what a whole pair can observe without naming a pole.

A separate question survives. Can the pattern of allowed **histories** recover the same polynomial without those labels? [Topic 09](09-walks.md) gives a conditional construction.
