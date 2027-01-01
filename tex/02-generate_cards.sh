#!/bin/bash

wd=$(pwd)
mkdir -p card_dump/ pdfs/

sed 1d powerups.csv |
while IFS=, read -r code name image rarity reward wtpcode category desc ; do

    filename=${code//:/_}.tex

    sed \
        -e "s/RARITY/${rarity}/"            \
        -e "s/REWARD/${reward}/"            \
        -e "s/WHEN/${wtpcode}/"             \
        -e "s/CATEGORIES/${category}/"      \
        -e "s/TITLE/${name}/"               \
        -e "s/DESCRIPTION/${desc}/"         \
        -e "s/PLACEHOLDER/${image}/"        \
        card_template.tex                   > \
        card_dump/"${filename}"

    echo "${name} ${code}"
    echo

done

# WORK IN THE TEX DIRECTORY FOR FUN

cd card_dump/ || exit

# Loop over tex files and compile
find . -name "*.tex" -exec latexmk -pdfxe {} \;

# Return to previous working directory
cd "${wd}" || exit

# Copy PDFs from card dump
rm -f pdfs/*.pdf
rsync -u card_dump/*.pdf pdfs/

mkdir -p pngs/
for pdf in pdfs/*.pdf ; do

    bn=$(basename "${pdf}" .pdf)
    pdftoppm -singlefile -png -r 300 "${pdf}" pngs/"${bn}"

done