# Generate Longitudinal Data with Side-Effects, AR(1) Biomarker, and Multiple Outcome Types

Simulates a longitudinal clinical trial dataset with treatment-driven
side effects, an AR(1) biomarker process, time-varying adherence, and
one of three outcome types (continuous, binary, or time-to-event).

## Usage

``` r
generate_longitudinal_data(
  patient_data,
  num_visits = 6,
  seed = 2026,
  trt_map,
  se_model = list(intercept = -1.2, age = 0, male = 0.05, time_trend = 0.05, lag_se = 1,
    sd_subject = 0.6, comp_feedback = 0),
  adherence_type = c("binary", "beta"),
  adherence_model = list(intercept = -0.3, age = -0.005, male = -0.1, time_trend = 0.04,
    lag_comp = 0.8, se_effect = -0.7, biomarker_effect = 0.25),
  beta_concentration = 25,
  compliance_threshold = 0.8,
  sd_adherence_re = 1,
  outcome_type = c("continuous", "binary", "tte"),
  outcome_model = list(intercept = 0, adherence = 0.9, se_effect = -0.5, biomarker_effect
    = 0.4, time_trend = 0.05, sd_subject = 0.7, sd_error = 1),
  non_linear_feature = FALSE,
  nonlin_coefs = c(`Age:SideEffect` = 0.15),
  nonlin_coefs_adherence = NULL,
  tte_model = list(baseline_logit_h = -3.2, adherence_logHR = -0.5, se_logHR = 0.4,
    biomarker_logHR = -0.25, time_trend_logHR = 0, sd_frailty = 0.6),
  biom_model = list(intercept = 0, phi = 0.75, sd_innov = 0.5, sd_b0 = 0.75,
    comp_feedback = 0),
  rho_uv = 0.4,
  rho_uw = 0.2,
  rho_vw = 0.2,
  start_date = as.Date("2024-01-01"),
  visit_spacing_days = 28,
  visit_jitter_days = 5
)
```

## Arguments

- patient_data:

  Data frame from
  [`generate_patient_data_demographic()`](https://jkylearmstrong.github.io/pslongSim/reference/generate_patient_data_demographic.md).

- num_visits:

  Integer number of study visits.

- seed:

  Integer random seed (note: sets the global RNG state).

- trt_map:

  Output of
  [`define_treatment_map()`](https://jkylearmstrong.github.io/pslongSim/reference/define_treatment_map.md).

- se_model:

  List of side-effect model parameters.

- adherence_type:

  `"binary"` or `"beta"`.

- adherence_model:

  List of adherence parameters.

- beta_concentration:

  Numeric concentration parameter for beta adherence.

- compliance_threshold:

  Numeric threshold for beta adherence compliance.

- sd_adherence_re:

  SD for the adherence random effect.

- outcome_type:

  `"continuous"`, `"binary"`, or `"tte"`.

- outcome_model:

  List of outcome model parameters.

- non_linear_feature:

  Logical; if `TRUE`, adds interaction terms to the outcome as specified
  by `nonlin_coefs`. Default `FALSE` for backward compatibility.

- nonlin_coefs:

  Named numeric vector of interaction coefficients. Names can be in
  `"VarA:VarB"` form, 3-way interactions (`"A:B:C"`), step thresholds
  (`"step(Age, 65):SideEffect"`), quadratics (`"I(Age^2)"`), or logic
  regions (`"xor(SideEffect, Compliant)"`). Only used when
  `non_linear_feature = TRUE`.

- nonlin_coefs_adherence:

  Named numeric vector of non-linear terms injected into the adherence
  model linear predictor (`lp_adh`). Defaults to `NULL`. Terms may
  reference `Age`, `GenderMale`, `VisitNumber`, `Treatment`, and the
  **current**-visit `SideEffect` / `Biomarker`, plus the
  **previous**-visit (lagged) `Compliant` (binary) and `Adherence`
  (continuous) values – adherence at visit `t` cannot depend on itself.

- tte_model:

  List for the TTE hazard model.

- biom_model:

  List for the AR(1) biomarker parameters, including optional
  `comp_feedback` coefficient for past treatment compliance. `sd_b0`
  controls the spread of each subject's persistent baseline (a random
  intercept drawn once per subject); the AR(1) process mean-reverts to
  that subject-specific baseline across all visits, not to the
  population `intercept`.

- rho_uv:

  Correlation between outcome and adherence subject effects.

- rho_uw:

  Correlation between outcome and side-effect subject effects.

- rho_vw:

  Correlation between adherence and side-effect subject effects.

- start_date:

  Date of the first visit.

- visit_spacing_days:

  Nominal number of days between visits.

- visit_jitter_days:

  Maximum random jitter (in days) added to each visit date.

## Value

For continuous/binary outcomes: a `data.frame`. For TTE: a list with
elements `long`, `tte_intervals`, and `tte_subject`. Times are in days,
with time zero set `visit_spacing_days` before each subject's first
visit, so the interval ending at the first visit has positive length and
events at that visit are kept by
[`fit_msm_cox`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_cox.md).

## Non-linear feature

When `non_linear_feature = TRUE`, one or more multiplicative
interactions are added to the outcome with no additive main effects. The
default interaction is `Age * SideEffect`. These signals are
**undetectable** by linear regression (which can only model additive
effects) but **readily detectable** by tree-based models such as random
forests or XGBoost, which naturally partition on feature interactions.
Use `nonlin_coefs` to control which interactions are included and their
coefficients.

## See also

[`generate_patient_data_demographic`](https://jkylearmstrong.github.io/pslongSim/reference/generate_patient_data_demographic.md),
[`define_treatment_map`](https://jkylearmstrong.github.io/pslongSim/reference/define_treatment_map.md),
[`filter_at_risk`](https://jkylearmstrong.github.io/pslongSim/reference/filter_at_risk.md)

## Examples

``` r
demo <- generate_patient_data_demographic(num_patients = 50, seed = 1)
trt_map <- suppressWarnings(define_treatment_map(levels(demo$Treatment)))
dat <- generate_longitudinal_data(demo, num_visits = 4, trt_map = trt_map)
head(dat)
#>   PatientID   Treatment Age GenderMale VisitNumber  VisitDate SideEffect
#> 1     P0001 Treatment_1  85          0           1 2024-01-04          0
#> 2     P0001 Treatment_1  85          0           2 2024-01-24          0
#> 3     P0001 Treatment_1  85          0           3 2024-02-26          0
#> 4     P0001 Treatment_1  85          0           4 2024-03-30          0
#> 5     P0002 Treatment_3  56          0           1 2023-12-30          0
#> 6     P0002 Treatment_3  56          0           2 2024-01-28          1
#>   Adherence Compliant Biomarker Outcome
#> 1         1         1     0.344  0.6930
#> 2         0         0    -0.593 -1.2253
#> 3         1         1    -0.377 -0.0641
#> 4         0         0    -0.825  0.7239
#> 5         0         0    -1.058 -0.4224
#> 6         0         0    -1.600  0.4250
```
