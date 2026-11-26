#!/bin/bash

required_packages="python3 python3-dev git nano sudo unzip gcc libc-dev g++ musl-dev linux-headers wget curl htop"

for package in $required_packages; do
    
    bool=$(apk list --installed | grep "$package")
    
    if [ "$package" != "libc-dev" ] && [ "$bool" != "" ]; then
        echo "The package $package is already installed"
    
    else
        echo "Installing $package..."
        apk add "$package"
    fi
done