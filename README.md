# mixregime-r

Infer latent regimes, decode a most likely path and estimate Gaussian emissions from a time series.

A log-domain forward and backward recursion produces smoothed state probabilities and expected transition counts. A separate max-product pass decodes the best complete path.

![Recovering a hidden regime](docs/example.png)

## Can a persistent state be inferred through noise?

With 1,200 simulated observations the decoded path matched 97.0% of the generating labels. A pointwise zero threshold matched 85.1%. This particular simulation used long runs with stable means.

This result comes from the seeded synthetic benchmark on R 4.5.0. The chart uses a separate reproducible demonstration.

## Try it locally

Use R 4.2 or later with PNG graphics support. All computations use packages bundled with R. From the repository root, run the following commands.

```sh
R CMD INSTALL .
Rscript --vanilla examples/demo.R
Rscript --vanilla examples/figure.R
```

```r
library(mixregime)
set.seed(7321)
x <- c(rnorm(40,-2), rnorm(40,2), rnorm(40,-2))
fit <- train_states(x)
fit$mu
rle(fit$path)
```

Inference returns the marginal log likelihood, posterior state probabilities, expected transition counts and Viterbi path with its joint log probability. Training adds model parameters, likelihood history and convergence status.

## API

- `infer_states(x, transition, mu, sigma, initial = NULL)`
- `train_states(x, k = 2, steps = 50, floor_sd = 0.001, tol = 1e-7)`

See [implementation notes](docs/design.md) for assumptions, costs and limitations. The [reference manual source](man/infer_states.Rd) documents each argument.

## Verification evidence

All 16 paths of a two-state, four-observation example are enumerated. Relabeling a three-state chain must permute the posterior and transition counts without changing the likelihood. See [property tests](tests/properties.R).

## Reproduce the checks

```sh
bash verify.sh
```

The script builds the source archive, checks it in a temporary directory, runs the example, and executes the [benchmark](benchmarks/measure.R). Numerical checks live in [tests/invariants.R](tests/invariants.R). Timings depend on the R build, hardware and system load.

Licensed under [Apache 2.0](LICENSE).
