# Validate Required Columns Exist in a Data Frame

Validate Required Columns Exist in a Data Frame

## Usage

``` r
validate_columns(df, cols, fn_name = sys.call(sys.parent())[[1]])
```

## Arguments

- df:

  Data frame to check.

- cols:

  Character vector of required column names.

- fn_name:

  Name of the calling function (for the error message).

## Value

Invisible NULL. Called for its side effect of raising an error.
