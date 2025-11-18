#!/bin/bash

source="./FolderTemplate/employee_template"

# Trim helper
trim() { echo "$1" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'; }

while true; do    
    while true; do
        echo "Enter employee name (First [MI] Last). Examples: 'John Doe' or 'John Q Doe' or 'John Quincy Public'"
        echo "Enter 'q' to cancel."
        read -r -p "> " fullname_input

        fullname_input=$(trim "$fullname_input")
        
        if [ -z "$fullname_input" ]; then
            echo "No input provided. Canceling."
            echo
            echo "Press Enter to close this window..."
            read
            exit 1
        fi
        if [ "$fullname_input" = "q" ] || [ "$fullname_input" = "Q" ]; then
            echo "Canceled by user."
            echo
            echo "Press Enter to close this window..."
            read
            exit 0
        fi
        
        IFS=' ' read -r -a parts <<< "$fullname_input"
        num_parts=${#parts[@]}

        if [ $num_parts -lt 2 ]; then
            echo "Error: Please enter at least a first and last name."
            continue
        fi
        
        first=${parts[0]}
        last=${parts[$((num_parts-1))]}
        
        mi_char=""
        if [ $num_parts -gt 2 ]; then
            for ((i=1;i<=num_parts-2;i++)); do
                token=${parts[$i]}
                letter=$(echo "$token" | sed 's/[^A-Za-z]//g' | cut -c1)
                if [ -n "$letter" ]; then
                    mi_char="$mi_char$letter"
                fi
            done
        fi

        first=$(trim "$first")
        last=$(trim "$last")
        
        if [ -n "$mi_char" ]; then
            fullname="$first $mi_char $last"
        else
            fullname="$first $last"
        fi
        
        fullname=$(echo "$fullname" | tr -s ' ')
        fullname_sanitized=$(echo "$fullname" | sed 's/[\\\/\:\*\?"<>|]//g' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
        
        while true; do
            read -r -p "Is this an Active or Inactive employee? (A/I): " status
            status=$(echo "$status" | tr '[:upper:]' '[:lower:]' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
            if [ "$status" = "a" ] || [ "$status" = "active" ]; then
                folder_type="Active"
                break
            elif [ "$status" = "i" ] || [ "$status" = "inactive" ]; then
                folder_type="Inactive"
                break
            else
                echo "Please answer A (Active) or I (Inactive)."
            fi
        done

        destination="./$folder_type/$fullname_sanitized"

        if [ -d "$destination" ]; then
            echo "Error: Destination directory already exists: $destination"
            echo "Please enter a different name."
            continue
        fi
        
        break
    done
    
    if [ ! -d "$source" ]; then
        echo "Error: Source template directory does not exist: $source"
        echo
        echo "Press Enter to close this window..."
        read
        exit 1
    fi
    
    echo "Creating folder structure for $folder_type employee: $fullname_sanitized..."
    mkdir -p "$destination"
    cp -r "$source/." "$destination/"

    if [ $? -eq 0 ]; then
        echo "Success: Created folder structure for $fullname_sanitized"
    else
        echo "Error: Failed to create folder structure"
    fi
    
    while true; do
        read -r -p "Create another folder? (Y/n): " yn
        yn=$(echo "$yn" | tr '[:upper:]' '[:lower:]' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
        if [ -z "$yn" ] || [ "$yn" = "y" ] || [ "$yn" = "yes" ]; then            
            break
        elif [ "$yn" = "n" ] || [ "$yn" = "no" ]; then            
            break 2
        else
            echo "Please answer Y or N."
        fi
    done    
done

echo
echo "Press Enter to close this window..."
read