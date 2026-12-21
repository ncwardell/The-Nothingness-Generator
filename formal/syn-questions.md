# How much must the two reports agree about?

The [Syn model](syn.md) compares structural access to a component with the pairs encountered along one directed trajectory. The observer has one starting pair as a reference. Neither of its poles has a preferred name.

## One candidate at a time can hide a missing neighbor

Ask whether **some accessible pair** has a property. Allow any property of one candidate pair invariant under relabelings that preserve the operations and keep the reference pair fixed as a whole. Evaluate the same property against the two different scopes. Both sides may use all of the ambient structure in defining the property. Only the existential search is restricted to the respective scope.

On the two opposite integer lines, start at zero facing right. Structural access includes every integer. The directed report contains only nonnegative coordinates. Reflection across zero combined with exchanging poles preserves both operations. Every negative candidate has a positive counterpart with exactly the same admissible properties. Thus the answers to **all** such questions agree. The directed trajectory still never returns.

This claim concerns one candidate per question. Counting candidates or keeping a previous result as an extra reference adds expressive power.

## A question with two candidates

Can the report exhibit **two distinct neighboring pairs of the reference**? A neighbor is a pair reached by one outgoing act from either pole of the reference. This is a symmetric question. It does not ask which neighbor came first and it makes no mention of returns.

The structure always says yes. The two neighbors are distinct because a common destination would give a two-step return by the [meeting equation](syn.md#the-meeting-equation). For the directed report to say yes, it must encounter both, including the neighbor reached from the opposite pole. Reaching that neighbor at depth i gives a return at i+1. Conversely a return covers the whole component, so all such comparisons agree.

Consequently these conditions are equivalent under the model assumptions.

- The two reports agree about the existence of two different neighbors of the starting pair.
- They agree on all symmetric, relabeling-invariant existence questions with two candidate pairs.
- They cover exactly the same pairs.
- The starting site returns after more than two steps.

No test can compare two distinct neighbors by simply accepting the same witness twice. Here the observers need to retain enough identity to establish that the candidates differ. The question itself uses only local adjacency, but answering it negatively for the entire forward trajectory can require unbounded access. Its affirmative answer is as strong as closure. Its necessity is a further interpretation of Syn.

[SynQuestions.lean](Proofs/SynQuestions.lean) proves permitted, outerTwo, twoIff, binaryIff, lineUnary and strictGap. [Independent tests](../checks/homogeneous.py) compare all reflection-invariant single-candidate predicates on intervals of radii one through eight. Lean proves the result on the whole line.
