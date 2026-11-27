# C8's suggested fix under PR #60: pass diagnose on, or the hint comes back in diagnose mode
# Run: Rscript C8_fix_diagnose.R   (needs a build that has PR #60)
# The fix is put in place in the session with assignInNamespace(); it is not built into the package.
# fmt: skip file
suppressMessages(library(multigrain))
ns <- asNamespace("multigrain")
patched <- function(pass_diagnose) {
    src <- deparse(get("graph_constraint", ns), width.cutoff = 500L)
    at <- grep("num_hyp <- length(hyp_constraint)", src, fixed = TRUE)[2]
    fix <- c(
        "if (any(dim(trans_constraint) != num_hyp)) {",
        "    sizes <- list(hyp_constraint = hyp_constraint, trans_constraint = trans_constraint)",
        "    if (diagnose) {",
        "        diagnose_trans_constr_square(sizes)",
        "        diagnose_hc_tc_consistency(sizes)",
        "    }",
        if (pass_diagnose) "    assert_hc_tc_consistency(sizes, diagnose = diagnose)" else "    assert_hc_tc_consistency(sizes)",
        "}"
    )
    f <- eval(parse(text = c(src[1:at], fix, src[(at + 1):length(src)])))
    environment(f) <- ns
    f
}
free3 <- rbind(c(0, NA, NA), c(NA, 0, NA), c(NA, NA, 0))
run <- function(d) tryCatch(suppressMessages(multigrain:::graph_constraint(c(NA, NA, NA, NA), free3, diagnose = d)),
                            error = function(e) gsub("\\s+", " ", conditionMessage(e)))
original <- get("graph_constraint", ns)
for (pass in c(FALSE, TRUE)) {
    assignInNamespace("graph_constraint", patched(pass), "multigrain")
    lab <- if (pass) "fix passing diagnose" else "fix as in C8        "
    cat(lab, "| diagnose = FALSE:", run(FALSE), "\n")
    cat(lab, "| diagnose = TRUE: ", run(TRUE), "\n")
}
assignInNamespace("graph_constraint", original, "multigrain")
cat("EXPECTED: with the fix passing diagnose, the hint to re-run with diagnose = TRUE appears only when diagnose = FALSE\n")
