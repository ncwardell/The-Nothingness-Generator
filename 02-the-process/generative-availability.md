# Generative availability

A runner can use only distinctions it can articulate from within. To test a proposed move, write down its inputs, the operations admitted on those inputs, and what counts as the same result. A stage is a dependency in an articulation. It carries no assumption of elapsed physical time.

## What is available?

Let $G$ contain the declared primitives and $R$ the admitted rules. Starting at $G_0=G$, form $G_{n+1}$ by retaining $G_n$ and adjoining the outputs of every well-typed application of a rule in $R$ to inputs in $G_n$. Finite constructions lie in the union of these stages. If two roles co-arise, a rule may return them together. Record any restriction on copying, ordering or depth.

Separate three questions.

1. **Can it be expressed?** A coefficient token and an expression evaluating to the same number can have different admissibility. Addition makes $1+1$ available as an expression. A rule requiring one use of each input excludes doubling a single input.
2. **Is it required?** Exhibit a construction and show that every admissible solution agrees on the claimed property, up to the declared equivalence. A single counterexample in the same class defeats necessity. An example outside that class tests the importance of the restriction.
3. **What does it preserve?** Name the quantity, the transformation and the resolution. For instance negation exchanges the two signs, preserves their magnitude, and fixes the unordered pair.

## Co-arising and deferral

A simultaneous equation can ground several roles together. Give a solution and identify any remaining degrees of freedom. The relation $u+v=0$ fixes $v$ given $u$ and leaves the scale free. Two references each promising a justification in the other supply no such relation.

## Bootstrap check

List what the lens imported. State the operation that reconstructs the seed and which aspects survive it. For a formal fixed point, define the domain, map $B$ and equivalence, then verify $B(d)\sim d$. Reproducing a supplied label tests faithful encoding. An independent derivation must recover the claimed result with that label withheld.

See the [first cut](../03-the-grammar/02-polarity.md), [recurrence](../10-experiments/mathematics/arithmetic/construction/08-fibonacci.md) and [walk count](../10-experiments/topology/construction/09-walks.md) for three different uses.
