# Fit GEE MSM for Continuous Outcomes

Fits a generalised estimating equations marginal structural model for a
continuous outcome, using an independence working correlation and robust
(sandwich) standard errors.

## Usage

``` r
fit_msm_gee_cont(df_w)
```

## Arguments

- df_w:

  Weighted data frame with columns `Outcome`, `Treatment`,
  `VisitNumber`, `PatientID`, and `w`.

## Value

A `geeglm` object.

## See also

[`compute_stabilized_iptw`](https://jkylearmstrong.github.io/pslongSim/reference/compute_stabilized_iptw.md),
[`fit_msm_gee_bin`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_bin.md),
[`fit_msm_cox`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_cox.md)

## Examples

``` r
demo <- generate_patient_data_demographic(num_patients = 50, seed = 1)
trt_map <- suppressWarnings(define_treatment_map(levels(demo$Treatment)))
dat <- generate_longitudinal_data(demo, num_visits = 4, trt_map = trt_map)
ps <- fit_ps_tidymodels(dat, model = "glm")
dat$ps_hat <- ps$ps_hat
dat_w <- compute_stabilized_iptw(dat)
msm <- fit_msm_gee_cont(dat_w)
summary(msm)
#> 
#> Call:
#> geepack::geeglm(formula = Outcome ~ Treatment + VisitNumber, 
#>     family = family, data = df_w, weights = w, id = .cluster_id, 
#>     corstr = "independence", std.err = "san.se")
#> 
#>  Coefficients:
#>                      Estimate Std.err Wald Pr(>|W|)
#> (Intercept)            0.0558  0.2835 0.04     0.84
#> TreatmentTreatment_2   0.1266  0.2583 0.24     0.62
#> TreatmentTreatment_3   0.3432  0.2656 1.67     0.20
#> VisitNumber            0.0507  0.0745 0.46     0.50
#> 
#> Correlation structure = independence 
#> Estimated Scale Parameters:
#> 
#>             Estimate Std.err
#> (Intercept)     1.46   0.154
#> Number of clusters:   50  Maximum cluster size: 4 
```
