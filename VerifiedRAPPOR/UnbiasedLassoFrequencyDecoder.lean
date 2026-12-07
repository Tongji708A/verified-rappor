import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-!
Exact affine bit-count debiasing for RAPPOR (CCS 2014).

An observed cohort bit-sum has expectation `n1 * pS + (N - n1) * qS`.
Subtracting the all-zero baseline `N * qS` and dividing by the emission gap
`pS - qS` recovers the true count `n1`. After permanent and instantaneous
randomized response, that gap factors as `(1 - f) * (p - q)`.
-/

namespace VerifiedRAPPOR.UnbiasedLassoFrequencyDecoder

/-- The affine estimator `(C - N q*) / (p* - q*)` recovers the true count on expectations. -/
theorem rappor_affine_estimator_recovers_exact_true_count
    (N n1 pS qS : ℝ) (hSep : pS - qS ≠ 0) :
    let expectedC := n1 * pS + (N - n1) * qS
    (expectedC - N * qS) / (pS - qS) = n1 := by
  dsimp
  field_simp [hSep]
  ring

/-- Composing both RAPPOR stages, the same estimator stays unbiased for the true count. -/
theorem two_stage_composed_estimator_unbiased
    (f p q N n1 : ℝ) (hf : 1 - f ≠ 0) (hpq : p - q ≠ 0) :
    let pS := (1 - f / 2) * p + (f / 2) * q
    let qS := (f / 2) * p + (1 - f / 2) * q
    ((n1 * pS + (N - n1) * qS) - N * qS) / ((1 - f) * (p - q)) = n1 := by
  dsimp
  have hne : (1 - f) * (p - q) ≠ 0 := mul_ne_zero hf hpq
  field_simp [hne]
  ring

/-- With no true occurrences the debiased residual is identically zero. -/
theorem zero_true_occurrences_debiases_to_zero (N pS qS : ℝ) :
    (0 * pS + (N - 0) * qS - N * qS) = 0 := by
  ring

end VerifiedRAPPOR.UnbiasedLassoFrequencyDecoder
