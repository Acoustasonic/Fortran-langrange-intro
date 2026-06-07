      PROGRAM KMP
        IMPLICIT NONE

        CHARACTER(LEN=100) :: source_str, keyword_str
        INTEGER :: count

        PRINT *, "input the source string:"
        READ(*, '(A)') source_str
        PRINT *, "input the keyword:"
        READ(*, '(A)') keyword_str

        count = KMP_Search(TRIM(source_str), TRIM(keyword_str))
        PRINT *, "the result is ", count

      CONTAINS

        FUNCTION KMP_Search(text, pattern) RESULT(occurrences)
          CHARACTER(LEN=*) :: text
          CHARACTER(LEN=*) :: pattern
          INTEGER :: occurrences

          INTEGER :: n, length, i, q
          INTEGER, ALLOCATABLE :: next_array(:)

          n = LEN(text)
          length = LEN(pattern)
          occurrences = 0

          ALLOCATE(next_array(length))
          next_array = Compute_Next(pattern)

          q = 0
          DO i = 1, n
            DO WHILE (q > 0 .AND. pattern(q+1:q+1) /= text(i:i))
              q = next_array(q)
            END DO

            IF (pattern(q+1:q+1) == text(i:i)) THEN
              q = q + 1
            END IF

            IF (q == length) THEN
              occurrences = occurrences + 1
              q = next_array(q)
            END IF
          END DO

          DEALLOCATE(next_array)
        END FUNCTION KMP_Search

        FUNCTION Compute_Next(pattern) RESULT(next_array)
          CHARACTER(LEN=*) :: pattern
          INTEGER, ALLOCATABLE :: next_array(:)
          INTEGER :: length, j, t

          length = LEN(pattern)
          ALLOCATE(next_array(length))

          j = 1
          t = 0
          next_array(1) = 0

          DO j = 2, length
            DO WHILE (t > 0 .AND. pattern(j:j) /= pattern(t+1:t+1))
              t = next_array(t)
            END DO

            IF (pattern(j:j) == pattern(t+1:t+1)) THEN
              t = t + 1
            END IF

            next_array(j) = t
          END DO
        END FUNCTION Compute_Next

      END PROGRAM KMP
