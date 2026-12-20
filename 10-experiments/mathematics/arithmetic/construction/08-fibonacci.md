# 08. Fibonacci

> Which update can generate unbounded magnitudes using two available slots once each?

## Dependencies

[Addition](05-addition-and-subtraction.md), [iteration](06-iteration-and-time.md) and the [arithmetic commitments](../arithmetic.md#commitments).

## Commitment

C5 stores two successive values and retains the newer one on each step. Form the other output by signed addition, using each input once. Use fixed signs, no constant injection and seeds $F_0=0,F_1=1$. Seek unbounded magnitudes and choose a nonnegative forward sequence for the numeral vocabulary.

A one-slot update restricted to one signed use gives only $x$ or $-x$. Two slots are minimal **under that restriction**. Allow a constant and $x+1$ grows. Allow copying and $x+x$ grows from 1. Neither requires an external source of numbers.

## Construction

Write $F_{n+2}=aF_{n+1}+bF_n$. The input rule gives exactly four candidates.

| $(a,b)$ | Initial terms | Outcome |
|---|---|---|
| $(1,1)$ | 0, 1, 1, 2, 3, 5, 8 | unbounded |
| $(1,-1)$ | 0, 1, 1, 0, −1, −1, 0, 1 | period 6 |
| $(-1,1)$ | 0, 1, −1, 2, −3, 5, −8 | unbounded in magnitude |
| $(-1,-1)$ | 0, 1, −1, 0, 1 | period 3 |

The periodic rows return to the seed pair, which fixes all subsequent terms. They respect closure and fail the growth criterion. In the first row $F_{n+2}\ge 2F_n$ for $n\ge1$. The third row equals $(-1)^{n+1}F_n$ by substitution, so it has the same magnitudes. The alternating sign matters for signed readings. Nonnegativity selects the first row.

## What this enables

[Backward extension](09-negafibonacci.md) recovers exactly the alternating sequence as $F_{-n}$. [Algebra](../../algebra/construction/01-the-self-reference-equation.md) articulates the selected update. The [prism walk count](../../../topology/construction/09-walks.md) recovers the recurrence using a separate rule about histories.
