      program array_problem1
        implicit none
        integer :: N, i, j, k
        integer, allocatable :: array(:,:,:)
        integer(kind=8) :: total_sum

        print *, "Input N:"
        read(*, *) N

        if (N > 100) then
            print *, "N should not exceed 100"
            stop
        end if

        allocate(array(N, N, N))

        do k = 1, N
            do j = 1, N
                do i = 1, N
                    array(i,j,k) = i*100 + j*10 + k
                end do
            end do
        end do

        total_sum = 0
        do k = 1, N
            do j = 1, N
                i = N - j - k
                if (i >= 1 .and. i <= N) then
                    total_sum = total_sum + array(i,j,k)
                end if
            end do
        end do

        print *, total_sum

        deallocate(array)

      end program array_problem1
