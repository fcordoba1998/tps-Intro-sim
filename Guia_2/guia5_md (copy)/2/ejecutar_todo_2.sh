#!/bin/bash
echo "========================================"
echo " INICIANDO PROCESO COMPLETO PUNTO 2"
echo "========================================"

# --- PARTE A y B: BARRIDO DE TEMPERATURA ---

echo "[1/5] Compilando código principal (2_main.f90)..."
gfortran 2_main.f90 -o simulacion_2.x
if [ $? -ne 0 ]; then echo "Error compilando 2_main.f90"; exit 1; fi

echo "[2/5] Corriendo barrido de temperaturas (0.7 a 1.4)..."
temperaturas="0.7 0.77 0.85 0.92 1.0 1.08 1.15 1.23 1.3 1.4"

for T in $temperaturas
do
    echo "  -> Simulando T = $T ..."
    ./simulacion_2.x $T > "2_datos_T_${T}.txt"
done

echo "[3/5] Analizando datos y creando gráficos 2.a y 2.b..."
# Este script de python debe tener skiprows=1 para ignorar el texto de bienvenida
python3 2_analisis_datos.py

# --- PARTE C: COMPARACION VISUAL ---

echo "[4/5] Compilando código de video (2c_video.f90)..."
gfortran 2c_video.f90 -o video_2c.x
if [ $? -ne 0 ]; then echo "Error compilando video 2c"; exit 1; fi

echo "[5/5] Generando comparación visual T baja vs T alta..."
# T Baja
./video_2c.x 0.7
mv trayectoria_temp.xyz 2c_video_T0.7.xyz
# T Alta
./video_2c.x 1.4
mv trayectoria_temp.xyz 2c_video_T1.4.xyz

# Graficar
python3 2c_visualizador.py

echo "========================================"
echo " ¡LISTO! Revisa los archivos 2a_*.png, 2b_*.png y 2c_*.png."
echo "========================================"
