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
#> Warning: Stop time must be > start time, NA created
summary(cox_m)
#> Call:
#> survival::coxph(formula = survival::Surv(tstart, tstop, event) ~ 
#>     Treatment, data = tte_ivl_w, weights = w, robust = TRUE, 
#>     cluster = PatientID)
#> 
#>   n= 221, number of events= 9 
#>    (50 observations deleted due to missingness)
#> 
#>                         coef exp(coef) se(coef) robust se      z Pr(>|z|)
#> TreatmentTreatment_2  0.3388    1.4032   0.6450    0.7097  0.477    0.633
#> TreatmentTreatment_3 -1.5311    0.2163   1.1683    1.1569 -1.324    0.186
#> 
#>                      exp(coef) exp(-coef) lower .95 upper .95
#> TreatmentTreatment_2    1.4032     0.7126    0.3491     5.640
#> TreatmentTreatment_3    0.2163     4.6233    0.0224     2.088
#> 
#> Concordance= 0.674  (se = 0.081 )
#> Likelihood ratio test= 4.11  on 2 df,   p=0.1
#> Wald test            = 2.75  on 2 df,   p=0.3
#> Score (logrank) test = 3.45  on 2 df,   p=0.2,   Robust = 3.15  p=0.2
#> 
#>   (Note: the likelihood ratio and score tests assume independence of
#>      observations within a cluster, the Wald and robust score tests do not).
```
