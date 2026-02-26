import matplotlib.pyplot as plt
import numpy as np

# Configuración de los 4 casos
casos = [
    {'file': 'gr_casoA.txt', 'label': 'A: Gas (T=1.1, rho=0.001)',      'color': 'green',  'fmt': '--'},
    {'file': 'gr_casoB.txt', 'label': 'B: Coexistencia (T=1.1, rho=0.3)', 'color': 'orange', 'fmt': '-'},
    {'file': 'gr_casoC.txt', 'label': 'C: Fluido Caliente (T=1.4, rho=0.3)', 'color': 'red',    'fmt': '-.'},
    {'file': 'gr_casoD.txt', 'label': 'D: Liquido Denso (T=1.1, rho=0.8)',   'color': 'blue',   'fmt': '-'}
]

plt.figure(figsize=(10, 7))

for caso in casos:
    try:
        # Cargar datos
        data = np.loadtxt(caso['file'])
        
        # Verificar que haya datos
        if data.size > 0:
            r = data[:, 0]
            gr = data[:, 1]
            
            # Graficar
            plt.plot(r, gr, linestyle=caso['fmt'], color=caso['color'], linewidth=2, label=caso['label'])
            print("Cargado: {}".format(caso['file']))
        else:
            print("Archivo vacio: {}".format(caso['file']))
            
    except Exception as e:
        print("No se pudo cargar {}: {}".format(caso['file'], e))

# Decoración del gráfico
plt.xlabel('Distancia r (sigma)', fontsize=12)
plt.ylabel('g(r)', fontsize=12)
plt.title('Punto 3: Funcion de Distribucion Radial', fontsize=14)

# Linea de referencia del Gas Ideal (g(r) = 1)
plt.axhline(1.0, color='gray', linestyle=':', linewidth=1) 

plt.legend()
plt.grid(True, alpha=0.3)

# Ajustamos los limites para ver bien los picos
plt.xlim(0, 4.0)  # Ver hasta distancia 4 sigma
plt.ylim(0, 3.5)  # Cortar picos muy altos para ver mejor el resto

plt.savefig('3_grafico_final_gr.png')
print("\n¡Exito! Grafico generado: 3_grafico_final_gr.png")
