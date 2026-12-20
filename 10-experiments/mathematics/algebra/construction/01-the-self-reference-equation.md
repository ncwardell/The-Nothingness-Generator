# 01. The Self-Reference Equation

## Commitment

A1 expresses the [C5 update](../../arithmetic/construction/08-fibonacci.md) as a linear map. Write $T(u,v)=(u+v,u)$. In a basis representing the two slots,

$$T=\begin{pmatrix}1&1\\1&0\end{pmatrix},\qquad \det(xI-T)=x^2-x-1.$$

## Construction

A direction $(x,1)$ reproduces itself up to scale exactly when $(x+1,x)=x(x,1)$. Hence $x^2=x+1$, or $x=1+1/x$. The roots are the two invariant ratios. This derives the equation from a rule whose selection is justified separately in arithmetic.

## What persists?

Define $Q(u,v)=u^2-uv-v^2$. Direct substitution gives

$$Q(u+v,u)=(u+v)^2-(u+v)u-u^2=-Q(u,v).$$

Thus two updates preserve $Q$ and every update preserves its magnitude. From $(1,0)$ the signed readings are $1,-1,1,-1,\ldots$ while the slot values grow. More generally $Q=(u-\phi v)(u-\psi v)$ by [Vieta](03-vietas-relations.md). The zero set consists of the two invariant directions.

For positive ratios $r=u/v$, the induced map is $r\mapsto1+1/r$. It stays positive. Its alternating deviations around $\phi$ differ from switching between $\phi$ and the negative root $\psi$. A signed invariant, an alternating eigenmode and a changing ratio are three different measurements of the same update.

See [the two roots](02-the-two-roots.md) and [the coefficient test](10-the-unit-coefficient.md).
