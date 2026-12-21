import Proofs.Loshi

namespace Generator.Renewal
open Reference Persistence Separation Loshi
variable {X : Type} {r p : X → X} {x : X}

/-- Each site can distinguish itself from its mate by forward reachability.
This requires no observations about any other pair. -/
def SelfTest (r p : X → X) := ∀ u, ¬ Reaches r u (p u)

/-- A return after leaving, without reducing to a fixed point or a two-cycle. -/
def Renews (r : X → X) (x : X) := Reaches r (r x) x ∧ r (r x) ≠ x

theorem shift (r : X → X) (n : Nat) (y : X) : run r n (r y) = r (run r n y) := by
  induction n with
  | zero => rfl
  | succ n ih => rw [run,run,ih]

theorem advance {u : X} (cycle : Renews r u) : Renews r (r u) := by
  obtain ⟨⟨k,e⟩,ne⟩ := cycle
  refine ⟨⟨k,by rw [shift,e]⟩,fun short => ne ?_⟩
  have h := congrArg (run r k) short
  rwa [shift,shift,e] at h

theorem along (cycle : Renews r x) {y : X} (path : Reaches r x y) :
    Renews r y ∧ Reaches r y x := by
  obtain ⟨n,rfl⟩ := path
  induction n with
  | zero => exact ⟨cycle,here r x⟩
  | succ n ih => exact ⟨advance ih.1,walkMore ih.1.1 ih.2⟩

variable (pair : Pairs p) (self : SelfTest r p) (cycle : Renews r x)
include self cycle

theorem first : Apart p (r x) x := by
  exact ⟨fun e => cycle.2 ((congrArg r e).trans e),fun e => self x ⟨1,e⟩⟩

theorem second : Apart p (r (r x)) x := ⟨cycle.2,fun e => self x ⟨2,e⟩⟩

include pair
theorem distinct : (Separation.six r p x).Nodup := by
  have a := reverse pair (first self cycle)
  have b := reverse pair (second self cycle)
  have c := reverse pair (first self (advance cycle))
  have d := other pair a
  have e := other pair b
  have f := other pair c
  simp [Separation.six, (pair.free x).symm, (pair.free (r x)).symm,
    (pair.free (r (r x))).symm,a.1,a.2,b.1,b.2,c.1,c.2,d.1,d.2,e.1,e.2,f.1,f.2]

theorem minimum (s : Sites X) : 6 ≤ s.all.length :=
  lengthBound (distinct pair self cycle) (fun z _ => s.covers z)

theorem reply (answer : Answer r p x) : r (p (r x)) = p x := by
  have d := second self cycle
  rcases answer with (e|e)|(e|e)
  · exact (d.1 e).elim
  · exact (d.2 e).elim
  · have opposite : Reaches r (p (r x)) (r x) :=
      ⟨2,show r (r (p (r x))) = r x from congrArg r e⟩
    exact (self (p (r x)) (by rw [pair.inv]; exact opposite)).elim
  · exact e

/- Only the acts on this orbit need a reply. -/
variable (answers : ∀ y, Reaches r x y → Answer r p y)
include answers

theorem mirror {u v : X} (start : Reaches r x u) (path : Reaches r u v) :
    Reaches r (p v) (p u) := by
  obtain ⟨n,rfl⟩ := path
  induction n with
  | zero => exact here r _
  | succ n ih =>
    have atN := walkMore start (show Reaches r u (run r n u) from ⟨n,rfl⟩)
    exact walkMore ⟨1,reply pair self (along cycle atN).1 (answers _ atN)⟩ ih

theorem readable : PairTest r p :=
  localTest pair (self x) (answers x (here r x)) cycle.2

theorem bothWays {y : X} (path : Reaches r x y) :
    Reaches r (p x) (p y) ∧ Reaches r (p y) (p x) :=
  ⟨mirror pair self cycle answers path (along cycle path).2,
   mirror pair self cycle answers (here r x) path⟩

omit answers in
theorem disjoint (y : X) : ¬ (Reaches r x y ∧ Reaches r (p x) y) := by
  rintro ⟨a,b⟩
  have t := walkMore b (along cycle a).2
  exact self (p x) (by rw [pair.inv]; exact t)

theorem surveyIfCovered (all : ∀ y, Reaches r x y ∨ Reaches r x (p y)) :
    Anchor r p := by
  have one (y : X) : Reaches r x y ↔ ¬ Reaches r x (p y) := by
    constructor
    · exact fun a b => self y (walkMore (along cycle a).2 b)
    · exact fun n => (all y).resolve_right n
  have two (y : X) : Reaches r (p x) y ↔ ¬ Reaches r (p x) (p y) := by
    constructor
    · intro a b
      rcases all y with h|h
      · exact disjoint pair self cycle y ⟨h,a⟩
      · exact disjoint pair self cycle (p y) ⟨h,b⟩
    · intro no
      rcases all y with h|h
      · exact (no (bothWays pair self cycle answers h).1).elim
      · simpa only [pair.inv] using (bothWays pair self cycle answers h).1
  have rev := bothWays pair self cycle answers (show Reaches r x (r x) from ⟨1,rfl⟩)
  have ret : Reaches r (r (p x)) (p x) := by
    obtain ⟨n,e⟩ := rev.1
    exact ⟨n,by rw [shift,e,reply pair self cycle (answers x (here r x))]⟩
  have check (z : X) (back : Reaches r (r z) z) :
      Reaches r (r z) z ↔ ¬ Reaches r (r z) (p z) :=
    ⟨fun _ t => self z (walkMore ⟨1,rfl⟩ t), fun _ => back⟩
  exact ⟨x,⟨one,check x cycle.1⟩,⟨two,check (p x) ret⟩⟩

theorem recoverAnchor (s : Sites X) (size : s.all.length = 6) : Anchor r p := by
  apply surveyIfCovered pair self cycle answers
  intro y
  have mem : y ∈ Separation.six r p x := by
    apply Classical.byContradiction
    intro no
    have nd := List.nodup_cons.mpr ⟨no,distinct pair self cycle⟩
    have bad := lengthBound nd (fun z _ => s.covers z)
    rw [size] at bad
    exact (by decide : ¬ 7 ≤ 6) bad
  simp only [Separation.six,List.mem_cons,List.not_mem_nil,or_false] at mem
  rcases mem with e|e|e|e|e|e <;> subst y
  · exact Or.inl (here r x)
  · rw [pair.inv]; exact Or.inr (here r x)
  · exact Or.inl ⟨1,rfl⟩
  · rw [pair.inv]; exact Or.inr ⟨1,rfl⟩
  · exact Or.inl ⟨2,rfl⟩
  · rw [pair.inv]; exact Or.inr ⟨2,rfl⟩

theorem prism (s : Sites X) (size : s.all.length = 6) (y : X) :
    r (r (r y)) = y ∧ p (r (p y)) = r (r y) :=
  forcePrism (fromAnchor (recoverAnchor pair self cycle answers s size)) pair
    (readable pair self cycle answers) s size y

end Generator.Renewal

namespace Generator.Renewal.Controls
open Reference Persistence Separation.Examples Loshi

def leak (x : Fin 4) : Fin 4 := [1,3,2,0][x.val]!
def stop (x : Fin 4) : Fin 4 := [1,1,2,2][x.val]!

/-- Checking the origin alone misses a different pair on its circuit. -/
theorem leakControl : Renews leak 0 ∧ Reciprocal leak mate ∧
    ¬ Reaches leak 0 (mate 0) ∧ ¬ SelfTest leak mate := by
  refine ⟨⟨⟨2,rfl⟩,by decide⟩,by unfold Reciprocal Answer; decide,?_,fun s => s 1 ⟨1,rfl⟩⟩
  rw [three (r := leak) (by decide)]
  decide

theorem stopControl : SelfTest stop mate ∧ Reciprocal stop mate ∧ Progress stop ∧
    ¬ ∃ x, Renews stop x := by
  have k (n : Nat) (x : Fin 4) : run stop n (stop x) = stop x := by
    induction n with
    | zero => rfl
    | succ n ih => rw [run,ih]; exact (by decide : ∀ y, stop (stop y) = stop y) x
  refine ⟨?_,by unfold Reciprocal Answer; decide,⟨0,by decide⟩,?_⟩
  · rintro x ⟨n,e⟩
    cases n with
    | zero => exact dropSingle.1.free x e.symm
    | succ n =>
      rw [run,← shift stop n x,k] at e
      exact (by decide : ∀ z, stop z ≠ mate z) x e
  · rintro ⟨x,⟨n,e⟩,ne⟩
    rw [k] at e
    exact ne ((congrArg stop e).trans e)

theorem attained : SelfTest Prism.turn Prism.cross ∧ Renews Prism.turn 0 ∧
    Reciprocal Prism.turn Prism.cross :=
  ⟨excludes (fromAnchor realized.1),⟨⟨2,rfl⟩,by decide⟩,examplePrism.2.1⟩

end Generator.Renewal.Controls
