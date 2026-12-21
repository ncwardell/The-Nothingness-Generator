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

The module dependencies are as follows.

- **Vacuum** uses [dynamics](../dynamics/dynamics.md) to distinguish production, registration and persistence.
- **Spacetime** depends only on math+algebra. Provides the arena.
- **Spectrum** depends on spacetime. Provides what inhabits the arena.
- The proposed **Forces** interpretation draws on spacetime and spectrum. For the numerical calculation the electromagnetic equation is solved first and supplies an input to the spectrum.

Future subdomains (cosmology, thermodynamics, quantum mechanics articulated explicitly, etc.) can import any combination of these.

## Top-level commitments

In addition to each subdomain's specific commitments, physics overall commits to:

| | Commitment | Forces |
|---|---|---|
| **P0** | The framework's seed articulates *observable* structure (not merely abstract mathematical structure) | Numerical predictions are testable against measurement; the lens is empirical. |

This commitment makes physics a *test* lens rather than a *foundational* lens: it claims the framework articulates real reality, not just internal coherent structure.

## Numerical audit

The [force equations](forces/forces.md) supply their own positive $\alpha$. The [spectrum](spectrum/spectrum.md) uses that value and the existing muon assignment. No measured constants enter this calculation. The formulas predate this check, so reproducing them does not establish that their original selection was independent of data.

| Quantity | Equation output | [CODATA 2022](https://physics.nist.gov/cuu/Constants/Table/allascii.txt) | Difference |
|---|---:|---:|---:|
| $1/\alpha$ | 137.036175688 | 137.035999177(21) | +1.29 ppm |
| $m_\mu/m_e$ | 206.769582641 | 206.7682827(46) | +6.29 ppm |
| $M_P/m_e$ | $2.38950649\times10^{22}$ | $2.389222(26)\times10^{22}$ | +119 ppm |

Parentheses give standard uncertainties in the final digits. The last reference divides the unreduced Planck mass by the electron mass, with uncertainty dominated by the Planck mass. All three discrepancies exceed the corresponding reference uncertainties. The model specifies no error budget.

The discrete mass rule also excludes the reference tau ratio $3477.23(23)$ and the earlier draft value 3477.28. Neither can be obtained for any integer depth and signed integer coupling of magnitude at most 34. The earlier $m_W/M_P$ entry has no W mass equation in this module.

The remaining formulas give $\alpha_s=0.1179324095$ and $\sin^2\theta_W=0.2312009639$. Comparison awaits a scale and convention for each observable. The [arithmetic checks](../../checks/verify.py) reproduce the outputs independently of this table. A test of predictive power still requires an independently fixed assignment rule and withheld observations.

## Status

Initial port in progress.

- **Vacuum** — Topics 01–04 compare proposed witness roles with physical observables. Quantitative bootstrap open.
- **Spacetime** — Phase I in progress. Topic 01 (the breathing torus) articulated. Topics 02–03 planned.
- **Spectrum** — recurrence and mass constraints checked. Particle assignments remain open.
- **Forces** — equations evaluated. Physical derivations remain open.

## What the physics-level bootstrap looks like

A physics bootstrap would need to recover the proposed balance and witness relations from the four subdomains while recording each input used to construct them.

This will be a topic file at the physics top level once the subdomains are complete.
