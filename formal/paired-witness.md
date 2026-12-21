# How much of the prism can one readable pair force?

A pair of opposite signs carries a distinction. Imagine following the witness edge from each sign and then hiding the signs at the destinations. Can the two origins still be distinguished just by **which pair** each edge reached?

If this works for even one pair, the smallest system satisfying the spacing rules below has two triangles, and their directions must be opposite. [The Lean proof](Proofs/Separation.lean) uses no assumption of equal status, connectivity, invertibility of the advance, or a prescribed triangle.

[A derivation from stronger observational commitments](repeatable-reference.md) shows when the three conditions below follow and why simple persistence falls short.

## Assumptions

A nonempty finite set of sites has a mate operation P and one deterministic total advance R. Every site has a different mate and taking the mate twice restores the original. Write [x] for the unordered pair containing x and Px. The three conditions are

1. **One step.** For every x, [Rx] differs from [x].
2. **Two steps.** For every x, [R²x] differs from [x].
3. **One readable pair.** For at least one x, [R(Px)] differs from [Rx].

Condition 2 excludes reaching even the mate of the starting site. It is stronger than simply banning an immediate return. Condition 3 concerns two possible inputs to the same update. It assumes access to pair identity, with no need to resolve the sign at the output. It entails both R(Px) ≠ Rx and R(Px) ≠ P(Rx) at that input. In particular this route includes a local order distinction in its premises.

## Derivation

**Size.** From 1 and 2, the pairs containing x, Rx and R²x are all different. Condition 1 applied at Rx supplies the third inequality. Each pair has two sites. Alternatively 1 and 3 alone already exhibit three distinct pairs at a readable input. Both bounds are sharp.

**Closure at six.** These three pairs exhaust the sites. After any two consecutive advances the third advance must enter the original pair. It cannot enter either of the other pairs by 1 and 2. At this point it might still land on the mate.

**A single readable pair resolves the ambiguity.** Choose x as in 3. The advance from Px can only reach the pair of R²x. It cannot reach R²x itself. If it did, the second advance from Px would reach R³x, in the original pair, violating 2. Thus

$$R(Px)=P(R^2x).$$

Now if R³x were Px, the second advance from R²x would be R(Px), back in the pair of R²x. This too violates 2. Hence R³x = x. The same argument applies to Px. Those two triangles contain all six sites, with opposite directions under the matching. More explicitly, the advance from P(Rx) goes to Px while the advance from Rx goes to R²x. This makes the pair at Rx readable too. Repeating once reaches the last pair.

[Separation.propagate and Separation.prism](Proofs/Separation.lean) therefore give, at every site,

$$[R(Px)]\ne [Rx],\qquad R^3x=x,\qquad P(R(Px))=R^2x.$$

The result concerns the smallest eligible model. Nothing here causes a larger system to minimize its size.

## Remove one condition

| Removed | Lean example | What breaks |
|---|---|---|
| One-step spacing | dropSingle | Four sites suffice. Some first steps stay within a pair. |
| Two-step spacing | dropDouble | Six sites with a readable pair can include a two-step return. |
| One readable pair | dropOpening | Two triangles may turn in the same direction. Exchanging poles commutes with advancing. |
| Minimum size | larger | Two oppositely turning squares meet all three conditions. Three advances do not close the cycle. |

The first three examples show that no one of these clauses can simply be deleted while retaining the same minimum and classification. This does not rule out weaker formulations.

## What the count can and cannot see

Treat R and P as the two moves and separately impose the no-immediate-return rule. Under 1 and 2 alone, PP is the only returning two-step word. The [local counting theorem](minimum.md#count-histories) gives Fibonacci counts at every length. This conclusion requires neither condition 3 nor minimum size.

[Independent search](../checks/homogeneous.py) fixes a matching and enumerates all 46,656 total advance maps on six labeled sites, including maps that merge sites. Of those, 136 pass both spacing tests. All 136 give the Fibonacci counts. Only eight pass the single readable-pair test, and all eight are the same prism up to relabeling. These are counts of maps under a fixed matching, not probabilities.

The distinguishing test is to advance each member of one pair and compare the resulting pair identities. For a six-site system already known to satisfy the spacing rules, a positive result predicts the outcome at the other two pairs. This is a mathematical implication for a specified model. A physical prediction would require an independent mapping to measured operations and records.

This route takes two-step spacing as input. The [delayed witness result](../10-experiments/dynamics/construction/04-the-internal-witness.md) starts on the finished prism. Using that result to justify the spacing assumption here would be circular.
