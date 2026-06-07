      module sort_and_mod
          implicit none
          
          interface sort
              module procedure sort_int
              module procedure sort_real
          end interface
      
      contains
      
          recursive subroutine qsort_int(arr, left, right)
              integer :: arr(:)
              integer :: left, right
              integer :: i, j, pivot, temp
              
              if (left < right) then
                  pivot = arr((left + right) / 2)
                  i = left
                  j = right
                  
                  do while (i <= j)
                      do while (arr(i) < pivot)
                          i = i + 1
                      end do
                      do while (arr(j) > pivot)
                          j = j - 1
                      end do
                      if (i <= j) then
                          temp = arr(i)
                          arr(i) = arr(j)
                          arr(j) = temp
                          i = i + 1
                          j = j - 1
                      end if
                  end do
                  
                  if (left < j) call qsort_int(arr, left, j)
                  if (i < right) call qsort_int(arr, i, right)
              end if
          end subroutine qsort_int
      
          recursive subroutine qsort_real(arr, left, right)
              real    :: arr(:)
              integer :: left, right
              integer :: i, j
              real    :: pivot, temp
              
              if (left < right) then
                  pivot = arr((left + right) / 2)
                  i = left
                  j = right
                  
                  do while (i <= j)
                      do while (arr(i) < pivot)
                          i = i + 1
                      end do
                      do while (arr(j) > pivot)
                          j = j - 1
                      end do
                      if (i <= j) then
                          temp = arr(i)
                          arr(i) = arr(j)
                          arr(j) = temp
                          i = i + 1
                          j = j - 1
                      end if
                  end do
                  
                  if (left < j) call qsort_real(arr, left, j)
                  if (i < right) call qsort_real(arr, i, right)
              end if
          end subroutine qsort_real
      
          subroutine sort_int(arr, n)
              integer :: arr(:)
              integer :: n
              integer :: i
              logical :: sorted
      
              call qsort_int(arr, 1, n)
      
              sorted = .true.
              do i = 1, n-1
                  if (arr(i) > arr(i+1)) then
                      sorted = .false.
                      exit
                  end if
              end do
      
              if (sorted) then
                  print *, "Integer array sorted successfully."
              else
                  print *, "Integer array sorting failed."
              end if
              
              print *, "Sorted Integer Array:"
              print *, arr(1:n)
          end subroutine sort_int
      
          subroutine sort_real(arr, n)
              real    :: arr(:)
              integer :: n
              integer :: i
              logical :: sorted
      
              call qsort_real(arr, 1, n)
      
              sorted = .true.
              do i = 1, n-1
                  if (arr(i) > arr(i+1)) then
                      sorted = .false.
                      exit
                  end if
              end do
      
              if (sorted) then
                  print *, "Real array sorted successfully."
              else
                  print *, "Real array sorting failed."
              end if
      
              print *, "Sorted Real Array:"
              print *, arr(1:n)
          end subroutine sort_real
      
      end module sort_and_mod
      
      program hw_smalltest
          use sort_and_mod
          implicit none
      
          character(len=50) :: input_file
          integer :: max_elements
          integer :: M, N, i, io_status
          real, allocatable :: a(:)
          integer, allocatable :: b(:)
          real :: dot_product
          
          namelist /params/ input_file, max_elements
      
          input_file = ''
          max_elements = 0
      
          open(unit=10, file='input.nml', status='old', action='read', iostat=io_status)
          
          read(10, nml=params)
          close(10)
      
          print *, "Input File: ", trim(input_file)
          print *, "Max Elements (N): ", max_elements
      
          open(unit=20, file=input_file, status='old', action='read', iostat=io_status)
      
          M = 0
          do
              read(20, *, iostat=io_status)
              if (io_status /= 0) exit
              M = M + 1
          end do
          
          print *, "Elements in file (M): ", M
      
          if (max_elements <= M) then
              N = max_elements
          else
              N = M
          end if
          
          print *, "Processing first ", N, " elements."
      
          allocate(a(N))
          allocate(b(N))
      
          rewind(20)
          do i = 1, N
              read(20, *) a(i), b(i)
          end do
          close(20)
      
          print *, "Data read (first ", N, " elements):"
          do i = 1, N
              print *, a(i), b(i)
          end do
          print *
      
          call sort(a, N)
          print *
          call sort(b, N)
          print *
      
          dot_product = 0.0
          do i = 1, N
              dot_product = dot_product + a(i) * real(b(i))
          end do
      
          print *, "Dot Product Result: ", dot_product
      
          deallocate(a)
          deallocate(b)
      
      end program hw_smalltest
      