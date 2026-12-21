# What does it mean to look back?

[Genesis II](../10-experiments/language/construction/13-the-genesis-text.md) describes a distinction looking back. [Eklahk](../10-experiments/language/construction/04-eklahk.md) treats the two poles as a unit. [Lo](../10-experiments/language/construction/05-lo.md) names a particular identity. Can the relation between two pairs supply enough context to identify a pole?

A [weaker route to the prism](renewal.md) removes the global survey assumption. [Lo in context](../10-experiments/language/construction/14-lo-in-context.md) applies the result to verse III.

## Two different readings

The existing [word graph](Proofs/Seeing.lean) records V seeing V, V seeing D, and D seeing V. Its two roles stand for Vahk and distinction. They are not automatically two poles or two pairs of sites. Two triangles turning in the same direction reproduce the word counts at **every length**, including 1, 2, 3, 5, 8. Exchanging all poles is still a symmetry of those triangles. The grammar and the Fibonacci counts cannot by themselves establish an unordered reference.

The following **proposed** interpretation applies the reciprocal clause to whole pairs. Write [x] for the pair containing x and its mate Px. Each pole has one outgoing act R. If [x] addresses [y] because Rx = y, require that **some member of [y] can address some member of [x]**. Either member may answer and either may receive. This is a one-step response at the level of pairs, with no requirement that an individual edge reverse. It adds a meaning to the verse. The text alone does not determine the scale or response time.

## The answering pole

Take an act x → y with a reply, in a system where x cannot reach Px by repeated advances. Suppose the next advance from y does not take us straight back to x. Now Ry can be neither x nor Px. Yet the pair [y] can answer [x]. Only Py can supply that answer.

So [x] can tell y from Py by asking **whose next act reaches this pair?** This asks nothing about which member of [x] is positive. It gives an explicit comparison preserved by every renaming that respects R and P. That is the [unordered-reference test](repeatable-reference.md).

The [Lean proof](Proofs/Loshi.lean) calls this localTest. A single exchange suffices here. It does not assume that every observer surveys every pair.

## What follows with repeatable access?

Keep the earlier [repeatable survey](repeatable-reference.md). Require reciprocity for every act. Then the unordered-reference test is equivalent to the existence of at least one x with R²x ≠ x. The forward implication uses the earlier spacing theorem. The reverse uses the local argument above. Thus the question becomes whether all activity is exhausted by immediate echoes.

Given such an x, every act now has its reply fixed. If Rx = y then R(Py) = Px. Returning from Py to x instead would let Py reach y, its own mate. Consequently

$$RPR=P,\qquad (PR)^2=(RP)^2=I,\qquad PRP=R^{-1}.$$

This conclusion holds without a minimum-size assumption. Exchanging poles reverses advancement. The triangle length still needs its own argument.

## Controls

| System | Repeatable survey | Each pair can answer | Some R²x differs from x | Unordered reference |
|---|---|---|---|---|
| Two matched two-cycles | Yes | Yes | No | No |
| Two parallel triangles | Yes | No | Yes | No |
| Four-cycle with opposite sites paired | No | Yes | Yes | No |
| Oppositely directed matched triangles | Yes | Yes | Yes | Yes |

See echoControl, grammarControl, squareControl and examplePrism in [Loshi.lean](Proofs/Loshi.lean). The four-cycle reaches its own mate after two steps. It shows why simple co-moving memory is insufficient.
