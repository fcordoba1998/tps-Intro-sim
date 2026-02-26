# --- Configuración General ---
set terminal pngcairo enhanced font "Verdana,10" size 800,600
set key top right
set grid
set xlabel "Temperatura (T)"

# --- Gráfico 1: Magnetización vs Temperatura ---
set output 'M_vs_T.png'
set ylabel "Magnetización por Spin <|M|/N>"
set title "Magnetización vs. Temperatura"
plot 'resultados_L30/resultados.txt' using 1:2 with linespoints title 'L=30', \
     'resultados_L60/resultados.txt' using 1:2 with linespoints title 'L=60'

# --- Gráfico 2: Calor Específico vs Temperatura ---
set output 'Cv_vs_T.png'
set ylabel "Calor Específico (c_v)"
set title "Calor Específico vs. Temperatura"
plot 'resultados_L30/resultados.txt' using 1:4 with linespoints title 'L=30', \
     'resultados_L60/resultados.txt' using 1:4 with linespoints title 'L=60'

# --- Gráfico 3: Susceptibilidad vs Temperatura ---
set output 'Chi_vs_T.png'
set ylabel "Susceptibilidad Magnética (χ)"
set title "Susceptibilidad Magnética vs. Temperatura"
plot 'resultados_L30/resultados.txt' using 1:5 with linespoints title 'L=30', \
     'resultados_L60/resultados.txt' using 1:5 with linespoints title 'L=60'

print "Gráficos generados: M_vs_T.png, Cv_vs_T.png, Chi_vs_T.png"
