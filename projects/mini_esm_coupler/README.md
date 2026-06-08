# MiniESM Coupler

A small Fortran prototype inspired by Earth system model couplers. It turns the original coursework into a stronger portfolio project by adding component coupling, grid remapping, time synchronization, MPI-style domain decomposition, and a coordinate-network remapping prototype.

## Version Map

| Version | Directory | Goal |
|---|---|---|
| v0 | `../final_sort_dot_product/` | original coursework baseline: `NAMELIST`, modules, generic interface, sorting, dot product |
| v1 | `src/v1_serial/` | serial atmosphere-ocean coupling with grid remapping and flux diagnostics |
| v2 | `src/v2_mpi/` | MPI domain-decomposed coupling sketch with halo exchange |
| v3 | `src/v3_neural/` | PINN-style coordinate remapping prototype with conservative correction diagnostics |

## Build V1

```powershell
cd projects/mini_esm_coupler
gfortran .\src\common\esm_kinds.f90 .\src\common\grid_mod.f90 .\src\common\field_mod.f90 .\src\common\regrid_mod.f90 .\src\common\diagnostics_mod.f90 .\src\common\time_manager_mod.f90 .\src\v1_serial\mini_coupler_v1.f90 -o mini_coupler_v1.exe
.\mini_coupler_v1.exe
```

Or build and run both serial versions:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build_and_run_serial.ps1
```

## Build V2

Requires an MPI Fortran compiler:

```bash
cd projects/mini_esm_coupler
mpifort src/v2_mpi/mini_coupler_v2_mpi.f90 -o mini_coupler_v2_mpi
mpirun -np 4 ./mini_coupler_v2_mpi
```

## Build V3

```powershell
cd projects/mini_esm_coupler
gfortran .\src\common\esm_kinds.f90 .\src\common\grid_mod.f90 .\src\common\field_mod.f90 .\src\common\regrid_mod.f90 .\src\common\diagnostics_mod.f90 .\src\v3_neural\neural_remap_mod.f90 .\src\v3_neural\mini_coupler_v3_neural.f90 -o mini_coupler_v3.exe
.\mini_coupler_v3.exe
```

## What This Demonstrates

- component-style organization: atmosphere, ocean, coupler, diagnostics
- grid mismatch: coarse ocean grid to fine atmosphere grid
- remapping: nearest, bilinear, conservative-bias correction
- coupling interval logic
- exchange diagnostics: RMSE, maximum error, area-integral mismatch
- MPI concepts: rank-local subdomains, halo cells, neighbor exchange
- modern extension: coordinate-network remapping as a PINN-style surrogate

## Learning Notes

If you need to re-learn the concepts from scratch, start with:

```text
docs/concepts_from_zero_zh.md
```

It explains the Fortran basics, coupler workflow, MPI pieces, remapping methods, and PINN-style extension used in this project.

## Relation To Real Couplers

This is not a replacement for ESMF/NUOPC, OASIS3-MCT, C-Coupler, or YAC. It is a teaching prototype that mirrors the core ideas:

- components own states and advance independently
- the coupler decides when fields are exchanged
- remapping handles different grids
- diagnostics check conservation and numerical error
- MPI communication moves boundary data between decomposed subdomains

See `docs/architecture.md` for the module map, data flow, limitations, and production-coupler references.
