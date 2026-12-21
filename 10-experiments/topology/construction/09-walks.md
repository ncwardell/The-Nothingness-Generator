# 09. Counting histories on the prism

> Can a runner recover a scale of growth without knowing any node weights?

## Rule

Start at any fixed node of the [prism](05-the-static-prism.md). At a step the runner may advance along a directed witness edge ($R$) or cross the matching rung ($P$). Adopt T4, which excludes immediately retracing an edge. A second crossing undoes the first, while a second advance reaches the third vertex. Thus precisely the adjacent letters $PP$ are forbidden.

Count finite histories separately even when they share an endpoint. Six vertices can support arbitrarily many histories. Recording a history requires memory beyond the present vertex.

## Construction

Let $u_n$ count histories free to cross next and $v_n$ those that just crossed. The empty history gives $(u_0,v_0)=(1,0)$. Every history may advance in exactly one way, and only a free history may cross.

$$u_{n+1}=u_n+v_n,\qquad v_{n+1}=u_n.$$

The totals for lengths $0,1,2,3,4,5$ are $1,2,3,5,8,13$. For example the three length-two histories are $RR,RP,PR$. The transition matrix has trace $1$ and determinant $-1$, hence characteristic polynomial $x^2-x-1$. Its roots sum to $1$ and multiply to $-1$. This recovers the [algebraic signature](../../mathematics/algebra/construction/01-the-self-reference-equation.md) without using node labels. Its expanding ratio describes history counts. Spatial lengths remain unspecified.

## The exact local test

With two total deterministic moves and the same no-return rule, **three surviving two-step histories at every site** are necessary and sufficient for the Fibonacci counts at every length. The result applies even to infinite sets and noninvertible moves. See the [proof and small counterexamples](../../../formal/minimum.md#count-histories).

## A link to Loshi

Read an advance as zero and a crossing as one. A history of length $n$ gives an $n$-digit binary string without adjacent ones. Read from left to right with weights $F_{n+1}$ down to $F_2$. By the [normal-form proof](../../mathematics/arithmetic/construction/10-zeckendorf-composition.md), these strings encode exactly the integers from zero through $F_{n+2}-1$ once each. For $n=3$, $PRP$ reads $101$, hence $3+1=4$, the numeral *Lo Eksah*. Assigning Fibonacci place values is the additional linguistic convention. The adjacency constraint already follows from the walk rule.

## Controls and limits

- Allow immediate return and all $2^n$ histories survive.
- Keep the rule but make both triangles rotate in the same sense. The counts are unchanged.
- Replace the triangles with matched directed cycles of any common length at least three. The same two-state recurrence survives.
- Count only distinct endpoints and the total never exceeds six on the prism.

The count detects the allowed continuations and the decision to distinguish histories. It cannot establish threefold geometry or handedness. This comparison was developed with the arithmetic result already known, so it is a constructive explanation with controls, not a blind prediction. See [cross-domain observations](../../../15-cross-domain-analysis/observations.md).
