#!/bin/bash

# Este script automatiza la simulación para L=30 y L=60
# modificando el archivo fuente antes de cada compilación.

# --- INSTRUCCIONES ---
# Reemplaza el contenido de tu p3.sh con este código y ejecútalo.
# ---------------------

# Crear directorios si no existen
mkdir -p resultados_L30
mkdir -p resultados_L60

# --- SIMULACIÓN PARA L=30 ---
echo "⚙️  Preparando simulación para L=30..."
# Usamos 'sed' para buscar la línea de 'parameter :: L' y cambiar el valor a 30.
sed -i 's/parameter :: L = .*/parameter :: L = 30/' ising_final.f90
echo "Compilando para L=30..."
gfortran ziggurat.f90 ising_final.f90 -o ising_sim_30

# Verificar si la compilación fue exitosa
if [ $? -ne 0 ]; then echo "❌ Error de compilación para L=30."; exit 1; fi

echo "Ejecutando para L=30..."
./ising_sim_30
# Movemos y renombramos el archivo de resultados a su carpeta
mv resultados.txt resultados_L30/resultados.txt
echo "✅ Resultados para L=30 guardados."


# --- SIMULACIÓN PARA L=60 ---
echo "⚙️  Preparando simulación para L=60..."
# Cambiamos el valor de vuelta a 60
sed -i 's/parameter :: L = .*/parameter :: L = 60/' ising_final.f90
echo "Compilando para L=60..."
gfortran ziggurat.f90 ising_final.f90 -o ising_sim_60

# Verificar si la compilación fue exitosa
if [ $? -ne 0 ]; then echo "❌ Error de compilación para L=60."; exit 1; fi

echo "Ejecutando para L=60..."
./ising_sim_60
mv resultados.txt resultados_L60/resultados.txt
echo "✅ Resultados para L=60 guardados."


# --- GENERAR GRÁFICOS ---
echo "📊 Generando gráficos comparativos..."
gnuplot script_graficos.gp

echo "🎉 ¡Proceso finalizado!"
