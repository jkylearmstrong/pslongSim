# Clamp Numeric Values

Constrains a numeric vector to lie within `[lower, upper]`.

## Usage

``` r
clamp(x, lower, upper)
```

## Arguments

- x:

  Numeric vector.

- lower:

  Lower bound (must be \<= upper).

- upper:

  Upper bound (must be \>= lower).

## Value

Numeric vector with values clamped to `[lower, upper]`.

## Examples

``` r
clamp(c(-1, 5, 3), 0, 4)
#> [1] 0 4 3
clamp(0.5, 0, 1)
#> [1] 0.5
```
