# ==========================================================
#      SCRIPT PARA GRAFICAR FRACCION DE ACEPTACION vs. T
# ==========================================================

set terminal pngcairo size 800,600 enhanced font 'Verdana,10'
set output 'aceptacion_vs_T.png'

set title "Fraccion de Aceptacion de MC vs. Temperatura (Ising 2D)"
set xlabel "Temperatura (T/J)"
set ylabel "Fraccion de Pasos Aceptados"
set grid

set xrange [1.0:4.0]
set yrange [0:1.0]
set key inside bottom right

# Usamos la versión de la línea de Tc que ya sabemos que funciona
set arrow from 2.269, 0 to 2.269, 1.0 nohead lc "red" lw 2

# Graficamos la columna 1 (T) vs la columna 4 (Aceptacion)
plot 'results.dat' using 1:4 with points pt 7 ps 1.5 lc "purple" title "Datos Simulados", \
     '' using 1:4 smooth csplines with lines lw 2 lc "dark-violet" title "Curva Suavizada", \
     NaN title "Tc (teorica) = 2.269" with lines lc "red" lw 2


