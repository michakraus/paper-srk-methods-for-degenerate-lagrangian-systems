include("../docs/render_page.jl")
include("../src/guiding-center-4d.jl")

for page in ("vprk-gauss", "vprk-lobatto-ab", "vprk-lobatto-ba", "vprk-radau", "firk", "srk")
    render_page("weave/guiding-center-4d-$(page).jmd",
        "build/guiding-center-4d", GuidingCenter4dSRK)
end
