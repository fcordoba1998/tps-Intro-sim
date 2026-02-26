#!/bin/bash

# --- Script para analizar la Temperatura Crítica de la simulación de Ising ---

echo "======================================================"
echo "    Análisis de la Temperatura Crítica (Punto 4)      "
echo "======================================================"

# --- VARIABLES ---
# Archivo de datos a analizar
archivo_datos="resultados.txt"
# Valor teórico exacto de Tc para comparar
T_exacta=2.269

# --- PROCESAMIENTO ---
# 1. Encontrar la línea con el valor máximo en la 5ta columna (chi)
#    y guardarla en una variable.
linea_max_chi=$(sort -k5 -n -r $archivo_datos | head -n 1)

# 2. Extraer la Tc (columna 1) y el valor de chi (columna 5) de esa línea.
#    'awk' es una herramienta para procesar texto por columnas.
T_estimada=$(echo $linea_max_chi | awk '{print $1}')
chi_max=$(echo $linea_max_chi | awk '{print $5}')

# 3. Calcular el error porcentual.
#    'bc -l' es una calculadora de terminal que puede usar decimales.
error=$(echo "scale=4; 100 * ( ($T_estimada - $T_exacta) / $T_exacta )" | bc -l)
error_abs=$(echo "scale=4; sqrt($error^2)" | bc -l) # Tomamos el valor absoluto

# --- MOSTRAR RESULTADOS EN CONSOLA ---
echo
echo "Analizando el archivo: $archivo_datos"
echo
echo "El pico de susceptibilidad magnética (χ) es: $chi_max"
echo "Este pico ocurre a la temperatura:"
echo "  -> T_c (estimada) = $T_estimada"
echo
echo "Comparando con el valor teórico (T_c = $T_exacta)..."
echo
echo "  -> Error porcentual: $error_abs %"
echo
echo "======================================================"
