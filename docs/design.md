# Gaussian Hidden States with Log Domain Inference

A log-domain forward and backward recursion produces smoothed state probabilities and expected transition counts. A separate max-product pass decodes the best complete path.

## Parameter estimation

Initialize from evenly spaced sample quantiles and a persistent transition matrix. Each Baum-Welch iteration replaces the initial probabilities, normalizes transition counts and updates emission means and variances. A minimum standard deviation prevents an emission from collapsing onto a single sample. Unoccupied states retain their old parameters. Candidate likelihoods must not decrease.

Convergence means a small relative change in marginal log likelihood. It does not imply global optimality or a unique labeling. Always interpret states through their fitted emissions. Time is linear in the number of samples and quadratic in the state count. Storage includes forward, backward and Viterbi tables plus a single accumulated transition matrix.
