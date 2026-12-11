module GuidingCenter4dBoozerSRK

const Δt = 0.1
const nt = 10000

# The Poincaré invariants advect a few hundred trajectories per method instead of one, so they
# run over a correspondingly shorter time interval — at the same time step.
const nt_poincare = 1000

using GeometricIntegrators

# Guiding-centre dynamics in Boozer-like coordinates (θ, ζ, ψ, ρ∥): the one-form depends on
# (ψ, ρ∥) only and its last two components vanish, the polarised form expected by the SRK/DVRK
# integrators. The plot recipes are provided by the problem module itself.
using GeometricProblems.GuidingCenter4dBoozer

import SrkMethodsForDegenerateLagrangianSystems as SRK
using SrkMethodsForDegenerateLagrangianSystems: tableaus_vprk_glrk,
                                                tableaus_vprk_lobatto_IIIA_IIIB,
                                                tableaus_vprk_lobatto_IIIB_IIIA,
                                                tableaus_vprk_radau, tableaus_srk_glrk,
                                                tableaus_firk_glrk

const PLOT_RECIPES = (solution = plot_solution,
    phase_portrait = plot_phase_portrait,
    traces = plot_traces)

# Phase space parameterisations and invariant constructors, all supplied by GeometricProblems:
# `f_loop`/`f_surface` are the curve and the surface the invariants are taken over,
# `poincare_invariant_1st`/`_2nd` build them over the problem's one- and two-form.
#
# The defaults suffice here. On the exact flow (Gauss(4), h = 0.05) the relative change over
# t ∈ [0, 100] is at most 8e-14 for I₁ with 100 to 400 loop points, and at most 3.5e-13 for I₂
# with 91 to 351 surface points.
const PI_SPEC = (loop = GuidingCenter4dBoozer.f_loop,
    surface = GuidingCenter4dBoozer.f_surface,
    first = GuidingCenter4dBoozer.poincare_invariant_1st,
    second = GuidingCenter4dBoozer.poincare_invariant_2nd)

run_list(args...; kwargs...) = SRK.run_list(PLOT_RECIPES, args...; kwargs...)
run_poincare(args...; kwargs...) = SRK.run_poincare(PI_SPEC, args...; kwargs...)

export run_list, run_poincare

end
