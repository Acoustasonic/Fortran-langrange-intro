program mini_coupler_v1
  use esm_kinds, only: dp
  use grid_mod, only: grid_t, init_regular_grid
  use field_mod, only: field_t, init_field, fill_ocean_sst_at_time, &
                       fill_air_temperature, fill_sst_truth_at_time, &
                       compute_sensible_heat_flux
  use regrid_mod, only: nearest_remap, bilinear_remap, conservative_bias_correction
  use diagnostics_mod, only: print_remap_diagnostics
  use time_manager_mod, only: time_manager_t, is_coupling_time
  implicit none

  type(grid_t) :: ocean_grid, atm_grid
  type(field_t) :: ocean_sst, atm_tair, sst_nearest, sst_bilinear, sst_conservative
  type(field_t) :: sst_truth, heat_flux
  type(time_manager_t) :: clock
  integer :: hour

  call init_regular_grid(ocean_grid, 24, 12)
  call init_regular_grid(atm_grid, 48, 24)

  call init_field(ocean_sst, ocean_grid, "ocean_sst")
  call init_field(atm_tair, atm_grid, "air_temperature")
  call init_field(sst_nearest, atm_grid, "sst_nearest")
  call init_field(sst_bilinear, atm_grid, "sst_bilinear")
  call init_field(sst_conservative, atm_grid, "sst_conservative")
  call init_field(sst_truth, atm_grid, "sst_truth")
  call init_field(heat_flux, atm_grid, "sensible_heat_flux")

  call fill_air_temperature(atm_tair, atm_grid)

  write(*,'(A)') "MiniESM Coupler v1: serial atmosphere-ocean coupling"
  write(*,'(A)') "ocean grid: 24 x 12, atmosphere grid: 48 x 24"

  do hour = clock%start_hour, clock%end_hour, clock%atm_dt_hour
    if (is_coupling_time(hour, clock)) then
      write(*,'(/A,I3,A)') "coupling hour ", hour, ": ocean SST -> atmosphere grid"

      call fill_ocean_sst_at_time(ocean_sst, ocean_grid, real(hour, dp))
      call fill_sst_truth_at_time(sst_truth, atm_grid, real(hour, dp))
      call nearest_remap(ocean_grid, ocean_sst, atm_grid, sst_nearest)
      call bilinear_remap(ocean_grid, ocean_sst, atm_grid, sst_bilinear)
      sst_conservative%value = sst_bilinear%value
      call conservative_bias_correction(ocean_grid, ocean_sst, atm_grid, sst_conservative)
      call compute_sensible_heat_flux(sst_conservative, atm_tair, heat_flux)

      call print_remap_diagnostics("nearest remap", ocean_grid, ocean_sst, atm_grid, sst_nearest, sst_truth)
      call print_remap_diagnostics("bilinear remap", ocean_grid, ocean_sst, atm_grid, sst_bilinear, sst_truth)
      call print_remap_diagnostics("bilinear + conservation bias correction", &
        ocean_grid, ocean_sst, atm_grid, sst_conservative, sst_truth)
      write(*,'(A,F12.6)') "  mean sensible heat flux:    ", sum(heat_flux%value) / real(size(heat_flux%value), dp)
    end if
  end do
end program mini_coupler_v1
