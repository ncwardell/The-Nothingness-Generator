import Std

/- Arithmetic checks of explicit readings of SP1 and interval
exclusions for SP3. No measured constants enter the recurrence. -/
namespace Generator.Spectrum

def u (k : Nat) : Nat → Nat
  | 0 => 0
  | 1 => 1
  | n+2 => k * u k (n+1) + u k n

/-- Allowing the parameter itself as a term makes the set unbounded. -/
theorem unbounded (b : Nat) : ∃ k l, 1 ≤ k ∧ k < l ∧ b < l ∧
    u k 3 = l ∧ u l 2 = l := by
  let k := b+1
  have h : k ≤ k*k := by simpa using Nat.mul_le_mul_right k (show 1 ≤ k by omega)
  exact ⟨k,k*k+1,by omega,by omega,by omega,by simp [u],by simp [u]⟩

theorem grows {k : Nat} (hk : 1 ≤ k) (n : Nat) : u k n ≤ u k (n+1) := by
  cases n with
  | zero => exact Nat.zero_le _
  | succ i =>
    rw [u]
    have h := Nat.mul_le_mul_right (u k (i+1)) hk
    rw [Nat.one_mul] at h
    omega

theorem parameter {k l : Nat} (h : k ≤ l) (n : Nat) : u k n ≤ u l n := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    match n with
    | 0 | 1 => exact Nat.le_refl _
    | n+2 =>
      rw [u,u]
      exact Nat.add_le_add (Nat.mul_le_mul h (ih (n+1) (by omega))) (ih n (by omega))

/-- Matching at a common index cannot produce a new shared value. -/
theorem synchronous {k l : Nat} (h : k < l) (n : Nat) :
    u k (n+2) < u l (n+2) := by
  have pos : 0 < u l (n+1) := by
    induction n with
    | zero => exact Nat.zero_lt_one
    | succ n ih => exact Nat.lt_of_lt_of_le ih (grows (by omega) _)
  rw [u,u]
  exact Nat.add_lt_add_of_lt_of_le
    (Nat.lt_of_le_of_lt (Nat.mul_le_mul_left k (parameter (Nat.le_of_lt h) _))
      (Nat.mul_lt_mul_of_pos_right h pos)) (parameter (Nat.le_of_lt h) n)

def Internal (z : Nat) := ∃ k l i j : Nat, 1 ≤ k ∧ k < l ∧ 3 ≤ i ∧ 3 ≤ j ∧
  u k i = z ∧ u l j = z

private theorem small {k i : Nat} (hk : 1 ≤ k) (hi : 3 ≤ i) (h : u k i ≤ 34) :
    k < 6 ∧ i < 10 := by
  have up (a : Nat) (ha : 1 ≤ a) {m n : Nat} (le : m ≤ n) : u a m ≤ u a n := by
    induction le with
    | refl => exact Nat.le_refl _
    | step _ ih => exact Nat.le_trans ih (grows ha _)
  constructor
  · apply Nat.lt_of_not_ge; intro e
    exact (by decide : ¬ u 6 3 ≤ 34)
      (Nat.le_trans (parameter e 3) (Nat.le_trans (up _ hk hi) h))
  · apply Nat.lt_of_not_ge; intro e
    exact (by decide : ¬ u 1 10 ≤ 34)
      (Nat.le_trans (parameter hk 10) (Nat.le_trans (up _ hk e) h))

set_option maxHeartbeats 2000000 in
private theorem finiteCheck : ∀ k l : Fin 6, 1 ≤ k.val → k.val < l.val →
    ∀ i j : Fin 10, 3 ≤ i.val → 3 ≤ j.val → u k i = u l j → u k i = 5 := by
  decide

/-- No bound on parameters or indices. The cutoff is on the value only. -/
theorem internalThrough34 (z : Nat) (h : z ≤ 34) : Internal z ↔ z = 5 := by
  constructor
  · rintro ⟨k,l,i,j,hk,hl,hi,hj,a,b⟩
    obtain ⟨bk,bi⟩ := small hk hi (a ▸ h : u k i ≤ 34)
    obtain ⟨bl,bj⟩ := small (show 1 ≤ l by omega) hj (b ▸ h : u l j ≤ 34)
    exact a.symm.trans (finiteCheck ⟨k,bk⟩ ⟨l,bl⟩ hk hl ⟨i,bi⟩ ⟨j,bj⟩ hi hj (a.trans b.symm))
  · rintro rfl
    exact ⟨1,2,5,3,by decide,by decide,by decide,by decide,by decide,by decide⟩

/- Enclosures scaled by S = 10^8. The input boxes for phi and
beta = alpha*(1+4*alpha) are checked separately in checks/verify.py.
For nonnegative d, phi^d follows the same addition rule as Fibonacci.
Negative d has 0 < phi^d ≤ phi-1. -/
def power (t : Nat) : Nat → Nat
  | 0 => 100000000
  | 1 => t
  | n+2 => power t (n+1) + power t n

def lo (d : Int) : Int := if d < 0 then 0 else power 161803398 d.toNat
def hi (d : Int) : Int := if d < 0 then 61803399 else power 161803399 d.toNat

/-- Reducing powers via x² = x+1 fixes the two coefficients at every
positive depth. The scale of the unit in 'power' is 10^8. -/
theorem reduction (t n : Nat) :
    power t (n+1) = t * u 1 (n+1) + 100000000 * u 1 n := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    match n with
    | 0 => simp [power,u]
    | 1 => simp [power,u]
    | j+2 =>
      have a := ih (j+1) (by omega)
      have b := ih j (by omega)
      rw [power,a,b]
      have f (m : Nat) : u 1 (m+2) = u 1 (m+1) + u 1 m := by rw [u,Nat.one_mul]
      rw [f (j+1),Nat.mul_add t,f j, Nat.mul_add 100000000]
      omega

theorem forceDepths :
    (u 1 3, u 1 2) = (2,1) ∧ (u 1 10, u 1 9) = (55,34) := by decide

private theorem mono (t : Nat) (ht : 100000000 ≤ t) {a b : Nat} (h : a ≤ b) :
    power t a ≤ power t b := by
  induction h with
  | refl => exact Nat.le_refl _
  | @step b _ ih =>
    apply Nat.le_trans ih
    cases b with
    | zero => exact ht
    | succ i => change power t (i+1) ≤ power t (i+1) + power t i; omega

private theorem lowMono {a b : Int} (h : a ≤ b) : lo a ≤ lo b := by
  unfold lo
  split <;> split
  all_goals first | omega | exact Int.ofNat_le.mpr (mono _ (by decide) (by omega))

private theorem highMono {a b : Int} (h : a ≤ b) : hi a ≤ hi b := by
  have t := mono 161803399 (by decide) (Nat.zero_le b.toNat)
  change 100000000 ≤ power 161803399 b.toNat at t
  unfold hi
  split <;> split
  all_goals first | omega | exact Int.ofNat_le.mpr (mono _ (by decide) (by omega))

/-- Necessary for the unrounded mass ratio to lie in [L/1000,U/1000].
c is the signed integer sigma*C. Bound the denominator outward. -/
def possible (d c L U : Int) :=
  L * (100000000 - max (c*751034) (c*751036)) ≤ 1000 * hi d ∧
  1000 * lo d ≤ U * (100000000 - min (c*751034) (c*751036))

theorem positive (c : Int) (h : c ≤ 34) :
    0 < 100000000 - max (c*751034) (c*751036) := by omega

theorem electron (d c : Int) (a : -34 ≤ c) (b : c ≤ 34)
    (h : possible d c 1000 1000) : d = 0 ∧ c = 0 := by
  unfold possible at h
  have e : d = 0 := by
    rcases Int.lt_trichotomy d 0 with t|t|t
    · have k : hi d ≤ 61803399 := highMono (b := -1) (by omega)
      omega
    · exact t
    · have k : 161803398 ≤ lo d := lowMono (a := 1) (by omega)
      omega
  subst d
  rw [show hi 0 = 100000000 by decide,show lo 0 = 100000000 by decide] at h
  omega

theorem gap11 (d c : Int) (a : -34 ≤ c) (b : c ≤ 34) :
    ¬ possible d c 205169 206769 := by
  unfold possible
  rcases Int.lt_trichotomy d 11 with t|t|t
  · have k := highMono (a := d) (b := 10) (by omega)
    have w : hi 10 < 12300000000 := by decide
    omega
  · subst d
    have v : lo 11 = 19900502422 := by decide
    have w : hi 11 = 19900502511 := by decide
    omega
  · have k := lowMono (a := 12) (b := d) (by omega)
    have w : 32100000000 < lo 12 := by decide
    omega

theorem gap17 (d c : Int) (a : -34 ≤ c) (b : c ≤ 34) :
    ¬ possible d c 3466852 3492314 := by
  unfold possible
  rcases Int.lt_trichotomy d 17 with t|t|t
  · have k := highMono (a := d) (b := 16) (by omega)
    have w : hi 16 < 220800000000 := by decide
    omega
  · subst d
    have v : lo 17 = 357100026606 := by decide
    have w : hi 17 = 357100028203 := by decide
    omega
  · have k := lowMono (a := 18) (b := d) (by omega)
    have w : 577700000000 < lo 18 := by decide
    omega

end Generator.Spectrum
