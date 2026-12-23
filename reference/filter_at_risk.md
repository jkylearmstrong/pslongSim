# Filter Data to At-Risk Observations

Subsets a data frame to rows where the `AtRisk` column equals 1.

## Usage

``` r
filter_at_risk(df)
```

## Arguments

- df:

  Data frame with an `AtRisk` column.

## Value

Filtered data frame.

## See also

[`generate_longitudinal_data`](https://jkylearmstrong.github.io/pslongSim/reference/generate_longitudinal_data.md),
[`fit_msm_cox`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_cox.md)

## Examples

``` r
demo <- generate_patient_data_demographic(num_patients = 50, seed = 1)
trt_map <- suppressWarnings(define_treatment_map(levels(demo$Treatment)))
tte <- generate_longitudinal_data(demo, num_visits = 5, trt_map = trt_map,
                                  outcome_type = "tte")
nrow(tte$tte_intervals)
#> [1] 250
nrow(filter_at_risk(tte$tte_intervals))
#> [1] 227
```
