# fmt: skip file
# Run: Rscript T0_time.R   (needs a plan-for-sparsity build of multigrain)
# T0: time of graph_simplify() against one graph_optimise() run (rough: 2 shared cores)
suppressMessages(library(multigrain)); options(multigrain_verbosity = "silent", multigrain.verbosity = "silent")
set.seed(1); P <- simulate_pvalues(c(0.9, 0.85, 0.8, 0.75), nsim = 5000)
ts <- trial_success(r1 + r2 + r3 + r4, verbose = "silent")
t1 <- system.time(opt <- graph_optimise(P, graph_constraint_free(4), ts))[["elapsed"]]
t2 <- system.time(s <- graph_simplify(opt, P, gain_tolerance = 5e-3))[["elapsed"]]
cat("optimise", t1, "s; simplify", t2, "s; ratio of the whole run to one optimisation", round((t1 + t2) / t1, 2), "\n")
str(s$sparsity[c("gain_reference","gain","n_edges_reference","n_edges","source")])
