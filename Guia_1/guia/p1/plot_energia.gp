# ==========================================================
#      SCRIPT PARA GRAFICAR ENERGÍA MEDIA vs. T
# ==========================================================

# --- Configuración del archivo de salida ---
set terminal pngcairo size 800,600 enhanced font 'Verdana,10'
set output 'energia_vs_T.png'

# --- Títulos y etiquetas ---
set title "Energía Media vs. Temperatura (Modelo de Ising 2D, 30x30)"
set xlabel "Temperatura (T/J)"
set ylabel "Energía por Spin <E/N>"
set grid

# --- Rango y estilo ---
# El rango del eje Y ahora será negativo, ya que la energía es de enlace
set xrange [1.0:4.0]
set yrange [-2.0:0]
set key inside bottom right # Ponemos la leyenda en otro lugar para que no moleste

# --- Línea de la Temperatura Crítica ---
set arrow from 2.269, -2.0 to 2.269, 0 nohead lc "red" lw 2

# --- El comando para graficar ---
plot 'results.dat' using 1:3 with points pt 7 ps 1.5 lc "green" title "Datos Simulados", \
     '' using 1:3 smooth csplines with lines lw 2 lc "dark-green" title "Curva Suavizada", \
     NaN title "Tc (teórica) = 2.269" with lines lc "red" lw 2
