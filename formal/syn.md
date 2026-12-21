# Syn and the reach of recognition

[Syn](../10-experiments/language/construction/09-syn.md) brings inner and structural seeing together. Can their agreement explain a return without putting a return in the premises? The answer depends on the question the two observers must agree about.

A separate [endpoint test](../10-experiments/language/construction/16-syn-and-closure.md) replaces the assumptions below with one proposed local rule on paired sites. It forces period three, a stronger conclusion than return alone.

## What is assumed

Use a set of sites, a total deterministic advance R and a matching P with distinct mates. Write [x] for the unordered pair containing x. [Syn.Model](Proofs/Syn.lean) requires the following everywhere.

1. By advancing alone, no site can reach its own mate.
2. The [shared participant](shiloshi.md) can be identified at every step. Each consecutive triple has three distinct sites.
3. Each act has a [pair-level reply](loshi.md). If x advances to y, one of y and Py can advance to x or Px.

No size bound, return or initial moment is assumed. The conditions are stronger than the three philosophical postulates. In particular condition 2 already rules out an immediate echo.

**Closure here means a positive number of R steps brings the starting site itself back.** It is local to that orbit. A return to the same kind of observation, balance of opposite weights, connectedness and absence of an exterior are separate questions.

## Two readings of agreement

**Local agreement.** Compare the inner recognition of a common participant with the same comparison after hiding each pole and retaining only its pair. They agree at every site. Along a directed path, a repeated pair must be a repeated site by condition 1.

**Counterexample.** Take a copy of the integers moving right and another moving left. Match equal coordinates. Each encounter has its answer on the other line. Both comparisons succeed forever, each site can recover its exact predecessor, and no site returns. The counterexample covers the whole infinite line, not a truncated simulation.

**Complete agreement.** Starting from x, let structural seeing follow R and P in any order. Let inner seeing follow R only and report every pair it encounters. Require the two reports to cover exactly the same pairs. The first includes every pair of the connected component. The second may be smaller.

Lean proves that complete agreement holds **if and only if** the starting site returns. This removes the need to assume finite size, but the new requirement is mathematically as strong as return in this model. The verse itself gives no proof of that requirement.

## The meeting equation

Suppose x advances to y. The advance from y cannot answer the original pair by 1 and 2. The answer must come from Py. It cannot go to x, since Py could then reach y. Consequently Py advances to Px. Swapping poles reverses the step, so the previous site is P(R(Px)).

Now start at opposite poles. For all nonnegative depths i and j,

$$[R^i x]=[R^j(Px)]\quad\Longleftrightarrow\quad R^{i+j}x=x.$$

The right-hand trace, with its pole restored, lies j steps behind x. If the pair addresses match, condition 1 rules out encountering the wrong pole on that path. Advancing j more steps gives the return. Conversely the reverse step exists, so a return of length i+j can be split at i to obtain the match.

Any match with i+j positive witnesses a return. The sum is a return time, which need not be the shortest. On the prism one step from one pole meets two from its mate. On a four-cycle two steps from each meet halfway. No shared clock or synchronous meeting is required.

## Why one comparison suffices

Structural seeing can switch poles and take one step, reaching [R(Px)]. That is the address of the preceding site. If inner seeing can also reach that address after i steps, the meeting equation gives a return of length i+1. Conversely a closed orbit contains its predecessors. Switches of pole then add no new addresses to its report. The two scopes agree.

On the infinite line starting at coordinate zero on the right-moving copy, the missing address is −1. Its local relationships look just like those of +1. It matters whether the observer can ask about that particular address.

The [formal proofs](Proofs/Syn.lean) include agreement, localCounterexample, meetingTime, meetIff, oneCheck and completeIff. [Independent checks](../checks/homogeneous.py) enumerate total advances on two, four and six sites and test meetings on rings with 3 through 20 pairs. The unbounded claims come from Lean.

[Which questions can expose the difference?](syn-questions.md) compares testing one candidate at a time with identifying two distinct neighbors together.
