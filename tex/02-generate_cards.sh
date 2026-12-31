#!/bin/bash

mkdir -p card_dump/ pdfs/

rm -rf card_dump/*

sed 1d powerups.csv |
while IFS=, read -r code name rarity reward wtpcode category description ; do

    filename=${code//:/_}.tex

    sed \
        -e "s/RARITY/${rarity}/"            \
        -e "s/REWARD/${reward}/"            \
        -e "s/WHEN/${wtpcode}/"             \
        -e "s/CATEGORIES/${category}/"      \
        -e "s/TITLE/${name}/"               \
        -e "s/DESCRIPTION/${description}/"  \
        card_template.tex                   > \
        card_dump/"${filename}"

    echo "${name} ${code}"
    echo

done

# exit

# WORK IN THE TEX DIRECTORY FOR FUN

cd card_dump || exit

for i in *.tex ; do

    xelatex.exe -synctex=1 -interaction=nonstopmode "${i}"

done

# Copy
rsync -u ./*.pdf ../pdfs/