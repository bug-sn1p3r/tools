#!/bin/bash

# unique domain
function procesar_dominio {
    local dominio="$1"
    local output_dir="/home/kali/c0d3s/bash/wayb"
    local output_file="$output_dir/$dominio.txt"

    mkdir -p "$output_dir"

    # HTTP request
    if curl -sS --compressed \
        -H "User-Agent: Wayback-URL-Collector/1.0" \
        -H "Accept: text/plain, application/json, */*;q=0.8" \
        -H "Accept-Language: en-US,en;q=0.9,es;q=0.8" \
        -H "Cache-Control: no-cache" \
        --connect-timeout 15 \
        --max-time 120 \
        --retry 3 \
        --retry-delay 5 \
        --fail \
        --get "https://web.archive.org/cdx/search/cdx" \
        --data-urlencode "url=*.$dominio" \
        --data-urlencode "fl=original" \
        --data-urlencode "collapse=urlkey" \
        -o "$output_file"; then

        echo "[+] Domain: $dominio"
        echo "[+] Output: $output_file"
        echo "[+] URLs: $(wc -l < "$output_file")"
        echo "[+] Done!"
    else
        echo "[-] Request failed: $dominio" >&2
        return 1
    fi
}

# parsear
while getopts ":d:f:h" opt; do
    case $opt in
        d)
            modo="single"
            dominio="$OPTARG"
            ;;
        f)
            modo="file"
            archivo="$OPTARG"
            ;;
        h)
            echo "Uso: $0 [-d dominio.com] [-f lista_dominios.txt]"
            echo "  -d dominio.com : Procesar un solo dominio"
            echo "  -f lista_dominios.txt : Procesar una lista de dominios desde un archivo"
            exit 0
            ;;
        \?)
            echo "Opción inválida: -$OPTARG" >&2
            exit 1
            ;;
        :)
            echo "La opción -$OPTARG requiere un argumento." >&2
            exit 1
            ;;
    esac
done

# manejo de excepcion
if [ -z "$modo" ]; then
    echo "Debe especificar una opción. Use -h para ayuda."
    exit 1
fi

# run
if [ "$modo" = "single" ]; then
    procesar_dominio "$dominio"
elif [ "$modo" = "file" ]; then
    if [ ! -f "$archivo" ]; then
        echo "El archivo $archivo no existe."
        exit 1
    fi

    while IFS= read -r dominio; do
        echo "Procesando $dominio..."
        procesar_dominio "$dominio"
    done < "$archivo"
fi
