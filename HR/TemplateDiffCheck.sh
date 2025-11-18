#!/bin/bash

source="./FolderTemplate/employee_template"

trim() { echo "$1" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'; }

sync_folder() {
    local target="$1"
        
    if [ ! -d "$target" ]; then
        mkdir -p "$target"
    fi
    
    find "$source" -type f | while read -r template_file; do
        relative_path="${template_file#$source/}"
        target_file="$target/$relative_path"
        
        if [ ! -f "$target_file" ]; then
            mkdir -p "$(dirname "$target_file")"
            cp "$template_file" "$target_file"
            echo "Added: $target_file"
        fi
    done
}

for status in "Active" "Inactive"; do
    if [ -d "./$status" ]; then
        find "./$status" -maxdepth 1 -type d ! -name "$status" | while read -r emp_folder; do
            sync_folder "$emp_folder"
        done
    fi
done