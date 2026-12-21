import Proofs.SynLocal

/- Compare two successive acts by their first two pair addresses.
The order belongs to the path. It need not label a time coordinate. -/
namespace Generator.Origins
open Persistence Reference Renewal Shared Perspective Syn SynQuestions SynLocal
variable {X : Type} {r p : X → X}

/-- Distinctness tested solely within each two-act record, after hiding poles. -/
def LocalRecognition (r p : X → X) :=
  ∀ x, Recognize (address p x) (address p (r x)) (address p (r (r x)))

/-- A hypothetical path from a pole to its mate can be shortened by
removing the first and last steps. Only the zero and one step cases
need explicit exclusions. -/
theorem peel (pair : Separation.Pairs p) (away : ∀ x, r x ≠ p x)
    (reply : ∀ x, r (p (r x)) = p x) (n : Nat) (x : X) :
    run r n x ≠ p x := by
  match n with
  | 0 => exact (pair.free x).symm
  | 1 => exact away x
  | n+2 =>
    intro e
    have inj (u v : X) (h : r u = r v) : u = v := by
      calc
        u = p (r (p (r u))) := by rw [reply,pair.inv]
        _ = p (r (p (r v))) := by rw [h]
        _ = v := by rw [reply,pair.inv]
    apply peel pair away reply n (r x)
    apply inj
    rw [shift,reply]
    exact e

/-- Local pair recognition and a pair-level reply recover the earlier
model. In particular no global separation of orbits is assumed. -/
theorem localModel (pair : Separation.Pairs p) :
    LocalRecognition r p ∧ Loshi.Reciprocal r p ↔ Syn.Model r p := by
  constructor
  · rintro ⟨see,ans⟩
    have skip (x : X) := ((exactly _ _ _).mp (see x)).2.2
    have away (x : X) : r x ≠ p x := by
      intro e
      exact ((exactly _ _ _).mp (see x)).1 (by rw [e,mates pair])
    have reply (x : X) : r (p (r x)) = p x := by
      rcases ans x with (e|e)|(e|e)
      · exact (skip x (by rw [e])).elim
      · exact (skip x (by rw [e,mates pair])).elim
      · exact (skip (p (r x)) (by rw [e,mates pair])).elim
      · exact e
    have self : SelfTest r p := by
      rintro x ⟨n,e⟩
      exact peel pair away reply n x e
    exact ⟨pair,self,fun x => (pairRecognition self x).mp (see x),ans⟩
  · intro m
    exact ⟨fun x => (agreement m x).mpr (m.sees x),m.answers⟩

def SameOrder (r p : X → X) (x y : X) :=
  address p x = address p y ∧ address p (r x) = address p (r y)

def ReverseOrder (r p : X → X) (x y : X) :=
  address p x = address p (r y) ∧ address p (r x) = address p y

/-- Does forgetting the order of the two inputs still determine
the output pair? No equality between individual outputs is required. -/
def DependsOnPair (r p : X → X) :=
  ∀ x y, SameOrder r p x y ∨ ReverseOrder r p x y →
    address p (r (r x)) = address p (r (r y))

section
variable (m : Syn.Model r p)
include m

theorem ordered (x y : X) : SameOrder r p x y ↔ x = y := by
  constructor
  · rintro ⟨a,b⟩
    rcases (eqAddress m.pair _ _).mp a with e|e
    · exact e
    · rw [e] at b
      exact ((seesIff.mp (m.sees y)).1 ((meetingTime m y 1 1).mp b.symm)).elim
  · rintro rfl
    exact ⟨rfl,rfl⟩

theorem reversed (x y : X) : ReverseOrder r p x y ↔ y = p (r x) := by
  have h : ReverseOrder r p x y ↔ SameOrder r p y (p (r x)) := by
    unfold ReverseOrder SameOrder
    rw [Syn.reply m,mates m.pair,mates m.pair]
    exact ⟨fun t => ⟨t.2.symm,t.1.symm⟩,fun t => ⟨t.2.symm,t.1.symm⟩⟩
  exact h.trans (ordered m _ _)

/-- Even on an open line the two traversals of one edge have
disjoint directed trajectories, including unequal numbers of steps. -/
theorem separate {x y : X} (h : ReverseOrder r p x y) (z : X) :
    ¬ (Reaches r x z ∧ Reaches r y z) := by
  have e := (reversed m x y).mp h
  subst y
  rintro ⟨⟨i,hi⟩,⟨j,hj⟩⟩
  have t := hi.trans hj.symm
  rcases Nat.le_total j i with le|le
  · have k : run r (i-j) x = p (r x) := by
      apply Syn.cancel m j
      rw [← Shared.add,Nat.sub_add_cancel le,t]
    exact m.self x ⟨i-j+1,by rw [run,k,Syn.reply m]⟩
  · have k : run r (j-i) (p (r x)) = x := by
      apply Syn.cancel m i
      rw [← Shared.add,Nat.sub_add_cancel le,t]
    exact m.self (p (r x)) ⟨j-i+1,by rw [run,k,m.pair.inv]⟩

theorem sameOutputIff {x y : X} (h : ReverseOrder r p x y) :
    address p (r (r x)) = address p (r (r y)) ↔ r (r (r x)) = x := by
  rw [(reversed m x y).mp h,Syn.reply m]
  exact meetingTime m x 2 1

theorem oppositeOutputs {x y : X} (h : ReverseOrder r p x y)
    (e : address p (r (r x)) = address p (r (r y))) :
    r (r x) = p (r (r y)) :=
  ((eqAddress m.pair _ _).mp e).resolve_left
    (fun a => separate m h _ ⟨⟨2,a⟩,⟨2,rfl⟩⟩)

theorem dependenceIff : DependsOnPair r p ↔ Endpoint r p := by
  constructor
  · intro d x
    have rev := (reversed m x (p (r x))).mpr rfl
    exact (finishIff m x).mpr ((sameOutputIff m rev).mp (d _ _ (Or.inr rev)))
  · intro law x y h
    rcases h with a|a
    · rw [(ordered m x y).mp a]
    · exact (sameOutputIff m a).mpr (siteReturn m.pair law x)

end

open Shared.Controls

theorem openLine : ¬ DependsOnPair move flip :=
  fun d => SynLocal.Controls.middleLine.2
    ⟨(0,true),⟨2,siteReturn lineModel.pair ((dependenceIff lineModel).mp d) _⟩,
      (seesIff.mp (lineModel.sees _)).1⟩

/- A four-cycle with antipodal mates visits three distinct sites in
each window, but only two pair addresses. Opposite readings merge. -/
namespace Control
def next (x : Fin 4) : Fin 4 := x + 1
def mate (x : Fin 4) : Fin 4 := x + 2

theorem confluent :
    Separation.Pairs mate ∧ Loshi.Reciprocal next mate ∧
    (∀ x, Sees next x) ∧ ¬ LocalRecognition next mate ∧
    ReverseOrder next mate 0 1 ∧ Reaches next 0 2 ∧ Reaches next 1 2 := by
  have pair : Separation.Pairs mate := ⟨by decide,by decide⟩
  refine ⟨pair,?_,?_,?_,?_,⟨2,rfl⟩,⟨1,rfl⟩⟩
  · unfold Loshi.Reciprocal Loshi.Answer
    decide
  · intro x
    apply seesIff.mpr
    revert x
    decide
  · intro h
    exact ((exactly _ _ _).mp (h 0)).2.2 (mates pair 0).symm
  · exact ⟨(mates pair 0).symm,rfl⟩
end Control

end Generator.Origins
