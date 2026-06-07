      program main
c        this is a homework
         implicit none
         integer*8 a
         integer(kind=8) b
         real   c
         real*8 d 
         integer*4 e
         a = 10000000000_8
10       d = 55555555.80
         c = a *                   ! c = a * d
     1       d
         b = c
         d = b / (a/10)
         e = b / (a/10)
         print *,'final result is: ',d, e, b
      end program main
