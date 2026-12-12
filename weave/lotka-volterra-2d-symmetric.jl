include("../docs/render_page.jl")
include("../src/lotka-volterra-2d-symmetric.jl")

for page in ("vprk-gauss", "vprk-lobatto-ab", "vprk-lobatto-ba", "vprk-radau", "firk", "srk")
    render_page("weave/lotka-volterra-2d-symmetric-$(page).jmd",
        "build/lotka-volterra-2d-symmetric", LotkaVolterra2dSymmetricSRK)
end
