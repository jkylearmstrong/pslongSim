# Parse and Evaluate Non-linear Interaction Term

Evaluates non-linear expressions in the context of a data frame `df`.
Supports multi-way interactions (`"A:B:C"`), step functions
(`"step(Age, 65)"`), quadratics (`"I(Age^2)"`), and binary logic
(`"xor(SideEffect, Compliant)"`).

## Usage

``` r
parse_eval_nl_term(term_str, df)
```

## Arguments

- term_str:

  String expression for non-linear term.

- df:

  Data frame containing the predictor columns.

## Value

Numeric vector evaluated on `df`, or `NULL` on error.
