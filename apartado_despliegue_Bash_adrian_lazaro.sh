#!/bin/bash

if [ -d "ProyectoFUSO" ]; then
    echo "The git already exists"
else
    git clone https://github.com/pablosanchezp/ProyectoFUSO # cloning the repository from git
fi

# The virtual environment is only created if it does not exist
if [ -d "despligue_bash" ]; then 
    echo "The virtual environment already exists" 
else
    python3 -m venv despliegue_bash
fi 

# activating the virtual environment
source despliegue_bash/bin/activate
echo "Virtual Env correctly started"

# Upgrading the pip just in case
pip install --upgrade pip

# If the requirements exists, the packages are installed directly from it
if [ -f 'requirements.txt' ]; then
    echo "requirements.txt" already exists, there is no need to create it.
    pip install -r requirements.txt

# Otherwise, the packages are installed one by one and the requirements.txt is created
else
    # All the packages needed in to deploy the git code
    PACKAGES="flask>=3.0,<3.2 numpy>=1.26,<2.0 pandas>=2.1,<2.3 scikit-learn>=1.4,<1.7 matplotlib>=3.10.5,<3.12 seaborn>=0.13,<0.14 memory-profiler>=0.61,<0.62 geopy>=2.4,<2.5 tqdm>=4.66,<4.68 folium>=0.16,<0.19 imgkit>=1.2,<1.3"
    for package in $PACKAGES; do
        echo $package
        # If the file exists, the package is concatenated
        if [ -f 'requirements.txt' ]; then
            echo "$package" >> requirements.txt
        
        # Otherwise, the file is created
        else
            echo "$package" > requirements.txt
        fi
        pip install "$package"
    
    done
    
fi

# The main.py file is run
cd ProyectoFUSO/ && python3 main.py
