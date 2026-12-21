# 16. Syn and closure

> *Shiloshi shi Sheklahk, Eksah Loshi*<br>
> Inner seeing sees structural seeing.

Can the two kinds of seeing agree in a way that explains a return? The wording of [Syn](09-syn.md) motivates comparing them. It leaves a choice of what gets compared and where the observer stands.

## Three readings of agreement

| Reading | Does it force a return? |
|---|---|
| Both recognize the shared participant in each two-act encounter | No. [The infinite line](../../../formal/syn.md) passes forever. |
| The directed trajectory can exhibit two distinct neighbors of the starting pair | Yes, under the earlier observation assumptions. [The comparison](../../../formal/syn-questions.md) is equivalent to covering the component and returning. No particular period follows. |
| At the end of every two-act encounter, the pair's two possible destinations match the two distinct earlier participants' pairs | Yes. This stronger local rule forces a period of exactly three and opposite directions. |

Each row is a proposed model. Only the last one is used in the derivation below.

## The endpoint proposal

Take any set of sites. Each site has a different mate, and taking the mate twice gives the original site. Each site has one deterministic advance R. The mate operation is P. Write [A] for the whole pair containing A.

Consider A → B → C. The inner record retains the two consecutive acts, including who participated before C. The structural record at C contains the destinations available from the two members of [C].

**Require the two records to agree at every starting site.** The earlier two pairs must be distinct, and both must appear among the structural destinations at C. The order in which the destinations appear is immaterial.

$$[A]\ne[B],\qquad \{[RC],[R(PC)]\}=\{[A],[B]\},\qquad B=RA,\ C=RB.$$

That is the whole additional rule. It does not prescribe which pole at C addresses which earlier pair. The model retains more information than the [shared-participant test](15-shiloshi-and-renewal.md) alone. The two-act window, the endpoint perspective and the demand for two distinct answers all carry mathematical content. Choosing them is a hypothesis about Syn.

## Why the system closes

1. **No pair addresses itself.** Applying the distinctness requirement at every site excludes both poles from addressing their own pair.
2. **The next pair must be [A].** Write D = RC. Agreement at C says [D] is either [A] or [B]. Apply the same rule to B → C → D. The pair [D] must address [B]. If [D] were [B], it would address itself.
3. **The next site must be A.** We now know the pair repeats after three steps for any start. The next pair after [D] along this path must therefore be [B]. If D were PA, then A and PA would both point to [B]. But applying the rule to B → C → D requires that [D] = [A] address two distinct pairs, [B] and [C]. So D is A.
4. **The mates turn the other way.** The pair [A] must address [B] and [C]. A already addresses B, leaving [C] for PA. Its destination cannot be C itself, since B already advances there and a map whose cube is the identity is injective. Hence PA advances to PC. Repeat from B and C.

The resulting relations hold at every site.

$$R^3=I,\qquad P^2=I,\qquad PRP=R^{-1}.$$

The three sites and their mates are distinct. The six form a component closed under both operations. The set of all sites need not be finite or connected. Taking a separate copy of the prism for each natural number satisfies the rule. There is no external size bound, imposed minimum, recurrence assumption or separate reciprocity rule in this proof.

## Why the perspective matters

On the open line, consider the two acts 0 → 1 → 2. At 1, the structural neighbors are 0 and 2. At 2, they are 1 and 3. The first comparison agrees with the other participants and the second fails. On a three-cycle the neighbors at 2 are 1 and 0, so both comparisons succeed.

With the [earlier assumptions](../../../formal/syn.md#what-is-assumed), agreement at the middle is automatic. Agreement at the endpoint is equivalent to a three-step return. Oppositely turning squares close after four steps but fail this reading of Syn. Thus the endpoint proposal selects more than closure. It is not a necessary feature of self-recognition or of every closed system.

## Attempts to break the rule

- **One successful encounter.** On six sites pair 0 with 3, 1 with 4 and 2 with 5. Let the successors of 0 through 5 be (1, 2, 1, 2, 0, 0). The record 0 → 1 → 2 passes at the endpoint. Then 2 → 1 and the trajectory never returns to 0.
- **Matching sets without two distinct participants.** On four sites pair 0 with 2 and 1 with 3. Take successors (3, 2, 3, 1). The sets match everywhere if repeats are allowed. No advance reaches 0.
- **Infinite totality.** The infinite family of separate prisms satisfies the full rule. A global count of six requires an additional connectedness claim.

The [independent search](../../../checks/homogeneous.py) fixed a matching and included every deterministic total advance. It applied no initial filters for connectivity, reversibility, recognition or length of cycle.

| Sites | Maps tested | Equal sets alone | Equal sets with distinct earlier pairs |
|---:|---:|---:|---:|
| 2 | 4 | 4 | 0 |
| 4 | 256 | 24 | 0 |
| 6 | 46,656 | 168 | 8 |

All eight describe the same paired prism up to naming. The proof in [SynLocal.lean](../../../formal/Proofs/SynLocal.lean) covers arbitrary sets. Key results are siteReturn, reversal, endpointIff and sixExactly. The control examples are in the same file.

## What remains open

The theorem explains how local agreement could produce a full cycle. It does not derive the proposed agreement from the three framework postulates, the word order or the number 21. The next question is why the **endpoint** should retain both earlier participants as structurally available alternatives. That choice is precisely where the open line and the triangle part company.

[Shared origins and separate perspectives](../../../formal/origins.md) restates the question in terms of order. When two paths traverse the same relationship in opposite directions, why should their next sites belong to the same pair?
