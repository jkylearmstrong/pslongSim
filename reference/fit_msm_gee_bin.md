# Fit GEE MSM for Binary Outcomes

Fits a generalised estimating equations marginal structural model for a
binary outcome, using an independence working correlation and robust
(sandwich) standard errors.

## Usage

``` r
fit_msm_gee_bin(df_w)
```

## Arguments

- df_w:

  Weighted data frame with columns `Outcome`, `Treatment`,
  `VisitNumber`, `PatientID`, and `w`.

## Value

A `geeglm` object.

## See also

[`compute_stabilized_iptw`](https://jkylearmstrong.github.io/pslongSim/reference/compute_stabilized_iptw.md),
[`fit_msm_gee_cont`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_cont.md),
[`fit_msm_cox`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_cox.md)

## Examples

``` r
demo <- generate_patient_data_demographic(num_patients = 50, seed = 1)
trt_map <- suppressWarnings(define_treatment_map(levels(demo$Treatment)))
dat <- generate_longitudinal_data(demo, num_visits = 4, trt_map = trt_map,
                                  outcome_type = "binary")
ps <- fit_ps_tidymodels(dat, model = "glm")
dat$ps_hat <- ps$ps_hat
dat_w <- compute_stabilized_iptw(dat)
msm <- fit_msm_gee_bin(dat_w)
#> Warning: non-integer #successes in a binomial glm!
summary(msm)
#> 
#> Call:
#> geepack::geeglm(formula = Outcome ~ Treatment + VisitNumber, 
#>     family = family, data = df_w, weights = w, id = .cluster_id, 
#>     corstr = "independence", std.err = "san.se")
#> 
#>  Coefficients:
#>                      Estimate Std.err  Wald Pr(>|W|)
#> (Intercept)            0.1212  0.4796 0.064    0.800
#> TreatmentTreatment_2  -0.7896  0.5217 2.290    0.130
#> TreatmentTreatment_3   0.4043  0.4409 0.841    0.359
#> VisitNumber            0.1393  0.1569 0.788    0.375
#> 
#> Correlation structure = independence 
#> Estimated Scale Parameters:
#> 
#>             Estimate Std.err
#> (Intercept)   0.9987 0.06228
#> Number of clusters:   50  Maximum cluster size: 4 
```
