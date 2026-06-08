# Version Roadmap

## v0: Original Coursework Baseline

The original final assignment remains in `projects/final_sort_dot_product/`.

It demonstrates:

- `NAMELIST` input
- file reading
- dynamic arrays
- module and generic interface
- recursive quicksort
- dot-product diagnostics

This is the foundation, but it looks like a programming exercise rather than an Earth system project.

## v1: Serial Mini Coupler

Goal: make the project look like a simplified Earth system coupler.

Implemented ideas:

- ocean component produces sea-surface temperature on a coarse grid
- atmosphere component owns a finer grid
- coupler remaps SST from ocean grid to atmosphere grid
- atmosphere computes a simple sensible heat flux
- diagnostics report RMSE, maximum error, and integral mismatch
- time manager couples every 3 hours

## v2: MPI Coupling Prototype

Goal: connect the course's MPI content with coupling practice.

Implemented ideas:

- 2D Cartesian process topology
- local grid with halo cells
- neighbor discovery
- `MPI_Sendrecv` halo exchange
- local atmosphere-ocean flux calculation
- global reduction for diagnostics

This version is source-complete but requires `mpifort`/`mpirun` to compile and run.

## v3: PINN-Style Coordinate Remapper

Goal: add a modern AI4Science direction while keeping Fortran in the loop.

Implemented ideas:

- coordinate-feature remapper with trainable coefficients
- weights loaded from `data/neural_weights.txt`
- synthetic truth field used to compare bilinear vs neural remapping
- conservation correction applied after neural inference
- Python script included for fitting the coordinate model coefficients

This is intentionally small. A stronger research version would replace the coordinate basis with a real MLP/PINN trained on model output or observations.

