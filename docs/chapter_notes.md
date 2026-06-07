# Chapter Notes

## 01. Course Intro And Computer Overview

This chapter positions the course around scientific computing. The practical takeaway is that Fortran remains relevant because legacy numerical models, high-performance computing codes, and scientific libraries still use it heavily.

Review focus:

- Scientific computing workflow: model, discretize, implement, run, analyze.
- Why language stability and array performance matter in numerical computing.
- How this repository demonstrates the course: syntax homework, file I/O, arrays, modules, numerical methods, and MPI projects.

## 02. Fortran Software In Scientific Computing

The second lecture connects Fortran with supercomputing, numerical simulation, and discipline-specific software.

Review focus:

- Fortran's role in weather, climate, fluid mechanics, and computational science.
- Compiler workflow: source file, compilation, executable.
- Why code organization and reproducibility matter for a GitHub project.

## 03. Development Environment And Tools

This chapter is about getting code edited, compiled, and run.

Review focus:

- File suffixes: `.f`/`.F` often mean fixed format; `.f90`/`.F90` usually mean free format.
- Basic commands: compile with `gfortran`, run executable, inspect files from a terminal.
- Keep source, data, and outputs separated.

Related files:

- `assignments/02_homework_development_tools/01_prompt.docx`

## 04. Fortran Programming Basics

This is the first syntax-heavy chapter.

Review focus:

- Fixed format vs free format.
- `implicit none` and explicit variable declarations.
- Integer, real, character, and logical types.
- Floating-point precision and numeric expression evaluation.

Related files:

- `assignments/01_homework_intro/src/main.F`

## 05. Input, Output, And Declarations

This chapter explains formatted I/O and how variables are declared and printed.

Review focus:

- `read` and `write` with format strings.
- Common descriptors: `A`, `I`, `F`, `E`, `ES`, `T`.
- Internal file read: reading from a character string as if it were a file.

Related code:

- `assignments/05_homework_functions/src/io_practice.F`

Main idea in the code:

```fortran
read(input, '(T7, A12, T26, I2, T38, F4.1)') name, age, weight
```

The format positions the read cursor inside a string and extracts name, age, and weight.

## 06. Control Flow And Logic

This chapter covers decision-making in programs.

Review focus:

- `if`, `else if`, `else`, and nested decisions.
- Logical expressions: `.and.`, `.or.`, `.not.`, relational operators.
- Make branch conditions exhaustive and readable.

Related code:

- `assignments/03_homework_control_flow/src/Control_Practice.F90`
- `assignments/03_homework_control_flow/src/Control_Practice_optimised.F90`

## 07. Loops

This chapter covers repeated execution.

Review focus:

- `do` loops, loop bounds, `exit`, and nested loops.
- String scanning with character slices like `text(i:i)`.
- Algorithmic improvement through fewer repeated comparisons.

Related code:

- `assignments/04_homework_loops/src/loop_practice.F90`
- `assignments/04_homework_loops/src/KMP.F90`

KMP is the most useful example in this chapter because it uses a prefix table to avoid rechecking characters after mismatch.

## 08. Arrays

This chapter is central for scientific computing.

Review focus:

- Static and dynamic arrays.
- `allocate` and `deallocate`.
- Array indexing and nested loops.
- Column-major memory layout in Fortran.
- Passing arrays into subroutines.

Related code:

- `assignments/08_homework_arrays/src/array_problem1.f90`
- `assignments/08_homework_arrays/src/array_problem2.f90`
- `projects/final_sort_dot_product/src/hw_smalltest.f90`

## 09. Functions, Subroutines, Modules

This chapter is the bridge from small scripts to maintainable programs.

Review focus:

- `subroutine` vs `function`.
- `contains` for internal procedures.
- `module` for reusable procedures.
- Generic `interface` for one public name with multiple implementations.
- `recursive` for quicksort.

Related code:

- `projects/final_sort_dot_product/src/hw_smalltest.f90`

The final project exposes one `sort` interface and dispatches by argument type:

```fortran
interface sort
    module procedure sort_int
    module procedure sort_real
end interface
```

## 10. Files And NAMELIST

This chapter is directly used by the final project.

Review focus:

- `open`, `read`, `write`, `close`.
- `status`, `action`, `iostat`, and `rewind`.
- Sequential text file reading.
- `NAMELIST` configuration.

Related code:

- `projects/final_sort_dot_product/input.nml`
- `projects/final_sort_dot_product/src/hw_smalltest.f90`

The final project reads a config file, then loads only the first `N` rows from the selected data file.

Key code path:

1. Read `input.nml` through `read(10, nml=params)`.
2. Open the selected data file and count rows with repeated `read(..., iostat=io_status)`.
3. Set `N` to the smaller value between `max_elements` and the row count.
4. Allocate `a(N)` and `b(N)`.
5. Rewind the file, read the first `N` pairs, sort both arrays, then compute the dot product.

## 11. Numerical Methods

This chapter introduces algorithms used in scientific computing.

Review focus:

- Nonlinear equation solving: bisection, secant, Newton-Raphson.
- Integration: trapezoidal and Simpson methods.
- Interpolation: Lagrange and Newton interpolation.
- Linear algebra and iterative methods.

Related project:

- `projects/jacobi_mpi/src/jacobi_mpi.f90`

Jacobi iteration is the most relevant local example because it updates a grid using neighbor values.

Core formula:

```text
u_new(i, j) = 0.25 * (u(i+1, j) + u(i-1, j) + u(i, j+1) + u(i, j-1))
```

This formula repeatedly replaces each interior point by the average of its four neighbors. It is a typical stencil computation.

## 12. Parallel Programming Intro

This chapter explains why parallel programs exist and what limits performance.

Review focus:

- CPU cores, memory hierarchy, cache, bandwidth, and latency.
- Memory wall: many scientific kernels are bandwidth-limited.
- MPI process model.
- Program structure: initialize MPI, query rank/size, communicate, finalize.

Related code:

- `projects/mpi_message_passing/src/mpi_homework.f90`
- `projects/mpi_monte_carlo_pi/src/mcpi.F90`

## 13. MPI Collectives, Communicators, And Datatypes

This chapter is the core MPI lecture.

Review focus:

- Collectives: `MPI_Bcast`, `MPI_Gather`, `MPI_Scatter`, `MPI_Reduce`, `MPI_Allreduce`.
- All ranks in a communicator must call a collective operation consistently.
- Communicators isolate communication groups.
- Non-contiguous data can be packed manually or represented with MPI datatypes.

Related code:

- `projects/mpi_monte_carlo_pi/src/mcpi.F90`
- `projects/jacobi_mpi/src/jacobi_mpi.f90`

## 14. Advanced Parallel Programming

This chapter extends MPI to more realistic decomposed computations.

Review focus:

- Splitting communicators.
- Cartesian topologies.
- Neighbor communication.
- Halo exchange and stencil computation.
- Timing parallel regions with `MPI_Wtime`.

Related code:

- `projects/jacobi_mpi/src/jacobi_mpi.f90`

The Jacobi code creates a 2D process grid and exchanges boundary data before each stencil update.

Key code path:

1. Use `MPI_Dims_create` to choose a 2D process layout.
2. Use `MPI_Cart_create` to create a Cartesian communicator.
3. Use `MPI_Cart_shift` to find up, down, left, and right neighbors.
4. Allocate each rank's local grid with halo cells.
5. Use `MPI_Sendrecv` to exchange boundary rows and columns.
6. Update interior grid points with the Jacobi stencil.
7. Measure elapsed time with `MPI_Wtime`.

## 15. OpenMP And Scientific Libraries

This chapter covers shared-memory parallelism and external numerical libraries.

Review focus:

- OpenMP directives for loop parallelism.
- Reductions and race conditions.
- MPI + OpenMP hybrid thinking.
- BLAS/LAPACK-style library reuse.

Current repository status:

- No dedicated OpenMP homework source was found.
- This chapter is represented as course material and as a future extension direction.

Minimal pattern to review:

```fortran
!$omp parallel do reduction(+:sum)
do i = 1, n
    sum = sum + a(i)
end do
!$omp end parallel do
```

The key risks are shared-variable races, incorrect reductions, and poor loop scheduling.
