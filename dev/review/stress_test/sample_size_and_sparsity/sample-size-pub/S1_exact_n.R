# fmt: skip file
# Run from this folder: Rscript S1_exact_n.R   (needs a sample-size-pub build of multigrain; about 30 minutes)
# S1: graph_optimise_n() against the exact smallest n for two hypotheses (exact bivariate normal power).
source("exact2.R")
options(width = 200)
suppressMessages(library(multigrain))
suppressMessages(library(data.table))
alpha <- 0.025
best_slack <- function(n, sc) {
  f <- function(w1) {
    ep <- exact_power(w1, 1, 1, sc$delta, n, sc$rho, alpha)
    s <- c(if (!is.null(sc$floors)) (ep[c("R1", "R2")] - sc$floors)[!is.na(sc$floors)],
           if (!is.null(sc$ts)) ep[[sc$ts]] - sc$target)
    min(s)
  }
  grid <- seq(0, 1, by = 0.005); v <- vapply(grid, f, 0)
  i <- which.max(v); lo <- grid[max(1, i - 1)]; hi <- grid[min(length(grid), i + 1)]
  o <- optimize(f, c(lo, hi), maximum = TRUE, tol = 1e-7)
  max(o$objective, v[i])
}
exact_min_n <- function(sc, lo = 2, hi = 20000) {
  while (lo + 1 < hi) { mid <- (lo + hi) %/% 2; if (best_slack(mid, sc) > 0) hi <- mid else lo <- mid }
  hi
}
sc_list <- list(
  list(id = "floors 0.8/0.8, rho 0",   delta = c(0.12, 0.10), rho = 0,   floors = c(0.8, 0.8)),
  list(id = "floor 0.9 on H1 only",    delta = c(0.10, 0.15), rho = 0,   floors = c(0.9, NA)),
  list(id = "P(any) 0.9, rho 0.5",     delta = c(0.10, 0.10), rho = 0.5, ts = "any",  target = 0.9),
  list(id = "P(both) 0.7, rho 0",      delta = c(0.12, 0.10), rho = 0,   ts = "both", target = 0.7),
  list(id = "floors 0.8/0.8, rho 0.8", delta = c(0.11, 0.11), rho = 0.8, floors = c(0.8, 0.8))
)
out <- list()
for (sc in sc_list) {
  n_ex <- exact_min_n(sc)
  ts_obj <- if (is.null(sc$ts)) NULL else if (sc$ts == "any") trial_success(r1 || r2, verbose = FALSE) else trial_success(r1 && r2, verbose = FALSE)
  for (seed in 1:5) {
    res <- suppressWarnings(graph_optimise_n(graph_constraint_free(2), effect_size = sc$delta, trial_success = ts_obj,
      target = sc$target, local_power_target = sc$floors, sigma = matrix(c(1, sc$rho, sc$rho, 1), 2),
      n_range = c(2L, 20000L), seed = seed, verbose = FALSE))
    w <- unname(res$hyp_weight); G <- unname(res$trans_matrix)
    ep <- exact_power(w[1], G[1, 2], G[2, 1], sc$delta, res$N, sc$rho, alpha)
    s <- c(if (!is.null(sc$floors)) (ep[c("R1", "R2")] - sc$floors)[!is.na(sc$floors)], if (!is.null(sc$ts)) ep[[sc$ts]] - sc$target)
    out[[length(out) + 1]] <- data.table(scenario = sc$id, seed = seed, N = res$N, N_exact = n_ex, diff = res$N - n_ex,
      true_min_slack = round(min(s), 5), w1 = round(w[1], 4), g12 = round(G[1, 2], 3), g21 = round(G[2, 1], 3))
  }
}
res_dt <- rbindlist(out); print(res_dt)
fwrite(res_dt, "S1_exact_n.csv")
cat("\nruns with N below the exact minimum:", res_dt[diff < 0, .N], "of", nrow(res_dt), "\n")
cat("runs whose returned graph misses a target in truth at N:", res_dt[true_min_slack <= 0, .N], "of", nrow(res_dt), "\n")
cat("EXPECTED: N at or just above N_exact, and the returned graph meets every target in truth at N\n")
