-- Example: Lean model of a component that lives in the project language.
-- Keep it line-for-line comparable with the real code (see docs/architecture.md).
def clamp (lo hi x : Nat) : Nat := min hi (max lo x)

theorem clamp_le_hi (lo hi x : Nat) : clamp lo hi x ≤ hi :=
  Nat.min_le_left _ _

theorem clamp_ge_lo (lo hi x : Nat) (h : lo ≤ hi) : lo ≤ clamp lo hi x :=
  Nat.le_min.mpr ⟨h, Nat.le_max_left _ _⟩
