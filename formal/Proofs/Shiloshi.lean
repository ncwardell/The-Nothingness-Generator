import Proofs.Renewal

/- One possible reading of Shi applied to Loshi. At level n+1 the two
arguments are consecutive observations at level n, in their given roles. -/
namespace Generator.Shiloshi
open Persistence Renewal Reference Loshi

variable {X Y : Type} {r : X → X}

inductive Record (X : Type) where
  | site (x : X)
  | act (seer seen : Record X)

def view (r : X → X) : Nat → X → Record X
  | 0, x => .site x
  | n+1, x => .act (view r n x) (view r n (r x))

def source : Record X → X
  | .site x => x
  | .act a _ => source a

def target : Record X → X
  | .site x => x
  | .act _ b => target b

def relabel (f : X → Y) : Record X → Record Y
  | .site x => .site (f x)
  | .act a b => .act (relabel f a) (relabel f b)

theorem natural {s : Y → Y} (f : X → Y) (h : ∀ x, f (r x) = s (f x))
    (n : Nat) (x : X) : relabel f (view r n x) = view s n (f x) := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih => simp only [view,relabel,ih,h]

theorem endpoints (n : Nat) (x : X) :
    source (view r n x) = x ∧ target (view r n x) = run r n x := by
  induction n generalizing x with
  | zero => exact ⟨rfl,rfl⟩
  | succ n ih =>
    exact ⟨(ih x).1, (ih (r x)).2.trans (shift r n x)⟩

theorem advanceView (n k : Nat) (x : X) :
    run (relabel r) k (view r n x) = view r n (run r k x) := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [run,ih,run]
    exact natural r (fun _ => rfl) n _

/-- Every return time, not just the smallest one, is preserved. -/
theorem returnIff (n k : Nat) (x : X) :
    run (relabel r) k (view r n x) = view r n x ↔ run r k x = x := by
  rw [advanceView]
  constructor
  · intro e
    have t := congrArg source e
    rwa [(endpoints ..).1,(endpoints ..).1] at t
  · intro e
    rw [e]

/-- Any fixed function of the current state inherits its returns, even
when its output forgets enough information to repeat earlier. -/
theorem inherited (read : X → Y) {k : Nat} {x : X} (h : run r k x = x) :
    read (run r k x) = read x := congrArg read h

theorem twice (x : Fin 4) : echo (echo x) = x := by revert x; decide

/-- Given only the current site of this echo, the preceding site is its
successor. The whole ordered record of any specified past depth is recoverable. -/
def recover (n : Nat) (now : Fin 4) : Record (Fin 4) :=
  view echo n (run echo n now)

theorem backwards (n : Nat) (x : Fin 4) :
    run echo n (run echo n x) = x := by
  induction n with
  | zero => rfl
  | succ n ih => rw [run,run,shift,ih,twice]

theorem recoverPast (n : Nat) (x : Fin 4) :
    recover n (run echo n x) = view echo n x := by rw [recover,backwards]

theorem echoPeriod (n : Nat) (x : Fin 4) :
    run (relabel echo) 1 (view echo n x) ≠ view echo n x ∧
    run (relabel echo) 2 (view echo n x) = view echo n x := by
  unfold Ne
  rw [returnIff,returnIff]
  exact ⟨(by decide : ∀ z, echo z ≠ z) x,twice x⟩

open Separation.Examples in
theorem control :
    Anchor echo mate ∧ Reciprocal echo mate ∧ SelfTest echo mate ∧
    (∀ n x, recover n (run echo n x) = view echo n x) ∧ ¬ ∃ x, Renews echo x :=
  ⟨echoControl.1,echoControl.2.1,excludes (fromAnchor echoControl.1),recoverPast,
    fun ⟨x,h⟩ => h.2 (twice x)⟩

/-- Literal self-application as in "Loshi shi Loshi". The very same act
occupies both roles. No comparison of distinct times is assumed. -/
def inward : Nat → Record X → Record X
  | 0, h => h
  | n+1, h => .act (inward n h) (inward n h)

theorem inwardSource (n : Nat) (h : Record X) :
    source (inward n h) = source h := by
  induction n with
  | zero => rfl
  | succ n ih => exact ih

theorem inwardReturn (n k : Nat) (x : X) :
    inward n (view r 1 (run r k x)) = inward n (view r 1 x) ↔ run r k x = x := by
  constructor
  · intro e
    have t := congrArg source e
    rw [inwardSource,inwardSource] at t
    exact t
  · intro e
    rw [e]

end Generator.Shiloshi
