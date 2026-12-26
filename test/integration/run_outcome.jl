using Test
using Logging
using GeometricIntegrators
import GeometricProblems
import SrkMethodsForDegenerateLagrangianSystems as SRK

const ReturnCode = SRK.ReturnCode

# `ReturnCode` is bound through a package in the `[deps]` of this package, not through a binding
# of another package.
@testset "ReturnCode comes from a direct dependency" begin
    owner = parentmodule(ReturnCode)
    @test Base.identify_package(SRK, string(nameof(owner))) == Base.PkgId(owner)
end

# The problem of the module `M` over `nt` steps of the module's own time step.
problem(M, nt) = M.iodeproblem(; timestep = M.Δt, timespan = (0, nt * M.Δt))
symmetric(nt) = problem(GeometricProblems.LotkaVolterra2dSymmetric, nt)
singular(nt) = problem(GeometricProblems.LotkaVolterra2dSingular, nt)

# One Newton iteration at `f_abstol = 0` does not meet `f_reltol = 1E-14`: every step of the run
# ends with `MAXITERS`, is copied, and the run goes on.
const CAPPED = (max_iterations = 1, f_abstol = 0.0)

# The messages of a run, recorded by a `TestLogger`, from the module `GeometricIntegratorsBase`.
function gib_records(logger)
    filter(r -> nameof(r._module) == :GeometricIntegratorsBase, logger.logs)
end

@testset "A diverging run ends early with Unstable" begin
    sol, last_good, err = SRK.integrate_partial(symmetric(100), CMDVI())

    @test 0 < last_good < 100
    @test err == ReturnCode.Unstable
    @test all(n -> all(isfinite, sol.q[n]) && all(isfinite, sol.p[n]), 0:last_good)
    @test all(n -> sol.q[n] == sol.q[last_good] && sol.p[n] == sol.p[last_good],
        (last_good + 1):100)
end

@testset "A copied state with a NaN is not good" begin
    # A harmonic oscillator whose velocity field is NaN from t = 0.25 on. RK4 has no solver, so
    # its step is copied and the run ends on the NaN in the state of the copied step.
    v!(v, t, q, p, params) = (v[1] = t ≥ 0.25 ? NaN : p[1]; nothing)
    f!(f, t, q, p, params) = (f[1] = -q[1]; nothing)
    prob = PODEProblem(v!, f!, (0.0, 1.0), 0.1, [1.0], [0.0])

    sol, last_good, err = SRK.integrate_partial(prob, RK4())

    @test err == ReturnCode.Unstable
    @test last_good ≥ 1
    @test last_good == sol.stats.naccept - 1
    @test all(n -> all(isfinite, sol.q[n]) && all(isfinite, sol.p[n]), 0:10)
    @test all(n -> sol.q[n] == sol.q[last_good] && sol.p[n] == sol.p[last_good],
        (last_good + 1):10)
end

@testset "A NaN in a variable other than q and p is not good" begin
    # The run of `VPRKGauss(1)` on the symmetric problem at a time step of 0.1 ends on a copied
    # state whose `NaN` is in `ṗ`, a variable that the padding leaves as it is.
    M = GeometricProblems.LotkaVolterra2dSymmetric
    prob = M.iodeproblem(; timestep = 0.1, timespan = (0, 10.0))
    sol, last_good, err = SRK.integrate_partial(prob, VPRKGauss(1))
    n = sol.stats.naccept

    @test err == ReturnCode.Unstable
    @test any(isnan, sol[:ṗ][n])
    @test last_good == n - 1
    @test all(n -> all(isfinite, sol.q[n]) && all(isfinite, sol.p[n]), 0:100)
end

@testset "A failure at the first step leaves no good step" begin
    # The initial state holds a `NaN`, so the solve of the first step is not finite: the step is
    # not copied, and no good step follows the initial state.
    M = GeometricProblems.LotkaVolterra2dSingular
    prob = M.iodeproblem([NaN, NaN]; timestep = M.Δt, timespan = (0, 5 * M.Δt))

    sol, last_good, err = SRK.integrate_partial(prob, VPRKGauss(2))

    @test err == ReturnCode.Unstable
    @test last_good == 0
    @test sol.stats.naccept == 0
    @test all(n -> isequal(sol.q[n], sol.q[0]) && isequal(sol.p[n], sol.p[0]), 1:5)
end

@testset "An exception out of a step is caught" begin
    # The velocity field throws from t = 0.25 on, which the stages of RK4 reach first in step 3
    # (from t = 0.2) and in no earlier step (the last stage of step 2 is at t = 0.2).
    v!(v, t, q, p, params) = (v[1] = t ≥ 0.25 ? log(-1.0) : p[1]; nothing)
    f!(f, t, q, p, params) = (f[1] = -q[1]; nothing)
    prob = PODEProblem(v!, f!, (0.0, 1.0), 0.1, [1.0], [0.0])

    sol, last_good, err = SRK.integrate_partial(prob, RK4())

    @test err isa DomainError
    @test last_good == 2
    @test all(n -> sol.q[n] == sol.q[2] && sol.p[n] == sol.p[2], 3:10)
    @test sol.q[2] != sol.q[0]
end

@testset "A run whose solves do not converge is a failure with MaxIters" begin
    sol, last_good, err = SRK.integrate_partial(singular(5), VPRKGauss(2); CAPPED...)

    @test last_good == 5
    @test err == ReturnCode.MaxIters
    @test sol.stats.nnonlinconvfail == 5
end

@testset "A converged run has no error" begin
    sol, last_good, err = SRK.integrate_partial(singular(5), VPRKGauss(2))

    @test err === nothing
    @test last_good == 5
    @test sol.retcode == ReturnCode.Success

    # The problems of `test/guiding-center-4d.jl` and `test/guiding-center-4d-boozer.jl`, at the
    # time step of their modules in `src/`, over 3 steps.
    @testset "$(nameof(M))" for M in (GeometricProblems.GuidingCenter4d,
        GeometricProblems.GuidingCenter4dBoozer)
        iode = M.iodeproblem(; timestep = 0.1, timespan = (0.0, 0.3))
        sol, last_good, err = SRK.integrate_partial(iode, DVRK(Gauss(1)))

        @test err === nothing
        @test last_good == 3
        @test sol.retcode == ReturnCode.Success
    end
end

@testset "A removed keyword is refused, not caught" begin
    # GeometricIntegratorsBase's own refusal of the key, which names the release that removed it.
    refused = r"^ArgumentError: verbosity is a \w+ option, removed in GeometricIntegratorsBase 0\.8;"
    @test_throws refused SRK.integrate_partial(singular(5), VPRKGauss(2); verbosity = 0)
end

@testset "The two forms of the page line" begin
    @test SRK.outcome_message(63, 100, ReturnCode.Unstable, 1) ==
          "Simulation crashed after 63 of 100 time steps: solver error – Unstable."
    @test SRK.outcome_message(5, 5, ReturnCode.MaxIters, 5) ==
          "Simulation completed all 5 time steps, but the nonlinear solver failed in " *
          "5 of them: MaxIters."
    @test SRK.outcome_message(3, 5, DomainError(-1.0), 0) ==
          "Simulation crashed after 3 of 5 time steps: domain error."
    @test SRK.outcome_message(3, 5, ErrorException("x"), 0) ==
          "Simulation crashed after 3 of 5 time steps: ErrorException."
end

@testset "The page line of a run" begin
    # The bold lines that `run_integrator` writes to `stdout`, and the messages of its own module
    # at `Warn` and above. `recipes = nothing` fails the three problem-specific plots, which
    # `run_integrator` reports in bold lines of their own and does not propagate.
    function page(iode, method; options...)
        logger = Test.TestLogger(; min_level = Logging.Warn)
        out = mktempdir() do dir
            mktemp() do path, io
                with_logger(logger) do
                    redirect_stdout(io) do
                        SRK.run_integrator(iode, method, nothing, dir, "", ""; options...)
                    end
                end
                close(io)
                read(path, String)
            end
        end
        lines = [m.captures[1] for m in eachmatch(r"\*\*(Simulation [^*]*)\*\*", out)]
        ours = filter(r -> r._module === SRK, logger.logs)
        warns = filter(startswith("Simulation"), [string(r.message) for r in ours])
        (lines, warns)
    end

    # The step of the crash is the one that `integrate_partial` reports for the same run.
    _, last_good, _ = SRK.integrate_partial(symmetric(100), CMDVI())
    crashed = "Simulation crashed after $(last_good) of 100 time steps: solver error – Unstable."
    lines, warns = page(symmetric(100), CMDVI())
    @test lines == [crashed]
    @test warns == lines

    completed = "Simulation completed all 5 time steps, but the nonlinear solver failed in 5 " *
                "of them: MaxIters."
    lines, warns = page(singular(5), VPRKGauss(2); CAPPED...)
    @test lines == [completed]
    @test warns == lines

    lines, warns = page(singular(5), VPRKGauss(2))
    @test isempty(lines)
    @test isempty(warns)
end

@testset "The filter drops GeometricIntegratorsBase's warnings, and they exist" begin
    @test :GeometricIntegratorsBase ∈ SRK.QUIET_LOG_MODULES

    bare = Test.TestLogger()
    with_logger(bare) do
        SRK.integrate_partial(singular(5), VPRKGauss(2); CAPPED...)
    end
    nbare = length(gib_records(bare))
    @test nbare ≥ 1

    inner = Test.TestLogger()
    count₀ = SRK.QUIET_LOG_COUNT[]
    with_logger(SRK.QuietLogger(inner)) do
        SRK.integrate_partial(singular(5), VPRKGauss(2); CAPPED...)
    end
    @test isempty(gib_records(inner))
    @test SRK.QUIET_LOG_COUNT[] - count₀ == nbare

    # `quiet_solver_warnings!` installs the filter over the logger that was global before.
    previous = global_logger()
    try
        SRK.quiet_solver_warnings!()
        @test global_logger() isa SRK.QuietLogger
        @test global_logger().parent === previous
    finally
        global_logger(previous)
    end
end
