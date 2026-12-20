# Physics

*The generator articulating itself through the lens of fundamental physics. A test-lens experiment composed of portable subdomains. Does the framework articulate the observable structure of reality?*

---

## What this module is

Physics is a **test-lens experiment** ([see foundational vs test lenses](../README.md#foundational-lenses-vs-test-lenses)). It tests whether the framework articulates the observable structure of physics — fundamental constants, particle masses, force coupling structures — under the framework's discipline.

Like [mathematics](../mathematics/), physics has multiple subdomains, each portable as its own module. Each subdomain has its own substrate, articulation, commitments, and bootstrap.

This file is the **top-level overview**. Each subdomain has its own module file and atomic topic chain in its own subfolder.

## Dependencies

- [Postulates](../../01-postulates/), [grammar](../../03-the-grammar/), [the process](../../02-the-process/) — the framework's foundation.
- [Mathematics experiment](../mathematics/) — the canonical algebraic template. Physics imports the algebra package directly.

## Subdomains

Each subdomain is portable: other subdomains import it via its module file.

| Subdomain | Module file | What it articulates |
|---|---|---|
| **Vacuum** | [vacuum.md](vacuum/vacuum.md) | Balance, distinguishability and the physical conditions for pair production |
| **Spacetime** | [`spacetime/spacetime.md`](spacetime/spacetime.md) | The arena: breathing torus + dynamics + spin |
| **Spectrum** | [`spectrum/spectrum.md`](spectrum/spectrum.md) | Particle structure: meeting points, depth/coupling, mass equation |
| **Forces** | [`forces/forces.md`](forces/forces.md) | Coupling structure: Lagrangian, gauge group, force couplings |

The natural dependency chain:

- **Vacuum** uses [dynamics](../dynamics/dynamics.md) to distinguish production, registration and persistence.
- **Spacetime** depends only on math+algebra. Provides the arena.
- **Spectrum** depends on spacetime. Provides what inhabits the arena.
- **Forces** depends on spacetime and spectrum. Provides how things interact.

Future subdomains (cosmology, thermodynamics, quantum mechanics articulated explicitly, etc.) can import any combination of these.

## Top-level commitments

In addition to each subdomain's specific commitments, physics overall commits to:

| | Commitment | Forces |
|---|---|---|
| **P0** | The framework's seed articulates *observable* structure (not merely abstract mathematical structure) | Numerical predictions are testable against measurement; the lens is empirical. |

This commitment makes physics a *test* lens rather than a *foundational* lens: it claims the framework articulates real reality, not just internal coherent structure.

## Honest assessment

P0 makes the mappings answerable to observation. Each subdomain must still choose and justify its assignments. The following are inherited numerical comparisons with rounded reference values. The relative discrepancies are computed from the displayed numbers. They do not account for uncertainty, parameter selection, alternative fits or the energy scale and scheme of a coupling. Treat these as research targets pending a reproducible derivation and independent data check.

| Quantity | Model value | Reference in earlier draft | Relative discrepancy |
|---|---|---|---|
| $1/\alpha$ | 137.0362 | 137.036 | $1.46 \times 10^{-4}\%$ |
| $\sin^2\theta_W$ | 0.23120 | 0.23121 | $0.004\%$ |
| $\alpha_s$ | 0.11793 | 0.1179 | $0.03\%$ |
| $m_\mu/m_e$ | 206.7696 | 206.7683 | $6.29 \times 10^{-4}\%$ |
| $m_\tau/m_e$ | 3477.28 | 3477.23 | $1.44 \times 10^{-3}\%$ |
| $m_W/M_P$ | $7.0 \times 10^{-18}$ | $6.6 \times 10^{-18}$ | $6\%$ |

For each future comparison, freeze the formula and fitted inputs, specify the observable and reference, and report results on withheld cases including misses. A [vacuum witness criterion](vacuum/construction/03-pair-production-and-the-third-body.md) likewise needs a case that could distinguish its predictions from ordinary kinematics.

## Status

Initial port in progress.

- **Vacuum** — Topics 01–04 compare proposed witness roles with physical observables. Quantitative bootstrap open.
- **Spacetime** — Phase I in progress. Topic 01 (the breathing torus) articulated. Topics 02–03 planned.
- **Spectrum** — module file in place. Topics planned.
- **Forces** — module file in place. Topics planned.

## What the physics-level bootstrap looks like

A physics bootstrap would need to recover the proposed balance and witness relations from the four subdomains while recording each input used to construct them.

This will be a topic file at the physics top level once the subdomains are complete.
