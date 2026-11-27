# fmt: skip file
# Run from this folder: Rscript S0_exact_check.R   (needs a sample-size-pub build of multigrain)
# S0: the exact two-hypothesis power of exact2.R against multigrain's own kernel on 400,000 simulated trials
source("exact2.R")
suppressMessages(library(multigrain))
set.seed(2); n <- 791; d <- c(0.12, 0.10); w1 <- 0.002105458
cat("exact (exact2.R):    ", format(round(exact_power(w1, 1, 1, d, n), 5)), "\n")
P <- simulate_pvalues(power_nominal = pnorm(d * sqrt(n) - qnorm(0.975)), corr_matrix = diag(2), nsim = 400000, alpha = 0.025)
mc <- calc_power_pvals(P, hyp_weight = c(w1, 1 - w1), trans_matrix = matrix(c(0, 1, 1, 0), 2), alpha = 0.025)
cat("multigrain, 400,000: ", format(round(c(mc$local_power, mc$disj_power, mc$conj_power), 5)), "\n")
cat("standard error of a power near 0.8 on 400,000 trials:", round(sqrt(0.8 * 0.2 / 4e5), 5), "\n")
cat("EXPECTED: the two agree within a few standard errors (columns: R1, R2, at least one, both)\n")
