# Spectrum

This [physics](../physics.md) model proposes three links between the [two-slot recurrence](../../mathematics/algebra/construction/10-the-unit-coefficient.md) and particle masses. The [spacetime model](../spacetime/spacetime.md) supplies no rule assigning a particular particle to a depth.

| Hypothesis | Input |
|---|---|
| SP1 | Shared values of metallic recurrences select couplings. The proposed set is $\{1,2,3,5,29,34\}$. |
| SP2 | Each particle receives a depth $d$, coupling $C$ and sign $\sigma$. The proposed muon assignment is $(11,5,+1)$. |
| SP3 | $M_{d,c}=m/m_e=\phi^d/(1-c\beta)$, where $c=\sigma C$ and $\beta=\alpha(1+4\alpha)$. |

## Which values coincide?

For positive integers $k$, take $U_k(0)=0$, $U_k(1)=1$ and $U_k(n+2)=kU_k(n+1)+U_k(n)$. Its characteristic equation is $x^2=kx+1$. The meaning of a coincidence matters.

| Comparison between distinct parameters | Result |
|---|---|
| Same index | After indices 0 and 1, the values are strictly increasing in $k$. |
| Different indices allowed | Infinitely many coincidences occur because $U_k(3)=k^2+1=U_{k^2+1}(2)$. |
| Both indices at least 3, excluding the seeds and $U_k(2)=k$ | The only shared value through 34 is $U_1(5)=U_2(3)=5$. |

The last result covers all positive parameters and all later indices. For values at most 34, monotonicity and $U_6(3)=37$, $U_1(10)=55$ reduce the check to $1\le k\le5$ and $3\le n\le9$. The restriction on indices is a choice. None of these readings gives SP1's six values or assigns 5 to a particular particle.

## Mass constraints

At fixed signed coupling, $\phi^2=\phi+1$ gives $M_{d+2,c}=M_{d+1,c}+M_{d,c}$. The two signs at a fixed depth also satisfy

$$\frac{1}{M_{d,c}}+\frac{1}{M_{d,-c}}=2\phi^{-d}.$$

These identities hold wherever the masses are defined. A fourth generation would require an independent rule selecting which states exist.

For a test of the discrete model take **every integer depth** and **every integer $-34\le c\le34$**, including zero. This widens the proposed couplings. Use the positive [electromagnetic root](../forces/forces.md#algebraic-constraints) throughout. An electron described by SP3 itself requires $(d,c)=(0,0)$ to obtain $M=1$. Otherwise the electron serves only as an external unit.

| Excluded interval for $m/m_e$ | Adjacent signed couplings that bound the gap |
|---|---|
| $[205.169,206.769]$ | 4 and 5 at depth 11 |
| $[3466.852,3492.314]$ | −4 and −3 at depth 17 |

For each depth the denominator is positive and the ratio increases with $c$. The intervals round inward between adjacent outputs. Bounds at the preceding and following depths exclude every other integer depth by monotonicity. The [reference comparison](../physics.md#numerical-audit) tests these exclusions. Fractional assignments or a different mass equation would change the hypothesis.

### Verification

[Exact rational checks](../../../checks/verify.py) bound $\phi$ between 1.61803398 and 1.61803399 and $\beta$ between 0.00751034 and 0.00751036. They bracket the electromagnetic root by opposite polynomial signs using bounds on $\pi$ from Machin's identity. [Lean](../../../formal/Proofs/Spectrum.lean) checks the recurrence results and the integer inequalities for these enclosures. With scale $S=10^8$, bounds on $S\phi^d$ propagate by Fibonacci addition. For $d<0$, use $0<\phi^d\le\phi-1$. The mass check cross-multiplies by the positive denominator, with endpoints expressed in thousandths. It uses no measured masses.
