# One separation, many contacts

Picture a zipper opening. The two edges belong to one cut. A pair of teeth marks one place along it. The slider marks where more of that cut becomes visible. Which parts of this picture follow from the mathematics?

The [first cut](../03-the-grammar/02-polarity.md) distinguishes a region from its remainder. The [input reversal test](origins.md) compared individual mates. Here we ask whether the whole connected structure realizes one persistent separation, even if the contacts move.

## The two sides

Use a deterministic advance R and a pairing P of distinct sites. Assume [local recognition and reciprocity](origins.md#what-separates-the-paths). Each two-act record visits three different pairs, and the destination pair can answer the starting pair. These imply that R is invertible, RPR = P, and no forward path reaches its own mate.

Choose any site x. Its side contains every site reachable from x by advances and every site from which x can be reached by advances. This definition includes both directions along a chain and has no first moment. The opposite side is the chain through Px.

**Every site in the component belongs to exactly one of these two sides.** Advancing stays on a side, and crossing exchanges them. Any binary description with these two properties is determined by its value at x. The names of the two sides can be exchanged. No preferred origin or positive side is required.

This is a result about a model already equipped with pairing and advance. It does not construct those operations from an undifferentiated void.

## What remains identical?

Reversing the inputs induces the matching Q = R³P. It pairs x with a point three advances along the same side as Px. Thus P and Q give exactly the same two sides on the same sites, including on open chains.

There is a stronger result. Each crossing can be expressed using the other crossing and advances. In function composition order,

$$
Q = R^3 P, \qquad P = Q R^3.
$$

Consequently the two descriptions generate **exactly the same set of transformations** on the sites by finite sequences of moves. No relabeling is needed. A single crossing in one description can require four moves in the other. This statement forgets move counts and intermediate positions. It concerns unrestricted compositions, with no rule about which histories are admissible.

On the [paired square](origins.md#a-finite-counterexample-with-a-working-witness), every contact changes while the two sides and the generated transformations stay fixed. On the [open line](syn.md), the separation persists without any return. Neither invariant selects a triangle.

## One contact constrains the whole

The reply equation gives the alignment rule

$$
P(Rx)=R^{-1}(Px), \qquad R^n P R^n x = Px.
$$

Follow one side by one step and its mate moves one step in the opposite direction. Given the full advance map, aligning one contact fixes all contacts on that component. The same argument can begin at either end of any finite segment. This is the sense in which a later contact can constrain an earlier one.

A proposed matching that agrees at x and changes at Rx must violate the reply equation at x. A checked example swaps just two contacts on a paired square. It remains a matching but loses reciprocity. Thus a moving boundary between different alignments cannot be described by a single everywhere reciprocal matching with R held fixed.

## What would count as an impulse?

The alignment equation constrains a whole pattern at once. It contains no evolving boundary. A moving witness could reveal successive contacts of a fixed pattern. A process that creates new contacts or changes the matching needs a rule for what changes at the boundary. The earlier [timeline theorem](../10-experiments/dynamics/construction/04-the-internal-witness.md) already assumes a prism and allows distinct futures with the same past. It does not derive a moving boundary, a speed or a physical signal.

[Lean proofs](Proofs/Seam.lean) include twoSides, whole, uniqueCut, sameCut, sameOperations, alignment, boundary, propagate and Control.broken.
