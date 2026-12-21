# Forces

*The coupling structure. Strong, electromagnetic, weak, and gravitational couplings as projections of breathing-torus dynamics. The Lagrangian and gauge structure.*

---

## Dependencies

- [Spacetime](../spacetime/spacetime.md) — the breathing-torus arena.
- [Spectrum](../spectrum/spectrum.md) — depth/coupling structure for particles.
- [Mathematics experiment](../../mathematics/) — the algebraic substrate.

## Commitments

| | Hypothesis | Proposed interpretation |
|---|---|---|
| **F1** | The Lagrangian is the algebraic articulation of breathing-torus dynamics | Force couplings emerge from projections. |
| **F2** | Each force lives at a specific depth determined by which structural feature it engages | Strong at depth 3 (the witnessing triangle), EM at depth 10 (algebraic completion), gravity spans all depths. |
| **F3** | The gauge group $SU(3) \times SU(2) \times U(1)$ emerges from triangle + double-strand + Hopf-fiber structure | Target gauge group. |

## Proposed equations

| Topic | Expression |
|---|---|
| **01. The Lagrangian** *(planned)* | $L = p\dot{f} - H$ with the breathing-torus Hamiltonian |
| **02. Gauge structure** *(planned)* | $SU(3) \times SU(2) \times U(1)$ from torus structure |
| **03. Strong coupling $\alpha_s$** *(planned)* | $\alpha_s = 1/(2\phi^3 + \alpha)$ at depth 3 |
| **04. Electromagnetic coupling $\alpha$** *(planned)* | $5\pi\alpha^2 + \alpha(1 - (\phi^2 + 4)\phi^{-20}) = \phi^{-10}$ at depth 10 |
| **05. Weak mixing angle** *(planned)* | $\sin^2\theta_W = \phi/7 + \alpha^2$ |
| **06. Gravitational hierarchy** *(planned)* | $M_P / m_e = \phi^{107 + 1/(4\pi)}$ |
| **07. The bootstrap for forces** *(planned)* | Verification that forces articulate the framework's seed |

## Algebraic constraints

The existing coefficients and depths are hypotheses. Given the [Fibonacci update](../../mathematics/algebra/construction/01-the-self-reference-equation.md), $\phi^3=2\phi+1$ and $\phi^{10}=55\phi+34$. Write $x=1/(55\phi+34)$ and $b=1-(\phi+5)x^2$. The electromagnetic equation has one positive root,

$$\alpha=\frac{2x}{b+\sqrt{b^2+20\pi x}}.$$

Uniqueness follows from the opposite signs of the two roots. It holds for any positive coefficient replacing $5\pi$. For example, $6\pi$ preserves the depth and the same positive-root criterion but gives $1/\alpha\approx139.550935$. A derivation of the coefficient requires a further physical constraint.

The proposed strong and weak equations together imply

$$\frac{1}{\alpha_s}=28(\sin^2\theta_W-\alpha^2)+2+\alpha.$$

This eliminates $\phi$ using $\phi^3=2\phi+1$. It checks the mutual consistency of the formulas. A physical comparison requires definitions of the couplings, including scale, scheme and the meaning of the weak angle.

The hierarchy expression supplies $M_P/m_e$ only. A prediction for $m_W/M_P$ also needs a W mass rule. No derivation of the exponent $107+1/(4\pi)$ or of the gauge group from the stated dynamics is provided here. See the [numerical audit](../physics.md#numerical-audit).
