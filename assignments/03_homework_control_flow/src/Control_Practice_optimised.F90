      PROGRAM Control_Practice
        IMPLICIT NONE

        CHARACTER(LEN=200) s1, s2, s3

        PRINT *, 'input:'
        READ(*,'(A)') s1
        READ(*,'(A)') s2
        READ(*,'(A)') s3

        PRINT *, '1: [', TRIM(s1), ']'
        PRINT *, '2: [', TRIM(s2), ']'
        PRINT *, '3: [', TRIM(s3), ']'

        IF (s1 < s2) THEN
          IF (s2 < s3) THEN
            CALL SWAP(s1, s3)
          ELSE
            CALL SWAP(s1, s2)
            IF (s2 < s3) THEN
              CALL SWAP(s2, s3)
            END IF
          END IF
        ELSE

        IF (s1 < s3) THEN
          CALL SWAP(s1, s3)
          CALL SWAP(s2, s3)
        ELSE

        IF (s2 < s3) THEN
          CALL SWAP(s2, s3)
        END IF
        END IF
        END IF
        
        PRINT *
        PRINT *, 'output:'
        PRINT *, '1:', TRIM(s1)
        PRINT *, '2:', TRIM(s2)
        PRINT *, '3:', TRIM(s3)

      END PROGRAM Control_Practice

      SUBROUTINE SWAP(a, b)
        IMPLICIT NONE

        CHARACTER(LEN=200) a, b, tmp
        tmp = a
        a   = b
        b   = tmp
      END SUBROUTINE
