# Fortran Scientific Computing Coursework

Coursework portfolio for an introductory Fortran and scientific computing course. The public repository focuses on cleaned source code, runnable project examples, review notes, and selected test data.

## Highlights

- **MiniESM Coupler**: a four-version Earth system coupling project covering serial field exchange, remapping, MPI halo exchange, and a PINN-style coordinate remapper.
- **Final Fortran project**: reads data through `NAMELIST`, sorts integer and real arrays through one generic `interface`, and computes the post-sort dot product.
- **MPI scientific computing examples**: Monte Carlo estimation of pi, point-to-point message passing, and Jacobi iteration with Cartesian process topology and halo exchange.
- **Review notes**: ordered course index, fastest review route, chapter notes, and external reference links.

## Repository Layout

```text
assignments/                  # basic homework prompts and source code
projects/
  mini_esm_coupler/            # main portfolio project: v0-v3 coupler roadmap
  final_sort_dot_product/     # main coursework project
  jacobi_mpi/                 # MPI Jacobi iteration experiment
  mpi_message_passing/        # ring relay and non-blocking greeting example
  mpi_monte_carlo_pi/         # MPI_Bcast + MPI_Reduce Monte Carlo pi
docs/
  course_index.md             # ordered map of lectures, assignments, projects
  review_outline.md           # fastest review route
  chapter_notes.md            # detailed chapter-by-chapter review
  external_resources.md       # web references mapped to chapters
archives/                     # original compressed submissions
tools/                        # local organization script
```

`course_materials/`, `archives/`, and extracted `submission/` folders are kept locally for traceability but ignored by git because they may contain course-owned files or personal document metadata.

## Quick Start

Build and run the serial MiniESM Coupler versions:

```powershell
cd projects/mini_esm_coupler
powershell -ExecutionPolicy Bypass -File .\scripts\build_and_run_serial.ps1
```

The final project can be compiled with `gfortran`:

```powershell
cd projects/final_sort_dot_product
gfortran .\src\hw_smalltest.f90 -o sort_dot.exe
.\sort_dot.exe
```

Expected default test case: `input.nml` points to `data/file2` and processes the first 7 records. The reference dot-product result from the prompt is about `1989.600`.

MPI examples require an MPI Fortran compiler such as `mpifort` or `mpif90`:

```bash
cd projects/mpi_monte_carlo_pi
mpifort src/mcpi.F90 -o mcpi
mpirun -np 4 ./mcpi
```

## Study Path

For the coupler project, start with `projects/mini_esm_coupler/docs/concepts_from_zero_zh.md`. It explains the Fortran, coupler, MPI, remapping, and PINN-style concepts from scratch.

For the original course sequence, start from `projects/final_sort_dot_product/`, then review `docs/review_outline.md`. Use `docs/course_index.md` for the ordered file map, `docs/chapter_notes.md` for chapter-level details, and `docs/external_resources.md` for supplemental references.

## Public Scope

This repository is prepared for `https://github.com/Acoustasonic/Fortran-langrange-intro.git`. It is intended to publish source code, project documentation, review notes, and minimal sample data. Original course slides, compressed submissions, and Office/PDF prompts should stay out of the public commit unless they are explicitly cleared for redistribution and metadata has been removed.
