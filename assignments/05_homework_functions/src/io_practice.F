      PROGRAM IO_Practice
          implicit none

          character(len=20) name
          integer age
          real weight

          character(len=100) input

          input = "Name: XiaomingWang  Age: 22  Weight: 67.5"

          read(input, '(T7, A12, T26, I2, T38, F4.1)') name, age, weight

          write(*, '(A, A, A, A, A, I3.3, A, A, ES10.3, A, A)') 
     1        'He said that:', 
     1        '"His name is "', 
     1        trim(name), '". ', 
     1        'He is ', age, ' years old. ', 
     1        'His weight is ', weight, ' kg', '".'

      END PROGRAM IO_Practice