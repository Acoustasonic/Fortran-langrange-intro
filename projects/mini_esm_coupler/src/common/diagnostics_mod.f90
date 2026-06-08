module diagnostics_mod
  use esm_kinds, only: dp
  use grid_mod, only: grid_t
  use field_mod, only: field_t
  use regrid_mod, only: area_integral
  implicit none

contains

  pure function rmse(a, b) result(value)
    type(field_t), intent(in) :: a, b
    real(dp) :: value
    value = sqrt(sum((a%value - b%value)**2) / real(size(a%value), dp))
  end function rmse

  pure function max_abs_error(a, b) result(value)
    type(field_t), intent(in) :: a, b
    real(dp) :: value
    value = maxval(abs(a%value - b%value))
  end function max_abs_error

  subroutine print_remap_diagnostics(label, src_grid, src, dst_grid, dst, truth)
    character(len=*), intent(in) :: label
    type(grid_t), intent(in) :: src_grid, dst_grid
    type(field_t), intent(in) :: src, dst, truth
    real(dp) :: src_total, dst_total, mismatch

    src_total = area_integral(src_grid, src)
    dst_total = area_integral(dst_grid, dst)
    mismatch = dst_total - src_total

    write(*,'(A)') trim(label)
    write(*,'(A,F12.6)') "  rmse against analytic target: ", rmse(dst, truth)
    write(*,'(A,F12.6)') "  max abs error:              ", max_abs_error(dst, truth)
    write(*,'(A,ES14.6)') "  integral mismatch:          ", mismatch
  end subroutine print_remap_diagnostics

end module diagnostics_mod

