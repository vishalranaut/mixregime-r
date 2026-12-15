\name{infer_states}
\alias{infer_states}
\alias{train_states}
\title{Gaussian Hidden States with Log Domain Inference}
\description{Infer latent regimes, decode a most likely path and estimate Gaussian emissions from a time series.}
\usage{
infer_states(x, transition, mu, sigma, initial = NULL)
train_states(x, k = 2, steps = 50, floor_sd = 0.001, tol = 1e-7)
}
\arguments{
  \item{x}{Nonempty finite numeric observation vector.}
  \item{transition}{Square matrix of row transition probabilities.}
  \item{mu}{Numeric vector of state means.}
  \item{sigma}{Positive standard deviation for each state.}
  \item{initial}{Probability vector for the first observation. By default all states start equally likely.}
  \item{k}{Integer number of hidden states.}
  \item{steps}{Positive integer iteration limit.}
  \item{floor_sd}{Positive standard deviation floor.}
  \item{tol}{Nonnegative relative convergence tolerance.}
}
\value{Inference returns the marginal log likelihood, posterior state probabilities, expected transition counts and Viterbi path with its joint log probability. Training adds model parameters, likelihood history and convergence status.}
\details{A log-domain forward and backward recursion produces smoothed state probabilities and expected transition counts. A separate max-product pass decodes the best complete path.}
\examples{
set.seed(7321)
x <- c(rnorm(40,-2), rnorm(40,2), rnorm(40,-2))
fit <- train_states(x)
fit$mu
rle(fit$path)
}
