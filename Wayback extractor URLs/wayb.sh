#!/bin/bash

# unique domain
function procesar_dominio {
    dominio="$1"
    output_dir="/home/kali/c0d3s/bash/wayb"
    output_file="$output_dir/$dominio.txt"

    # directorio de salida si no existe
    mkdir -p "$output_dir"

    # save results
    curl -s "https://web.archive.org/cdx/search/cdx?url=*.$dominio&fl=original&collapse=urlkey" -o "$output_file"

    # info
    echo "Done!!"
    echo "$output_file"
    echo "count"
    cat "$output_file" | wc -l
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
