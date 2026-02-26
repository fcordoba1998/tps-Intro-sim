import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D
import numpy as np

casos = [
    {'file': '2c_video_T0.7.xyz', 'title': 'Baja Temp (T=0.7)', 'rho': 0.4},
    {'file': '2c_video_T1.4.xyz', 'title': 'Alta Temp (T=1.4)', 'rho': 0.4}
]

N_particulas = 200

def leer_ultima_foto(nombre_archivo):
    coords = []
    try:
        with open(nombre_archivo, 'r') as f:
            lines = f.readlines()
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

fig = plt.figure(figsize=(12, 6))

for i, caso in enumerate(casos):
    ax = fig.add_subplot(1, 2, i+1, projection='3d')
    coords = leer_ultima_foto(caso['file'])
    
    L_box = (float(N_particulas) / caso['rho'])**(1.0/3.0)
    
    if coords is not None and len(coords) > 0:
        # T=0.7 azul (frio), T=1.4 rojo (caliente)
        color = 'blue' if i==0 else 'red'
        ax.scatter(coords[:,0], coords[:,1], coords[:,2], s=25, c=color, alpha=0.6, edgecolors='k')
        print("Graficando {}".format(caso['title']))
    
    ax.set_xlim(0, L_box)
    ax.set_ylim(0, L_box)
    ax.set_zlim(0, L_box)
    ax.set_title(caso['title'])
    ax.set_xlabel('X')

plt.tight_layout()
plt.savefig('2c_comparacion_estados.png')
print("Imagen generada: 2c_comparacion_estados.png")
