import Proofs.Shared
import Proofs.Lo

/- Combine the structural (whole pair) and dynamic (successive acts)
readings. No choice of a positive member is carried by an address. -/
namespace Generator.Perspective
open Persistence Separation Reference Renewal Shared

variable {X : Type} {r p : X → X}

def address (p : X → X) (x : X) := members x (p x)

theorem mates (pair : Pairs p) (x : X) : address p (p x) = address p x := by
  funext u
  simp only [address,members,pair.inv,or_comm]

theorem onPath (self : SelfTest r p) {x y : X} (path : Reaches r x y) :
    address p x = address p y ↔ x = y := by
  constructor
  · intro e
    have m : address p x y := by rw [e]; exact Or.inl rfl
    rcases m with t|t
    · exact t.symm
    · exact (self x (by rwa [← t])).elim
  · exact congrArg (address p)

/-- Hiding poles preserves the common-participant test along one orbit.
The output of the coarse test is an address, not a member of that address. -/
theorem pairRecognition (self : SelfTest r p) (x : X) :
    Recognize (address p x) (address p (r x)) (address p (r (r x))) ↔ Sees r x := by
  rw [Sees,exactly,exactly]
  simp only [Ne, onPath self (show Reaches r x (r x) from ⟨1,rfl⟩),
    onPath self (show Reaches r (r x) (r (r x)) from ⟨1,rfl⟩),
    onPath self (show Reaches r x (r (r x)) from ⟨2,rfl⟩)]

abbrev Ray (X : Type) := Nat → X → Prop

def ray (r p : X → X) (x : X) : Ray X := fun i => address p (run r i x)

def back (r p : X → X) (x : X) := p (r (p x))

/-- All addresses to both sides of the center, ordered by distance within
each half, with only the choice of which whole half is forward removed. -/
def unmarked (r p : X → X) (x : X) : Ray X → Prop :=
  members (ray r p x) (ray (back r p) p x)

theorem rays (pair : Pairs p) (x : X) : ray r p (p x) = ray (back r p) p x := by
  have conjugate (n : Nat) : run r n (p x) = p (run (back r p) n x) := by
    induction n with
    | zero => rfl
    | succ n ih =>
      rw [run,run,ih]
      simp only [back,pair.inv]
  funext n
  simp only [ray,conjugate,mates pair]

theorem indistinguishable (pair : Pairs p) (x : X) :
    unmarked r p x = unmarked r p (p x) := by
  have eq := rays (r := r) pair (p x)
  rw [pair.inv] at eq
  funext z
  unfold unmarked members
  rw [rays pair x,← eq, or_comm]

theorem noRecovery (pair : Pairs p) (x : X) (read : (Ray X → Prop) → X) :
    ¬ (read (unmarked r p x) = x ∧ read (unmarked r p (p x)) = p x) := by
  rw [← indistinguishable pair x]
  exact fun h => pair.free x (h.2.symm.trans h.1)

open Prism

/-- This is where the second half of the record becomes the genuine past. -/
theorem inverse : ∀ x, turn (back turn cross x) = x ∧ back turn cross (turn x) = x :=
  by decide

def choose (current next : Node) : Node :=
  if Lo.toward next current then current else cross current

/-- When the destination pair is marked, arbitrary representatives of the
two addresses suffice. Marking the opposite direction chooses the mate. -/
theorem orient : ∀ x u v : Node, address cross x u →
    (address cross (turn x) v → choose u v = x) ∧
    (address cross (back turn cross x) v → choose u v = cross x) := by
  unfold address members
  decide

theorem natural (f : Node → Node) (sym : Rename turn cross f) (u v : Node) :
    choose (f u) (f v) = f (choose u v) := by
  unfold choose
  rw [Lo.admissible.natural f sym]
  split
  · rfl
  · exact (sym.mate u).symm

end Generator.Perspective
