# Does seeing oneself seeing force a longer cycle?

[Shiloshi](../10-experiments/language/construction/08-shiloshi.md) puts Shi in two roles. There is the act that recognizes and the seeing that is recognized. How much can those two roles alone force? We use the same deterministic advance R and paired sites as in [renewal](renewal.md). A return means returning to the same site after leaving it. Renewal also excludes a fixed point or an immediate two-step return.

For the literal *Loshi shi Loshi* reading, start with an act h and repeat the transformation h ↦ (h,h). Both slots refer to the very same act. [Shiloshi.inwardReturn](Proofs/Shiloshi.lean) proves that, at each fixed nesting depth, the original activity retains exactly its return times.

## First experiment — keep the roles

Represent the observation at depth zero by a site. At every higher level take two consecutive observations as the ordered arguments of a new act.

$$V_0(x)=x,\qquad V_{n+1}(x)=(V_n(x),V_n(Rx)).$$

The two slots retain their roles. At depth two the record compares two acts of seeing, including their common participant. Advancing a record applies R to every site it mentions. Lean proves for every deterministic R, depth n, starting site x and elapsed time k,

$$V_n(R^k x)=V_n(x)\quad\Longleftrightarrow\quad R^k x=x.$$

Following the first slot repeatedly reads the original site. Conversely the site determines the whole record. This preserves every return time. Even a different fixed readout of the present state must repeat when the state repeats. An independent evolving memory would change the state being modeled.

### A two-step counterexample

Take two matched cycles A → B → A and −A → −B → −A. The mates are A and −A, B and −B. Here are the depth-two records in successive phases.

| Phase | Seeing an act of seeing |
|---|---|
| A | ((A, B), (B, A)) |
| B | ((B, A), (A, B)) |
| A again | ((A, B), (B, A)) |

The roles are distinguishable at every depth. This example satisfies the earlier orbit test, repeatable survey and pair-level reciprocity. All its sites return after exactly two steps.

There is no need to consult the future to construct a past record in this example. The predecessor of the current site is its successor. For any supplied depth n, stepping n times from the current site recovers the start of the past window. Replaying it reconstructs the record exactly. The depth is a query parameter. The system does not count the number of completed loops.

[Shiloshi.lean](Proofs/Shiloshi.lean) proves natural, endpoints, advanceView, returnIff, inherited, recoverPast, echoPeriod and control. These results test ordered records of activity. They do not establish that a record constitutes consciousness.

## Second experiment — let the relation identify the observer

In the ordered record, the two slots tell us who did what. Suppose instead that a comparison can detect participation in each act. Keep the boundary between the two acts but hide their order, the arrows and any mark saying “this is me”. Require two encounters with distinct participants. Can we recognize the site that was seen in one act and sees in the other by its participation in both?

| History | First membership | Second membership | Common participants |
|---|---|---|---|
| A → B → A | {A, B} | {A, B} | A and B |
| A → B → C | {A, B} | {B, C} | B alone |

The display orders the acts for the reader. The intersection gives the same result in either order. Even a clever fixed decoder cannot name the middle at both phases of the two-cycle. It gets identical inputs when the correct answer switches. A current-site marker or a count of repeated **time positions** in ABA would be extra information. Each membership record here contains A and B once.

[Shared.exactly](Proofs/Shared.lean) proves that this particular test is equivalent to three distinct consecutive sites. On a returning orbit that is equivalent to the old requirement that the return take more than two steps. **The test gives an observational meaning to the extra condition. It does not deduce the condition from the two occurrences of Shi.**

### What makes the test force renewal?

- **Persistence on finite sites.** Arbitrarily late successes are equivalent to reaching an orbit longer than two. A failure makes later success impossible for a deterministic update. The original site may lie on a transient path leading into the orbit.
- **One success with exact recall.** Suppose a single function of the current site reconstructs the preceding ordered act for every transition. This gives a left inverse of R. On a finite set there are no transient sites. One successful membership comparison then proves renewal of that very site. Recall is a property of the update in this test. The comparison itself still gets only memberships. Giving it the stored order would let the echo pass.
- **A finite observation bound without recall.** Number the initial site zero. A test at offset k uses the three sites at k, k+1 and k+2. If it succeeds and there are fewer than k+3 sites, the site at k already belongs to a longer cycle. Otherwise the entire prefix would need k+3 distinct sites. If every site passes the [self-recognition test](renewal.md#inputs), no path visits both members of a pair, so the same argument counts pairs instead of sites.

These are finiteIff, recallIff, finiteTest and pairedTest. The pure recurrence results do not require reciprocity or a choice of numerical weights.

### Two controls

**One success is insufficient.** On six sites pair 0 with 3, 1 with 4, and 2 with 5. Use the paths 0 → 1 → 2 → 1 and 5 → 4 → 3 → 3. Every site passes self-recognition and every pair can answer. The first comparison identifies 1. The next sees the same two participants twice. There is no longer cycle anywhere. The current site 1 could have come from 0 or 2, so exact recall fails.

**Even perfect performance on an infinite line is insufficient.** Take two copies of the integers, stepping right on one and left on the other. Match equal coordinates across copies. The predecessor is recoverable, every comparison works, each pair can reply, and no site ever returns. Finiteness or some other source of recurrence is doing real work.

See transient, echoMemory and infiniteLine in [Shared.lean](Proofs/Shared.lean).

### A consequence on the six-site model

With three matched pairs, self-recognition at each site and the [proposed reply rule](loshi.md) on the observed orbit, a successful comparison **one step after the initial one** already forces the entire prism. The initial comparison must have worked too. In this special case the fourth site must be the first, since all three pairs are occupied and no site can reach its own mate. Reciprocity determines the opposite cycle. See sixTest.

The [independent search](../checks/homogeneous.py) fixed the matching and the starting label 0 and examined all 46,656 total updates. Of those, 2,507 pass self-recognition and the reply rule along that starting path, 104 also pass the initial comparison, and 8 pass the second comparison. Those eight are equivalent under relabeling. These counts use a specified start. The earlier renewal search allowed any successful starting site.

## When only the pairs remain visible

[Shiloshi and renewal](../10-experiments/language/construction/15-shiloshi-and-renewal.md) connects the test to Lo. On a path that never reaches a site's mate, keeping only pair addresses preserves the success or failure of each comparison. It need not tell the observer which pole participated. On the prism, even the full two-sided sequence of pair addresses loses that information when direction is hidden.
