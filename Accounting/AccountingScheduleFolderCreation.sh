#!/bin/bash

source="./ScheduleTemplate/##.##"

echo "Enter the folder name (MM.YY format, e.g., 10.25): "
read -p "> " identifier

if [[ ! $identifier =~ ^[0-1][0-9]\.[0-9]{2}$ ]]; then
    echo "Error: Please enter the date in MM.YY format (e.g., 10.25)"    
    echo
    echo "Press Enter to close this window..."
    read
    exit 1
fi

destination="./$identifier"

if [ ! -d "$source" ]; then
    echo "Error: Source template directory does not exist: $source"
    echo
    echo "Press Enter to close this window..."
    read
    exit 1
fi

if [ -d "$destination" ]; then
    echo "Error: Destination directory already exists: $destination"
    echo
    echo "Press Enter to close this window..."
    read
    exit 1
fi


echo "Creating folder structure for period $identifier..."
cp -r "$source" "$destination"

if [ $? -eq 0 ]; then
    echo "Success: Created folder structure for period $identifier"
        
    echo "Renaming folders with new period identifier..."
    find "$destination" -depth -type d -name "*##.##*" | while read folder; do
        new_folder_name=$(echo "$folder" | sed "s/##\.##/$identifier/g")
        mv "$folder" "$new_folder_name"
        if [ $? -eq 0 ]; then
            echo "Renamed: $folder -> $new_folder_name"
        else
            echo "Error renaming: $folder"
        fi
    done
    
    echo "Folder structure creation and renaming complete!"
else
    echo "Error: Failed to create folder structure"    
fi

echo
echo "Press Enter to close this window..."
read