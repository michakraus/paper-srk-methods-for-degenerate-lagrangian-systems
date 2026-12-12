include("../docs/render_page.jl")
include("../src/guiding-center-4d-boozer.jl")

for page in ("vprk-gauss", "vprk-lobatto-ab", "vprk-lobatto-ba", "vprk-radau", "firk", "srk")
    render_page("weave/guiding-center-4d-boozer-$(page).jmd",
        "build/guiding-center-4d-boozer", GuidingCenter4dBoozerSRK)
end
