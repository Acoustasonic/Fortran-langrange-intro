program mcpi
    use mpi
    implicit none
    integer :: nthrow, hits, i, rank, size, ierr, local_nthrow, local_hits
    real    :: dist, x2, y2, x, y, ratio, pi
    integer :: seed_size, j
    integer, allocatable :: seed(:)

    call MPI_INIT(ierr)
    call MPI_COMM_RANK(MPI_COMM_WORLD, rank, ierr)
    call MPI_COMM_SIZE(MPI_COMM_WORLD, size, ierr)

    if (rank .eq. 0) then
        print *, 'Enter the number of points:'
        read *, nthrow
    endif

    call MPI_BCAST(nthrow, 1, MPI_INTEGER, 0, MPI_COMM_WORLD, ierr)

    local_nthrow = nthrow / size
    local_hits = 0

    ! Seed the random number generator based on rank to ensure independence
    call random_seed(size=seed_size)
    allocate(seed(seed_size))
    do j = 1, seed_size
        seed(j) = rank * 12345 + j * 6789 + 98765
    end do
    call random_seed(put=seed)

    do i=1,local_nthrow
        call random_number(x)
        call random_number(y)

        x2=x*x
        y2=y*y
        dist=sqrt(x2+y2)

        if (dist .le. 1.0) then
            local_hits=local_hits+1
        endif
    enddo

    call MPI_REDUCE(local_hits, hits, 1, MPI_INTEGER, MPI_SUM, 0, MPI_COMM_WORLD, ierr)

    if (rank .eq. 0) then
        ratio=real(hits)/real(local_nthrow * size)
        pi=4.0*ratio
        write(*,"('the value of pi is calculated to be ',f14.8)") pi
    endif

    call MPI_FINALIZE(ierr)

end program


