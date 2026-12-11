module GuidingCenter4dSRK

const Δt = 0.1
const nt = 10000

# The Poincaré invariants advect a few hundred trajectories per method instead of one, so they
# run over a correspondingly shorter time interval — at the same time step.
const nt_poincare = 1000

using GeometricIntegrators

# Guiding-centre dynamics in Cartesian coordinates (x₁, x₂, x₃, u): every spatial component of
# the one-form depends on u, so the problem lies outside the class of the SRK/DVRK
# integrators. The plot recipes are provided by the problem module itself.
using GeometricProblems.GuidingCenter4d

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
# The loop takes 400 points rather than the default 200. On the exact flow (Gauss(4),
# h = 0.05) the relative change of I₁ over t ∈ [0, 100] is the quadrature error alone:
# 9.5e-12, 5.3e-12, 2.5e-12 and 1.6e-12 for 100, 200, 400 and 800 points. The surface keeps
# the defaults, 351 points over t ∈ [0, 20], where the exact flow changes I₂ by 1.4e-12.
const PI_SPEC = (loop = GuidingCenter4d.f_loop,
    surface = GuidingCenter4d.f_surface,
    first = GuidingCenter4d.poincare_invariant_1st,
    second = GuidingCenter4d.poincare_invariant_2nd,
    nloop = 400)

run_list(args...; kwargs...) = SRK.run_list(PLOT_RECIPES, args...; kwargs...)
run_poincare(args...; kwargs...) = SRK.run_poincare(PI_SPEC, args...; kwargs...)

export run_list, run_poincare

end
