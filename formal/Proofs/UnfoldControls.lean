import Proofs.Unfold

/- Build alternatives to the open chain at every finite observation depth. -/
namespace Generator.Unfold.Ring
open Persistence Shared Shared.Controls Syn
variable {k : Nat}

abbrev Site (k : Nat) := Fin k × Bool

def next (i : Fin k) : Fin k :=
  if h : i.val+1 < k then ⟨i.val+1,h⟩ else ⟨0,by omega⟩

def prev (i : Fin k) : Fin k :=
  if i.val = 0 then ⟨k-1,by have := i.isLt; omega⟩ else ⟨i.val-1,by omega⟩

def advance (x : Site k) : Site k :=
  (if x.2 then next x.1 else prev x.1,x.2)

def mate (x : Site k) : Site k := (x.1,!x.2)

def origin (h : 3 ≤ k) : Site k := (⟨0,by omega⟩,true)

theorem opposite (i : Fin k) : prev (next i) = i ∧ next (prev i) = i := by
  have := i.isLt
  constructor <;> apply Fin.ext <;> unfold next prev <;> split <;> simp at * <;> try split
  all_goals simp_all <;> omega

theorem distinct (h : 3 ≤ k) (i : Fin k) :
    next (next i) ≠ i ∧ next (next i) ≠ next i ∧
    prev (prev i) ≠ i ∧ prev (prev i) ≠ prev i := by
  have a : ∀ j : Fin k, next j ≠ j ∧ prev j ≠ j := by
    intro j
    constructor <;> intro e <;> have t := congrArg Fin.val e
    · unfold next at t; split at t <;> simp at t <;> omega
    · unfold prev at t; split at t <;> simp at t <;> omega
  have b : next i ≠ prev i := by
    intro e
    have t := congrArg Fin.val e
    unfold next prev at t
    split at t <;> split at t <;> simp at t <;> omega
  refine ⟨?_,(a _).1,?_,(a _).2⟩
  · intro e; exact b ((opposite (next i)).1.symm.trans (congrArg prev e))
  · intro e; exact b ((congrArg next e.symm).trans (opposite (prev i)).2)

theorem model (h : 3 ≤ k) : Syn.Model (advance (k := k)) mate := by
  refine ⟨⟨?_,?_⟩,?_,?_,?_⟩
  · rintro ⟨i,b⟩; cases b <;> rfl
  · rintro ⟨i,b⟩; cases b <;> simp [mate]
  · rintro x ⟨n,e⟩
    have keep (j : Nat) : (run advance j x).2 = x.2 := by
      induction j with
      | zero => rfl
      | succ j ih => exact ih
    have t := keep n
    rw [e] at t
    cases b : x.2 <;> simp [mate,b] at t
  · rintro ⟨i,b⟩
    apply seesIff.mpr
    obtain ⟨a,c,d,e⟩ := distinct h i
    cases b <;> simp [advance,a,c,d,e]
  · rintro ⟨i,b⟩
    right; right
    cases b <;> simp [advance,mate,(opposite i).1,(opposite i).2]

theorem beforeReturn (h : 3 ≤ k) (n : Nat) (lt : n < k) :
    run advance n (origin h) = (⟨n,lt⟩,true) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [run,ih (by omega)]
    simp [advance,next,lt]

theorem first (h : 3 ≤ k) : First advance (origin h) k := by
  refine ⟨by omega,?_,?_⟩
  · unfold Return
    have e : k = (k-1)+1 := by omega
    calc
      _ = run advance (k-1+1) (origin h) := congrArg (fun n => run advance n (origin h)) e
      _ = _ := by rw [run,beforeReturn h _ (by omega)]; simp [advance,next,origin,← e]
  · intro i pos lt t
    unfold Return at t
    rw [beforeReturn h i lt] at t
    have e := congrArg (fun z : Site k => z.1.val) t
    exact (Nat.ne_of_gt pos) e

theorem chain (i : Nat) (h : 0 < i) : ¬ Return move ((0,true) : Line) i := by
  unfold Return
  rw [lineRun]
  simp; omega

/-- Through depth d, the entire pair report on a k-ring is identical
to that on the line precisely before the two probes can meet. -/
theorem threshold (h : 3 ≤ k) (d : Nat) :
    View advance mate (origin h) move flip (0,true) d ↔ 2*d-1 < k := by
  rw [sharp (model h) lineModel]
  constructor
  · intro t
    apply Nat.lt_of_not_ge
    exact fun le => chain k (first h).1 ((t k le).mp (first h).2.1)
  · intro lt i hi
    by_cases e : i = 0
    · subst i; exact ⟨fun _ => rfl,fun _ => rfl⟩
    · exact ⟨fun t => ((first h).2.2 i (by omega) (by omega) t).elim,
        fun t => (chain i (by omega) t).elim⟩

theorem noDeadline (d : Nat) :
    ∃ k, ∃ h : 3 ≤ k, First advance (origin h) k ∧
      View advance mate (origin h) move flip (0,true) d :=
  ⟨2*d+3,by omega,first _,(threshold _ d).mpr (by omega)⟩

theorem allSites (h : 3 ≤ k) (z : Site k) : Outer advance mate (origin h) z := by
  rcases z with ⟨i,b⟩
  have t : Outer advance mate (origin h) (i,true) := by
    apply (covers ..).mpr
    exact ⟨Log.ray .seed i.val,by rw [Log.follow]; exact beforeReturn h i.val i.isLt⟩
  cases b
  · exact t.swap
  · exact t

theorem allLine (z : Line) : Outer move flip (0,true) z := by
  rcases z with ⟨i,b⟩
  have t : Outer move flip (0,true) (i,true) := by
    by_cases a : 0 ≤ i
    · apply (covers ..).mpr
      refine ⟨Log.ray .seed i.toNat,?_⟩
      rw [Log.follow,Log.atSite,lineRun]
      simp [Int.toNat_of_nonneg a]
    · have u : Outer move flip (0,true) (i,false) := by
        apply (covers ..).mpr
        refine ⟨Log.ray (.cross .seed) (-i).toNat,?_⟩
        rw [Log.follow,Log.atSite,Log.atSite]
        change run move _ (0,false) = _
        rw [lineRun]
        simp; omega
      exact u.swap
  cases b
  · exact t.swap
  · exact t

end Generator.Unfold.Ring

namespace Generator.Unfold
open Persistence Shared Shared.Controls Syn Log
variable {X Y : Type} {r p : X → X} {s q : Y → Y}

/-- A rooted isomorphism onto the part accessible from x. The domain Y
is built independently. Both edges are preserved at every site. -/
structure Copy (r p : X → X) (x : X) (s q : Y → Y) (y : Y) (f : Y → X) : Prop where
  root : f y = x
  step : ∀ a, f (s a) = r (f a)
  swap : ∀ a, f (q a) = p (f a)
  inj : ∀ a b, f a = f b → a = b
  image : ∀ z, Outer r p x z ↔ ∃ a, f a = z

theorem assemble {x : X} {y : Y} (all : ∀ a, Outer s q y a)
    (same : ∀ u v, atSite r p x u = atSite r p x v ↔ atSite s q y u = atSite s q y v) :
    ∃ f, Copy r p x s q y f := by
  have rep (a : Y) := (covers ..).mp (all a)
  let path (a : Y) := Classical.choose (rep a)
  have spec (a : Y) : atSite s q y (path a) = a := Classical.choose_spec (rep a)
  let f (a : Y) := atSite r p x (path a)
  have applyLog (u : Log) : f (atSite s q y u) = atSite r p x u :=
    (same _ _).mpr (spec _)
  refine ⟨f,applyLog seed,?_,?_,?_,?_⟩
  · intro a
    have e := applyLog (advance (path a))
    rw [atSite,spec] at e
    exact e
  · intro a
    have e := applyLog (cross (path a))
    rw [atSite,spec] at e
    exact e
  · intro a b eq
    exact (spec a).symm.trans (((same _ _).mp eq).trans (spec b))
  · intro z
    rw [covers]
    constructor
    · rintro ⟨u,rfl⟩
      exact ⟨_,applyLog u⟩
    · rintro ⟨a,rfl⟩
      exact ⟨path a,rfl⟩

theorem minReturn (m : Syn.Model r p) {x : X} {k : Nat} (h : First r x k) : 3 ≤ k := by
  have a := h.1
  have b := h.2.1
  by_cases t : k = 1
  · subst k
    exact ((seesIff.mp (m.sees x)).2 (congrArg r b)).elim
  by_cases u : k = 2
  · subst k
    exact ((seesIff.mp (m.sees x)).1 b).elim
  omega

theorem finiteCopy (m : Syn.Model r p) {x : X} {k : Nat} (h : First r x k) :
    ∃ f, Copy r p x Ring.advance Ring.mate (Ring.origin (minReturn m h)) f := by
  have ge := minReturn m h
  apply assemble (Ring.allSites ge)
  intro u v
  exact (reconstruct m h u v).trans (reconstruct (Ring.model ge) (Ring.first ge) u v).symm

theorem openCopy (m : Syn.Model r p) (x : X) (free : ∀ i, 0 < i → ¬ Return r x i) :
    ∃ f, Copy r p x move flip (0,true) f := by
  apply assemble Ring.allLine
  intro u v
  exact (unbounded m x free u v).trans (unbounded lineModel _ Ring.chain u v).symm

theorem alternatives (r : X → X) (x : X) :
    (∃ k, First r x k) ∨ ∀ i, 0 < i → ¬ Return r x i := by
  have least (n : Nat) (pos : 0 < n) (ret : Return r x n) : ∃ k, First r x k := by
    induction n using Nat.strongRecOn with
    | ind n ih =>
      by_cases h : ∃ i, 0 < i ∧ i < n ∧ Return r x i
      · obtain ⟨i,p,l,t⟩ := h
        exact ih i l p t
      · exact ⟨n,pos,ret,fun i p l t => h ⟨i,p,l,t⟩⟩
  by_cases h : ∃ k, First r x k
  · exact Or.inl h
  · exact Or.inr fun i p t => h (least i p t)

end Generator.Unfold
