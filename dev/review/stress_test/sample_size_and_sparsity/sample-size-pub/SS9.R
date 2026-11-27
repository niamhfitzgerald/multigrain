# SS9: an NA effect size or alpha = 0 is reported as "no feasible graph, increase n_range"; alpha = 1 is accepted
# Run: Rscript SS9.R   (needs a sample-size-pub build of multigrain)
# fmt: skip file
suppressMessages(library(multigrain))
run <- function(effect_size, alpha) tryCatch(paste("N =", suppressWarnings(graph_optimise_n(graph_constraint_free(2),
  effect_size = effect_size, local_power_target = c(0.8, 0.8), alpha = alpha, n_range = c(2L, 5000L), nsim = 4096L,
  seed = 1, verbose = FALSE))$N), error = function(e) gsub("\\s+", " ", conditionMessage(e)))
cat("effect_size c(0.12, NA):", run(c(0.12, NA), 0.025), "\n")
cat("alpha = 0:              ", run(c(0.12, 0.10), 0), "\n")
cat("alpha = 1:              ", run(c(0.12, 0.10), 1), "\n")
cat("EXPECTED: errors that name the missing effect size and the level, which must lie strictly between 0 and 1\n")
