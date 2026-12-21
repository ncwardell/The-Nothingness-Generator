# What Lean verifies

Run from the repository root with Lean 4.19.0 and Python 3.10 or newer.

```sh
bash formal/check.sh
python3 checks/verify.py
python3 checks/homogeneous.py
```

The Lake project uses Lean's standard library. [The workflow](../.github/workflows/lean.yml) runs on pushes, pull requests and manual dispatch. It checks the formal statements below. Changes to prose, the proposed meanings of words and numerical agreement with nature still require review.

[Minimum commitments and counterexamples](minimum.md) separates persistent readout, the size bound and the exact condition for Fibonacci counts.

## A route to the prism

Can an observer tell, just from the final position, in which order two operations occurred? Consider the smallest system with these properties.

1. There are finitely many positions and two deterministic, total moves.
2. Positions have equal status. For every x and y there is a map taking x to y that commutes with both moves. Ordinary transitivity by label-preserving symmetries suffices. Mere equality of degrees is weaker.
3. Order is detectable. At some position, doing the moves in opposite orders gives different results.
4. There is a fork. After some first move, either move can follow without immediately returning to the starting position.

The last condition is local. A demand for unbounded branching of histories without immediate returns would imply it, since without a fork every first move has at most one continuation at every step.

**Theorem.** Conditions 1–3 alone force at least six positions. At six, the fork in condition 4 selects the moves up to renaming. The positions form two matched triangles with opposite rotation. No separate assumption of connectivity, inverse moves, triangle size or handedness enters the lower bound or classification.

### How it works

A transformation commuting with both moves transports any equality of move sequences at one position to every position. Each move is onto because its image can be transported anywhere. Finiteness then makes it one-to-one. The fork lets us name a move R whose square differs from the identity. Call the other P.

Take any x. The three positions x, Rx, R²x are distinct. So are Px, RPx, R²Px. If these triples overlapped, a map taking x to Rx would act like R at their shared point. Cancelling the matching powers of R would give PRx = RPx, contradicting order detection. This gives six distinct positions.

When those positions exhaust the system, R must close each triple. Crossing after an advance cannot land on the first triple, on Px, or on RPx. Only R²Px remains. Applying the same restrictions to a second crossing gives P²x = x. Consequently R³ = P² = I and PRP = R⁻¹. These equations and the six distinct names specify both moves everywhere. A concrete example witnesses attainability.

**Counting choice.** Count each allowed history separately and reject immediate returns. Only PP returns in two steps, hence the count of length n from any fixed start is F(n+2). Include all immediate returns and the binary choice instead gives 2ⁿ. Counting endpoints caps the result at six. Neither counting convention is a consequence of balance alone.

### Why keep the hypotheses?

- Without order detection, on four positions take R to add one and P to add two modulo four. They commute, admit a fork, and translations act transitively.
- Without a fork, on the six-position prism take the two moves P and RP. Both are involutions, they fail to commute, and the original symmetries still preserve them. A step cannot be followed by itself under the no-return rule.
- Without equal status, take three positions, R cycling 0,1,2 and P exchanging 0 and 1 while fixing 2. The moves fail to commute. From 1 advance to 2, then either move avoids immediately returning to 1.
- Without minimality, a matched pair of counter-rotating squares also meets the stated hypotheses. The postulates alone do not select six.

## Claim register

| Source | Lean declarations | Scope |
|---|---|---|
| [Paired witness](Proofs/Separation.lean) | Separation.minimum, minimumFromOne, counts, propagate, prism, Examples | [One readable pair](paired-witness.md) plus two spacing rules forces opposite triangles at minimum size. |
| [Commitments](Proofs/Commitments.lean) | Core.sixWithoutFork, forkIff, twoFlips, alternating, threeUnequal | Separates the lower bound from the choice of moves. |
| [Persistence](Proofs/Persistence.lean) | Persistence.minimumTwo, pair, minimumFour, Square.sustained, Square.sameCounts | Sharp bounds on sites under two different readout requirements. |
| [Renewal](Proofs/Renewal.lean) | Renewal.minimum, mirror, recoverAnchor, prism, Controls | [One returning orbit](renewal.md) and pair replies recover the opposite cycle without a global survey premise. |
| [Lo](Proofs/Lo.lean) | Lo.noSelfChoice, admissible, uniformChoice, classification | [Contextual selection](../10-experiments/language/construction/14-lo-in-context.md) on the concrete six-site prism. |
| [Shiloshi](Proofs/Shiloshi.lean) | Shiloshi.returnIff, inherited, recoverPast, echoPeriod, control | [Nested recognition](shiloshi.md) preserves all return times when the roles are kept. |
| [Perspective](Proofs/Perspective.lean) | Perspective.pairRecognition, indistinguishable, noRecovery, orient | [Pair versus pole](../10-experiments/language/construction/15-shiloshi-and-renewal.md) when the two directions are unmarked. |
| [Syn](Proofs/Syn.lean) | Syn.agreement, localCounterexample, meetingTime, oneCheck, completeIff | [Syn and closure](syn.md) compares local recognition with complete access to paired sites. |
| [Local Syn](Proofs/SynLocal.lean) | SynLocal.middleAlways, finishIff, siteReturn, reversal, endpointIff, sixExactly, Controls | [Endpoint agreement](../10-experiments/language/construction/16-syn-and-closure.md) forces one six-site prism per component on arbitrary paired sets. |
| [Origins](Proofs/Origins.lean) | Origins.localModel, ordered, reversed, separate, sameOutputIff, oppositeOutputs, dependenceIff, openLine, Control.confluent | [Shared origins](origins.md) assumes distinct pair addresses in each two-act window and pair-level replies. Reversed paths are disjoint. Order independence of the output pair is equivalent to endpoint agreement. |
| [Output pairing](Proofs/OutputPair.lean) | OutputPair.outputs, unique, shifted, fixedIff, connected, sameSurvey, sameShape, squareCounterexample | [Input reversal](origins.md#does-reversing-the-inputs-recover-the-original-pair) under the same two local tests gives R³P. The all-reference orbit test adds agreement up to renaming. |
| [Separation across a component](Proofs/Seam.lean) | Seam.twoSides, uniqueCut, whole, sameCut, sameOperations, alignment, boundary, propagate, Control.broken | [One separation, many contacts](seam.md) uses local recognition and reciprocity. Reversal preserves both sides and the generated transformations. One contact fixes the matching for a given advance. |
| [Unfold](Proofs/Unfold.lean) | Unfold.pairRule, siteRule, reconstruct, historyCounts, sharp, identify, siteSharp, oneWalk, least | [Local reconstruction](unfolding.md) uses pair recognition and replies, with a specified comparison of path endpoints. |
| [Unfold controls](Proofs/UnfoldControls.lean) | Unfold.Ring.threshold, noDeadline, Unfold.finiteCopy, openCopy, alternatives | One first return determines the reachable component. Arbitrarily long finite reports can agree with the open chain. |
| [Syn questions](Proofs/SynQuestions.lean) | SynQuestions.lineUnary, strictGap, twoIff, binaryIff | [One candidate versus two](syn-questions.md) with an unordered reference. |
| [Shared participant](Proofs/Shared.lean) | Shared.noDecoder, exactly, finiteIff, pairedTest, recallIff, sixTest, Controls | [Hiding the roles](shiloshi.md) tests renewal, transients and the infinite-line counterexample. |
| [Loshi](Proofs/Loshi.lean) | Loshi.localTest, equivalence, replyLaw, inverse, grammarControl | [Reciprocal seeing](loshi.md) as a proposed interpretation of Genesis II. |
| [Reference](Proofs/Reference.lean) | Reference.anchorIff, visibilityIff, derive, forcePrism, realized, parallelFails, drainRetention, recheckFails | [Repeatable reference](repeatable-reference.md) gives both spacing rules when an unordered pair can also distinguish poles. |
| [Visibility](Proofs/Visibility.lean) | Visibility.factor, blindTest, noMerge, invisibleIff, Controls | [Retention and visible differences](self-reference.md) under pair-only observation. |
| [Local counts](Proofs/LocalCount.lean) | LocalCount.oneIff, exactly, oneOrigin, threeCycle | Necessary and sufficient two-step test for Fibonacci counts on arbitrary sets. |
| [Minimal](Proofs/Minimal.lean) | Generator.lowerBound, Model.distinct, Model.exhaustive, Model.rotate, Model.exchange, Model.prism | Arbitrary finite systems as defined above. Model names one move using orient. |
| [Concrete prism](Proofs/Minimal.lean) | Prism.attainable, Prism.connected | An explicit six-position witness and reachability. |
| [Histories](Proofs/Minimal.lean) | onlyRetrace, count | Actual two-step returns and the history count for every natural length at minimum size. |
| [Seeing](Proofs/Seeing.lean) | Seeing.twoStep, mediated, openCount, allEdges, sameCounts | Given VV, VD, DV, the only two-edge DD path goes through V. Four endpoint pairs support five histories. Making DD primitive permits 2ⁿ strings. |
| [Balance](Proofs/Balance.lean) | Balance.cut, fixedTotal, relative, distinguishes, alternating, inverse, unit | Integer balance and sign, reversibility and the quadratic sign flip for all integer k. The extra equality k − 1 = 0 selects k = 1. |
| [Witness](Proofs/Witness.lean) | Witness.uniqueDelay, recover, invariant, generate | A unique universally safe fixed lag under no PP, and the converse with initialized feedback. |
| [Timeline](Proofs/Timeline.lean) | Timeline.forcedController, extraPhase, equivalence, dual, samePast | [Assumptions and counterexamples](../10-experiments/dynamics/construction/04-the-internal-witness.md) for integer-indexed paths. |
| [Articulation](Proofs/Articulation.lean) | Articulation.everyChoice, boundary, readBit, faithful | Distinct histories share both positions every six steps. A relative readout recovers arbitrary intervening bits. |

The language result specifies a graph. Reading the second verse as reciprocal, and the fourth as a mediated self-reference at a different resolution, are interpretations. A one-letter history here can represent a move on the prism or a role in a word. Equal counts do not identify the two meanings.

[Independent enumeration](../checks/homogeneous.py) checks all ordered permutation pairs through size six. The reduction to permutations follows from finiteness and equal status. The program tests commuting bijections, a sufficient form of equal status. At size six it finds 240 ordered labeled instances with a fork and 120 without. It also checks all pairs of total maps through four sites against the local counting test through length eight. The enumeration also checks the five-step visits and six-step tours. [Additional examples](../checks/verify.py) exercise arithmetic, the witness readout, traversal and Loshi numerals.

## Extending coverage

Add a module under Proofs, import it in [Proofs.lean](Proofs.lean), name the public theorems in [Audit.lean](Audit.lean), and update the register with their assumptions. The build rejects warnings. The audit checks the axiom dependencies of theorem declarations in imported Proofs modules. It allows only Lean's propext, Classical.choice and Quot.sound. It also rejects local axioms and missing registered names. The count in the build log includes generated lemmas. Review theorem statements when assumptions change because a familiar name can acquire a weaker statement.

The audit is a check on proof hygiene, not a security boundary. Human review remains essential for changes to the checker, workflow and the links between formal statements and scientific claims.
