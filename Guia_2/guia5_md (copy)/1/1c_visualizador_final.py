import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D
import numpy as np

# Configuración: Archivo, Titulo, Densidad (para calcular L)
casos = [
    {'file': '1c_video_gas.xyz',          'title': 'Gas (Rho=0.05)',          'rho': 0.05},
    {'file': '1c_video_coexistencia.xyz', 'title': 'Coexistencia (Rho=0.30)', 'rho': 0.30},
    {'file': '1c_video_liquido.xyz',      'title': 'Liquido (Rho=0.85)',      'rho': 0.85}
]

N_particulas = 200

def leer_ultima_foto(nombre_archivo):
    coords = []
    try:
        with open(nombre_archivo, 'r') as f:
            lines = f.readlines()
            # Leemos de atras para adelante buscando atomos
            count = 0
            for line in reversed(lines):
                parts = line.split()
                if len(parts) >= 4 and parts[0] == 'Ar':
                    try:
                        x, y, z = float(parts[1]), float(parts[2]), float(parts[3])
                        coords.append([x, y, z])
                        count += 1
                    except: continue
                if count == N_particulas: break
        return np.array(coords)
    except:
        return None

fig = plt.figure(figsize=(15, 5))

for i, caso in enumerate(casos):
    ax = fig.add_subplot(1, 3, i+1, projection='3d')
    coords = leer_ultima_foto(caso['file'])
    
    # Calcular el lado de la caja L real
    L_box = (float(N_particulas) / caso['rho'])**(1.0/3.0)
    
    if coords is not None and len(coords) > 0:
        # Dibujar particulas
        ax.scatter(coords[:,0], coords[:,1], coords[:,2], s=20, c='blue', alpha=0.6, edgecolors='k')
        # CORRECCION: Usamos .format() en lugar de f-string
        print("Graficando {} - Lado caja: {:.2f}".format(caso['title'], L_box))
    else:
        ax.text(L_box/2, L_box/2, L_box/2, "Error leyendo datos", color='red')

    # --- CORRECCION DE ESCALA: Forzar limites de la caja ---
    ax.set_xlim(0, L_box)
    ax.set_ylim(0, L_box)
    ax.set_zlim(0, L_box)
    
    ax.set_title(caso['title'])
    ax.set_xlabel('X')
    ax.set_ylabel('Y')
    ax.set_zlabel('Z')

plt.tight_layout()
plt.savefig('1c_ilustracion_estados.png')
print("Exito! Imagen generada: 1c_ilustracion_estados.png")
