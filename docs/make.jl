using Documenter
using GeometricIntegrators

makedocs(;
    authors = "Michael Kraus",
    sitename = "Symplectic Runge-Kutta Methods for Degenerate Lagrangian Systems",
    # Keep broken references in the generated material non-fatal (Documenter ≥ 1 errors on
    # them by default): the pages under `docs/src/<problem>/` are written by `run_list`, and
    # a build in which some integrators crashed should still yield a site to look at.
    warnonly = [:cross_references],
    format = Documenter.HTML(;
        prettyurls = get(ENV, "CI", "false") == "true",
        canonical = "https://michakraus.github.io/paper-srk-methods-for-degenerate-lagrangian-systems",
        assets = String[]
    ),
    pages = [
        "Home" => "index.md",
        "Lotka-Volterra 2d (singular Lagrangian)" => [
            "Symplectic Gauss-Legendre Runge-Kutta Methods" => "lotka-volterra-2d-singular/lotka-volterra-2d-singular-srk.md",
            "Gauss-Legendre Runge-Kutta Methods" => "lotka-volterra-2d-singular/lotka-volterra-2d-singular-firk.md",
            "Gauss-Legendre VPRK Methods" => "lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-gauss.md",
            "Lobatto IIIA-IIIB VPRK Methods" => "lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ab.md",
            "Lobatto IIIB-IIIA VPRK Methods" => "lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ba.md",
            "Radau VPRK Methods" => "lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-radau.md"
        ],
        "Lotka-Volterra 2d (symmetric Lagrangian)" => [
            "Symplectic Gauss-Legendre Runge-Kutta Methods" => "lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-srk.md",
            "Gauss-Legendre VPRK Methods" => "lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-gauss.md",
            "Gauss-Legendre Runge-Kutta Methods" => "lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-firk.md",
            "Lobatto IIIA-IIIB VPRK Methods" => "lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ab.md",
            "Lobatto IIIB-IIIA VPRK Methods" => "lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ba.md",
            "Radau VPRK Methods" => "lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-radau.md"
        ],
        "Massless Charged Particle (singular vector potential)" => [
            "Symplectic Gauss-Legendre Runge-Kutta Methods" => "massless-charged-particle-singular/massless-charged-particle-singular-srk.md",
            "Gauss-Legendre Runge-Kutta Methods" => "massless-charged-particle-singular/massless-charged-particle-singular-firk.md",
            "Gauss-Legendre VPRK Methods" => "massless-charged-particle-singular/massless-charged-particle-singular-vprk-gauss.md",
            "Lobatto IIIA-IIIB VPRK Methods" => "massless-charged-particle-singular/massless-charged-particle-singular-vprk-lobatto-ab.md",
            "Lobatto IIIB-IIIA VPRK Methods" => "massless-charged-particle-singular/massless-charged-particle-singular-vprk-lobatto-ba.md",
            "Radau VPRK Methods" => "massless-charged-particle-singular/massless-charged-particle-singular-vprk-radau.md"
        ],
        "Massless Charged Particle (standard vector potential)" => [
            "Symplectic Gauss-Legendre Runge-Kutta Methods" => "massless-charged-particle-standard/massless-charged-particle-standard-srk.md",
            "Gauss-Legendre Runge-Kutta Methods" => "massless-charged-particle-standard/massless-charged-particle-standard-firk.md",
            "Gauss-Legendre VPRK Methods" => "massless-charged-particle-standard/massless-charged-particle-standard-vprk-gauss.md",
            "Lobatto IIIA-IIIB VPRK Methods" => "massless-charged-particle-standard/massless-charged-particle-standard-vprk-lobatto-ab.md",
            "Lobatto IIIB-IIIA VPRK Methods" => "massless-charged-particle-standard/massless-charged-particle-standard-vprk-lobatto-ba.md",
            "Radau VPRK Methods" => "massless-charged-particle-standard/massless-charged-particle-standard-vprk-radau.md"
        ],
        "Guiding-Centre Dynamics in 4d (Cartesian coordinates)" => [
            "Symplectic Gauss-Legendre Runge-Kutta Methods" => "guiding-center-4d/guiding-center-4d-srk.md",
            "Gauss-Legendre Runge-Kutta Methods" => "guiding-center-4d/guiding-center-4d-firk.md",
            "Gauss-Legendre VPRK Methods" => "guiding-center-4d/guiding-center-4d-vprk-gauss.md",
            "Lobatto IIIA-IIIB VPRK Methods" => "guiding-center-4d/guiding-center-4d-vprk-lobatto-ab.md",
            "Lobatto IIIB-IIIA VPRK Methods" => "guiding-center-4d/guiding-center-4d-vprk-lobatto-ba.md",
            "Radau VPRK Methods" => "guiding-center-4d/guiding-center-4d-vprk-radau.md"
        ],
        "Guiding-Centre Dynamics in 4d (Boozer coordinates)" => [
            "Symplectic Gauss-Legendre Runge-Kutta Methods" => "guiding-center-4d-boozer/guiding-center-4d-boozer-srk.md",
            "Gauss-Legendre Runge-Kutta Methods" => "guiding-center-4d-boozer/guiding-center-4d-boozer-firk.md",
            "Gauss-Legendre VPRK Methods" => "guiding-center-4d-boozer/guiding-center-4d-boozer-vprk-gauss.md",
            "Lobatto IIIA-IIIB VPRK Methods" => "guiding-center-4d-boozer/guiding-center-4d-boozer-vprk-lobatto-ab.md",
            "Lobatto IIIB-IIIA VPRK Methods" => "guiding-center-4d-boozer/guiding-center-4d-boozer-vprk-lobatto-ba.md",
            "Radau VPRK Methods" => "guiding-center-4d-boozer/guiding-center-4d-boozer-vprk-radau.md"
        ]
    ]
)

# Skipped when the weave matrix of the CI workflow did not complete (`DEPLOY_DOCS` is set
# there): publishing a site that is missing the pages of the failed jobs would silently
# drop results from the documentation. Defaults to deploying, so that local builds and
# manual runs are unaffected.
if get(ENV, "DEPLOY_DOCS", "true") == "true"
    deploydocs(;
        repo = "github.com/michakraus/paper-srk-methods-for-degenerate-lagrangian-systems",
        devbranch = "main"
    )
else
    @warn "Incomplete weave run – skipping deploydocs. The built site is kept as a CI artifact."
end
