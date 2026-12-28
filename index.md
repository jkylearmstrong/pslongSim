# pslongSim

The goal of **pslongSim** is to provide a robust simulation framework
for evaluating propensity score methods for adjustment of time-varying
non-adherence in longitudinal randomized clinical trials.

For details on the architecture and division of labor between
`pslongSim` and `MLPScore`, see
[SEPARATION_NOTES.md](https://jkylearmstrong.github.io/pslongSim/SEPARATION_NOTES.md).

## Installation

You can install the development version of pslongSim from
[GitHub](https://github.com/jkylearmstrong/pslongSim) with:

``` r

# install.packages("devtools")
devtools::install_github("jkylearmstrong/pslongSim")
```

### Docker

A prebuilt image with R 4.5.2, pslongSim and the package versions in
`renv.lock` is available for Intel/AMD and ARM machines:

``` bash
docker run --rm -it ghcr.io/jkylearmstrong/pslongsim:latest
```

`latest` follows the `main` branch. See
[TIDYMODELS_DOCKER_GUIDE.txt](https://jkylearmstrong.github.io/pslongSim/TIDYMODELS_DOCKER_GUIDE.txt)
for running the pipeline and keeping its results.

## Dependencies

This package has a development dependency on **MLPScore** for running
the methods comparison pipeline. It is specified in `Suggests` and will
be resolved if you install with development tools:

``` r

# Install MLPScore from GitHub first
devtools::install_github("jkylearmstrong/ML-PScore")
```

Dependency contract: `pslongSim` → `MLPScore` is *Suggests-only*;
`MLPScore` has no dependency on `pslongSim` in any DESCRIPTION field.
The graph is acyclic by construction and guarded by
`tests/testthat/test-separation.R`.

### Baseline Estimators

`pslongSim` intentionally ships a small set of simple reference
estimators
([`fit_ps_tidymodels()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_ps_tidymodels.md),
[`compute_stabilized_iptw()`](https://jkylearmstrong.github.io/pslongSim/reference/compute_stabilized_iptw.md),
[`fit_msm_gee_cont()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_cont.md),
[`fit_msm_gee_bin()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_bin.md),
[`fit_msm_cox()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_cox.md))
so simulation sweeps are self-contained without `MLPScore` installed.
These are benchmarking baselines — for advanced estimation
(cross-fitting, TWANG, AIPW, diagnostics) use `MLPScore`.

## Running the Simulation

This project uses the `targets` R package for pipeline management. The
default pipeline lives in the package. To run the full simulation suite:

``` r

targets::tar_make()
```

This will:

- Generate synthetic patient demographics and longitudinal data (binary,
  continuous, and time-to-event).
- Fit propensity score models using GLM, Random Forest, and XGBoost.
- Compute stabilized IPTW weights.
- Fit Marginal Structural Models (MSM) and summarise results.

## Modifying the Experiment

You can modify the simulation parameters by editing the
[`make_default_simulation_targets()`](https://jkylearmstrong.github.io/pslongSim/reference/make_default_simulation_targets.md)
call in `_targets.R`:

- **Sample size**: Change `num_patients`, `num_visits`, and
  `tte_visits`.
- **Treatment effects**: Adjust `adh_shift`, `out_effect`, `logHR`, and
  `se_shift`.
- **Models**: Switch between different ML models with the `ps_models`
  argument.
- **Adherence model**: Set `adherence_type = "beta"` for continuous
  \[0,1\] adherence or `"binary"` for 0/1 compliance. Beta adherence
  produces more realistic dose-response patterns.

## Non-Linear & Longitudinal Confounding Features

### Outcome and Adherence Non-Linearities

When `non_linear_feature = TRUE`, interaction terms (e.g.,
`Age * SideEffect`) are added to the outcome linear predictor.
Similarly, non-linear terms can be injected into the adherence model
linear predictor using `nonlin_coefs_adherence`:

``` r

library(pslongSim)
demo <- generate_patient_data_demographic(num_patients = 1000, seed = 1)
trt_map <- suppressWarnings(define_treatment_map(levels(demo$Treatment)))

dat <- generate_longitudinal_data(
  demo, num_visits = 6, trt_map = trt_map,
  adherence_type = "beta", outcome_type = "continuous",
  non_linear_feature = TRUE,
  nonlin_coefs = c("Age:SideEffect" = 0.20),
  nonlin_coefs_adherence = c("step(Age, 65):SideEffect" = 0.25)
)
```

### Basis-Breaking Non-Linear Forms

`pslongSim` supports flexible non-linear terms that are tree-friendly
but linear-hostile:

- **Multi-way interactions**: `Age:SideEffect:Biomarker`
- **Step thresholds**: `step(Age, 65):SideEffect`
- **Quadratics / U-shapes**: `I(Age^2)`
- **Logic regions**: `xor(SideEffect, Compliant)`

### Treatment-Confounder Feedback

To model longitudinal confounding where past treatment compliance
influences future time-varying covariates, set `comp_feedback` in
`se_model` or `biom_model`:

``` r

dat <- generate_longitudinal_data(
  demo, num_visits = 6, trt_map = trt_map,
  se_model = list(intercept = -1.2, lag_se = 1.0, comp_feedback = 0.4),
  biom_model = list(intercept = 0, phi = 0.75, comp_feedback = 0.5)
)
```

See
[`vignette("getting-started")`](https://jkylearmstrong.github.io/pslongSim/articles/getting-started.md)
for a full walkthrough.

## Related Packages

`pslongSim` generates synthetic data that can stand in for protected
clinical data wherever a public example or test needs to look clinically
realistic. It is part of the same family of public packages as
[TempleCBE](https://github.com/jkylearmstrong/TempleCBE),
[omop-duck-db](https://github.com/jkylearmstrong/omop-duck-db), and
`MLPScore`.

## R Package Structure

- `R/`: Core simulation and analysis functions.
- `tests/`: Unit tests for ensuring reliability.
- `vignettes/`: Package vignettes.
- `_targets.R`: Loads the packaged default simulation pipeline.

## Results Summary

After running `tar_make()`, you can inspect results with:

``` r

targets::tar_read(summary_cont)
targets::tar_read(summary_bin)
targets::tar_read(summary_cox)
```

## Development

See
[CONTRIBUTING.md](https://github.com/jkylearmstrong/pslongSim/blob/main/.github/CONTRIBUTING.md)
for how to report a bug, set up a development copy, and open a pull
request.

`pslongSim` is developed **independently** of `MLPScore` — each repo
releases on its own cadence and neither requires lockstep changes in the
other.

Ground rules for contributors:

1.  **`MLPScore` may only ever be a `Suggests` dependency** (enforced by
    `tests/testthat/test-separation.R`). Core simulation and the
    baseline estimators must work with `MLPScore` absent.
2.  **This package owns the data-generating process.** New signal types
    (non-linearities, time-varying confounding, interactions) are added
    here; *detection* of that signal is MLPScore’s job. Do not add
    advanced estimation methods here — the exported estimators are
    intentionally simple baselines.
3.  **New DGP features** should: (a) be off by default
    (backward-compatible), (b) emit named columns (`NL_*` convention) so
    downstream `var_map`s can reference them, (c) come with invariant
    tests, and (d) get a scenario knob in
    `mlpscore_pipeline/_targets_mlpscore.R` if they should appear in the
    methods comparison.
4.  **Release process**: `Rscript release_workflow.R` prints the 10-step
    checklist.
5.  **Backlog** (including Dr. Zhao’s feature requests with design
    notes): see
    [TODO.md](https://jkylearmstrong.github.io/pslongSim/TODO.md).
