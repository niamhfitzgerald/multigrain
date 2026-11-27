# Stress test of `plan-for-sparsity` and `sample-size-pub`

Niamh Fitzgerald, 27 November 2026. Two branches of GSK-Biostatistics/multigrain that start from `main` as it was in September and are in neither `main` nor `gsd-build-spending`. Until now the catalogue listed them under "Not tested", beyond reading how they would merge.

| Branch | Commit | Pull request | What it adds |
|---|---|---|---|
| `plan-for-sparsity` | `aeadea9` (25 September) | #10, open | `graph_simplify()`: takes a graph from `graph_optimise()` and searches for one with fewer edges, giving up at most a stated fraction of its trial success measure |
| `sample-size-pub` | `55343c0` (18 September) | #9, open | `graph_optimise_n()`: the smallest per-arm sample size at which an optimised graph meets a trial success target or marginal power floors |

Each branch was installed into its own library. Labels: **[read]** for code read, **[simulated]** for script runs, **[proved]** for algebra.

**Earlier findings.** On 8 October these same two commits were tested once, and 11 findings were written up: SP1 (severity 2) and SP2 to SP4 (severity 3) on `plan-for-sparsity`; SS1 to SS3 (severity 2), SS4 to SS6 (severity 3) and SS7 (severity 4) on `sample-size-pub`. Those write-ups are not in this repository, so they could not be rechecked one by one. The findings below are numbered on from them (SP5, SS8 onwards). Some may repeat an 8 October finding.

## In one minute

- **`graph_simplify()` held up.** In 48 runs over 12 random problems, every result met its cap, was a valid graph, kept its fixed entry and recorded its gain and edges correctly. In 12 comparisons with a search over every support (3 hypotheses), it always reached the fewest edges [simulated].
- **`graph_simplify()` merges easily.** Into `main`, only `NEWS.md` and `_pkgdown.yml` conflict. Into `gsd-build-spending`, there is one code conflict, in the arguments of `graph_optimal()`. With it settled, the tests pass on both merged builds [simulated]. One new finding, SP5, appears only after the merge into `gsd-build-spending`.
- **Existing entries reach `graph_simplify()`:** B2 (a fixed edge of 1e-4 comes back as 0.001), B3_power (missing and out-of-range p-values accepted) and DS2 (alpha of 0 or 1 accepted) [simulated].
- **`graph_optimise_n()` finds the right sample size.** Against exact answers for two hypotheses, N equalled the exact minimum in 18 of 25 runs. It was 4 or 5 above in 3 runs, and 1 below in 4 runs, where the returned graph missed its target in truth by at most 0.0001 (simulation noise) [simulated].
- **`graph_optimise_n()` has 8 new findings, SS8 to SS15.** One of severity 2: a `sigma` that is not a correlation matrix is accepted and changes N. Five of severity 3: input checks and messages. Two of severity 4: dozens of warnings with two hypotheses, and the wording of `effect_size`.
- **`sample-size-pub` is far from merging:** 27 files conflict with `main` and 28 with `gsd-build-spending`. It was not built merged.
- **Test suites:** no failures on either branch. Only the plot tests error, since these branches predate UT1's fix and vdiffr and svglite were not installed ([`test_suites.txt`](test_suites.txt)).

## `plan-for-sparsity`: `graph_simplify()`

Alex's own adversarial review is on the branch (`dev/sparsity_review.md`, with the fixes in `dev/sparsity_fixes.md`). Its finding 2 (the genetic algorithm and COBYLA use correlated, overlapping prefixes of the p-values, not independent random samples) is recorded there as handled in a separate pull request. It was not rechecked here.

### Findings

<a name="SP5"></a>
#### SP5. After a merge into `gsd-build-spending`, a group sequential result is refused only for a missing `alpha`

- Severity 3. Functions: `graph_simplify()`. Branches: `plan-for-sparsity` merged into `gsd-build-spending` only (it cannot arise on either branch alone). Potential fix: suggested, not implemented.

**What the error is.** `graph_simplify()` handles fixed-sample graphs only. Given a result of `graph_optimise_gsd()` and the final-analysis p-values, it stops with "`graph_optimal` does not store `alpha`; supply it explicitly". A user who does supply `alpha` gets a second, different error from `calc_power_pvals()`, which finally says that the gain needs the analysis at which each hypothesis was rejected. Given the transformed p-values themselves, it stops with "`pvals` must be a double matrix".

**What causes it.** `graph_simplify()` checks only that its first argument is a `multigrain_graph_optimal` (`R/graph_simplify.R:178`), which a group sequential result also is. It then needs `alpha` from the object (`:206-212`). `graph_optimal()` stores `alpha` on `plan-for-sparsity`, but the group sequential optimisers on `gsd-build-spending` do not pass it.

**Code showing the problem** ([`plan-for-sparsity/T5_gsd_object.R`](plan-for-sparsity/T5_gsd_object.R), run on the merged build described in [`merges.txt`](merges.txt)):

```
class of the group sequential result: multigrain_graph_optimal
pvals = the transformed spec             error: `pvals` must be a double matrix, not a <multigrain_pvals_gsd> object.
pvals = the final-analysis p-values      error: `graph_optimal` does not store `alpha`; supply it explicitly.
final-analysis p-values, alpha = 0.025   error: Element trial_success of `custom_power` was created with `trial_success_gsd()` and needs the analysis at which each hypothesis was rejected. ✖ `calc_power_pvals()` supplies only fixed-sample rejection
EXPECTED: graph_simplify() refuses a group sequential result with a message saying it handles fixed-sample graphs only
```

**Potential fix.** When the branches meet, check at the top of `graph_simplify()` whether the object carries a group sequential gain (`inherits(graph_optimal$trial_success, "multigrain_trial_success_gsd")`, or the class the merged code uses) and stop with a message that it simplifies fixed-sample graphs only. Not tested.

### Checks

| Script | What it checks | Result |
|---|---|---|
| [`T1_guarantee.R`](plan-for-sparsity/T1_guarantee.R) | 12 random problems (3 to 5 hypotheses, four kinds of gain, correlation 0, 0.3 or 0.6, a fixed edge in 4 of them), each simplified at caps of 0, 1e-3, 1e-2 and 0.05: 48 runs | No errors. Every result met its cap, was valid, kept its fixed edge of 0.25, and recorded `gain`, `power$trial_success` and the edge counts correctly. No entry fell between 0 and 0.001. Edges fell from as many as 20 to 5 at a cap of 0.05 [simulated] |
| [`T2_exhaustive.R`](plan-for-sparsity/T2_exhaustive.R) | 4 problems with 3 hypotheses. For each of the 27 supports, `graph_optimise()` found the best graph on that support; the fewest edges that clear the cap were compared with `graph_simplify()` at caps of 1e-3, 1e-2 and 0.05 | In all 12 comparisons `graph_simplify()` reached the fewest edges. Its gain was up to 0.001 below the best that the search over supports found with the same number of edges: a heuristic search finding a near-best graph [simulated] |
| [`T3_inputs.R`](plan-for-sparsity/T3_inputs.R) | 18 calls with awkward input or objects, and two checks of the RNG | Clear messages for a tolerance of NA or 1.5, p-values for the wrong number of hypotheses, a data frame, a plain list, and a gain that is negative for every graph. A saved and reloaded result, a nested call, `global_search = FALSE` and a constraint with no removable edge all work as documented. A stored GA `mutation` is dropped with a warning and an explicit one is refused, as the help says. Missing and out-of-range p-values are accepted (B3_power). alpha = 0 gives "The reference graph has non-positive trial success", and alpha = 1 is accepted (DS2). The same session seed gives the same result; the session's RNG is used and not restored, as with `graph_optimise()` [simulated] |
| [`T4_fixed_small.R`](plan-for-sparsity/T4_fixed_small.R) | A transition fixed at 1e-4, and the help example | In this run `graph_optimise()` kept 1e-4, but `graph_simplify()` returned 0.001: B2 reaches the new function. The help example ran: 12 edges to 5, giving up 0.19% [simulated] |
| [`T5_gsd_object.R`](plan-for-sparsity/T5_gsd_object.R) | A group sequential result passed to `graph_simplify()`, on the merged build | SP5 |
| [`T0_time.R`](plan-for-sparsity/T0_time.R) | Time of one four-hypothesis problem | The whole two-stage run took 1.51 times one optimisation, within the 1.3 to 1.6 the help gives (rough: 2 shared cores) [simulated] |
| [`merges.txt`](merges.txt) | Dry-run merges into `main` and `gsd-build-spending`, and builds of both | Tests pass on both merged builds. The group sequential optimisers call the changed mutation without its new argument, whose default leaves them unchanged [read, simulated] |

## `sample-size-pub`: `graph_optimise_n()`

The branch needs the package qrng, which could not be installed on 8 October. It was installed this time (qrng 0.0-11), so the real quasi-random generator was used.

### Findings

<a name="SS8"></a>
#### SS8. A `sigma` that is not a correlation matrix is accepted, and the sample size moves with it

- Severity 2. Functions: `graph_optimise_n()`. Potential fix: suggested, not implemented.

**What the error is.** `sigma` is documented as the correlation matrix of the test statistics. A matrix with variances of 4 or 0.25 on its diagonal is accepted without a word, and the returned sample size changes from 787 to 1328 or 571. The p-values are then not those of the stated effect sizes.

**What causes it.** The argument check tests only that `sigma` is a square m x m double matrix (`R/optimisation_n.R:944-950`). `rqmvnorm_qr()` checks symmetry and positive semi-definiteness (`:1546-1547`, `:1593-1596`) and then uses `sigma` as a covariance matrix (`:1610-1616`), so its diagonal scales the test statistics. This is entry B4 of the catalogue, for the simulators, on a new path.

**Code showing the problem** ([`sample-size-pub/SS8.R`](sample-size-pub/SS8.R)):

```r
n_for <- function(sigma) suppressWarnings(graph_optimise_n(graph_constraint_free(2), effect_size = c(0.12, 0.10),
  local_power_target = c(0.8, 0.8), sigma = sigma, n_range = c(2L, 5000L), nsim = 4096L, seed = 1, verbose = FALSE))$N
cat("sigma = identity:           N =", n_for(diag(2)), "\n")
cat("sigma = diag(4, 2):         N =", n_for(diag(4, 2)), "\n")
cat("sigma = diag(0.25, 2):      N =", n_for(diag(0.25, 2)), "\n")
```

```
sigma = identity:           N = 787
sigma = diag(4, 2):         N = 1328
sigma = diag(0.25, 2):      N = 571
EXPECTED: an error that sigma must have a unit diagonal (it is documented as a correlation matrix), or the same N in all three
```

**Potential fix.** In the argument check, after the size check:

```r
if (any(abs(diag(sigma) - 1) > sqrt(.Machine$double.eps)) || any(abs(sigma) > 1 + sqrt(.Machine$double.eps))) {
    cli::cli_abort("{.arg sigma} must be a correlation matrix: ones on the diagonal and entries between -1 and 1.", call = call)
}
```

Not tested. The fix tested for B4 (patch 25) does the same for the simulators.

<a name="SS9"></a>
#### SS9. A missing effect size, or alpha = 0, is reported as "no feasible graph, increase n_range"; alpha = 1 is accepted

- Severity 3. Functions: `graph_optimise_n()`. Potential fix: suggested, not implemented.

**What the error is.** With `effect_size = c(0.12, NA)`, or with `alpha = 0`, the call stops with "No feasible seed graph at `n = 5000` (best fitness -0.8). Increase `n_range[2]`, relax `target` / `local_power_target`, or supply a better `start_graph`". None of that advice can help. With `alpha = 1` it returns N = 2.

**What causes it.** `check_double()` returns early for any double vector, so an `NA` passes (`R/check_types.R:17-19`, called at `R/optimisation_n.R:919`). The level is checked with `min = 0, max = 1`, both included (`:938`). The bisection then finds nothing feasible at the upper bound and gives its generic advice (`:136-148`). This is DS2 of the catalogue on a new path, for alpha.

**Code showing the problem** ([`sample-size-pub/SS9.R`](sample-size-pub/SS9.R)):

```
effect_size c(0.12, NA): No feasible seed graph at `n = 5000` (best fitness -0.8). ℹ Increase `n_range[2]`, relax `target` / `local_power_target`, or supply a better `start_graph`.
alpha = 0:               No feasible seed graph at `n = 5000` (best fitness -0.8). ℹ Increase `n_range[2]`, relax `target` / `local_power_target`, or supply a better `start_graph`.
alpha = 1:               N = 2
EXPECTED: errors that name the missing effect size and the level, which must lie strictly between 0 and 1
```

**Potential fix.** Add `if (anyNA(effect_size) || any(!is.finite(effect_size)))` with an error naming `effect_size`. An infinite effect gives a correct answer (that hypothesis is always rejected), so allow `Inf` if that is wanted, but not `NA`. For the level, check `alpha > 0 && alpha < 1`. Not tested.

<a name="SS10"></a>
#### SS10. `target` cannot exceed 1, although a trial success measure can

- Severity 3. Functions: `graph_optimise_n()`. Potential fix: suggested, not implemented.

**What the error is.** A measure such as `r1 + r2`, the expected number of rejections, runs from 0 to 2. `graph_optimise()` accepts it, but `graph_optimise_n()` refuses any `target` above 1: "`target` must be a number between 0 and 1, not the number 1.5". So a sample size cannot be planned for an expected 1.5 rejections, or for any weighted gain above 1.

**What causes it.** `rlang::check_number_decimal(target, min = 0, max = 1)` (`R/optimisation_n.R:819`). The fitness function also assumes that every slack lies in [-1, 1], so that its invalid-graph penalties of -1 and below stay beneath every valid graph (the comment at `:220-227` and `.boundary_penalty()` at `:243-260`). A wider measure would need that scale changed too.

**Code showing the problem** ([`sample-size-pub/SS10.R`](sample-size-pub/SS10.R)):

```
r1 + r2 (0 to 2 rejections), target = 1.5: `target` must be a number between 0 and 1, not the number 1.5.
EXPECTED: the smallest n with an expected 1.5 rejections, as graph_optimise() accepts the same measure
```

**Potential fix.** Bound `target` by the measure's own range (computed by enumerating the rejection patterns for small m, as `plan-for-sparsity` does in `.trial_success_range()`), and scale the slacks by that range before comparing them with the penalties. Or document that only measures within [0, 1] are supported, and say so in the error. Not tested.

<a name="SS11"></a>
#### SS11. `n_range` is cut to whole numbers in silence, and a bound beyond the integer range gives R's own error

- Severity 3. Functions: `graph_optimise_n()`. Potential fix: suggested, not implemented.

**What the error is.** `n_range = c(100.9, 5000.9)` runs as `c(100, 5000)` and records that, with no message. `n_range = c(2, 1e10)` stops with "missing value where TRUE/FALSE needed", which names neither the argument nor the problem.

**What causes it.** `.resolve_n_range_n()` checks the length, `NA` and type (`R/optimisation_n.R:867`), then converts with `as.integer()` before checking that the bounds are whole and in range (`:874-876`). `as.integer(1e10)` is `NA`, and the comparison that follows then fails.

**Code showing the problem** ([`sample-size-pub/SS11.R`](sample-size-pub/SS11.R)):

```
n_range = c(100.9, 5000.9): N = 157 | recorded n_range: 100, 5000
n_range = c(2, 1e10):       missing value where TRUE/FALSE needed
EXPECTED: an error that n_range must be whole numbers within the integer range, naming the argument
```

**Potential fix.** Check each bound with `rlang::check_number_whole(n_range[i], min = 2, max = .Machine$integer.max)` before converting. Not tested.

<a name="SS12"></a>
#### SS12. `nsim = 1` is accepted, and a sample size is returned from a single simulated trial

- Severity 3. Functions: `graph_optimise_n()`. Potential fix: suggested, not implemented.

**What the error is.** With `nsim = 1` the call returns N = 523, with local power 1 for both hypotheses, and no warning. Every power is then 0 or 1.

**What causes it.** `rlang::check_number_whole(nsim, min = 1)` (`R/optimisation_n.R:957`). This is the same gap as B3_simulators, for `simulate_pvalues()`.

**Code showing the problem** ([`sample-size-pub/SS12.R`](sample-size-pub/SS12.R)):

```
nsim = 1: N = 523 | local power at N: 1 1 | warnings about nsim: 0
EXPECTED: an error or a warning that one simulated trial cannot estimate power (the default is 50,000)
```

**Potential fix.** Warn below a few thousand trials, giving the Monte Carlo standard error of a power near the target (for example `sqrt(target * (1 - target) / nsim)`), or set a hard minimum. Not tested.

<a name="SS13"></a>
#### SS13. A misspelt search setting in `control` is ignored without a word

- Severity 3. Functions: `graph_optimise_n()`, `control_global()`. Potential fix: suggested, not implemented.

**What the error is.** `control_global(multigrain_control(), generations_per_blok = 1L, max_block = 1L)` is accepted. The run uses the defaults (225 generations here) and says nothing about the two unknown settings.

**What causes it.** `control_global()` adds any named value to the list (`R/control_global.R:23-28`, through `modify_list()` at `R/utils.R:344`), and `control_prepare_n()` merges the list over the defaults without comparing names (`R/optimisation_n.R:1493-1501`). This is entry C11 of the catalogue, for `control_local()`, on a new path.

**Code showing the problem** ([`sample-size-pub/SS13.R`](sample-size-pub/SS13.R)):

```
generations run: 225 | messages about the unknown settings: 0
EXPECTED: an error or warning naming generations_per_blok and max_block as unknown settings
```

**Potential fix.** In `control_prepare_n()`, compare `names(ctrl$global_opt)` and `names(ctrl$local_opt)` with the settings the sample-size path uses (those of `default_control_n()` plus the ones its help lists) and warn about the rest. The tested fix of C11 (patch 52) does this for `control_local()`. Not tested.

<a name="SS14"></a>
#### SS14. With two hypotheses, every run gives dozens of warnings from `optim()`, even with `verbose = FALSE`

- Severity 4. Functions: `graph_optimise_n()`. Potential fix: suggested, not implemented.

**What the error is.** With two hypotheses there is one free parameter, the first weight. Each run then gives "one-dimensional optimization by Nelder-Mead is unreliable: use "Brent" or optimize() directly", 44 times in the example, whatever `verbose` says.

**What causes it.** The Nelder-Mead refinement calls `stats::optim(method = "Nelder-Mead")` whatever the number of parameters (`R/cauchy_evolution.R:148-155`), and `optim()` warns for one.

**Code showing the problem** ([`sample-size-pub/SS14.R`](sample-size-pub/SS14.R)):

```
warnings: 44

one-dimensional optimization by Nelder-Mead is unreliable: use "Brent" or optimize() directly
                                                                                           44
EXPECTED: no warnings; a one-parameter search uses optimize() or method = "Brent"
```

**Potential fix.** When `length(x0) == 1`, use `stats::optimize()` on [0, 1] (the box the projector enforces), or `optim(method = "Brent", lower = 0, upper = 1)`. Not tested.

<a name="SS15"></a>
#### SS15. `effect_size` is called a standardised effect size for a per-arm n, but enters as delta times the square root of n

- Severity 4. Functions: `graph_optimise_n()` (help page). Potential fix: suggested, not implemented.

**What the error is.** The help calls `effect_size` "standardised effect sizes" and n the "per-arm sample size", with non-centrality delta times the square root of n. Many readers will pass a standardised mean difference d. For a two-arm comparison with n per arm, the non-centrality is d times the square root of n/2, so the returned n is half what is needed. For d = 0.2 and 90% power at one-sided 0.025, the usual formula gives 526 per arm. `graph_optimise_n()` with `effect_size = 0.2` gives 263.

**What causes it.** The `@param effect_size` text (`R/optimisation_n.R:1046-1049`) defines the scale only through the formula, and the only example (`:1100-1117`, in `\dontrun`) derives the values from `calc_ncp()` at n = 500, which is consistent but does not say how to start from d. There is no article for the function.

**Code showing the problem** ([`sample-size-pub/SS15.R`](sample-size-pub/SS15.R)):

```
help: @param effect_size (numeric) Length-\eqn{m} vector of standardised effect sizes \eqn{\delta}: the non-centrality of test statistic \eqn{j} at per-arm sample size \eqn{n} is \eqn{\delta_j \sqrt{n}}. [calc_ncp()] can help derive values from nominal power at a reference sample size.
per-arm n for d = 0.2 by the usual two-sample formula: 526 | graph_optimise_n() with effect_size = 0.2: 263
EXPECTED: the help says how to turn a standardised difference into effect_size (d / sqrt(2) for a two-arm z-test with n per arm), so that the two agree
```

**Potential fix.** Say in the help that `effect_size` is the non-centrality at n = 1, give the conversion for the common case (d divided by the square root of 2 for two arms with n each, and the general form for unequal allocation), and run the example (`\donttest` in place of `\dontrun`). Not tested.

### Checks

| Script | What it checks | Result |
|---|---|---|
| [`S1_exact_n.R`](sample-size-pub/S1_exact_n.R), with [`exact2.R`](sample-size-pub/exact2.R) | Five two-hypothesis designs (two marginal floors, one floor, P(at least one) with correlation 0.5, P(both), two floors with correlation 0.8), five seeds each, against the exact smallest n. The exact power comes from bivariate normal probabilities (mvtnorm, TVPACK), checked against multigrain's own kernel on 400,000 trials ([`S0_exact_check.R`](sample-size-pub/S0_exact_check.R)) | N equalled the exact minimum in 18 of 25 runs. In the first design, where the exact minimum is 786, 3 runs gave 790, 791 and 791, with a first weight near 0.002. In the P(at least one) design, 4 runs gave 908 against 909: the returned graph then reached 0.89990 to 0.89996 in truth, against a target of 0.9. That is the search picking the n where the simulated power just clears the target. Every other returned graph met its targets in truth [simulated] |
| [`S2_inputs.R`](sample-size-pub/S2_inputs.R) | 22 calls with awkward input, and a check of the RNG state | SS8 to SS13. Clear messages for a `sigma` that is not symmetric or not positive semi-definite, a negative effect on a floored hypothesis, a target with no trial success measure, and no target at all. An infinite effect gives the right answer (785). `start_graph` without a transition matrix runs: a start graph may leave out its matrix, as the default of `graph_optimise()` does [read]. The RNG state is restored when `seed` is given, as documented. `verbose = "silent"`, the form `main` now uses, is refused, since this branch takes `TRUE` or `FALSE` [simulated] |
| [`S3_results.R`](sample-size-pub/S3_results.R) | The help example, and what is returned and printed | N = 440 for a target of 0.9 for P(at least one). With independent statistics, P(at least one) has a closed form [proved]; for the returned graph it is 0.90013 at n = 440, printed by the script. `N` and `n_final` agree. `print()`, `summary()` and `plot()` work |
| [`test_suites.txt`](test_suites.txt) | The test suites of both branches | No failures. Plot tests error for want of vdiffr and svglite |
| [`catalogue_scripts.txt`](catalogue_scripts.txt) | The catalogue's scripts on both branches | `plan-for-sparsity`: 63 of 97 run, 44 with the same output as on `31ada01`. `sample-size-pub`: 33 run, 13 the same. Most of the rest need the group sequential functions or an argument that had another form in September. They were not adapted |
| [`merges.txt`](merges.txt) | Dry-run merges | 27 files conflict with `main` (7 under `R/`, 1 under `src/`) and 28 with `gsd-build-spending` |

### Small items

- `NEWS.md` on the branch still says `optimise_graph()` in two lines about `num_threads` and `trace`; the function is `graph_optimise()`.
- `graph_optimise_n()` takes `verbose` as `TRUE` or `FALSE`. `main` has since moved every `verbose` argument to `"info"`, `"detail"` or `"silent"`, so the merge will need to bring this function into line.
- Feasibility in the search is "every slack above 0", but the final pruning accepts a slack of exactly 0 (`>=` at `R/optimisation_n.R:1682`). The two differ only on a tie.

## Not tested

- The 8 October write-ups (SS1 to SS7, SP1 to SP4), one by one: they are not in this repository.
- Alex's review finding 2 on `plan-for-sparsity` (correlated subsamples), which his notes say is handled in a separate pull request.
- `sample-size-pub` merged into `main` or `gsd-build-spending`.
- `R CMD check` on either branch.
- More than two hypotheses against exact sample sizes, beyond the help example's P(at least one), which has a closed form.
- The catalogue scripts that do not run on these older branches, and whether the ones that run differently still show their error.
- Windows and macOS.
