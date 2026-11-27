# SS12: nsim = 1 is accepted, and a sample size is returned from a single simulated trial
# Run: Rscript SS12.R   (needs a sample-size-pub build of multigrain)
# fmt: skip file
suppressMessages(library(multigrain))
w <- character(0)
r <- withCallingHandlers(graph_optimise_n(graph_constraint_free(2), effect_size = c(0.12, 0.10), local_power_target = c(0.8, 0.8),
  n_range = c(2L, 5000L), nsim = 1L, seed = 1, verbose = FALSE), warning = function(cnd) { w <<- c(w, conditionMessage(cnd)); invokeRestart("muffleWarning") })
cat("nsim = 1: N =", r$N, "| local power at N:", r$power$local_power, "| warnings about nsim:", sum(grepl("nsim", w)), "\n")
cat("EXPECTED: an error or a warning that one simulated trial cannot estimate power (the default is 50,000)\n")
