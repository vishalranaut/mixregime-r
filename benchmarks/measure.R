library(mixregime)
set.seed(4201)
for (n in c(300, 1200)) {
  truth <- rep(rep(1:2, each = 30), length.out = n)
  x <- rnorm(n, c(-1, 1)[truth])
  tm <- system.time(f <- train_states(x, steps = 15))
  print(c(n = n, seconds = unname(tm[3]), path_accuracy = mean(rank(f$mu)[f$path] == truth),
          threshold_accuracy = mean((x > 0) + 1 == truth), gain = diff(range(f$trace))))
}
