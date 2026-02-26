#!/bin/bash
echo "========================================"
echo " INICIANDO PROCESO COMPLETO PUNTO 1"
echo "========================================"

# --- PARTE A y B: CURVAS DE PRESION Y FLUCTUACIONES ---

echo "[1/6] Compilando código principal (main.f90)..."
gfortran main.f90 -o simulacion.x
if [ $? -ne 0 ]; then echo "Error compilando main.f90"; exit 1; fi

echo "[2/6] Corriendo barrido de densidades (Punto 1.a)..."
# Lista de densidades: bajas, transición y altas
densidades="0.001 0.01 0.1 0.15 0.22 0.29 0.36 0.43 0.5 0.57 0.64 0.71 0.78 0.8 0.9 1.0"

for rho in $densidades
do
    echo "  -> Simulando Rho = $rho ..."
    ./simulacion.x $rho > "datos_rho_${rho}.txt"
done

echo "[3/6] Generando resumen de datos..."
python3 generar_resumen.py

echo "[4/6] Creando gráficos 1.a y 1.b..."
python3 graficar_comparacion.py
python3 1b_grafico_fluctuaciones.py

# --- PARTE C: VISUALIZACION ---

echo "[5/6] Compilando código de video (1c_simulacion_video.f90)..."
gfortran 1c_simulacion_video.f90 -o simulacion_1c.x
if [ $? -ne 0 ]; then echo "Error compilando video"; exit 1; fi

echo "[6/6] Generando videos y visualización 1.c..."
# Caso Gas
./simulacion_1c.x 0.05
mv trayectoria_temp.xyz 1c_video_gas.xyz
# Caso Coexistencia
./simulacion_1c.x 0.30
mv trayectoria_temp.xyz 1c_video_coexistencia.xyz
# Caso Liquido
./simulacion_1c.x 0.85
mv trayectoria_temp.xyz 1c_video_liquido.xyz

# Graficar
python3 1c_visualizador_final.py

echo "========================================"
echo " ¡LISTO! Revisa los archivos .png generados."
echo "========================================"
