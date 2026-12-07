import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
Two-stage effective bit-emission probabilities for RAPPOR (CCS 2014).

Permanent randomized response with flip probability `f` is followed by
instantaneous randomized response with probabilities `p` and `q`. The
convolved emission probabilities are `pStar` and `qStar`.
-/

namespace VerifiedRAPPOR.TwoStageEffectiveProbabilities

/-- Effective probability of emitting 1 on a true-1 bit after both stages. -/
noncomputable def pStar (f p q : ℝ) : ℝ := (1 - f / 2) * p + (f / 2) * q

/-- Effective probability of emitting 1 on a true-0 bit after both stages. -/
noncomputable def qStar (f p q : ℝ) : ℝ := (f / 2) * p + (1 - f / 2) * q

/-- The gap between the two effective probabilities factors as `(1 - f) * (p - q)`. -/
theorem effective_signal_separation_factors_exactly (f p q : ℝ) :
    pStar f p q - qStar f p q = (1 - f) * (p - q) := by
  unfold pStar qStar
  ring

/-- The sum of the two effective probabilities does not depend on `f`. -/
theorem effective_probability_sum_independent_of_f (f p q : ℝ) :
    pStar f p q + qStar f p q = p + q := by
  unfold pStar qStar
  ring

/-- When `f < 1` and `q < p`, the true-1 effective probability stays strictly larger. -/
theorem strict_separation_when_f_lt_one_and_p_gt_q (f p q : ℝ)
    (hf : f < 1) (hpq : q < p) : qStar f p q < pStar f p q := by
  have h : pStar f p q - qStar f p q = (1 - f) * (p - q) :=
    effective_signal_separation_factors_exactly f p q
  nlinarith

end VerifiedRAPPOR.TwoStageEffectiveProbabilities
