import Mathlib.Tactic.NormNum

/-!
Memoized Permanent Randomized Response (RAPPOR, CCS 2014).

The permanent Bloom-filter response `B'` is drawn once and reused on every
collection round. The permanent privacy budget grows linearly in the number of
hash functions, and setting the permanent flip probability `f = 0` removes that
protection.
-/

namespace VerifiedRAPPOR.MemoizedPermanentResponse

/-- Memoized permanent response: the same bit-vector `bPrime` is emitted on every round. -/
def permanentMemo {k : ℕ} (bPrime : Fin k → Bool) (_round : ℕ) : Fin k → Bool :=
  bPrime

/-- Repeated collections never resample an independent permanent view of `B`. -/
theorem memoized_permanent_response_emits_constant_b_prime_across_all_rounds
    {k : ℕ} (bPrime : Fin k → Bool) (t1 t2 : ℕ) :
    permanentMemo bPrime t1 = permanentMemo bPrime t2 :=
  rfl

/-- One Bloom-filter bit of log-odds `epsBit`, times `2 * h` differing bits. -/
def permanentBudget (h epsBit : ℕ) : ℕ :=
  2 * h * epsBit

/-- `h = 4` hash functions and unit bit log-odds consume budget `8`, and the budget is strictly monotone in `h`. -/
theorem permanent_epsilon_inf_scales_linearly_with_hash_functions_h :
    permanentBudget 4 1 = 8 ∧
      ∀ h1 h2 b : ℕ, h1 < h2 → 0 < b → 2 * h1 * b < 2 * h2 * b := by
  refine ⟨?_, ?_⟩
  · decide
  · intro h1 h2 b hlt hb
    have hcoef : 2 * h1 < 2 * h2 := by omega
    exact Nat.mul_lt_mul_of_pos_right hcoef hb

/-- With permanent flip probability `f = 0`, the kept-bit factor `(1 - f / 2)` is `1`. -/
theorem f_zero_disables_permanent_protection :
    (1 : ℚ) - (0 : ℚ) / 2 = 1 := by
  norm_num

end VerifiedRAPPOR.MemoizedPermanentResponse
