import Proofs.Syn

/- Compare existential reports from a single unordered reference pair.
One question can bind one or two candidate pairs. No accessibility or
path predicate is built into the particular distinguishing question. -/
namespace Generator.SynQuestions
open Persistence Reference Shared Shared.Controls Perspective Separation Renewal Syn
variable {X : Type} {r p : X → X} {x : X}

/-- A permissible relabeling fixes the reference as a pair, not a pole. -/
def Fixes (r p : X → X) (x : X) (f : X → X) :=
  Rename r p f ∧ address p (f x) = address p x

def Unary (r p : X → X) (x : X) (q : X → Prop) :=
  (∀ u, q (p u) ↔ q u) ∧ (∀ f, Fixes r p x f → ∀ u, q (f u) ↔ q u)

def Binary (r p : X → X) (x : X) (q : X → X → Prop) :=
  (∀ u v, q u v ↔ q v u) ∧ (∀ u v, q (p u) v ↔ q u v) ∧
  (∀ f, Fixes r p x f → ∀ u v, q (f u) (f v) ↔ q u v)

def AgreeOne (r p : X → X) (x : X) :=
  ∀ q, Unary r p x q →
    ((∃ u, Outer r p x u ∧ q u) ↔ (∃ u, Inner r p x u ∧ q u))

def Reports (s : X → Prop) (q : X → X → Prop) := ∃ u v, s u ∧ s v ∧ q u v

def AgreeTwo (r p : X → X) (x : X) :=
  ∀ q, Binary r p x q → (Reports (Outer r p x) q ↔ Reports (Inner r p x) q)

/-- A question about the actual structure, using just the two outgoing
advances from an unordered pair. No marker of direction is retained. -/
def Neighbor (r p : X → X) (x u : X) :=
  address p u = address p (r x) ∨ address p u = address p (r (p x))

def Two (r p : X → X) (x u v : X) :=
  Neighbor r p x u ∧ Neighbor r p x v ∧ address p u ≠ address p v

theorem eqAddress (pair : Pairs p) (u v : X) :
    address p u = address p v ↔ u = v ∨ u = p v := by
  constructor
  · intro e
    have t : address p v u := by rw [← e]; exact Or.inl rfl
    exact t
  · rintro (e|e)
    · rw [e]
    · rw [e,mates pair]

theorem keeps (pair : Pairs p) {f : X → X} (h : Rename r p f) (u v : X) :
    address p (f u) = address p (f v) ↔ address p u = address p v := by
  have inj (a b : X) : f a = f b ↔ a = b := ⟨h.inj a b,congrArg f⟩
  rw [eqAddress pair,eqAddress pair,← h.mate,inj,inj]

theorem unordered (pair : Pairs p) (x u v : X) : Two r p (p x) u v ↔ Two r p x u v := by
  simp only [Two,Neighbor,pair.inv,or_comm]

theorem neighborsPreserved (pair : Pairs p) {f : X → X} (h : Fixes r p x f) (u : X) :
    Neighbor r p x (f u) ↔ Neighbor r p x u := by
  have t : Neighbor r p (f x) (f u) ↔ Neighbor r p x u := by
    simp only [Neighbor,← h.1.step,← h.1.mate,keeps pair h.1]
  rcases (eqAddress pair _ _).mp h.2 with e|e
  · rwa [e] at t
  · rw [e] at t
    simpa only [Neighbor,pair.inv,or_comm] using t

theorem permitted (pair : Pairs p) (x : X) : Binary r p x (Two r p x) := by
  refine ⟨?_,?_,?_⟩
  · intro u v
    exact ⟨fun ⟨a,b,d⟩ => ⟨b,a,d.symm⟩,fun ⟨b,a,d⟩ => ⟨a,b,d.symm⟩⟩
  · intro u v
    simp only [Two,Neighbor,mates pair]
  · intro f h u v
    simp only [Two,neighborsPreserved pair h,Ne,keeps pair h.1]

variable (m : Syn.Model r p)
include m

theorem distinct (u : X) : address p (r u) ≠ address p (r (p u)) := by
  intro eq
  have short : r (r u) = u := (meetingTime m u 1 1).mp eq
  exact (seesIff.mp (m.sees u)).1 short

theorem outerTwo (u : X) : Reports (Outer r p u) (Two r p u) :=
  ⟨r u,r (p u),.step .start,.step (.swap .start),Or.inl rfl,Or.inr rfl,distinct m u⟩

theorem inside {u v : X} (h : Inner r p x u) (e : address p u = address p v) :
    Inner r p x v := by
  rcases (eqAddress m.pair u v).mp e with t|t
  · rwa [t] at h
  · rw [t] at h
    unfold Inner at h ⊢
    rwa [m.pair.inv,or_comm] at h

theorem twoIff (u : X) : Reports (Inner r p u) (Two r p u) ↔ Renews r u := by
  constructor
  · rintro ⟨a,b,ha,hb,ea,eb,ne⟩
    apply (oneCheck m u).mp
    rcases ea with t|t
    · exact inside m hb (eb.resolve_left (fun k => ne (t.trans k.symm)))
    · exact inside m ha t
  · intro cy
    rw [← show Outer r p u = Inner r p u from
      funext fun v => propext ((completeIff m u).mpr cy v)]
    exact outerTwo m u

theorem binaryIff (u : X) : AgreeTwo r p u ↔ Renews r u := by
  constructor
  · intro h
    exact (twoIff m u).mp ((h _ (permitted m.pair u)).mp (outerTwo m u))
  · intro cy q _
    rw [show Outer r p u = Inner r p u from
      funext fun v => propext ((completeIff m u).mpr cy v)]

theorem bothModes (u : X) : Reports (Inner r p u) (Two r p u) ↔ Complete r p u :=
  (twoIff m u).trans (completeIff m u).symm

omit m
def reflect (x y : Line) : Line := (2*x.1 - y.1,!y.2)

theorem lineFix (x : Line) : Fixes move Shared.Controls.flip x (reflect x) := by
  have inv (z : Line) : reflect x (reflect x z) = z := by
    rcases z with ⟨i,b⟩
    simp [reflect]; omega
  refine ⟨⟨?_,fun y => ⟨reflect x y,inv y⟩,?_,?_⟩,?_⟩
  · intro a b e
    have t := congrArg (reflect x) e
    rwa [inv,inv] at t
  · rintro ⟨i,b⟩
    cases b <;> simp [reflect,move] <;> omega
  · intro z
    rfl
  · have t : reflect x x = Shared.Controls.flip x := by simp [reflect,Shared.Controls.flip]; omega
    rw [t,mates lineModel.pair]

theorem forward (x y : Line) :
    (if x.2 then x.1 ≤ y.1 else y.1 ≤ x.1) → Inner move Shared.Controls.flip x y := by
  rcases x with ⟨i,b⟩
  rcases y with ⟨j,c⟩
  cases b <;> cases c <;> simp only [Bool.false_eq_true,↓reduceIte] <;> intro h
  · left; exact ⟨(i-j).toNat,by rw [lineRun]; simp; omega⟩
  · right; exact ⟨(i-j).toNat,by rw [lineRun]; simp [Shared.Controls.flip]; omega⟩
  · right; exact ⟨(j-i).toNat,by rw [lineRun]; simp [Shared.Controls.flip]; omega⟩
  · left; exact ⟨(j-i).toNat,by rw [lineRun]; simp; omega⟩

theorem lineUnary (x : Line) : AgreeOne move Shared.Controls.flip x := by
  intro q valid
  constructor
  · rintro ⟨y,_,hit⟩
    by_cases h : if x.2 then x.1 ≤ y.1 else y.1 ≤ x.1
    · exact ⟨y,forward x y h,hit⟩
    · refine ⟨reflect x y,forward x _ ?_,(valid.2 _ (lineFix x) y).mpr hit⟩
      cases e : x.2 <;> simp [reflect,e] at h ⊢ <;> omega
  · rintro ⟨y,h,qy⟩
    exact ⟨y,innerOuter lineModel h,qy⟩

theorem strictGap (x : Line) : AgreeOne move Shared.Controls.flip x ∧ ¬ AgreeTwo move Shared.Controls.flip x ∧
    ¬ Renews move x := by
  have no : ¬ Renews move x := fun h => infiniteLine.2.2.2.2.2 ⟨x,h⟩
  exact ⟨lineUnary x,fun a => no ((binaryIff lineModel x).mp a),no⟩

end Generator.SynQuestions
