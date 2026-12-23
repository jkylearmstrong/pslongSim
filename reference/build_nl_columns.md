# Build non-linear interaction columns

Parses `nonlin_coefs` names in `"VarA:VarB"` form, 3-way interactions
(`"A:B:C"`), step functions (`"step(Age, 65):SideEffect"`), quadratics
(`"I(Age^2)"`), or logic regions (`"xor(SideEffect, Compliant)"`), and
creates product columns named `NL_*`.

## Usage

``` r
build_nl_columns(df, nonlin_coefs)
```

## Arguments

- df:

  Data frame containing the predictor variables.

- nonlin_coefs:

  Named numeric vector of interaction coefficients.

## Value

`df` with additional `NL_*` columns (invisibly).
