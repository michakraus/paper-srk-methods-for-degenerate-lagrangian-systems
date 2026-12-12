include("../docs/render_page.jl")
include("../src/massless-charged-particle-standard.jl")

for page in ("vprk-gauss", "vprk-lobatto-ab", "vprk-lobatto-ba", "vprk-radau", "firk", "srk")
    render_page("weave/massless-charged-particle-standard-$(page).jmd",
        "build/massless-charged-particle-standard", MasslessChargedParticleStandardSRK)
end
