#!/usr/bin/env bash
# This script sets up the environment

# This script should be run as root or with sudo
# Check if the script is run as root
if [ "$EUID" -ne 0 ]; then
    echo "Please run as root or use sudo"
    exit 1
fi

dnf -y install glibc.i686
ln -s /usr/bin/python3 /usr/bin/python

# Check if the environment is already set up
# Check if `python` is installed
if ! command -v python &> /dev/null; then
    echo "Python is not linked."
else
    echo "Python is already linked."
fi

# Check the result of `ldd ./gas-alpha`
ldd_result=$(ldd ./gas-alpha)
if [[ $ldd_result == *"not found"* ]]; then
    echo "Some libraries are not found. Please install them."
else
    echo "All libraries are found."
fi