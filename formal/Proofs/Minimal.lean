import Std

/- Minimal homogeneous two-operation systems. No external library or group classification. -/
namespace Generator

variable {X : Type}

/-- A finite enumeration without repetitions. -/
structure Sites (X : Type) where
  all : List X
  unique : all.Nodup
  covers : ∀ x, x ∈ all

theorem lengthBound {xs ys : List X} (nd : xs.Nodup)
    (sub : ∀ x, x ∈ xs → x ∈ ys) : xs.length ≤ ys.length := by
  classical
  induction xs generalizing ys with
  | nil => simp
  | cons x xs ih =>
    obtain ⟨hn, ht⟩ := List.nodup_cons.mp nd
    have hx := sub x (by simp)
    have small := ih (ys := ys.erase x) ht (by
      intro y hy
      have ne : y ≠ x := by intro e; subst y; contradiction
      exact (List.mem_erase_of_ne ne).mpr (sub y (by simp [hy])))
    rw [List.length_erase_of_mem hx] at small
    have := List.length_pos_of_mem hx
    simp only [List.length_cons]
    omega

theorem cancel (s : Sites X) (f : X → X) (onto : ∀ z, ∃ t, f t = z)
    {x y : X} (eq : f x = f y) : x = y := by
  classical
  apply Classical.byContradiction
  intro ne
  have h := lengthBound (ys := (s.all.erase x).map f) s.unique (by
    intro z _
    obtain ⟨t, rfl⟩ := onto z
    apply List.mem_map.mpr
    by_cases e : t = x
    · subst t
      exact ⟨y, (List.mem_erase_of_ne (Ne.symm ne)).mpr (s.covers y), eq.symm⟩
    · exact ⟨t, (List.mem_erase_of_ne e).mpr (s.covers t), rfl⟩)
  rw [List.length_map, List.length_erase_of_mem (s.covers x)] at h
  have := List.length_pos_of_mem (s.covers x)
  omega

/-- Every position can be taken to every other while respecting both maps.
Even a commuting endomorphism suffices. A symmetry is a special case. -/
def Uniform (r p : X → X) :=
  ∀ x y : X, ∃ f : X → X, f x = y ∧ (∀ z, f (r z) = r (f z)) ∧
    (∀ z, f (p z) = p (f z))

/-- After a first move, both choices avoid undoing it. -/
def Fork (r p : X → X) :=
  ∃ x y, (y = r x ∨ y = p x) ∧ r y ≠ x ∧ p y ≠ x

/-- Name a move that does not immediately undo itself r. -/
structure Model (r p : X → X) : Prop where
  uniform : Uniform r p
  order : ∃ x, r (p x) ≠ p (r x)
  long : ∃ x, r (r x) ≠ x

variable {r p : X → X}

theorem orient (u : Uniform r p) (o : ∃ x, r (p x) ≠ p (r x))
    (fork : Fork r p) : Model r p ∨ Model p r := by
  obtain ⟨x, y, hy, hr, hp⟩ := fork
  rcases hy with e | e
  · exact Or.inl ⟨u, o, x, e ▸ hr⟩
  · subst y
    obtain ⟨z, hz⟩ := o
    refine Or.inr ⟨?_, ⟨z, Ne.symm hz⟩, x, hp⟩
    intro a b
    obtain ⟨f, t, i, j⟩ := u a b
    exact ⟨f, t, j, i⟩

namespace Model
variable (m : Model r p) (s : Sites X)
include m

theorem diff (x : X) : r (p x) ≠ p (r x) := by
  obtain ⟨z, bad⟩ := m.order
  obtain ⟨f, t, i, j⟩ := m.uniform x z
  intro h
  apply bad
  simpa only [i, j, t] using congrArg f h

theorem two (x : X) : r (r x) ≠ x := by
  obtain ⟨z, bad⟩ := m.long
  obtain ⟨f, t, i, _⟩ := m.uniform x z
  intro h
  apply bad
  simpa only [i, t] using congrArg f h

theorem one (x : X) : r x ≠ x := by
  intro h
  exact m.two x ((congrArg r h).trans h)

include s

theorem ri {x y : X} (h : r x = r y) : x = y := by
  refine cancel s r ?_ h
  intro z
  obtain ⟨f, e, i, _⟩ := m.uniform (r x) z
  exact ⟨f x, (i x).symm.trans e⟩

theorem pi {x y : X} (h : p x = p y) : x = y := by
  refine cancel s p ?_ h
  intro z
  obtain ⟨f, e, _, i⟩ := m.uniform (p x) z
  exact ⟨f x, (i x).symm.trans e⟩

/-- The two triples are disjoint. A relabeling advancing x also advances
its r-orbit, but cannot advance a single point of its p-then-r orbit. -/
theorem separate (x : X) (a b : X)
    (ha : a = x ∨ a = r x ∨ a = r (r x) ∨ a = r (r (r x)))
    (hb : b = p x ∨ b = r (p x) ∨ b = r (r (p x))) : a ≠ b := by
  obtain ⟨f, e, i, j⟩ := m.uniform x (r x)
  have fa : f a = r a := by
    rcases ha with h | h | h | h <;> rw [h] <;> simp only [i, e]
  intro h
  rw [h] at fa
  apply m.diff x
  rcases hb with k | k | k <;> rw [k] at fa <;> simp only [i, j, e] at fa
  · exact fa.symm
  · exact m.ri s fa.symm
  · exact m.ri s (m.ri s fa.symm)

def six (r p : X → X) (x : X) := [x, r x, r (r x), p x, r (p x), r (r (p x))]

theorem distinct (x : X) : (six r p x).Nodup := by
  simp only [six, List.nodup_cons, List.mem_cons, List.not_mem_nil, or_false,
    List.nodup_nil, and_true, not_or]
  repeat' first
    | apply And.intro
    | (apply m.separate s x <;> simp <;> done)
    | exact Ne.symm (m.one _)
    | exact Ne.symm (m.two _)
    | exact id

theorem minimum : 6 ≤ s.all.length := by
  obtain ⟨x, _⟩ := m.order
  exact lengthBound (m.distinct s x) (fun y _ => s.covers y)

variable (size : s.all.length = 6)
include size

theorem exhaustive (x y : X) :
    y = x ∨ y = r x ∨ y = r (r x) ∨ y = p x ∨ y = r (p x) ∨ y = r (r (p x)) := by
  have mem : y ∈ six r p x := by
    apply Classical.byContradiction
    intro no
    have n := List.nodup_cons.mpr ⟨no, m.distinct s x⟩
    have h := lengthBound n (fun z _ => s.covers z)
    rw [size] at h
    exact (by decide : ¬ 7 ≤ 6) h
  simpa [six] using mem

theorem rotate (x : X) : r (r (r x)) = x := by
  rcases m.exhaustive s size x (r (r (r x))) with e|e|e|e|e|e
  · exact e
  · exact False.elim (m.two (r x) e)
  · exact False.elim (m.one (r (r x)) e)
  all_goals exact False.elim (m.separate s x _ _ (by right; right; right; rfl) (by simp) e)

/-- A crossing must take a successor to the predecessor on the other side. -/
theorem reverse (x : X) : p (r x) = r (r (p x)) := by
  have exit := fun a (h : a = r x ∨ a = r (r x) ∨ a = r (r (r x)) ∨
      a = r (r (r (r x)))) => m.separate s (r x) a _ h (Or.inl rfl)
  rcases m.exhaustive s size x (p (r x)) with e|e|e|e|e|e
  · exact False.elim (exit x (Or.inr (Or.inr (Or.inl (m.rotate s size x).symm))) e.symm)
  · exact False.elim (exit _ (Or.inl rfl) e.symm)
  · exact False.elim (exit _ (Or.inr (Or.inl rfl)) e.symm)
  · exact False.elim (m.one x (m.pi s e))
  · exact False.elim (m.diff x e.symm)
  · exact e

theorem exchange (x : X) : p (p x) = x := by
  have exit := m.separate s (p x)
  rcases m.exhaustive s size x (p (p x)) with e|e|e|e|e|e
  · exact e
  · obtain ⟨f, t, i, j⟩ := m.uniform x (p x)
    have h := congrArg f e
    simp only [i, j, t] at h
    rw [e] at h
    exact False.elim (m.diff x h.symm)
  · obtain ⟨f, t, i, j⟩ := m.uniform x (p x)
    have h := congrArg f e
    simp only [i, j, t] at h
    rw [e] at h
    rw [m.reverse s size (r x), m.reverse s size x, m.rotate s size (p x)] at h
    exact False.elim (m.one (r (p x)) h.symm)
  all_goals exact False.elim (exit _ _ (by simp) (Or.inl rfl) e.symm)

theorem prism (x : X) : p (r (p x)) = r (r x) := by
  rw [m.reverse s size, m.exchange s size]

end Model
end Generator

namespace Generator.Prism

/-- Positions 0,1,2 are A,B,C and 3,4,5 their respective mates. -/
abbrev Node := Fin 6

def turn (x : Node) : Node :=
  match x with
  | 0 => 1 | 1 => 2 | 2 => 0 | 3 => 5 | 4 => 3 | 5 => 4

def cross (x : Node) : Node := x + 3

def sites : Sites Node :=
  ⟨[0,1,2,3,4,5], by decide, by decide⟩

/-- Reflect coordinates if the chosen positions are on opposite sheets. -/
def align (x y z : Node) : Node :=
  let flip := (x.val / 3 != y.val / 3)
  let base := if flip then 1 - z.val / 3 else z.val / 3
  let off := if flip then x.val + 6 - z.val else z.val + 6 - x.val
  ⟨(3 * base + (y.val + off) % 3) % 6, by omega⟩

set_option maxRecDepth 4096 in
set_option maxHeartbeats 1000000 in
theorem homogeneous : Uniform turn cross := by
  have h : ∀ x y : Node, align x y x = y ∧
      (∀ z, align x y (turn z) = turn (align x y z)) ∧
      (∀ z, align x y (cross z) = cross (align x y z)) := by decide
  exact fun x y => ⟨align x y, h x y⟩

theorem attainable : Model turn cross ∧ Fork turn cross ∧ sites.all.length = 6 :=
  ⟨⟨homogeneous, ⟨0, by decide⟩, ⟨0, by decide⟩⟩,
    ⟨0, 1, Or.inl rfl, by decide, by decide⟩, rfl⟩

theorem connected : ∀ x y : Node, y ∈ Model.six turn cross x := by decide

end Generator.Prism

namespace Generator
variable {X : Type} {r p : X → X}

/-- Any admissible two-operation system has at least six positions. -/
theorem lowerBound (s : Sites X) (u : Uniform r p)
    (order : ∃ x, r (p x) ≠ p (r x)) (fork : Fork r p) :
    6 ≤ s.all.length := by
  rcases orient u order fork with m | m <;> exact m.minimum s

/-- true is a crossing and false an advance. -/
def step (r p : X → X) (x : X) (b : Bool) := if b then p x else r x

theorem onlyRetrace (m : Model r p) (s : Sites X) (h : s.all.length = 6)
    (x : X) (a b : Bool) :
    step r p (step r p x a) b = x ↔ a = true ∧ b = true := by
  have neq : r (p x) ≠ x := Ne.symm (m.separate s x _ _ (Or.inl rfl) (by simp))
  have ne2 : r (r (p x)) ≠ x := Ne.symm (m.separate s x _ _ (Or.inl rfl) (by simp))
  cases a <;> cases b <;>
    simp [step, m.two, m.exchange s h, m.reverse s h, neq, ne2]

/- History tree. A child is counted only if the second move does not
return to the first position. A one-step history has no such restriction. -/
variable [DecidableEq X]

def branches (r p : X → X) : Nat → X → Bool → Nat
  | 0, _, _ => 1
  | n+1, x, a =>
    let y := step r p x a
    let go := fun b => if step r p y b = x then 0 else branches r p n y b
    go false + go true

def paths (r p : X → X) : Nat → X → Nat
  | 0, _ => 1
  | n+1, x => branches r p n x false + branches r p n x true

def fib : Nat → Nat
  | 0 => 0
  | 1 => 1
  | n+2 => fib (n+1) + fib n

theorem branchesFib (m : Model r p) (s : Sites X) (h : s.all.length = 6) (n : Nat) (x : X) :
    branches r p n x false = fib (n+2) ∧ branches r p n x true = fib (n+1) := by
  induction n generalizing x with
  | zero => exact ⟨rfl,rfl⟩
  | succ n ih =>
    simp only [branches, onlyRetrace m s h, Bool.false_eq_true,
      true_and, false_and, and_false, and_true, ↓reduceIte, Nat.add_zero]
    rw [(ih _).1, (ih _).2, (ih _).1]
    exact ⟨rfl, rfl⟩

theorem count (m : Model r p) (s : Sites X) (h : s.all.length = 6) (n : Nat) (x : X) :
    paths r p n x = fib (n+2) := by
  cases n with
  | zero => rfl
  | succ k =>
    rw [paths, (branchesFib m s h k x).1, (branchesFib m s h k x).2]
    rfl

end Generator
