import Proofs.Minimal

/- The history count has a local characterization, independent of finiteness,
site symmetry, commutation, signs, and the existence of an observer. -/
namespace Generator.LocalCount
variable {X : Type} {r p : X → X}

/-- Does the edge taken from x have a reverse edge? -/
def Back (r p : X → X) (x : X) (a : Bool) : Prop :=
  r (step r p x a) = x ∨ p (step r p x a) = x

def One (r p : X → X) : Prop := ∀ x, Back r p x false ↔ ¬ Back r p x true

theorem separate (h : One r p) (x : X) : r x ≠ p x := by
  have u := h x
  simp only [Back,step, Bool.false_eq_true, ↓reduceIte] at u
  intro e
  rw [e] at u
  exact iff_not_self u

variable [DecidableEq X]

theorem fromTwo (h : ∀ x, paths r p 2 x = 3) : One r p := by
  intro x
  have e := h x
  simp [paths,branches,step] at e
  simp [Back,step]
  repeat' split at e
  all_goals simp_all

theorem continuation (h : One r p) (n : Nat) (x : X) (a : Bool) :
    (Back r p x a → branches r p n x a = fib (n+1)) ∧
    (¬ Back r p x a → branches r p n x a = fib (n+2)) := by
  induction n generalizing x a with
  | zero => exact ⟨fun _ => rfl, fun _ => rfl⟩
  | succ n ih =>
    let y := step r p x a
    have left : r y = x → Back r p y false := by
      intro e
      change r (r y) = y ∨ p (r y) = y
      rw [e]
      cases a <;> first | exact Or.inl rfl | exact Or.inr rfl
    have right : p y = x → Back r p y true := by
      intro e
      change r (p y) = y ∨ p (p y) = y
      rw [e]
      cases a <;> first | exact Or.inl rfl | exact Or.inr rfl
    rw [branches]
    change ((r y = x ∨ p y = x) → (if r y = x then 0 else branches r p n y false) +
      (if p y = x then 0 else branches r p n y true) = _) ∧
      (¬ (r y = x ∨ p y = x) → (if r y = x then 0 else branches r p n y false) +
      (if p y = x then 0 else branches r p n y true) = _)
    constructor
    · rintro (e|e)
      · have ne : p y ≠ x := fun t => separate h y (e.trans t.symm)
        rw [if_pos e, if_neg ne, Nat.zero_add, (ih y true).2 ((h y).mp (left e))]
      · have ne : r y ≠ x := fun t => separate h y (t.trans e.symm)
        rw [if_neg ne, if_pos e, Nat.add_zero,
          (ih y false).2 (fun f => (h y).mp f (right e))]
    · intro no
      rw [if_neg (fun e => no (Or.inl e)), if_neg (fun e => no (Or.inr e))]
      by_cases t : Back r p y true
      · rw [(ih y true).1 t, (ih y false).2 (fun f => (h y).mp f t)]
        rfl
      · rw [(ih y true).2 t, (ih y false).1 ((h y).mpr t), Nat.add_comm]
        rfl

theorem allLengths (h : One r p) (n : Nat) (x : X) :
    paths r p n x = fib (n+2) := by
  cases n with
  | zero => rfl
  | succ n =>
    rw [paths]
    by_cases t : Back r p x true
    · rw [(continuation h n x true).1 t,
        (continuation h n x false).2 (fun f => (h x).mp f t)]
      rfl
    · rw [(continuation h n x true).2 t,
        (continuation h n x false).1 ((h x).mpr t), Nat.add_comm]
      rfl

theorem exactly (r p : X → X) :
    (∀ x, paths r p 2 x = 3) ↔ (∀ n x, paths r p n x = fib (n+2)) :=
  ⟨fun h => allLengths (fromTwo h), fun h x => h 2 x⟩

theorem oneIff (r p : X → X) :
    One r p ↔ (∀ x, paths r p 2 x = 3) :=
  ⟨fun h x => allLengths h 2 x, fromTwo⟩

/-- One origin alone can pass the two-step test and then fail. -/
theorem oneOrigin :
    let r := fun x : Bool => x
    let p := fun _ : Bool => true
    paths r p 2 false = 3 ∧ paths r p 3 false = 2 := by decide

/-- Even commuting operations on three positions can pass the test. -/
theorem threeCycle :
    let r := fun x : Fin 3 => x+1
    let p := fun x : Fin 3 => x
    (∀ x, r (p x) = p (r x)) ∧ (∀ n x, paths r p n x = fib (n+2)) := by
  intro r p
  exact ⟨fun _ => rfl, (exactly r p).mp (by decide)⟩

end Generator.LocalCount
