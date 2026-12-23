# Compute Stabilized IPTW for Binary Compliance

Calculates stabilised inverse probability of treatment weights using
marginal and conditional (propensity-score) probabilities of compliance.
Optionally truncates extreme weights at specified quantiles.

## Usage

``` r
compute_stabilized_iptw(
  df,
  c_var = "Compliant",
  ps_var = "ps_hat",
  visit_var = "VisitNumber",
  id_var = "PatientID",
  truncate = c(0.01, 0.99)
)
```

## Arguments

- df:

  Data frame containing the compliance, propensity score, and visit
  number columns.

- c_var:

  Character: name of the binary compliance column.

- ps_var:

  Character: name of the propensity score column.

- visit_var:

  Character: name of the visit number column.

- id_var:

  Character: name of the patient identifier column used for cumulative
  weight calculation across visits.

- truncate:

  Numeric vector of length 2 giving the lower and upper quantiles for
  weight trimming. Set to `NULL` to disable.

## Value

A data frame (the input with an additional `w` column).

## Details

This is a simple *baseline/reference* implementation for benchmarking
simulation output; for advanced weighting with clipping diagnostics see
MLPScore.

## See also

[`fit_ps_tidymodels`](https://jkylearmstrong.github.io/pslongSim/reference/fit_ps_tidymodels.md),
[`fit_msm_gee_cont`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_cont.md)

## Examples

``` r
demo <- generate_patient_data_demographic(num_patients = 50, seed = 1)
trt_map <- suppressWarnings(define_treatment_map(levels(demo$Treatment)))
dat <- generate_longitudinal_data(demo, num_visits = 4, trt_map = trt_map)
ps <- fit_ps_tidymodels(dat, model = "glm")
dat$ps_hat <- ps$ps_hat
dat_w <- compute_stabilized_iptw(dat)
range(dat_w$w)
#> [1] 0.2120829 3.6535208
```
