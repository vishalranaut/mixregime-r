library(mixregime)
set.seed(109)

# Relabeling states must preserve likelihood and permute the posterior.
A <- matrix(c(.7, .2, .1, .05, .9, .05, .1, .3, .6), 3, byrow = TRUE)
x <- rnorm(50)
mu <- c(-2, 0, 2)
s <- c(.3, .8, .4)
z <- c(3, 1, 2)
a <- infer_states(x, A, mu, s)
b <- infer_states(x, A[z, z], mu[z], s[z])
stopifnot(abs(a$loglik - b$loglik) < 1e-9,
          max(abs(a$probability[, z] - b$probability)) < 1e-8,
          max(abs(a$counts[z, z] - b$counts)) < 1e-8,
          all(z[b$path] == a$path))
