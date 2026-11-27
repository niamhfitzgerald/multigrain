# SS11: n_range is cut to whole numbers in silence, and a bound beyond the integer range gives R's own error
# Run: Rscript SS11.R   (needs a sample-size-pub build of multigrain)
# fmt: skip file
suppressMessages(library(multigrain))
run <- function(n_range) tryCatch({ r <- suppressWarnings(graph_optimise_n(graph_constraint_free(2), effect_size = c(0.12, 0.10),
  local_power_target = c(0.2, 0.2), n_range = n_range, nsim = 4096L, seed = 1, verbose = FALSE))
  paste("N =", r$N, "| recorded n_range:", paste(r$opt_settings$n_range, collapse = ", ")) },
  error = function(e) gsub("\\s+", " ", conditionMessage(e)))
cat("n_range = c(100.9, 5000.9):", run(c(100.9, 5000.9)), "\n")
cat("n_range = c(2, 1e10):      ", run(c(2, 1e10)), "\n")
cat("EXPECTED: an error that n_range must be whole numbers within the integer range, naming the argument\n")
