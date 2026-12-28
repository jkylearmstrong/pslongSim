test_that("default simulation pipeline helper returns the full target list", {
  skip_if_not_installed("targets")
  targets <- make_default_simulation_targets()
  expect_type(targets, "list")
  expect_length(targets, 17L)
})

test_that("pipeline parameter naming is consistent", {
  f <- formals(make_default_simulation_targets)
  expect_true("num_patients" %in% names(f))
  expect_true("num_visits" %in% names(f))
  expect_false("n_patients" %in% names(f))
  expect_false("n_visits" %in% names(f))
})

test_that("pipeline validates inputs", {
  expect_error(
    make_default_simulation_targets(num_patients = 0),
    "must be positive"
  )
  expect_error(
    make_default_simulation_targets(num_visits = -1),
    "must be positive"
  )
})

test_that("pipeline accepts non_linear_feature and nonlin_coefs parameters", {
  skip_if_not_installed("targets")
  targets <- make_default_simulation_targets(non_linear_feature = FALSE)
  expect_length(targets, 17L)

  targets2 <- make_default_simulation_targets(
    non_linear_feature = TRUE,
    nonlin_coefs = c("Age:SideEffect" = 0.20)
  )
  expect_length(targets2, 17L)
})

test_that("pipeline runs and uses the supplied arguments", {
  skip_on_cran()
  skip_if_not_installed("targets")
  skip_if_not_installed("MASS")
  skip_if_not_installed("withr")
  withr::local_dir(withr::local_tempdir())

  targets::tar_script({
    library(pslongSim)
    targets::tar_option_set(packages = "pslongSim")
    make_default_simulation_targets(
      num_patients = 60L,
      num_visits = 3L,
      tte_visits = 5L,
      seed_base = 42L,
      n_cohorts = 2L,
      ps_models = list(continuous = "glm", binary = "glm", tte = "glm"),
      non_linear_feature = TRUE,
      nonlin_coefs = c("Age:SideEffect" = 0.01),
      adh_shift = c(Treatment_1 = 0, Treatment_2 = -0.1),
      out_effect = c(Treatment_1 = 0, Treatment_2 = 0.2),
      logHR = c(Treatment_1 = 0, Treatment_2 = -0.3),
      se_shift = c(Treatment_1 = 0, Treatment_2 = 0.4)
    )
  })
  suppressWarnings(targets::tar_make(
    callr_function = NULL,
    reporter = "silent"
  ))

  expect_length(targets::tar_errored(), 0L)
  expect_length(targets::tar_completed(), 17L)

  demo <- targets::tar_read_raw("demo")
  trt_map <- targets::tar_read_raw("trt_map")
  dat_cont <- targets::tar_read_raw("dat_cont")
  expect_identical(
    demo,
    generate_patient_data_demographic(60L, seed = 42L, n_cohorts = 2L)
  )
  expect_equal(trt_map$adh_shift, c(0, -0.1))
  expect_equal(trt_map$out_effect, c(0, 0.2))
  expect_equal(trt_map$logHR, c(0, -0.3))
  expect_equal(trt_map$se_shift, c(0, 0.4))
  expect_identical(
    dat_cont,
    generate_longitudinal_data(
      demo,
      num_visits = 3L,
      seed = 43L,
      trt_map = trt_map,
      adherence_type = "beta",
      outcome_type = "continuous",
      non_linear_feature = TRUE,
      nonlin_coefs = c("Age:SideEffect" = 0.01)
    )
  )
  expect_equal(max(targets::tar_read_raw("dat_tte")$long$VisitNumber), 5L)
})
