# SS14: with two hypotheses, each run gives dozens of warnings from optim(), even with verbose = FALSE
# Run: Rscript SS14.R   (needs a sample-size-pub build of multigrain)
# fmt: skip file
suppressMessages(library(multigrain))
w <- character(0)
r <- withCallingHandlers(graph_optimise_n(graph_constraint_free(2), effect_size = c(0.12, 0.10), local_power_target = c(0.8, 0.8),
  n_range = c(2L, 5000L), nsim = 4096L, seed = 1, verbose = FALSE), warning = function(cnd) { w <<- c(w, conditionMessage(cnd)); invokeRestart("muffleWarning") })
cat("warnings:", length(w), "\n"); print(table(gsub("\\s+", " ", w)))
cat("EXPECTED: no warnings; a one-parameter search uses optimize() or method = \"Brent\"\n")
