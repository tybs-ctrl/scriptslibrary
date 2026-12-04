#!/bin/bash

# Parse the options
while [[ "$#" -gt 0 ]]; do
    case $1 in
        -h | --help)
            echo "Usage: $0 [-h] [-f FILE]"
            echo "Options:"
            echo "  -h, --help  Show this help message"
            echo "  -f, --file  Specify the input file path"
            echo "  -c, --clean Clean log file"

            exit 0
            ;;
        -f | --file)
            if [[ -z "$2" ]]; then
                echo "File path is required after -f or --file option"
                exit 1
            fi
            file="$2"
            shift
            ;;
         -c | --clean)
            if [[ -z "$2" ]]; then
                rm -f ./script.log
                echo "Log file was cleaned"
                exit 1
            fi
            file="$2"
            shift
            ;;
        --)
            shift
            break
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
    esac
    shift
done

# Check if there are no remaining arguments after options
if [[ $# -gt 0 ]]; then
    echo "Extra arguments provided: $@"
    echo "Try '$0 -h' for more information."
    exit 1
fi

# Check if the file option is provided
if [[ -z "$file" ]]; then
    echo "File option is required"
    echo "Try '$0 -h' for more information."
    exit 1
fi

# Check if the file exists
if [[ ! -f "$file" ]]; then
    echo "File not found: $file"
    echo "Try '$0 -h' for more information."
    exit 1
fi

# Read the file and perform curl requests

touch script.log

while IFS= read -r host || [[ -n "$host" ]]; do
    response=$(curl -s -o /dev/null  -L --max-time 5 -w "%{http_code}" "$host")
    if [[ "$response" == "200" ]]; then
        echo "Host $host is reachable."
    else
        echo "Host $host is unreachable."
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Host $host is unreachable. Status code: $response" >> script.log
    fi
done < "$file"

exit 0