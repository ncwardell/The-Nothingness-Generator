import Proofs.Minimal

namespace Generator.Core

variable {X : Type} {r p : X → X}

def Twice (f : X → X) := ∀ x, f (f x) = x
def OrderMatters (r p : X → X) := ∃ x, r (p x) ≠ p (r x)

theorem swap (u : Uniform r p) : Uniform p r := by
  intro x y
  obtain ⟨f, e, a, b⟩ := u x y
  exact ⟨f, e, b, a⟩

theorem everywhere (u : Uniform r p) (o : OrderMatters r p) (x : X) :
    r (p x) ≠ p (r x) := by
  obtain ⟨z, ne⟩ := o
  obtain ⟨f, e, a, b⟩ := u x z
  intro h
  apply ne
  simpa only [a, b, e] using congrArg f h

/-- A mixed return at one point propagates to every point. The reverse
composition then returns at a point in the image, which is enough. -/
theorem mixed (u : Uniform r p) (o : OrderMatters r p) (x : X) : r (p x) ≠ x := by
  intro e
  have inv (y : X) : r (p y) = y := by
    obtain ⟨f, t, a, b⟩ := u x y
    simpa only [a, b, t] using congrArg f e
  exact everywhere u o (p x) ((inv (p x)).trans (congrArg p e).symm)

theorem flipOrder (o : OrderMatters r p) : OrderMatters p r := by
  obtain ⟨z, h⟩ := o
  exact ⟨z, h.symm⟩

theorem forkIff (u : Uniform r p) (o : OrderMatters r p) :
    Fork r p ↔ ¬ (Twice r ∧ Twice p) := by
  constructor
  · rintro ⟨x,y,h,a,b⟩ ⟨i,j⟩
    rcases h with e | e <;> subst y
    · exact a (i x)
    · exact b (j x)
  · intro h
    apply Classical.byContradiction
    intro no
    apply h
    constructor
    · intro x
      exact Classical.byContradiction fun e =>
        no ⟨x,r x, Or.inl rfl, e, mixed (swap u) (flipOrder o) x⟩
    · intro x
      exact Classical.byContradiction fun e =>
        no ⟨x,p x, Or.inr rfl, mixed u o x, e⟩

/-- Replace one involution by a two-letter word for the purpose of counting
distinct sites. This does not change which steps the original walker takes. -/
theorem composite (u : Uniform r p) (o : OrderMatters r p)
    (i : Twice r) (j : Twice p) : Model (fun x => r (p x)) p := by
  obtain ⟨z,bad⟩ := o
  constructor
  · intro x y
    obtain ⟨f,t,a,b⟩ := u x y
    exact ⟨f,t,fun v => (a (p v)).trans (congrArg r (b v)), b⟩
  · refine ⟨p z, ?_⟩
    simp only [show ∀ v, p (p v) = v from j]
    exact bad
  · refine ⟨z, ?_⟩
    intro e
    have h := congrArg r e
    change r (r (p (r (p z)))) = r z at h
    rw [i _] at h
    have k := congrArg p h
    rw [j _] at k
    exact bad k

theorem sixWithoutFork (s : Sites X) (u : Uniform r p) (o : OrderMatters r p) :
    6 ≤ s.all.length := by
  by_cases h : Twice r ∧ Twice p
  · exact (composite u o h.1 h.2).minimum s
  · exact lowerBound s u o ((forkIff u o).mpr h)

open Prism
/-- The second six-site example uses two flips, so every surviving path
alternates. It has the same site count and symmetry as the original prism. -/

theorem twoFlips :
    let a := cross
    let b := fun x => turn (cross x)
    Uniform a b ∧ OrderMatters a b ∧ Twice a ∧ Twice b ∧ ¬ Fork a b := by
  intro a b
  have u : Uniform a b := by
    intro x y
    obtain ⟨f,t,i,j⟩ := homogeneous x y
    exact ⟨f,t,j,fun v => (i (cross v)).trans (congrArg turn (j v))⟩
  have o : OrderMatters a b := ⟨0, by decide⟩
  have h : Twice a ∧ Twice b := by unfold Twice; decide
  exact ⟨u,o,h.1,h.2,fun f => (forkIff u o).mp f h⟩

variable [DecidableEq X]

theorem alternating (u : Uniform r p) (o : OrderMatters r p)
    (i : Twice r) (j : Twice p) (n : Nat) (x : X) : paths r p (n+1) x = 2 := by
  have a : ∀ m y, branches r p m y false = 1 ∧ branches r p m y true = 1 := by
    intro m
    induction m with
    | zero => exact fun _ => ⟨rfl,rfl⟩
    | succ m ih =>
      intro y
      simp [branches, step, i y, j y, mixed u o y, mixed (swap u) (flipOrder o) y,
        (ih (r y)).2, (ih (p y)).1]
  rw [paths, (a n x).1, (a n x).2]

/-- Order and a fork are possible on three unequal sites. -/
theorem threeUnequal :
    let r := fun x : Fin 3 => x+1
    let p := fun x : Fin 3 => if x = 0 then 1 else if x = 1 then 0 else 2
    OrderMatters r p ∧ Fork r p ∧ ¬ Uniform r p := by
  intro r p
  refine ⟨⟨0, by decide⟩, ⟨1,2,Or.inl rfl,by decide,by decide⟩, ?_⟩
  intro h
  obtain ⟨f,e,_,a⟩ := h 2 0
  have z := a 2
  change f 2 = p (f 2) at z
  rw [e] at z
  exact (by decide : (0 : Fin 3) ≠ p 0) z

end Generator.Core
