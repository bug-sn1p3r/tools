Script Bash para extraer URLs históricas de un dominio usando la API CDX de
Internet Archive (Wayback Machine), con el objetivo de recolectar endpoints,
parámetros y rutas antiguas como punto de partida para reconocimiento web.

chmod +x wayback.sh

# Un solo dominio
./wayback.sh -d ejemplo.com

# Lista de dominios (uno por línea)
./wayback.sh -f dominios.txt

# Ayuda
./wayback.sh -h

## Salida

Guarda una línea por URL en `/home/wayb/<dominio>.txt` (se crea el directorio si
no existe) y muestra al final la ruta del archivo y el número de líneas
obtenidas.

## Requisitos

- `bash`
- `curl`
