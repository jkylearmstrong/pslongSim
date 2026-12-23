# Generate Demographics

Creates a baseline patient data frame with IDs, ages, genders, and
randomised treatment assignments.

## Usage

``` r
generate_patient_data_demographic(
  num_patients = 1000,
  seed = 123,
  n_cohorts = 3,
  age_range = c(18, 90),
  gender_levels = c("Male", "Female"),
  treatment_prefix = "Treatment_"
)
```

## Arguments

- num_patients:

  Total number of patients.

- seed:

  Random seed (note: sets the global RNG state).

- n_cohorts:

  Number of treatment cohorts.

- age_range:

  Integer vector of length 2 giving the age range.

- gender_levels:

  Character vector of gender levels.

- treatment_prefix:

  Character prefix for treatment level names.

## Value

A data.frame with columns `PatientID`, `Age`, `Gender`, and `Treatment`.

## Examples

``` r
demo <- generate_patient_data_demographic(num_patients = 100, seed = 1)
head(demo)
#>   PatientID Age Gender   Treatment
#> 1     P0001  85   Male Treatment_2
#> 2     P0002  56 Female Treatment_1
#> 3     P0003  18   Male Treatment_1
#> 4     P0004  51   Male Treatment_3
#> 5     P0005  60 Female Treatment_1
#> 6     P0006  31   Male Treatment_2
```
