import Proofs.Persistence
import Proofs.Separation

namespace Generator.Visibility
open Persistence Separation
variable {X : Type} {r p : X → X}

/-- At some later time two initially opposite states can be told apart by
their pair addresses alone, ignoring the pole of the observed position. -/
def Visible (r p : X → X) : Prop :=
  ∃ x n, Apart p (run r n (p x)) (run r n x)

theorem factor :
    Visible r p ↔ ∃ x, Opens r p x := by
  constructor
  · rintro ⟨x,n,d⟩
    apply Classical.byContradiction
    intro no
    have stays (k : Nat) : run r k (p x) = run r k x ∨
        run r k (p x) = p (run r k x) := by
      induction k with
      | zero => exact Or.inr rfl
      | succ k ih =>
        simp only [run]
        rcases ih with e | e
        · exact Or.inl (congrArg r e)
        · rw [e]
          by_cases t : r (p (run r k x)) = r (run r k x)
          · exact Or.inl t
          · exact Or.inr (Classical.byContradiction fun h =>
              no ⟨run r k x, t,h⟩)
    exact (stays n).elim d.1 d.2
  · rintro ⟨x,h⟩
    exact ⟨x,1,h⟩

/-- A test may be any function of the observed pair. It must give the same
answer for either pole. A fixed internal reference may be a parameter. -/
theorem blindTest (pair : Pairs p) :
    Visible r p ↔ ∃ (f : X → Bool) (x : X) (n : Nat),
      (∀ z, f (p z) = f z) ∧ f (run r n (p x)) ≠ f (run r n x) := by
  classical
  constructor
  · rintro ⟨x,n,a,b⟩
    let y := run r n x
    refine ⟨fun z => decide (y = z ∨ y = p z),x,n,?_,?_⟩
    · intro z
      simp only [pair.inv, or_comm]
    · have ne := reverse pair (show Apart p (run r n (p x)) y from ⟨a,b⟩)
      change decide (y = _ ∨ y = _) ≠ decide (y = y ∨ y = p y)
      simp [ne.1, ne.2]
  · rintro ⟨f,x,n,flat,ne⟩
    refine ⟨x,n,fun e => ne (congrArg f e),fun e => ?_⟩
    exact ne ((congrArg f e).trans (flat _))

/-- Any sustained comparison prevents an exact merger of its two targets. -/
theorem noMerge {read : X → X → Bool} {w x y : X}
    (h : Sustained r read w x y) (n : Nat) : run r n x ≠ run r n y :=
  fun e => h n (congrArg (read (run r n w)) e)

/-- Under retention of each pair, permanent invisibility is exactly
commutation with the mate operation. -/
theorem invisibleIff {read : X → X → Bool}
    (keep : ∀ x, ∃ w, Sustained r read w x (p x)) :
    ¬ Visible r p ↔ ∀ x, r (p x) = p (r x) := by
  rw [factor]
  constructor
  · intro no x
    obtain ⟨w,h⟩ := keep x
    exact Classical.byContradiction fun e => no ⟨x,(noMerge h 1).symm,e⟩
  · rintro eq ⟨x,h⟩
    exact h.2 (eq x)

/-- A fixed binary reading can retain every distinction for every observer
whenever an internal partition is conserved and mates occupy opposite parts. -/
theorem compareClass (side : X → Bool) (fixed : ∀ x, side (r x) = side x)
    (flip : ∀ x, side (p x) = !(side x)) (w x : X) :
    Sustained r (fun u v => side u == side v) w x (p x) := by
  have eq (n : Nat) (y : X) : side (run r n y) = side y := by
    induction n with
    | zero => rfl
    | succ n ih => rw [run,fixed,ih]
  intro n
  simp only [eq,flip]
  cases side w <;> cases side x <;> decide

namespace Controls
open Prism Separation.Examples

/-- The two triangles turn together. An orbit comparison works indefinitely. -/
def side (x : Node) := decide (x.val < 3)

theorem parallelControl :
    Spacing parallel cross ∧ ¬ Visible parallel cross ∧
    ∀ w x, Sustained parallel (fun u v => side u == side v) w x (cross x) := by
  obtain ⟨h,no,_⟩ := dropOpening
  exact ⟨h, fun v => no (factor.mp v), compareClass side (by decide) (by decide)⟩

/-- One side swaps while the other stays fixed. Every pair opens. -/
def pause (x : Fin 4) : Fin 4 := [1,0,2,3][x.val]!
def side4 (x : Fin 4) := decide (x.val < 2)

theorem singleFails : Pairs mate ∧ Split pause mate ∧ pause 2 = 2 ∧
    ∀ w x, Sustained pause (fun u v => side4 u == side4 v) w x (mate x) := by
  unfold Split Apart
  exact ⟨⟨by decide,by decide⟩,by decide,rfl,compareClass side4 (by decide) (by decide)⟩

/-- All sites move, all pairs open, but two advances may already return. -/
def short (x : Fin 8) : Fin 8 := [1,0,3,2,6,7,5,4][x.val]!
def side8 (x : Fin 8) := decide (x.val < 4)

theorem doubleFails : Pairs opposite ∧ Split short opposite ∧
    (∀ x, Apart opposite (short x) x) ∧ short (short 0) = 0 ∧
    ∀ w x, Sustained short (fun u v => side8 u == side8 v) w x (opposite x) := by
  unfold Split Apart
  exact ⟨⟨by decide,by decide⟩,by decide,by decide,rfl,compareClass side8 (by decide) (by decide)⟩

end Controls
end Generator.Visibility
