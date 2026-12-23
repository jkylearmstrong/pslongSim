# Getting Started with pslongSim

## Overview

**pslongSim** simulates longitudinal clinical trial data with
treatment-driven side effects, an AR(1) biomarker, time-varying
adherence, and one of three outcome types (continuous, binary, or
time-to-event). It provides a complete pipeline from data generation
through propensity score estimation, IPTW weighting, and marginal
structural model fitting.

## Quick Start

``` r

library(pslongSim)

# Generate 200 patients across 3 treatment arms
demo <- generate_patient_data_demographic(num_patients = 200, seed = 1)
trt_map <- suppressWarnings(define_treatment_map(levels(demo$Treatment)))

# Simulate continuous outcomes with 6 visits
dat <- generate_longitudinal_data(
  demo, num_visits = 6, trt_map = trt_map,
  adherence_type = "beta", outcome_type = "continuous"
)

cat("Rows:", nrow(dat), "\n")
#> Rows: 1200
cat("Columns:", paste(names(dat), collapse = ", "), "\n")
#> Columns: PatientID, Treatment, Age, GenderMale, VisitNumber, VisitDate, SideEffect, Adherence, Compliant, Biomarker, Outcome
```

## Propensity Score Estimation

Fit a propensity score model using GLM, Random Forest (ranger), or
XGBoost:

``` r

ps_glm <- fit_ps_tidymodels(dat, model = "glm")
cat("PS range:", range(ps_glm$ps_hat), "\n")
#> PS range: 0.002572941 0.213722
```

## IPTW and MSM

Compute stabilised inverse probability of treatment weights and fit a
marginal structural model:

``` r

dat$ps_hat <- ps_glm$ps_hat
dat_w <- compute_stabilized_iptw(dat)
cat("Weight range:", range(dat_w$w), "\n")
#> Weight range: 0.09249984 1.772975

msm <- fit_msm_gee_cont(dat_w)
summary(msm)
#> 
#> Call:
#> geepack::geeglm(formula = Outcome ~ Treatment + VisitNumber, 
#>     family = family, data = df_w, weights = w, id = .cluster_id, 
#>     corstr = "independence", std.err = "san.se")
#> 
#>  Coefficients:
#>                      Estimate  Std.err   Wald Pr(>|W|)    
#> (Intercept)           0.14456  0.13698  1.114 0.291262    
#> TreatmentTreatment_2  0.04126  0.15124  0.074 0.785012    
#> TreatmentTreatment_3 -0.14793  0.16390  0.815 0.366764    
#> VisitNumber           0.06984  0.02034 11.796 0.000594 ***
#> ---
#> Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
#> 
#> Correlation structure = independence 
#> Estimated Scale Parameters:
#> 
#>             Estimate Std.err
#> (Intercept)    1.795  0.0994
#> Number of clusters:   200  Maximum cluster size: 6
```

## Binary Outcome with GEE MSM

For binary outcomes, use `outcome_type = "binary"` and
[`fit_msm_gee_bin()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_gee_bin.md):

``` r

dat_bin <- generate_longitudinal_data(
  demo, num_visits = 6, trt_map = trt_map,
  adherence_type = "binary", outcome_type = "binary"
)
ps_bin <- fit_ps_tidymodels(dat_bin, model = "glm")
dat_bin$ps_hat <- ps_bin$ps_hat
dat_bin_w <- compute_stabilized_iptw(dat_bin)
msm_bin <- fit_msm_gee_bin(dat_bin_w)
#> Warning in eval(family$initialize): non-integer #successes in a binomial glm!
summary(msm_bin)
#> 
#> Call:
#> geepack::geeglm(formula = Outcome ~ Treatment + VisitNumber, 
#>     family = family, data = df_w, weights = w, id = .cluster_id, 
#>     corstr = "independence", std.err = "san.se")
#> 
#>  Coefficients:
#>                      Estimate Std.err  Wald Pr(>|W|)   
#> (Intercept)           -0.1378  0.1758  0.61   0.4333   
#> TreatmentTreatment_2   0.2263  0.1889  1.43   0.2310   
#> TreatmentTreatment_3   0.0862  0.1739  0.25   0.6202   
#> VisitNumber            0.1066  0.0336 10.06   0.0015 **
#> ---
#> Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
#> 
#> Correlation structure = independence 
#> Estimated Scale Parameters:
#> 
#>             Estimate Std.err
#> (Intercept)        1  0.0144
#> Number of clusters:   200  Maximum cluster size: 6
```

## Time-to-Event with Cox MSM

For time-to-event outcomes, use `outcome_type = "tte"` and
[`fit_msm_cox()`](https://jkylearmstrong.github.io/pslongSim/reference/fit_msm_cox.md):

``` r

tte <- generate_longitudinal_data(
  demo, num_visits = 8, trt_map = trt_map,
  adherence_type = "binary", outcome_type = "tte"
)
ivl <- filter_at_risk(tte$tte_intervals)
ps_tte <- fit_ps_tidymodels(ivl, model = "glm")
ivl$ps_hat <- ps_tte$ps_hat
ivl_w <- compute_stabilized_iptw(ivl)
cox_m <- fit_msm_cox(ivl_w)
#> Warning in survival::Surv(tstart, tstop, event): Stop time must be > start
#> time, NA created
summary(cox_m)
#> Call:
#> survival::coxph(formula = survival::Surv(tstart, tstop, event) ~ 
#>     Treatment, data = tte_ivl_w, weights = w, robust = TRUE, 
#>     cluster = PatientID)
#> 
#>   n= 1106, number of events= 61 
#>    (200 observations deleted due to missingness)
#> 
#>                        coef exp(coef) se(coef) robust se     z Pr(>|z|)
#> TreatmentTreatment_2  0.162     1.176    0.285     0.313  0.52     0.60
#> TreatmentTreatment_3 -0.561     0.571    0.333     0.360 -1.56     0.12
#> 
#>                      exp(coef) exp(-coef) lower .95 upper .95
#> TreatmentTreatment_2     1.176       0.85     0.637      2.17
#> TreatmentTreatment_3     0.571       1.75     0.282      1.16
#> 
#> Concordance= 0.59  (se = 0.036 )
#> Likelihood ratio test= 5.86  on 2 df,   p=0.05
#> Wald test            = 4.62  on 2 df,   p=0.1
#> Score (logrank) test = 5.58  on 2 df,   p=0.06,   Robust = 5.06  p=0.08
#> 
#>   (Note: the likelihood ratio and score tests assume independence of
#>      observations within a cluster, the Wald and robust score tests do not).
```

## Random Forest Propensity Scores

Use `model = "ranger"` for random forest PS estimation (requires the
`ranger` package):

``` r

ps_rf <- fit_ps_tidymodels(dat, model = "ranger")
cat("RF PS range:", range(ps_rf$ps_hat), "\n")
#> RF PS range: 0.000681 0.575
```

## Non-Linear Feature Detection

One of pslongSim’s key features is the ability to generate data with
non-linear interactions that are **undetectable by linear regression**
but **readily detectable by tree-based models**.

When `non_linear_feature = TRUE`, interaction terms (e.g.,
`Age * SideEffect`) are added to the outcome with no additive main
effects. Linear models can only capture additive effects, so they miss
this signal entirely. Random forests and XGBoost, which naturally
partition on feature interactions, detect it easily.

``` r

# Generate data WITH the non-linear interaction
set.seed(42)
demo <- generate_patient_data_demographic(num_patients = 1000, seed = 1)
trt_map <- suppressWarnings(define_treatment_map(levels(demo$Treatment)))

dat_nl <- generate_longitudinal_data(
  demo, num_visits = 6, trt_map = trt_map,
  adherence_type = "beta", outcome_type = "continuous",
  non_linear_feature = TRUE,
  nonlin_coefs = c("Age:SideEffect" = 0.20)
)

cat("NL columns:", paste(grep("^NL_", names(dat_nl), value = TRUE), collapse = ", "), "\n")
#> NL columns: NL_Age_SideEffect
```

### Linear Regression vs Random Forest

``` r

# Fit a linear model (additive only — cannot capture the interaction)
lm_additive <- lm(
  Outcome ~ Treatment + VisitNumber + Age + GenderMale +
    SideEffect + Biomarker + Compliant,
  data = dat_nl
)

# Fit a random forest
rf_fit <- randomForest::randomForest(
  Outcome ~ Treatment + VisitNumber + Age + GenderMale +
    SideEffect + Biomarker + Compliant,
  data = dat_nl, ntree = 200
)

cat("Linear model R-squared:", round(summary(lm_additive)$r.squared, 4), "\n")
#> Linear model R-squared: 0.828
cat("Random Forest R-squared:", round(1 - rf_fit$mse[200] / var(dat_nl$Outcome), 4), "\n")
#> Random Forest R-squared: 0.937
```

The random forest R-squared substantially exceeds the linear model
R-squared because the RF captures the `Age * SideEffect` interaction
that the linear model misses entirely.

### Custom Interactions

You can specify multiple interactions via `nonlin_coefs`:

``` r

dat_multi <- generate_longitudinal_data(
  demo, num_visits = 6, trt_map = trt_map,
  adherence_type = "beta", outcome_type = "continuous",
  non_linear_feature = TRUE,
  nonlin_coefs = c(
    "Age:SideEffect"   = 0.15,
    "Biomarker:Age"    = 0.10
  )
)

cat("NL columns:", paste(grep("^NL_", names(dat_multi), value = TRUE), collapse = ", "), "\n")
#> NL columns: NL_Age_SideEffect, NL_Biomarker_Age
```

## Using the Pipeline

The full simulation workflow is packaged as a `targets` pipeline:

``` r

library(pslongSim)
# Requires the 'targets' package
targets::tar_make()

# Read results
targets::tar_read(summary_cont)
targets::tar_read(msm_bin)
targets::tar_read(summary_cox)
```

## Session Info

``` r

sessionInfo()
#> R version 4.6.2 (2026-10-29)
#> Platform: x86_64-pc-linux-gnu
#> Running under: Ubuntu 26.04.1 LTS
#> 
#> Matrix products: default
#> BLAS:   /usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3 
#> LAPACK: /usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.32.so;  LAPACK version 3.12.0
#> 
#> locale:
#>  [1] LC_CTYPE=C.UTF-8       LC_NUMERIC=C           LC_TIME=C.UTF-8       
#>  [4] LC_COLLATE=C.UTF-8     LC_MONETARY=C.UTF-8    LC_MESSAGES=C.UTF-8   
#>  [7] LC_PAPER=C.UTF-8       LC_NAME=C              LC_ADDRESS=C          
#> [10] LC_TELEPHONE=C         LC_MEASUREMENT=C.UTF-8 LC_IDENTIFICATION=C   
#> 
#> time zone: UTC
#> tzcode source: system (glibc)
#> 
#> attached base packages:
#> [1] stats     graphics  grDevices utils     datasets  methods   base     
#> 
#> other attached packages:
#> [1] pslongSim_0.3.9
#> 
#> loaded via a namespace (and not attached):
#>  [1] tidyselect_1.2.1     timeDate_4052.112    dplyr_1.2.1         
#>  [4] farver_2.1.2         S7_1.0.1             fastmap_1.2.0       
#>  [7] digest_0.6.39        rpart_4.1.27         timechange_0.4.0    
#> [10] lifecycle_1.0.5      yardstick_1.5.0      survival_3.8-12     
#> [13] magrittr_2.0.5       compiler_4.6.2       rlang_1.3.0         
#> [16] sass_0.5.0           tools_4.6.2          yaml_2.3.12         
#> [19] data.table_1.18.6.1  knitr_1.52           DiceDesign_1.10     
#> [22] RColorBrewer_1.1-3   parsnip_1.7.0        withr_3.0.3         
#> [25] purrr_1.3.0          geepack_1.3.13       workflows_1.3.0     
#> [28] desc_1.4.3           nnet_7.3-21          grid_4.6.2          
#> [31] tune_2.1.0           sparsevctrs_0.4.0    future_1.83.0       
#> [34] ggplot2_4.0.5        globals_0.21.0       scales_1.4.0        
#> [37] MASS_7.3-66          cli_3.6.6            rmarkdown_2.33      
#> [40] ragg_1.6.0           generics_0.1.4       otel_0.3.0          
#> [43] future.apply_1.21.0  cachem_1.1.0         splines_4.6.2       
#> [46] dials_1.4.5          parallel_4.6.2       vctrs_0.7.4         
#> [49] hardhat_1.4.4        Matrix_1.7-6         jsonlite_2.1.0      
#> [52] listenv_1.2.0        systemfonts_1.3.6    gower_1.0.2         
#> [55] tidyr_1.3.2          jquerylib_0.1.4      recipes_1.4.0       
#> [58] glue_1.8.1           parallelly_1.50.0    pkgdown_2.2.1       
#> [61] codetools_0.2-20     rsample_1.3.2        lubridate_1.9.5     
#> [64] gtable_0.3.6         tibble_3.3.1         pillar_1.11.1       
#> [67] furrr_0.4.0          htmltools_0.5.9      ipred_0.9-16        
#> [70] randomForest_4.7-1.2 lava_1.12            R6_2.6.1            
#> [73] textshaping_1.1.0    evaluate_1.0.5       lattice_0.23-1      
#> [76] backports_1.5.1      broom_1.0.13         bslib_0.12.0        
#> [79] class_7.3-24         Rcpp_1.1.2           prodlim_2026.03.11  
#> [82] ranger_0.18.0        xfun_0.64            fs_2.1.0            
#> [85] pkgconfig_2.0.3
```
