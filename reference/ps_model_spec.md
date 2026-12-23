# Model Specification Factory for Propensity Scores

Returns a parsnip model specification for one of three PS engines.

## Usage

``` r
ps_model_spec(model = c("glm", "xgboost", "ranger"), tune = FALSE)
```

## Arguments

- model:

  One of `"glm"`, `"xgboost"`, or `"ranger"`.

- tune:

  Logical; if `TRUE`, tuning placeholders are added for `mtry` (relevant
  for `"xgboost"` and `"ranger"`).

## Value

A `parsnip` model specification.

## Examples

``` r
# GLM specification (no extra dependencies)
spec <- ps_model_spec("glm")

# Ranger specification (requires ranger package)
if (requireNamespace("ranger", quietly = TRUE)) {
  spec_rf <- ps_model_spec("ranger")
}
```
