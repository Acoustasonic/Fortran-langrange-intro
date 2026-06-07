program jacobi_mpi
    use mpi
    implicit none

    integer :: ierr, rank, size, comm_cart
    integer :: dims(2), coords(2), nbrs(4) ! nbrs: up, down, left, right
    logical :: periods(2), reorder
    integer :: n_global, max_iter
    integer :: nx_local, ny_local
    integer :: xs, xe, ys, ye ! start and end indices for valid data
    integer :: i, j, iter
    real(8), allocatable :: u(:,:), u_new(:,:)
    real(8) :: t_start, t_end
    
    integer, parameter :: UP = 1, DOWN = 2, LEFT = 3, RIGHT = 4
    integer :: tag_up = 10, tag_down = 20, tag_left = 30, tag_right = 40
    integer :: status(MPI_STATUS_SIZE)
    character(len=32) :: arg_buf

    integer :: nx_base, ny_base, rem_x, rem_y
    
    ! Buffers for manual packing
    real(8), allocatable :: sbuf_up(:), rbuf_up(:), sbuf_down(:), rbuf_down(:)
    real(8), allocatable :: sbuf_left(:), rbuf_left(:), sbuf_right(:), rbuf_right(:)
    
    integer :: i_start, i_end, j_start, j_end

    ! Initialize MPI
    call MPI_Init(ierr)
    call MPI_Comm_rank(MPI_COMM_WORLD, rank, ierr)
    call MPI_Comm_size(MPI_COMM_WORLD, size, ierr)

    ! Default parameters
    n_global = 64
    max_iter = 100

    ! Read N from command line
    if (command_argument_count() > 0) then
        call get_command_argument(1, arg_buf)
        read(arg_buf, *) n_global
    end if

    dims = 0
    call MPI_Dims_create(size, 2, dims, ierr)
    periods = .false. ! Non-periodic boundaries
    reorder = .true.
    call MPI_Cart_create(MPI_COMM_WORLD, 2, dims, periods, reorder, comm_cart, ierr)
    
    if (comm_cart == MPI_COMM_NULL) then
        call MPI_Finalize(ierr)
        stop
    end if

    call MPI_Comm_rank(comm_cart, rank, ierr)
    call MPI_Cart_coords(comm_cart, rank, 2, coords, ierr)
    
    ! Find neighbors
    call MPI_Cart_shift(comm_cart, 0, 1, nbrs(UP), nbrs(DOWN), ierr)
    call MPI_Cart_shift(comm_cart, 1, 1, nbrs(LEFT), nbrs(RIGHT), ierr)

    ! Calculate local size
    nx_base = n_global / dims(1)
    rem_x = mod(n_global, dims(1))
    if (coords(1) < rem_x) then
        nx_local = nx_base + 1
        xs = coords(1) * nx_local + 1
    else
        nx_local = nx_base
        xs = rem_x * (nx_base + 1) + (coords(1) - rem_x) * nx_base + 1
    end if
    xe = xs + nx_local - 1

    ny_base = n_global / dims(2)
    rem_y = mod(n_global, dims(2))
    if (coords(2) < rem_y) then
        ny_local = ny_base + 1
        ys = coords(2) * ny_local + 1
    else
        ny_local = ny_base
        ys = rem_y * (ny_base + 1) + (coords(2) - rem_y) * ny_base + 1
    end if
    ye = ys + ny_local - 1

    ! Allocate with halo (0 and local + 1)
    allocate(u(0:nx_local+1, 0:ny_local+1))
    allocate(u_new(0:nx_local+1, 0:ny_local+1))
    
    ! Allocate buffers
    allocate(sbuf_up(ny_local), rbuf_up(ny_local), sbuf_down(ny_local), rbuf_down(ny_local))
    allocate(sbuf_left(nx_local), rbuf_left(nx_local), sbuf_right(nx_local), rbuf_right(nx_local))

    
    ! Initialize
    u = 0.0d0
    u_new = 0.0d0

    ! Initialize valid region
    do j = 1, ny_local
        do i = 1, nx_local
            u(i, j) = 0.0d0
        end do
    end do

    ! Set boundaries
    if (xs == 1) then ! Top global edge
        do j = 1, ny_local
            u(1, j) = 8.0d0
        end do
    end if
    if (xe == n_global) then ! Bottom global edge
        do j = 1, ny_local
            u(nx_local, j) = 8.0d0
        end do
    end if
    if (ys == 1) then ! Left global edge
        do i = 1, nx_local
            u(i, 1) = 8.0d0
        end do
    end if
    if (ye == n_global) then ! Right global edge
        do i = 1, nx_local
            u(i, ny_local) = 8.0d0
        end do
    end if

    ! Synchronize before starting timing
    call MPI_Barrier(MPI_COMM_WORLD, ierr)
    t_start = MPI_Wtime()

    do iter = 1, max_iter
        
        ! Communicate in Dimension 1 (Rows / Up-Down) -> Strided
        ! Prepare buffers
        do j = 1, ny_local
            sbuf_up(j)   = u(1, j)
            sbuf_down(j) = u(nx_local, j)
        end do
        
        call MPI_Sendrecv(sbuf_up, ny_local, MPI_DOUBLE_PRECISION, nbrs(UP), 101, &
                          rbuf_down, ny_local, MPI_DOUBLE_PRECISION, nbrs(DOWN), 101, &
                          comm_cart, status, ierr)

        call MPI_Sendrecv(sbuf_down, ny_local, MPI_DOUBLE_PRECISION, nbrs(DOWN), 102, &
                          rbuf_up, ny_local, MPI_DOUBLE_PRECISION, nbrs(UP), 102, &
                          comm_cart, status, ierr)
                          
        ! Unpack
        if (nbrs(DOWN) /= MPI_PROC_NULL) then
             do j=1, ny_local
                 u(nx_local+1, j) = rbuf_down(j)
             end do
        end if
        if (nbrs(UP) /= MPI_PROC_NULL) then
             do j=1, ny_local
                 u(0, j) = rbuf_up(j)
             end do
        end if
        
        ! Communicate in Dimension 2 (Cols / Left-Right) -> Contiguous
        
        call MPI_Sendrecv(u(1:nx_local, 1), nx_local, MPI_DOUBLE_PRECISION, nbrs(LEFT), 201, &
                          u(1:nx_local, ny_local+1), nx_local, MPI_DOUBLE_PRECISION, nbrs(RIGHT), 201, &
                          comm_cart, status, ierr)
                          
        call MPI_Sendrecv(u(1:nx_local, ny_local), nx_local, MPI_DOUBLE_PRECISION, nbrs(RIGHT), 202, &
                          u(1:nx_local, 0), nx_local, MPI_DOUBLE_PRECISION, nbrs(LEFT), 202, &
                          comm_cart, status, ierr)

        ! Compute Stencil
        i_start = 1
        if (xs == 1) i_start = 2
        
        i_end = nx_local
        if (xe == n_global) i_end = nx_local - 1
        
        j_start = 1
        if (ys == 1) j_start = 2
        
        j_end = ny_local
        if (ye == n_global) j_end = ny_local - 1
        
        do j = j_start, j_end
            do i = i_start, i_end
                u_new(i, j) = 0.25d0 * (u(i+1, j) + u(i-1, j) + u(i, j+1) + u(i, j-1))
            end do
        end do
        
        ! Copy back
        do j = j_start, j_end
            do i = i_start, i_end
                u(i, j) = u_new(i, j)
            end do
        end do
        
    end do
    
    t_end = MPI_Wtime()
    
    if (rank == 0) then
        write(*, '(A, I5, A, I5, A, F15.6)') "N=", n_global, " P=", size, " Time=", t_end - t_start
    end if

    call MPI_Finalize(ierr)

end program jacobi_mpi
