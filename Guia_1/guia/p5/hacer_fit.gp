# --- Script de Gnuplot para ajustar el exponente beta ---

# 1. Definimos la función de una recta que queremos ajustar
f(x) = m*x + c

# 2. Le damos valores iniciales a la pendiente (m) y la ordenada (c)
#    Esto ayuda al algoritmo de ajuste.
m = 0.1
c = -1.0

# 3. El comando FIT:
#    Le decimos que ajuste los datos de 'datos_fit.txt' a la función f(x)
#    y que encuentre los mejores valores para las variables 'm' y 'c'.
fit f(x) 'datos_fit.txt' via m, c

# 4. Configuración del gráfico de salida
set terminal pngcairo enhanced font "Verdana,10" size 800,600
set output 'fit_beta.png'
set title 'Ajuste Lineal para el Exponente Crítico Beta'
set xlabel 'log(T_c - T)'
set ylabel 'log(M)'
set grid
set key top left

# 5. Graficamos los puntos de datos y la recta ajustada para ver qué tal quedó
plot 'datos_fit.txt' with points pointtype 7 title 'Datos de la simulación', \
     f(x) with lines linetype 1 linewidth 2 title sprintf("Ajuste Lineal (m = %.4f)", m)

# 6. Imprimimos el resultado final en la terminal
print "======================================================"
print "        Resultado del Ajuste para Beta (Punto 5)      "
print "======================================================"
print sprintf(" La pendiente ajustada es: m = %.4f", m)
print sprintf(" Por lo tanto, el exponente crítico es: beta = %.4f", m)
print "======================================================"
print "Gráfico guardado en 'fit_beta.png'"

