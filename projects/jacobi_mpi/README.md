# Jacobi MPI Iteration

This project implements a parallel Jacobi iteration over a 2D grid. It combines numerical iteration with MPI domain decomposition.

## Concepts Covered

- MPI initialization and timing
- `MPI_Dims_create`
- `MPI_Cart_create`
- `MPI_Cart_shift`
- 2D domain decomposition
- halo cells
- `MPI_Sendrecv`
- stencil update

## Build And Run

Requires MPI:

```bash
mpifort src/jacobi_mpi.f90 -o jacobi_mpi
mpirun -np 4 ./jacobi_mpi 128
```

The command-line argument sets the global grid size. The code defaults to `n_global = 64` and `max_iter = 100`.

## Code Walkthrough

The program creates a 2D Cartesian communicator:

```fortran
dims = 0
call MPI_Dims_create(size, 2, dims, ierr)
call MPI_Cart_create(MPI_COMM_WORLD, 2, dims, periods, reorder, comm_cart, ierr)
```

Each process owns a block of the global grid plus halo cells. Before each Jacobi update, it exchanges border data with neighbors. Interior values are updated by averaging four neighboring grid values.
