# MPI Monte Carlo Pi

This example estimates pi with Monte Carlo sampling and MPI collective communication.

## Concepts Covered

- Root process reads user input.
- `MPI_Bcast` sends the sample count to all ranks.
- Each process samples part of the random points.
- `MPI_Reduce` sums local hit counts on rank 0.

## Build And Run

```bash
mpifort src/mcpi.F90 -o mcpi
mpirun -np 4 ./mcpi
```

Enter the number of points when prompted.

