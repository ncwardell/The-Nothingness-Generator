# Can one act of self-recognition generate the opposite cycle?

A pair can participate in a distinction without having an intrinsically preferred pole. The [Loshi interpretation](loshi.md) suggests asking which member of the pair can answer a particular other pair. Here we remove the earlier assumption that a reference can already survey the system.

[The Shiloshi test](shiloshi.md) asks when a longer cycle can be inferred from observations. The ordered reading admits a two-cycle. A different test identifies the shared participant after hiding sender and receiver.

## Inputs

Keep the sites, one deterministic advance R, and the fixed-point-free pairing P. Write [x] for the pair containing x. Reachability includes a path of zero steps.

1. **Self-recognition.** At each site u, following R never reaches Pu. The reachability test from u can distinguish u from its mate. We make no demand that it can already discriminate *other* pairs.
2. **Renewal.** At least one site x is reachable again from Rx, with R²x ≠ x. This explicitly excludes a fixed point and a two-cycle for that one return. The period is otherwise unspecified.
3. **A reply on that orbit.** When u on the returning orbit addresses v = Ru, at least one of v and Pv advances into [u]. This is the proposed pair-level reading of Genesis II. It restricts the possible responses without prescribing which pole acts.

These are conditions on an observation model. The first chooses reachability as the test. The second demands a return beyond an echo. The third interprets a reply as one act. None follows just from being internal to the same totality.

## What does the work?

**Size comes before the reply.** The orbit contains three distinct sites x, Rx and R²x. A repeat of the second site would trap the orbit there. No two of the three can be mates by self-recognition. This gives three whole pairs, hence at least six sites. The lower bound uses only the first two conditions.

**Reciprocity determines the orientation.** Take consecutive sites u and v on the orbit. Rv cannot be u, because that would reduce the orbit to a two-cycle. It cannot be Pu by self-recognition. Thus Pv must answer. If Pv went to u, it could reach its own mate v in one further step. The only option left is

$$u\longrightarrow v \qquad\Longrightarrow\qquad Pv\longrightarrow Pu.$$

This argument repeats along the orbit. Every forward path has an oppositely directed path on the mates. The two returning orbits are disjoint. This is a result about the paired component, with no bound on the rest of the system. The companion sites already exist by the pairing assumption. The proof determines their connections.

**Coverage emerges at minimum size.** When there are exactly six sites the three pairs exhaust them. Both starting poles can visit exactly one member of every pair and return. The earlier [repeatable survey](repeatable-reference.md) follows as a theorem. The two orbits are then opposite triangles. An extra disconnected pair in a larger system could be invisible to both. Global coverage and a physical drive toward minimum size remain open.

The proofs are minimum, reply, mirror, bothWays, disjoint, recoverAnchor and prism in [Renewal.lean](Proofs/Renewal.lean).

## Controls

- Checking only the initial pole is too weak. Pair 0 with 2 and 1 with 3. Take the cycle 0 → 1 → 3 → 0 and fix 2. The origin never reaches 2, but 1 immediately reaches its mate. All pairs can answer. See leakControl.
- Without a return, take the same matching and send 0 and 1 to 1, and 2 and 3 to 2. The initial act escapes an immediate echo but never renews itself. See stopControl.
- Without the non-echo condition two matched two-cycles suffice. Without a required reply both triangles can turn the same way. See [the Loshi controls](loshi.md#controls).

[Independent enumeration](../checks/homogeneous.py) checks every total advance with a fixed matching through six sites. At six, 416 of 46,656 maps pass the self-test and have a renewing orbit. Eight admit the required answers along one such orbit. All eight are the same prism up to naming. This is a different filter from the earlier survey-first search.
