import Std

namespace Generator.Balance

/-- Aggregate compensation in the integer lens. -/
theorem cut (part rest : Int) (h : part + rest = 0) : rest = -part := by omega

theorem fixedTotal (c : Int) (h : c = -c) : c = 0 := by omega

/-- Simultaneous inversion preserves relative sign. -/
theorem relative (w x : Int) : (-w) * (-x) = w * x := by
  exact Int.neg_mul_neg w x

theorem distinguishes (w x : Int) (hw : w = 1 ∨ w = -1) (hx : x ≠ 0) :
    w * x ≠ w * (-x) := by
  rcases hw with rfl | rfl <;> simp <;> omega

def Q (k u v : Int) := u*u - k*u*v - v*v

/-- The sign flip alone does not fix the coefficient. -/
theorem alternating (k u v : Int) : Q k (k*u+v) u = -(Q k u v) := by
  unfold Q
  simp only [Int.mul_add, Int.add_mul, Int.mul_assoc, Int.mul_comm, Int.mul_left_comm]
  omega

theorem inverse (k u v : Int) : (u, (k*u + v) - k*u) = (u, v) := by
  rw [show (k*u + v) - k*u = v by omega]

/-- A unit coefficient follows if the two Vieta readings are given equal weight. -/
theorem unit (k : Int) : k + (-1) = 0 ↔ k = 1 := by omega

end Generator.Balance
