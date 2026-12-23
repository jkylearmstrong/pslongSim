# Inverse Logit

Computes the inverse logit (logistic) transformation.

## Usage

``` r
inv_logit(x)
```

## Arguments

- x:

  Numeric vector.

## Value

Numeric vector of probabilities.

## Examples

``` r
inv_logit(0)
#> [1] 0.5
inv_logit(c(-2, 0, 2))
#> [1] 0.119 0.500 0.881
```
