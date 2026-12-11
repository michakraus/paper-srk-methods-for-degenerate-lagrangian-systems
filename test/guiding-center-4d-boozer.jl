using Test
using GeometricIntegrators
import SrkMethodsForDegenerateLagrangianSystems as SRK

include(joinpath(@__DIR__, "..", "src", "guiding-center-4d-boozer.jl"))

using .GuidingCenter4dBoozerSRK: PI_SPEC, Δt
using GeometricProblems.GuidingCenter4dBoozer: iodeproblem, ϑ

# The wiring of the Boozer guiding-centre module: that its problem runs under an SRK method, whose
# momenta then satisfy the constraint p = ϑ(q) exactly, and that its `PI_SPEC` keeps the default
# counts. The physics is asserted upstream, in the GeometricProblems test suite.

const NT_TEST = 3
const iode = iodeproblem(; timestep = Δt, timespan = (0.0, NT_TEST * Δt))

@testset "PI_SPEC keeps the default counts" begin
    @test !haskey(PI_SPEC, :nloop)
    @test !haskey(PI_SPEC, :nsurface)
    @test !haskey(PI_SPEC, :t_2nd)
end

@testset "Integration" begin
    sol, last_good, err = SRK.integrate_partial(iode, DVRK(Gauss(1)))
    @test err === nothing
    @test last_good == NT_TEST
    @test sol.q[end] != sol.q[begin]
    params = parameters(iode)
    @test isapprox(collect(sol.p[end]), ϑ(0.0, collect(sol.q[end]), params);
        atol = 8 * eps(), rtol = 8 * eps())
end

@testset "Poincaré invariants" begin
    mktempdir() do dir
        redirect_stdout(devnull) do
            GuidingCenter4dBoozerSRK.run_poincare(
                iode, :test, ((DVRK(Gauss(1)), "srk1"),), dir;
                nloop = 16, nsurface = 45)
        end
        @test isfile(joinpath(dir, "srk1_poincare_1st.png"))
        @test isfile(joinpath(dir, "srk1_poincare_2nd.png"))
    end
end
