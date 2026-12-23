# Define Treatment Relationship Map

Creates a data frame mapping treatment levels to their effect parameters
(adherence shift, outcome effect, log-hazard ratio, and side-effect
shift).

## Usage

``` r
define_treatment_map(
  levels,
  adh_shift = 0,
  out_effect = 0,
  logHR = 0,
  se_shift = 0
)
```

## Arguments

- levels:

  Character vector of treatment levels (must be non-empty).

- adh_shift:

  Numeric vector: logit shift for adherence. Recycled to match
  `length(levels)`; a length mismatch generates a warning.

- out_effect:

  Numeric vector: main effect for outcome (continuous/binary). Recycled
  with warning on length mismatch.

- logHR:

  Numeric vector: log-hazard ratio for TTE. Recycled with warning on
  length mismatch.

- se_shift:

  Numeric vector: logit shift for side-effect risk. Recycled with
  warning on length mismatch.

## Value

A data.frame with one row per treatment level and rownames equal to the
treatment level strings.

## Examples

``` r
map <- define_treatment_map(
  c("Placebo", "Drug_A", "Drug_B"),
  adh_shift  = c(0, -0.5, -0.9),
  out_effect = c(0, 0.3, 0.7),
  logHR      = c(0, -0.2, -0.5),
  se_shift   = c(0, 0.2, 0.4)
)
map
#>         Treatment adh_shift out_effect logHR se_shift
#> Placebo   Placebo       0.0        0.0   0.0      0.0
#> Drug_A     Drug_A      -0.5        0.3  -0.2      0.2
#> Drug_B     Drug_B      -0.9        0.7  -0.5      0.4
```
