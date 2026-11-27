# fmt: skip file
# Helper for S1_exact_n.R: exact power of a two-hypothesis graph. Uses mvtnorm with TVPACK (never Miwa).
# Exact power of a two-hypothesis weighted Bonferroni graph (any g12, g21 in [0, 1]),
# test statistics T_j = Z_j + delta_j * sqrt(n), corr(Z1, Z2) = rho, reject at level a when T_j > qnorm(1 - a).
suppressMessages(library(mvtnorm))
cz <- function(a) if (a <= 0) Inf else qnorm(1 - a)
F2 <- function(a, b, mu, rho) {  # P(T1 < a, T2 < b), exact (TVPACK for the finite orthant)
  if (a == -Inf || b == -Inf) return(0)
  if (a == Inf && b == Inf) return(1)
  if (a == Inf) return(pnorm(b - mu[2]))
  if (b == Inf) return(pnorm(a - mu[1]))
  as.numeric(pmvnorm(lower = c(-Inf, -Inf), upper = c(a, b) - mu, corr = matrix(c(1, rho, rho, 1), 2), algorithm = TVPACK(abseps = 1e-14)))
}
p2 <- function(lo, hi, mu, rho) {  # P(lo < T < hi), by inclusion-exclusion
  if (any(lo >= hi)) return(0)
  F2(hi[1], hi[2], mu, rho) - F2(lo[1], hi[2], mu, rho) - F2(hi[1], lo[2], mu, rho) + F2(lo[1], lo[2], mu, rho)
}
exact_power <- function(w1, g12, g21, delta, n, rho = 0, alpha = 0.025) {
  w2 <- 1 - w1; mu <- delta * sqrt(n)
  c1 <- cz(w1 * alpha); c2 <- cz(w2 * alpha)
  c1b <- cz((w1 + w2 * g21) * alpha); c2b <- cz((w2 + w1 * g12) * alpha)
  # R1 = {T1 > c1} or {T2 > c2, T1 > c1b}
  pR1 <- (1 - pnorm(c1 - mu[1])) + p2(c(c1b, c2), c(c1, Inf), mu, rho)
  pR2 <- (1 - pnorm(c2 - mu[2])) + p2(c(c1, c2b), c(Inf, c2), mu, rho)
  pnone <- p2(c(-Inf, -Inf), c(c1, c2), mu, rho)
  pboth_cond <- NA
  c(R1 = pR1, R2 = pR2, any = 1 - pnone, both = pR1 + pR2 - (1 - pnone))
}
