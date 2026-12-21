import Proofs.Renewal

/- Is a pole chosen by the pair itself or by what it sees? -/
namespace Generator.Lo
open Separation Reference Prism

/-- A test sees just the reference pair [w]. It may resolve a target pole.
Renaming the entire structure must preserve the comparison. -/
structure Reading (f : Node → Node → Bool) : Prop where
  whole : ∀ w x, f (cross w) x = f w x
  natural : ∀ g, Rename turn cross g → ∀ w x, f (g w) (g x) = f w x

set_option maxRecDepth 4096 in
set_option maxHeartbeats 1200000 in
theorem renameAt (x y : Node) : Rename turn cross (align x y) ∧ align x y x = y := by
  have laws : ∀ i j : Node, align i j i = j ∧ ∀ z,
      align j i (align i j z) = z ∧ align i j (turn z) = turn (align i j z) ∧
      align i j (cross z) = cross (align i j z) := by decide
  refine ⟨⟨?_,fun z => ⟨align y x z,((laws y x).2 z).1⟩,
    fun z => ((laws x y).2 z).2.1,fun z => ((laws x y).2 z).2.2⟩,(laws x y).1⟩
  intro a b e
  have r := congrArg (align y x) e
  rwa [((laws x y).2 a).1, ((laws x y).2 b).1] at r

/-- Even a structurally complete comparison cannot name a preferred member
of its own reference pair. A symmetry exchanges them while fixing the pair. -/
theorem noSelfChoice {f : Node → Node → Bool} (h : Reading f) (x : Node) :
    f x (cross x) = f x x := by
  obtain ⟨ren,e⟩ := renameAt x (cross x)
  have eq := h.natural _ ren x x
  rwa [e,h.whole] at eq

/-- The active pole is the one whose act addresses the reference pair. -/
def toward (w x : Node) : Bool := decide (turn x = w ∨ turn x = cross w)

theorem admissible : Reading toward := by
  constructor
  · unfold toward
    decide
  · intro g sym w x
    have eq (i j : Node) : g i = g j ↔ i = j := ⟨sym.inj i j,congrArg g⟩
    simp only [toward,← sym.step,← sym.mate,eq]

theorem selects : ∀ w x, Apart cross w x → toward w x ≠ toward w (cross x) := by
  unfold Apart
  decide

theorem opposite : Reading (fun w x => !(toward w x)) ∧
    ∀ w x, Apart cross w x → (!(toward w x)) ≠ (!(toward w (cross x))) := by
  exact ⟨⟨fun w x => congrArg Bool.not (admissible.whole w x),
    fun g ren w x => congrArg Bool.not (admissible.natural g ren w x)⟩,
    fun w x d => by simpa using selects w x d⟩

/-- The value at a target whose turn hits [w] is determined by one bit. -/
theorem onHit {f : Node → Node → Bool} (h : Reading f) (w x : Node)
    (hit : toward w x = true) : f w x = f (turn 0) 0 := by
  obtain ⟨ren,e⟩ := renameAt 0 x
  have eq := h.natural _ ren (turn 0) 0
  rw [ren.step,e] at eq
  unfold toward at hit
  rcases of_decide_eq_true hit with k|k
  · rwa [k] at eq
  · rwa [k,h.whole] at eq

/-- Every off-pair reading is determined by two bits, for hits and misses.
For a miss, the mate hits, so the same transport works with poles reversed. -/
theorem offPair {f : Node → Node → Bool} (h : Reading f) (w x : Node)
    (d : Apart cross w x) :
    f w x = (if toward w x then f (turn 0) 0 else f (turn 0) (cross 0)) := by
  cases e : toward w x with
  | true => exact onHit h w x e
  | false =>
    have t : toward w (cross x) = true := by
      have g := selects w x d
      rw [e] at g
      cases k : toward w (cross x) <;> simp_all
    obtain ⟨ren,u⟩ := renameAt 0 (cross x)
    have eq := h.natural _ ren (turn 0) (cross 0)
    rw [ren.step,ren.mate,u,show cross (cross x) = x from
      (by decide : ∀ z, cross (cross z) = z) x] at eq
    unfold toward at t
    rcases of_decide_eq_true t with k|k
    · rw [k] at eq
      exact eq
    · rw [k,h.whole] at eq
      exact eq

theorem uniformChoice {f : Node → Node → Bool} (h : Reading f)
    (once : ∃ w x, f w x ≠ f w (cross x)) :
    ∀ w x, Apart cross w x → f w x ≠ f w (cross x) := by
  have changePole (v z : Node) (d : Apart cross v z) : Apart cross v (cross z) :=
    ⟨d.2,by rw [(by decide : ∀ t, cross (cross t) = t) z]; exact d.1⟩
  obtain ⟨u,y,ne⟩ := once
  have d : Apart cross u y := by
    constructor
    · intro k
      subst u
      exact ne (noSelfChoice h y).symm
    · intro k
      subst u
      rw [h.whole,h.whole,noSelfChoice h y] at ne
      exact ne rfl
  rw [offPair h u y d,offPair h u (cross y) (changePole _ _ d)] at ne
  have diff : f (turn 0) 0 ≠ f (turn 0) (cross 0) := by
    intro e
    simp [e] at ne
  intro w x far
  rw [offPair h w x far,offPair h w (cross x) (changePole _ _ far)]
  have flip := selects w x far
  cases a : toward w x <;> cases b : toward w (cross x) <;> simp_all [Ne.symm diff]

/-- On different pairs there are exactly two discriminating conventions.
They differ by the global reversal of true and false. -/
theorem classification {f : Node → Node → Bool} (h : Reading f)
    (picks : ∀ w x, Apart cross w x → f w x ≠ f w (cross x)) :
    ∃ b : Bool, ∀ w x, Apart cross w x →
      f w x = (if toward w x then b else !b) := by
  refine ⟨f (turn 0) 0,?_⟩
  intro w x d
  cases e : toward w x with
  | true => exact onHit h w x e
  | false =>
    have g := selects w x d
    rw [e] at g
    have t : toward w (cross x) = true := by
      cases k : toward w (cross x) <;> simp_all
    have ne := picks w x d
    rw [onHit h w (cross x) t] at ne
    exact (by decide : ∀ a b : Bool, a ≠ b → a = !b) _ _ ne

/-- Two distinct pairs supply a unique acting pole on each side. -/
theorem exchange : ∀ x, toward (turn x) x = true ∧
    toward (turn x) (cross x) = false ∧ toward x (turn x) = false ∧
    toward x (cross (turn x)) = true ∧ turn (cross (turn x)) = cross x := by decide

end Generator.Lo
