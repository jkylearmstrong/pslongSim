# Fit Cox MSM (Start-Stop Intervals) with Robust SEs

Fits a Cox proportional hazards marginal structural model using
start-stop interval data and robust (cluster-robust) standard errors.

## Usage

``` r
fit_msm_cox(tte_ivl_w)
```

## Arguments

- tte_ivl_w:

  Weighted TTE interval data frame with columns `tstart`, `tstop`,
  `event`, `Treatment`, `PatientID`, and `w`.

## Value

A `coxph` object.

## See also

[`compute_stabilized_iptw`](https://jkylearmstrong.github.io/pslongSim/reference/compute_stabilized_iptw.md),
[`fit_msm_gee_cont`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_cont.md),
[`fit_msm_gee_bin`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_bin.md),
[`filter_at_risk`](https://jkylearmstrong.github.io/pslongSim/reference/filter_at_risk.md)

## Examples

``` r
demo <- generate_patient_data_demographic(num_patients = 50, seed = 1)
trt_map <- suppressWarnings(define_treatment_map(levels(demo$Treatment)))
tte <- generate_longitudinal_data(demo, num_visits = 6, trt_map = trt_map,
                                  outcome_type = "tte")
ivl <- filter_at_risk(tte$tte_intervals)
ps <- fit_ps_tidymodels(ivl, model = "glm")
ivl$ps_hat <- ps$ps_hat
ivl_w <- compute_stabilized_iptw(ivl)
cox_m <- fit_msm_cox(ivl_w)
summary(cox_m)
#> Call:
#> survival::coxph(formula = survival::Surv(tstart, tstop, event) ~ 
#>     Treatment, data = tte_ivl_w, weights = w, robust = TRUE, 
#>     cluster = PatientID)
#> 
#>   n= 271, number of events= 12 
#> 
#>                         coef exp(coef) se(coef) robust se      z Pr(>|z|)
#> TreatmentTreatment_2  0.4885    1.6298   0.6238    0.6635  0.736    0.462
#> TreatmentTreatment_3 -0.2280    0.7961   0.7381    0.7970 -0.286    0.775
#> 
#>                      exp(coef) exp(-coef) lower .95 upper .95
#> TreatmentTreatment_2    1.6298     0.6136     0.444     5.983
#> TreatmentTreatment_3    0.7961     1.2561     0.167     3.796
#> 
#> Concordance= 0.587  (se = 0.09 )
#> Likelihood ratio test= 1.33  on 2 df,   p=0.5
#> Wald test            = 1.06  on 2 df,   p=0.6
#> Score (logrank) test = 1.38  on 2 df,   p=0.5,   Robust = 0.9  p=0.6
#> 
#>   (Note: the likelihood ratio and score tests assume independence of
#>      observations within a cluster, the Wald and robust score tests do not).
```
