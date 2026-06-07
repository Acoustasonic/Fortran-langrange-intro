#!/bin/bash

# Configuration
SRC_DIR="../src"
EXE="jacobi_mpi"
OUTPUT_FILE="../analysis_report.md"

# Compile
echo "Compiling..."
mpif90 -O3 $SRC_DIR/jacobi_mpi.f90 -o $EXE
if [ $? -ne 0 ]; then
    echo "Compilation failed."
    exit 1
fi

echo "Compilation successful."

# Initialize Report
echo "# Jacobi Iteration Analysis Report" > $OUTPUT_FILE
echo "" >> $OUTPUT_FILE
echo "## Performance Data" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE
echo "| Matrix Size | Processes | Time (s) | Speedup | Efficiency |" >> $OUTPUT_FILE
echo "|---|---|---|---|---|" >> $OUTPUT_FILE

# Definition of arrays
SIZES=(64 128 256)
PROCS=(1 2 4 8)

# Loop
for N in "${SIZES[@]}"; do
    
    # Baseline time (T1)
    T1=0
    
    for P in "${PROCS[@]}"; do
        echo "Running Matrix=$N, Procs=$P..."
        
        # Run and extract time
        OUTPUT=$(mpirun -np $P ./$EXE $N)
        TIME=$(echo $OUTPUT | grep -oP "Time= \K[0-9.]+")
        
        if [ $P -eq 1 ]; then
            T1=$TIME
            SPEEDUP=1.00
            EFFICIENCY=1.00
        else
            # Calculate Speedup = T1 / Tp
            SPEEDUP=$(echo "scale=4; $T1 / $TIME" | bc)
            # Calculate Efficiency = Speedup / P
            EFFICIENCY=$(echo "scale=4; $SPEEDUP / $P" | bc)
        fi
        
        row=$(printf "| %d | %d | %.6f | %.4f | %.4f |" $N $P $TIME $SPEEDUP $EFFICIENCY)
        echo "$row" >> $OUTPUT_FILE
        
    done
done

# Clean up
rm $EXE
