include("../docs/render_page.jl")
include("../src/lotka-volterra-2d-singular.jl")

for page in ("vprk-gauss", "vprk-lobatto-ab", "vprk-lobatto-ba", "vprk-radau", "firk", "srk")
    render_page("weave/lotka-volterra-2d-singular-$(page).jmd",
        "build/lotka-volterra-2d-singular", LotkaVolterra2dSingularSRK)
end
