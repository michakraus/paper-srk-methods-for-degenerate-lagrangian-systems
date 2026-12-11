using Test
using GeometricIntegrators
import SrkMethodsForDegenerateLagrangianSystems as SRK

include(joinpath(@__DIR__, "..", "src", "guiding-center-4d.jl"))

using .GuidingCenter4dSRK: PI_SPEC, Δt
using GeometricProblems.GuidingCenter4d: iodeproblem

# The wiring of the Cartesian guiding-centre module: that its problem runs under an SRK method, that
# its calibrated loop count reaches `run_poincare` through `PI_SPEC`, and that a count the spec does
# not name keeps the default. The physics is asserted upstream, in the GeometricProblems test suite.

const NT_TEST = 3
const iode = iodeproblem(; timestep = Δt, timespan = (0.0, NT_TEST * Δt))

@testset "PI_SPEC carries the calibrated loop count" begin
    @test PI_SPEC.nloop == 400
    @test PI_SPEC.nloop != SRK.NLOOP
    @test get(PI_SPEC, :nsurface, SRK.NSURFACE) == SRK.NSURFACE
    @test get(PI_SPEC, :t_2nd, SRK.T_POINCARE_2ND) == SRK.T_POINCARE_2ND
end

@testset "Integration" begin
    sol, last_good, err = SRK.integrate_partial(iode, DVRK(Gauss(1)))
    @test err === nothing
    @test last_good == NT_TEST
    @test sol.q[end] != sol.q[begin]
end

@testset "Poincaré invariants" begin
    # Counts given through the spec, not as keywords: this is the path the calibrated `nloop` of
    # `PI_SPEC` takes. 45 = 9·10/2 is a Padua number.
    spec = merge(PI_SPEC, (nloop = 16, nsurface = 45))

    mktempdir() do dir
        redirect_stdout(devnull) do
            SRK.run_poincare(spec, iode, :test, ((VPRKGauss(2), "gauss2"),), dir)
        end
        @test isfile(joinpath(dir, "gauss2_poincare_1st.png"))
        @test isfile(joinpath(dir, "gauss2_poincare_2nd.png"))
    end
end
