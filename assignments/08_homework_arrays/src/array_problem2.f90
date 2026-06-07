      program array_problem2
        implicit none
        integer :: N, i, j
        character(len=30), allocatable :: strs(:)
        character(len=30) :: temp

        print *, "Please input N (6-10):"
        read *, N

        if (N < 6 .or. N > 10) then
            print *, "N must be between 6 and 10"
            stop
        end if

        allocate(strs(N))

        print *, "Please input ", N, " strings:"
        do i = 1, N
            read *, strs(i)
        end do

        ! Bubble Sort
        do i = 1, N-1
            do j = 1, N-i
                if (strs(j) >= strs(j+1)) then
                    temp = strs(j)
                    strs(j) = strs(j+1)
                    strs(j+1) = temp
                end if
            end do
        end do

        print *, "Smallest string:"
        print *, trim(strs(1))
        print *  ! ¿ÕÐÐ

        print *, "Two smallest strings:"
        print *, trim(strs(1))
        print *, trim(strs(2))
        print *

        print *, "Sorted strings:"
        do i = 1, N
            print *, trim(strs(i))
        end do

        deallocate(strs)

      end program array_problem2
