# 06. Linear Equations

## Construction

Under [A2](../algebra.md#commitments), $ax+b=0$ over a field has the unique solution $x=-b/a$ for $a\ne0$. Over integers this only works if $a$ divides $b$. When $a=0$, all values solve the equation for $b=0$ and none do otherwise.

A linear update $x\mapsto ax+b$ can reference its own previous value. The degree of a polynomial alone cannot decide whether a construction is self-referential. [Topic 01](01-the-self-reference-equation.md) has degree two because of its particular state update. See [general polynomials](07-general-polynomials.md).
