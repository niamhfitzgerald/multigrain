# fmt: skip file
# Run: Rscript S3_results.R   (needs a sample-size-pub build of multigrain)
# S3: what graph_optimise_n() returns (sample-size-pub, 55343c0)
suppressMessages(library(multigrain))
w <- character(0)
res <- withCallingHandlers(
  graph_optimise_n(graph_constraint_free(3), effect_size = calc_ncp(c(0.80, 0.75, 0.70), alpha = 0.025) / sqrt(500),
                   trial_success = trial_success(r1 || r2 || r3, verbose = FALSE), target = 0.9,
                   n_range = c(50L, 1000L), nsim = 20000L, seed = 42, verbose = FALSE),
  warning = function(cnd) { w <<- c(w, conditionMessage(cnd)); invokeRestart("muffleWarning") })
cat("the help example, verbose = FALSE: N =", res$N, "| warnings:", length(w), "\n")
if (length(w)) print(table(substr(gsub("\\s+", " ", w), 1, 110)))
cat("N == n_final:", identical(res$N, res$n_final), "| n_init:", res$n_init, "| fitness:", signif(res$fitness, 4), "\n")
cat("power$trial_success at n_final:", signif(res$power$trial_success, 5), "| target:", res$target, "\n")
cat("graph valid flag:", res$solution$graph_valid, "\n")
cat("print():\n"); print(res)
cat("summary():\n"); s <- tryCatch(summary(res), error = function(e) paste("error:", conditionMessage(e))); print(s)
p <- tryCatch({ plot(res); "ran" }, error = function(e) paste("error:", conditionMessage(e)))
cat("plot():", p, "\n")
# the exact P(at least one) of the returned graph: with independent statistics it is 1 - prod(P(T_j <= c_j)), a closed form
d <- calc_ncp(c(0.80, 0.75, 0.70), alpha = 0.025) / sqrt(500); w <- unname(res$hyp_weight)
cat("exact P(at least one) of the returned graph at n = N:", format(1 - prod(pnorm(qnorm(1 - w * 0.025) - d * sqrt(res$N))), digits = 7), "\n")
