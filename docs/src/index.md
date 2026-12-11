# Symplectic Runge-Kutta Methods for Degenerate Lagrangian Systems

This packages serves to document the examples from the paper *Symplectic Runge-Kutta Methods for Degenerate Lagrangian Systems*. The integrators are implemented in [GeometricIntegrators.jl](https://github.com/JuliaGNI/GeometricIntegrators.jl) in the modules `GeometricIntegrators.Integrators` and `GeometricIntegrators.Integrators.VPRK`, and the example problems in [GeometricProblems.jl](https://github.com/JuliaGNI/GeometricProblems.jl).

## Numerical Examples

### Lotka-Volterra 2d (singular Lagrangian)

* [Symplectic Gauss-Legendre Runge-Kutta Methods](lotka-volterra-2d-singular/lotka-volterra-2d-singular-srk.md)
* [Gauss-Legendre Runge-Kutta Methods](lotka-volterra-2d-singular/lotka-volterra-2d-singular-firk.md)
* [Gauss-Legendre VPRK Methods](lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-gauss.md)
* [Lobatto IIIA-IIIB VPRK Methods](lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ab.md)
* [Lobatto IIIB-IIIA VPRK Methods](lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-lobatto-ba.md)
* [Radau IIA VPRK Methods](lotka-volterra-2d-singular/lotka-volterra-2d-singular-vprk-radau.md)

### Lotka-Volterra 2d (symmetric Lagrangian)

* [Symplectic Gauss-Legendre Runge-Kutta Methods](lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-srk.md)
* [Gauss-Legendre Runge-Kutta Methods](lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-firk.md)
* [Gauss-Legendre VPRK Methods](lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-gauss.md)
* [Lobatto IIIA-IIIB VPRK Methods](lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ab.md)
* [Lobatto IIIB-IIIA VPRK Methods](lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-lobatto-ba.md)
* [Radau IIA VPRK Methods](lotka-volterra-2d-symmetric/lotka-volterra-2d-symmetric-vprk-radau.md)

### Massless Charged Particle (singular vector potential)

* [Symplectic Gauss-Legendre Runge-Kutta Methods](massless-charged-particle-singular/massless-charged-particle-singular-srk.md)
* [Gauss-Legendre Runge-Kutta Methods](massless-charged-particle-singular/massless-charged-particle-singular-firk.md)
* [Gauss-Legendre VPRK Methods](massless-charged-particle-singular/massless-charged-particle-singular-vprk-gauss.md)
* [Lobatto IIIA-IIIB VPRK Methods](massless-charged-particle-singular/massless-charged-particle-singular-vprk-lobatto-ab.md)
* [Lobatto IIIB-IIIA VPRK Methods](massless-charged-particle-singular/massless-charged-particle-singular-vprk-lobatto-ba.md)
* [Radau IIA VPRK Methods](massless-charged-particle-singular/massless-charged-particle-singular-vprk-radau.md)

### Massless Charged Particle (standard vector potential)

* [Symplectic Gauss-Legendre Runge-Kutta Methods](massless-charged-particle-standard/massless-charged-particle-standard-srk.md)
* [Gauss-Legendre Runge-Kutta Methods](massless-charged-particle-standard/massless-charged-particle-standard-firk.md)
* [Gauss-Legendre VPRK Methods](massless-charged-particle-standard/massless-charged-particle-standard-vprk-gauss.md)
* [Lobatto IIIA-IIIB VPRK Methods](massless-charged-particle-standard/massless-charged-particle-standard-vprk-lobatto-ab.md)
* [Lobatto IIIB-IIIA VPRK Methods](massless-charged-particle-standard/massless-charged-particle-standard-vprk-lobatto-ba.md)
* [Radau IIA VPRK Methods](massless-charged-particle-standard/massless-charged-particle-standard-vprk-radau.md)

### Guiding-Centre Dynamics in 4d (Cartesian coordinates)

* [Symplectic Gauss-Legendre Runge-Kutta Methods](guiding-center-4d/guiding-center-4d-srk.md)
* [Gauss-Legendre Runge-Kutta Methods](guiding-center-4d/guiding-center-4d-firk.md)
* [Gauss-Legendre VPRK Methods](guiding-center-4d/guiding-center-4d-vprk-gauss.md)
* [Lobatto IIIA-IIIB VPRK Methods](guiding-center-4d/guiding-center-4d-vprk-lobatto-ab.md)
* [Lobatto IIIB-IIIA VPRK Methods](guiding-center-4d/guiding-center-4d-vprk-lobatto-ba.md)
* [Radau IIA VPRK Methods](guiding-center-4d/guiding-center-4d-vprk-radau.md)

### Guiding-Centre Dynamics in 4d (Boozer coordinates)

* [Symplectic Gauss-Legendre Runge-Kutta Methods](guiding-center-4d-boozer/guiding-center-4d-boozer-srk.md)
* [Gauss-Legendre Runge-Kutta Methods](guiding-center-4d-boozer/guiding-center-4d-boozer-firk.md)
* [Gauss-Legendre VPRK Methods](guiding-center-4d-boozer/guiding-center-4d-boozer-vprk-gauss.md)
* [Lobatto IIIA-IIIB VPRK Methods](guiding-center-4d-boozer/guiding-center-4d-boozer-vprk-lobatto-ab.md)
* [Lobatto IIIB-IIIA VPRK Methods](guiding-center-4d-boozer/guiding-center-4d-boozer-vprk-lobatto-ba.md)
* [Radau IIA VPRK Methods](guiding-center-4d-boozer/guiding-center-4d-boozer-vprk-radau.md)

## References

* Michael Kraus. Symplectic Runge-Kutta Methods for Degenerate Lagrangian Systems.

If you use the integrators described in the article above, please cite GeometricIntegrators.jl as

```
@misc{Kraus:2020:GeometricIntegrators,
  title={GeometricIntegrators.jl: Geometric Numerical Integration in Julia},
  author={Kraus, Michael},
  year={2020},
  howpublished={\url{https://github.com/JuliaGNI/GeometricIntegrators.jl}},
  doi={10.5281/zenodo.3648325}
}
```

If you use the figures or implementations provided here, please cite this repository as

```
@misc{Kraus:2020:SRKMethodsRepo,
  title={Companion Repository to ``Symplectic {R}unge--{K}utta Methods for Degenerate {L}agrangian Systems''},
  author={Kraus, Michael},
  year={2020},
  month={11},
  howpublished={\url{https://github.com/michakraus/paper-srk-methods-for-degenerate-lagrangian-systems}},
  doi={10.5281/zenodo.4285894}
}
```

## Figure License

> Copyright (c) Michael Kraus <michael.kraus@ipp.mpg.de>
>
> All figures are licensed under the Creative Commons [CC BY-NC-SA 4.0 License](https://creativecommons.org/licenses/by-nc-sa/4.0/).


## Software License

> Copyright (c) Michael Kraus <michael.kraus@ipp.mpg.de>
>
> Permission is hereby granted, free of charge, to any person obtaining a copy
> of this software and associated documentation files (the "Software"), to deal
> in the Software without restriction, including without limitation the rights
> to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
> copies of the Software, and to permit persons to whom the Software is
> furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all
> copies or substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
> IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
> FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
> AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
> LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
> OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
> SOFTWARE.
