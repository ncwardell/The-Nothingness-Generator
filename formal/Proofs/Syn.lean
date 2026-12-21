import Proofs.Perspective

/- Syn as agreement between directed activity and paired structure.
We do not include a finite enumeration or a returning trajectory. -/
namespace Generator.Syn
open Persistence Reference Renewal Shared Perspective Separation Loshi
variable {X : Type} {r p : X → X} {x y : X}

/-- Available from earlier tests. Every site has a mate, the orbit does
not reach it, the shared participant can be recovered, and a reply exists. -/
structure Model (r p : X → X) : Prop where
  pair : Pairs p
  self : SelfTest r p
  sees : ∀ x, Sees r x
  answers : Reciprocal r p

/-- Compare the shared-participant verdict before and after hiding poles. -/
def Local (r p : X → X) :=
  ∀ x, Recognize (address p x) (address p (r x)) (address p (r (r x))) ↔ Sees r x

/-- Structural access allows both operations in any finite sequence. -/
inductive Outer (r p : X → X) (x : X) : X → Prop where
  | start : Outer r p x x
  | step {y} : Outer r p x y → Outer r p x (r y)
  | swap {y} : Outer r p x y → Outer r p x (p y)

/-- The directed observer advances only. The final report forgets the pole. -/
def Inner (r p : X → X) (x y : X) := Reaches r x y ∨ Reaches r x (p y)
def Complete (r p : X → X) (x : X) := ∀ y, Outer r p x y ↔ Inner r p x y

/-- Index zero on both sides would just name the starting pair. -/
def Meet (r p : X → X) (x : X) := ∃ i j : Nat, 0 < i+j ∧
  address p (run r i x) = address p (run r j (p x))

variable (m : Model r p)
include m

theorem agreement : Local r p := pairRecognition m.self

/-- Derive the reverse step without assuming renewal. -/
theorem reply (u : X) : r (p (r u)) = p u := by
  rcases m.answers u with (e|e)|(e|e)
  · exact ((seesIff.mp (m.sees u)).1 e).elim
  · exact (m.self u ⟨2,e⟩).elim
  · have t : Reaches r (p (r u)) (r u) :=
      ⟨2,show r (r (p (r u))) = r u from congrArg r e⟩
    exact (m.self (p (r u)) (by rw [m.pair.inv]; exact t)).elim
  · exact e

theorem inverse (u : X) : r (back r p u) = u ∧ back r p (r u) = u := by
  simp only [Perspective.back,reply m,m.pair.inv,and_self]

theorem cancel (n : Nat) {u v : X} (e : run r n u = run r n v) : u = v := by
  induction n with
  | zero => exact e
  | succ n ih =>
    have t := congrArg (back r p) e
    rw [run,run,(inverse m _).2,(inverse m _).2] at t
    exact ih t

theorem unwind (j : Nat) (u : X) : run r j (p (run r j (p u))) = u := by
  induction j with
  | zero => exact m.pair.inv u
  | succ j ih =>
    rw [run,run,← shift r,reply m]
    exact ih

/-- One shared address, even at different depths, gives an exact return
time. Conversely any split of a return time gives a shared address. -/
theorem meetingTime (x : X) (i j : Nat) :
    address p (run r i x) = address p (run r j (p x)) ↔ run r (i+j) x = x := by
  have previous := unwind m j x
  constructor
  · intro eq
    have path : Reaches r (p (run r j (p x))) (run r i x) :=
      walkMore ⟨j,previous⟩ ⟨i,rfl⟩
    have k := (onPath m.self path).mp ((mates m.pair _).trans eq.symm)
    rw [Shared.add,← k,previous]
  · intro eq
    rw [Shared.add] at eq
    rw [cancel m j (eq.trans previous.symm),mates m.pair]

theorem meetIff (u : X) : Meet r p u ↔ Renews r u := by
  constructor
  · rintro ⟨i,j,pos,eq⟩
    have t := (meetingTime m u i j).mp eq
    exact ⟨repeated (i := 0) (x := u) pos t.symm,(seesIff.mp (m.sees u)).1⟩
  · rintro ⟨⟨n,e⟩,_⟩
    exact ⟨n,1,by omega,(meetingTime m u n 1).mpr ((shift r n u).symm.trans e)⟩

/-- Even one particular comparison suffices. The address visible by
switching poles then advancing must occur in the forward report. -/
theorem oneCheck (u : X) : Inner r p u (r (p u)) ↔ Renews r u := by
  constructor
  · rintro (⟨n,e⟩|⟨n,e⟩)
    · exact (meetIff m u).mp ⟨n,1,by omega,congrArg (address p) e⟩
    · exact (meetIff m u).mp ⟨n,1,by omega,
        (congrArg (address p) e).trans (mates m.pair _)⟩
  · rintro ⟨⟨n,e⟩,_⟩
    right
    refine ⟨n,cancel m 1 ?_⟩
    change r (run r n u) = r (p (r (p u)))
    rw [← shift r,e,reply m,m.pair.inv]

theorem innerOuter (h : Inner r p x y) : Outer r p x y := by
  have lift (z : X) (t : Reaches r x z) : Outer r p x z := by
    obtain ⟨n,rfl⟩ := t
    induction n with
    | zero => exact .start
    | succ n ih => exact .step ih
  rcases h with a|a
  · exact lift y a
  · simpa only [m.pair.inv] using (lift (p y) a).swap

theorem completeIff (u : X) : Complete r p u ↔ Renews r u := by
  constructor
  · intro h
    exact (oneCheck m u).mp ((h _).mp (.step (.swap .start)))
  · intro cycle y
    refine ⟨?_,innerOuter m⟩
    intro h
    induction h with
    | start => exact Or.inl (here r u)
    | swap _ ih =>
      unfold Inner at ih ⊢
      rw [m.pair.inv,or_comm]
      exact ih
    | @step z _ ih =>
      rcases ih with a|a
      · exact Or.inl (walkMore a ⟨1,rfl⟩)
      · have t := (oneCheck m (p z)).mpr (along cycle a).1
        rw [m.pair.inv] at t
        exact Or.imp (walkMore a) (walkMore a) t

end Generator.Syn

namespace Generator.Syn
open Persistence Reference Renewal Shared Shared.Controls Perspective Separation Loshi

theorem lineModel : Model move flip := by
  obtain ⟨a,b,c,_,d,_⟩ := infiniteLine
  exact ⟨a,b,fun x => (neverLost.mp (d x)) 0,c⟩

theorem localCounterexample : Local move flip ∧ (∀ x, Sees move x) ∧
    ∀ x, ¬ Complete move flip x ∧ ¬ Meet move flip x := by
  refine ⟨agreement lineModel,lineModel.sees,fun x => ?_⟩
  have no : ¬ Renews move x := fun h => infiniteLine.2.2.2.2.2 ⟨x,h⟩
  rw [completeIff lineModel,meetIff lineModel]
  exact ⟨no,no⟩

open Prism
theorem prismModel : Model turn cross :=
  ⟨Separation.Examples.attained.1.toPairs,excludes (fromAnchor realized.1),
   by intro x; apply seesIff.mpr; revert x; decide,examplePrism.2.1⟩

theorem splitThree (x : Node) : address cross (turn x) = address cross (turn (turn (cross x))) ∧
    ¬ (address cross (turn x) = address cross (turn (cross x))) := by
  constructor
  · exact (meetingTime prismModel x 1 2).mpr
      ((by decide : ∀ z : Node, turn (turn (turn z)) = z) x)
  · exact fun e => (seesIff.mp (prismModel.sees x)).1 ((meetingTime prismModel x 1 1).mp e)

end Generator.Syn
