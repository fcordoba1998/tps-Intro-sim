#!/bin/bash

# ==========================================================
#         SCRIPT PARA BARRIDO DE TEMPERATURAS
# ==========================================================

# Limpiamos el archivo de resultados anterior para empezar de cero
echo "Limpiando archivos de resultados anteriores..."
rm -f results.dat

# Creamos la cabecera del archivo de datos para que sea fácil de leer
echo "# T        <|M|>/N        <E>/N" > results.dat

# Definimos los parámetros de la simulación
# ¡Puedes hacer estos números más grandes para una mejor estadística!
EQUIL_STEPS=2000
MEASURE_STEPS=10000

# Bucle principal: va desde T=1.0 hasta T=4.0, en pasos de 0.1
# 'seq' es un comando que genera una secuencia de números.
echo "Iniciando barrido de temperaturas..."
for T in $(seq 1.0 0.05 4.0)
do
    # 1. Creamos el archivo de entrada para la temperatura actual
    echo "$T" > ising_input.dat
    echo "$EQUIL_STEPS" >> ising_input.dat
    echo "$MEASURE_STEPS" >> ising_input.dat

    # 2. Ejecutamos la simulación y guardamos la última línea de la salida
    #    - './ising_2d' corre el programa
    #    - '|' (pipe) envía la salida del programa al siguiente comando
    #    - 'tail -n 1' toma solo la última línea de esa salida
    #    - '>> results.dat' agrega esa línea al final de nuestro archivo de resultados
    echo "Corriendo simulación para T = $T ..."
    ./ising_2d | tail -n 1 >> results.dat
done

echo "¡Simulación completada! Los resultados están en 'results.dat'."
echo "Ahora puedes graficar los datos con Gnuplot."
