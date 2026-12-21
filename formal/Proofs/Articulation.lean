import Proofs.Timeline

/- This is an explicit family inside the model. No postulate about
physical realization or probabilities enters the construction. -/
namespace Generator.Articulation
open Prism Timeline

/-- Independently at every integer block choose RRRRRR or PRRPRR. -/
abbrev Choices := Int → Bool

def site (b : Bool) (i : Int) : Node :=
  if i = 0 then 0 else if i = 1 then (if b then 3 else 1)
  else if i = 2 then (if b then 5 else 2)
  else if i = 3 then (if b then 4 else 0)
  else if i = 4 then 1 else 2

def symbol (b : Bool) (i : Int) : Bool :=
  b && (decide (i = 0) || decide (i = 3))

def target (b : Choices) (t : Int) := site (b (t/6)) (t%6)
def moves (b : Choices) (t : Int) := symbol (b (t/6)) (t%6)
def witness (b : Choices) (t : Int) := target b (t-2)

theorem walk (b : Choices) : Walk (target b) (moves b) := by
  intro t
  unfold target moves
  by_cases wrap : t%6 = 5
  · rw [wrap, show (t+1)%6 = 0 by omega]
    cases b (t/6) <;> rfl
  rw [show (t+1)/6 = t/6 by omega, show (t+1)%6 = t%6+1 by omega]
  have h : t%6 = 0 ∨ t%6 = 1 ∨ t%6 = 2 ∨ t%6 = 3 ∨ t%6 = 4 := by omega
  rcases h with h | h | h | h | h <;> rw [h] <;> cases b (t/6) <;> rfl

theorem allowed (b : Choices) : Allowed (moves b) := by
  intro t
  by_cases h : t%6 = 0 ∨ t%6 = 3
  · have p : moves b (t+1) = false := by
      simp [moves, symbol, show (t+1)%6 ≠ 0 by omega, show (t+1)%6 ≠ 3 by omega]
    simp [p]
  · have p : moves b t = false := by
      simp [moves, symbol, show t%6 ≠ 0 by omega, show t%6 ≠ 3 by omega]
    simp [p]

theorem everyChoice (b : Choices) :
    Linked (target b) (witness b) (moves b) :=
  existence (walk b) (allowed b)

/-- Both internal positions coincide across all alternatives at every cut. -/
theorem boundary (b : Choices) (k : Int) :
    target b (6*k) = 0 ∧ witness b (6*k) = 1 := by
  unfold witness target
  rw [show 6*k%6 = 0 by omega, show (6*k-2)%6 = 4 by omega]
  exact ⟨rfl,rfl⟩

/-- This readout is expressed solely in the directed graph. -/
def differentCycle (w x : Node) : Bool :=
  !(x == w || x == turn w || x == turn (turn w))

theorem readBit (b : Choices) (k : Int) :
    differentCycle (witness b (6*k+1)) (target b (6*k+1)) = b k := by
  unfold witness target
  rw [show (6*k+1-2)%6 = 5 by omega, show (6*k+1)%6 = 1 by omega,
    show (6*k+1)/6 = k by omega]
  cases b k <;> rfl

theorem faithful (b c : Choices)
    (h : ∀ k : Int, differentCycle (witness b (6*k+1)) (target b (6*k+1)) =
      differentCycle (witness c (6*k+1)) (target c (6*k+1))) : b = c := by
  funext k
  simpa only [readBit] using h k

end Generator.Articulation
