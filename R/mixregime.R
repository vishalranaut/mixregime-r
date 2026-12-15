.lse <- function(v) {
  m <- max(v)
  if (m == -Inf) return(m)
  m + log(sum(exp(v - m)))
}

infer_states <- function(x, transition, mu, sigma, initial = NULL) {
  n <- length(x)
  k <- length(mu)
  if (is.null(initial)) initial <- rep(1 / k, k)
  stopifnot(is.numeric(x), is.null(dim(x)), n > 0, all(is.finite(x)), k > 0,
            length(sigma) == k, all(is.finite(c(mu, sigma))), all(sigma > 0),
            is.matrix(transition), all(dim(transition) == k), all(transition >= 0),
            max(abs(rowSums(transition) - 1)) < 1e-9, length(initial) == k,
            all(initial >= 0), abs(sum(initial) - 1) < 1e-9)
  emit <- matrix(0, n, k)
  for (j in seq_len(k)) emit[, j] <- dnorm(x, mu[j], sigma[j], log = TRUE)
  A <- log(transition)
  alpha <- beta <- best <- matrix(0, n, k)
  back <- matrix(0L, n, k)
  alpha[1,] <- best[1,] <- log(initial) + emit[1,]
  for (i in seq_len(n - 1)) {
    for (j in seq_len(k)) {
      alpha[i + 1, j] <- emit[i + 1, j] + .lse(alpha[i,] + A[, j])
      scores <- best[i,] + A[, j]
      back[i + 1, j] <- which.max(scores)
      best[i + 1, j] <- max(scores) + emit[i + 1, j]
    }
  }
  ll <- .lse(alpha[n,])
  if (!is.finite(ll)) stop("sequence probability outside numerical range")
  path <- integer(n)
  path[n] <- which.max(best[n,])
  counts <- matrix(0, k, k)
  for (i in rev(seq_len(n - 1))) {
    path[i] <- back[i + 1, path[i + 1]]
    future <- emit[i + 1,] + beta[i + 1,]
    for (j in seq_len(k)) beta[i, j] <- .lse(A[j,] + future)
    counts <- counts + exp(A + outer(alpha[i,], future, "+") - ll)
  }
  posterior <- exp(alpha + beta - ll)
  list(loglik = ll, probability = posterior / rowSums(posterior), counts = counts,
       path = path, path_loglik = max(best[n,]))
}

train_states <- function(x, k = 2, steps = 50, floor_sd = 0.001, tol = 1e-7) {
  stopifnot(length(x) > 1, all(is.finite(x)), length(k) == 1, k %in% seq_along(x),
            length(steps) == 1, steps >= 1, is.finite(steps), steps == floor(steps),
            length(floor_sd) == 1, is.finite(floor_sd), floor_sd > 0,
            length(tol) == 1, tol >= 0, is.finite(tol))
  mu <- quantile(x, (seq_len(k) - .5) / k, names = FALSE)
  sigma <- rep(max(sd(x), floor_sd), k)
  A <- .8 * diag(k) + .2 / k
  init <- rep(1 / k, k)
  fit <- infer_states(x, A, mu, sigma, init)
  trace <- fit$loglik
  converged <- FALSE
  for (i in seq_len(steps)) {
    proposed <- A
    m <- mu
    s <- sigma
    for (j in seq_len(k)) {
      tot <- sum(fit$counts[j,])
      if (tot > 0) proposed[j,] <- fit$counts[j,] / tot
      w <- fit$probability[, j]
      if (sum(w) > 0) {
        m[j] <- weighted.mean(x, w)
        s[j] <- max(floor_sd, sqrt(weighted.mean((x - m[j])^2, w)))
      }
    }
    start <- fit$probability[1,]
    candidate <- infer_states(x, proposed, m, s, start)
    gain <- candidate$loglik - fit$loglik
    if (gain < 0) break
    converged <- gain <= tol * (1 + abs(fit$loglik))
    A <- proposed
    mu <- m
    sigma <- s
    init <- start
    fit <- candidate
    trace <- c(trace, fit$loglik)
    if (converged) break
  }
  c(fit, list(mu = mu, sigma = sigma, transition = A, initial = init, trace = trace, converged = converged))
}
