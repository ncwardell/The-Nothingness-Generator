import Proofs.OutputPair

/- A separation of a component, a matching across it, and a change
in that matching are three different claims. -/
namespace Generator.Seam
open Persistence Reference Separation Syn OutputPair
variable {X : Type} {r p q : X → X}

/-- A side is a whole R chain. There is no choice of first instant. -/
def Side (r : X → X) (a b : X) := Reaches r a b ∨ Reaches r b a

/-- Relations generated as actual functions on the same sites. -/
inductive Generated (r p : X → X) : (X → X) → Prop
  | start : Generated r p id
  | step {f} : Generated r p f → Generated r p (fun z => r (f z))
  | swap {f} : Generated r p f → Generated r p (fun z => p (f z))

/-- The local equation derived from recognition and reciprocal replies. -/
def Reply (r p : X → X) := ∀ x, r (p (r x)) = p x

section
variable (m : Syn.Model r p)
include m

theorem sideStep (x z : X) : Side r x (r z) ↔ Side r x z := by
  constructor
  · rintro (⟨_|n,h⟩|h)
    · exact Or.inr ⟨1,h.symm⟩
    · exact Or.inl ⟨n,Syn.cancel m 1 h⟩
    · exact Or.inr (walkMore ⟨1,rfl⟩ h)
  · rintro (h|⟨_|n,h⟩)
    · exact Or.inl (walkMore h ⟨1,rfl⟩)
    · exact Or.inl ⟨1,congrArg r h.symm⟩
    · exact Or.inr ⟨n,(Renewal.shift r n z).trans h⟩

theorem mirror {x z : X} (h : Reaches r x z) : Reaches r (p z) (p x) := by
  obtain ⟨n,rfl⟩ := h
  induction n with
  | zero => exact here r _
  | succ n ih => exact walkMore ⟨1,Syn.reply m _⟩ ih

theorem sideSwap (x z : X) : Side r x (p z) ↔ Side r (p x) z := by
  constructor
  · rintro (h|h)
    · exact Or.inr (by simpa only [m.pair.inv] using mirror m h)
    · exact Or.inl (by simpa only [m.pair.inv] using mirror m h)
  · rintro (h|h)
    · exact Or.inr (by simpa only [m.pair.inv] using mirror m h)
    · exact Or.inl (by simpa only [m.pair.inv] using mirror m h)

/-- Starting anywhere, the advance chain through that site and the one
through its mate partition its entire component. Both are occupied. -/
theorem twoSides {x z : X} (h : Outer r p x z) :
    Side r x z ↔ ¬ Side r (p x) z := by
  classical
  induction h with
  | start =>
    have n : ¬ Side r (p x) x := by
      rintro (a|a)
      · exact m.self (p x) (by rwa [m.pair.inv])
      · exact m.self x a
    exact ⟨fun _ => n,fun _ => Or.inl (here r x)⟩
  | step _ ih => rwa [sideStep m,sideStep m]
  | swap _ ih =>
    rw [sideSwap m,sideSwap m,m.pair.inv,ih]; simp

/-- Any two-valued description constant along R and reversed by P
is fixed on this component by its value at one site. -/
theorem uniqueCut {x z : X} (h : Outer r p x z) (b : X → Bool)
    (along : ∀ u, b (r u) = b u) (across : ∀ u, b (p u) = !(b u)) :
    b z = b x ↔ Side r x z := by
  induction h with
  | start => exact ⟨fun _ => Or.inl (here r x),fun _ => rfl⟩
  | step _ ih => rwa [along,sideStep m]
  | @swap u hu ih =>
    rw [across,sideSwap m,show Side r (p x) u ↔ ¬ Side r x u by
      rw [twoSides m hu]; simp,← ih]
    cases b u <;> cases b x <;> decide

theorem within {x z : X} (h : Side r x z) : Outer r p x z := by
  rcases h with ⟨n,rfl⟩|h
  · induction n with
    | zero => exact .start
    | succ _ ih => exact .step ih
  · have lift (u : X) (t : Outer r p x u) (n : Nat) : Outer r p x (run r n u) := by
      induction n with
      | zero => exact t
      | succ _ ih => exact .step ih
    obtain ⟨n,e⟩ := mirror m h
    have t := (lift (p x) (.swap .start) n).swap
    rwa [e,m.pair.inv] at t

theorem whole (x z : X) : Outer r p x z ↔ Side r x z ∨ Side r (p x) z := by
  constructor
  · intro h
    by_cases b : Side r (p x) z
    · exact Or.inr b
    · exact Or.inl ((twoSides m h).mpr b)
  · rintro (h|h)
    · exact within m h
    · have t := (within m ((sideSwap m x z).mpr h)).swap
      rwa [m.pair.inv] at t

/-- The original and induced partner occupy the very same side at
every site, without identifying their exact positions. -/
theorem sameCut (x z : X) :
    Outer r (partner r p) x z ↔ Outer r p x z := by
  rw [whole (inherited m),whole m]
  have sym (u v : X) : Side r u v ↔ Side r v u := or_comm
  rw [sym (partner r p x),sym (p x)]
  unfold OutputPair.partner
  rw [sideStep m,sideStep m,sideStep m]

theorem sameOperations (f : X → X) :
    Generated r p f ↔ Generated r (partner r p) f := by
  constructor
  · intro h
    induction h with
    | start => exact .start
    | step _ ih => exact .step ih
    | @swap g _ ih =>
      have e : (fun z => p (g z)) = fun z => partner r p (r (r (r (g z)))) :=
        funext fun z => (undo m (g z)).symm
      rw [e]
      exact .swap (.step (.step (.step ih)))
  · intro h
    induction h with
    | start => exact .start
    | step _ ih => exact .step ih
    | swap _ ih => exact .step (.step (.step (.swap ih)))

/-- Advance n steps along one side and take its mate. Advancing n
steps on that opposite side returns to the original mate. -/
theorem alignment (x : X) (n : Nat) : run r n (p (run r n x)) = p x := by
  have e := Syn.unwind m n (p x)
  rwa [m.pair.inv] at e

theorem boundary (u : X) (eq : q u = p u) :
    r (q (r u)) = q u ↔ q (r u) = p (r u) := by
  constructor
  · intro h
    exact Syn.cancel m 1 (h.trans (eq.trans (Syn.reply m u).symm))
  · intro h
    rw [h,eq,Syn.reply m]

/-- No return, size bound or matching away from the starting point is
specified. A single aligned contact determines the whole matching. -/
theorem propagate (pair : Pairs q) (reply : Reply r q) {x z : X}
    (contact : q x = p x) (path : Outer r p x z) : q z = p z := by
  induction path with
  | start => exact contact
  | step _ ih => exact (boundary m _ ih).mp (reply _)
  | @swap u _ ih => rw [← ih,pair.inv,ih,m.pair.inv]

end
namespace Control
open Separation.Examples

/-- Exchange only two of the four contacts on the paired square.
A matching still exists, but even pair-level reciprocity fails here. -/
def partialChange (x : Fin 8) : Fin 8 := [5,4,6,7,1,0,2,3][x.val]!

theorem broken :
    Pairs partialChange ∧ partialChange 3 = opposite 3 ∧
    partialChange (around 3) ≠ opposite (around 3) ∧
    around (partialChange (around 3)) ≠ partialChange 3 ∧
    ¬ Loshi.Reciprocal around partialChange := by
  refine ⟨⟨by decide,by decide⟩,by decide,by decide,by decide,?_⟩
  unfold Loshi.Reciprocal Loshi.Answer
  decide

end Control
end Generator.Seam
