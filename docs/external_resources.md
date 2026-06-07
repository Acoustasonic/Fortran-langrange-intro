# External Resources

These references supplement the course files and are mapped to the lecture sequence.

## Fortran Basics, Arrays, Modules, And I/O

- Fortran-lang Quickstart: https://fortran-lang.org/learn/quickstart/  
  Covers syntax, variables, arrays, control flow, and functions. Use it with lectures 03-09.

- Fortran-lang Arrays Best Practices: https://fortran-lang.org/learn/best_practices/arrays/  
  Useful for lecture 08. Pay attention to assumed-shape arrays and dynamic array handling.

- Fortran-lang Modules And Programs: https://fortran-lang.org/learn/best_practices/modules_programs/  
  Useful for lecture 09 and the final project. It explains why modules are the preferred organization style in modern Fortran.

- Fortran-lang File I/O: https://fortran-lang.org/learn/best_practices/file_io/  
  Useful for lecture 10 and the final project. It covers `open`, `read`, `write`, `close`, `inquire`, `iostat`, and file status/action options.

- GNU Fortran Manual: https://gcc.gnu.org/onlinedocs/gcc-14.3.0/gfortran/  
  Use this when checking compiler flags, supported intrinsics, and GNU-specific behavior.

- GNU Fortran NAMELIST Notes: https://gcc.gnu.org/onlinedocs/gfortran/Extensions-to-namelist.html  
  Useful for the final project because it explains GNU Fortran's support for Fortran 95 `NAMELIST` I/O.

## Numerical Methods

- MIT OpenCourseWare, Introduction to Numerical Methods: https://ocw.mit.edu/courses/12-010-computational-methods-of-scientific-programming-fall-2011/  
  Useful with lecture 11 for numerical thinking, error, approximation, and scientific programming practice.

- OpenStax Calculus, Numerical Integration: https://openstax.org/books/calculus-volume-2/pages/3-6-numerical-integration  
  Use this for trapezoidal and Simpson integration.

- Netlib Templates, Jacobi Method: https://netlib.org/templates/templates.html  
  Use this for Jacobi iteration and iterative linear solver context.

- Wolfram MathWorld, Newton's Method: https://mathworld.wolfram.com/NewtonsMethod.html  
  Use this as a compact reference for Newton-Raphson iteration.

- Wolfram MathWorld, Lagrange Interpolating Polynomial: https://mathworld.wolfram.com/LagrangeInterpolatingPolynomial.html  
  Use this for interpolation formulas that match lecture 11.

## MPI And Parallel Computing

- MPI Forum Documents: https://www.mpi-forum.org/docs/  
  The official MPI standard documents. Use them as the authority for MPI function behavior and terminology.

- MPI Tutorial: https://mpitutorial.com/  
  Practical walkthroughs for `MPI_Send`, `MPI_Recv`, `MPI_Bcast`, `MPI_Scatter`, `MPI_Gather`, and `MPI_Reduce`.

- LLNL MPI Tutorial: https://hpc-tutorials.llnl.gov/mpi/  
  A concise HPC-oriented reference for MPI concepts, communicator basics, and common communication patterns.

## OpenMP And Scientific Libraries

- OpenMP Reference Guides: https://www.openmp.org/resources/refguides/  
  Use with lecture 15. The reference guides summarize directives, clauses, runtime routines, and Fortran support.

- BLAS/LAPACK: https://www.netlib.org/lapack/  
  Use as background for scientific computing libraries mentioned in lecture 15.
