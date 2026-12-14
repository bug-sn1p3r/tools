# js-sensitive-paths
Extractor de rutas sensibles a partir de archivos JavaScript. Lee una lista de
URLs de `.js`, aplica un regex sobre el cuerpo de cada archivo, filtra las rutas
que contienen palabras clave (`admin`, `api`, `auth`, `internal`, `config`...) y
guarda las únicas del dominio base.
## Instalación
```bash
pip install requests colorama
```
## Uso
```bash
# Por defecto: lee urls_js.txt y escribe sensitive_paths.txt
python3 js_sensitive_paths.py
# Archivos explícitos + progreso
python3 js_sensitive_paths.py -i urls_js.txt -o rutas.txt -v
```
## Salida
- Consola: progreso por URL, rutas encontradas en verde/cian y aviso cuando no
  hay coincidencias.
- Archivo: cabecera `Sensitive paths found:` y una URL absoluta por línea,
  ordenadas alfabéticamente y sin duplicados.
## Flujo recomendado
```bash
# 1. Recolectar JS del alcance
cat scope.txt | httpx -silent -mc 200 | gau | grep -Ei '\.js($|\?)' > urls_js.txt
# 2. Extraer rutas
python3 js_sensitive_paths.py -i urls_js.txt -o rutas.txt -v
# 3. Validar estado de cada ruta
grep -Eo 'https://[^ ]+' rutas.txt | httpx -silent -mc 200,401,403 -title
```
