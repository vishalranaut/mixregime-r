library(mixregime)
set.seed(2607)
destination <- commandArgs(trailingOnly = TRUE)
file <- if (length(destination)) destination[1] else "docs/example.png"
png(file, width = 1440, height = 720, res = 144, bg = "#FAFBF9")
ink <- "#152E43"
teal <- "#087D77"
rust <- "#C84B27"
gold <- "#E2B040"
muted <- "#536878"
fog <- "#DDE7E8"
par(family = "sans", fg = ink, col = ink, col.lab = muted, col.axis = muted,
    mar = c(4.1, 4.8, 4.8, 1.6), las = 1, mgp = c(2.7, .65, 0), tcl = 0)
heading <- function(title, subtitle) {
  mtext(title, side = 3, line = 2.58, adj = 0, cex = 1.32, font = 2, col = ink)
  mtext(subtitle, side = 3, line = 1.06, adj = 0, cex = .91, col = muted)
}
canvas <- function(x, y, xlab, ylab, ticks = TRUE) {
  plot(x, y, type = "n", axes = FALSE, xlab = "", ylab = "")
  abline(h = axTicks(2), col = fog)
  if (ticks) axis(1)
  axis(2)
  mtext(xlab, 1, line = 2.4, cex = .94, col = muted)
  mtext(ylab, 2, line = 3.3, cex = .94, col = muted, las = 0)
}

truth <- rep(c(1, 2, 1, 2), c(30, 55, 37, 38))
x <- rnorm(length(truth), c(-.9, .9)[truth])
f <- train_states(x)
prob <- f$probability[, which.max(f$mu)]
canvas(c(1, length(x)), c(0, 1), "Observation", "High-state probability")
heading("Recovering a hidden regime", "The orange dashed path is the generating state. Teal shows its fitted posterior probability.")
lines(as.numeric(truth == 2), type = "s", lty = 2, col = rust, lwd = 2)
lines(prob, col = teal, lwd = 2.3)
invisible(dev.off())
