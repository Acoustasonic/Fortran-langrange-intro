# Fast Review Outline

This outline is optimized for quickly recovering the course knowledge before publishing the repository or discussing it in an interview.

## Priority 1: Final Project

Read `projects/final_sort_dot_product/src/hw_smalltest.f90` first.

Focus points:

- `module sort_and_mod`: groups sorting implementation and exposes a clean public interface.
- `interface sort`: one call name dispatches to `sort_int` or `sort_real`.
- `recursive subroutine qsort_int/qsort_real`: quicksort implementation for integer and real arrays.
- `namelist /params/ input_file, max_elements`: configuration-driven input.
- `allocatable` arrays: runtime-sized data storage.
- `rewind` + repeated `read`: count records first, then load selected records.
- dot product loop: after sorting `a` and `b`, compute `sum(a(i) * b(i))`.

Review lectures: 08 arrays, 09 functions/modules, 10 files, plus 04-07 for syntax.

## Priority 2: MPI Scientific Computing

Read these in order:

1. `projects/mpi_monte_carlo_pi/src/mcpi.F90`
2. `projects/mpi_message_passing/src/mpi_homework.f90`
3. `projects/jacobi_mpi/src/jacobi_mpi.f90`

Focus points:

- `MPI_Init`, `MPI_Comm_rank`, `MPI_Comm_size`, `MPI_Finalize`.
- Broadcast and reduction: `MPI_Bcast`, `MPI_Reduce`.
- Point-to-point communication: `MPI_Send`, `MPI_Recv`, `MPI_Isend`, `MPI_Waitall`.
- Cartesian topology: `MPI_Dims_create`, `MPI_Cart_create`, `MPI_Cart_shift`.
- Halo exchange: exchange edge values before stencil update.

Review lectures: 12 parallel intro, 13 MPI collectives/communicators/datatypes, 14 advanced MPI.

## Priority 3: Basic Assignments

Use assignments as compact examples:

- `assignments/01_homework_intro/src/main.F`: fixed-format Fortran and basic correction.
- `assignments/05_homework_functions/src/io_practice.F`: formatted internal read/write.
- `assignments/03_homework_control_flow/src/Control_Practice.F90`: branch logic.
- `assignments/04_homework_loops/src/KMP.F90`: loops and string matching.
- `assignments/08_homework_arrays/src/array_problem1.f90`: arrays and nested loops.

## One-Day Review Plan

Morning:

- Compile and run the final project.
- Read lectures 08, 09, 10 with the code open.

Afternoon:

- Read MPI Monte Carlo and message passing examples.
- Skim lectures 12-14 and the Jacobi MPI code.

Evening:

- Skim lectures 04-07.
- Read `docs/chapter_notes.md`.
- Prepare a short oral explanation of the final project and Jacobi project.

## What To Emphasize On A Resume

- Fortran scientific programming fundamentals.
- Modular programming with generic interfaces.
- File-based configuration using `NAMELIST`.
- Numerical methods and iterative solvers.
- MPI parallel programming: collective communication, point-to-point communication, Cartesian topology, halo exchange.

