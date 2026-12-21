# How far must articulation go?

A witness starts at one contact on the [two sides of the separation](seam.md). It can advance (R), cross (P), and recognize a repeated pair. It gets no map, size, period, or promise of a return.

**A first return determines the entire connected component, including connections the witness has never traveled.** With no return, every finite part can be reconstructed in the limit, but no finite observation certifies that the structure stays open.

## A realization at depth two

Suppose two paths can be explored from the same start. In execution order, compare RR with PR. One travels two contacts along the first side. The other crosses and travels one contact along the opposite side.

If their endpoints are in the same pair, the witness has learned that three advances return to the start. The local tests exclude returns after one or two advances. The whole six-site prism follows. The two endpoints are different sites, so a witness testing only exact site identity would miss this particular discovery.

If the comparison fails, longer loops and an open chain remain possible. The witness can continue. Each new depth after the first tests two more possible return times.

| Maximum path length | Histories of exactly this length without PP | New candidate first returns tested by pair comparisons |
|---:|---:|---|
| 0 | 1 | None |
| 1 | 2 | None |
| 2 | 3 | 3 |
| 3 | 5 | 4, 5 |
| 4 | 8 | 6, 7 |
| 5 | 13 | 8, 9 |

The counts assume the [no immediate retracing rule](../10-experiments/topology/construction/09-walks.md). Every model here has the same Fibonacci counts. A growing collection of possible histories and a growing collection of identifiable sites measure different things. The decisive information is **which histories coincide**.

## Assumptions and what is reconstructed

We use the [two local tests](origins.md#what-separates-the-paths) everywhere, with deterministic advance and fixed-point-free involutive pairing. Each two-act window sees three distinct pair addresses. Each destination pair can answer the starting pair. These imply RPR = P, an inverse for R, and two distinct sides in each component. We assume neither Syn, a finite system, a minimum size, nor recurrence.

The witness must distinguish the two kinds of move, keep a record and recognize the specified equalities. These are observation assumptions. A finite traversal need not verify the local laws at every unseen point. The result concerns the part connected to the starting site. A second disconnected component would leave every report unchanged.

Here are two different information budgets.

- **One uninterrupted walk.** Keep advancing and ask only whether the original pair has been reached again. This is equivalent to returning to the exact starting site because advancement alone cannot reach its mate. If the first yes comes at k, this takes k advances.
- **Branching exploration.** Allow paths from a common start and comparisons across paths and lengths. A depth bound limits the longest path, not the total number of operations or the memory. The witness can compare two growing fronts. This requires access to both records, for example by restarting at the root or keeping two probes.

## Construct the structure from a move record

Begin with position zero and direction +1. Advance adds the direction to the position. Crossing reverses the direction. This local computation needs no graph. For two histories, let g be the absolute difference of the resulting integer positions.

Lean proves the following for all finite histories, including histories that immediately retrace a crossing.

1. Their endpoints share a pair exactly when g advances return to the starting site. A gap of zero always passes.
2. They reach the same individual site exactly when that test passes and the two directions agree.
3. If the first positive return is k, every later return is a multiple of k, and every multiple returns. Reduce positions modulo k. The resulting k positions with two directions each give all 2k sites. Both R and P are given by the same local instructions.
4. If no positive return exists, leave the integer positions unwrapped. Every position on both sides can be reached. The resulting two opposite integer chains give the whole component.

The reconstruction is exact up to naming. The proofs construct a bijection onto the component that sends the starting site to the original start and respects **both** labeled moves. Appending a move to a record supplies its next connection. Once k is known, a witness can predict the results of arbitrarily long new comparisons.

## A sharp limit on what can be known

Let d be the maximum path length. All pair comparisons through d contain exactly the information in return tests through 2d − 1 for d at least one. A path reaches at most d contacts forward and d − 1 contacts backward, since going backward first costs one crossing. The greatest possible difference is 2d − 1. Conversely, compare i advances from the start with a crossing followed by j advances. The [meeting equation](syn.md#the-meeting-equation) tests return at i + j. The two paths can realize every positive gap through the bound. Neither probe needs consecutive crossings.

Thus the **first sufficient depth** for a k-loop is ⌈(k + 1)/2⌉ with pair recognition. If only identical sites can be recognized, the exact limit for d ≥ 2 is 2d − 2, giving depth ⌈(k + 2)/2⌉. Comparing paths from opposite directions then costs a crossing on both paths to align their final sides.

These bounds are sharp even when all histories are available. For every finite d there is a closed loop with k greater than 2d − 1 whose entire pair report through d agrees with the open chain. For example the five-pair loop and open chain agree through depth two. At depth three RRR and PRR reach one pair in the loop and separate pairs on the chain.

## Does this prove the bootstrap?

For a given transition system, expanding a set of known sites by retaining the seed and taking both successors gives a least fixed point. It is exactly the sites reached by finite histories. This statement by itself uses the existing transitions.

The stronger result above builds a copy from simple counters and return observations alone. One discovery can settle infinitely many subsequent questions. This gives a precise sense in which a whole pattern and its progressive articulation describe the same relationships. It does not select which return occurs from the local laws, derive the seed, or show that observing a relationship physically creates it.

## Verification

- [Unfold.lean](Proofs/Unfold.lean) proves pairRule, siteRule, multiples, reconstruct, historyCounts, sharp, identify, siteSharp, oneWalk, probe and least.
- [UnfoldControls.lean](Proofs/UnfoldControls.lean) constructs loops of every period at least three, proves the exact open-chain comparison and noDeadline, and proves finiteCopy, openCopy and alternatives.
- Run `python3 checks/unfold.py` from the repository root for a [worked example](../checks/unfold.py). The probe receives only yes/no pair comparisons. [Independent tests](../checks/homogeneous.py) check every edge on all 56 labeled six- and eight-site permutation models passing the local tests with a fixed matching. They compare the full partitions of legal histories through depth ten on the open chain and loops of periods three through 23.
