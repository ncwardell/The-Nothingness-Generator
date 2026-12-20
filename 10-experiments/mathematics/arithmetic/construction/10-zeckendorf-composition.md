# 10. Zeckendorf Composition

> **Every positive integer has a unique representation as a sum of non-consecutive Fibonacci numbers. The integers are generated as compositions of Fibonacci atoms.**

---

## Question

Fibonacci (topic 08) and NegaFibonacci (topic 09) generate an infinite set of atomic values. But many positive integers are not themselves Fibonacci numbers (4, 6, 7, 9, ...). *How are these integers admitted to the value system without violating Closure?*

## Dependencies

- [08. Fibonacci](08-fibonacci.md) — the Fibonacci sequence generates atoms.
- [05. Addition and subtraction](05-addition-and-subtraction.md) — composition is by addition.

## Commitment

Choose distinct, nonconsecutive indices starting at $F_2=1$. This is a convention for representing integers. Existence and uniqueness then follow.

## Construction

Fibonacci generates an infinite sequence of atomic values: $F(2) = 1, F(3) = 2, F(4) = 3, F(5) = 5, F(6) = 8, \ldots$ (excluding $F(0) = 0$ and $F(1) = 1$ as redundant; $F(2) = 1$ suffices).

Most positive integers are not Fibonacci numbers. To admit them without violating [Closure](../../../../03-the-grammar/01-closure.md) (no external posit), they must be generated *internally* — by composition of Fibonacci atoms via addition.

**Zeckendorf's theorem:** every positive integer has a unique representation as a sum of non-consecutive Fibonacci numbers.

Examples:

| Integer | Zeckendorf representation | Atoms used |
|---|---|---|
| 1 | $F(2)$ | $\{1\}$ |
| 2 | $F(3)$ | $\{2\}$ |
| 3 | $F(4)$ | $\{3\}$ |
| 4 | $F(4) + F(2)$ | $\{3, 1\}$ |
| 5 | $F(5)$ | $\{5\}$ |
| 6 | $F(5) + F(2)$ | $\{5, 1\}$ |
| 7 | $F(5) + F(3)$ | $\{5, 2\}$ |
| 8 | $F(6)$ | $\{8\}$ |
| 11 | $F(6) + F(4)$ | $\{8, 3\}$ |
| 12 | $F(6) + F(4) + F(2)$ | $\{8, 3, 1\}$ |
| 17 | $F(7) + F(4) + F(2)$ | $\{13, 3, 1\}$ |
| 100 | $F(11) + F(6) + F(4)$ | $\{89, 8, 3\}$ |

The "non-consecutive" constraint forces uniqueness.

Each positive integer is therefore a unique *Zeckendorf word* — a structural fingerprint of how it composes from self-referential atoms.

## Proof of the normal form

Let $S_k$ be all legal subsets of indices $2,\ldots,k$, allowing the empty subset. For $k=1$ the only sum is 0 and for $k=2$ the sums are 0 and 1. Inductively the subsets omitting $k$ give each value from 0 to $F_k-1$ once. Those including $k$ omit $k-1$ and give $F_k$ through $F_k+F_{k-1}-1=F_{k+1}-1$ once. These intervals are disjoint and cover the whole range. Unbounded growth completes the proof.

The [Loshi vocabulary](../../../language/construction/10-zeckendorf-composition.md) uses these indices. [Negative integers](11-negative-integers.md) follow by reflection.
