library(mixregime)
set.seed(7321)
x <- c(rnorm(40, -2), rnorm(40, 2), rnorm(40, -2))
fit <- train_states(x)
fit$mu
rle(fit$path)
