import Proofs.Shiloshi

/- A different observation model for Shiloshi. Keep only membership in
each act. There are no sender, receiver, first-act or second-act labels
in the comparison itself. -/
namespace Generator.Shared
open Persistence Renewal Reference Separation Loshi

variable {X : Type} {r p : X → X} {x : X}

def members (a b u : X) := u = a ∨ u = b
def both (s t : X → Prop) (u : X) := s u ∧ t u

theorem noRoles (a b c d : X) :
    both (members a b) (members c d) = both (members d c) (members b a) := by
  funext u
  apply propext
  simp only [both,members,or_comm,and_comm]

/-- Two genuine encounters. The participants shared by both single out
the site that switched roles, without being told either endpoint order. -/
def Recognize (a b c : X) :=
  a ≠ b ∧ b ≠ c ∧ (∀ u, both (members a b) (members b c) u ↔ u = b)

def Sees (r : X → X) (x : X) := Recognize x (r x) (r (r x))

theorem exactly (a b c : X) : Recognize a b c ↔ a ≠ b ∧ b ≠ c ∧ a ≠ c := by
  constructor
  · rintro ⟨ab,bc,f⟩
    exact ⟨ab,bc,fun e => ab ((f a).mp ⟨Or.inl rfl, Or.inr e⟩)⟩
  · rintro ⟨ab,bc,ac⟩
    refine ⟨ab,bc,fun u => ⟨?_,fun e => ⟨Or.inr e,Or.inl e⟩⟩⟩
    rintro ⟨h,g⟩
    rcases h with e|e
    · exact g.resolve_right (fun k => ac (e.symm.trans k))
    · exact e

/-- A site and its predecessor can have different roles but identical
unordered observations. No fixed decoder of these two inputs can recover
the middle at both phases of a moving two-cycle. -/
theorem noDecoder {a b : X} (ne : a ≠ b)
    (decode : (X → Prop) → (X → Prop) → X) :
    ¬ (decode (members a b) (members b a) = b ∧
       decode (members b a) (members a b) = a) := by
  have e : members a b = members b a := by
    funext u
    exact propext (or_comm)
  rw [e]
  exact fun h => ne (h.2.symm.trans h.1)

theorem seesIff : Sees r x ↔ r (r x) ≠ x ∧ r (r x) ≠ r x := by
  rw [Sees,exactly]
  constructor
  · exact fun h => ⟨h.2.2.symm,h.2.1.symm⟩
  · exact fun h => ⟨fun e => h.2 (congrArg r e.symm),h.2.symm,h.1.symm⟩

theorem renewalIff : Renews r x ↔ Reaches r (r x) x ∧ Sees r x := by
  constructor
  · intro cy
    refine ⟨cy.1,seesIff.mpr ⟨cy.2,?_⟩⟩
    intro e
    exact (advance cy).2 ((congrArg r e).trans e)
  · exact fun h => ⟨h.1,(seesIff.mp h.2).1⟩

/-- A later success rules out both immediate return and stasis at every
earlier point of the same deterministic history. -/
theorem earlier (n : Nat) (h : Sees r (run r n x)) : Sees r x := by
  apply seesIff.mpr
  obtain ⟨a,b⟩ := seesIff.mp h
  simp only [← shift r] at a b
  exact ⟨fun e => a (congrArg (run r n) e),fun e => b (congrArg (run r n) e)⟩

theorem add (r : X → X) (i k : Nat) (x : X) :
    run r (i+k) x = run r k (run r i x) := by
  induction k with
  | zero => rfl
  | succ k ih => rw [← Nat.add_assoc,run,run,ih]

theorem later {i j : Nat} (le : i ≤ j) : Reaches r (run r i x) (run r j x) := by
  obtain ⟨n,rfl⟩ := Nat.le.dest le
  exact ⟨n,(add r i n x).symm⟩

theorem repeated {i j : Nat} (lt : i < j) (e : run r i x = run r j x) :
    Reaches r (r (run r i x)) (run r i x) := by
  have t := later (r := r) (x := x) (i := i+1) (j := j) lt
  rwa [← e,run] at t

/-- Without renewal at a successful test at k, the whole prefix through
k+2 must be free of repetitions. -/
theorem fresh {k : Nat} (yes : Sees r (run r k x)) (no : ¬ Renews r (run r k x)) :
    ((List.range (k+3)).map (fun i => run r i x)).Nodup := by
  unfold List.Nodup
  apply List.pairwise_map.mpr
  apply List.Pairwise.imp_of_mem _ List.pairwise_lt_range
  intro i j _ hj lt
  have jlt := List.mem_range.mp hj
  intro e
  by_cases le : i ≤ k
  · have reach := later (r := r) (x := x) le
    have sees : Sees r (run r i x) := by
      obtain ⟨n,eq⟩ := reach
      exact earlier n (by rwa [eq])
    exact no (along (renewalIff.mpr ⟨repeated lt e,sees⟩) reach).1
  · have hi : i = k+1 := by omega
    have hj' : j = k+2 := by omega
    subst i; subst j
    exact (seesIff.mp yes).2 e.symm

theorem finiteTest (s : Sites X) (k : Nat) (late : s.all.length < k+3)
    (yes : Sees r (run r k x)) : Renews r (run r k x) := by
  apply Classical.byContradiction
  intro no
  have b := lengthBound (fresh yes no) (fun z _ => s.covers z)
  rw [List.length_map,List.length_range] at b
  omega

theorem pairedTest (pair : Pairs p) (self : SelfTest r p) (s : Sites X)
    (k : Nat) (late : s.all.length < 2*(k+3))
    (yes : Sees r (run r k x)) : Renews r (run r k x) := by
  apply Classical.byContradiction
  intro no
  let xs := (List.range (k+3)).map (fun i => run r i x)
  have nd : xs.Nodup := fresh yes no
  have bothLists : (xs ++ xs.map p).Nodup := by
    unfold List.Nodup
    apply List.pairwise_append.mpr
    refine ⟨nd,List.pairwise_map.mpr (List.Pairwise.imp ?_ nd),?_⟩
    · intro a b ne e
      have eq := congrArg p e
      rw [pair.inv,pair.inv] at eq
      exact ne eq
    · intro u hu v hv
      obtain ⟨i,_,rfl⟩ := List.mem_map.mp hu
      obtain ⟨z,hz,rfl⟩ := List.mem_map.mp hv
      obtain ⟨j,_,rfl⟩ := List.mem_map.mp hz
      intro eq
      rcases Nat.le_total i j with le|le
      · have t := later (r := r) (x := x) le
        exact self (run r i x) (by rw [eq,pair.inv,← eq]; exact t)
      · have t := later (r := r) (x := x) le
        exact self (run r j x) (by rwa [← eq])
  have b := lengthBound bothLists (fun z _ => s.covers z)
  simp only [xs,List.length_append,List.length_map,List.length_range] at b
  omega

/-- Even arbitrarily late, possibly sporadic successes suffice. -/
def Persists (r : X → X) (x : X) :=
  ∀ n : Nat, ∃ k, n ≤ k ∧ Sees r (run r k x)

theorem neverLost : Persists r x ↔ ∀ n, Sees r (run r n x) := by
  constructor
  · intro h n
    obtain ⟨k,le,yes⟩ := h n
    obtain ⟨j,e⟩ := later (r := r) (x := x) le
    exact earlier j (by rwa [e])
  · exact fun h n => ⟨n,Nat.le_refl _,h n⟩

theorem finiteIff (s : Sites X) :
    Persists r x ↔ ∃ y, Reaches r x y ∧ Renews r y := by
  constructor
  · intro h
    obtain ⟨k,le,yes⟩ := h s.all.length
    exact ⟨_,⟨k,rfl⟩,finiteTest s k (by omega) yes⟩
  · rintro ⟨_,⟨m,rfl⟩,cy⟩ n
    have step : Reaches r (run r m x) (run r (m+n) x) := later (by omega)
    exact ⟨m+n,by omega,(renewalIff.mp (along cy step).1).2⟩

/-- The paired finite-state result uses no assumption of reciprocity.
An external clock, a prescribed period and the initial site's return are
not arguments of the recognition test. -/
theorem sustainedMinimum (s : Sites X) (pair : Pairs p) (self : SelfTest r p)
    (h : Persists r x) : 6 ≤ s.all.length := by
  obtain ⟨_,_,cy⟩ := (finiteIff s).mp h
  exact Renewal.minimum pair self cy s

theorem sixTest (s : Sites X) (size : s.all.length = 6) (pair : Pairs p)
    (self : SelfTest r p) (back : ∀ y, Reaches r x y → Answer r p y)
    (yes : Sees r (r x)) (z : X) :
    r (r (r z)) = z ∧ p (r (p z)) = r (r z) := by
  have cy := pairedTest (x := x) pair self s 1 (by omega) yes
  exact Renewal.prism pair self cy
    (fun y path => back y (walkMore ⟨1,rfl⟩ path)) s size z

open Shiloshi

/-- A single decoder works at every site with no extra register. -/
def Remembers (r : X → X) :=
  ∃ read : X → Record X, ∀ y, read (r y) = view r 1 y

theorem remembersIff : Remembers r ↔ ∃ prev : X → X, ∀ y, prev (r y) = y := by
  constructor
  · rintro ⟨read,f⟩
    exact ⟨fun y => source (read y),fun y => (congrArg Shiloshi.source (f y)).trans (endpoints 1 y).1⟩
  · rintro ⟨prev,f⟩
    exact ⟨fun y => view r 1 (prev y),fun y => congrArg (view r 1) (f y)⟩

theorem cancelPast (mem : Remembers r) (n : Nat) {a b : X}
    (eq : run r n a = run r n b) : a = b := by
  obtain ⟨prev,left⟩ := remembersIff.mp mem
  induction n with
  | zero => exact eq
  | succ n ih =>
    have t := congrArg prev eq
    rw [run,run,left,left] at t
    exact ih t

/-- Exact recall also rules out a transient prefix on a finite set. -/
theorem recallReturns (s : Sites X) (mem : Remembers r) (u : X) : Reaches r (r u) u := by
  apply Classical.byContradiction
  intro no
  have nd : ((List.range (s.all.length+1)).map (fun i => run r i u)).Nodup := by
    unfold List.Nodup
    apply List.pairwise_map.mpr
    apply List.Pairwise.imp _ List.pairwise_lt_range
    intro i j lt eq
    obtain ⟨m,h⟩ := repeated lt eq
    apply no
    refine ⟨m,cancelPast mem i ?_⟩
    have commute (k : Nat) (z : X) : run r i (run r k z) = run r k (run r i z) := by
      rw [← add,← add,Nat.add_comm]
    rw [commute,shift]
    exact h
  have b := lengthBound nd (fun z _ => s.covers z)
  rw [List.length_map,List.length_range] at b
  omega

theorem recallIff (s : Sites X) (mem : Remembers r) :
    Sees r x ↔ Renews r x :=
  ⟨fun t => renewalIff.mpr ⟨recallReturns s mem x,t⟩,fun h => (renewalIff.mp h).2⟩

theorem echoMemory : Remembers echo ∧ ∀ z, ¬ Sees echo z :=
  ⟨⟨recover 1,recoverPast 1⟩,fun z h => (seesIff.mp h).1 (twice z)⟩

namespace Controls

open Prism

/-- 0 → 1 → 2 → 1 and 5 → 4 → 3 → 3. The first window works at 0. -/
def tail (x : Node) : Node := [1,2,1,3,3,4][x.val]!

theorem transient : SelfTest tail cross ∧ Reciprocal tail cross ∧
    Sees tail 0 ∧ ¬ Sees tail (tail 0) ∧ ¬ Remembers tail ∧ ¬ ∃ x, Renews tail x := by
  have side (x : Node) : x.val / 3 = (tail x).val / 3 := by revert x; decide
  have stays (x : Node) (n : Nat) : x.val / 3 = (run tail n x).val / 3 := by
    induction n with
    | zero => rfl
    | succ n ih => exact ih.trans (side _)
  have short (x : Node) : tail (tail (tail (tail x))) = tail (tail x) := by
    revert x; decide
  refine ⟨?_,by unfold Reciprocal Answer; decide, seesIff.mpr (by decide),
    fun h => (seesIff.mp h).1 rfl,?_,?_⟩
  · rintro u ⟨n,e⟩
    have g := stays u n
    rw [e] at g
    exact (by decide : ∀ z : Node, z.val / 3 ≠ (cross z).val / 3) u g
  · intro m
    exact (by decide : (0 : Node) ≠ 2) (cancelPast m 1 (a := 0) (b := 2) rfl)
  · rintro ⟨y,h⟩
    exact (advance (advance h)).2 (short y)

/-- Two opposite unbounded walks. Both have exact recall and a unique
common participant at every step. Neither has a return. -/
abbrev Line := Int × Bool
def move (x : Line) : Line := if x.2 then (x.1+1,true) else (x.1-1,false)
def flip (x : Line) : Line := (x.1,!x.2)
def undo (x : Line) : Line := flip (move (flip x))

theorem lineRun (i : Int) (b : Bool) (n : Nat) :
    run move n (i,b) = (if b then i+n else i-n,b) := by
  induction n with
  | zero => cases b <;> simp [run]
  | succ n ih =>
    rw [run,ih]
    cases b <;> simp [move] <;> omega

theorem infiniteLine : Pairs flip ∧ SelfTest move flip ∧ Reciprocal move flip ∧
    Remembers move ∧ (∀ x, Persists move x) ∧ ¬ ∃ x, Renews move x := by
  refine ⟨⟨?_,?_⟩,?_,?_,remembersIff.mpr ⟨undo,?_⟩,?_,?_⟩
  · rintro ⟨i,b⟩; cases b <;> rfl
  · rintro ⟨i,b⟩; cases b <;> simp [flip]
  · rintro ⟨i,b⟩ ⟨n,e⟩
    rw [lineRun] at e
    cases b <;> simp [flip] at e
  · rintro ⟨i,b⟩
    right; right
    cases b <;> simp [move,flip]
  · rintro ⟨i,b⟩; cases b <;> simp [move,flip,undo]
  · have every (z : Line) : Sees move z := by
      apply seesIff.mpr
      rcases z with ⟨i,b⟩
      cases b <;> simp [move] <;> omega
    exact fun _ => neverLost.mpr (fun _ => every _)
  · rintro ⟨⟨i,b⟩,⟨n,e⟩,_⟩
    cases b <;> simp [move,lineRun] at e <;> omega

end Controls
end Generator.Shared
