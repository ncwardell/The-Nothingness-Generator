import Proofs.Seam

/- A description grows by one move at a time. Its counters, sign and
depth use no graph or period. Only validation refers to a model. -/
namespace Generator.Unfold
open Persistence Reference Shared Perspective Syn
variable {X : Type} {r p : X → X}

inductive Log where
  | seed
  | advance (u : Log)
  | cross (u : Log)

namespace Log

def depth : Log → Nat
  | seed => 0
  | advance u | cross u => u.depth + 1

def sign : Log → Bool
  | seed => false
  | advance u => u.sign
  | cross u => !u.sign

def pos : Log → Nat
  | seed => 0
  | advance u => if u.sign then u.pos else u.pos + 1
  | cross u => u.pos

def neg : Log → Nat
  | seed => 0
  | advance u => if u.sign then u.neg + 1 else u.neg
  | cross u => u.neg

def gap (u v : Log) : Nat :=
  (u.pos + v.neg - (v.pos + u.neg)) + (v.pos + u.neg - (u.pos + v.neg))

def atSite (r p : X → X) (x : X) : Log → X
  | seed => x
  | advance u => r (atSite r p x u)
  | cross u => p (atSite r p x u)

theorem bounds (u : Log) :
    u.pos + u.neg ≤ u.depth ∧
    (u.sign = true ∨ 0 < u.neg → u.pos + u.neg < u.depth) := by
  induction u with
  | seed => simp [pos,neg,depth,sign]
  | advance u ih => cases e : u.sign <;> simp [pos,neg,depth,sign,e] at * <;> omega
  | cross u ih => simp only [pos,neg,depth,sign]; omega

theorem limit {d : Nat} {u v : Log} (a : u.depth ≤ d) (b : v.depth ≤ d) :
    gap u v ≤ 2*d-1 := by
  have h := bounds u
  have k := bounds v
  unfold gap
  omega

def ray (u : Log) : Nat → Log
  | 0 => u
  | n+1 => (ray u n).advance

theorem lengthRay (u : Log) (i : Nat) : (ray u i).depth = u.depth + i := by
  induction i with
  | zero => rfl
  | succ n ih => rw [ray,depth,ih,Nat.add_assoc]

theorem follow (r p : X → X) (x : X) (u : Log) (i : Nat) :
    atSite r p x (ray u i) = run r i (atSite r p x u) := by
  induction i with
  | zero => rfl
  | succ n ih => rw [ray,atSite,ih,run]

end Log
open Log

/-- A single bit of feedback at each depth on the advance-only path. -/
def Return (r : X → X) (x : X) (i : Nat) := run r i x = x

/-- The pair report compares endpoints of arbitrary recorded moves,
including comparisons across lengths. -/
def Same (r p : X → X) (x : X) (u v : Log) :=
  address p (atSite r p x u) = address p (atSite r p x v)

theorem covers (r p : X → X) (x y : X) :
    Outer r p x y ↔ ∃ u, atSite r p x u = y := by
  constructor
  · intro h
    induction h with
    | start => exact ⟨seed,rfl⟩
    | step _ ih => obtain ⟨u,rfl⟩ := ih; exact ⟨advance u,rfl⟩
    | swap _ ih => obtain ⟨u,rfl⟩ := ih; exact ⟨cross u,rfl⟩
  · rintro ⟨u,rfl⟩
    induction u with
    | seed => exact .start
    | advance _ ih => exact .step ih
    | cross _ ih => exact .swap ih

def orient (p : X → X) (b : Bool) (z : X) := if b then p z else z

section
variable (m : Syn.Model r p)
include m

theorem aligned (x : X) (u : Log) :
    run r u.neg (orient p u.sign (atSite r p x u)) = run r u.pos x := by
  induction u with
  | seed => rfl
  | cross u ih =>
    cases e : u.sign <;> simp [sign,pos,neg,atSite,orient,e,m.pair.inv] at ih ⊢ <;> exact ih
  | advance u ih =>
    cases e : u.sign <;> simp only [sign,pos,neg,atSite,orient,e,Bool.false_eq_true,
      ↓reduceIte,run] at ih ⊢
    · rw [Renewal.shift,ih]
    · rw [← Renewal.shift r,Syn.reply m,ih]

theorem advanceEq (x : X) (i j : Nat) :
    run r i x = run r j x ↔ Return r x (i-j + (j-i)) := by
  have le (a b : Nat) (h : b ≤ a) : run r a x = run r b x ↔ Return r x (a-b) := by
    have e : run r a x = run r b (run r (a-b) x) := by
      rw [← Shared.add,Nat.sub_add_cancel h]
    rw [e]
    exact ⟨Syn.cancel m b,congrArg (run r b)⟩
  rcases Nat.le_total i j with h|h
  · rw [Nat.sub_eq_zero_of_le h,Nat.zero_add,eq_comm,le _ _ h]
  · rw [Nat.sub_eq_zero_of_le h,Nat.add_zero,le _ _ h]

theorem baseEq (x : X) (u v : Log) :
    orient p u.sign (atSite r p x u) = orient p v.sign (atSite r p x v) ↔
    Return r x (gap u v) := by
  let a := orient p u.sign (atSite r p x u)
  let b := orient p v.sign (atSite r p x v)
  have inj : a = b ↔ run r (u.neg+v.neg) a = run r (u.neg+v.neg) b :=
    ⟨congrArg _,Syn.cancel m _⟩
  have ea : run r (u.neg+v.neg) a = run r (u.pos+v.neg) x := by
    dsimp [a]
    rw [Shared.add,aligned m,Shared.add]
  have eb : run r (u.neg+v.neg) b = run r (v.pos+u.neg) x := by
    dsimp [b]
    rw [Nat.add_comm u.neg,Shared.add,aligned m,Shared.add]
  rw [ea,eb,advanceEq m] at inj
  exact inj

theorem side (x : X) (u : Log) :
    Seam.Side r x (orient p u.sign (atSite r p x u)) := by
  have stable (n : Nat) (y : X) : Seam.Side r x (run r n y) ↔ Seam.Side r x y := by
    induction n with
    | zero => rfl
    | succ n ih => rw [run,Seam.sideStep m,ih]
  rw [← stable u.neg,aligned m]
  exact Or.inl ⟨_,rfl⟩

theorem pairRule (x : X) (u v : Log) :
    Same r p x u v ↔ Return r x (gap u v) := by
  let base (t : Log) := orient p t.sign (atSite r p x t)
  have addr (t : Log) : address p (atSite r p x t) = address p (base t) := by
    unfold base orient
    split
    · exact (mates m.pair _).symm
    · rfl
  unfold Same
  rw [addr u,addr v,SynQuestions.eqAddress m.pair,← baseEq m]
  refine ⟨fun h => h.resolve_right ?_,Or.inl⟩
  intro eq
  have s : Seam.Side r x (base u) := side m x u
  rw [eq,Seam.sideSwap m] at s
  exact (Seam.twoSides m (Seam.within m (side m x v))).mp (side m x v) s

theorem siteRule (x : X) (u v : Log) :
    atSite r p x u = atSite r p x v ↔ u.sign = v.sign ∧ Return r x (gap u v) := by
  rw [← baseEq m]
  generalize h : atSite r p x u = a
  generalize k : atSite r p x v = b
  unfold orient
  have inj : p a = p b ↔ a = b :=
    ⟨fun e => by simpa only [m.pair.inv] using congrArg p e,congrArg p⟩
  have diff (e : a = b) : u.sign = v.sign := by
    have t := (pairRule m x u v).mp (by unfold Same; rw [h,k,e])
    have q := (baseEq m x u v).mpr t
    rw [h,k,e] at q
    cases i : u.sign <;> cases j : v.sign <;> simp [orient,i,j,m.pair.free] at q ⊢
    exact m.pair.free b q.symm
  exact ⟨fun e => ⟨diff e,by rw [e,diff e]⟩,fun ⟨e,t⟩ => by rw [e] at t; split at t <;> simp_all⟩

end

/-- No assumed size. This is a positive observation plus its finite
negative prefix. The first return to the starting pair also suffices. -/
def First (r : X → X) (x : X) (k : Nat) :=
  0 < k ∧ Return r x k ∧ ∀ i, 0 < i → i < k → ¬ Return r x i

theorem multiples {x : X} {k : Nat} (h : First r x k) (n : Nat) :
    Return r x n ↔ k ∣ n := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases small : n < k
    · by_cases z : n = 0
      · subst n; exact ⟨fun _ => Nat.dvd_zero _,fun _ => rfl⟩
      · have pos : 0 < n := by omega
        exact ⟨fun t => (h.2.2 _ pos small t).elim, fun t => (Nat.not_le.mpr small (Nat.le_of_dvd pos t)).elim⟩
    · have hk := h.1
      have back : Return r x n ↔ Return r x (n-k) := by
        have e : run r n x = run r (n-k) x := by
          calc
            _ = run r (k+(n-k)) x := by rw [Nat.add_sub_of_le (by omega : k ≤ n)]
            _ = _ := by rw [Shared.add,show run r k x = x from h.2.1]
        exact iff_of_eq (congrArg (· = x) e)
      rw [back,ih (n-k) (by omega),Nat.dvd_iff_mod_eq_zero,Nat.dvd_iff_mod_eq_zero,
        ← Nat.mod_eq_sub_mod (by omega : n ≥ k)]

/-- This prescription takes only k and move records as inputs. Its
equivalence classes are the sites, appending a move supplies the edges. -/
def Merge (k : Nat) (u v : Log) := u.sign = v.sign ∧ k ∣ u.gap v

theorem reconstruct (m : Syn.Model r p) {x : X} {k : Nat} (h : First r x k) (u v : Log) :
    atSite r p x u = atSite r p x v ↔ Merge k u v := by
  rw [siteRule m,multiples h]; rfl

theorem historyCounts (m : Syn.Model r p) [DecidableEq X] (n : Nat) (x : X) :
    paths r p n x = fib (n+2) := by
  have distinct (z : X) := (Shared.exactly _ _ _).mp (Syn.agreement m z |>.mpr (m.sees z))
  have h : Separation.Spacing r p := by
    refine ⟨m.pair,fun z => ?_,fun z => ?_⟩
    · exact ⟨fun e => (distinct z).1 (congrArg (address p) e.symm),fun e => m.self z ⟨1,e⟩⟩
    · exact ⟨(seesIff.mp (m.sees z)).1,fun e => m.self z ⟨2,e⟩⟩
  exact Separation.counts h n x

variable {Y : Type} {s q : Y → Y}

/-- What can be compared when one may branch from the same root
and recognize repeated pairs across all paths through depth d? -/
def View (r p : X → X) (x : X) (s q : Y → Y) (y : Y) (d : Nat) :=
  ∀ u v : Log, u.depth ≤ d → v.depth ≤ d → (Same r p x u v ↔ Same s q y u v)

theorem sharp (m : Syn.Model r p) (l : Syn.Model s q) (x : X) (y : Y) (d : Nat) :
    View r p x s q y d ↔ ∀ n, n ≤ 2*d-1 → (Return r x n ↔ Return s y n) := by
  constructor
  · intro h n hn
    by_cases zero : d = 0
    · have : n = 0 := by omega
      subst n
      exact ⟨fun _ => rfl,fun _ => rfl⟩
    let i := min d n
    let j := n - i
    have le : i ≤ d := by unfold i; omega
    have lj : j+1 ≤ d := by unfold j i; omega
    have t := h (ray seed i) (ray (cross seed) j)
      (by rw [lengthRay]; change 0+i ≤ d; omega)
      (by rw [lengthRay]; change 1+j ≤ d; omega)
    unfold Same at t
    simp only [follow,atSite,meetingTime m,meetingTime l] at t
    rw [show i+j = n by unfold j i; omega] at t
    exact t
  · intro h u v hu hv
    rw [pairRule m,pairRule l]
    exact h _ (limit hu hv)

theorem identify (m : Syn.Model r p) (l : Syn.Model s q) {x : X} {y : Y} {k d : Nat}
    (first : First r x k) (seen : k ≤ 2*d-1) (same : View r p x s q y d) :
    First s y k ∧ ∀ u v, atSite r p x u = atSite r p x v ↔ atSite s q y u = atSite s q y v := by
  have h := (sharp m l x y d).mp same
  have f : First s y k := ⟨first.1,(h k seen).mp first.2.1,
    fun i pos lt t => first.2.2 i pos lt ((h i (by omega)).mpr t)⟩
  exact ⟨f,fun u v => (reconstruct m first u v).trans (reconstruct l f u v).symm⟩

/-- Site equality alone still determines the whole component, but it
costs one additional crossing to compare the two sides at a common pole. -/
def SiteView {Y : Type} (r p : X → X) (x : X) (s q : Y → Y) (y : Y) (d : Nat) :=
  ∀ u v : Log, u.depth ≤ d → v.depth ≤ d →
    (atSite r p x u = atSite r p x v ↔ atSite s q y u = atSite s q y v)

theorem siteSharp {Y : Type} {s q : Y → Y} (m : Syn.Model r p) (l : Syn.Model s q)
    (x : X) (y : Y) (d : Nat) (hd : 2 ≤ d) :
    SiteView r p x s q y d ↔ ∀ n, n ≤ 2*d-2 → (Return r x n ↔ Return s y n) := by
  constructor
  · intro h n hn
    let i := min (d-1) n
    let j := n-i
    have le : i+1 ≤ d := by unfold i; omega
    have lj : j+1 ≤ d := by unfold j i; omega
    have t := h (cross (ray seed i)) (ray (cross seed) j)
      (by rw [depth,lengthRay]; change 0+i+1 ≤ d; omega)
      (by rw [lengthRay]; change 1+j ≤ d; omega)
    have a (k : Nat) : (ray seed k).sign = false ∧
        (ray seed k).pos = k ∧ (ray seed k).neg = 0 := by
      induction k with
      | zero => exact ⟨rfl,rfl,rfl⟩
      | succ n ih => simp [Log.ray,sign,pos,neg,ih.1,ih.2.1,ih.2.2]
    have b (k : Nat) : (ray (cross seed) k).sign = true ∧
        (ray (cross seed) k).pos = 0 ∧ (ray (cross seed) k).neg = k := by
      induction k with
      | zero => exact ⟨rfl,rfl,rfl⟩
      | succ n ih => simp [Log.ray,sign,pos,neg,ih.1,ih.2.1,ih.2.2]
    simpa [siteRule m,siteRule l,gap,sign,pos,neg,(a i).1,(a i).2.1,(a i).2.2,
      (b j).1,(b j).2.1,(b j).2.2,show i+j = n by unfold j i; omega] using t
  · intro h u v hu hv
    rw [siteRule m,siteRule l]
    by_cases e : u.sign = v.sign
    · have g : gap u v ≤ 2*d-2 := by
        have a := bounds u
        have b := bounds v
        have stronger (w : Log) : 0 < w.neg → w.sign = false → w.pos + w.neg + 2 ≤ w.depth := by
          induction w with
          | seed => simp [neg]
          | advance w ih =>
            cases z : w.sign <;> simp [sign,pos,neg,depth,z] at * <;> omega
          | cross w ih =>
            have k := bounds w
            cases z : w.sign <;> simp [sign,pos,neg,depth,z] at * <;> omega
        have c := stronger u
        have f := stronger v
        unfold gap
        cases k : v.sign <;>
          simp only [k,e,Bool.false_eq_true,or_true,true_or,imp_true_iff,true_implies] at a b c f <;>
          omega
      rw [h _ g]
    · simp [e]

theorem unbounded (m : Syn.Model r p) (x : X) (free : ∀ i, 0 < i → ¬ Return r x i)
    (u v : Log) : atSite r p x u = atSite r p x v ↔
      u.sign = v.sign ∧ gap u v = 0 := by
  rw [siteRule m]
  have h : Return r x (gap u v) ↔ gap u v = 0 := by
    constructor
    · intro ret
      apply Classical.byContradiction; intro t
      exact free _ (by omega) ret
    · intro e; rw [e]; rfl
  rw [h]

/-- Only the starting pair needs to be recognizable for the one-walk test. -/
theorem oneWalk (m : Syn.Model r p) (x : X) (i : Nat) :
    Same r p x (ray seed i) seed ↔ Return r x i := by
  unfold Same
  rw [follow,atSite]
  rw [eq_comm,Perspective.onPath m.self (show Reaches r x (run r i x) from ⟨i,rfl⟩),eq_comm]
  rfl

/-- Pair comparisons needed for return n can be made on two paths
with no consecutive crossings. -/
theorem probe (m : Syn.Model r p) (x : X) (i j : Nat) :
    Same r p x (ray seed i) (ray (cross seed) j) ↔ Return r x (i+j) := by
  unfold Same
  rw [follow,follow]
  exact meetingTime m x i j

/-- One round of articulation expands a set of known sites. -/
def expand (r p : X → X) (x : X) (s : X → Prop) (z : X) :=
  z = x ∨ ∃ y, s y ∧ (z = r y ∨ z = p y)

theorem least (r p : X → X) (x : X) :
    (∀ z, expand r p x (Outer r p x) z ↔ Outer r p x z) ∧
    ∀ s, (∀ z, expand r p x s z → s z) → ∀ z, Outer r p x z → s z := by
  constructor
  · intro z
    constructor
    · rintro (rfl|⟨y,h,rfl|rfl⟩)
      · exact .start
      · exact h.step
      · exact h.swap
    · intro h
      cases h with
      | start => exact Or.inl rfl
      | step t => exact Or.inr ⟨_,t,Or.inl rfl⟩
      | swap t => exact Or.inr ⟨_,t,Or.inr rfl⟩
  · intro s h z path
    induction path with
    | start => exact h _ (Or.inl rfl)
    | step _ ih => exact h _ (Or.inr ⟨_,ih,Or.inl rfl⟩)
    | swap _ ih => exact h _ (Or.inr ⟨_,ih,Or.inr rfl⟩)

end Generator.Unfold
