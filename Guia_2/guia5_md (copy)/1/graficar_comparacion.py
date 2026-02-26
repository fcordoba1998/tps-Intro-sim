import matplotlib.pyplot as plt
import numpy as np

# --- 1. Datos de Referencia (Johnson et al. 1993, T*=1.1) ---
# Estos son valores aproximados de la Ecuación de Estado para T=1.1
rho_ref = [0.001, 0.05, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.65, 0.7, 0.75, 0.8, 0.85, 0.9]
p_ref   = [0.001, 0.046, 0.083, 0.13, 0.16, 0.17, 0.16, 0.18, 0.25, 0.41, 0.78, 1.45, 2.60, 4.40]

# --- 2. Cargar tus datos de simulacion ---
print("Leyendo datos de resumen_presion_densidad.txt...")
try:
    # Salta la primera fila (header)
    data = np.loadtxt('resumen_presion_densidad.txt', skiprows=1, delimiter=',')
    
    # Asignar columnas (asegurate que coincida con tu archivo: Rho, Presion, etc)
    # Tu archivo tiene formato: Rho, Presion, Fluctuacion, Temp
    rho_sim = data[:, 0]
    p_sim   = data[:, 1]
    
except Exception as e:
    print("Error leyendo el archivo. Asegurate que existe 'resumen_presion_densidad.txt'")
    print("Detalle del error: {}".format(e))
    exit()

# --- 3. Graficar ---
plt.figure(figsize=(8, 6))

# Graficar Referencia (Linea Roja)
plt.plot(rho_ref, p_ref, 'r-', linewidth=2, label='Referencia (Johnson 1993)')

# Graficar Tus Simulaciones (Puntos Azules)
plt.plot(rho_sim, p_sim, 'bo', markersize=8, label='Tus Simulaciones')

# Etiquetas y Titulos
plt.xlabel('Densidad (rho*)')
plt.ylabel('Presion (P*)')
plt.title('Punto 1.a: Isotermas de LJ (T*=1.1)')
plt.legend()
plt.grid(True)

# Guardar
nombre_archivo = 'comparacion_1a.png'
plt.savefig(nombre_archivo)
print("Grafico guardado exitosamente como: {}".format(nombre_archivo))
