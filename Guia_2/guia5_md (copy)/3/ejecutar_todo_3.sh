#!/bin/bash
echo "========================================"
echo " INICIANDO PROCESO COMPLETO PUNTO 3"
echo "========================================"

echo "[1/3] Compilando código g(r) (3_main_gr.f90)..."
gfortran 3_main_gr.f90 -o calculo_gr.x
if [ $? -ne 0 ]; then echo "Error compilando 3_main_gr.f90"; exit 1; fi

echo "[2/3] Corriendo los 4 casos solicitados..."

# Caso A: Gas
echo "  -> Caso A: T=1.1, Rho=0.001"
./calculo_gr.x 0.001 1.1
mv gr_output.txt gr_casoA.txt

# Caso B: Coexistencia
echo "  -> Caso B: T=1.1, Rho=0.3"
./calculo_gr.x 0.3 1.1
mv gr_output.txt gr_casoB.txt

# Caso C: Caliente
echo "  -> Caso C: T=1.4, Rho=0.3"
./calculo_gr.x 0.3 1.4
mv gr_output.txt gr_casoC.txt

# Caso D: Líquido Denso
echo "  -> Caso D: T=1.1, Rho=0.8"
./calculo_gr.x 0.8 1.1
mv gr_output.txt gr_casoD.txt

echo "[3/3] Generando gráfico final g(r)..."
python3 3_graficar_gr.py

echo "========================================"
echo " ¡LISTO! Gráfico '3_grafico_final_gr.png' generado."
echo "========================================"
