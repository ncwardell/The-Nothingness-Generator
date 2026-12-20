# Arithmetic

*The substrate of mathematical articulation: values, operations, and integer generation through self-referential dynamics.*

---

## What this module is

Arithmetic is a subdomain of the [mathematics experiment](../mathematics.md). It is the lens that articulates the *specific* values and operations of mathematics: the polar pair, zero, addition/subtraction, multiplication/division, the integers via Fibonacci+Zeckendorf.

This file is the **module overview**. The atomic step-by-step articulation lives in [`construction/`](construction/).

## What arithmetic does and does not do

**What arithmetic generates:**

- The polar pair $\{1, -1\}$ and zero.
- Operations $+, -, \cdot, /$.
- The Fibonacci sequence.
- The integers $\mathbb{Z}$ via Zeckendorf composition + polar reflection.

**What arithmetic alone does *not* do:**

- It does not bootstrap. Pure arithmetic is the substrate of mathematical structure; it produces specific values and computations. The bootstrap requires articulating relations among arithmetic structures algebraically — that is the role of the [algebra subdomain](../algebra/algebra.md).

This distinction matters. Standard usage often blends arithmetic and algebra; here they are separated to make the boundary visible. Arithmetic provides the substrate; algebra articulates the structure.

## Dependencies

- [Postulates](../../../01-postulates/), [standing properties](../../../03-the-grammar/), [the process](../../../02-the-process/) — the framework's foundation.

## Commitments

| Rule | What the lens admits | What follows |
|---|---|---|
| C1 | One cut, with no finer register | Two aggregate roles |
| C2 | A signed unit for a nonzero cut | Its additive inverse |
| C3 | Addition in a commutative group with a unit of infinite additive order | Integer multiples and subtraction |
| C4 | Reuse of compatible outputs and indexing of repeated updates | Iteration, with backward extension for invertible maps |
| C5 | A homogeneous two-slot update using each slot once with a sign, seeds 0 and 1, unbounded magnitude and nonnegative forward terms | The Fibonacci update |

C1 specifies resolution. C3 describes the mathematical realization and permits $1+1$. C5 governs which expressions count as a single elementary update. [Topic 08](construction/08-fibonacci.md) proves the selection and tests alternatives. [Topic 10](construction/10-zeckendorf-composition.md) gives a canonical representation of positive integers. The later extension to rationals requires exact division by nonzero integers.

## What arithmetic produces

| Phase | Topics | Generates |
|---|---|---|
| **I — Forced primitives** | 01–03 | $\{E, -E\}$, value $0$, negation map $\nu$ |
| **II — Operations** | 04–07 | Labels $\{1, -1, 0\}$; $+, -, \cdot, /$; iteration in both directions |
| **III — Self-referential generation** | 08–11 | Fibonacci, NegaFibonacci, Zeckendorf-composed positives, polar-reflected negatives — $\mathbb{Z}$ |
| **IV — Forced extensions** | 12–14 | Order, rationals $\mathbb{Q}$, powers |

After Phase IV, arithmetic is substantially complete as a substrate. The articulation of structural relations among these (the bootstrap) lives in [algebra](../algebra/algebra.md).

## The chain

### Phase I — Forced primitives

- **[01. Polar bisection](construction/01-polar-bisection.md)** — the polar pair $\{E, -E\}$
- **[02. Zero](construction/02-zero.md)** — the value of the polar sum
- **[03. The polar relation](construction/03-the-polar-relation.md)** — the negation map

### Phase II — Operations

- **[04. Labeling the pair](construction/04-labeling-the-pair.md)** — "1", "−1"
- **[05. Addition and subtraction](construction/05-addition-and-subtraction.md)** — additive operations
- **[06. Iteration and time](construction/06-iteration-and-time.md)** — multiplication and division as second-order
- **[07. Backward iteration](construction/07-backward-iteration.md)** — inverse updates where defined

### Phase III — Self-referential generation of integers

- **[08. Fibonacci](construction/08-fibonacci.md)** — the self-referential dynamic recurrence, selected within C5
- **[09. NegaFibonacci](construction/09-negafibonacci.md)** — Fibonacci's polar partner via backward iteration
- **[10. Zeckendorf composition](construction/10-zeckendorf-composition.md)** — every positive integer as a unique sum of non-consecutive Fibonacci atoms
- **[11. Negative integers](construction/11-negative-integers.md)** — $\mathbb{Z}$ closed under polarity

### Phase IV — Forced extensions

- **[12. Order](construction/12-order.md)** — comparison via sign + subtraction
- **[13. Rationals](construction/13-rationals.md)** — $\mathbb{Q}$ from division (Closure forces extension)
- **[14. Powers](construction/14-powers.md)** — iterated multiplication (and roots as polar partner)

## Why use Fibonacci and Zeckendorf?

The successor $x\mapsto x+1$ is internally available once the unit and addition are present. Fibonacci serves a different purpose. A two-slot update carries its own previous state, yielding a ratio dynamic and an alphabet for the [language lens](../../language/language.md).

## Importing this module

Subdomains that build on arithmetic reference this file. Arithmetic provides:

- Values: $\mathbb{Z}$ (integers).
- Operations: $+, -, \cdot, /$.
- Dynamic generators: Fibonacci.
- Composition: Zeckendorf.

The most immediate subdomain that imports arithmetic is **[algebra](../algebra/algebra.md)**, which articulates the algebraic structure of the relations among arithmetic objects.

## Status

Phases I–III complete. Arithmetic is complete as a substrate. The bootstrap of the combined arithmetic+algebra package lives in [algebra](../algebra/algebra.md).
