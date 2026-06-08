module grid_mod
  use esm_kinds, only: dp
  implicit none

  type :: grid_t
    integer :: nlon = 0
    integer :: nlat = 0
    real(dp), allocatable :: lon(:)
    real(dp), allocatable :: lat(:)
    real(dp), allocatable :: area(:,:)
  end type grid_t

contains

  subroutine init_regular_grid(grid, nlon, nlat)
    type(grid_t), intent(out) :: grid
    integer, intent(in) :: nlon, nlat
    integer :: i, j
    real(dp) :: pi, dlon, dlat, lat1, lat2

    pi = acos(-1.0_dp)
    grid%nlon = nlon
    grid%nlat = nlat
    allocate(grid%lon(nlon), grid%lat(nlat), grid%area(nlon, nlat))

    dlon = 2.0_dp * pi / real(nlon, dp)
    dlat = pi / real(nlat, dp)

    do i = 1, nlon
      grid%lon(i) = (real(i, dp) - 0.5_dp) * dlon
    end do

    do j = 1, nlat
      grid%lat(j) = -0.5_dp * pi + (real(j, dp) - 0.5_dp) * dlat
    end do

    do j = 1, nlat
      lat1 = -0.5_dp * pi + real(j - 1, dp) * dlat
      lat2 = -0.5_dp * pi + real(j, dp) * dlat
      do i = 1, nlon
        grid%area(i, j) = dlon * abs(sin(lat2) - sin(lat1))
      end do
    end do
  end subroutine init_regular_grid

  subroutine destroy_grid(grid)
    type(grid_t), intent(inout) :: grid
    if (allocated(grid%lon)) deallocate(grid%lon)
    if (allocated(grid%lat)) deallocate(grid%lat)
    if (allocated(grid%area)) deallocate(grid%area)
    grid%nlon = 0
    grid%nlat = 0
  end subroutine destroy_grid

end module grid_mod

