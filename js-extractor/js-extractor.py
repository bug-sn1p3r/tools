import requests
import re
import argparse
from urllib.parse import urljoin, urlparse
from colorama import Fore, Style, init

# Inicializar
init(autoreset=True)

def parse_arguments():
    parser = argparse.ArgumentParser(description='Extract sensitive paths from JavaScript files in bug bounty programs.')
    parser.add_argument('-i', '--input', type=str, default='urls_js.txt', help='Input file containing JS URLs.')
    parser.add_argument('-o', '--output', type=str, default='sensitive_paths.txt', help='Output file for sensitive paths.')
    parser.add_argument('-v', '--verbose', action='store_true', help='Enable verbose output.')
    return parser.parse_args()

def extract_paths_from_js(content, base_url, keywords):
    paths = re.findall(r'\/[a-zA-Z0-9_./]+', content)
    full_paths = set()
    base_domain = urlparse(base_url).netloc

    for path in paths:
        if any(keyword in path for keyword in keywords):
            full_path = urljoin(base_url, path)
            # Filtrar solo las rutas que pertenecen al dominio base
            if urlparse(full_path).netloc == base_domain:
                full_paths.add(full_path)

    return full_paths

def main():
    args = parse_arguments()

    keywords = [
        'admin', 'dashboard', 'manager', 'panel', 'settings', 'account', 'login', 'user', 
        'profile', 'config', 'secure', 'internal', 'api', 'auth', 'control', 'root', 
        'sysadmin', 'superuser', 'secret', 'hidden', 'private', 'access', 'modify', 
        'backend', 'portal', 'console', 'management', 'settings', 'configuration', 'logout', 
        'register'
    ]

    found_paths = set()
    urls = []

    # Leer las URLs del archivo de entrada
    with open(args.input, 'r') as f:
        urls = [url.strip() for url in f.readlines()]

    total_urls = len(urls)
    if total_urls == 0:
        print(Fore.RED + "No URLs found in the input file.")
        return

    # Procesar cada URL
    with open(args.output, 'w') as output_file:
        for index, url in enumerate(urls):
            try:
                if args.verbose:
                    print(Fore.YELLOW + f"[{index+1}/{total_urls}] Fetching: {url}")

                response = requests.get(url)
                if response.status_code != 200 or not response.text:
                    if args.verbose:
                        print(Fore.RED + f"Error fetching {url}")
                    continue

                # Extraer paths y evitar duplicados, solo rutas del dominio principal
                new_paths = extract_paths_from_js(response.text, url, keywords)
                found_paths.update(new_paths)

                # Mostrar progreso con las rutas encontradas en esa URL
                if new_paths:
                    print(Fore.GREEN + f"\nFound paths for {url}:\n")
                    for path in new_paths:
                        print(Fore.CYAN + f"  {path}")
                else:
                    print("")
                    print(Fore.MAGENTA + f"No sensitive paths found for {url}.")

            except Exception as e:
                if args.verbose:
                    print(Fore.RED + f"Exception occurred for {url}: {e}")

        # Escribir los paths únicos en el archivo de salida
        if found_paths:
            output_file.write("Sensitive paths found:\n\n")
            for path in sorted(found_paths):
                output_file.write(f"{path}\n")

    print(Fore.GREEN + f"\nExtraction completed. {len(found_paths)} unique paths saved to {args.output}.")

if __name__ == "__main__":
    main()
