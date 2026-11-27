# SS10: target cannot exceed 1, although a trial success measure can (here the expected number of rejections)
# Run: Rscript SS10.R   (needs a sample-size-pub build of multigrain)
# fmt: skip file
suppressMessages(library(multigrain))
ts <- trial_success(r1 + r2, verbose = FALSE)
msg <- tryCatch(paste("N =", suppressWarnings(graph_optimise_n(graph_constraint_free(2), effect_size = c(0.12, 0.10),
  trial_success = ts, target = 1.5, n_range = c(2L, 5000L), nsim = 4096L, seed = 1, verbose = FALSE))$N),
  error = function(e) gsub("\\s+", " ", conditionMessage(e)))
cat("r1 + r2 (0 to 2 rejections), target = 1.5:", msg, "\n")
cat("EXPECTED: the smallest n with an expected 1.5 rejections, as graph_optimise() accepts the same measure\n")
