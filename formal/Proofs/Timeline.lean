import Proofs.Witness

/- Bi-infinite trajectories. No initial position or direction of construction
is part of the consistency equations. Each index still has an orientation. -/
namespace Generator.Timeline
open Prism Witness

abbrev Path := Int → Node
abbrev Code := Int → Bool

/-- Inspect only whether x is a successor of either member of the witness pair.
Cross if so, otherwise turn. This also defines behavior off the prepared orbit. -/
def respond (w x : Node) : Node :=
  move w (decide (x = turn w ∨ x = turn (cross w)))

theorem polar : ∀ w x : Node,
    (respond w x = cross w ↔ respond (cross w) x = w) := by decide

theorem agrees : ∀ (w : Node) (a b : Bool), (a && b) = false →
    respond w (move (move w a) b) = move w a := by decide

/- Three adjacent comparisons suffice to remove dependence on a boundary. -/
set_option maxRecDepth 4096 in
theorem localLock : ∀ (w x : Node) (a b : Bool),
    let u := respond w x
    let y := move x a
    let v := respond u y
    let z := move y b
    apart w x = true → apart u y = true → apart v z = true →
    respond v z = y := by decide

def Walk (x : Path) (a : Code) := ∀ t, x (t+1) = move (x t) (a t)
def Allowed (a : Code) := ∀ t, (a t && a (t+1)) = false
def Linked (x w : Path) (a : Code) :=
  Walk x a ∧ (∀ t, apart (w t) (x t) = true) ∧
  (∀ t, w (t+1) = respond (w t) (x t))

theorem lock {x w : Path} {a : Code} (h : Linked x w a) (t : Int) :
    w (t+2) = x t := by
  obtain ⟨hx, safe, hw⟩ := h
  suffices ∀ k : Int, w (k+1+1+1) = x (k+1) by
    simpa only [show t-1+1 = t by omega, show t+1+1 = t+2 by omega] using this (t-1)
  intro k
  have s := safe (k+1)
  have u := safe (k+1+1)
  rw [hw, hx] at s
  rw [hw, hw k, hx (k+1), hx k] at u
  rw [hw, hw (k+1), hw k, hx (k+1), hx k]
  exact localLock (w k) (x k) (a k) (a (k+1)) (safe k) s u

/-- The left side contains neither a prescribed delay nor a forbidden word.
The right side contains no observer controller. -/
theorem equivalence (x w : Path) (a : Code) :
    Linked x w a ↔ Walk x a ∧ Allowed a ∧ (∀ t, w (t+2) = x t) := by
  constructor
  · intro h
    refine ⟨h.1, ?_, lock h⟩
    intro t
    have u := h.2.1 (t+2)
    rw [lock h, show t+2 = t+1+1 by omega, h.1, h.1 t, twoApart] at u
    cases e : (a t && a (t+1)) <;> simp [e] at u ⊢
  · rintro ⟨walk, ok, lag⟩
    have pair (t : Int) : apart (w (t+2)) (x (t+2)) = true ∧
        w (t+2+1) = respond (w (t+2)) (x (t+2)) := by
      rw [show t+2+1 = t+1+2 by omega, lag, lag, show t+2 = t+1+1 by omega,
        walk (t+1), walk t, twoApart, agrees _ _ _ (ok t), ok t]
      exact ⟨rfl, rfl⟩
    have all (i : Int) : apart (w i) (x i) = true ∧
        w (i+1) = respond (w i) (x i) := by
      simpa only [show i-2+2 = i by omega] using pair (i-2)
    exact ⟨walk, fun i => (all i).1, fun i => (all i).2⟩

theorem existence {x : Path} {a : Code} (hx : Walk x a) (ha : Allowed a) :
    Linked x (fun t => x (t-2)) a := by
  apply (equivalence ..).mpr
  exact ⟨hx,ha,fun t => congrArg x (show t+2-2 = t by omega)⟩

theorem uniqueWitness {x w v : Path} {a b : Code}
    (h : Linked x w a) (g : Linked x v b) : w = v := by
  funext t
  have k := (lock h (t-2)).trans (lock g (t-2)).symm
  simpa using k

theorem uniqueTarget {x y w : Path} {a b : Code}
    (h : Linked x w a) (g : Linked y w b) : x = y := by
  funext t
  exact (lock h t).symm.trans (lock g t)

/-- Reverse a history and exchange poles, so a directed turn is still legal. -/
def reflect (x : Path) : Path := fun t => cross (x (-t))
def reverseCode (a : Code) : Code := fun t => a (-t-1)

theorem reflectWalk {x : Path} {a : Code} (h : Walk x a) :
    Walk (reflect x) (reverseCode a) := by
  have undo : ∀ (z : Node) (b : Bool), cross z = move (cross (move z b)) b := by decide
  intro t
  have u := h (-t-1)
  rw [show -t-1+1 = -t by omega] at u
  unfold reflect reverseCode
  rw [show -(t+1) = -t-1 by omega, u]
  exact undo _ _

theorem reflectAllowed {a : Code} (ok : Allowed a) : Allowed (reverseCode a) := by
  intro t
  unfold reverseCode
  rw [Bool.and_comm]
  have h := ok (-(t+1)-1)
  rwa [show -(t+1)-1+1 = -t-1 by omega] at h

theorem dual {x w : Path} {a : Code} (h : Linked x w a) :
    Linked (reflect w) (reflect x) (fun t => reverseCode a (t+2)) := by
  obtain ⟨hx,ha,lag⟩ := (equivalence ..).mp h
  apply (equivalence ..).mpr
  have rel (t : Int) : reflect w t = reflect x (t+2) := by
    unfold reflect
    rw [← lag (-(t+2)), show -(t+2)+2 = -t by omega]
  refine ⟨?_,fun t => ?_,fun t => (rel t).symm⟩
  · intro t
    rw [rel, rel, show t+1+2 = t+2+1 by omega]
    exact reflectWalk hx (t+2)
  · change (reverseCode a (t+2) && reverseCode a (t+1+2)) = false
    rw [show t+1+2 = t+2+1 by omega]
    exact reflectAllowed ha (t+2)

/-- Two entire solutions can agree through index zero. -/
def cycle (t : Int) : Node :=
  if t % 3 = 0 then 0 else if t % 3 = 1 then 1 else 2

theorem cycleWalk : Walk cycle (fun _ => false) := by
  intro t
  change cycle (t+1) = turn (cycle t)
  unfold cycle
  repeat' split
  all_goals first | rfl | omega

def diverge (t : Int) : Node :=
  if t ≤ 0 then cycle t else cross (cycle (1-t))

theorem divergeWalk : Walk diverge (fun t => decide (t = 0)) := by
  intro t
  by_cases lt : t < 0
  · simpa [diverge, show t+1 ≤ 0 by omega, show t ≤ 0 by omega, show t ≠ 0 by omega]
      using cycleWalk t
  by_cases eq : t = 0
  · subst t; rfl
  · have undo : ∀ i : Node, cross i = turn (cross (turn i)) := by decide
    have k := cycleWalk (-t)
    change cycle (-t+1) = turn (cycle (-t)) at k
    simp only [diverge, if_neg (show ¬ t+1 ≤ 0 by omega), if_neg (show ¬ t ≤ 0 by omega),
      decide_eq_false eq, show 1-(t+1) = -t by omega, show 1-t = -t+1 by omega, k]
    exact undo _

theorem samePast :
    Linked cycle (fun t => cycle (t-2)) (fun _ => false) ∧
    Linked diverge (fun t => diverge (t-2)) (fun t => decide (t = 0)) ∧
    (∀ t : Int, t ≤ 0 → cycle t = diverge t ∧ cycle (t-2) = diverge (t-2)) ∧
    cycle 1 ≠ diverge 1 := by
  refine ⟨existence cycleWalk (fun _ => rfl), existence divergeWalk ?_, ?_, by decide⟩
  · intro t
    by_cases h : t = 0
    · subst t; rfl
    · simp [h]
  · intro t h
    simp [diverge, h, show t-2 ≤ 0 by omega]

/-- The three legal two-step endpoints constrain three of the four apart
inputs. Requiring the cross decision to ignore the witness pole fixes the last.
We only require the decision symmetry on apart inputs. -/
theorem forcedController (f : Node → Node → Node)
    (symm : ∀ w x, apart w x = true → (f w x = cross w ↔ f (cross w) x = w))
    (tracks : ∀ (w : Node) (a b : Bool), (a && b) = false →
      f w (move (move w a) b) = move w a)
    (w x : Node) (h : apart w x = true) : f w x = respond w x := by
  have cover : ∀ u v : Node, apart u v = true →
      v = turn (turn u) ∨ v = cross (turn u) ∨ v = turn (cross u) ∨ v = turn u :=
    by decide
  rcases cover w x h with e | e | e | e <;> subst x
  · exact (tracks w false false rfl).trans (agrees w false false rfl).symm
  · exact (tracks w false true rfl).trans (agrees w false true rfl).symm
  · exact (tracks w true false rfl).trans (agrees w true false rfl).symm
  · have cc : ∀ u, cross (cross u) = u := by decide
    have t := tracks (cross w) true false rfl
    change f (cross w) (turn (cross (cross w))) = cross (cross w) at t
    rw [cc] at t
    have last : ∀ u, respond u (turn u) = cross u := by decide
    rw [last]
    exact (symm _ _ h).mpr t

/-- Without the extra symmetry even an all-turn path admits a second phase.
With w one turn behind x, the initialized decoder turns forever. -/
theorem extraPhase : ∀ w, apart w (turn w) = true ∧
    advanceWitness w (turn w) = turn w ∧ turn (turn w) ≠ turn w ∧
    respond w (turn w) ≠ turn w := by decide

end Generator.Timeline
