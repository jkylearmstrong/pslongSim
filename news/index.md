# Changelog

## pslongSim (development version)

### Bug Fixes

- **[`targets::tar_make()`](https://docs.ropensci.org/targets/reference/tar_make.html)
  pipeline**:
  [`make_default_simulation_targets()`](https://jkylearmstrong.github.io/pslongSim/reference/make_default_simulation_targets.md)
  now passes its argument values into the targets it creates. Previously
  every run stopped at the first target with “object ‘num_patients’ not
  found”.

### Documentation

- **Single README source**: `README.Rmd` is the only README source and
  renders to `README.md`. The generated `README.html` is no longer
  tracked in git. The README gains a “Related Packages” section, and its
  list of non-linear forms now renders as a list.
- **MLPScore install source**: the README and pipeline now install
  `MLPScore` from `jkylearmstrong/ML-PScore`.
- **Contributing guide**: added `.github/CONTRIBUTING.md`.
- **Package website**: the pkgdown site is now deployed to GitHub Pages
  on every push to `main`.

### Changed Results

- **Time-to-event data now keeps first-visit events in the Cox model**:
  each patient’s first interval used to start and end at day 0, so
  [`fit_msm_cox()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_cox.md)
  dropped it along with any event at that visit. Time zero is now
  `visit_spacing_days` before the first visit. All `tstart` (after the
  first interval), `tstop` and `tte_subject$time` values are larger by
  `visit_spacing_days`, and Cox estimates change because the first-visit
  events are included. The simulated visits and events themselves are
  unchanged for a given seed.

### Development Infrastructure

- **renv no longer activates automatically**: removed the project
  `.Rprofile`, so opening the project uses your normal R library.
  `renv.lock` stays for reproducible installs and the Docker image. Run
  `renv::activate()` to opt back in locally.
- **Continuous integration**: fixed dependency resolution in the
  `R-CMD-check` workflow, extended it to R oldrel-4, and added test
  coverage, formatting, pkgdown, and secret-scanning workflows.
- **Docker image**: fixed the build, which failed because renv was never
  installed. The image now uses R 4.5.2, matching `renv.lock`, and takes
  every package from the lockfile. The runtime stage also installs
  Ubuntu security updates (`apt-get upgrade`). A new `docker` workflow
  builds and tests the image on Intel/AMD and ARM, and `.dockerignore`
  now lists what goes into the image, so local files stay out. After the
  tests pass on `main`, the image is published to GitHub Container
  Registry and, once its credentials are set, Docker Hub.
- **Formatting**: R code is now formatted with
  [air](https://posit-dev.github.io/air/).

## pslongSim 0.3.9

### Bug Fixes

- **`nonlin_coefs_adherence` variable aliasing**: The per-row
  environment used to evaluate adherence non-linear terms bound both
  `Compliant` and `Adherence` to the same lagged binary compliance flag,
  so a term like `"Age:Adherence"` silently evaluated against the wrong
  (binary, not continuous) variable. Added a real lagged continuous
  `prev_adh` tracker so `Adherence` now resolves correctly, and
  documented the available lagged/current-visit variables for
  `nonlin_coefs_adherence` terms.
- **AR(1) biomarker baseline persistence**: The biomarker process
  mean-reverted to the population `biom_model$intercept` rather than
  each subject’s own `b0_subj` baseline, so `sd_b0`-driven
  between-subject heterogeneity decayed geometrically (`phi^t`) toward
  zero over the course of a trial instead of persisting. `b0_subj` is
  now a true per-subject random intercept that the AR(1) process reverts
  to at every visit.

### CRAN Readiness

- **License**: switched to dual `GPL-3 | MIT + file LICENSE`, matching
  the rest of the public package ecosystem.
- **Removed `Remotes:` field**: CRAN rejects packages with a `Remotes:`
  field; `MLPScore` remains a `Suggests`-only dependency, installable
  manually from GitHub when needed.

## pslongSim 0.3.8

### New DGP Features & Hygiene

- **Adherence Non-Linearity**: Added `nonlin_coefs_adherence` parameter
  to
  [`generate_longitudinal_data()`](https://jkylearmstrong.github.io/pslongSim/reference/generate_longitudinal_data.md)
  to inject non-linear propensity score interaction terms into `lp_adh`.
- **Basis-Breaking Non-Linear Forms**: Extended non-linear term
  evaluation to support 3-way interactions (`"A:B:C"`), step thresholds
  (`"step(Age, 65):SideEffect"`), quadratic terms (`"I(Age^2)"`), and
  logic/region effects (`"xor(SideEffect, Compliant)"`).
- **Treatment-Confounder Feedback**: Added `se_model$comp_feedback` and
  `biom_model$comp_feedback` coefficients to simulate longitudinal
  confounding where past treatment adherence shifts future side-effects
  and AR(1) biomarker levels.
- **Property-Based Invariants**: Added property-based unit tests
  enforcing monotonic visit indices, adherence parameter bounds
  `[0, 1]`, and non-negative IPTW weight values.
- **Git Hygiene & Pipeline Safety**: Created `.gitattributes` to
  normalize text line endings across systems, and added an startup check
  in `mlpscore_pipeline/_targets_mlpscore.R` for `MLPScore`.

## pslongSim 0.3.7

### Documentation & Separation Guards

- **Baseline estimators documented**:
  [`fit_ps_tidymodels()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_ps_tidymodels.md),
  [`compute_stabilized_iptw()`](https://jkylearmstrong.github.io/pslongSim/reference/compute_stabilized_iptw.md),
  and the `fit_msm_*()` family are now explicitly documented (roxygen +
  SEPARATION_NOTES) as intentional simple baseline/reference estimators
  for benchmarking simulation output; advanced ML estimation lives
  exclusively in `MLPScore`.
- **Dependency direction documented**: SEPARATION_NOTES now states the
  acyclic dependency contract — `pslongSim` → `MLPScore` is
  Suggests-only; `MLPScore` → `pslongSim` is nonexistent.
- **New structural test**: `test-separation.R` guards that MLPScore
  never becomes a hard dependency and that baseline estimators stay
  exported.
- **Independent development documented**: README gains a Development
  section (ground rules for contributing to pslongSim as a standalone
  package); TODO.md tracks the backlog, including design notes for the
  requested DGP features (adherence-model non-linearity,
  treatment-confounder feedback, higher-order interactions).

## pslongSim 0.3.6

### Bug Fixes & Refactoring

- **Outcome Formula**: Fixed operator-precedence bug in `simulate.R` for
  binary vs. continuous/beta compliance outcome calculations.
- **GEE Clustering (Stabilized IPTW)**: Replaced
  [`merge()`](https://rdrr.io/r/base/merge.html) with
  [`ave()`](https://rdrr.io/r/stats/ave.html) in
  [`compute_stabilized_iptw()`](https://jkylearmstrong.github.io/pslongSim/reference/compute_stabilized_iptw.md)
  to fully preserve original row ordering, avoiding scrambled-row bugs
  in GEE cluster modeling.
- **Cumulative IPTW Calculation**: Added `id_var = "PatientID"` and
  implemented cumulative weight multiplication across patient timelines
  using [`cumprod()`](https://rdrr.io/r/base/cumsum.html). Added
  defensive handling for factor-type compliance columns.
- **TTE Patient Mapping**: Corrected TTE event assignment loop to map
  patients robustly by ID key from
  [`tapply()`](https://rdrr.io/r/base/tapply.html) instead of assuming
  alphabetical row indexing.
- **MSM Fit Errors**: Reworded `tryCatch` error prefixes to prevent
  masking non-convergence errors.
- **GEE Cluster Detection**: Converted `PatientID` to numeric factor in
  `.fit_msm_gee()` so `geepack` correctly detects cluster boundaries via
  `diff(as.numeric(id))` (character IDs like `"P0001"` coerced to `NA`,
  causing all rows to be treated as a single cluster).
- **Tuning (mtry)**: Pre-baked recipes in
  [`fit_ps_tidymodels()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_ps_tidymodels.md)
  to dynamically finalize `mtry()` parameter ranges, resolving the dials
  tuning unknowns error when `tune_ps = TRUE`.
- **Extraction Robustness Check**: Added a comprehensive list of
  standard positive levels to
  [`fit_ps_tidymodels()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_ps_tidymodels.md)
  (including `"Yes"`, `"Compliant"`, `"1"`, etc.) and warning messages
  if non-standard levels are target classes to prevent silent propensity
  score class flips.

### Dependency Alignment

- Formally registered `MLPScore` under `Suggests` in `DESCRIPTION` and
  added `Remotes: github::jkylearmstrong-temple/ML-PScore` to avoid
  circular dependency loops while allowing resolution during
  development.

## pslongSim 0.3.5

### CRAN Readiness

- Fixed Title field to comply with CRAN policy: removed package name
  prefix (was `pslongSim: Longitudinal Propensity Score Simulation`, now
  `Longitudinal Propensity Score Simulation for Clinical Trials`). This
  eliminates the CRAN NOTE about the Title starting with the package
  name.

## pslongSim 0.3.4

### Bug Fixes

- Added `.Rprofile` to `.Rbuildignore` — prevents `R CMD build` from
  including the renv activation script (which would fail on install
  because `renv/activate.R` is excluded).

### Documentation

- Added `@examples` to
  [`inv_logit()`](https://jkylearmstrong.github.io/pslongSim/reference/inv_logit.md),
  [`clamp()`](https://jkylearmstrong.github.io/pslongSim/reference/clamp.md),
  and
  [`make_default_simulation_targets()`](https://jkylearmstrong.github.io/pslongSim/reference/make_default_simulation_targets.md)
  (all remaining exported functions without examples).
- Fixed
  [`fit_msm_cox()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_cox.md)
  `@seealso` to include
  [`fit_msm_gee_bin()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_bin.md)
  (was missing from the cross-reference triangle).

## pslongSim 0.3.3

### Improvements

- **Recycling warning silenced for scalar defaults**:
  [`define_treatment_map()`](https://jkylearmstrong.github.io/pslongSim/reference/define_treatment_map.md)
  no longer warns when a scalar default (e.g., `adh_shift = 0`) is
  recycled to match multiple treatment levels. Only length \> 1
  mismatches trigger warnings.
- **Extracted `.fit_msm_gee()` internal helper**:
  [`fit_msm_gee_cont()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_cont.md)
  and
  [`fit_msm_gee_bin()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_bin.md)
  are now thin wrappers around a shared function, eliminating the
  duplicated GEE/tryCatch/validation code.
- **Removed redundant
  [`require_suggested()`](https://jkylearmstrong.github.io/pslongSim/reference/require_suggested.md)
  calls**: `geepack` and `survival` are in `Imports` (always installed),
  so the guards were unnecessary.
- **`@examples` added** to
  [`fit_msm_gee_bin()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_bin.md)
  and
  [`filter_at_risk()`](https://jkylearmstrong.github.io/pslongSim/reference/filter_at_risk.md).
- **`@seealso` cross-references** added to
  [`fit_msm_gee_bin()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_bin.md)
  and
  [`filter_at_risk()`](https://jkylearmstrong.github.io/pslongSim/reference/filter_at_risk.md).
- **Test skip guards**: `skip_if_not_installed("xgboost")`,
  `skip_if_not_installed("ranger")`, and
  `skip_if_not_installed("randomForest")` added to relevant tests so the
  suite passes without those optional packages.

### Documentation

- Vignette expanded with binary outcome, TTE/Cox MSM, and Ranger PS
  model sections.
- README updated with adherence model description (beta vs binary).

## pslongSim 0.3.2

### Improvements

- **`nonlin_coefs` validation**: malformed entries (e.g.,
  `"Age+SideEffect"` instead of `"Age:SideEffect"`) now emit warnings
  instead of being silently skipped. Missing variable names also
  generate informative warnings.
- **`sd_frailty` now used**: the `tte_model$sd_frailty` parameter
  (previously declared but unused) now controls the TTE frailty standard
  deviation. Previously `outcome_model$sd_subject` was used for both
  continuous/binary and TTE outcomes.
- **`xgboost` and `ranger` moved to Suggests**: these packages are only
  needed when `model = "xgboost"` or `model = "ranger"` is requested.
  The GLM path now works without them.
- **Reduced code duplication**: non-linear interaction column creation
  and linear-predictor addition extracted into
  [`build_nl_columns()`](https://jkylearmstrong.github.io/pslongSim/reference/build_nl_columns.md)
  and
  [`add_nl_to_lp()`](https://jkylearmstrong.github.io/pslongSim/reference/add_nl_to_lp.md)
  internal helpers.
- **`@examples` added** to all key exported functions:
  `generate_patient_data_demographic`, `generate_longitudinal_data`,
  `define_treatment_map`, `ps_recipe`, `ps_model_spec`,
  `fit_ps_tidymodels`, `compute_stabilized_iptw`, `fit_msm_gee_cont`,
  and `fit_msm_cox`.
- **`@seealso` cross-references** added to documentation for related
  functions.
- Removed stale `.pred_1` from
  [`globalVariables()`](https://rdrr.io/r/utils/globalVariables.html).
- Removed redundant `stringsAsFactors = FALSE` from
  [`define_treatment_map()`](https://jkylearmstrong.github.io/pslongSim/reference/define_treatment_map.md).
- Removed unnecessary `LazyData: true` from DESCRIPTION.
- Fixed stale `NL_Feature` reference in `example/minimal.R`.

### Testing

- Added tests for non-linear features in binary and TTE outcomes.
- Added tests for `nonlin_coefs` validation (malformed names, missing
  variables).
- Added edge-case tests for
  [`clamp()`](https://jkylearmstrong.github.io/pslongSim/reference/clamp.md)
  (NA, NaN, Inf, lower==upper, empty input).

## pslongSim 0.3.1

### Changes

- **`non_linear_feature` default changed to `FALSE`** for backward
  compatibility. Explicitly set to `TRUE` to enable interaction
  generation.
- **New `nonlin_coefs` parameter** on
  [`generate_longitudinal_data()`](https://jkylearmstrong.github.io/pslongSim/reference/generate_longitudinal_data.md)
  and
  [`make_default_simulation_targets()`](https://jkylearmstrong.github.io/pslongSim/reference/make_default_simulation_targets.md).
  A named numeric vector of interaction coefficients (e.g.,
  `c("Age:SideEffect" = 0.15)`). Multiple interactions are supported;
  each creates an `NL_<VarA>_<VarB>` column.
- Removed hardcoded `NL_Feature` column; interactions are now generated
  dynamically from `nonlin_coefs` names.

### Infrastructure

- Modernised CI workflow: multi-OS matrix (macOS, Windows, Ubuntu),
  updated `actions/checkout` to v4, `r-lib/actions` to v2, RSPM enabled.
- Added `VignetteBuilder: knitr` and `pkgdown` site configuration
  (`_pkgdown.yml`).
- Added vignette `getting-started` demonstrating non-linear feature
  detection (linear regression vs random forest).
- Added `*.tar.gz` to `.gitignore` to exclude built tarballs.

## pslongSim 0.3.0

### New Features

- **Non-linear interaction feature** (`non_linear_feature` parameter):
  adds a multiplicative `Age * SideEffect` interaction to the outcome
  with no additive main effects. This signal is undetectable by linear
  regression but readily detectable by tree-based models (random forest,
  XGBoost). Enabled by default in
  [`generate_longitudinal_data()`](https://jkylearmstrong.github.io/pslongSim/reference/generate_longitudinal_data.md)
  and
  [`make_default_simulation_targets()`](https://jkylearmstrong.github.io/pslongSim/reference/make_default_simulation_targets.md).
- [`filter_at_risk()`](https://jkylearmstrong.github.io/pslongSim/reference/filter_at_risk.md)
  utility: extracts at-risk observations from TTE interval data,
  replacing repeated `subset(df, AtRisk == 1)` calls.

### Improvements

- **Input validation**: all exported functions now validate inputs and
  raise informative errors on missing columns, wrong types, or
  insufficient rows.
- **Error handling**: MSM fitting functions (`fit_msm_gee_cont`,
  `fit_msm_gee_bin`, `fit_msm_cox`) now wrap model calls in
  [`tryCatch()`](https://rdrr.io/r/base/conditions.html) and report the
  underlying error message.
- **Dynamic PS column extraction**:
  [`fit_ps_tidymodels()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_ps_tidymodels.md)
  no longer hardcodes `.pred_1`; it dynamically identifies the
  positive-class probability column, supporting arbitrary factor level
  names.
- **Functional `outcome` parameter**:
  [`ps_recipe()`](https://jkylearmstrong.github.io/pslongSim/reference/ps_recipe.md)
  and
  [`fit_ps_tidymodels()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_ps_tidymodels.md)
  now accept a custom `outcome` column name and `predictors` vector,
  replacing the previously hardcoded formula.
- **Consistent parameter naming**:
  [`make_default_simulation_targets()`](https://jkylearmstrong.github.io/pslongSim/reference/make_default_simulation_targets.md)
  now uses `num_patients` and `num_visits` (matching the simulation
  functions) instead of `n_patients` / `n_visits`.
- Removed unused `dplyr` imports (`filter`, `select`, `mutate`,
  `group_by`).
- Switched from `import` to `importFrom` for all tidymodels
  dependencies, reducing namespace pollution.
- Moved `targets` and `MASS` from `Imports` to `Suggests` (they are only
  needed for the pipeline entry point and the multivariate normal draw,
  respectively).
- Added
  [`clamp()`](https://jkylearmstrong.github.io/pslongSim/reference/clamp.md)
  validation: errors when `lower > upper` instead of silently returning
  incorrect values.
- Added recycling warning in
  [`define_treatment_map()`](https://jkylearmstrong.github.io/pslongSim/reference/define_treatment_map.md)
  when parameter vectors have mismatched lengths.
- Removed redundant `stringsAsFactors = FALSE` (default since R 4.0).
- Removed commented-out `install.packages("targets")` from `_targets.R`.

### Testing

- Comprehensive test suite: 40+ tests covering utilities, treatment
  maps, simulation (all 3 outcome types, non-linear feature), PS fitting
  (GLM, XGBoost, named factor levels), IPTW weights, MSM models,
  pipeline structure, and input validation edge cases.
- Added `skip_on_cran()` to slow ML-dependent tests.
- Added `test-nonlinear.R` verifying that the interaction feature is
  undetectable by additive linear models but captured by random forest.

### Documentation

- Updated roxygen2 documentation for all exported functions.
- Updated `example/minimal.R` to demonstrate the non-linear feature.
- Updated README.Rmd with non-linear feature description.

## pslongSim 0.2.0

- Packaged the default longitudinal propensity score simulation pipeline
  as a reusable function
  [`make_default_simulation_targets()`](https://jkylearmstrong.github.io/pslongSim/reference/make_default_simulation_targets.md).
- Streamlined the repository-level `_targets.R` configuration file to
  invoke the packaged pipeline directly.
- Configured GitHub Actions CI workflow to verify package integrity and
  run unit tests on push and pull requests on modern R releases.
- Updated `.Rbuildignore` to ignore top-level development and pipeline
  directories (like `_targets/` and `mlpscore_pipeline/`) to ensure
  clean packages.
- Updated unit tests to verify the pipeline builder structure.

## pslongSim 0.1.2

- Updated maintainer email to `j.kyle.armstrong@temple.edu` in
  `DESCRIPTION`.

## pslongSim 0.1.1

- Fixed classification outcome error in
  [`fit_ps_tidymodels()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_ps_tidymodels.md)
  by ensuring `Compliant` is converted to a factor.
- Updated
  [`ps_model_spec()`](https://jkylearmstrong.github.io/pslongSim/reference/ps_model_spec.md)
  to correctly handle optional tuning, allowing for non-tuned `xgboost`
  and `ranger` models.
- Improved `.gitignore` to exclude `_targets/` and simulation log files.
- Added unit tests for factor conversion and tuning logic.
