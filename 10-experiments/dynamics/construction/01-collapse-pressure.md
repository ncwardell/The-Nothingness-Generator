# 01. Collapse Pressure

> An unresolved distinction remains unresolved when every allowed update preserves the equivalence defined by the available observations.

## Commitment

Under [D1–D2](../dynamics.md#commitments), let $S$ be the state space, $f:S\to S$ the update and $\mathcal R$ the family of internal readouts. Write $x\sim y$ when every readout gives the same value on both.

## Construction

Assume $x\sim y$ implies $f(x)\sim f(y)$. Induction gives $f^n(x)\sim f^n(y)$ for every nonnegative integer $n$. The initial condition, the update and the admissible readouts all matter.

For a ledger of two real entries, compare $(a,-a)$ and $(0,0)$. The sum register always returns zero on both under exchange. A separation register returning $|u-v|$ distinguishes a nonzero pair from the null pair, but still cannot say which pole is which. A comparison to an internal reference may also recover orientation. These are different questions.

## Transferability

“Collapse pressure” names the continuing need for a distinguishing relation. Enlarging the readouts or admitting an update that transfers hidden differences into a readable register can end indistinguishability. Physical annihilation would require an interaction law. See [complement exchange](02-two-node-instability.md).
