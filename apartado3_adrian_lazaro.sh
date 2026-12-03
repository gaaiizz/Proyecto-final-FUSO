#!/bin/bash

# Stop the script if a command fails
set -e
set -o pipefail

# All paths are relative to the directory containing this script
cd "$(dirname "$0")"

URL="https://drive.google.com/uc?export=download&id=1PHWBGuwDHw4ZEIlCbgMTiEUrG8FmlJK2"
PATH_MAIN_PYTHON="ProyectoFUSO/generate_maps.py"
PATH_GOWALLA_FILES="DatasetsGowalla/"
PATH_OUTPUT_GOWALLA_FILES="ProyectoFUSO/templates/html_files/"
ARCHIVO_ZIP="DatasetsGowalla.zip"
PATH_INDIVIDUAL_PYTHON="ProyectoFUSO/generate_individual_maps.py"
PATH_FILTERED_FILES="DatasetsGowallaFiltered/"

# Checking that the second exercise has been executed
if [ ! -f "despliegue_bash/bin/activate" ] || [ ! -f "$PATH_MAIN_PYTHON" ] || [ ! -f "$PATH_INDIVIDUAL_PYTHON" ]; then
    echo "Run the deployment script before this exercise."
    exit 1
fi

source despliegue_bash/bin/activate
export LC_ALL=C

# Downloading and extracting the four original files
mkdir -p "$PATH_GOWALLA_FILES" "$PATH_FILTERED_FILES" "$PATH_OUTPUT_GOWALLA_FILES"
echo "Downloading Gowalla datasets..."
wget --no-check-certificate -O "$ARCHIVO_ZIP" "$URL"
# -j extracts the files without reproducing the internal directory structure
unzip -jo "$ARCHIVO_ZIP" '*Gowalla.txt' -d "$PATH_GOWALLA_FILES"

# Emptying the file before adding the locations of each city
> "${PATH_FILTERED_FILES}ALL_LOCATIONS.txt"

for city in ElPaso Glasgow Manchester WashingtonDC; do
    fichero="${PATH_GOWALLA_FILES}${city}Gowalla.txt"
    if [ ! -f "$fichero" ]; then
        echo "Missing or empty dataset: $fichero"
        exit 1
    fi

    # Normalizing Windows line endings, if present
    sed -i 's/\r$//' "$fichero"
    name=$(basename "$fichero" .txt)
    filtered_file="${PATH_FILTERED_FILES}${name}Filtered.txt"

    # Extracting locations and user interactions
    cut -f 3,4,5 "$fichero" >> "${PATH_FILTERED_FILES}ALL_LOCATIONS.txt"
    cut -f 1,2,5 "$fichero" > "$filtered_file"

    # Calculating statistics with Bash commands
    users=$(cut -f 1 "$fichero" | sort -u | awk 'END {print NR}')
    locations=$(cut -f 5 "$fichero" | sort -u | awk 'END {print NR}')
    interactions=$(sort -u "$fichero" | awk 'END {print NR}')
    july=$(awk -F '\t' '$2 ~ /^2010-07/ {n++} END {print n+0}' "$fichero")
    august=$(awk -F '\t' '$2 ~ /^2010-08/ {n++} END {print n+0}' "$fichero")

    echo "Estadisticas para ${name}.txt"
    bash_stats=$(printf 'Numero de usuarios distintos: %s\nNumero de localizaciones distintas: %s\nNumero de filas distintas: %s\nNumero de check-ins en 2010-07: %s\nNumero de check-ins en 2010-08: %s\n' "$users" "$locations" "$interactions" "$july" "$august")
    echo "$bash_stats"

    # Comparing the results with the Python script
    echo "Estadisticas obtenidas con Python:"
    python_stats=$(python3 estadisticas_adrian_lazaro.py "$fichero")
    echo "$python_stats"
    if [ "$bash_stats" == "$python_stats" ]; then
        echo "Both results are identical."
    else
        echo "Error: Bash and Python results are different."
        exit 1
    fi

done

for city in ElPaso Glasgow Manchester WashingtonDC; do
    fichero="${PATH_GOWALLA_FILES}${city}Gowalla.txt"
    name=$(basename "$fichero" .txt)
    filtered_file="${PATH_FILTERED_FILES}${name}Filtered.txt"

    # generate_maps.py adds the .html extension automatically
    echo "Generating the map of $city..."
    python3 "$PATH_MAIN_PYTHON" --input_file "$fichero" --city_name "$city" --output_html "${PATH_OUTPUT_GOWALLA_FILES}${name}Map"

    # Selecting a user with at least two different locations
    user=$(cut -f 1,3 "$filtered_file" | sort -u | cut -f 1 | sort | uniq -c | awk '$1 >= 2 && !found {print $2; found=1}')
    # The pipeline above is evaluated on small aggregated data, but awk must
    # read all input to avoid SIGPIPE when pipefail is active.
    if [ -z "$user" ]; then
        echo "No user with two different locations in $city."
        exit 1
    fi
    echo "Selected user for $city: $user"
    # generate_individual_maps.py requires the complete .html filename
    python3 "$PATH_INDIVIDUAL_PYTHON" --user_id "$user" --city_name "$city" --input_file "$fichero" --output_html "${PATH_OUTPUT_GOWALLA_FILES}${name}User${user}.html"
done

# Generating the top 5 and the individual maps of each city
for city in ElPaso Glasgow Manchester WashingtonDC; do
    fichero="${PATH_GOWALLA_FILES}${city}Gowalla.txt"
    name=$(basename "$fichero" .txt)
    filtered_file="${PATH_FILTERED_FILES}${name}Filtered.txt"
    top_file="${PATH_FILTERED_FILES}${name}_top5.txt"

    python3 topn_selection_adrian_lazaro.py --input_file "$filtered_file" --top 5 --output_file "$top_file"

    while IFS= read -r user; do
        echo "Generating the map of user $user in $city..."
        python3 "$PATH_INDIVIDUAL_PYTHON" --user_id "$user" --city_name "$city" --input_file "$fichero" --output_html "${PATH_OUTPUT_GOWALLA_FILES}${name}TopUser${user}.html"
    done < "$top_file"
done

# The main.py file is run from its own directory
cd ProyectoFUSO/ && python3 main.py
