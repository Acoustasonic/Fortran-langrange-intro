module field_mod
  use esm_kinds, only: dp
  use grid_mod, only: grid_t
  implicit none

  type :: field_t
    character(len=32) :: name = ""
    real(dp), allocatable :: value(:,:)
  end type field_t

contains

  subroutine init_field(field, grid, name)
    type(field_t), intent(out) :: field
    type(grid_t), intent(in) :: grid
    character(len=*), intent(in) :: name

    field%name = name
    allocate(field%value(grid%nlon, grid%nlat))
    field%value = 0.0_dp
  end subroutine init_field

  subroutine destroy_field(field)
    type(field_t), intent(inout) :: field
    if (allocated(field%value)) deallocate(field%value)
    field%name = ""
  end subroutine destroy_field

  pure function synthetic_sst(lon, lat, time_hour) result(value)
    real(dp), intent(in) :: lon, lat
    real(dp), intent(in), optional :: time_hour
    real(dp) :: value, phase

    phase = 0.0_dp
    if (present(time_hour)) phase = 0.03_dp * time_hour
    value = 300.0_dp + 2.5_dp * sin(lat) * cos(lon + phase) &
          + 0.8_dp * cos(2.0_dp * lat)
  end function synthetic_sst

  pure function synthetic_air_temperature(lon, lat) result(value)
    real(dp), intent(in) :: lon, lat
    real(dp) :: value
    value = 287.0_dp - 12.0_dp * sin(abs(lat)) + 1.2_dp * cos(lon)
  end function synthetic_air_temperature

  subroutine fill_ocean_sst(field, grid)
    type(field_t), intent(inout) :: field
    type(grid_t), intent(in) :: grid
    integer :: i, j
    do j = 1, grid%nlat
      do i = 1, grid%nlon
        field%value(i, j) = synthetic_sst(grid%lon(i), grid%lat(j), 0.0_dp)
      end do
    end do
  end subroutine fill_ocean_sst

  subroutine fill_ocean_sst_at_time(field, grid, time_hour)
    type(field_t), intent(inout) :: field
    type(grid_t), intent(in) :: grid
    real(dp), intent(in) :: time_hour
    integer :: i, j
    do j = 1, grid%nlat
      do i = 1, grid%nlon
        field%value(i, j) = synthetic_sst(grid%lon(i), grid%lat(j), time_hour)
      end do
    end do
  end subroutine fill_ocean_sst_at_time

  subroutine fill_air_temperature(field, grid)
    type(field_t), intent(inout) :: field
    type(grid_t), intent(in) :: grid
    integer :: i, j
    do j = 1, grid%nlat
      do i = 1, grid%nlon
        field%value(i, j) = synthetic_air_temperature(grid%lon(i), grid%lat(j))
      end do
    end do
  end subroutine fill_air_temperature

  subroutine fill_sst_truth(field, grid)
    type(field_t), intent(inout) :: field
    type(grid_t), intent(in) :: grid
    integer :: i, j
    do j = 1, grid%nlat
      do i = 1, grid%nlon
        field%value(i, j) = synthetic_sst(grid%lon(i), grid%lat(j), 0.0_dp)
      end do
    end do
  end subroutine fill_sst_truth

  subroutine fill_sst_truth_at_time(field, grid, time_hour)
    type(field_t), intent(inout) :: field
    type(grid_t), intent(in) :: grid
    real(dp), intent(in) :: time_hour
    integer :: i, j
    do j = 1, grid%nlat
      do i = 1, grid%nlon
        field%value(i, j) = synthetic_sst(grid%lon(i), grid%lat(j), time_hour)
      end do
    end do
  end subroutine fill_sst_truth_at_time

  subroutine compute_sensible_heat_flux(sst, tair, flux)
    type(field_t), intent(in) :: sst, tair
    type(field_t), intent(inout) :: flux
    real(dp), parameter :: rho_air = 1.2_dp
    real(dp), parameter :: cp_air = 1004.0_dp
    real(dp), parameter :: ch = 1.2e-3_dp
    real(dp), parameter :: wind10 = 8.0_dp

    flux%value = rho_air * cp_air * ch * wind10 * (sst%value - tair%value)
  end subroutine compute_sensible_heat_flux

end module field_mod
