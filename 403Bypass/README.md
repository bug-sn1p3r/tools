# 403_bypass.sh
Script Bash para detectar rutas protegidas que pueden saltarse con **401/403
bypass**: mutaciones de path/URL y cabeceras de confianza (`X-Forwarded-For`,
`X-Original-URL`, etc.). Para cada variante imprime el código HTTP y el tamaño
de respuesta, y lo registra en un archivo de resultados.
## Uso
```bash
chmod +x 403_bypass.sh
# Una sola URL
./403_bypass.sh https://objetivo.com/admin
# Varias URLs en línea de comandos
./403_bypass.sh https://objetivo.com/admin https://objetivo.com/api/users
# Lista desde archivo + salida personalizada
./403_bypass.sh -file urls.txt -output resultados.txt
# Sin argumentos muestra el banner de ayuda
./403_bypass.sh
```
## Salida
- Consola: una línea por prueba con `url : <http_code>,<size_download> (técnica)`.
- Archivo: las mismas líneas en formato `url : codigo,tamaño (metodo)`, por
  defecto en `~/home/401-3_bypass/resultados.txt` (ruta configurable con
  `-output`).
## Técnicas incluidas
Mutación de ruta: `/%2e`, `/.`, `//`, `/./`, `/..;/`, `/%20`, `/%09`, `/?`,
`/#`, `.html`, `/.php`, `.json`, `/*`, `/;/.`
Cabeceras y métodos: `X-Original-URL`, `X-Custom-IP-Authorization: 127.0.0.1`,
`X-Forwarded-For` (`127.0.0.1:80`, `0.0.0.0`, `http://127.0.0.1`),
`Content-Length: 0` + `POST`, `TRACE`.
## Requisitos
- `bash`
- `curl`
