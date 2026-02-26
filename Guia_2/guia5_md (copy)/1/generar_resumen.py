import glob
import numpy as np

# Buscar todos los archivos de datos
files = glob.glob('datos_rho_*.txt')
files.sort() # Ordenarlos para que quede prolijo

print("Encontrados {} archivos de datos. Procesando...".format(len(files)))

# Abrir el archivo resumen para escribir
output = open('resumen_presion_densidad.txt', 'w')
# Escribimos el encabezado: Rho, Presion_Media, Fluctuacion, Temperatura
output.write("Rho,Presion,Fluctuacion,Temp\n")

for f in files:
    try:
        # 1. Extraer la densidad del nombre del archivo (ej: datos_rho_0.8.txt)
        # Esto corta el nombre para quedarse solo con el numero
        rho_text = f.split('rho_')[1].replace('.txt', '')
        rho = float(rho_text)

        # 2. Leer los datos del archivo
        # Asumimos que las columnas son: Step, Presion, Energia
        data = np.loadtxt(f)
        
        # Si el archivo tiene pocos datos, saltar
        if data.size == 0: continue
        # Si es una sola linea, ajustar formato
        if data.ndim == 1: data = data.reshape(1, -1)

        # 3. Calcular Promedios
        # Tomamos la columna 1 (Presion). 
        # Usamos solo la segunda mitad de los datos para asegurar que el sistema este equilibrado
        presiones = data[:, 1]
        mitad = int(len(presiones) / 2)
        
        p_media = np.mean(presiones[mitad:])
        p_fluc = np.std(presiones[mitad:]) # Esto nos servira para el punto 1.b despues!

        # 4. Guardar en el resumen
        # Formato: rho, presion, fluctuacion, temperatura(1.1)
        output.write("{},{},{},1.1\n".format(rho, p_media, p_fluc))
        print("Rho: {} -> Presion: {:.4f}".format(rho, p_media))

    except Exception as e:
        print("Error procesando archivo {}: {}".format(f, e))

output.close()
print("\n¡Listo! Archivo 'resumen_presion_densidad.txt' creado.")
