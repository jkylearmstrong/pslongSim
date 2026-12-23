# Build the Default Simulation Pipeline

Constructs a list of
[`targets::tar_target()`](https://docs.ropensci.org/targets/reference/tar_target.html)
objects representing the full longitudinal PS simulation workflow: data
generation, propensity score estimation, IPTW weighting, MSM fitting,
and summarisation.

## Usage

``` r
make_default_simulation_targets(
  num_patients = 300L,
  num_visits = 6L,
  tte_visits = 8L,
  seed_base = 10L,
  n_cohorts = 3L,
  ps_models = list(continuous = "glm", binary = "ranger", tte = "xgboost"),
  non_linear_feature = FALSE,
  nonlin_coefs = c(`Age:SideEffect` = 0.15),
  adh_shift = c(Treatment_1 = 0, Treatment_2 = -0.5, Treatment_3 = -0.9),
  out_effect = c(Treatment_1 = 0, Treatment_2 = 0.3, Treatment_3 = 0.7),
  logHR = c(Treatment_1 = 0, Treatment_2 = -0.2, Treatment_3 = -0.5),
  se_shift = c(Treatment_1 = 0, Treatment_2 = 0.2, Treatment_3 = 0.4)
)
```

## Arguments

- num_patients:

  Integer number of patients to simulate.

- num_visits:

  Integer number of visits for continuous and binary outcomes.

- tte_visits:

  Integer number of visits for time-to-event outcomes.

- seed_base:

  Integer base seed used to derive per-target seeds.

- n_cohorts:

  Integer number of treatment cohorts.

- ps_models:

  Named list with elements `continuous`, `binary`, and `tte`; each must
  be one of `"glm"`, `"ranger"`, or `"xgboost"`.

- non_linear_feature:

  Logical; whether to include interaction terms in data generation (see
  `nonlin_coefs`).

- nonlin_coefs:

  Named numeric vector of interaction coefficients passed to
  [`generate_longitudinal_data()`](https://jkylearmstrong.github.io/pslongSim/reference/generate_longitudinal_data.md).

- adh_shift:

  Numeric vector passed to
  [`define_treatment_map()`](https://jkylearmstrong.github.io/pslongSim/reference/define_treatment_map.md).

- out_effect:

  Numeric vector passed to
  [`define_treatment_map()`](https://jkylearmstrong.github.io/pslongSim/reference/define_treatment_map.md).

- logHR:

  Numeric vector passed to
  [`define_treatment_map()`](https://jkylearmstrong.github.io/pslongSim/reference/define_treatment_map.md).

- se_shift:

  Numeric vector passed to
  [`define_treatment_map()`](https://jkylearmstrong.github.io/pslongSim/reference/define_treatment_map.md).

## Value

A list of
[`targets::tar_target()`](https://docs.ropensci.org/targets/reference/tar_target.html)
objects.

## Examples

``` r
# Requires the 'targets' package
targets <- make_default_simulation_targets(num_patients = 10)
length(targets)
#> [1] 17
```
