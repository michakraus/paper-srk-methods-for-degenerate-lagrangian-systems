using Weave

Weave.set_chunk_defaults!(:echo => false, :results => "raw")

include("../src/guiding-center-4d.jl")

for page in ("vprk-gauss", "vprk-lobatto-ab", "vprk-lobatto-ba", "vprk-radau", "firk", "srk")
    weave("weave/guiding-center-4d-$(page).jmd",
        out_path = "build/guiding-center-4d",
        doctype = "github",
        mod = GuidingCenter4dSRK)
end
