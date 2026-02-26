#!/bin/bash

# Este script procesa los resultados para obtener los datos
# necesarios para el ajuste del exponente beta y luego genera el gráfico.

# Variable con el valor de Tc que encontramos
TC=2.3000

echo "Procesando datos para el ajuste del exponente beta..."

# Usamos awk para procesar el archivo de resultados
# 1. Filtramos las líneas: solo nos quedamos con las T < Tc
# 2. Para esas líneas, calculamos log(Tc - T) y log(M)
# 3. Guardamos el resultado en un nuevo archivo: datos_fit.txt
awk -v tc="$TC" '
    # El bloque BEGIN se ejecuta una vez, antes de leer el archivo
    BEGIN { print "# log(Tc-T)    log(M)" }

    # Este bloque se ejecuta para cada línea del archivo
    # $1 es la columna 1 (T), $2 es la columna 2 (M)
    # La condición /^#/ evita que se procese la línea del encabezado
    $1 < tc && !/^#/ {
        # Nos aseguramos que M y (tc-T) no sean cero para evitar errores de logaritmo
        if ($2 > 0 && (tc - $1) > 0) {
            x = log(tc - $1)
            y = log($2)
            print x, y
        }
    }
' resultados.txt > datos_fit.txt

echo "Archivo 'datos_fit.txt' creado."

# 4. Generar el gráfico con gnuplot usando el archivo recién creado
echo "📊 Generando el gráfico del ajuste..."
gnuplot hacer_fit.gp
# -------------

echo "¡Proceso finalizado! Archivo de datos y gráfico generados. 👍"
