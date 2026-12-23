# Fit a Propensity Score Model via Tidymodels

Fits a binary classification model for the probability of compliance
(propensity score) using a tidymodels workflow.

## Usage

``` r
fit_ps_tidymodels(
  df,
  model = c("glm", "xgboost", "ranger"),
  outcome = "Compliant",
  predictors = NULL,
  tune_ps = FALSE,
  resamples = NULL,
  grid = 20L
)
```

## Arguments

- df:

  Data frame containing the outcome and predictor columns.

- model:

  One of `"glm"`, `"xgboost"`, or `"ranger"`.

- outcome:

  Character: name of the binary outcome column.

- predictors:

  Character vector of predictor column names (passed to
  [`ps_recipe()`](https://jkylearmstrong.github.io/pslongSim/reference/ps_recipe.md)).
  Use `NULL` for the default set.

- tune_ps:

  If `TRUE`, performs tuning with
  [`rsample::vfold_cv`](https://rsample.tidymodels.org/reference/vfold_cv.html)
  and
  [`tune::tune_grid`](https://tune.tidymodels.org/reference/tune_grid.html).

- resamples:

  Optional `rsample` rset object; defaults to 5-fold cross-validation
  stratified on the outcome.

- grid:

  Integer grid size or a dials grid object.

## Value

A list with elements `workflow`, `fit`, and `ps_hat` (numeric vector of
propensity scores).

## See also

[`ps_recipe`](https://jkylearmstrong.github.io/pslongSim/reference/ps_recipe.md),
[`ps_model_spec`](https://jkylearmstrong.github.io/pslongSim/reference/ps_model_spec.md),
[`compute_stabilized_iptw`](https://jkylearmstrong.github.io/pslongSim/reference/compute_stabilized_iptw.md)

## Examples

``` r
demo <- generate_patient_data_demographic(num_patients = 80, seed = 1)
trt_map <- suppressWarnings(define_treatment_map(levels(demo$Treatment)))
dat <- generate_longitudinal_data(demo, num_visits = 4, trt_map = trt_map)
ps <- fit_ps_tidymodels(dat, model = "glm")
range(ps$ps_hat)
#> [1] 0.0608 0.7581
```
