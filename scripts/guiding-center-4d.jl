# Convergence orders, conservation and Poincaré invariant defects of the SRK, VPRK and FIRK methods
# on the two 4d guiding-centre problems of GeometricProblems: Cartesian coordinates, whose one-form
# is not polarised and lies outside the class of the SRK methods, and Boozer-like coordinates,
# whose one-form is polarised and lies inside it.
#
#     julia --threads=auto --project scripts/guiding-center-4d.jl [--results-dir results]
#
# For every method and problem, at the time steps `STEPS`:
#
#   - the error |q(T) - q_ref(T)| at T = `T_ORDER` against the explicit ODE form integrated with
#     Gauss(8) at h = 1e-3, and its order log(e(hᵢ) / e(hᵢ₊₁)) / log(hᵢ / hᵢ₊₁),
#   - the maximum relative error of the energy H and of the toroidal momentum Pζ, and the
#     constraint residual ‖p - ϑ(q)‖∞, over [0, T_ORDER],
#   - the maximum relative change of the first and the second Poincaré invariant over [0, T_PI],
#     with the loop and surface counts of the problem's `PI_SPEC`, at the time steps `PI_STEPS`.
#
# Writes `guiding-center-4d.csv` into the results directory and prints one Markdown table.
# The methods run on all threads, one method and problem per task.

include(joinpath(@__DIR__, "..", "src", "guiding-center-4d.jl"))
include(joinpath(@__DIR__, "..", "src", "guiding-center-4d-boozer.jl"))

using GeometricIntegrators
using GeometricProblems
using Printf

import SrkMethodsForDegenerateLagrangianSystems as SRK

SRK.quiet_solver_warnings!()

# The large steps give the methods of high order a range above round-off: SRK(3) on the Boozer
# problem reaches 3e-13 already at h = 0.4, and 1e-12 at h = 0.625.
const STEPS = (2.5, 1.25, 0.625, 0.4, 0.2, 0.1, 0.05, 0.025)
const PI_STEPS = (0.1, 0.05)
const T_ORDER = 10.0
const T_PI = 10.0

const PROBLEMS = (
    (label = "cartesian", P = GeometricProblems.GuidingCenter4d,
        spec = GuidingCenter4dSRK.PI_SPEC),
    (label = "boozer", P = GeometricProblems.GuidingCenter4dBoozer,
        spec = GuidingCenter4dBoozerSRK.PI_SPEC)
)

const METHODS = (
    [("SRK($s)", DVRK(Gauss(s))) for s in 1:3]...,
    [("FIRK($s)", Gauss(s)) for s in 1:3]...,
    [("VPRK Gauss($s)", VPRKGauss(s)) for s in 1:3]...,
    [("VPRK Lobatto IIIA-IIIB($s)", VPRKLobattoIIIAIIIB(s)) for s in 2:3]...,
    [("VPRK Lobatto IIIB-IIIA($s)", VPRKLobattoIIIBIIIA(s)) for s in 2:3]...,
    [("VPRK Radau IIA($s)", VPRKRadauIIA(s)) for s in 2:3]...
)

relmax(x) = maximum(abs, (x .- x[begin]) ./ x[begin])
order(e, hs) = [log(e[i] / e[i + 1]) / log(hs[i] / hs[i + 1]) for i in 1:(length(e) - 1)]

function reference(P)
    collect(integrate(P.odeproblem(timestep = 1e-3, timespan = (0.0, T_ORDER)), Gauss(8)).q[end])
end

function diagnostics(P, method, h, qref)
    prob = P.iodeproblem(timestep = h, timespan = (0.0, T_ORDER))
    sol, last_good, err = SRK.integrate_partial(prob, method)
    err === nothing || return (error = NaN, energy = NaN, momentum = NaN, constraint = NaN)

    params = parameters(prob)
    qs = [collect(sol.q[n]) for n in 0:last_good]
    ps = [collect(sol.p[n]) for n in 0:last_good]
    H = [P.hamiltonian(0.0, q, params) for q in qs]
    Pζ = [P.toroidal_momentum(0.0, q, params) for q in qs]
    C = maximum(maximum(abs, p .- P.ϑ(0.0, q, params)) for (q, p) in zip(qs, ps))

    (error = maximum(abs, qs[end] .- qref), energy = relmax(H), momentum = relmax(Pζ),
        constraint = C)
end

function pi_defect(P, method, h, pinv, init)
    prob = P.iodeproblem(timestep = h, timespan = (0.0, T_PI))
    result = SRK.invariant_error(pinv, prob, method, init)
    result === nothing && return NaN
    _, Is, last_good, nt = result
    last_good == nt ? relmax(Is) : NaN
end

function run(pr, (name, method), qref)
    d = [diagnostics(pr.P, method, h, qref) for h in STEPS]
    pi1 = pr.spec.first(get(pr.spec, :nloop, SRK.NLOOP))
    pi2 = pr.spec.second(get(pr.spec, :nsurface, SRK.NSURFACE))
    I1 = [pi_defect(pr.P, method, h, pi1, pr.spec.loop) for h in PI_STEPS]
    I2 = [pi_defect(pr.P, method, h, pi2, pr.spec.surface) for h in PI_STEPS]
    (problem = pr.label, method = name, d = d, I1 = I1, I2 = I2)
end

function main(results_dir)
    qrefs = Dict(pr.label => reference(pr.P) for pr in PROBLEMS)
    tasks = [(pr, m) for pr in PROBLEMS for m in METHODS]
    rows = Vector{Any}(undef, length(tasks))
    Threads.@threads for i in eachindex(tasks)
        pr, m = tasks[i]
        rows[i] = run(pr, m, qrefs[pr.label])
    end

    mkpath(results_dir)
    open(joinpath(results_dir, "guiding-center-4d.csv"), "w") do io
        println(io, "problem,method,h,error,energy,momentum,constraint,I1,I2")
        for r in rows, (i, h) in enumerate(STEPS)

            d = r.d[i]
            j = findfirst(==(h), PI_STEPS)
            I1 = j === nothing ? NaN : r.I1[j]
            I2 = j === nothing ? NaN : r.I2[j]
            println(io,
                join(
                    (r.problem, r.method, h, d.error, d.energy,
                        d.momentum, d.constraint, I1, I2), ","))
        end
    end

    # The error and its orders over all of `STEPS`; the conservation columns at h = 0.1, and the
    # invariant defects at h = 0.1 with their order between the two `PI_STEPS`.
    k = findfirst(==(0.1), STEPS)
    println("| problem | method | errors h=$(join(STEPS, ", ")) | orders | ΔH | ΔPζ | ‖p-ϑ(q)‖∞ | ΔI₁ | order | ΔI₂ | order |")
    println("|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|")
    for r in rows
        e = getfield.(r.d, :error)
        @printf("| %s | %s | %s | %s | %.2e | %.2e | %.2e | %.2e | %.2f | %.2e | %.2f |\n",
            r.problem, r.method, join((@sprintf("%.1e", x) for x in e), ", "),
            join((@sprintf("%.2f", o) for o in order(e, STEPS)), ", "),
            r.d[k].energy, r.d[k].momentum, r.d[k].constraint,
            r.I1[1], order(r.I1, PI_STEPS)[1], r.I2[1], order(r.I2, PI_STEPS)[1])
    end
end

let i = findfirst(==("--results-dir"), ARGS)
    main(i === nothing ? "results" : ARGS[i + 1])
end
