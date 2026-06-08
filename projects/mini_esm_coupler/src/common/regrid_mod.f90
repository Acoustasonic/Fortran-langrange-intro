module regrid_mod
  use esm_kinds, only: dp
  use grid_mod, only: grid_t
  use field_mod, only: field_t
  implicit none

contains

  subroutine nearest_remap(src_grid, src, dst_grid, dst)
    type(grid_t), intent(in) :: src_grid, dst_grid
    type(field_t), intent(in) :: src
    type(field_t), intent(inout) :: dst
    integer :: i, j, ii, jj

    do j = 1, dst_grid%nlat
      jj = nearest_index(src_grid%lat, dst_grid%lat(j))
      do i = 1, dst_grid%nlon
        ii = nearest_index_periodic(src_grid%lon, dst_grid%lon(i))
        dst%value(i, j) = src%value(ii, jj)
      end do
    end do
  end subroutine nearest_remap

  subroutine bilinear_remap(src_grid, src, dst_grid, dst)
    type(grid_t), intent(in) :: src_grid, dst_grid
    type(field_t), intent(in) :: src
    type(field_t), intent(inout) :: dst
    integer :: i, j, i1, i2, j1, j2
    real(dp) :: wx, wy

    do j = 1, dst_grid%nlat
      call bracket_clamped(src_grid%lat, dst_grid%lat(j), j1, j2, wy)
      do i = 1, dst_grid%nlon
        call bracket_periodic(src_grid%lon, dst_grid%lon(i), i1, i2, wx)
        dst%value(i, j) = (1.0_dp - wx) * (1.0_dp - wy) * src%value(i1, j1) &
                        + wx * (1.0_dp - wy) * src%value(i2, j1) &
                        + (1.0_dp - wx) * wy * src%value(i1, j2) &
                        + wx * wy * src%value(i2, j2)
      end do
    end do
  end subroutine bilinear_remap

  subroutine conservative_bias_correction(src_grid, src, dst_grid, dst)
    type(grid_t), intent(in) :: src_grid, dst_grid
    type(field_t), intent(in) :: src
    type(field_t), intent(inout) :: dst
    real(dp) :: src_mean, dst_mean

    src_mean = area_integral(src_grid, src) / sum(src_grid%area)
    dst_mean = area_integral(dst_grid, dst) / sum(dst_grid%area)
    dst%value = dst%value + (src_mean - dst_mean)
  end subroutine conservative_bias_correction

  pure function area_integral(grid, field) result(total)
    type(grid_t), intent(in) :: grid
    type(field_t), intent(in) :: field
    real(dp) :: total
    total = sum(field%value * grid%area)
  end function area_integral

  pure integer function nearest_index(values, x) result(idx)
    real(dp), intent(in) :: values(:)
    real(dp), intent(in) :: x
    integer :: k
    real(dp) :: best, dist

    idx = 1
    best = abs(values(1) - x)
    do k = 2, size(values)
      dist = abs(values(k) - x)
      if (dist < best) then
        best = dist
        idx = k
      end if
    end do
  end function nearest_index

  pure integer function nearest_index_periodic(values, x) result(idx)
    real(dp), intent(in) :: values(:)
    real(dp), intent(in) :: x
    integer :: k
    real(dp) :: pi2, best, dist

    pi2 = 2.0_dp * acos(-1.0_dp)
    idx = 1
    best = periodic_distance(values(1), x, pi2)
    do k = 2, size(values)
      dist = periodic_distance(values(k), x, pi2)
      if (dist < best) then
        best = dist
        idx = k
      end if
    end do
  end function nearest_index_periodic

  pure subroutine bracket_clamped(values, x, i1, i2, w)
    real(dp), intent(in) :: values(:)
    real(dp), intent(in) :: x
    integer, intent(out) :: i1, i2
    real(dp), intent(out) :: w
    integer :: k, n

    n = size(values)
    if (x <= values(1)) then
      i1 = 1
      i2 = 1
      w = 0.0_dp
      return
    end if
    if (x >= values(n)) then
      i1 = n
      i2 = n
      w = 0.0_dp
      return
    end if

    do k = 1, n - 1
      if (x >= values(k) .and. x <= values(k + 1)) then
        i1 = k
        i2 = k + 1
        w = (x - values(k)) / (values(k + 1) - values(k))
        return
      end if
    end do

    i1 = n
    i2 = n
    w = 0.0_dp
  end subroutine bracket_clamped

  pure subroutine bracket_periodic(values, x, i1, i2, w)
    real(dp), intent(in) :: values(:)
    real(dp), intent(in) :: x
    integer, intent(out) :: i1, i2
    real(dp), intent(out) :: w
    integer :: n
    real(dp) :: dlon, x0

    n = size(values)
    dlon = 2.0_dp * acos(-1.0_dp) / real(n, dp)
    x0 = modulo(x - values(1), 2.0_dp * acos(-1.0_dp))
    i1 = int(x0 / dlon) + 1
    if (i1 > n) i1 = n
    i2 = i1 + 1
    if (i2 > n) i2 = 1
    w = (x0 - real(i1 - 1, dp) * dlon) / dlon
  end subroutine bracket_periodic

  pure function periodic_distance(a, b, period) result(dist)
    real(dp), intent(in) :: a, b, period
    real(dp) :: dist
    dist = abs(a - b)
    dist = min(dist, period - dist)
  end function periodic_distance

end module regrid_mod

