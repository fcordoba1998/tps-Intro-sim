#!/bin/bash

# Este script automatiza la compilación, ejecución y graficación
# de la simulación del modelo de Ising 2D.

# --- INSTRUCCIONES ---
# 1. Guarda este código en un archivo llamado p1.sh.
# 2. Coloca el archivo p1.sh en el directorio que contiene la carpeta 'guia'.
# 3. Abre una terminal y dale permisos de ejecución con: chmod +x p1.sh
# 4. Ejecútalo desde esa misma ubicación con: ./p1.sh
# ---------------------

# 1. Navegar al directorio de trabajo
echo "Accediendo a la carpeta guia/p1..."
cd guia/p1

# 2. Compilar los archivos Fortran
echo "Compilando el código fuente (ising_2d.f90 y ziggurat.f90)..."
gfortran ziggurat.f90 ising_2d.f90 -o ising_2d

# Verificar si la compilación fue exitosa antes de continuar
if [ $? -eq 0 ]; then
    echo "Compilación exitosa."

    # 3. Ejecutar la simulación para generar los datos actualizados
    #    (Este paso es crucial y no estaba en tu lista original)
    echo "Ejecutando la simulación './ising_2d'..."
    ./ising_2d

    # 4. Generar los gráficos con gnuplot
    echo "Generando los gráficos..."
    gnuplot plot.gp
    gnuplot graficar_aceptacion.gp
    gnuplot plot_energia.gp

    echo "¡Proceso finalizado! Los gráficos han sido actualizados. 👍"
else
    echo "Error: La compilación falló. Revisa el código fuente."
fi
