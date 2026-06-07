# MPI Message Passing Homework

This example demonstrates point-to-point MPI communication.

## Concepts Covered

- Rank and communicator size
- barrier synchronization
- ring relay with `MPI_Send` and `MPI_Recv`
- non-blocking sends with `MPI_Isend`
- completion with `MPI_Waitall`

## Build And Run

```bash
mpifort src/mpi_homework.f90 -o mpi_homework
mpirun -np 4 ./mpi_homework
```

