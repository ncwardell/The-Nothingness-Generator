import Proofs.Visibility

namespace Generator.Reference
open Persistence Separation Visibility
variable {X : Type} {r p : X → X}

def Reaches (r : X → X) (w x : X) := ∃ n, run r n w = x

/-- The bootstrap's orbit comparison, required at every reference and pair. -/
def OrbitTest (r p : X → X) :=
  ∀ w x, Reaches r w x ↔ ¬ Reaches r w (p x)

/-- An admissible change of names is a bijection respecting both relations. -/
structure Rename (r p f : X → X) : Prop where
  inj : ∀ a b, f a = f b → a = b
  onto : ∀ b, ∃ a, f a = b
  step : ∀ a, f (r a) = r (f a)
  mate : ∀ a, f (p a) = p (f a)

/-- An entire pair may act as a reference without designating a member.
Its test is unchanged by any relabeling of the given structure. -/
def PairTest (r p : X → X) :=
  ∃ read : X → X → Bool,
    (∀ w x, read (p w) x = read w x) ∧
    (∀ f, Rename r p f → ∀ w x, read (f w) (f x) = read w x) ∧
    ∃ w x, read w x ≠ read w (p x)

theorem obstruction (pair : Pairs p) (test : PairTest r p) :
    ¬ ∀ x, r (p x) = p (r x) := by
  rintro commute
  obtain ⟨read,flat,inv,w,x,d⟩ := test
  have sym : Rename r p p := by
    refine ⟨?_,fun y => ⟨p y,pair.inv y⟩,fun y => (commute y).symm,fun _ => rfl⟩
    intro a b e
    have eq := congrArg p e
    rwa [pair.inv,pair.inv] at eq
  exact d ((inv p sym w x).symm.trans (flat w (p x)))

/-- A concrete comparison asks whether the target's successor belongs to the
reference pair. It has no preferred pole, origin or site name. -/
theorem construct (pair : Pairs p) (v : Visible r p) : PairTest r p := by
  classical
  obtain ⟨x,a,b⟩ := factor.mp v
  refine ⟨fun w y => decide (r y = w ∨ r y = p w),?_,?_,r x,x,?_⟩
  · intro w y
    simp only [pair.inv,or_comm]
  · intro f sym w y
    have eq (i j : X) : f i = f j ↔ i = j := ⟨sym.inj i j,congrArg f⟩
    simp only [← sym.step,← sym.mate,eq]
  · simp [a,b]

theorem here (r : X → X) (x : X) : Reaches r x x := ⟨0,rfl⟩

theorem walkMore {x y z : X} (a : Reaches r x y) (b : Reaches r y z) :
    Reaches r x z := by
  obtain ⟨n,rfl⟩ := a
  obtain ⟨m,rfl⟩ := b
  refine ⟨n+m,?_⟩
  induction m with
  | zero => rfl
  | succ m ih => rw [← Nat.add_assoc,run,run,ih]

variable (h : OrbitTest r p)
include h

theorem excludes (x : X) : ¬ Reaches r x (p x) := (h x x).mp (here r x)

theorem returns (x : X) : Reaches r (r x) x :=
  (h (r x) x).mpr (fun t => excludes h x (walkMore ⟨1,rfl⟩ t))

theorem source (w x : X) : Reaches r (r w) x ↔ Reaches r w x :=
  ⟨walkMore ⟨1,rfl⟩,walkMore (returns h w)⟩

theorem target (w x : X) : Reaches r w (r x) ↔ Reaches r w x :=
  ⟨fun t => walkMore t (returns h x),fun t => walkMore t ⟨1,rfl⟩⟩

theorem stable (w x : X) (n : Nat) :
    Reaches r (run r n w) (run r n x) ↔ Reaches r w x := by
  induction n with
  | zero => rfl
  | succ n ih => rw [run,run,source h,target h,ih]

open Classical in
noncomputable def orbit (r : X → X) (w x : X) : Bool := decide (Reaches r w x)

theorem sustained (w x : X) : Sustained r (orbit r) w x (p x) := by
  intro n
  simp [orbit,stable h]
  by_cases a : Reaches r w x
  · simp [a,(h w x).mp a]
  · have b : Reaches r w (p x) := Classical.byContradiction fun k => a ((h w x).mpr k)
    simp [a,b]

theorem visibilityIff (pair : Pairs p) : PairTest r p ↔ Visible r p := by
  refine ⟨fun test => ?_,construct pair⟩
  apply Classical.byContradiction
  intro no
  exact obstruction pair test ((invisibleIff (read := orbit r)
    (fun x => ⟨x,sustained h x x⟩)).mp no)

theorem coversEveryPair (w x : X) : Reaches r w x ∨ Reaches r w (p x) := by
  by_cases a : Reaches r w (p x)
  · exact Or.inr a
  · exact Or.inl ((h w x).mpr a)

variable (pair : Pairs p) (test : PairTest r p)
include pair test

theorem someOpening : ∃ x, Opens r p x :=
  factor.mp ((visibilityIff h pair).mp test)

theorem single (w : X) : Apart p (r w) w := by
  refine ⟨?_, fun e => excludes h w ⟨1,e⟩⟩
  intro fixed
  have stays (n : Nat) : run r n w = w := by
    induction n with
    | zero => rfl
    | succ k ih => rw [run,ih,fixed]
  have all (x : X) : x = w ∨ x = p w := by
    rcases coversEveryPair h w x with ⟨n,e⟩ | ⟨n,e⟩
    · exact Or.inl (e.symm.trans (stays n))
    · rw [stays] at e
      exact Or.inr (by rw [e,pair.inv])
  obtain ⟨x,a,b⟩ := someOpening h pair test
  rcases all (r (p x)) with i|i <;> rcases all (r x) with j|j
  · exact a (i.trans j.symm)
  · exact b (by rw [i,j,pair.inv])
  · exact b (by rw [i,j])
  · exact a (i.trans j.symm)

theorem minimum (s : Sites X) : 6 ≤ s.all.length :=
  minimumFromOne pair (single h pair test) (someOpening h pair test) s

theorem double (w : X) : Apart p (r (r w)) w := by
  refine ⟨?_, fun e => excludes h w ⟨2,e⟩⟩
  intro repeatTwo
  have small (x : X) (a : Reaches r w x) : x = w ∨ x = r w := by
    obtain ⟨n,rfl⟩ := a
    induction n with
    | zero => exact Or.inl rfl
    | succ n ih =>
      rw [run]
      rcases ih with e|e
      · exact Or.inr (congrArg r e)
      · exact Or.inl ((congrArg r e).trans repeatTwo)
  have list : ∀ x, x ∈ [w,p w,r w,p (r w)] := by
    intro x
    rcases coversEveryPair h w x with a|a
    · rcases small x a with e|e <;> simp [e]
    · have u := small (p x) a
      rcases u with e|e <;> have k := congrArg p e <;> rw [pair.inv] at k <;> simp [k]
  have u := reverse pair (single h pair test w)
  have v := other pair u
  have nd : [w,p w,r w,p (r w)].Nodup := by
    simp [(pair.free w).symm,(pair.free (r w)).symm,u.1,u.2,v.1,v.2]
  exact (by decide : ¬ 6 ≤ 4) (minimum h pair test ⟨_,nd,list⟩)

theorem spacing : Spacing r p := ⟨pair,single h pair test,double h pair test⟩

theorem forcePrism (s : Sites X) (six : s.all.length = 6) (x : X) :
    r (r (r x)) = x ∧ p (r (p x)) = r (r x) :=
  prism (spacing h pair test) s six (someOpening h pair test) x

end Generator.Reference

namespace Generator.Reference
open Persistence Separation Visibility

variable {X : Type} {r p : X → X}

/-- From w, each pair has exactly one reachable pole. A fresh survey of
w's own pair is still possible after the first move. -/
def Survey (r p : X → X) (w : X) :=
  (∀ x, Reaches r w x ↔ ¬ Reaches r w (p x)) ∧
  (Reaches r (r w) w ↔ ¬ Reaches r (r w) (p w))

def Anchor (r p : X → X) := ∃ w, Survey r p w ∧ Survey r p (p w)

theorem repeatable {w : X} (a : Survey r p w) : Reaches r (r w) w :=
  a.2.mpr (fun h => (a.1 w).mp (here r w) (walkMore ⟨1,rfl⟩ h))

theorem back {w y : X} (a : Survey r p w) (toY : Reaches r w y) : Reaches r y w := by
  obtain ⟨k,hk⟩ := repeatable a
  obtain ⟨n,rfl⟩ := toY
  have shift (i : Nat) (x : X) : run r i (r x) = r (run r i x) := by
    induction i with
    | zero => rfl
    | succ i ih => rw [run,run,ih]
  induction n with
  | zero => exact here r w
  | succ n ih =>
    obtain ⟨m,hm⟩ := ih
    have t : Reaches r (run r (n+1) w) (r w) :=
      ⟨m,by rw [run,shift,hm]⟩
    exact walkMore t ⟨k,hk⟩

theorem transfer {w y : X} (a : Survey r p w) (path : Reaches r w y) (x : X) :
    Reaches r y x ↔ ¬ Reaches r y (p x) := by
  have eq (z : X) : Reaches r y z ↔ Reaches r w z :=
    ⟨walkMore path,walkMore (back a path)⟩
  rw [eq,eq (p x)]
  exact a.1 x

theorem fromAnchor (a : Anchor r p) : OrbitTest r p := by
  obtain ⟨w,f,g⟩ := a
  intro y x
  by_cases h : Reaches r w y
  · exact transfer f h x
  have t : Reaches r w (p y) := Classical.byContradiction fun k => h ((f.1 y).mpr k)
  apply transfer g _ x
  apply (g.1 y).mpr
  intro u
  have bad := walkMore t (back g u)
  exact (f.1 w).mp (here r w) bad

theorem anchorIff (w : X) : Anchor r p ↔ OrbitTest r p := by
  refine ⟨fromAnchor, fun full => ?_⟩
  exact ⟨w,⟨full w,full (r w) w⟩,⟨full (p w),full (r (p w)) (p w)⟩⟩

theorem derive (pair : Pairs p) (a : Anchor r p) (t : PairTest r p) :
    Spacing r p ∧ (∃ x, Opens r p x) ∧
    (∀ w x, Sustained r (orbit r) w x (p x)) :=
  ⟨spacing (fromAnchor a) pair t,someOpening (fromAnchor a) pair t,
    sustained (fromAnchor a)⟩

/-- Reduce orbit tests on the two concrete controls to finite checks. -/
theorem three (cl : ∀ x, r (r (r x)) = x) (w x : X) :
    Reaches r w x ↔ (w = x ∨ r w = x ∨ r (r w) = x) := by
  constructor
  · rintro ⟨n,rfl⟩
    induction n with
    | zero => exact Or.inl rfl
    | succ n ih =>
      rw [run]
      rcases ih with e|e|e <;> rw [← e] <;> simp [cl]
  · rintro (e|e|e)
    · exact ⟨0,e⟩
    · exact ⟨1,e⟩
    · exact ⟨2,e⟩

open Prism Separation.Examples

theorem realized : Anchor turn cross ∧ PairTest turn cross := by
  constructor
  · apply (anchorIff 0).mpr
    unfold OrbitTest
    simp only [three (r := turn) (by decide)]
    decide
  · exact construct attained.1.toPairs (factor.mpr attained.2)

theorem parallelFails : Anchor parallel cross ∧ ¬ PairTest parallel cross := by
  have h : OrbitTest parallel cross := by
    unfold OrbitTest
    simp only [three (r := parallel) (by decide)]
    decide
  exact ⟨(anchorIff 0).mpr h,fun t => obstruction dropOpening.1.toPairs t dropOpening.2.2.1⟩

theorem pauseFails :
    PairTest Visibility.Controls.pause mate ∧ ¬ Anchor Visibility.Controls.pause mate := by
  obtain ⟨pairs,split,_,_⟩ := Visibility.Controls.singleFails
  have test := construct pairs (factor.mpr ⟨0,split 0⟩)
  exact ⟨test,fun a => (single (fromAnchor a) pairs test 2).1 rfl⟩

/-- Moving alternatives stay readable from both starting poles, even though
one moved reference cannot survey its original pair a second time. -/
def drain (x : Fin 4) : Fin 4 := [0,0,3,2][x.val]!

theorem drainReach (w x : Fin 4) :
    Reaches drain w x ↔ w = x ∨ drain w = x := by
  constructor
  · rintro ⟨n,rfl⟩
    induction n with
    | zero => exact Or.inl rfl
    | succ n ih =>
      rw [run]
      rcases ih with e | e
      · exact Or.inr (congrArg drain e)
      · rw [← e]
        exact (by decide : ∀ z, z = drain (drain z) ∨ drain z = drain (drain z)) w
  · rintro (e|e)
    · exact ⟨0,e⟩
    · exact ⟨1,e⟩

theorem drainRetention (w : Fin 4) (start : w = 1 ∨ w = 3) (x : Fin 4) :
    Sustained drain (orbit drain) w x (mate x) := by
  intro n
  simp [orbit]
  simp only [drainReach]
  have states (k : Nat) : ∀ z, run drain k z = z ∨ run drain k z = drain z :=
    fun z => Or.imp Eq.symm Eq.symm ((drainReach z _).mp ⟨k,rfl⟩)
  cases n with
  | zero =>
    simp only [run]
    rcases start with e | e <;> subst w <;> revert x <;> decide
  | succ k =>
    have all : ∀ a b c u v : Fin 4, (b = u ∨ b = drain u) →
        (c = mate u ∨ c = drain (mate u)) →
        (a = v ∨ a = drain v) → (v = 1 ∨ v = 3) →
        ¬ ((drain a = drain b ∨ drain (drain a) = drain b) ↔
           (drain a = drain c ∨ drain (drain a) = drain c)) := by decide
    exact all _ _ _ _ _ (states k x) (states k (mate x)) (states k w) start

theorem recheckFails :
    PairTest drain mate ∧ Survey drain mate 3 ∧
    (∀ x, Reaches drain 1 x ↔ ¬ Reaches drain 1 (mate x)) ∧
    ¬ Reaches drain (drain 1) 1 ∧ ¬ Reaches drain (drain 1) (mate 1) ∧
    drain 0 = 0 := by
  refine ⟨construct dropSingle.1 (factor.mpr ⟨0,by unfold Opens Apart; decide⟩),?_⟩
  unfold Survey
  simp only [drainReach]
  decide

end Generator.Reference
