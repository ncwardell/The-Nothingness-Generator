import Proofs.Origins

/- Does the pairing of outputs induced by reversing the two inputs
agree with the original pairing? Work before the endpoint law. -/
namespace Generator.OutputPair
open Persistence Reference Separation Shared Perspective Syn SynLocal Origins
variable {X : Type} {r p : X → X}

/-- The mate obtained by reversing the input order. The formula is
verified against the two input addresses in 'outputs' and 'unique'. -/
def partner (r p : X → X) (z : X) := r (r (r (p z)))

def PairsOutputs (r p q : X → X) :=
  ∀ x y, ReverseOrder r p x y → q (r (r x)) = r (r y)

theorem natural {f : X → X} (sym : Rename r p f) (x : X) :
    f (partner r p x) = partner r p (f x) := by
  simp only [partner,sym.step,sym.mate]

section
variable (m : Syn.Model r p)
include m

theorem outputs : PairsOutputs r p (partner r p) := by
  intro x y h
  rw [(reversed m _ _).mp h]
  simp only [partner,Syn.reply m]

/-- Every site occurs as an output, so the rule leaves no freedom. -/
theorem unique {q : X → X} (h : PairsOutputs r p q) : q = partner r p := by
  funext z
  let x := Perspective.back r p (Perspective.back r p z)
  have e : r (r x) = z := by dsimp [x]; rw [(Syn.inverse m _).1,(Syn.inverse m _).1]
  have rev := (reversed m x (p (r x))).mpr rfl
  rw [← e,h _ _ rev,outputs m _ _ rev]

theorem undo (x : X) : r (r (r (p (r (r (r x)))))) = p x := by
  simp only [Syn.reply m]

/-- Every forward shift of the mate map also passes the model tests.
No size bound or return assumption is needed. -/
theorem shifted (n : Nat) : Syn.Model r (fun z => run r n (p z)) := by
  have avoids : Renewal.SelfTest r (fun z => run r n (p z)) := by
    intro x path
    have h := (reversed m x (p (r x))).mpr rfl
    apply separate m h (run r n (p x))
    exact ⟨path,walkMore (show Reaches r (p (r x)) (p x) from
      ⟨1,Syn.reply m x⟩) ⟨n,rfl⟩⟩
  refine ⟨⟨?_,fun x e => avoids x ⟨0,e.symm⟩⟩,avoids,m.sees,?_⟩
  · intro x
    exact Syn.unwind m n x
  · intro x
    right
    right
    change r (run r n (p (r x))) = run r n (p x)
    rw [← Renewal.shift r,Syn.reply m]

theorem inherited : Syn.Model r (partner r p) := shifted m 3

/-- Uniqueness for a fixed advance would exclude every nonempty model,
even one with exact three-step return. -/
theorem alternative (x : X) : ∃ q, Syn.Model r q ∧ q x ≠ p x := by
  refine ⟨fun z => r (p z),shifted m 1,?_⟩
  intro e
  exact (seesIff.mp (m.sees (p x))).2 (congrArg r e)

theorem retest : LocalRecognition r (partner r p) ∧ Loshi.Reciprocal r (partner r p) :=
  (localModel (inherited m).pair).mpr (inherited m)

omit m in
/-- Every orbit comparison can still pass with exactly the same advance. -/
theorem sameSurvey (h : OrbitTest r p) : OrbitTest r (partner r p) := by
  intro w x
  unfold partner
  rw [Reference.target h,Reference.target h,Reference.target h]
  exact h w x

theorem fixedIff : partner r p = p ↔ DependsOnPair r p := by
  rw [dependenceIff m]
  constructor
  · intro e x
    have a := congrFun e (p x)
    unfold partner at a
    rw [m.pair.inv] at a
    exact (finishIff m x).mpr a
  · intro law
    funext x
    exact siteReturn m.pair law (p x)

/-- Exact agreement on just one reversed encounter propagates along
both operations. No connectedness is needed outside its component. -/
theorem oneEncounter {x y : X} (rev : ReverseOrder r p x y)
    (e : address p (r (r x)) = address p (r (r y))) {z : X} (path : Outer r p x z) :
    r (r (r z)) = z := by
  induction path with
  | start => exact (sameOutputIff m rev).mp e
  | step _ ih => exact congrArg r ih
  | @swap u _ ih =>
    have t := undo m u
    rw [ih] at t
    exact t

theorem connected {x y : X} (all : ∀ z, Outer r p x z) (rev : ReverseOrder r p x y)
    (e : address p (r (r x)) = address p (r (r y))) : DependsOnPair r p := by
  apply (dependenceIff m).mpr
  intro z
  exact (finishIff m z).mpr (oneEncounter m rev e (all z))

end

/-- Same structure up to a renaming. The pairing is allowed to change
as long as the same bijection carries both operations across. -/
def SameShape (r p q : X → X) :=
  ∃ f : X → X, (∀ a b, f a = f b → a = b) ∧ (∀ b, ∃ a, f a = b) ∧
    (∀ x, f (r x) = r (f x)) ∧ (∀ x, f (p x) = q (f x))

/-- With the earlier all-reference survey, fix one entire orbit and
advance its opposite by three. This is an isomorphism, even if no
original pair survives. The chosen witness is only a proof device. -/
theorem sameShape (m : Syn.Model r p) (h : OrbitTest r p) (w : X) :
    SameShape r p (partner r p) := by
  classical
  let f (z : X) := if Reaches r w z then z else r (r (r z))
  have stays (z : X) : Reaches r w (f z) ↔ Reaches r w z := by
    dsimp [f]
    split
    · exact Iff.rfl
    · rw [Reference.target h,Reference.target h,Reference.target h]
  have mate (z : X) : f (p z) = partner r p (f z) := by
    by_cases a : Reaches r w z
    · simp only [f,if_pos a,if_neg ((h w z).mp a),partner]
    · have b : Reaches r w (p z) := (coversEveryPair h w z).resolve_left a
      simp only [f,if_neg a,if_pos b,partner,undo m]
  refine ⟨f,?_,?_,?_,mate⟩
  · intro a b eq
    have t : Reaches r w a ↔ Reaches r w b := by rw [← stays a,eq,stays b]
    by_cases b' : Reaches r w b
    · simpa only [f,if_pos b',if_pos (t.mpr b')] using eq
    · apply Syn.cancel m 3
      simpa only [f,if_neg b',if_neg (mt t.mp b')] using eq
  · intro z
    by_cases a : Reaches r w z
    · exact ⟨z,if_pos a⟩
    · have b := (coversEveryPair (sameSurvey h) w z).resolve_left a
      refine ⟨p (partner r p z),?_⟩
      rw [mate,show f (partner r p z) = partner r p z from if_pos b,(inherited m).pair.inv]
  · intro x
    dsimp [f]
    rw [Reference.target h]
    split <;> rfl

open Separation.Examples

/-- The paired square passes the all-reference survey: which of the
two four-cycles contains a site depends only on its half. -/
theorem squareSurvey : OrbitTest around opposite := by
  have reach (w x : Fin 8) : Reaches around w x ↔ w.val / 4 = x.val / 4 := by
    constructor
    · rintro ⟨n,rfl⟩
      induction n with
      | zero => rfl
      | succ n ih =>
        exact ih.trans ((by decide : ∀ z, z.val / 4 = (around z).val / 4) _)
    · have t : ∀ a b : Fin 8, a.val / 4 = b.val / 4 →
          a = b ∨ around a = b ∨ around (around a) = b ∨ around (around (around a)) = b := by
        decide
      intro e
      rcases t w x e with v|v|v|v
      · exact ⟨0,v⟩
      · exact ⟨1,v⟩
      · exact ⟨2,v⟩
      · exact ⟨3,v⟩
  intro w x
  rw [reach,reach]
  revert w x
  decide

theorem squareCounterexample :
    Syn.Model around opposite ∧ Syn.Model around (partner around opposite) ∧
    OrbitTest around opposite ∧ OrbitTest around (partner around opposite) ∧
    SameShape around opposite (partner around opposite) ∧
    (∀ x, partner around opposite x ≠ opposite x) ∧ ¬ DependsOnPair around opposite := by
  have m := SynLocal.Controls.square.1
  exact ⟨m,inherited m,squareSurvey,sameSurvey squareSurvey,sameShape m squareSurvey 0,
    by decide,fun d => SynLocal.Controls.square.2.2 ((dependenceIff m).mp d)⟩

end Generator.OutputPair
