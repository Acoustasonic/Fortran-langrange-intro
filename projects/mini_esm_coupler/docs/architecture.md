# Architecture

## Components

The project models two toy Earth system components:

- **Ocean component**: produces sea-surface temperature on a coarse grid.
- **Atmosphere component**: owns a finer grid and computes sensible heat flux.

The coupler performs:

1. coupling-time detection
2. field transfer
3. horizontal remapping
4. conservation correction
5. coupling diagnostics

## Data Flow

```text
Ocean SST (24 x 12)
        |
        v
  Remapping layer
  - nearest
  - bilinear
  - conservative correction
  - coordinate network
        |
        v
Atmosphere grid (48 x 24)
        |
        v
Sensible heat flux diagnostic
```

## Module Responsibilities

| Module | Responsibility |
|---|---|
| `esm_kinds` | shared floating-point kind |
| `grid_mod` | regular longitude-latitude grid and cell areas |
| `field_mod` | field storage, synthetic SST/air temperature, flux calculation |
| `regrid_mod` | nearest, bilinear, integral-preserving bias correction |
| `diagnostics_mod` | RMSE, maximum error, area-integral mismatch |
| `time_manager_mod` | component and coupling time-step logic |
| `neural_remap_mod` | coordinate-feature inference and weight loading |

## Mapping To Production Couplers

| MiniESM concept | Production-coupler analogue |
|---|---|
| `grid_t` and `field_t` | registered grids and coupling fields |
| `is_coupling_time` | exchange period / coupling configuration |
| remap routines | interpolation-weight generation and application |
| conservative correction | conservative field transfer |
| v2 Cartesian communicator | parallel decomposition and halo exchange |
| diagnostics | coupling validation and bitwise/conservation checks |
| neural remapper | external interpolation or parameterization module |

## Reference Systems

- ESMF/NUOPC: https://earthsystemmodeling.org/
- OASIS3-MCT: https://oasis.cerfacs.fr/
- C-Coupler3.0 paper: https://gmd.copernicus.org/articles/16/2833/2023/
- YAC documentation: https://dkrz-sw.gitlab-pages.dkrz.de/yac/

C-Coupler3.0 is especially relevant to this project because it includes common halo-exchange support, module integration, parallel I/O, and high-resolution remapping infrastructure.

## Limits Of The Prototype

- The grids are regular longitude-latitude grids.
- The conservation method is a global mean correction, not a true first-order conservative overlap algorithm.
- v2 assumes the MPI process grid evenly divides the global grid.
- v3 uses a small coordinate-feature model. It is a PINN-style interface demonstration, not a full PDE-constrained neural network.
- There is no NetCDF I/O, calendar manager, restart system, or production configuration parser yet.

