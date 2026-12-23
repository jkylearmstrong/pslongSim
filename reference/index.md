# Package index

## Data Simulation

Functions for generating synthetic clinical trial data.

- [`generate_patient_data_demographic()`](https://jkylearmstrong.github.io/pslongSim/reference/generate_patient_data_demographic.md)
  : Generate Demographics
- [`generate_longitudinal_data()`](https://jkylearmstrong.github.io/pslongSim/reference/generate_longitudinal_data.md)
  : Generate Longitudinal Data with Side-Effects, AR(1) Biomarker, and
  Multiple Outcome Types
- [`define_treatment_map()`](https://jkylearmstrong.github.io/pslongSim/reference/define_treatment_map.md)
  : Define Treatment Relationship Map

## Propensity Score Models

Tidymodels-based PS estimation (GLM, XGBoost, Ranger).

- [`fit_ps_tidymodels()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_ps_tidymodels.md)
  : Fit a Propensity Score Model via Tidymodels
- [`ps_recipe()`](https://jkylearmstrong.github.io/pslongSim/reference/ps_recipe.md)
  : Build a Propensity Score Recipe
- [`ps_model_spec()`](https://jkylearmstrong.github.io/pslongSim/reference/ps_model_spec.md)
  : Model Specification Factory for Propensity Scores

## Weighting and MSM

IPTW computation and marginal structural model fitting.

- [`compute_stabilized_iptw()`](https://jkylearmstrong.github.io/pslongSim/reference/compute_stabilized_iptw.md)
  : Compute Stabilized IPTW for Binary Compliance
- [`filter_at_risk()`](https://jkylearmstrong.github.io/pslongSim/reference/filter_at_risk.md)
  : Filter Data to At-Risk Observations
- [`fit_msm_gee_cont()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_cont.md)
  : Fit GEE MSM for Continuous Outcomes
- [`fit_msm_gee_bin()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_bin.md)
  : Fit GEE MSM for Binary Outcomes
- [`fit_msm_cox()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_cox.md)
  : Fit Cox MSM (Start-Stop Intervals) with Robust SEs

## Pipeline

targets-based simulation pipeline.

- [`make_default_simulation_targets()`](https://jkylearmstrong.github.io/pslongSim/reference/make_default_simulation_targets.md)
  : Build the Default Simulation Pipeline

## Utilities

Helper functions.

- [`inv_logit()`](https://jkylearmstrong.github.io/pslongSim/reference/inv_logit.md)
  : Inverse Logit
- [`clamp()`](https://jkylearmstrong.github.io/pslongSim/reference/clamp.md)
  : Clamp Numeric Values
