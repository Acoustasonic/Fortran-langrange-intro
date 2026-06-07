      program mpi_homework
          implicit none
          include 'mpif.h'
      
          integer :: interger_err, rank, size
          
          call MPI_INIT(interger_err)
          call MPI_COMM_RANK(MPI_COMM_WORLD, rank, interger_err)
          call MPI_COMM_SIZE(MPI_COMM_WORLD, size, interger_err)
      
          if (rank == 0) then
              print *, "Starting MPI Homework Program"
              print *, "Total processes: ", size
          end if

          call MPI_BARRIER(MPI_COMM_WORLD, interger_err)
      
          ! Relay function

          if (rank == 0) print *, "Starting relay function"
          call MPI_BARRIER(MPI_COMM_WORLD, interger_err)
          call relay_function(rank, size)
          call MPI_BARRIER(MPI_COMM_WORLD, interger_err)
          if (rank == 0) print *, "Relay function completed"
          if (rank == 0) print *, "                        "
          

          ! Greeting Function

          if (rank == 0) print *, "Starting Greeting Function"
          call MPI_BARRIER(MPI_COMM_WORLD, interger_err)
          call greeting_function(rank, size)
          call MPI_BARRIER(MPI_COMM_WORLD, interger_err)
          if (rank == 0) print *, "Greeting Function Completed"
          if (rank == 0) print *, "                        "
      
          call MPI_FINALIZE(interger_err)
      
      end program mpi_homework
      
      subroutine relay_function(rank, size)
          implicit none
          include 'mpif.h'
          
          integer :: rank, size
          integer :: token
          integer :: interger_err, src, dest, tag
          integer :: status(MPI_STATUS_SIZE)
      
          tag = 100
          ! Calculate source and destination ranks for the ring
          dest = mod(rank + 1, size)
          src = mod(rank - 1 + size, size)
      
          if (rank == 0) then
              token = 1 ! The data to be passed
              print *, "[Relay] Rank", rank, "sending token:", token, "-> Rank", dest
              
              call MPI_SEND(token, 1, MPI_INTEGER, dest, tag, MPI_COMM_WORLD, interger_err)
              
              ! Wait for the token to come back from the last process
              call MPI_RECV(token, 1, MPI_INTEGER, src, tag, MPI_COMM_WORLD, status, interger_err)
              print *, "[Relay] Rank", rank, "received token:", token, "<- Rank", src, "(Cycle Complete)"
              
          else
              ! Other ranks receive first, then send
              call MPI_RECV(token, 1, MPI_INTEGER, src, tag, MPI_COMM_WORLD, status, interger_err)
              print *, "[Relay] Rank", rank, "received token:", token, "<- Rank", src
              
              ! Modify token to show processing
              token = token + 1
              
              print *, "[Relay] Rank", rank, "sending token:", token, "-> Rank", dest
              call MPI_SEND(token, 1, MPI_INTEGER, dest, tag, MPI_COMM_WORLD, interger_err)
          end if

      end subroutine relay_function
      
      subroutine greeting_function(rank, size)
          implicit none
          include 'mpif.h'
          
          integer :: rank, size
          integer :: i, interger_err, tag, req_count
          character(len=50) :: send_msg, recv_msg
          integer :: status(MPI_STATUS_SIZE)
          ! Array to hold request handles for non-blocking sends
          integer, allocatable :: request_list(:) 
      
          allocate(request_list(size))
      
          tag = 200
          write(send_msg, '("Hello from process ", I0)') rank
      
          ! Send greetings to all other processes
          req_count = 0
          do i = 0, size - 1
              if (i /= rank) then
                  req_count = req_count + 1
                  call MPI_ISEND(send_msg, 50, MPI_CHARACTER, i, tag, MPI_COMM_WORLD, request_list(req_count), interger_err)
                  print *, "[Greeting] Rank", rank, "sent greeting to Rank", i
              end if
          end do
      
          ! Receive greetings from all other processes
          do i = 0, size - 1
              if (i /= rank) then
                  call MPI_RECV(recv_msg, 50, MPI_CHARACTER, i, tag, MPI_COMM_WORLD, status, interger_err)
                  print *, "[Greeting] Rank", rank, "received: '", trim(recv_msg), "' <- Rank", i
              end if
          end do
      
          ! Wait for all non-blocking sends to complete
          if (req_count > 0) then
              call MPI_WAITALL(req_count, request_list, MPI_STATUSES_IGNORE, interger_err)
          end if
    
          deallocate(request_list)

      end subroutine greeting_function
      