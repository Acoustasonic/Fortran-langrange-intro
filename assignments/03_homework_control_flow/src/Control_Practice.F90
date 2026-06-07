      PROGRAM Control_Practice
          IMPLICIT NONE

          CHARACTER(LEN=200) s1, s2, s3, tmp

          PRINT *, 'input:'
          READ(*,'(A)') s1
          READ(*,'(A)') s2
          READ(*,'(A)') s3

          s1 = TRIM(s1)
          s2 = TRIM(s2)
          s3 = TRIM(s3)

          IF (s1 < s2) THEN
              tmp = s1
              s1 = s2
              s2 = tmp
          END IF

          IF (s1 < s3) THEN
              tmp = s1
              s1 = s3
              s3 = tmp
          END IF

          IF (s2 < s3) THEN
              tmp = s2
              s2 = s3
              s3 = tmp
          END IF

          PRINT *
          PRINT *, 'output:'
          PRINT *, '1:', TRIM(s1)
          PRINT *, '2:', TRIM(s2)
          PRINT *, '3:', TRIM(s3)

      END PROGRAM Control_Practice

