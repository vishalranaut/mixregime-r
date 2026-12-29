library(mixregime)
set.seed(721)
x <- c(-.5, .4, 2, 1.5)
A <- matrix(c(.8, .2, .1, .9), 2, byrow = TRUE)
mu <- c(-1, 1)
s <- c(1, .6)
f <- infer_states(x, A, mu, s)
paths <- as.matrix(expand.grid(rep(list(1:2), 4)))
joint <- apply(paths, 1, function(z) .5 * prod(A[cbind(z[1:3], z[2:4])]) * prod(dnorm(x, mu[z], s[z])))
stopifnot(abs(f$loglik - log(sum(joint))) < 1e-10,
          all(paths[which.max(joint),] == f$path), abs(sum(f$counts) - 3) < 1e-9,
          max(abs(colSums((paths == 1) * joint) / sum(joint) - f$probability[, 1])) < 1e-10)
a <- train_states(c(rnorm(60, -3), rnorm(60, 3)))
stopifnot(all(diff(a$trace) >= 0), max(abs(a$mu - c(-3, 3))) < .6,
          all(infer_states(c(100, 200), diag(2), mu, s, c(1, 0))$path == 1),
          infer_states(0, matrix(1), 0, 1)$path == 1,
          inherits(try(infer_states(x, A, mu, c(-1, 1)), silent = TRUE), "try-error"))

flip <- matrix(c(0, 1, 1, 0), 2)
forced <- infer_states(rep(0, 4), flip, c(-1, 1), c(1, 1), c(1, 0))
stopifnot(all(forced$path == c(1, 2, 1, 2)),
          max(abs(forced$counts - matrix(c(0, 1, 2, 0), 2))) < 1e-10,
          all(forced$probability[, 1] == c(1, 0, 1, 0)))
