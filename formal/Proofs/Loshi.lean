import Proofs.Reference
import Proofs.Seeing

/- A proposed interpretation of the reciprocal clause in Genesis II.
Roles V and D from Seeing.lean are not assumed to be the two poles. -/
namespace Generator.Loshi
open Separation Reference Visibility

variable {X : Type} {r p : X → X}

/-- The destination pair can address the original pair in one step.
Neither the sender nor the recipient of that answer is prescribed. -/
def Answer (r p : X → X) (x : X) :=
  (r (r x) = x ∨ r (r x) = p x) ∨
  (r (p (r x)) = x ∨ r (p (r x)) = p x)

def Reciprocal (r p : X → X) := ∀ x, Answer r p x
def Progress (r : X → X) := ∃ x, r (r x) ≠ x

/-- A local reply can expose a difference. Only the original site's
inability to reach its mate is used here, not a global survey. -/
theorem localOpening (pair : Pairs p) {x : X} (separate : ¬ Reaches r x (p x))
    (reply : Answer r p x) (more : r (r x) ≠ x) : Opens r p (r x) := by
  have d : Apart p (r (r x)) x := ⟨more,fun e => separate ⟨2,e⟩⟩
  unfold Opens
  rcases reply with (e|e)|(e|e)
  · exact (more e).elim
  · exact (d.2 e).elim
  · rw [e]
    exact reverse pair d
  · rw [e]
    exact other pair (reverse pair d)

theorem localTest (pair : Pairs p) {x : X} (separate : ¬ Reaches r x (p x))
    (reply : Answer r p x) (more : r (r x) ≠ x) : PairTest r p :=
  construct pair (factor.mpr ⟨r x,localOpening pair separate reply more⟩)

theorem oneExchange (pair : Pairs p) (a : Anchor r p)
    (one : ∃ x, Answer r p x ∧ r (r x) ≠ x) :
    PairTest r p ∧ Spacing r p := by
  obtain ⟨x,reply,more⟩ := one
  have t := localTest pair (excludes (fromAnchor a) x) reply more
  exact ⟨t,spacing (fromAnchor a) pair t⟩

theorem equivalence (pair : Pairs p) (a : Anchor r p) (back : Reciprocal r p) :
    PairTest r p ↔ Progress r := by
  constructor
  · intro test
    obtain ⟨w,hw⟩ := a
    exact ⟨w,(double (fromAnchor ⟨w,hw⟩) pair test w).1⟩
  · rintro ⟨x,more⟩
    exact (oneExchange pair a ⟨x,back x,more⟩).1

/-- Once every pair can answer, all replies use the opposite pole at
each end. The conclusion does not require minimum size. -/
theorem replyLaw (pair : Pairs p) (a : Anchor r p) (back : Reciprocal r p)
    (more : Progress r) (x : X) : r (p (r x)) = p x := by
  have h := fromAnchor a
  have d := double h pair ((equivalence pair a back).mpr more) x
  rcases back x with (e|e)|(e|e)
  · exact (d.1 e).elim
  · exact (d.2 e).elim
  · have reaches : Reaches r (p (r x)) (r x) :=
      ⟨2,show r (r (p (r x))) = r x from congrArg r e⟩
    exact (excludes h (p (r x)) (by rw [pair.inv]; exact reaches)).elim
  · exact e

theorem inverse (pair : Pairs p) (a : Anchor r p) (back : Reciprocal r p)
    (more : Progress r) (x : X) :
    p (r (p (r x))) = x ∧ r (p (r (p x))) = x := by
  rw [replyLaw pair a back more x,replyLaw pair a back more (p x),pair.inv]
  exact ⟨rfl,rfl⟩

theorem allOpen (pair : Pairs p) (a : Anchor r p) (back : Reciprocal r p)
    (more : Progress r) : Split r p := by
  intro y
  let x := p (r (p y))
  have k : r x = y := (inverse pair a back more y).2
  have h := fromAnchor a
  have d := double h pair ((equivalence pair a back).mpr more) x
  have o := localOpening pair (excludes h x) (back x) d.1
  rw [k] at o
  exact o

open Prism Separation.Examples

theorem examplePrism : Anchor turn cross ∧ Reciprocal turn cross ∧ Progress turn :=
  ⟨realized.1, by unfold Reciprocal Answer; decide, ⟨0,by decide⟩⟩

/-- A pair can answer by an immediate echo, retaining every orbit test. -/
def echo (x : Fin 4) : Fin 4 := [1,0,3,2][x.val]!

theorem echoControl : Anchor echo mate ∧ Reciprocal echo mate ∧ ¬ Progress echo ∧
    ¬ PairTest echo mate := by
  have reach (w x : Fin 4) : Reaches echo w x ↔ w = x ∨ echo w = x := by
    constructor
    · rintro ⟨n,rfl⟩
      induction n with
      | zero => exact Or.inl rfl
      | succ n ih =>
        rw [Persistence.run]
        rcases ih with e|e <;> rw [← e]
        · exact Or.inr rfl
        · exact Or.inl ((by decide : ∀ z, echo (echo z) = z) w).symm
    · rintro (e|e)
      · exact ⟨0,e⟩
      · exact ⟨1,e⟩
  refine ⟨(anchorIff 0).mpr ?_,?_,?_,fun t => obstruction dropSingle.1 t (by decide)⟩
  · unfold OrbitTest
    simp only [reach]
    decide
  · unfold Reciprocal Answer
    decide
  · rintro ⟨x,ne⟩
    exact ne ((by decide : ∀ z, echo (echo z) = z) x)

/-- For all word lengths the Loshi counts survive on same-direction
triangles, even though pair-level reciprocity fails. -/
theorem grammarControl : Anchor parallel cross ∧ Progress parallel ∧
    ¬ Reciprocal parallel cross ∧ ¬ PairTest parallel cross ∧
    ∀ n x, Seeing.continuations Seeing.edge n Seeing.Role.V = paths parallel cross n x := by
  refine ⟨parallelFails.1,⟨0,by decide⟩,?_,parallelFails.2,?_⟩
  · exact fun f => (by unfold Answer; decide : ¬ Answer parallel cross 0) (f 0)
  · exact fun n x => (Seeing.openCount n).1.trans (counts dropOpening.1 n x).symm

open Persistence.Square in
theorem squareControl : Reciprocal nextSite Persistence.Square.mate ∧ Progress nextSite ∧
    ¬ Anchor nextSite Persistence.Square.mate ∧ ¬ PairTest nextSite Persistence.Square.mate := by
  have bad : ¬ PairTest nextSite Persistence.Square.mate :=
    fun t => obstruction (by exact ⟨by decide,by decide⟩) t (by decide)
  have back : Reciprocal nextSite Persistence.Square.mate := by unfold Reciprocal Answer; decide
  have m : Progress nextSite := ⟨0,by decide⟩
  exact ⟨back,m,fun a => bad ((equivalence ⟨by decide,by decide⟩ a back).mpr m),bad⟩

end Generator.Loshi
