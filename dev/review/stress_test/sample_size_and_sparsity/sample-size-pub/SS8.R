# SS8: sigma that is not a correlation matrix is accepted, and the sample size moves with it
# Run: Rscript SS8.R   (needs a sample-size-pub build of multigrain)
# fmt: skip file
suppressMessages(library(multigrain))
n_for <- function(sigma) suppressWarnings(graph_optimise_n(graph_constraint_free(2), effect_size = c(0.12, 0.10),
  local_power_target = c(0.8, 0.8), sigma = sigma, n_range = c(2L, 5000L), nsim = 4096L, seed = 1, verbose = FALSE))$N
cat("sigma = identity:           N =", n_for(diag(2)), "\n")
cat("sigma = diag(4, 2):         N =", n_for(diag(4, 2)), "\n")
cat("sigma = diag(0.25, 2):      N =", n_for(diag(0.25, 2)), "\n")
cat("EXPECTED: an error that sigma must have a unit diagonal (it is documented as a correlation matrix), or the same N in all three\n")
