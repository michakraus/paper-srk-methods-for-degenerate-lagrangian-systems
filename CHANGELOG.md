# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- `test/quality/aqua.jl` runs the Aqua checks. The stale-dependency check is `@test_broken`,
  issue #1: Documenter and Weave are in `[deps]`, and nothing under `src/` loads them.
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

- The `[compat]` bounds are GeometricIntegrators `"0.20"`, GeometricIntegratorsBase `"0.7.2"`,
  GeometricProblems `"0.10"`, PoincareInvariants `"0.5.1"` and SimpleSolvers `"0.14.1"`. The
  floors of PoincareInvariants and SimpleSolvers are the releases that take GeometricBase 0.15,
  which declares its stubs public and requires Julia 1.11; GeometricIntegratorsBase 0.7.2 is the
  release GeometricIntegrators 0.20 requires; the other two are the latest releases. The manifest
  resolves GeometricIntegrators 0.20.0 and RungeKutta 0.7.2. Compat-only; nothing in `src/` or
  `test/` changes. The breaking changes of these
  releases do not reach this repository: it uses no symplectic Euler method, whose letters A and B
  swap in GeometricIntegrators 0.19 and GeometricIntegratorsBase 0.7, no projected method, whose
  parameter `R∞` GeometricIntegrators 0.20 computes from the tableau, and no `LinearWave`, whose
  state loses its boundary entries in GeometricProblems 0.10. GeometricIntegratorsBase 0.7 still
  merges `f_stall_window = 50` from `default_options` into the options of `integrate_partial`;
  the comment in `src/common.jl` cites the line of that merge, which moves to
  `src/integrator.jl:46`.
- **Julia 1.12 is the floor** (`[compat] julia = "1.12"`, from 1.11). A caller on Julia 1.11 can
  no longer install this version. The repository records no reason for 1.12. The Aqua
  persistent-tasks check in `test/quality/aqua.jl` lost its `tmax = 300` override, which existed
  because the wait for the precompile process to exit after the package has loaded exceeded
  Aqua's default of 30 s on 1.11.9. On 1.12.7 that wait finishes in under a second, and `tmax`
  bounds nothing else: the load phase itself is unbounded, so the default suffices on every
  supported Julia. Nothing else in the code or the tests changes.
- The Weave floor rises to `"0.10.11"`: up to 0.10.10 it caps Highlights at 0.4, and so
  DocStringExtensions at 0.8, while GeometricProblems 0.9.1 needs DocStringExtensions 0.9 through
  EulerLagrange 0.5.2 and Symbolics 7. Compat-only; no behaviour changes.
- The test dependencies are in `test/Project.toml`, not in `[extras]` and `[targets]` of
  `Project.toml`. GeometricIntegrators and GeometricProblems, which are dependencies of the root,
  have no `[compat]` entry in `test/Project.toml`, so the root's bounds apply.
- `test/runtests.jl` holds only a `core` group of `@safetestset` files. Its two inline testsets
  moved, with the same assertions, into `test/tableau_lists.jl` (one time step with every
  tableau list) and `test/common.jl` (the Poincaré invariants of `run_poincare`).
- `test/test_scripts.jl`, which held no test and which the suite never ran, moved unchanged to
  `scripts/test_scripts.jl`.
- CI runs the shared workflow of the other experiment and package repositories. The test matrix is
  Julia `min` (the `[compat] julia` floor, 1.12) and `1` on Linux, macOS and Windows, with `pre`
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
