# PR #60 checked on `31ada01` (27 November 2026)

Niamh Fitzgerald. PR #60 (`59-diagnosis-mode-improvements`, `4ab98f1`) was opened on 26 November and is not merged. It starts from `main` (`8ea260c`). This catalogue describes `gsd-build-spending` at `31ada01`, so PR #60 was merged into `31ada01` for these checks. The merge has no conflicts. Its git tree is `45155aa`, and it is on no branch. It also brings the two commits that `main` gained on 26 November: CRAN badges in the README (#57) and version 1.0.0.9003 (#58).

Labels: **[read]** for code read, **[simulated]** for script and test runs.

## What PR #60 changes

- In diagnose mode, `graph_constraint()` already prints a diagnosis. Until now its error then still ended with "For a more detailed diagnosis run `graph_constraint()` with `diagnose = TRUE`". PR #60 drops that hint when `diagnose = TRUE` (issue #59) [read].
- How: the fixed string `info_diagnose` becomes a function, `inform_diagnose(diagnose)`, which returns nothing in diagnose mode. Every assertion in `R/graph_constraint_validation.R`, `R/hyp_constraint_validation.R` and `R/trans_constraint_validation.R` gains a `diagnose` argument (default `FALSE`), and `validate_graph_constraint()` passes it on. All 17 calls are changed; no `info_diagnose` is left [read].
- With `diagnose = FALSE`, the default, the messages are the same as before [read, simulated].
- `gsd-build-spending` has no other callers of these assertions, so nothing else needs to change there [read].

## Results

- **Every catalogue script** was run on `31ada01` and on the merge ([`script_comparison.txt`](script_comparison.txt)). All 97 exit with status 0 on both. On the merge, 91 give the same output as on `31ada01`. The other 6 differ only in run-to-run values (A2, C13, C17, ENV02, MEM3) and in DOC16's version number. So PR #60 fixes no entry, and every entry still holds [simulated].
- **Recorded output:** on `31ada01`, 92 of 97 scripts give the output shown in the catalogue. The other 5 (A2, C13, C17, ENV02, MEM3) differ only in run-to-run values, as on 20 November [simulated].
- **The new messages** ([`PR60_messages.R`](PR60_messages.R)): on the merge, the hint appears for a fully fixed graph with `diagnose = FALSE`, and not with `diagnose = TRUE`, for a fully fixed graph or a row sum of 1.5. On `31ada01` it appears in all three cases [simulated].
- **C8's fix** ([`C8_fix_diagnose.R`](C8_fix_diagnose.R)): put in place in a session on the merge, the fix as written in C8 brings the hint back in diagnose mode. With `diagnose = diagnose` passed to `assert_hc_tc_consistency()`, the hint appears only when `diagnose = FALSE`. On `31ada01` the extra argument is refused ("unused argument"). So C8 keeps its fix, with a note for when PR #60 is merged [simulated].
- **Test suite** ([`test_suite.txt`](test_suite.txt)): no failures and no errors on either build. PR #60 adds 14 expectations, all in the three validation test files [simulated].
- **`main`:** between `508d0b7` and `8ea260c` only DESCRIPTION (its version line), README.Rmd and README.md changed [read]. The seven scripts that read the README, DESCRIPTION or NEWS.md (DOC7, DOC9, DOC13, DOC16, DOC18, D_ggplot2_optional and D_graphics_undeclared) give the same output on both, apart from DOC16's version number [simulated]. So the "On `main`" column of the catalogue stands.
- **macOS:** the merge was installed into its own library on a Mac (R 4.6.2, aarch64-apple-darwin23, Apple clang 21) and loaded. Its DESCRIPTION gave version 1.0.0.9003 and tree `45155aa`, the group sequential functions were present, and a check of the two messages for a fully fixed graph gave the same text as `PR60_messages.R` on Linux [simulated]. No catalogue script was run on macOS.

## Line references if PR #60 is merged

Five entries cite lines that move on the merge. Each now carries a note. C8 and HS4 move with PR #60's code, DOC7 with its NEWS entry, and DOC1 and DOC18 with `main`'s CRAN badges, which the merge brings in. The other files the merge changes are cited nowhere, or only at lines that do not move (DESCRIPTION, where only the version changes) [read].

| Entry | At `31ada01` | On the merge |
|---|---|---|
| C8 | `R/graph_constraint_validation.R:94-113` (`assert_hc_tc_consistency()`) | 99-122 |
| HS4 | `R/graph_constraint_validation.R:145`, message at line 153 (`assert_graph_constraint_not_full()`) | 154, message at line 166 |
| DOC7 | `NEWS.md:3-64` (the development section) | 3-67 |
| DOC1 | `README.Rmd:103` | 106 |
| DOC18 | `README.Rmd:70-86`, `:102-104`, `:160` | 73-89, 105-107, 163 |

## Set-up

As in "Running the scripts" in the parent README: R 4.3.3 on Linux (x86_64, g++ 13.3.0, 2 cores), `en_US.UTF-8`, gsDesign 3.11.0 without gt and r2rtf, Rcpp 1.0.12, nloptr 2.0.3, GA 3.2.5, mvtnorm 1.2.4, RcppParallel 6.2.1 and rlang 1.3.0. Each build was installed into its own library, and each script was run from the root of a fresh copy of its build.

## Not tested

- PR #60 on its own branch, apart from reading its diff. Only the merge into `31ada01` was run.
- `R CMD check` on the merge.
- The plot snapshot tests, and the tests that compare with vdiffr, svglite, graphicalMCP or gMCPLite: none of those packages was installed.
- Windows.
