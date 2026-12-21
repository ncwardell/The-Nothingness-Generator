import Proofs.LocalCount

namespace Generator.Separation

variable {X : Type} {r p : X → X}

/-- Outside the pair occupied by b. -/
def Apart (p : X → X) (a b : X) := a ≠ b ∧ a ≠ p b

structure Pairs (p : X → X) : Prop where
  inv : ∀ x, p (p x) = x
  free : ∀ x, p x ≠ x

/-- The first and second advances must stay out of the initial pair. -/
structure Spacing (r p : X → X) : Prop extends Pairs p where
  single : ∀ x, Apart p (r x) x
  double : ∀ x, Apart p (r (r x)) x

/-- Advancing both members of any pair reaches two different pairs. -/
def Split (r p : X → X) := ∀ x, Apart p (r (p x)) (r x)

theorem reverse (h : Pairs p) {a b : X} (d : Apart p a b) : Apart p b a := by
  refine ⟨d.1.symm, fun e => d.2 ?_⟩
  rw [e, h.inv]

theorem other (h : Pairs p) {a b : X} (d : Apart p a b) : Apart p (p a) b := by
  constructor
  · intro e
    apply d.2
    rw [← e, h.inv]
  · intro e
    apply d.1
    have t := congrArg p e
    rwa [h.inv, h.inv] at t

variable (h : Spacing r p)
include h

def six (r p : X → X) (x : X) := [x,p x,r x,p (r x),r (r x),p (r (r x))]

theorem distinct (x : X) : (six r p x).Nodup := by
  have a := reverse h.toPairs (h.single x)
  have b := reverse h.toPairs (h.double x)
  have c := reverse h.toPairs (h.single (r x))
  have d := other h.toPairs a
  have e := other h.toPairs b
  have f := other h.toPairs c
  simp [six, (h.free x).symm, (h.free (r x)).symm, (h.free (r (r x))).symm,
    a.1,a.2,b.1,b.2,c.1,c.2,d.1,d.2,e.1,e.2,f.1,f.2]

theorem minimum (s : Sites X) (x : X) : 6 ≤ s.all.length :=
  lengthBound (distinct h x) (fun z _ => s.covers z)

theorem counts [DecidableEq X] : ∀ n x, paths r p n x = fib (n+2) := by
  apply LocalCount.allLengths
  intro x
  have e := other h.toPairs (h.single x)
  simp [LocalCount.Back, step, h.inv, e.1, (h.double x).1]

variable (s : Sites X) (size : s.all.length = 6)
include size

theorem cover (x y : X) : y = x ∨ y = p x ∨ y = r x ∨ y = p (r x) ∨
    y = r (r x) ∨ y = p (r (r x)) := by
  have mem : y ∈ six r p x := by
    apply Classical.byContradiction
    intro no
    have n := List.nodup_cons.mpr ⟨no, distinct h x⟩
    have k := lengthBound n (fun z _ => s.covers z)
    rw [size] at k
    exact (by decide : ¬ 7 ≤ 6) k
  simpa [six] using mem

theorem cyclePairs (x : X) : r (r (r x)) = x ∨ r (r (r x)) = p x := by
  have a := h.double (r x)
  have b := h.single (r (r x))
  simpa only [a.1, a.2, b.1, b.2, or_false] using cover h s size x (r (r (r x)))

/-- Even before imposing Split, the three two-step nonreturn words are
readable iff the two mixed orders differ. -/
theorem decodeIff (x : X) :
    [r (r x), p (r x), r (p x)].Nodup ↔ r (p x) ≠ p (r x) := by
  have a := h.single (r x)
  have d := h.double (p x)
  unfold Apart at d
  rw [h.inv] at d
  have b : r (r x) ≠ r (p x) := by
    intro e
    have t := cyclePairs h s size x
    rw [e] at t
    exact t.elim d.2 d.1
  simp [a.2, b, eq_comm]

/-- At a single pair the two outgoing advances reach different pairs. -/
def Opens (r p : X → X) (x : X) := Apart p (r (p x)) (r x)

omit size in
theorem partner {x : X} (one : Opens r p x) : Opens r p (p x) := by
  unfold Opens
  rw [h.inv]
  exact reverse h.toPairs one

theorem reverseAt {x : X} (one : Opens r p x) : r (p x) = p (r (r x)) := by
  have a := h.single (p x)
  unfold Apart at a
  rw [h.inv] at a
  have c := (decodeIff h s size x).mpr one.2
  have d : r (p x) ≠ r (r x) := by
    intro e
    exact (List.nodup_cons.mp c).1 (by simp [e])
  simpa only [a.1, a.2, one.1, one.2, d, false_or] using cover h s size x (r (p x))

theorem closeAt {x : X} (one : Opens r p x) : r (r (r x)) = x := by
  rcases cyclePairs h s size x with k | k
  · exact k
  · have bad := (h.double (r (r x))).2
    rw [k, reverseAt h s size one] at bad
    exact (bad rfl).elim

theorem advance {x : X} (one : Opens r p x) : Opens r p (r x) := by
  have alt := partner h one
  have e := reverseAt h s size alt
  rw [h.inv] at e
  have t : p (r x) = r (r (p x)) := by rw [e, h.inv]
  unfold Opens
  rw [t, closeAt h s size alt]
  exact other h.toPairs (reverse h.toPairs (h.double x))

/-- A single readable pair propagates around both triangles. -/
theorem propagate (one : ∃ x, Opens r p x) : Split r p := by
  obtain ⟨x, a⟩ := one
  have b := advance h s size a
  have c := advance h s size b
  intro y
  rcases cover h s size x y with e | e | e | e | e | e <;> subst y
  · exact a
  · exact partner h a
  · exact b
  · exact partner h b
  · exact c
  · exact partner h c

theorem prism (one : ∃ x, Opens r p x) (y : X) :
    r (r (r y)) = y ∧ p (r (p y)) = r (r y) := by
  have a := propagate h s size one y
  exact ⟨closeAt h s size a, by rw [reverseAt h s size a, h.inv]⟩

omit h size in
/-- A second proof of the size bound needs no condition on repeated turns. -/
theorem minimumFromOne (pair : Pairs p) (single : ∀ y, Apart p (r y) y)
    (one : ∃ x, Opens r p x) (sites : Sites X) : 6 ≤ sites.all.length := by
  obtain ⟨x,t⟩ := one
  have a := reverse pair (single x)
  have g := single (p x)
  unfold Apart at g
  rw [pair.inv] at g
  have b := reverse pair (show Apart p (r (p x)) x from ⟨g.2,g.1⟩)
  have c := reverse pair t
  have d := other pair a
  have e := other pair b
  have f := other pair c
  refine lengthBound (xs := [x,p x,r x,p (r x),r (p x),p (r (p x))]) ?_
    (fun z _ => sites.covers z)
  simp [(pair.free x).symm, (pair.free (r x)).symm, (pair.free (r (p x))).symm,
    a.1,a.2,b.1,b.2,c.1,c.2,d.1,d.2,e.1,e.2,f.1,f.2]

end Generator.Separation

namespace Generator.Separation.Examples
open Prism

theorem attained : Spacing turn cross ∧ (∃ x, Opens turn cross x) := by
  unfold Opens Apart
  exact ⟨⟨⟨by decide, by decide⟩, by unfold Apart; decide, by unfold Apart; decide⟩,
    ⟨0, by decide⟩⟩

/-- One step may stay in the starting pair. Four sites now suffice. -/
def small (x : Fin 4) : Fin 4 := [1,3,0,2][x.val]!
def mate (x : Fin 4) := x+2

theorem dropSingle : Pairs mate ∧ (∀ x, Apart mate (small (small x)) x) ∧
    (∃ x, Opens small mate x) ∧ ¬ (∀ x, Apart mate (small x) x) := by
  unfold Opens Apart
  exact ⟨⟨by decide, by decide⟩,by decide,⟨0,by decide⟩,by decide⟩

/-- One pair opens, but some two-step walks return. -/
def bounce (x : Node) : Node := [1,0,0,1,0,1][x.val]!

theorem dropDouble : Pairs cross ∧ (∀ x, Apart cross (bounce x) x) ∧
    (∃ x, Opens bounce cross x) ∧ bounce (bounce 0) = 0 ∧
    bounce (bounce (bounce 0)) ≠ 0 := by
  unfold Opens Apart
  exact ⟨⟨by decide,by decide⟩,by decide,⟨2,by decide⟩,by decide,by decide⟩

/-- Both triangles turn in the same sense. The count survives. -/
def parallel (x : Node) : Node := [1,2,0,4,5,3][x.val]!

theorem dropOpening : Spacing parallel cross ∧ ¬ (∃ x, Opens parallel cross x) ∧
    (∀ x, parallel (cross x) = cross (parallel x)) ∧
    cross (parallel (cross 0)) ≠ parallel (parallel 0) := by
  unfold Opens Apart
  exact ⟨⟨⟨by decide,by decide⟩,by unfold Apart; decide,by unfold Apart; decide⟩,
    (fun ⟨x,h⟩ => h.2 ((by decide : ∀ y, parallel (cross y) = cross (parallel y)) x)),by decide,by decide⟩

/-- Beyond the minimum, even a global split does not imply triangles. -/
def around (x : Fin 8) : Fin 8 := [1,2,3,0,7,4,5,6][x.val]!
def opposite (x : Fin 8) := x+4

theorem larger : Spacing around opposite ∧ Split around opposite ∧
    around (around (around 0)) ≠ 0 := by
  unfold Split Apart
  exact ⟨⟨⟨by decide,by decide⟩,by unfold Apart; decide,by unfold Apart; decide⟩,
    by decide,by decide⟩

end Generator.Separation.Examples
