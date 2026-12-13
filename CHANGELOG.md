# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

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
- The `[compat]` bounds are GeometricIntegrators `"0.20"`, GeometricIntegratorsBase `"0.7.2"`,
  GeometricProblems `"0.10.4"`, PoincareInvariants `"0.5.1"` and SimpleSolvers `"0.14.1"`. The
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
