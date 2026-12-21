import Proofs.LocalCount

namespace Generator.Persistence

variable {X : Type}

def run (f : X → X) : Nat → X → X
  | 0, x => x
  | n+1, x => f (run f n x)

/-- D1 and a version of D2 with a single fixed binary comparison.
All three arguments undergo the same update. The reference may coincide
with one alternative unless separation is imposed independently. -/
def Sustained (f : X → X) (read : X → X → Bool) (w x y : X) : Prop :=
  ∀ n, read (run f n w) (run f n x) ≠ read (run f n w) (run f n y)

theorem minimumTwo (s : Sites X) {f : X → X} {read : X → X → Bool}
    {w x y : X} (h : Sustained f read w x y) : 2 ≤ s.all.length := by
  have ne : x ≠ y := fun e => h 0 (congrArg (read w) e)
  exact lengthBound (xs := [x,y]) (by simp [ne]) (fun z _ => s.covers z)

def charge (x : Bool) : Int := if x then 1 else -1

theorem pair : charge false + charge true = 0 ∧
    Sustained Bool.not (fun a b => a == b) false false true := by
  have opp (n : Nat) : run Bool.not n false ≠ run Bool.not n true := by
    induction n with
    | zero => decide
    | succ n ih => simpa [run] using ih
  refine ⟨rfl, fun n => ?_⟩
  exact (by decide : ∀ a b : Bool, a ≠ b → (a == a) ≠ (a == b)) _ _ (opp n)

/-- A different reference, plus a fixed-point-free pairing everywhere. -/
theorem minimumFour (s : Sites X) (p : X → X)
    (inv : ∀ z, p (p z) = z) (free : ∀ z, p z ≠ z)
    {w x : X} (a : w ≠ x) (b : w ≠ p x) : 4 ≤ s.all.length := by
  have c : p w ≠ x := by
    intro e
    apply b
    rw [← e, inv]
  have d : p w ≠ p x := by
    intro e
    have t := congrArg p e
    rw [inv, inv] at t
    exact a t
  exact lengthBound (xs := [w,p w,x,p x])
    (by simp [a,b,c,d,(free w).symm,(free x).symm]) (fun z _ => s.covers z)

namespace Square

abbrev N := Fin 4
def nextSite (x : N) := x + 1
def mate (x : N) := x + 2
def reads (w x : N) := x == nextSite w
def weight (x : N) : Int := if x.val < 2 then 1 else -1

theorem balanced : (∀ x, mate (mate x) = x ∧ mate x ≠ x ∧
    weight (mate x) = -weight x) ∧
    weight 0 + weight 1 + weight 2 + weight 3 = 0 := by decide

theorem edges : ∀ w, nextSite w ≠ w ∧ nextSite w ≠ mate w ∧
    nextSite (nextSite w) ≠ w ∧ nextSite (w+3) = w := by decide

theorem symmetric : Uniform nextSite mate ∧ Fork nextSite mate ∧
    (∀ x, nextSite (mate x) = mate (nextSite x)) ∧
    (∀ w x k : N, reads (w+k) (x+k) = reads w x) := by
  refine ⟨?_,⟨0,1,Or.inl rfl,by decide,by decide⟩,by decide,by decide⟩
  have H : ∀ x y : N, (x + (y-x) = y) ∧
      (∀ z, nextSite z + (y-x) = nextSite (z+(y-x))) ∧
      (∀ z, mate z + (y-x) = mate (z+(y-x))) := by decide
  exact fun x y => ⟨fun z => z+(y-x), H x y⟩

theorem sustained (w : N) :
    Sustained nextSite reads w (nextSite w) (mate (nextSite w)) ∧
    (∀ n, run nextSite n w ≠ run nextSite n (nextSite w) ∧
      run nextSite n w ≠ run nextSite n (mate (nextSite w))) := by
  have rel (n : Nat) : run nextSite n (nextSite w) = nextSite (run nextSite n w) ∧
      run nextSite n (mate (nextSite w)) = mate (nextSite (run nextSite n w)) := by
    induction n with
    | zero => exact ⟨rfl,rfl⟩
    | succ n ih => simp only [run, ih.1, ih.2, symmetric.2.2.1, and_self]
  constructor
  · intro n
    rw [(rel n).1, (rel n).2]
    exact (by decide : ∀ a, reads a (nextSite a) ≠ reads a (mate (nextSite a))) _
  · intro n
    rw [(rel n).1, (rel n).2]
    exact (by decide : ∀ a, a ≠ nextSite a ∧ a ≠ mate (nextSite a)) _

theorem sameCounts : ∀ n x, paths nextSite mate n x = fib (n+2) :=
  (LocalCount.exactly nextSite mate).mp (by decide)

end Square
end Generator.Persistence
