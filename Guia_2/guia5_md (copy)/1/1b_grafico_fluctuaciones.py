import matplotlib.pyplot as plt
import numpy as np

# --- 1. Leer tus datos generados en el punto 1.a ---
print("Leyendo datos de fluctuaciones del archivo resumen...")
try:
    # Usamos delimiter=',' porque tu script anterior guardó con comas
    data = np.loadtxt('resumen_presion_densidad.txt', skiprows=1, delimiter=',')
    
    rho = data[:, 0]      # Columna 0: Densidad
    fluct = data[:, 2]    # Columna 2: Fluctuacion (sigma_p)
    
except Exception as e:
    print("Error leyendo archivo. Verifica que 'resumen_presion_densidad.txt' exista.")
    print("Detalle: {}".format(e))
    exit()

# --- 2. Graficar ---
plt.figure(figsize=(8, 6))

# Graficar puntos conectados
plt.plot(rho, fluct, 'o-', color='purple', linewidth=2, label='Fluctuacion de Presion')

# --- 3. Marcar la Zona de la "Campana" (Segun Fig 6 referencia) ---
# A T=1.1, la zona de mezcla liquido-gas esta entre 0.1 y 0.65 aprox
plt.axvspan(0.1, 0.65, color='gray', alpha=0.2, label='Zona Coexistencia (Fig. 6)')

# Etiquetas
plt.xlabel('Densidad (rho*)')
plt.ylabel('Fluctuacion de Presion (sigma_p)')
plt.title('Punto 1.b: Fluctuaciones vs Densidad (T*=1.1)')
plt.legend()
plt.grid(True)

# Guardar con nombre ordenado
nombre_salida = '1b_fluctuaciones.png'
plt.savefig(nombre_salida)
print("Grafico guardado como: {}".format(nombre_salida))
