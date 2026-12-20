# Polarity

> A nonzero contribution requires compensation somewhere in the totality.

## Derivation

[Conservation](../01-postulates/conservation.md) requires overall balance. [Existence](../01-postulates/existence.md) rules out vacuity. The meaning of compensation depends on the lens. Here is an exact additive realization, using mathematics as the language of the check.

Let $T$ be a finite set of positions with weights in an abelian group. Write $w(A)$ for the sum over a region $A$. If $w(T)=0$, then

$$w(T\setminus A)=-w(A).$$

Split the sum over the disjoint regions and add the inverse of $w(A)$. The result also holds for any finitely additive weight on the relevant regions. An infinite series needs a summation convention compatible with that split.

## Reading note

**What has the first cut actually articulated?** Given a nonempty proper region $A$, knowing only membership in $A$ separates precisely two classes. Every partition respecting that answer refines the partition into $A$ and its remainder. This proves a unique coarsest binary representation relative to the cut. It leaves the choice of cut open.

This is [generative availability](../02-the-process/generative-availability.md). At this resolution the remainder is one role. A later distinction can resolve it into many. For example, $(1,1,-2)$ balances. Isolating the first $1$ leaves an aggregate $-1$, though no individual entry has that weight. Even an even number of entries need not pair individually, as $(1,1,1,-3)$ shows.

## Weak and strong polarity

- **Weak polarity** gives aggregate compensation.
- **Value polarity** makes the inverse value available in an additive lens.
- **Node pairing** supplies an involution $P$ on positions with $w(Px)=-w(x)$. Requiring $Px\ne x$ and a distinct partner for every node adds structure. [Topology](../10-experiments/topology/topology.md) uses this stronger form.

Conjugation, additive inversion and negative reciprocation play different roles. For example, the two nonreal cube roots of unity are conjugates with sum $-1$. Their combination with $1$ balances. The conjugates alone do not cancel additively.

## What follows

An internal distinction has a balance account and a [witnessing account](03-self-reference.md). The second must explain how the two roles are discerned. A zero aggregate alone cannot supply that information.
