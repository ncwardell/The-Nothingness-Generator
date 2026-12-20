# 10. The Unit Coefficient

## Question

Which part of the construction fixes the unit coefficient?

## Construction

Consider $T_k(u,v)=(ku+v,u)$ over the reals. The characteristic equation $x^2-kx-1=0$ gives $r_1+r_2=k$ and $r_1r_2=-1$. Applying the [degenerate triple](04-the-degenerate-triple.md) as a specific test gives

$$r_1r_2+(r_1+r_2)=k-1.$$

Thus the sum and product balance one another exactly when $k=1$. This is a uniqueness theorem for that particular combination. General compensation would also allow the two balances $r_1+r_2-k=0$ and $r_1r_2+1=0$ for every $k$.

## A competing explanation

Even the alternating invariant extends to $Q_k(u,v)=u^2-kuv-v^2$, since $Q_k(T_k(u,v))=-Q_k(u,v)$. At $k=2$ the invariant survives while the triple has residual 1. Alternation alone cannot select the unit.

In [arithmetic](../../arithmetic/construction/08-fibonacci.md) unit multiplicity comes from using each slot once. [Walk counting](../../../topology/construction/09-walks.md) gives another reason for unit multiplicity within the prism model. The stronger claim that every lens must require this exact balance remains open.
