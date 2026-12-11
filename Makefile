
all: lvsingular lvsymmetric mcpsingular mcpstandard gc4d gc4dboozer

lvsingular:
	julia --color=yes --project weave/lotka-volterra-2d-singular.jl

lvsymmetric:
	julia --color=yes --project weave/lotka-volterra-2d-symmetric.jl

mcpsingular:
	julia --color=yes --project weave/massless-charged-particle-singular.jl

mcpstandard:
	julia --color=yes --project weave/massless-charged-particle-standard.jl

gc4d:
	julia --color=yes --project weave/guiding-center-4d.jl

gc4dboozer:
	julia --color=yes --project weave/guiding-center-4d-boozer.jl

clean:
	rm -Rf build
