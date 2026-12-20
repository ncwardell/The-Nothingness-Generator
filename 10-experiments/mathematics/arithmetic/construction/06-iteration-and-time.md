# 06. Iteration and Time

## Commitment

C4 admits repeated application of a map $f:S\to S$ to its own outputs. [Internality](../../../../01-postulates/internality.md) locates the operation and its operands. The type condition supplies the right to compose them. An internal measurement returning a number need not accept a number as its next input.

## Construction

Set $f^0(x)=x$ and $f^{n+1}(x)=f(f^n(x))$. The index counts applications. It records a sequence even when the state returns to an earlier value. A state alone need not reveal the count. To interpret the index as elapsed physical time a lens must supply a clock and a relation between updates and readings.

## Multiplication and division as second-order operations

Applying $x\mapsto x+a$ to zero $n$ times produces $na$ for natural $n$. Extend to negative multipliers by additive inversion. Division asks for a solution of $bq=a$. Over the integers an exact quotient need not exist. Repeated subtraction with a remainder implements one algorithm for positive integer division. [Rationals](13-rationals.md) admit exact quotients for nonzero denominators.

[Backward iteration](07-backward-iteration.md) concerns the inverse of a particular update.
