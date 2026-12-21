# Does sustained self-reference force the prism?

**Retention alone leaves every spacing rule and the readable-pair requirement open.** It matters what the observer can read. This analysis uses the [existing definition](Proofs/Persistence.lean) of retention. A fixed comparison with an internal witness tells two alternatives apart after every common advance, starting at step zero. R is the advance and P exchanges the two poles of each pair. The evolved alternatives Rⁿx and Rⁿ(Px) need not still be mates.

[Can a reference renew itself?](repeatable-reference.md) derives both spacing rules under stronger conditions and proves exactly which extra observation recovers a readable pair.

## Keeping a distinction and revealing it

If two alternatives ever reach the very same site, comparison with the same witness must give the same answer. Thus retention prevents merger. Moving to opposite poles of the same pair can preserve the answer indefinitely.

Now hide the pole at the output. A permitted test f satisfies f(Pz) = f(z) everywhere. It may compare the observed pair with one fixed internal reference pair. [Visibility.blindTest](Proofs/Visibility.lean) shows that some such test distinguishes two evolved alternatives exactly when their pair identities differ. This result allows all pair comparisons. An instrument restricted to fewer tests can miss differences.

**Delayed visibility.** If a difference ever becomes visible this way, some pair must already split in a single step. Until the first visible step, two trajectories are either identical or mates. Identical trajectories cannot split. The last hidden pair therefore supplies the one-step example. This can be a different pair from the original one. Conversely a one-step split is already visible.

**Exact obstruction.** If every pair has a comparison retaining its distinction, permanent invisibility is equivalent to

$$R(Px)=P(Rx)\quad\text{for every }x.$$

Indeed R(Px) cannot equal Rx. If the outputs must share a pair, R(Px) has to be the mate of Rx. This explains why waiting longer cannot help when the two operations commute. The theorem concerns the existence of a visible pair anywhere. It says nothing about the latency for a specific input.

## Counterexamples with a working internal comparison

In each row the first and second halves of the sites are matched in order. The observer asks whether a target belongs to its own half. This relation survives a global exchange of half names. The partition is available to the observer by assumption. R preserves each half. The comparison therefore distinguishes every pair for every observer for all time. Equal opposite weights can balance each pair.

| Advance on the two halves | One-step spacing | Two-step spacing | Pair distinction visible |
|---|---|---|---|
| Swap two sites on the first half, fix both on the second | Fails | Fails | Every pair splits |
| (0 1)(2 3) and (4 6 5 7) | Holds | Fails | Every pair splits |
| (0 1 2) and (3 4 5) | Holds | Holds | Never |

All three advances are reversible. The [four-cycle example](minimum.md#keep-a-distinction-readable) also retains a distinction with an independent moving reference even though two advances reach the starting mate. The [Lean controls](Proofs/Visibility.lean) prove persistence for arbitrary lengths. [Python checks](../checks/homogeneous.py) follow each pair until repetition for every advance on two, four and six sites with a fixed matching.
