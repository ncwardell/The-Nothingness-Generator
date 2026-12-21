import Proofs.Minimal

/- The target and a stored position must occupy different polar pairs.
   This is the separation part of D3. A comparison is specified separately. -/
namespace Generator.Witness
open Prism

abbrev move := step turn cross

/-- In a pair the two positions are x and cross x. -/
def apart (w x : Node) : Bool := w != x && w != cross x

/-- Read moves in execution order. false = R and true = P. -/
def endAt (w : Node) : List Bool → Node
  | [] => w
  | b :: bs => endAt (move w b) bs

def legal (prev : Bool) : List Bool → Bool
  | [] => true
  | b :: bs => !(prev && b) && legal b bs

theorem twoApart : ∀ (w : Node) (a b : Bool),
    apart w (move (move w a) b) = !(a && b) := by decide

/-- A single fixed node cannot stay apart from both orders at all times. -/
theorem noStationary : ∀ x w : Node, apart w x = true →
    (apart w (cross (turn x)) = false ∨ apart w (turn (cross x)) = false) := by decide

/-- Deducing each move uses only comparisons with positions reached from w. -/
def decode (w x : Node) : Bool × Bool :=
  (decide (x = turn (cross w)), decide (x = cross (turn w)))

theorem recover : ∀ (w : Node) (a b : Bool), (a && b) = false →
    decode w (move (move w a) b) = (a, b) := by decide

/-- The witness need not see the upcoming target move. It echoes
the older of the two recovered moves, preserving a delay of two. -/
def advanceWitness (w x : Node) := move w (decode w x).1

theorem echo : ∀ (w : Node) (a b : Bool), (a && b) = false →
    advanceWitness w (move (move w a) b) = move w a := by decide

theorem update : ∀ (w : Node) (a b c : Bool), (a && b) = false → (b && c) = false →
    let x := move (move w a) b
    let next := advanceWitness w x
    apart next (move x c) = true ∧ decode next (move x c) = (b,c) := by decide

/-- No hidden read of absolute position. The decoder is unchanged by
any injection that respects both labeled moves. -/
theorem invariant (f : Node → Node) (inj : ∀ u v, f u = f v → u = v)
    (r : ∀ u, f (turn u) = turn (f u)) (p : ∀ u, f (cross u) = cross (f u))
    (w x : Node) : decode (f w) (f x) = decode w x := by
  have eq : ∀ y, f x = f y ↔ x = y := fun y => ⟨inj x y, congrArg f⟩
  unfold decode
  rw [← p w, ← r w, ← r (cross w), ← p (turn w)]
  simp only [eq]

def Safe (n : Nat) : Prop :=
  ∀ xs : List Bool, xs.length = n → legal false xs = true →
    ∀ w : Node, apart w (endAt w xs) = true

/-- Failure has a single word that works from every starting point. -/
def Bad (n : Nat) : Prop :=
  ∃ xs : List Bool, xs.length = n ∧ legal false xs = true ∧
    ∀ w : Node, apart w (endAt w xs) = false

theorem longer {n : Nat} (h : Bad n) : Bad (n+3) := by
  obtain ⟨xs,l,v,b⟩ := h
  refine ⟨false :: false :: false :: xs, by simp [l], v, ?_⟩
  intro w
  have cycle : ∀ i : Node, turn (turn (turn i)) = i := by decide
  change apart w (endAt (turn (turn (turn w))) xs) = false
  rw [cycle]
  exact b w

theorem longBad (n : Nat) : Bad (n+3) := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    match n with
    | 0 => exact ⟨[false,false,false], rfl, rfl, by decide⟩
    | 1 => exact ⟨[false,false,false,true], rfl, rfl, by decide⟩
    | 2 => exact ⟨[false,false,true,false,false], rfl, rfl, by decide⟩
    | k+3 => exact longer (ih k (by omega))

theorem fails {n : Nat} (h : Bad n) : ¬ Safe n := by
  obtain ⟨xs,l,v,b⟩ := h
  intro safe
  have a := safe xs l v 0
  rw [b] at a
  contradiction

theorem uniqueDelay (n : Nat) : Safe n ↔ n = 2 := by
  constructor
  · intro safe
    match n with
    | 0 => exact False.elim (fails ⟨[],rfl,rfl,by decide⟩ safe)
    | 1 => exact False.elim (fails ⟨[true],rfl,rfl,by decide⟩ safe)
    | 2 => rfl
    | k+3 => exact False.elim (fails (longBad k) safe)
  · intro e
    subst n
    intro xs l ok w
    match xs with
    | [a,b] =>
      change apart w (move (move w a) b) = true
      rw [twoApart]
      simpa [legal] using ok
    | [] | [_] | _ :: _ :: _ :: _ => simp at l

/-- Both agents move on each step. The witness can only inspect the present
ordered pair. Accept a target move exactly when the new roles are apart. -/
def survives (w x : Node) : List Bool → Bool
  | [] => apart w x
  | c :: cs => apart w x && survives (advanceWitness w x) (move x c) cs

theorem feedback (cs : List Bool) (w : Node) (a b : Bool) :
    survives w (move (move w a) b) cs =
      (!(a && b) && legal b cs) := by
  induction cs generalizing w a b with
  | nil => simp [survives, twoApart, legal]
  | cons c cs ih =>
    rw [survives, twoApart]
    by_cases h : (a && b) = false
    · rw [echo w a b h, ih (move w a) b c, legal]
    · have h' : (a && b) = true := by cases e : (a && b) <;> simp_all
      simp [h']

/-- Initialization uses only x and its successor. It is equivalent to
padding the past with RR. The controller itself has no previous-move input. -/
theorem generate (x : Node) (xs : List Bool) :
    survives (turn x) x xs = legal false xs := by
  have h := feedback xs (turn x) false false
  have base : ∀ z : Node, move (move (turn z) false) false = z := by decide
  rw [base] at h
  exact h

end Generator.Witness
