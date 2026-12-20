# 07. Backward Iteration

## Commitment

Under [C4](06-iteration-and-time.md), extend a sequence backwards uniquely on a state space where its update is bijective.

## Construction

For a translation by $a$ the inverse subtracts $a$. Squaring on the integers loses the sign and has no such inverse. For a two-slot addition update $(u,v)\mapsto(u+v,u)$ the previous state is recovered by $(x,y)\mapsto(y,x-y)$. Testing both compositions gives the identity.

This establishes reversibility for the [Fibonacci update](08-fibonacci.md). The physical direction of time remains a separate question.
