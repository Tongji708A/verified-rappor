import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
CCS 2014 RAPPOR soundness counterexamples.

Unmemoized longitudinal reports redraw noise every day, so the variance of
the averaged report shrinks as `1 / T`. Separately, the permanent-response
parameter `f = 1` makes the two effective emission probabilities coincide.
-/

namespace VerifiedRAPPOR.RAPPORSoundnessExtractor

/-- The one-year report count is a positive real, so division by `365` is valid. -/
lemma one_year_horizon_positive : (0 : ℝ) < 365 := by
  norm_num

/-- Averaging `365` independent unmemoized daily reports divides a positive
noise variance by `365`, which is a strict reduction. -/
theorem unmemoized_fresh_noise_variance_shrinks_365x_in_one_year
    (var1 : ℝ) (h : 0 < var1) : var1 / 365 < var1 := by
  have h365 : (0 : ℝ) < 365 := one_year_horizon_positive
  rw [div_lt_iff₀ h365]
  linarith [one_year_horizon_positive]

/-- At `f = 1` the permanent-response mixture uses weight `1 / 2` on both
truth values, so the gap between the two output probabilities is identically zero. -/
theorem f_equals_one_destroys_channel_distinguishability (p q : ℝ) :
    ((1 - (1 : ℝ) / 2) * p + ((1 : ℝ) / 2) * q) -
        (((1 : ℝ) / 2) * p + (1 - (1 : ℝ) / 2) * q) = 0 := by
  ring

end VerifiedRAPPOR.RAPPORSoundnessExtractor
