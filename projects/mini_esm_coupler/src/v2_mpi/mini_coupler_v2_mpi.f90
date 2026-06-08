program mini_coupler_v2_mpi
  use mpi
  implicit none

  integer, parameter :: dp = selected_real_kind(12, 200)
  integer :: ierr, rank, size, cart_comm
  integer :: dims(2), coords(2), nbr_left, nbr_right, nbr_down, nbr_up
  logical :: periods(2), reorder
  integer :: nx_global, ny_global, nx, ny
  integer :: i, j
  real(dp), allocatable :: sst(:,:), tair(:,:), flux(:,:)
  real(dp) :: local_sum, global_sum, local_err, global_err
  real(dp) :: lon, lat, pi

  call MPI_Init(ierr)
  call MPI_Comm_rank(MPI_COMM_WORLD, rank, ierr)
  call MPI_Comm_size(MPI_COMM_WORLD, size, ierr)

  nx_global = 48
  ny_global = 24
  dims = 0
  call MPI_Dims_create(size, 2, dims, ierr)
  periods = .false.
  reorder = .true.
  call MPI_Cart_create(MPI_COMM_WORLD, 2, dims, periods, reorder, cart_comm, ierr)
  call MPI_Comm_rank(cart_comm, rank, ierr)
  call MPI_Cart_coords(cart_comm, rank, 2, coords, ierr)
  call MPI_Cart_shift(cart_comm, 1, 1, nbr_left, nbr_right, ierr)
  call MPI_Cart_shift(cart_comm, 0, 1, nbr_down, nbr_up, ierr)

  if (mod(nx_global, dims(2)) /= 0 .or. mod(ny_global, dims(1)) /= 0) then
    if (rank == 0) then
      write(*,'(A)') "This teaching version expects the process grid to evenly divide 48 x 24."
    end if
    call MPI_Finalize(ierr)
    stop
  end if

  nx = nx_global / dims(2)
  ny = ny_global / dims(1)
  allocate(sst(0:nx+1, 0:ny+1), tair(nx, ny), flux(nx, ny))
  sst = 0.0_dp

  pi = acos(-1.0_dp)
  do j = 1, ny
    lat = -0.5_dp * pi + (real(coords(1) * ny + j, dp) - 0.5_dp) * pi / real(ny_global, dp)
    do i = 1, nx
      lon = (real(coords(2) * nx + i, dp) - 0.5_dp) * 2.0_dp * pi / real(nx_global, dp)
      sst(i, j) = 300.0_dp + 2.5_dp * sin(lat) * cos(lon) + 0.8_dp * cos(2.0_dp * lat)
      tair(i, j) = 287.0_dp - 12.0_dp * sin(abs(lat)) + 1.2_dp * cos(lon)
    end do
  end do

  call exchange_halo(sst, nx, ny, nbr_left, nbr_right, nbr_down, nbr_up, cart_comm)

  do j = 1, ny
    do i = 1, nx
      flux(i, j) = 1.2_dp * 1004.0_dp * 1.2e-3_dp * 8.0_dp * (sst(i, j) - tair(i, j))
    end do
  end do

  local_sum = sum(flux)
  local_err = maxval(abs(sst(1:nx, 1:ny) - 300.0_dp))
  call MPI_Reduce(local_sum, global_sum, 1, MPI_DOUBLE_PRECISION, MPI_SUM, 0, cart_comm, ierr)
  call MPI_Reduce(local_err, global_err, 1, MPI_DOUBLE_PRECISION, MPI_MAX, 0, cart_comm, ierr)

  if (rank == 0) then
    write(*,'(A)') "MiniESM Coupler v2: MPI domain-decomposed coupling"
    write(*,'(A,I4,A,I4)') "process grid: ", dims(2), " x ", dims(1)
    write(*,'(A,F14.6)') "global flux sum: ", global_sum
    write(*,'(A,F14.6)') "max SST anomaly: ", global_err
  end if

  call MPI_Finalize(ierr)

contains

  subroutine exchange_halo(a, nx, ny, left, right, down, up, comm)
    real(dp), intent(inout) :: a(0:,0:)
    integer, intent(in) :: nx, ny, left, right, down, up, comm
    integer :: ierr2, status(MPI_STATUS_SIZE), j
    real(dp), allocatable :: send_left(:), send_right(:), recv_left(:), recv_right(:)

    allocate(send_left(ny), send_right(ny), recv_left(ny), recv_right(ny))
    do j = 1, ny
      send_left(j) = a(1, j)
      send_right(j) = a(nx, j)
    end do

    call MPI_Sendrecv(send_left, ny, MPI_DOUBLE_PRECISION, left, 10, &
                      recv_right, ny, MPI_DOUBLE_PRECISION, right, 10, &
                      comm, status, ierr2)
    call MPI_Sendrecv(send_right, ny, MPI_DOUBLE_PRECISION, right, 20, &
                      recv_left, ny, MPI_DOUBLE_PRECISION, left, 20, &
                      comm, status, ierr2)

    if (right /= MPI_PROC_NULL) then
      do j = 1, ny
        a(nx+1, j) = recv_right(j)
      end do
    end if
    if (left /= MPI_PROC_NULL) then
      do j = 1, ny
        a(0, j) = recv_left(j)
      end do
    end if

    call MPI_Sendrecv(a(1,1), nx, MPI_DOUBLE_PRECISION, down, 30, &
                      a(1,ny+1), nx, MPI_DOUBLE_PRECISION, up, 30, &
                      comm, status, ierr2)
    call MPI_Sendrecv(a(1,ny), nx, MPI_DOUBLE_PRECISION, up, 40, &
                      a(1,0), nx, MPI_DOUBLE_PRECISION, down, 40, &
                      comm, status, ierr2)
    deallocate(send_left, send_right, recv_left, recv_right)
  end subroutine exchange_halo

end program mini_coupler_v2_mpi
