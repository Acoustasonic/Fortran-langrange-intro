module time_manager_mod
  implicit none

  type :: time_manager_t
    integer :: start_hour = 0
    integer :: end_hour = 24
    integer :: atm_dt_hour = 1
    integer :: ocean_dt_hour = 3
    integer :: coupling_dt_hour = 3
  end type time_manager_t

contains

  pure logical function is_coupling_time(clock, manager) result(flag)
    integer, intent(in) :: clock
    type(time_manager_t), intent(in) :: manager
    flag = mod(clock - manager%start_hour, manager%coupling_dt_hour) == 0
  end function is_coupling_time

end module time_manager_mod

