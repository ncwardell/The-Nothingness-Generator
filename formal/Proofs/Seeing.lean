import Proofs.Minimal

namespace Generator.Seeing

inductive Role where
  | V | D
  deriving DecidableEq

open Role

/-- The first two verses are read as directed edges, including the
implicit return to V. A new direct D to D edge is a separate choice. -/
def edge : Role → Role → Bool
  | D, D => false
  | _, _ => true

def via (a b c : Role) : Nat := if edge a b && edge b c then 1 else 0
def pairs (a c : Role) := via a V c + via a D c

theorem twoStep :
    (pairs V V, pairs V D, pairs D V, pairs D D) = (2, 1, 1, 1) := by decide

theorem mediated (b : Role) : via D b D = 1 ↔ b = V := by cases b <;> decide

/-- Number of strings with n more letters after a given previous letter. -/
def continuations (relation : Role → Role → Bool) : Nat → Role → Nat
  | 0, _ => 1
  | n+1, a =>
    (if relation a V then continuations relation n V else 0) +
    (if relation a D then continuations relation n D else 0)

theorem openCount (n : Nat) :
    continuations edge n V = fib (n+2) ∧ continuations edge n D = fib (n+1) := by
  induction n with
  | zero => exact ⟨rfl, rfl⟩
  | succ n ih =>
    simp only [continuations, edge, Bool.false_eq_true, ↓reduceIte, Nat.add_zero, ih.1, ih.2]
    exact ⟨rfl, True.intro⟩

theorem allEdges (n : Nat) (a : Role) :
    continuations (fun _ _ => true) n a = 2 ^ n := by
  induction n generalizing a with
  | zero => rfl
  | succ n ih =>
    simp only [continuations, ↓reduceIte, ih, Nat.pow_succ, Nat.mul_two]

theorem sameCounts {X : Type} [DecidableEq X] {r p : X → X}
    (m : Model r p) (s : Sites X) (h : s.all.length = 6) (n : Nat) (x : X) :
    continuations edge n V = paths r p n x :=
  (openCount n).1.trans (count m s h n x).symm

end Generator.Seeing
