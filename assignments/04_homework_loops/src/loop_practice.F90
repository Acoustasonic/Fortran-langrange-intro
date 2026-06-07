      PROGRAM loop_practice
      IMPLICIT NONE
        INTEGER :: value = 0, result1 = 1, result2 = 1, I = 0
        CHARACTER(LEN=200) :: string

        PRINT *, 'Input a string:'
        READ(*,"(A)") string
        DO I = 1, LEN_TRIM(string)
          IF ((string(I:I) > '0') .AND. (string(I:I) <= '9')) THEN
            READ(string(I:I), '(I1)') value
            result1 = result1 * value
            IF (result2 <= 100000) THEN
              result2 = result2 * value
            END IF
          END IF
        END DO

        PRINT *, 'The results are: ', result1, ', ', result2
      END PROGRAM loop_practice

