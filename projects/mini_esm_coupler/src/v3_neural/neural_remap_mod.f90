module neural_remap_mod
  use esm_kinds, only: dp
  use grid_mod, only: grid_t
  use field_mod, only: field_t
  use regrid_mod, only: conservative_bias_correction
  implicit none

contains

  subroutine coordinate_network_remap(weights_file, src_grid, src, dst_grid, dst)
    character(len=*), intent(in) :: weights_file
    type(grid_t), intent(in) :: src_grid, dst_grid
    type(field_t), intent(in) :: src
    type(field_t), intent(inout) :: dst
    real(dp), allocatable :: coeff(:)
    integer :: nfeat, i, j

    call read_coefficients(weights_file, nfeat, coeff)
    if (nfeat /= 7) error stop "neural_weights.txt must contain 7 coefficients"

    do j = 1, dst_grid%nlat
      do i = 1, dst_grid%nlon
        dst%value(i, j) = evaluate_basis(coeff, dst_grid%lon(i), dst_grid%lat(j))
      end do
    end do

    call conservative_bias_correction(src_grid, src, dst_grid, dst)
    deallocate(coeff)
  end subroutine coordinate_network_remap

  subroutine read_coefficients(path, nfeat, coeff)
    character(len=*), intent(in) :: path
    integer, intent(out) :: nfeat
    real(dp), allocatable, intent(out) :: coeff(:)
    integer :: unit, ios, i
    character(len=256) :: line

    open(newunit=unit, file=path, status="old", action="read", iostat=ios)
    if (ios /= 0) error stop "could not open neural weight file"

    do
      read(unit, '(A)', iostat=ios) line
      if (ios /= 0) error stop "missing feature count in neural weight file"
      line = adjustl(line)
      if (len_trim(line) > 0 .and. line(1:1) /= "#") exit
    end do

    read(line, *) nfeat
    allocate(coeff(nfeat))

    do i = 1, nfeat
      do
        read(unit, '(A)', iostat=ios) line
        if (ios /= 0) error stop "missing coefficient in neural weight file"
        line = adjustl(line)
        if (len_trim(line) > 0 .and. line(1:1) /= "#") exit
      end do
      read(line, *) coeff(i)
    end do
    close(unit)
  end subroutine read_coefficients

  pure function evaluate_basis(coeff, lon, lat) result(value)
    real(dp), intent(in) :: coeff(:), lon, lat
    real(dp) :: value, pi, lon_norm, lat_norm

    pi = acos(-1.0_dp)
    lon_norm = lon / (2.0_dp * pi)
    lat_norm = (lat + 0.5_dp * pi) / pi

    value = coeff(1) &
          + coeff(2) * sin(lat) &
          + coeff(3) * cos(lon) &
          + coeff(4) * sin(lat) * cos(lon) &
          + coeff(5) * cos(2.0_dp * lat) &
          + coeff(6) * sin(lon) * cos(lat) &
          + coeff(7) * lon_norm * lat_norm
  end function evaluate_basis

end module neural_remap_mod

