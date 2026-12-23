# Contributing to pslongSim

Thanks for your interest in improving pslongSim.

## Reporting a bug or suggesting a feature

Open an [issue](https://github.com/jkylearmstrong/pslongSim/issues). For
a bug, include a small reproducible example (the
[reprex](https://reprex.tidyverse.org) package helps), the seed you
used, and the output of
[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html).

Never include real patient data in an issue, test, or example. Use
simulated data instead.

## Making a change

1.  Fork the repository, clone it, and create a branch for your change.
2.  Install the development dependencies with
    `devtools::install_dev_deps()`. `MLPScore` is optional and is not on
    CRAN, so it’s fine if it can’t be installed.
3.  Make the change, and add tests for it in `tests/testthat/`.
4.  If you changed roxygen comments, run `devtools::document()`.
5.  If you changed the README, edit `README.Rmd` and run
    `devtools::build_readme()`. Don’t edit `README.md` by hand.
6.  Format the code by running `air format .` in a terminal, using the
    [air](https://posit-dev.github.io/air/) version set in
    `.github/workflows/format-check.yml`.
7.  Run `devtools::check()`.
8.  Add a bullet to the top section of `NEWS.md` if users will notice
    the change.
9.  Open a pull request against `main`. The automated checks must pass
    before it can be merged.

## Design rules

- `MLPScore` may only ever be a `Suggests` dependency. The package must
  work without it.
- pslongSim owns the data-generating process. Advanced estimation
  methods belong in `MLPScore`.
- New data-generating features are off by default, emit named columns
  (`NL_*`), and come with tests of their invariants.

[SEPARATION_NOTES.md](https://jkylearmstrong.github.io/SEPARATION_NOTES.md)
explains the reasons behind these rules.

## License

By contributing, you agree that your contributions are licensed under
the same terms as the package, `GPL-3 | MIT`.
