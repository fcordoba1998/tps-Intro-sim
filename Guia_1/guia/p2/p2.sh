#!/bin/bash

# ===================================================================
#   SCRIPT DE AUTOMATIZACIÓN PARA SIMULACIÓN DE FÍSICA
# ===================================================================
# Este script realiza las siguientes acciones en orden:
# 1. Limpia los archivos ejecutables y compilados de una corrida anterior.
# 2. Compila los programas de Fortran (ziggurat, 2a, generar_lista).
# 3. Ejecuta los programas compilados para generar los archivos de datos.
# 4. Utiliza Gnuplot para generar los gráficos a partir de los datos.
# 5. Limpia los archivos intermedios de compilación.
# ===================================================================

# -- Colores para la salida en la terminal --
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # Sin color

# -- PASO 0: Limpieza inicial --
echo -e "${YELLOW}🧹 Limpiando archivos de ejecuciones anteriores...${NC}"
rm -f 2a generar_lista *.o *.mod

# -- PASO 1: Compilación --
echo -e "\n${YELLOW}⚙️  Iniciando compilación con gfortran...${NC}"

# Compila el módulo de números aleatorios primero
gfortran -c ziggurat.f90
if [ $? -ne 0 ]; then echo "Error compilando ziggurat.f90"; exit 1; fi

# Compila el programa principal y lo enlaza con el módulo
gfortran 2a.f90 ziggurat.o -o 2a
if [ $? -ne 0 ]; then echo "Error compilando 2a.f90"; exit 1; fi

# Compila el programa para generar listas y lo enlaza
gfortran generar_lista.f90 ziggurat.o -o generar_lista
if [ $? -ne 0 ]; then echo "Error compilando generar_lista.f90"; exit 1; fi

echo -e "${GREEN}✅ Compilación finalizada exitosamente.${NC}"

# -- PASO 2: Ejecución --
echo -e "\n${YELLOW}🚀 Ejecutando simulaciones para generar datos...${NC}"

# Ejecuta los binarios
./2a
./generar_lista

echo -e "${GREEN}✅ Archivos de datos generados.${NC}"

# -- PASO 3: Graficación --
echo -e "\n${YELLOW}📊 Generando gráficos con Gnuplot...${NC}"
gnuplot graficar_histogramas.gp

echo -e "${GREEN}✅ Gráficos creados.${NC}"

# -- PASO 4: Limpieza final --
echo -e "\n${YELLOW}✨ Limpiando archivos intermedios (.o, .mod)...${NC}"
rm -f *.o *.mod

echo -e "\n${GREEN}🎉 ¡Proceso completado! Todo listo para revisar los resultados.${NC}"
