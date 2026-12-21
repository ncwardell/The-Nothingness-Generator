# Can a reference renew itself?

**A moving witness can keep a distinction alive while losing access to its own starting point.** The [four-site example](#the-moving-target-trap) below separates those two demands. This page tests what happens when we require both repeatable access and an observation that does not depend on choosing a pole of the reference.

[One renewing orbit](renewal.md) gives another route. It replaces the survey premise with local self-recognition, a nontrivial return and replies along that orbit. At minimum size the survey is recovered.

## What is given

Every site x has one successor Rx and a distinct mate Px, with P(Px) = x. Write [x] for the unordered pair containing x. Following R zero or more times defines reachability. Use the [bootstrap's comparison](../10-experiments/topology/construction/08-the-bootstrap.md#what-can-the-third-node-actually-read) H(w,x), which asks whether x is reachable from w. A site reaches itself in zero steps. A trajectory never needs a prescribed length.

### First commitment — repeatable access

For **one** pair [w], start once at w and once at Pw. From each start u require both of the following.

1. The trajectory reaches exactly one member of every pair.
2. After taking the first step to Ru, the trajectory still reaches exactly one member of the **original** pair [u].

This is Anchor in [Reference.lean](Proofs/Reference.lean). Each start must survey all pairs. That is a substantial coverage assumption even though there is only one starting pair. The second clause is equivalent, given the first, to being able to return to u. No period is specified.

### Second commitment — a whole pair can serve as a reference

Some binary comparison B distinguishes x from Px using an unordered reference pair [v]. It must satisfy both invariances.

- Switching the reference pole changes nothing, so B(Pv,x) = B(v,x).
- Renaming all sites by any bijection preserving R and P changes nothing, so B(fv,fx) = B(v,x).

At least one comparison must give different answers on x and Px. This is PairTest. The reference is unordered, while the target is a specific pole. This differs from the [delayed visibility test](self-reference.md) which hides the **target** pole after advancing. We allow structural comparisons under the stated symmetries. Actual devices may have more limited access.

## What follows

**One starting pair covers the system.** Each start u reaches itself and therefore cannot reach Pu. From Ru the recheck must find u. Thus every site reached from u can get back to u and has exactly the same reachability set. The two starting orbits cannot intersect, since that would let w reach Pw. Together they contain both members of every pair. It follows that *every* site can serve as an orbit witness, and advancing the witness and targets together preserves the reading at every step. Lean proves this propagation in fromAnchor, stable and sustained.

**A pair must split somewhere.** The orbit comparison keeps the alternatives distinct, so R cannot merge two mates. Suppose they always reached the same pair. Then R(Px) = P(Rx) everywhere. P itself would be a legal renaming. It would swap x and Px while leaving every unordered reference pair unchanged. No invariant comparison of the required kind could tell them apart.

Conversely, when [Rx] and [R(Px)] differ, take [Rx] as the reference. Ask whether the target's successor belongs to that pair. That concrete test distinguishes x from Px and respects both invariances. Under repeatable access the second commitment is therefore **equivalent** to the existence of a readable pair. It gives the old requirement an operational meaning. It does not explain why nature must satisfy it.

**Both spacing rules follow.** No trajectory can reach the starting mate, since that would put both poles in one orbit. A fixed point could survey only one pair, precluding any split. Thus every first advance leaves its starting pair. At a split, the source pair and the two destination pairs must now be three distinct pairs. A two-step return to the starting site could survey at most two pairs. That contradicts the coverage already proved for every site. Thus the second advance also stays outside its starting pair.

The [Lean derivation](Proofs/Reference.lean) proves spacing and a readable pair without assuming a finite site list, a fork, homogeneity, an inverse for R, or a prescribed delay. With a finite enumeration it gives at least six sites. At six, [the earlier classification](paired-witness.md) forces R³ = I and PRP = R². The prism satisfies both commitments. Minimum size remains a separate selection principle.

## The moving target trap

Take sites 0, 1, 2, 3 with pairs {0,2} and {1,3}. Let 0 stay put, 1 go to 0, and 2 and 3 exchange. Start from 1 and 3.

| Reference | Reachable sites | What happens to the original pair {1,3}? |
|---|---|---|
| 1 | 1, 0 | Reaches 1 only |
| 3 | 3, 2 | Reaches 3 only |
| R(1) = 0 | 0 | Reaches neither |
| R(3) = 2 | 2, 3 | Reaches 3 only |

At all times both moving observers can distinguish the two moving alternatives of **every** original pair. After one step, the alternatives from {1,3} are 0 and 2. The observer at 0 correctly distinguishes those, yet can no longer reach either 1 or 3. An unordered pair can also distinguish poles here, since the successors of 0 and 2 are in different pairs. Retention plus that ability still permits a fixed point. See drainRetention and recheckFails.

Two same-direction triangles give the converse control. They support repeatable orbit comparison but exchanging all poles is a symmetry. The unordered-reference test fails. See parallelFails.

## Independent check

[The Python search](../checks/homogeneous.py) visits every total successor map for a fixed matching, including maps that merge sites. For each map passing the survey it enumerates all relation-preserving permutations. It checks whether some target and its mate belong to different orbits under the symmetries that fix the reference pair as a set. This tests the comparison requirement directly, without assuming the successor test is the right one.

| Sites | Total maps | Repeatable survey | Also pass unordered-reference test |
|---:|---:|---:|---:|
| 2 | 4 | 1 | 0 |
| 4 | 256 | 2 | 0 |
| 6 | 46,656 | 16 | 8 |

The last eight are the same prism under relabeling. The result is conditional mathematics. The [framework's internality postulate](../01-postulates/internality.md) alone does not imply universal coverage by an orbit or the ability to use a reference without selecting one of its poles.
