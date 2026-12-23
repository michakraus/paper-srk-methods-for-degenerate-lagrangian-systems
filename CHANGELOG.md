# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- `test/quality/explicit_imports.jl` runs ExplicitImports checks in the `core` group via
  `test_explicit_imports`, with `ExplicitImports` in `test/Project.toml` (`[compat]` `"1.15"`).
  `integrate_partial` in `src/common.jl` calls `ntime(sol)` directly instead of `GIB.ntime(sol)`.
- **Two guiding-centre problems in 4d: `GuidingCenter4dSRK` and `GuidingCenter4dBoozerSRK`.** They
  run the six method pages of the other problems on `GeometricProblems.GuidingCenter4d`, an
  axisymmetric tokamak field in Cartesian coordinates q = (x₁, x₂, x₃, u), and on
  `GeometricProblems.GuidingCenter4dBoozer`, Boozer-like coordinates q = (θ, ζ, ψ, ρ∥). The
  Cartesian one-form is not polarised and lies outside the class of the SRK methods; the Boozer
  one-form depends on (ψ, ρ∥) only and has ϑ₃ = ϑ₄ = 0, so it lies inside it.
  - Cartesian: B₀ = 20, R₀ = 1, qₛ = 2, μ = 0.05, q₀ = (1.1, 0.47, 0.15, 0.3), a trapped orbit.
  - Boozer: B₀ = 1, ε = 0.1, qₛ = 1.5 + 0.5ψ, I = 0.1ψ, g = 1, μ = 0.01,
    q₀ = (0.3, 0.2, 2.0, 0.5), a passing orbit.
  - Both: Δt = 0.1, 10000 steps on the trajectory pages and 1000 for the Poincaré invariants.

  New files: `src/guiding-center-4d.jl`, `src/guiding-center-4d-boozer.jl`, their weave drivers
  and six pages each, the `gc4d` and `gc4dboozer` targets of the `Makefile`, the sections of
  `docs/make.jl` and `docs/src/index.md`, and the problems in `docs/weave.jl`, `docs/Makefile` and the
  matrix of `Documenter.yml`. GeometricProblems 0.10.4, the floor of its `[compat]` bound, is the
  first release with the two problems.
- **`run_poincare` takes a problem's own `nloop`, `nsurface` and `t_2nd` from its `PI_SPEC`**,
  and falls back to `NLOOP`, `NSURFACE` and `T_POINCARE_2ND`. The Cartesian problem sets
  `nloop = 400`: on the exact flow (Gauss(4), h = 0.05) the relative change of I₁ over
  t ∈ [0, 100] is 9.5e-12, 5.3e-12, 2.5e-12 and 1.6e-12 for 100, 200, 400 and 800 loop points.
  Its surface keeps 351 points over t ∈ [0, 20], where the exact flow changes I₂ by 1.4e-12. The
  Boozer problem keeps the defaults: the exact flow changes I₁ by at most 8e-14 and I₂ by at most
  3.5e-13 over t ∈ [0, 100].
- **`scripts/guiding-center-4d.jl` measures SRK, FIRK and VPRK (Gauss, Lobatto IIIA-IIIB,
  IIIB-IIIA, Radau IIA) on both problems**: the error at t = 10 against Gauss(8) at h = 1e-3 for
  h = 2.5 down to 0.025, the relative errors of H and Pζ and the residual ‖p − ϑ(q)‖∞ at
  h = 0.1, and the relative change of I₁ and I₂ over t ∈ [0, 10] at h = 0.1 and 0.05. It writes a
  CSV file into `--results-dir` (default `results/`) and prints a table. Measured with
  GeometricIntegrators 0.20.0 and GeometricProblems 0.10.3 at commit b6bc19ff of its pull
  request, JuliaGNI/GeometricProblems.jl#139. Release 0.10.4 differs from that commit in the plots
  and in the right-hand sides of both problems, which it evaluates on tuples rather than arrays,
  with the Boozer poloidal flux through `log1p`; the measurements are not repeated with 0.10.4.
  30 runs, every run complete:
  - **On the Boozer problem, SRK(s) converges at order 2s** (s = 1, 2, 3; SRK(3) reaches 1e-12
    at h = 0.625 and round-off below it), **conserves I₁ and I₂ to 6e-15 to 6e-14**, conserves Pζ
    to 2e-13 and satisfies p = ϑ(q) exactly. FIRK(s) and VPRK Gauss(s) converge at 2, 2 and 4,
    with I₁ and I₂ defects of 8.5e-8, 2.3e-8 and 1.6e-12 at h = 0.1.
  - **On the Cartesian problem, the SRK methods lose order and conservation.** SRK(1) does not
    converge: its error falls from 4.3 at h = 2.5 to 2.2e-2 at h = 0.05 at an order between 1.1
    and 2, and rises to 3.0e-2 at h = 0.025. The order of SRK(2) varies between 1.8 and 3.5 and
    falls to 1.2 at the smallest steps; that of SRK(3) varies between 1.4 and 4 and falls to 2.
    The I₁ defect at h = 0.1 is 8.3, 2.3e-2 and 2.6e-4 for s = 1, 2, 3. Pζ is conserved to
    round-off for s = 2, 3, and to 1.4e-4 for s = 1.
  - **FIRK(s) and VPRK Gauss(s) give the same values** to the digits shown on both problems,
    except VPRK Gauss(1) at h = 2.5 on the Cartesian problem, and s = 3 on the Boozer problem,
    where the values of 1e-12 and below agree to one or two digits: orders 2, 2, 4 for
    s = 1, 2, 3, and I₁ defects that converge at the same orders.
  - **VPRK Radau IIA(2, 3) converges at 3 and 5** on both problems, with I₁ and I₂ defects at
    the same orders and a constraint residual below 1e-14; on the Boozer problem, Radau IIA(3)
    reaches round-off below h = 0.2, and its I₁ and I₂ defects are 2.7e-15 and 2.7e-14. The
    Lobatto IIIA-IIIB and IIIB-IIIA VPRK methods converge at 2 for s = 2, 3; VPRK Lobatto
    IIIA-IIIB(2) has errors of 1.0e2 and 7.1e3 at h = 2.5 and 1.25 on the Cartesian problem.

- `test/quality/aqua.jl` runs the Aqua checks. The stale-dependency check is `@test_broken`,
  issue #1: Documenter is in `[deps]`, and nothing under `src/` loads it.
- `[compat]` entries `Logging = "1"` and `Markdown = "1"`, which Aqua's compat check requires.
- Dependabot opens the `[compat]` bumps, weekly, for the root `Project.toml` only, and ignores the
  standard libraries. The bounds in `test/Project.toml` are not bumped.
- `codecov.yml` sets the project and patch checks to a 1 % threshold.
- An advisory `Downgrade - ubuntu-latest` job tests the `[compat]` lower bounds. It resolves each
  direct dependency of the root `Project.toml` to its lower bound on the lowest Julia and runs the
  suite there. It is not a required check.
- `.gitignore` ignores `figures/` at any depth, the default plot directory of `run_list` and
  `run_poincare`. A driver run from the repository root no longer leaves an untracked `figures/`
  directory.
- `scripts/paper.jl` is the driver of the paper's numerical experiments:
  `julia --project scripts/paper.jl [convergence] [long] [poincare] [--runs-dir runs]
  [--results-dir results] [--quick]`. With no part named it runs all three. It runs the method of
  the paper, `DVRK(Gauss(s))`, and for comparison `VPRKGauss(s)`, for s = 1, 2, 3 on
  `LotkaVolterra2dSingular`, `LotkaVolterra2d`, `LotkaVolterra2dSymmetric`,
  `MasslessChargedParticleSingular` and `MasslessChargedParticle`, and writes CSV files to
  `runs/` and PDF figures to `results/`. `--quick` shortens the long-time and Poincaré intervals,
  the sample counts and the list of step sizes to check the wiring; its numbers mean nothing. An
  unknown argument stops the script before any experiment runs.
  - `long`: 1e5 steps of h = 0.1; the maximum relative energy error and the maximum
    |p - ϑ(q)|.
  - `poincare`: I₁ over 1000 steps with 800 loop points, and I₂ over t ∈ [0, 20]. The script uses
    800 loop points, not the package default `NLOOP = 200`: with 200 the Fourier quadrature limits
    the I₁ error of the massless charged particle to 8e-6 for every method, with 800 the DVRK
    methods in the singular gauge reach 1e-14.
  - `convergence`, for DVRK only: the error at t = 10 against an 8-stage Gauss reference of the
    ODE form at h = 1e-3, for h = 0.2 down to 0.0125 (halving). The order is the least-squares
    slope of log error against log h, leaving out errors below 1e-12 and failed steps.
- `.gitignore` ignores `/runs` and `/results` at the root, the default output directories of
  `scripts/paper.jl`.

### Changed

- **The package runs on GeometricIntegrators 0.21 and GeometricIntegratorsBase 0.8.** The bounds
  in `Project.toml` rise to GeometricIntegrators `"0.21"`, GeometricIntegratorsBase `"0.8"`,
  PoincareInvariants `"0.5.3"` and Julia `"1.13"` (from `"0.20"`, `"0.7.2"`, `"0.5.1"` and
  `"1.12"`); GeometricProblems stays at `"0.10.4"`, and SimpleSolvers leaves `[deps]` and
  `[compat]`. GeometricIntegratorsBase 0.8 requires GeometricSolutions 0.7.4, and
  PoincareInvariants 0.5.3 is the first release that admits it. GeometricSolutions enters
  `[deps]` with the bound `"0.7.4"`, because `src/common.jl` imports its `ReturnCode`. The Julia
  floor is that of GeometricIntegrators 0.21 and GeometricIntegratorsBase 0.8, which require
  Julia 1.13; a caller on Julia 1.12 can no longer install this version. The nonlinear solver is
  GeometricSolvers' `Newton` in place of SimpleSolvers', and a solve that does not converge stops
  at its `max_iterations = 100` or after `max_stalls = 2` in place of SimpleSolvers' stagnation
  test and the `f_stall_window = 50` of GeometricIntegratorsBase 0.7. A failed step is no longer a
  `NonlinearSolverException`: the run reports it in its `retcode`.
  `integrate_partial(iode, method; options...)` in `src/common.jl` now runs
  GeometricIntegratorsBase's own run (`init` with `on_failure = :warn`, then `solve!`), and its
  `err` is `nothing` when the run's `retcode` is `Success`, the `retcode` when it is any other,
  and the caught exception when a step throws; `last_good` leaves out a copied state that holds a
  `NaN` in any of its variables. The keyword `verbosity`, which GeometricIntegratorsBase 0.8
  refuses, and with it `SOLVER_VERBOSITY`, go; `quiet_solver_warnings!()` installs only the log
  filter, whose `QUIET_LOG_MODULES` gain `:GeometricIntegratorsBase`. `scripts/paper.jl` and
  `scripts/guiding-center-4d.jl` call it in place of setting `SOLVER_VERBOSITY`, so they now also
  drop the warnings of PlotUtils and Makie below `Error`. A page line reads "Simulation crashed
  after N of M time steps: solver error – <retcode>." for a run that ends early with a failed
  solve, in place of SimpleSolvers' message or "NaNs detected in the solution", and a run that
  completes all M steps with failed solves gets the new line "Simulation completed all M time
  steps, but the nonlinear solver failed in K of them: <retcode>."; on SimpleSolvers such a run
  wrote no line. `scripts/paper.jl` and `scripts/guiding-center-4d.jl` read `err === nothing`, so
  they now record such a run as failed (`NaN`), where SimpleSolvers counted it as a success.
  `test/integration/run_outcome.jl` tests the outcome of a run, the page line and the log filter,
  in the `core` group, and `test/Project.toml` gains `Logging`. `test/tableau_lists.jl` no longer
  passes `verbosity` and moves to a new `slow` group, which the suite runs by default with `core`.
  The numbers of `scripts/guiding-center-4d.jl` and `scripts/paper.jl` in the entries under
  *Added* were measured with SimpleSolvers as the nonlinear solver, on GeometricIntegrators 0.20
  and SimpleSolvers 0.14, and are not re-measured on this stack.

  The pages were re-run on this stack (Documentation run 49126359608), and 100 outcome lines
  differ from those of the published pages (`gh-pages` `a79fcf23`, built from `57c4ffe`). The
  cause of each is the change of stack above: GeometricSolvers' `Newton` with
  `max_iterations = 100` and `max_stalls = 2` in place of SimpleSolvers' solver, its stagnation
  test and `f_stall_window = 50`, and a failed step reported by the run's `retcode`. 28 crash
  lines of a run name the retcode `Unstable` as their cause: 27 replace a crash line of the
  published pages, 20 of them after another number of steps, and one, `VPRKLobattoIIIAIIIB(2)` on
  `guiding-center-4d-vprk-lobatto-ab`, is new. 3 runs that crashed on the published pages now
  complete all their steps, and 48 runs that had no line (—) get the new line on failed solves:
  51 such lines, 45 with `MaxIters` and 6 with `Stalled`. 21 lines of an ensemble show its
  invariant over another number of steps; one of them, `DVRK(Gauss(1)) (I₁)` on
  `guiding-center-4d-srk`, is new. K3 records that the counts of failed solves are not shown to
  repeat from one page run to the next. Every figure of every page is regenerated, and the
  figures of a run whose line changed cover its new number of steps. The table lists each changed
  line; it compares the two stacks and ranks no method.

  | page | run | before | after |
  |:--|:--|:--|:--|
  | guiding-center-4d-boozer/guiding-center-4d-boozer-srk | DVRK(Gauss(1)) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 2639 of them: Stalled. |
  | guiding-center-4d-boozer/guiding-center-4d-boozer-srk | DVRK(Gauss(2)) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 3363 of them: Stalled. |
  | guiding-center-4d-boozer/guiding-center-4d-boozer-srk | DVRK(Gauss(3)) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 3309 of them: Stalled. |
  | guiding-center-4d-boozer/guiding-center-4d-boozer-srk | DVRK(Gauss(4)) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 3302 of them: Stalled. |
  | guiding-center-4d-boozer/guiding-center-4d-boozer-srk | DVRK(Gauss(5)) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 3272 of them: Stalled. |
  | guiding-center-4d-boozer/guiding-center-4d-boozer-srk | DVRK(Gauss(6)) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 3297 of them: Stalled. |
  | guiding-center-4d/guiding-center-4d-srk | DVRK(Gauss(1)) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 9643 of them: MaxIters. |
  | guiding-center-4d/guiding-center-4d-srk | DVRK(Gauss(2)) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | guiding-center-4d/guiding-center-4d-srk | DVRK(Gauss(3)) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | guiding-center-4d/guiding-center-4d-srk | DVRK(Gauss(1)) (I₁) | — | I₁ shown over the first 350 of 1000 time steps: at least one member of the ensemble crashed. |
  | guiding-center-4d/guiding-center-4d-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(2) | — | Simulation crashed after 899 of 10000 time steps: solver error – Unstable. |
  | guiding-center-4d/guiding-center-4d-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(3) | Simulation crashed after 3103 of 10000 time steps: solver error – non-finite direction vector. | Simulation completed all 10000 time steps, but the nonlinear solver failed in 23 of them: MaxIters. |
  | guiding-center-4d/guiding-center-4d-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(4) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 21 of them: MaxIters. |
  | guiding-center-4d/guiding-center-4d-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(5) | Simulation crashed after 8013 of 10000 time steps: solver error – non-finite direction vector. | Simulation completed all 10000 time steps, but the nonlinear solver failed in 24 of them: MaxIters. |
  | guiding-center-4d/guiding-center-4d-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(2) (I₁) | I₁ shown over the first 610 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 559 of 1000 time steps: at least one member of the ensemble crashed. |
  | guiding-center-4d/guiding-center-4d-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(3) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 4 of them: MaxIters. |
  | guiding-center-4d/guiding-center-4d-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(4) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 38 of them: MaxIters. |
  | guiding-center-4d/guiding-center-4d-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(5) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 66 of them: MaxIters. |
  | lotka-volterra-2d-singular/lotka-volterra-2d-singular-firk | Gauss(2) | Simulation crashed after 29538 of 100000 time steps: NaNs detected in the solution. | Simulation crashed after 29490 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-gauss | VPRKGauss(2) | Simulation crashed after 28526 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 28187 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(2) | Simulation crashed after 27 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 24 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(3) | Simulation crashed after 43 of 100000 time steps: NaNs detected in the solution. | Simulation crashed after 35 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(4) | Simulation crashed after 68 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 66 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(5) | Simulation crashed after 116 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 111 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(2) (I₁) | I₁ shown over the first 18 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 16 of 1000 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(3) (I₁) | I₁ shown over the first 51 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 44 of 1000 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(3) (I₂) | I₂ shown over the first 55 of 200 time steps: at least one member of the ensemble crashed. | I₂ shown over the first 49 of 200 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(4) (I₁) | I₁ shown over the first 70 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 69 of 1000 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(5) (I₁) | I₁ shown over the first 133 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 122 of 1000 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(5) (I₂) | I₂ shown over the first 164 of 200 time steps: at least one member of the ensemble crashed. | I₂ shown over the first 161 of 200 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(3) | Simulation crashed after 572 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 529 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-firk | Gauss(1) | Simulation crashed after 108 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 105 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-firk | Gauss(2) | Simulation crashed after 131 of 100000 time steps: NaNs detected in the solution. | Simulation crashed after 131 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-firk | Gauss(3) | Simulation crashed after 250 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 247 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-firk | Gauss(4) | Simulation crashed after 368 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 295 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-firk | Gauss(5) | Simulation crashed after 425 of 100000 time steps: NaNs detected in the solution. | Simulation crashed after 421 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-firk | Gauss(6) | Simulation crashed after 534 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 514 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-firk | Gauss(1) (I₁) | I₁ shown over the first 115 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 111 of 1000 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-firk | Gauss(1) (I₂) | I₂ shown over the first 179 of 200 time steps: at least one member of the ensemble crashed. | I₂ shown over the first 176 of 200 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-firk | Gauss(2) (I₂) | I₂ shown over the first 192 of 200 time steps: at least one member of the ensemble crashed. | I₂ shown over the first 182 of 200 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-firk | Gauss(3) (I₁) | I₁ shown over the first 291 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 288 of 1000 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-firk | Gauss(5) (I₁) | I₁ shown over the first 407 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 404 of 1000 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-firk | Gauss(6) (I₁) | I₁ shown over the first 408 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 407 of 1000 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-gauss | VPRKGauss(1) | Simulation crashed after 84 of 100000 time steps: NaNs detected in the solution. | Simulation crashed after 84 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-gauss | VPRKGauss(2) | Simulation crashed after 130 of 100000 time steps: NaNs detected in the solution. | Simulation crashed after 130 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-gauss | VPRKGauss(3) | Simulation crashed after 222 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 209 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-gauss | VPRKGauss(4) | Simulation crashed after 290 of 100000 time steps: NaNs detected in the solution. | Simulation crashed after 290 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-gauss | VPRKGauss(5) | Simulation crashed after 380 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 378 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-gauss | VPRKGauss(6) | Simulation crashed after 498 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 498 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-gauss | VPRKGauss(1) (I₂) | I₂ shown over the first 135 of 200 time steps: at least one member of the ensemble crashed. | I₂ shown over the first 116 of 200 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-gauss | VPRKGauss(2) (I₁) | I₁ shown over the first 116 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 107 of 1000 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-gauss | VPRKGauss(2) (I₂) | I₂ shown over the first 190 of 200 time steps: at least one member of the ensemble crashed. | I₂ shown over the first 165 of 200 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(2) | Simulation crashed after 15 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 15 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(3) | Simulation crashed after 92 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 90 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(4) | Simulation crashed after 574 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 572 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(5) | Simulation crashed after 448 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 436 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(3) (I₁) | I₁ shown over the first 89 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 88 of 1000 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(4) (I₁) | I₁ shown over the first 187 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 186 of 1000 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(5) (I₁) | I₁ shown over the first 278 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 277 of 1000 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(2) | Simulation crashed after 90 of 100000 time steps: NaNs detected in the solution. | Simulation crashed after 89 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(3) | Simulation crashed after 98 of 100000 time steps: NaNs detected in the solution. | Simulation crashed after 98 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(4) | Simulation crashed after 240 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 238 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(5) | Simulation crashed after 270 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 247 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(3) (I₁) | I₁ shown over the first 101 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 100 of 1000 time steps: at least one member of the ensemble crashed. |
  | massless-charged-particle-singular/massless-charged-particle-singular-firk | Gauss(4) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 4 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-firk | Gauss(5) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 8 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-firk | Gauss(6) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 15 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-srk | DVRK(Gauss(3)) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-srk | DVRK(Gauss(4)) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 4 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-srk | DVRK(Gauss(5)) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 6 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-srk | DVRK(Gauss(6)) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 19 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-vprk-gauss | VPRKGauss(4) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 2 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-vprk-gauss | VPRKGauss(5) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 12 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-vprk-gauss | VPRKGauss(6) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 9 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(3) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 9 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(4) | Simulation crashed after 15126 of 100000 time steps: solver error – non-finite direction vector. | Simulation completed all 100000 time steps, but the nonlinear solver failed in 94 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(5) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 8077 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(4) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1783 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(5) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 6280 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-vprk-radau | VPRKRadauIIA(4) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle-singular/massless-charged-particle-singular-vprk-radau | VPRKRadauIIA(5) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 4 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-firk | Gauss(1) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 2 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-firk | Gauss(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 2 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-firk | Gauss(3) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 6 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-firk | Gauss(4) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-firk | Gauss(5) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-firk | Gauss(6) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 6 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-srk | DVRK(Gauss(1)) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 16699 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-vprk-gauss | VPRKGauss(1) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 9 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-vprk-gauss | VPRKGauss(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-vprk-gauss | VPRKGauss(3) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 2 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-vprk-gauss | VPRKGauss(4) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-vprk-gauss | VPRKGauss(5) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-vprk-gauss | VPRKGauss(6) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(4) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1525 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-vprk-lobatto-ab | VPRKLobattoIIIAIIIB(5) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 4050 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(3) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 21 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(4) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 187 of them: MaxIters. |
  | massless-charged-particle-standard/massless-charged-particle-standard-vprk-lobatto-ba | VPRKLobattoIIIBIIIA(5) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 206 of them: MaxIters. |

- **The documentation pages are rendered by `render_page` of `docs/render_page.jl` in place of
  Weave**, which leaves `[deps]` and `[compat]`. GeometricIntegrators 0.21 requires
  GeometricSolvers, which cannot share an environment with Weave, and every page is rendered in
  the root environment. `render_page(source, out_dir, mod)` depends on Base alone: it copies the
  Markdown of a page, replaces each `julia` chunk by what its code prints, evaluated in the
  problem's module with `out_dir` as the working directory, and writes `<out_dir>/<page>.md`.
  `docs/weave.jl` keeps its command line, and the six drivers in `weave/` keep their output
  directories `build/<problem>/`. The pages are unchanged: each equals Weave's page up to
  trailing spaces and runs of blank lines. Weave's features that no page uses — chunk options,
  inline code, a chunk's displayed value, a chunk opened by `~~~julia`, `~~~{julia}` or
  ```` ```{julia} ````, an inline code line that starts with `! `, and a YAML header on the first
  line — are refused with an `ArgumentError` that names the page and the line, and an exception
  in a chunk now fails the page instead of being written into it. The test of `render_page`
  compares its fixture with Weave's output on Julia 1.13; on another Julia it also drops each
  line that holds only `\`, the form in which Julia 1.15's Markdown prints a hard line break.
- The `[compat]` bounds rise to GeometricIntegrators `"0.20"`, GeometricIntegratorsBase `"0.7.2"`,
  GeometricProblems `"0.10.4"`, PoincareInvariants `"0.5.1"` and SimpleSolvers `"0.14.1"`. The
  floors of PoincareInvariants and SimpleSolvers are the releases that take GeometricBase 0.15,
  which declares its stubs public and requires Julia 1.11; GeometricIntegratorsBase 0.7.2 is the
  release GeometricIntegrators 0.20 requires; the other two are the latest releases. The manifest
  resolves GeometricIntegrators 0.20.0 and RungeKutta 0.7.2. Compat-only; nothing in `src/` or
  `test/` changes. The breaking changes of these
  releases do not reach this repository: it uses no symplectic Euler method, whose letters A and B
  swap in GeometricIntegrators 0.19 and GeometricIntegratorsBase 0.7, no projected method, whose
  parameter `R∞` GeometricIntegrators 0.20 computes from the tableau, and no `LinearWave`, whose
  state loses its boundary entries in GeometricProblems 0.10. The move to GeometricIntegrators
  0.21, above, raises these bounds again and removes SimpleSolvers.
- **Julia 1.12 becomes the floor** (`[compat] julia = "1.12"`, from 1.11), and the move to
  GeometricIntegrators 0.21, above, raises it to 1.13. A caller on Julia 1.11 can
  no longer install this version. The repository records no reason for 1.12. The Aqua
  persistent-tasks check in `test/quality/aqua.jl` lost its `tmax = 300` override, which existed
  because the wait for the precompile process to exit after the package has loaded exceeded
  Aqua's default of 30 s on 1.11.9. On 1.12.7 that wait finishes in under a second, and `tmax`
  bounds nothing else: the load phase itself is unbounded, so the default suffices on every
  supported Julia. Nothing else in the code or the tests changes.
- The test dependencies are in `test/Project.toml`, not in `[extras]` and `[targets]` of
  `Project.toml`. GeometricIntegrators and GeometricProblems, which are dependencies of the root,
  have no `[compat]` entry in `test/Project.toml`, so the root's bounds apply.
- `test/runtests.jl` holds only `@safetestset` files, in the groups `core` and `slow`. Its two
  inline testsets moved, with the same assertions, into `test/tableau_lists.jl` (one time step
  with every tableau list) and `test/common.jl` (the Poincaré invariants of `run_poincare`).
- `test/test_scripts.jl`, which held no test and which the suite never ran, moved unchanged to
  `scripts/test_scripts.jl`.
- CI runs the shared workflow of the other experiment and package repositories. The test matrix is
  Julia `min` (the `[compat] julia` floor, 1.13) and `1` on Linux, macOS and Windows, with `pre`
  and `nightly` as advisory jobs. Coverage is uploaded from the `1` Linux job only, and a test job
  saves the Julia cache only when it succeeds. The `lts` alias gives way to `min`, and the job names change with it, so the required checks of branch
  protection can be one fixed list across all repositories.
- CI runs on a push to `main` or `master`, on tags, on pull requests and on manual dispatch. It ran
  on every push to any branch, so a push to a topic branch without a pull request runs no CI.
- A new `Doctests - ubuntu-latest` job skips itself here, because the repository has no
  `docs/Project.toml`.
- The documentation workflow is `Documenter.yml`, formerly `Documentation.yaml`. The weave
  pipeline is unchanged; only the action versions move to the current majors. The comment in
  `docs/Makefile` names the new file.
