# ==========================================================
#         SCRIPT PARA GRAFICAR HISTOGRAMAS (DATOS CRUDOS)
# ==========================================================

# --- Configuración para T=1.5 (Baja Temperatura) ---
set terminal pngcairo size 1000,500 enhanced font 'Verdana,10'
set output 'histograma_T1.5.png'
set multiplot layout 1,2 title "Distribución de Estados a Baja Temperatura (T=1.5)"

# Histograma de Energía
set title "Energía"
set xlabel "Energía Total (E)"
set ylabel "Frecuencia"
set style fill solid 0.5
ancho_bin_E = 4
bin(x,width) = width*floor(x/width)
# --- CAMBIO: Lee la lista cruda y calcula el histograma ---
plot 'lista_datos_T1.50.dat' using (bin($1,ancho_bin_E)):(1.0) smooth frequency with boxes notitle

# Histograma de Magnetización
set title "Magnetización"
set xlabel "Magnetización Total (M)"
set ylabel "Frecuencia"
ancho_bin_M = 10
bin(x,width) = width*floor(x/width)
# --- CAMBIO: Lee la lista cruda y calcula el histograma ---
plot 'lista_datos_T1.50.dat' using (bin($2,ancho_bin_M)):(1.0) smooth frequency with boxes notitle

unset multiplot

# --- Configuración para T=2.27 (Temperatura Crítica) ---
set terminal pngcairo size 1000,500 enhanced font 'Verdana,10'
set output 'histograma_T2.27.png'
set multiplot layout 1,2 title "Distribución de Estados en la Temperatura Crítica (T=2.27)"

# Histograma de Energía
set title "Energía"
set xlabel "Energía Total (E)"
set ylabel "Frecuencia"
ancho_bin_E = 20
bin(x,width) = width*floor(x/width)
# --- CAMBIO: Lee la lista cruda y calcula el histograma ---
plot 'lista_datos_T2.27.dat' using (bin($1,ancho_bin_E)):(1.0) smooth frequency with boxes notitle

# Histograma de Magnetización
set title "Magnetización"
set xlabel "Magnetización Total (M)"
set ylabel "Frecuencia"
ancho_bin_M = 40
bin(x,width) = width*floor(x/width)
# --- CAMBIO: Lee la lista cruda y calcula el histograma ---
plot 'lista_datos_T2.27.dat' using (bin($2,ancho_bin_M)):(1.0) smooth frequency with boxes notitle

unset multiplot

print "Gráficos de histogramas generados."
