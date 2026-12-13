# The numerical experiments of the paper "Symplectic Runge-Kutta Methods for Certain Degenerate
# Lagrangian Systems": the long-time behaviour of energy and constraint, the conservation of the
# first and second Poincaré invariant, and the order of convergence, each for the Lotka-Volterra
# model and the massless charged particle, in a gauge inside the class of the paper (one component
# of the one-form vanishes) and in one outside it.
#
#     julia --project scripts/paper.jl [convergence] [long] [poincare] [--runs-dir runs]
#         [--results-dir results] [--quick]
#
# With no part named it runs all three. `runs/` receives one CSV file per experiment, `results/` the
# figures (PDF). `--quick` shortens the long-time and Poincaré intervals, the sample counts and the
# list of step sizes, to check the wiring in a minute; its numbers mean nothing.

using CairoMakie
using DelimitedFiles
using GeometricIntegrators
using GeometricProblems
using Printf

import SrkMethodsForDegenerateLagrangianSystems as SRK

function option(name, default)
    i = findfirst(==(name), ARGS)
    i === nothing ? default : ARGS[i + 1]
end

const RUNS_DIR = option("--runs-dir", "runs")
const RESULTS_DIR = option("--results-dir", "results")
const QUICK = "--quick" in ARGS

mkpath(RUNS_DIR)
mkpath(RESULTS_DIR)

SRK.quiet_solver_warnings!()

# The five problems: (label, GeometricProblems module, in the class of the paper).
const PROBLEMS = (
    (label = "lv_singular", P = GeometricProblems.LotkaVolterra2dSingular, inclass = true),
    (label = "lv_standard", P = GeometricProblems.LotkaVolterra2d, inclass = false),
    (label = "lv_symmetric",
        P = GeometricProblems.LotkaVolterra2dSymmetric, inclass = false),
    (label = "mcp_singular",
        P = GeometricProblems.MasslessChargedParticleSingular, inclass = true),
    (label = "mcp_standard",
        P = GeometricProblems.MasslessChargedParticle, inclass = false)
)

const STAGES = 1:3
methods_srk(s) = DVRK(Gauss(s))
methods_vprk(s) = VPRKGauss(s)
const FAMILIES = (("srk", methods_srk), ("vprk", methods_vprk))

const Δt = 0.1
const NT_LONG = QUICK ? 200 : 100_000
const NT_POINCARE = QUICK ? 20 : 1000
const T_2ND = QUICK ? 1.0 : SRK.T_POINCARE_2ND
# The loop of the charged particle deforms so much by t = 100 that the Fourier quadrature of I₁
# with SRK.NLOOP = 200 points limits the error to 8e-6 for every method; with 800 points the SRK
# methods in the singular gauge reach 1e-14.
const NLOOP = QUICK ? 16 : 800
const NSURFACE = QUICK ? 45 : SRK.NSURFACE

function onefrom(prob, q)
    p = zero(q)
    equation(prob).ϑ(p, 0.0, q, zero(q), parameters(prob))
    p
end

relerr(x) = abs.((x .- x[begin]) ./ x[begin])

function writecsv(file, header, rows)
    open(joinpath(RUNS_DIR, file), "w") do io
        println(io, join(header, ","))
        for r in rows
            println(io, join(r, ","))
        end
    end
end

# ---------------------------------------------------------------------------------------------
# Long-time behaviour: relative energy error and constraint violation |p - ϑ(q)| over NT_LONG
# steps. The figure shows the energy error of the SRK methods in each gauge.

function long_time()
    rows = []
    for pr in PROBLEMS, (family, method) in FAMILIES, s in STAGES
        prob = pr.P.iodeproblem(timestep = Δt, timespan = (0.0, Δt * NT_LONG))
        par = parameters(prob)
        time = @elapsed sol, lg, err = SRK.integrate_partial(prob, method(s))
        ts = [sol.t[n] for n in 0:lg]
        H = relerr([pr.P.hamiltonian(0.0, sol.q[n], par) for n in 0:lg])
        ϕ = [maximum(abs, sol.p[n] .- onefrom(prob, sol.q[n])) for n in 0:lg]
        writedlm(joinpath(RUNS_DIR, "energy_$(pr.label)_$(family)$(s).csv"),
            hcat(ts[1:10:end], H[1:10:end], ϕ[1:10:end]), ',')
        push!(rows, (pr.label, family, s, lg, NT_LONG, maximum(H),
            maximum(ϕ), round(time; digits = 1)))
        @printf("%-13s %-5s s=%d  steps %6d/%d  energy %.2e  constraint %.2e  (%.1f s)\n",
            pr.label, family, s, lg, NT_LONG, maximum(H), maximum(ϕ), time)
        flush(stdout)
    end
    writecsv("long_time.csv",
        ("problem", "family", "stages", "steps", "nt",
            "energy_error", "constraint_error", "seconds"), rows)
end

function plot_long_time()
    for pr in PROBLEMS
        fig = Figure(size = (700, 420))
        ax = Axis(fig[1, 1]; xlabel = "t", ylabel = "relative energy error", yscale = log10)
        for s in STAGES
            d = readdlm(joinpath(RUNS_DIR, "energy_$(pr.label)_srk$(s).csv"), ',')
            keep = d[:, 2] .> 0
            lines!(ax, d[keep, 1], d[keep, 2]; label = "s = $s")
        end
        axislegend(ax; position = :rb)
        save(joinpath(RESULTS_DIR, "energy_$(pr.label).pdf"), fig)
    end
end

# ---------------------------------------------------------------------------------------------
# Poincaré invariants: relative error of I₁ over t ∈ [0, Δt·NT_POINCARE] and of I₂ over
# t ∈ [0, T_2ND], for every method and problem.

function spec(P)
    (loop = P.f_loop, surface = P.f_surface, first = P.poincare_invariant_1st,
        second = P.poincare_invariant_2nd)
end

function poincare()
    rows = []
    for pr in PROBLEMS
        sp = spec(pr.P)
        prob = pr.P.iodeproblem(timestep = Δt, timespan = (0.0, Δt * NT_POINCARE))
        invariants = (("I1", sp.first(NLOOP), sp.loop, nothing),
            ("I2", sp.second(NSURFACE), sp.surface, T_2ND))
        for (family, method) in FAMILIES, s in STAGES,
            (name, pinv, init, horizon) in invariants
            time = @elapsed result = SRK.invariant_error(pinv, SRK._horizon(prob, horizon), method(s), init)
            if result === nothing
                push!(rows, (pr.label, family, s, name, 0, NaN, NaN))
                continue
            end
            ts, Is, lg, _ = result
            e = relerr(Is)
            writedlm(joinpath(RUNS_DIR, "poincare_$(name)_$(pr.label)_$(family)$(s).csv"), hcat(ts, e), ',')
            push!(rows, (pr.label, family, s, name, lg, ts[end], maximum(e)))
            @printf("%-13s %-5s s=%d  %s  steps %5d  t=%6.1f  max rel. error %.2e  (%.1f s)\n",
                pr.label, family, s, name, lg, ts[end], maximum(e), time)
            flush(stdout)
            GC.gc()
        end
    end
    writecsv("poincare.csv",
        ("problem", "family", "stages", "invariant",
            "steps", "t_end", "max_relative_error"),
        rows)
end

function plot_poincare()
    for pr in PROBLEMS, name in ("I1", "I2")

        fig = Figure(size = (700, 420))
        ax = Axis(fig[1, 1]; xlabel = "t",
            ylabel = "relative error of $(name[1])$(name[2] == '1' ? '₁' : '₂')",
            yscale = log10)
        for (family, _) in FAMILIES, s in STAGES

            file = joinpath(RUNS_DIR, "poincare_$(name)_$(pr.label)_$(family)$(s).csv")
            isfile(file) || continue
            d = readdlm(file, ',')
            keep = d[:, 2] .> 0
            lines!(ax, d[keep, 1], d[keep, 2]; label = "$(uppercase(family)) s = $s",
                linestyle = family == "srk" ? :solid : :dash)
        end
        axislegend(ax; position = :rb, nbanks = 2)
        save(joinpath(RESULTS_DIR, "poincare_$(name)_$(pr.label).pdf"), fig)
    end
end

# ---------------------------------------------------------------------------------------------
# Order of convergence: error at t = 10 against a reference from the explicit ODE form of the same
# problem, integrated with the 8-stage Gauss method at Δt = 1e-3, which is independent of the
# gauge and of the method under test. The order is the least-squares slope of log(error) against
# log(Δt) over the step sizes.

const T_CONV = 10.0
const DTS = QUICK ? [0.2, 0.1] : [0.2, 0.1, 0.05, 0.025, 0.0125]
const ROUNDOFF = 1e-12

function reference(P)
    ode = P.odeproblem(timestep = 1e-3, timespan = (0.0, T_CONV))
    sol = integrate(ode, Gauss(8))
    sol.q[end]
end

function convergence()
    rows = []
    for pr in PROBLEMS
        qref = reference(pr.P)
        for s in STAGES
            errs = map(DTS) do h
                prob = pr.P.iodeproblem(timestep = h, timespan = (0.0, T_CONV))
                sol, _, err = SRK.integrate_partial(prob, methods_srk(s))
                err === nothing || return NaN
                maximum(abs, sol.q[end] .- qref)
            end
            # Errors at the round-off floor carry no order; they are left out of the fit.
            fit = errs .> ROUNDOFF
            x = log.(DTS[fit])
            y = log.(errs[fit])
            slope = sum((x .- sum(x) / length(x)) .* (y .- sum(y) / length(y))) /
                    sum((x .- sum(x) / length(x)) .^ 2)
            push!(rows, (pr.label, s, slope, errs...))
            @printf("%-13s s=%d  order %.2f  errors %s\n", pr.label, s, slope,
                join((@sprintf("%.2e", e) for e in errs), " "))
            flush(stdout)
        end
    end
    writecsv(
        "convergence.csv", (
            "problem", "stages", "order", ("error_dt=$h" for h in DTS)...), rows)
end

# Every argument that is neither an option nor the value of one names a part. A misspelt part or
# option stops the script, where it would otherwise run all three parts for hours.
const ALL_PARTS = ("convergence", "long", "poincare")
const VALUED = ("--runs-dir", "--results-dir")
const PARTS = [a
               for (i, a) in enumerate(ARGS)
               if a != "--quick" && a ∉ VALUED && (i == 1 || ARGS[i - 1] ∉ VALUED)]
for p in PARTS
    p in ALL_PARTS || error("unknown argument $p; the parts are $(join(ALL_PARTS, ", "))")
end
const RUN = isempty(PARTS) ? ALL_PARTS : Tuple(PARTS)

"convergence" in RUN && convergence()
"long" in RUN && (long_time(); plot_long_time())
"poincare" in RUN && (poincare(); plot_poincare())
