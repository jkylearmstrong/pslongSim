# Add non-linear terms to a linear predictor vector

For each entry in `nonlin_coefs`, looks up the corresponding `NL_*`
column in `df` (or evaluates the term directly) and adds the weighted
interaction to `lp`.

## Usage

``` r
add_nl_to_lp(lp, df, nonlin_coefs)
```

## Arguments

- lp:

  Numeric vector (linear predictor, modified in place).

- df:

  Data frame containing the `NL_*` columns or predictor features.

- nonlin_coefs:

  Named numeric vector of interaction coefficients.

## Value

Updated linear predictor `lp`.
