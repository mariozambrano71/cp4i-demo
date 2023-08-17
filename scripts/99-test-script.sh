#!/bin/sh
case "$CP4I_VER" in
    "2023"*) 
        echo "Found it!"
        ;;
    *) 
        echo "Something is wrong"
        ;;
esac
#if [[ "$CP4I_VER" == *"2023"* ]]
#then
#    echo "Found it!"
#else
#    echo "Something is wrong"
#fi