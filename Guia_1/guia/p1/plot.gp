# ==========================================================
#             SCRIPT PARA GRAFICAR CON GNUPLOT
# ==========================================================

# --- Configuración del archivo de salida ---
set terminal pngcairo size 800,600 enhanced font 'Verdana,10'
set output 'magnetizacion_vs_T.png'

# --- Títulos y etiquetas ---
set title "Magnetización Media vs. Temperatura (Modelo de Ising 2D, 30x30)"
set xlabel "Temperatura (T/J)"
set ylabel "Magnetización por Spin <|M|/N>"
set grid

# --- Rango y estilo ---
set xrange [1.0:4.0]
set yrange [0:1.1]
set key top right

# --- Línea de la Temperatura Crítica ---

set arrow from 2.269,0 to 2.269,1.1 nohead lc "red" lw 2

# --- El comando para graficar ---
plot 'results.dat' using 1:2 with points pt 7 ps 1.5 lc "blue" title "Datos Simulados", \
     '' using 1:2 smooth csplines with lines lw 2 lc "dark-blue" title "Curva Suavizada", \
     NaN title "Tc (teórica) = 2.269" with lines lc "red" lw 2
