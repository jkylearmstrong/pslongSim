# Build a Propensity Score Recipe

Constructs a recipes preprocessing pipeline for propensity score
estimation. The outcome column is converted to a factor (required for
binary classification), dummy-encoded, zero-variance predictors are
removed, and numeric predictors are normalised.

## Usage

``` r
ps_recipe(df, outcome = "Compliant", predictors = NULL)
```

## Arguments

- df:

  Data frame containing the outcome and predictor columns.

- outcome:

  Character: name of the binary outcome column.

- predictors:

  Character vector of predictor column names. When `NULL` (the default),
  a standard set is used (`Treatment`, `VisitNumber`, `Age`,
  `GenderMale`, `SideEffect`, `Biomarker`).

## Value

A
[`recipes::recipe`](https://recipes.tidymodels.org/reference/recipe.html)
object.

## Details

Note: the estimation functions in pslongSim are intentionally simple
*baseline/reference estimators* used to benchmark simulation output. For
advanced ML propensity score estimation (cross-fitting, clipping, twang,
diagnostics), use the MLPScore package.

## Examples

``` r
demo <- generate_patient_data_demographic(num_patients = 50, seed = 1)
trt_map <- suppressWarnings(define_treatment_map(levels(demo$Treatment)))
dat <- generate_longitudinal_data(demo, num_visits = 4, trt_map = trt_map)
rec <- ps_recipe(dat)
rec
#> 
#> ── Recipe ──────────────────────────────────────────────────────────────────────
#> 
#> ── Inputs 
#> Number of variables by role
#> outcome:   1
#> predictor: 6
#> 
#> ── Operations 
#> • Dummy variables from: recipes::all_nominal_predictors()
#> • Zero variance filter on: recipes::all_predictors()
#> • Centering and scaling for: recipes::all_numeric_predictors()
```
