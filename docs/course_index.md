# Course Index

This file records the local course order after cleanup. Original lecture and prompt files are kept locally for traceability, but binary course materials and extracted submissions are ignored by git for public publishing unless explicitly cleared.

## Ordered Lectures

| Order | File | Topic |
|---:|---|---|
| 01 | `course_materials/lectures/01_course_intro_computer_overview.pptx` | course intro and computer overview |
| 02 | `course_materials/lectures/02_fortran_for_scientific_computing_software.pdf` | Fortran software in scientific computing |
| 03 | `course_materials/lectures/03_development_environment_and_tools.pptx` | development environment and tools |
| 04 | `course_materials/lectures/04_fortran_programming_basics.pptx` | Fortran basics |
| 05 | `course_materials/lectures/05_input_output_and_declarations.pptx` | input, output, and declarations |
| 06 | `course_materials/lectures/06_control_flow_and_logic.pptx` | control flow and logic |
| 07 | `course_materials/lectures/07_loops.pptx` | loops |
| 08 | `course_materials/lectures/08_arrays.pptx` | arrays |
| 09 | `course_materials/lectures/09_functions.pptx` | functions, subroutines, and modules |
| 09b | `course_materials/lectures/09_functions_duplicate_copy.pptx` | preserved duplicate copy |
| 10 | `course_materials/lectures/10_files_and_namelist.pptx` | files and `NAMELIST` |
| 11 | `course_materials/lectures/11_numerical_methods.pptx` | numerical methods |
| 12 | `course_materials/lectures/12_parallel_programming_intro.pptx` | parallel programming intro |
| 13 | `course_materials/lectures/13_mpi_collectives_communicators_datatypes.pptx` | MPI collectives, communicators, and datatypes |
| 14 | `course_materials/lectures/14_advanced_parallel_programming.pptx` | advanced parallel programming |
| 15 | `course_materials/lectures/15_openmp_and_scientific_libraries.pptx` | OpenMP and scientific libraries |

## Homework And Examples

| Order | Directory | Main Content |
|---:|---|---|
| 01 | `assignments/01_homework_intro/` | fixed-format source and basic Fortran syntax |
| 02 | `assignments/02_homework_development_tools/` | development tools prompt |
| 03 | `assignments/03_homework_control_flow/` | branch logic and optimized control flow |
| 04 | `assignments/04_homework_loops/` | loop practice and KMP string matching |
| 05 | `assignments/05_homework_functions/` | formatted I/O example |
| 08 | `assignments/08_homework_arrays/` | array practice source files |

## Projects

| Project | Directory | Why It Matters |
|---|---|---|
| MiniESM Coupler | `projects/mini_esm_coupler/` | four-version extension: serial coupling, remapping, MPI halo exchange, and PINN-style coordinate remapping |
| Final sorting and dot product | `projects/final_sort_dot_product/` | main coursework project: modules, generic interface, file input, `NAMELIST`, sorting, dot product |
| Jacobi MPI | `projects/jacobi_mpi/` | scientific computing and MPI domain decomposition |
| MPI message passing | `projects/mpi_message_passing/` | point-to-point MPI communication |
| MPI Monte Carlo pi | `projects/mpi_monte_carlo_pi/` | collective MPI communication |

## Original Archives

Original compressed files are preserved in `archives/` with ordered names. They are kept for traceability, while extracted source and prompts are placed in `assignments/` and `projects/`.
