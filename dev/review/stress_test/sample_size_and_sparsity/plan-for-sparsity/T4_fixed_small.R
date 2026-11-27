# fmt: skip file
# Run: Rscript T4_fixed_small.R   (needs a plan-for-sparsity build of multigrain)
# T4: a fixed transition below 0.001, and the help example (plan-for-sparsity, aeadea9)
suppressMessages(library(multigrain)); options(multigrain_verbosity = "silent", multigrain.verbosity = "silent")
set.seed(4); P <- simulate_pvalues(c(0.9, 0.8, 0.7, 0.6), nsim = 4000)
ts <- trial_success(r1 + r2 + r3 + r4, verbose = "silent")
tc <- matrix(NA_real_, 4, 4); diag(tc) <- 0; tc[1, 2] <- 1e-4
gc <- graph_constraint(hyp_constraint = rep(NA_real_, 4), trans_constraint = tc)
opt <- graph_optimise(P, gc, ts)
s <- graph_simplify(opt, P, gain_tolerance = 1e-2)
cat("fixed H1 -> H2 entry: constraint 1e-4 | graph_optimise", unname(opt$trans_matrix[1, 2]), "| graph_simplify", unname(s$trans_matrix[1, 2]), "\n")
cat("EXPECTED: 1e-4 kept by both (entry B2 covers graph_optimise)\n\n")
# the help example
pvals <- simulate_pvalues(power_nominal = c(0.9, 0.85, 0.8, 0.75), corr_matrix = diag(4), nsim = 5000)
ts4 <- trial_success(r1 + r2 + r3 + r4, verbose = "silent")
optimal <- graph_optimise(pvals = pvals, graph_constraint = graph_constraint_free(4), trial_success = ts4)
simpler <- graph_simplify(optimal, pvals, gain_tolerance = 5e-3)
cat("help example: edges", simpler$sparsity$n_edges_reference, "->", simpler$sparsity$n_edges, "| loss fraction", signif(simpler$sparsity$gain_loss_fraction, 3), "\n")
