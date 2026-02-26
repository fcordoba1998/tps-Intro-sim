import glob
import numpy as np
import matplotlib.pyplot as plt

# --- CONFIGURACION ---
archivos = glob.glob('2_datos_T_*.txt')
archivos.sort()

temperaturas = []
presiones_promedio = []
fluctuaciones = []

print("Procesando archivos...")

output = open('2_resumen_T.txt', 'w')
output.write("T,Presion_Media,Fluctuacion\n")

for f in archivos:
    try:
        # Extraer temperatura del nombre
        part1 = f.split('T_')[1]
        t_text = part1.replace('.txt', '')
        t_val = float(t_text)
        
        # --- CORRECCION AQUI ---
        # skiprows=1 le dice que ignore la frase "Punto 2: Simulando..." del principio
        data = np.loadtxt(f, skiprows=1)
        
        # Si el archivo esta vacio o tiene 1 sola linea, evitar error
        if data.ndim == 1: data = data.reshape(1, -1)
        if data.size == 0: continue

        # Usamos la segunda mitad de los datos
        mitad = int(len(data) / 2)
        presion_equilibrada = data[mitad:, 1] # Columna 1 es Presion
        
        p_mean = np.mean(presion_equilibrada)
        p_std = np.std(presion_equilibrada)
        
        temperaturas.append(t_val)
        presiones_promedio.append(p_mean)
        fluctuaciones.append(p_std)
        
        linea = "{:.2f},{:.4f},{:.4f}\n".format(t_val, p_mean, p_std)
        output.write(linea)
        print("T={:.2f} -> P={:.4f}".format(t_val, p_mean))
        
    except Exception as e:
        print("Saltando archivo {}: {}".format(f, e))

output.close()

# --- GRAFICAR ---
if len(temperaturas) > 0:
    # Ordenar por temperatura
    listas_unidas = sorted(zip(temperaturas, presiones_promedio, fluctuaciones))
    temperaturas, presiones_promedio, fluctuaciones = zip(*listas_unidas)

    # Grafico 2.a: Presion vs T
    plt.figure(figsize=(8, 6))
    plt.plot(temperaturas, presiones_promedio, 'bo-', linewidth=2)
    plt.xlabel('Temperatura (T*)')
    plt.ylabel('Presion Media (P*)')
    plt.title('Punto 2.a: Isocora (Rho=0.4)')
    plt.grid(True)
    plt.savefig('2a_presion_vs_T.png')
    print("Grafico guardado: 2a_presion_vs_T.png")

    # Grafico 2.b: Fluctuaciones vs T
    plt.figure(figsize=(8, 6))
    plt.plot(temperaturas, fluctuaciones, 'rs-', linewidth=2)
    plt.xlabel('Temperatura (T*)')
    plt.ylabel('Fluctuacion de Presion (sigma_P)')
    plt.title('Punto 2.b: Fluctuaciones vs T (Rho=0.4)')
    plt.grid(True)
    plt.savefig('2b_fluctuaciones_vs_T.png')
    print("Grafico guardado: 2b_fluctuaciones_vs_T.png")
else:
    print("No se pudieron procesar datos validos.")
