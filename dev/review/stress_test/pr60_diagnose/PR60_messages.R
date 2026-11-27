# PR #60: the hint to re-run with diagnose = TRUE, with and without diagnose mode
# Run: Rscript PR60_messages.R   (any build of multigrain)
# fmt: skip file
suppressMessages(library(multigrain))
options(multigrain.verbosity = "silent")
msg <- function(expr) tryCatch({ force(expr); "ran" }, error = function(e) gsub("\\s+", " ", conditionMessage(e)))
fixed_tc <- matrix(c(0, 1, 1, 0), 2)
cat("multigrain", as.character(packageVersion("multigrain")), "\n")
cat("fixed graph, diagnose = FALSE:", msg(graph_constraint(c(0.5, 0.5), fixed_tc)), "\n")
cat("fixed graph, diagnose = TRUE: ", msg(suppressMessages(graph_constraint(c(0.5, 0.5), fixed_tc, diagnose = TRUE))), "\n")
cat("row sum 1.5, diagnose = TRUE: ", msg(suppressMessages(graph_constraint(c(NA, NA), matrix(c(0, 1.5, NA, 0), 2), diagnose = TRUE))), "\n")
cat("EXPECTED: the hint to re-run with diagnose = TRUE only in the diagnose = FALSE line (PR #60)\n")
