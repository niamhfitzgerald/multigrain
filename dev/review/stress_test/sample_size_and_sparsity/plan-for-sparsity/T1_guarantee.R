# fmt: skip file
# Run: Rscript T1_guarantee.R   (needs a plan-for-sparsity build of multigrain)
# T1: graph_simplify() over random problems: the cap, validity, fixed entries and the sparsity record (plan-for-sparsity, aeadea9)
suppressMessages(library(multigrain)); suppressMessages(library(data.table))
options(multigrain_verbosity = "silent", multigrain.verbosity = "silent")
gains <- list(
  sum   = function(m) trial_success(!!rlang::parse_expr(paste0("r", 1:m, collapse = " + ")), verbose = "silent"),
  wsum  = function(m) trial_success(!!rlang::parse_expr(paste0(seq(m, 1), " * r", 1:m, collapse = " + ")), verbose = "silent"),
  any   = function(m) trial_success(!!rlang::parse_expr(paste0("r", 1:m, collapse = " || ")), verbose = "silent"),
  prim  = function(m) trial_success(!!rlang::parse_expr(paste0("(r1 || r2) + ", paste0("0.5 * r", 3:m, collapse = " + "))), verbose = "silent")
)
rows <- list(); set.seed(20261127)
for (k in 1:12) {
  m <- sample(3:5, 1); gname <- names(gains)[(k - 1) %% 4 + 1]
  fixed <- k %% 3 == 0
  if (fixed) m <- max(m, 4L)  # a fixed entry needs at least two free entries left in its row
  pw <- round(runif(m, 0.5, 0.95), 2); rho <- sample(c(0, 0.3, 0.6), 1)
  R <- matrix(rho, m, m); diag(R) <- 1
  P <- simulate_pvalues(pw, corr_matrix = R, nsim = 5000)
  gc <- graph_constraint_free(m)
  if (fixed) { tc <- gc$trans_constraint; tc[1, 2] <- 0.25; gc <- graph_constraint(hyp_constraint = rep(NA_real_, m), trans_constraint = tc) }
  ts <- gains[[gname]](m)
  opt <- graph_optimise(P, gc, ts, num_threads = 1L)
  for (tol in c(0, 1e-3, 1e-2, 5e-2)) {
    t0 <- proc.time()[["elapsed"]]
    s <- tryCatch(graph_simplify(opt, P, gain_tolerance = tol), error = function(e) e)
    el <- proc.time()[["elapsed"]] - t0
    if (inherits(s, "error")) { rows[[length(rows) + 1]] <- data.table(k, m, gain = gname, fixed, tol, error = conditionMessage(s)); next }
    G <- unname(s$trans_matrix); w <- unname(s$hyp_weight); sp <- s$sparsity
    u <- calc_power_pvals(P, w, G, custom_power = list(ts = ts))$ts
    free <- is.na(gc$trans_constraint)
    rows[[length(rows) + 1]] <- data.table(k, m, gain = gname, fixed, tol,
      u_ref = round(sp$gain_reference, 5), u = round(u, 5), cap_met = u >= (1 - tol) * sp$gain_reference - 1e-12,
      valid = is_graph_valid(w, G), fixed_kept = if (fixed) isTRUE(all.equal(G[1, 2], 0.25)) else NA,
      gain_field_ok = isTRUE(all.equal(sp$gain, u)) && isTRUE(all.equal(s$power$trial_success, u)),
      n_edges_ref = sp$n_edges_reference, n_edges = sp$n_edges, n_edges_ok = sp$n_edges == sum(G != 0),
      tiny = sum(G > 0 & G < 1e-3), eps = sum(G == 0.001), source = sp$source, secs = round(el, 1),
      opt_secs = NA_real_, error = NA_character_)
  }
}
dt <- rbindlist(rows, fill = TRUE); print(dt[, !"opt_secs"])
fwrite(dt, "T1_guarantee.csv")
cat("\nruns:", nrow(dt), "| errors:", dt[!is.na(error), .N], "| cap missed:", dt[cap_met == FALSE, .N],
    "| invalid:", dt[valid == FALSE, .N], "| fixed entry lost:", dt[fixed_kept == FALSE, .N],
    "| record wrong:", dt[gain_field_ok == FALSE | n_edges_ok == FALSE, .N], "| entries in (0, 1e-3):", dt[, sum(tiny, na.rm = TRUE)], "\n")
cat("EXPECTED: every run meets the cap, returns a valid graph that keeps fixed entries, and records its gain and edges correctly\n")
