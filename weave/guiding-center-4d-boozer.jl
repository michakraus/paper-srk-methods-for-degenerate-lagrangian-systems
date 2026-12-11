using Weave

Weave.set_chunk_defaults!(:echo => false, :results => "raw")

include("../src/guiding-center-4d-boozer.jl")

for page in ("vprk-gauss", "vprk-lobatto-ab", "vprk-lobatto-ba", "vprk-radau", "firk", "srk")
    weave("weave/guiding-center-4d-boozer-$(page).jmd",
        out_path = "build/guiding-center-4d-boozer",
        doctype = "github",
        mod = GuidingCenter4dBoozerSRK)
end
