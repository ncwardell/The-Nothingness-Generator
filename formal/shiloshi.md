# Does seeing oneself seeing force a longer cycle?

[Shiloshi](../10-experiments/language/construction/08-shiloshi.md) puts Shi in two roles. There is the act that recognizes and the seeing that is recognized. How much can those two roles alone force? We use the same deterministic advance R and paired sites as in [renewal](renewal.md). A return means returning to the same site after leaving it. Renewal also excludes a fixed point or an immediate two-step return.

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
