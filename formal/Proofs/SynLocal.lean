import Proofs.SynQuestions

/- Test three roles of the same two-act record. No enumeration, orbit
survey, reachability, reply, handedness or period in the local rule. -/
namespace Generator.SynLocal
open Persistence Reference Shared Shared.Controls Perspective Separation Renewal Syn SynQuestions
variable {X : Type} {r p : X → X}

def Start (r p : X → X) (x : X) := Two r p x (r x) (r (r x))
def Middle (r p : X → X) (x : X) := Two r p (r x) x (r (r x))
def Finish (r p : X → X) (x : X) := Two r p (r (r x)) x (r x)

/-- Ask every participant to account for the other two by the outgoing
acts of its own pair. This applies to every starting pole. -/
def AllViews (r p : X → X) :=
  ∀ x, Start r p x ∧ Middle r p x ∧ Finish r p x

section Prior
variable (m : Syn.Model r p)
include m

theorem middleAlways (x : X) : Middle r p x := by
  refine ⟨Or.inr ?_,Or.inl rfl,?_⟩
  · rw [reply m,mates m.pair]
  · exact fun eq => (seesIff.mp (m.sees x)).1
      ((onPath m.self (show Reaches r x (r (r x)) from ⟨2,rfl⟩)).mp eq).symm

theorem startIff (x : X) : Start r p x ↔ r (r (r x)) = x := by
  have ne : address p (r x) ≠ address p (r (r x)) := by
    intro e
    exact (seesIff.mp (m.sees x)).2
      ((onPath m.self (show Reaches r (r x) (r (r x)) from ⟨1,rfl⟩)).mp e).symm
  constructor
  · rintro ⟨_,s,_⟩
    exact (meetingTime m x 2 1).mp (s.resolve_left ne.symm)
  · intro e
    exact ⟨Or.inl rfl,Or.inr ((meetingTime m x 2 1).mpr e),ne⟩

theorem finishIff (x : X) : Finish r p x ↔ r (r (r x)) = x := by
  have eq : address p (r (p (r (r x)))) = address p (r x) := by
    rw [reply m,mates m.pair]
  have ne : address p x ≠ address p (r x) := by
    intro e
    have t := (onPath m.self (show Reaches r x (r x) from ⟨1,rfl⟩)).mp e
    exact (seesIff.mp (m.sees x)).2 (congrArg r t.symm)
  constructor
  · rintro ⟨s,_,_⟩
    have a := s.resolve_right (fun k => ne (k.trans eq))
    exact ((onPath m.self (show Reaches r x (r (r (r x))) from ⟨3,rfl⟩)).mp a).symm
  · intro e
    exact ⟨Or.inl (congrArg (address p) e.symm),Or.inr eq.symm,ne⟩

end Prior

section Minimal
variable (pair : Pairs p) (views : AllViews r p)
include views

/-- The second act visible from the starting pair has to be the other
pole's contribution. -/
theorem secondNeighbor (x : X) : address p (r (p x)) = address p (r (r x)) := by
  have a := (views x).1
  exact (a.2.1.resolve_left a.2.2.symm).symm

theorem thirdAddress (x : X) : address p (r (r (r x))) = address p x := by
  have b := (views x).2.1
  have e := b.1.resolve_left b.2.2
  exact (e.trans (secondNeighbor views (r x))).symm

include pair

/-- A return to the mate would give the same next pair from both poles. -/
theorem third (x : X) : r (r (r x)) = x := by
  rcases (eqAddress pair _ _).mp (thirdAddress views x) with e|e
  · exact e
  · have t := thirdAddress views (r x)
    rw [e,secondNeighbor views] at t
    exact ((views x).1.2.2 t.symm).elim

theorem reversal (x : X) : r (p x) = p (r (r x)) := by
  rcases (eqAddress pair _ _).mp (secondNeighbor views x) with e|e
  · have a := congrArg (fun z => r (r z)) e
    change r (r (r (p x))) = r (r (r (r x))) at a
    rw [third pair views,third pair views (r x)] at a
    have bad := mates pair x
    rw [a] at bad
    exact ((views x).2.2.2.2 bad.symm).elim
  · exact e

theorem recoverModel : Syn.Model r p := by
  refine ⟨pair,?_,?_,?_⟩
  · intro x hit
    rcases (Reference.three (third pair views) x (p x)).mp hit with h|h|h
    · exact pair.free x h.symm
    · exact (views x).2.2.2.2 ((congrArg (address p) h).trans (mates pair x)).symm
    · exact (views x).2.1.2.2 ((congrArg (address p) h).trans (mates pair x)).symm
  · intro x
    exact seesIff.mpr ⟨fun e => (views x).2.1.2.2 (congrArg (address p) e.symm),
      fun e => (views x).1.2.2 (congrArg (address p) e.symm)⟩
  · intro x
    right; right
    rw [reversal pair views,third pair views]

omit views in
theorem characterization : AllViews r p ↔ Syn.Model r p ∧ ∀ x, r (r (r x)) = x := by
  constructor
  · intro h
    exact ⟨recoverModel pair h, third pair h⟩
  · rintro ⟨m,t⟩ x
    exact ⟨(startIff m x).mpr (t x),middleAlways m x,(finishIff m x).mpr (t x)⟩

theorem component (x y : X) : Outer r p x y ↔ y ∈ Separation.six r p x := by
  have m := recoverModel pair views
  have cycle : Renews r x :=
    ⟨⟨2,third pair views x⟩,(seesIff.mp (m.sees x)).1⟩
  rw [(completeIff m x).mpr cycle]
  have eq (z : X) : p y = z ↔ y = p z := by
    constructor
    · intro e; rw [← e,pair.inv]
    · intro e; rw [e,pair.inv]
  simp only [Inner,Reference.three (third pair views),eq_comm (a := x) (b := p y),
    eq_comm (a := r x) (b := p y),eq_comm (a := r (r x)) (b := p y),eq,
    Separation.six,List.mem_cons,List.not_mem_nil,or_false]
  simp only [eq_comm,or_assoc,or_left_comm,or_comm]

end Minimal

/-- The endpoint of each two-act record must be able to identify the
two preceding participants as its two distinct structural neighbors. -/
def Endpoint (r p : X → X) := ∀ x, Finish r p x

section EndpointOnly
variable (pair : Pairs p) (law : Endpoint r p)
include pair law

theorem noLoop (u : X) : ¬ Neighbor r p u u := by
  rintro (e|e)
  · exact (law u).2.2 e
  · exact (law (p u)).2.2 ((mates pair _).trans e)

theorem addressReturn (u : X) : address p (r (r (r u))) = address p u := by
  have f := law u
  have g := law (r u)
  -- The next act from the endpoint goes to one of the two earlier pairs.
  have either : address p (r (r (r u))) = address p u ∨
      address p (r (r (r u))) = address p (r u) := by
    rcases f.1 with a|a
    · exact Or.inl a.symm
    · exact Or.inr (f.2.1.resolve_right (fun b => f.2.2 (a.trans b.symm))).symm
  rcases either with e|e
  · exact e
  · have bad := g.1
    unfold Neighbor at bad
    rw [← e] at bad
    exact (noLoop pair law _ bad).elim

theorem restore (u : X) :
    Two r p u (r u) (r (r u)) := by
  have f := law (r u)
  rcases (eqAddress pair _ _).mp (addressReturn pair law u) with e|e
  · unfold Finish at f
    rwa [e] at f
  · unfold Finish at f
    rw [e] at f
    exact (unordered pair _ _ _).mp f

theorem siteReturn (u : X) : r (r (r u)) = u := by
  rcases (eqAddress pair _ _).mp (addressReturn pair law u) with e|e
  · exact e
  · have f := restore pair law u
    have other := f.2.1.resolve_left f.2.2.symm
    have t := addressReturn pair law (r u)
    rw [e] at t
    exact (f.2.2 (t.symm.trans other.symm)).elim

theorem allFromEnd : AllViews r p := by
  intro u
  refine ⟨restore pair law u,?_,law u⟩
  have k := restore pair law (r u)
  rw [siteReturn pair law] at k
  exact ⟨k.2.1,k.1,k.2.2.symm⟩

omit law in
theorem endpointIff : Endpoint r p ↔ Syn.Model r p ∧ ∀ u, r (r (r u)) = u := by
  rw [← characterization pair]
  exact ⟨allFromEnd pair,fun h u => (h u).2.2⟩

theorem sixExactly (u : X) :
    (Separation.six r p u).Nodup ∧ ∀ y, Outer r p u y ↔ y ∈ Separation.six r p u := by
  have h := allFromEnd pair law
  have m := recoverModel pair h
  have cy : Renews r u := ⟨⟨2,siteReturn pair law u⟩,(seesIff.mp (m.sees u)).1⟩
  exact ⟨Renewal.distinct pair m.self cy,component pair h u⟩

end EndpointOnly
end Generator.SynLocal

namespace Generator.SynLocal.Controls
open Persistence Reference Shared Shared.Controls Perspective Separation Renewal Syn SynQuestions
open Separation.Examples Prism

theorem middleLine : (∀ x, Middle move Shared.Controls.flip x) ∧ ¬ ∃ x, Renews move x :=
  ⟨middleAlways lineModel,infiniteLine.2.2.2.2.2⟩

theorem realized : Endpoint turn cross :=
  (endpointIff prismModel.pair).mpr ⟨prismModel,by decide⟩

/-- A four-cycle and its reversed mate are genuinely closed but fail the
endpoint reading. -/
theorem square : Syn.Model around opposite ∧ (∀ x, Complete around opposite x) ∧
    ¬ Endpoint around opposite := by
  have h : Syn.Model around opposite := by
    refine ⟨larger.1.toPairs,?_,?_,?_⟩
    · rintro x ⟨n,e⟩
      have half (z : Fin 8) : (around z).val / 4 = z.val / 4 := by revert z; decide
      have keep (i : Nat) : (run around i x).val / 4 = x.val / 4 := by
        induction i with
        | zero => rfl
        | succ i ih => rw [run,half,ih]
      have t := keep n
      rw [e] at t
      exact (by decide : ∀ y, (opposite y).val / 4 ≠ y.val / 4) x t
    · intro x; apply seesIff.mpr; revert x; decide
    · unfold Loshi.Reciprocal Loshi.Answer; decide
  refine ⟨h,fun x => (completeIff h x).mpr ?_,fun law => larger.2.2 (siteReturn h.pair law 0)⟩
  exact ⟨⟨3,(by decide : ∀ y, around (around (around (around y))) = y) x⟩,
    (seesIff.mp (h.sees x)).1⟩

/-- Agreement in one observation need not persist. -/
def once (x : Node) : Node := [1,2,1,2,0,0][x.val]!

theorem oneOff : Finish once cross 0 ∧ ¬ Renews once 0 := by
  constructor
  · unfold Finish Two Neighbor
    simp only [Ne,eqAddress prismModel.pair]
    decide
  · rintro ⟨⟨n,e⟩,_⟩
    have inLoop (k : Nat) : run once k (once 0) = 1 ∨ run once k (once 0) = 2 := by
      induction k with
      | zero => exact Or.inl rfl
      | succ k ih =>
        rw [run]
        rcases ih with a|a <;> rw [a] <;> decide
    have t := inLoop n
    rw [e] at t
    exact (by decide : ¬ ((0 : Node) = 1 ∨ (0 : Node) = 2)) t

/-- If the inner report may use the same address twice, equality of the
two sets of addresses alone does not force an exact site return. -/
def merge (x : Fin 4) : Fin 4 := [3,2,3,1][x.val]!

theorem weakSets :
    (∀ x y, Neighbor merge mate (merge (merge x)) y ↔
      address mate y = address mate x ∨ address mate y = address mate (merge x)) ∧
    ¬ Endpoint merge mate ∧ ¬ Reaches merge (merge 0) 0 := by
  refine ⟨?_,fun law => (by decide : merge (merge (merge 0)) ≠ 0) (siteReturn dropSingle.1 law 0),?_⟩
  · unfold Neighbor
    simp only [eqAddress dropSingle.1]
    decide
  · rintro ⟨n,e⟩
    rw [shift] at e
    exact (by decide : ∀ x, merge x ≠ 0) _ e

/-- Arbitrarily many separate components can meet the endpoint law. -/
abbrev Copies := Nat × Node
def rotate (x : Copies) : Copies := (x.1,turn x.2)
def swap (x : Copies) : Copies := (x.1,cross x.2)

theorem infiniteCopies : Pairs swap ∧ Endpoint rotate swap ∧
    ∀ i j : Nat, i ≠ j → ¬ Outer rotate swap (i,0) (j,0) := by
  have pair : Pairs swap := by
    constructor
    · rintro ⟨i,x⟩
      simp [swap,prismModel.pair.inv]
    · rintro ⟨i,x⟩
      exact fun e => prismModel.pair.free x (congrArg Prod.snd e)
  refine ⟨pair,?_,?_⟩
  · rintro ⟨i,x⟩
    have t := realized x
    unfold Finish Two Neighbor at *
    simp only [Ne,eqAddress pair,eqAddress prismModel.pair,rotate,swap,Prod.mk.injEq,
      true_and] at t ⊢
    exact t
  · intro i j ne h
    have key (y : Copies) (k : Outer rotate swap (i,0) y) : i = y.1 := by
      induction k with
      | start => rfl
      | step _ ih => exact ih
      | swap _ ih => exact ih
    exact ne (key _ h)

end Generator.SynLocal.Controls
