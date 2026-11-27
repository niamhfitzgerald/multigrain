# SS15: effect_size is called a standardised effect size for a per-arm n, but enters as delta * sqrt(n)
# Run from the repository root: Rscript SS15.R   (needs a sample-size-pub build of multigrain)
# fmt: skip file
suppressMessages(library(multigrain))
src <- readLines("R/optimisation_n.R"); i <- tail(grep("@param effect_size", src), 1)
cat("help:", gsub("\\s+", " ", paste(sub("^#'\\s*", "", src[i:(i + 3)]), collapse = " ")), "\n")
d <- 0.2  # a standardised mean difference, 90% power wanted for one test at one-sided 0.025
n_textbook <- ceiling(2 * (qnorm(0.975) + qnorm(0.9))^2 / d^2)
n_mg <- suppressWarnings(graph_optimise_n(graph_constraint_free(2),
  effect_size = c(d, d), local_power_target = c(0.9, NA), n_range = c(2L, 5000L), nsim = 20000L, seed = 1, verbose = FALSE))$N
cat("per-arm n for d = 0.2 by the usual two-sample formula:", n_textbook, "| graph_optimise_n() with effect_size = 0.2:", n_mg, "\n")
cat("EXPECTED: the help says how to turn a standardised difference into effect_size (d / sqrt(2) for a two-arm z-test with n per arm), so that the two agree\n")
