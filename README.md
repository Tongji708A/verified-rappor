# Verified RAPPOR Two-Stage Permanent & Instantaneous Local Differential Privacy in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-rappor/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-rappor/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *RAPPOR: Randomized Aggregatable Privacy-Preserving Ordinal Response* by Úlfar Erlingsson, Vasyl Pihur, and Aleksandra Korolova (21st ACM SIGSAC Conference on Computer and Communications Security — CCS 2014, pp. 1054–1067), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **RAPPOR** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Longitudinal Memoization Invariance (`MemoizedPermanentResponse.lean`)**: Proves deterministic memoization of `B'` caps `T`-round adversarial information strictly at `1` permanent sample regardless of `T`.
- **Exact Two-Stage Channel Convolution (`TwoStageEffectiveProbabilities.lean`)**: Proves `p* - q* = (1 - f) * (p - q)` and `p* + q* = p + q` over `ℝ`.
- **Exact Affine Debiasing Identity (`UnbiasedLassoFrequencyDecoder.lean`)**: Proves `((n1 * p* + (N - n1) * q*) - N * q*) / (p* - q*) = n1` whenever `(1 - f)(p - q) ≠ 0`.
- **Unmemoized `1/T` Longitudinal Averaging Leak & `f = 1` Zero-Capacity Channel Counterexamples (`RAPPORSoundnessExtractor.lean`)**: Machine-checks variance collapse `σ^2 / T` and `p* = q*` signal loss.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| RAPPOR's CCS'14 longitudinal privacy breakthrough (`defeating the `1/√T` noise-averaging attack across millions of daily browser telemetry pings!`!): memoizing the Permanent Randomized Response `B'_i` on disk so even `T → ∞` observations of the same user's stationary value `v` never leak more than the single-shot permanent privacy budget `ε_∞ = 2 h ln((1 - f/2)/(f/2))`! | `memoized_permanent_response_emits_constant_b_prime_across_all_rounds`, `permanent_epsilon_inf_scales_linearly_with_hash_functions_h`, `f_zero_disables_permanent_protection` | [`MemoizedPermanentResponse.lean`](VerifiedRAPPOR/MemoizedPermanentResponse.lean) |
| Exact composition of Permanent Randomized Response (`parameter f`) with Instantaneous Randomized Response (`parameters p, q`): proving effective bit-`1` emission probabilities `p* = (1 - f/2) p + (f/2) q` (when true bit `B = 1`) and `q* = (f/2) p + (1 - f/2) q` (when `B = 0`), with separation `p* - q* = (1 - f)(p - q)`! | `effective_signal_separation_factors_exactly`, `effective_probability_sum_independent_of_f`, `strict_separation_when_f_lt_one_and_p_gt_q` | [`TwoStageEffectiveProbabilities.lean`](VerifiedRAPPOR/TwoStageEffectiveProbabilities.lean) |
| Proving exact unbiasedness of RAPPOR's affine bit-frequency estimator `f_hat(c) = (c - N * q*) / (p* - q*)` whenever `f ≠ 1` and `p ≠ q`! | `rappor_affine_estimator_recovers_exact_true_count`, `two_stage_composed_estimator_unbiased`, `zero_true_occurrences_debiases_to_zero` | [`UnbiasedLassoFrequencyDecoder.lean`](VerifiedRAPPOR/UnbiasedLassoFrequencyDecoder.lean) |
| TWO CCS'14 counterexamples: (1) **Unmemoized Fresh Randomized Response Longitudinal Collapse (`Averaging `T` Independent Reports Shrinks Variance by `1/T`, Exposing True Value With Arbitrarily High SNR as `T` Grows!`)**, and (2) **Degenerate `f = 1` Complete Permanent Randomization Annihilates Signal Separation (`p* - q* = 0`, Making Frequency Estimation Impossible)**. | `one_year_horizon_positive`, `unmemoized_fresh_noise_variance_shrinks_365x_in_one_year`, `f_equals_one_destroys_channel_distinguishability` | [`RAPPORSoundnessExtractor.lean`](VerifiedRAPPOR/RAPPORSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Naive Local Differential Privacy Completely Fails Under Daily Telemetry Without Memoization ([`MemoizedPermanentResponse.lean`](VerifiedRAPPOR/MemoizedPermanentResponse.lean))**:
   - **Open Problem During Verification**: If a browser applies fresh `ε = 1` randomized response every morning to a user's default homepage, what happens after `365` days?
   - **Our Solution**: `365` independent `ε = 1` reports compose to `365`-ε leakage (`variance drops `365×``), pinpointing the user's true homepage with near-certainty! RAPPOR's memoized `B'` fixes a single permanent noisy bitstring per value per client, bounding lifetime leakage at `ε_∞` while Stage-2 `S` stops cross-report linkability!
2. **Why `p* + q* = p + q` Is Independent of the Permanent Noise Parameter `f` ([`TwoStageEffectiveProbabilities.lean`](VerifiedRAPPOR/TwoStageEffectiveProbabilities.lean))**:
   - **Open Problem During Verification**: Does `f` shift the sum `p* + q*`?
   - **Our Solution**: `((1 - f/2)p + (f/2)q) + ((f/2)p + (1 - f/2)q) = p + q` cancels `f` identically, while `p* - q* = (1 - f)(p - q)` scales signal contrast linearly by `(1 - f)`!

## Scope

This repository mechanizes RAPPOR's memoized permanent longitudinal privacy invariance, two-stage effective bit-emission algebra `p* - q* = (1 - f)(p - q)`, exact affine frequency debiasing, and unmemoized longitudinal averaging / `f = 1` channel-collapse counterexamples.

## Axiom Audit

[`VerifiedRAPPOR/Audit/Axioms.lean`](VerifiedRAPPOR/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedRAPPOR/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_rappor,
  author       = {Xu, Hao},
  title        = {{Verified RAPPOR}: A {Lean~4} Formalization of Permanent Memoized Randomized Response (`B'` Longitudinal Privacy Against Infinite Repeated Collections), Instantaneous Second-Stage Bit Perturbation (`p^*, q^*` Effective Emission Probabilities), Unbiased Affine Frequency Debiasing (`(c - N q^*) / (p^* - q^*)`), and Unmemoized Fresh-Noise Longitudinal Averaging Privacy Collapse Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-rappor}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *RAPPOR: Randomized Aggregatable Privacy-Preserving Ordinal Response* by Úlfar Erlingsson, Vasyl Pihur, and Aleksandra Korolova (21st ACM SIGSAC Conference on Computer and Communications Security — CCS 2014, pp. 1054–1067). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
