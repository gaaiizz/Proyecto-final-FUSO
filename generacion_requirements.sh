# this file is used just to create the requirements.txt file in the home machine so it can be added to the git

#!/bin/bash 

PACKAGES="flask>=3.0,<3.2 numpy>=1.26,<2.0 pandas>=2.1,<2.3 scikit-learn>=1.4,<1.7 matplotlib>=3.10.5,<3.12 seaborn>=0.13,<0.14 memory-profiler>=0.61,<0.62 geopy>=2.4,<2.5 tqdm>=4.66,<4.68 folium>=0.16,<0.19 imgkit>=1.2,<1.3"

for package in $PACKAGES; do
    echo $package
    if [ -f 'requirements.txt' ]; then
        echo "$package" >> requirements.txt
    else
        echo "$package" > requirements.txt
    fi
done