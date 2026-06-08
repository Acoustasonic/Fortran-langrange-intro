program mini_coupler_v3_neural
  use grid_mod, only: grid_t, init_regular_grid
  use field_mod, only: field_t, init_field, fill_ocean_sst, fill_sst_truth
  use regrid_mod, only: bilinear_remap, conservative_bias_correction
  use diagnostics_mod, only: print_remap_diagnostics
  use neural_remap_mod, only: coordinate_network_remap
  implicit none

  type(grid_t) :: ocean_grid, atm_grid
  type(field_t) :: ocean_sst, sst_truth, sst_bilinear, sst_neural

  call init_regular_grid(ocean_grid, 16, 8)
  call init_regular_grid(atm_grid, 64, 32)

  call init_field(ocean_sst, ocean_grid, "ocean_sst")
  call init_field(sst_truth, atm_grid, "sst_truth")
  call init_field(sst_bilinear, atm_grid, "sst_bilinear")
  call init_field(sst_neural, atm_grid, "sst_neural")

  call fill_ocean_sst(ocean_sst, ocean_grid)
  call fill_sst_truth(sst_truth, atm_grid)

  call bilinear_remap(ocean_grid, ocean_sst, atm_grid, sst_bilinear)
  call conservative_bias_correction(ocean_grid, ocean_sst, atm_grid, sst_bilinear)
  call coordinate_network_remap("data/neural_weights.txt", ocean_grid, ocean_sst, atm_grid, sst_neural)

  write(*,'(A)') "MiniESM Coupler v3: coordinate-network remapping prototype"
  call print_remap_diagnostics("bilinear + conservation correction", ocean_grid, ocean_sst, atm_grid, sst_bilinear, sst_truth)
  call print_remap_diagnostics("coordinate network + conservation correction", &
    ocean_grid, ocean_sst, atm_grid, sst_neural, sst_truth)
end program mini_coupler_v3_neural
