# Final Project: Sorting And Dot Product

This is the main coursework project. It reads a configured data file, loads paired real/integer values, sorts each array independently, and computes the dot product of the sorted arrays.

## Concepts Covered

- `NAMELIST` configuration
- sequential file input
- dynamic arrays with `allocate`
- module-based organization
- generic `interface`
- recursive quicksort
- validation of sorted output

## Files

```text
src/hw_smalltest.f90     # Fortran source
input.nml               # default run configuration
data/file1              # sample data set 1
data/file2              # sample data set 2
docs/01_prompt.docx     # original assignment prompt
submission/             # original extracted submission files
```

## Build And Run

```powershell
gfortran .\src\hw_smalltest.f90 -o sort_dot.exe
.\sort_dot.exe
```

The default `input.nml` processes the first 7 rows of `data/file2`.

Expected reference result:

```text
Dot Product Result: about 1989.600
```

## Code Walkthrough

`sort_and_mod` defines a generic `sort` interface:

```fortran
interface sort
    module procedure sort_int
    module procedure sort_real
end interface
```

The main program reads:

```fortran
namelist /params/ input_file, max_elements
```

Then it counts records, chooses `N = min(max_elements, M)`, allocates arrays, reads the first `N` rows, sorts both arrays, and computes:

```fortran
dot_product = dot_product + a(i) * real(b(i))
```

