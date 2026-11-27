# SS13: a misspelt search setting in control is ignored without a word
# Run: Rscript SS13.R   (needs a sample-size-pub build of multigrain)
# fmt: skip file
suppressMessages(library(multigrain))
ctrl <- control_global(multigrain_control(), generations_per_blok = 1L, max_block = 1L)
w <- character(0)
r <- withCallingHandlers(graph_optimise_n(graph_constraint_free(2), effect_size = c(0.12, 0.10), local_power_target = c(0.8, 0.8),
  n_range = c(2L, 5000L), nsim = 4096L, seed = 1, verbose = FALSE, control = ctrl),
  warning = function(cnd) { w <<- c(w, conditionMessage(cnd)); invokeRestart("muffleWarning") })
cat("generations run:", r$phase2$total_gens, "| messages about the unknown settings:", sum(grepl("blok|max_block", w)), "\n")
cat("EXPECTED: an error or warning naming generations_per_blok and max_block as unknown settings\n")
