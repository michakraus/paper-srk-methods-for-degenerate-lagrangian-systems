# Known issues

### K1 · The `integrates` guard accepts a `DomainError` from building a tableau

- location: `test/tableau_lists.jl:30–36`
- evidence: `test/tableau_lists.jl:30–36` tolerates every `DomainError`, including one thrown
  while the tableau is built, not only one thrown while a valid tableau integrates. The mutant
  `VPRKRadauIIA(2),` → `VPRKRadauIIA(-2),` in `src/tableau_lists.jl` survives: all 90 tests pass.
- kind: missing test
- found: 2026-09-27

### K2 · An exception of the vector field at the initial time escapes `integrate_partial`

- location: `src/common.jl` `function integrate_partial(`
- evidence: `GIB.init` evaluates the vector field when it builds the run, and runs outside the
  `try`; with `v!(v, t, q, p, params) = (v[1] = log(-1.0); nothing)`,
  `integrate_partial(PODEProblem(v!, f!, (0.0, 1.0), 0.1, [1.0], [0.0]), RK4())` propagates a
  `DomainError` instead of returning it as `err`. An ensemble member whose initial point leaves
  the domain of the logarithm stops the page instead of giving a crash line.
- kind: defect
- found: 2026-12-13; the code on `origin/main` calls `GIB.solutionstep(int, sol[0])` before its
  `try` and propagates the same exception

### K3 · The count of failed solves on a page line is not shown to repeat between page runs

- location: `src/common.jl` `msg = outcome_message(`
- evidence: this repository has one page run on GeometricIntegrators 0.21, Documentation run
  49126359608, so no second run checks its counts K of "the nonlinear solver failed in K of
  them". In the companion repositories, which run the same `integrate_partial`, two runs of the
  same solver code differ in K: in `paper-degenerate-variational-integrators`, runs 49053298709
  and 49058908655 on 9 of 25 such lines; in `paper-spark-methods-for-degenerate-lagrangian-systems`,
  runs 49059328989 and 49067323636 on 25 lines. The cause (the runner's hardware, a resolved
  version, or the solver's sensitivity at `f_abstol = 1E-14`) is not measured.
- kind: not verified
- found: 2026-12-13

### K4 · No test checks the padding after a failure at the first step

- location: `test/integration/run_outcome.jl`
  `@testset "A failure at the first step leaves no good step"`
- evidence: the testset asserts `last_good == 0` and `sol.stats.naccept == 0`, but not that every
  entry `sol.q[n]` and `sol.p[n]` equals the initial state; the testset of a diverging run checks
  the padding only for `last_good > 0`.
- kind: missing test
- found: 2026-12-13

### K5 · Two comments give 231 surface points, where `NSURFACE` is 351

- location: `test/common.jl` `the next Padua number below the production 231`
- evidence: `test/common.jl` names "the production 231" and `scripts/test_scripts.jl` names
  "231 surface points", while `src/common.jl` sets `const NSURFACE = 351`.
- kind: docs
- found: 2026-12-13

### K6 · The numbers of the two scripts are not re-measured on GeometricIntegrators 0.21

- location: `scripts/guiding-center-4d.jl`
- evidence: the numbers of `scripts/guiding-center-4d.jl` and `scripts/paper.jl` that
  `CHANGELOG.md` quotes under *Added* were measured with SimpleSolvers as the nonlinear solver, on
  GeometricIntegrators 0.20 and SimpleSolvers 0.14, and are not re-measured on GeometricSolvers'
  `Newton`, under which a run with a failed solve counts as failed (`NaN`).
- kind: not verified
- found: 2026-12-13
