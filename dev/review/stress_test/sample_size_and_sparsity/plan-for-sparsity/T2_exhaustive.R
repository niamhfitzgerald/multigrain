# fmt: skip file
# Run: Rscript T2_exhaustive.R   (needs a plan-for-sparsity build of multigrain)
# T2: graph_simplify() against a search over every support, m = 3 (plan-for-sparsity, aeadea9).
# For each of the 27 supports (each row keeps both edges, or one), graph_optimise() finds the best graph on that support.
# The fewest edges that still clears (1 - tol) * the reference gain is compared with what graph_simplify() returns.
suppressMessages(library(multigrain)); suppressMessages(library(data.table))
options(multigrain_verbosity = "silent", multigrain.verbosity = "silent")
row_opts <- list(c(NA, NA), c(1, 0), c(0, 1))  # the two off-diagonal entries of a row
supports <- expand.grid(r1 = 1:3, r2 = 1:3, r3 = 1:3)
make_gc <- function(s) {
  tc <- matrix(0, 3, 3)
  for (i in 1:3) tc[i, setdiff(1:3, i)] <- row_opts[[s[[i]]]]
  graph_constraint(hyp_constraint = c(NA_real_, NA, NA), trans_constraint = tc)
}
problems <- list(
  list(pw = c(0.9, 0.8, 0.7),  rho = 0,   ts = quote(r1 + r2 + r3)),
  list(pw = c(0.85, 0.85, 0.6), rho = 0.5, ts = quote(2 * r1 + r2 + r3)),
  list(pw = c(0.9, 0.6, 0.6),  rho = 0.3, ts = quote((r1 || r2) + 0.5 * r3)),
  list(pw = c(0.95, 0.7, 0.5), rho = 0,   ts = quote(r1 + r2 + r3))
)
rows <- list()
for (k in seq_along(problems)) {
  pr <- problems[[k]]; set.seed(100 + k)
  R <- matrix(pr$rho, 3, 3); diag(R) <- 1
  P <- simulate_pvalues(pr$pw, corr_matrix = R, nsim = 4000)
  ts <- trial_success(!!pr$ts, verbose = "silent")
  opt <- graph_optimise(P, graph_constraint_free(3), ts)
  best <- vapply(seq_len(nrow(supports)), function(j) {
    o <- graph_optimise(P, make_gc(supports[j, ]), ts)
    calc_power_pvals(P, unname(o$hyp_weight), unname(o$trans_matrix), custom_power = list(ts = ts))$ts
  }, 0)
  n_edges_support <- vapply(seq_len(nrow(supports)), function(j) sum(vapply(1:3, function(i) if (supports[j, i] == 1) 2L else 1L, 0L)), 0L)
  for (tol in c(1e-3, 1e-2, 5e-2)) {
    s <- graph_simplify(opt, P, gain_tolerance = tol)
    floor_u <- (1 - tol) * s$sparsity$gain_reference
    feas <- best >= floor_u
    rows[[length(rows) + 1]] <- data.table(problem = k, tol, u_ref = round(s$sparsity$gain_reference, 4),
      simplify_edges = s$sparsity$n_edges, simplify_gain = round(s$sparsity$gain, 4),
      search_edges = if (any(feas)) min(n_edges_support[feas]) else NA_integer_,
      search_gain_at_those_edges = if (any(feas)) round(max(best[feas & n_edges_support == min(n_edges_support[feas])]), 4) else NA_real_)
  }
}
dt <- rbindlist(rows); dt[, simplify_worse := simplify_edges > search_edges]; print(dt)
fwrite(dt, "T2_exhaustive.csv")
cat("\ncases where graph_simplify() kept more edges than the search over supports needed:", dt[simplify_worse == TRUE, .N], "of", nrow(dt), "\n")
cat("EXPECTED: graph_simplify() reaches the fewest edges that the search over supports finds (the search is itself heuristic within each support)\n")
