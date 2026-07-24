#!/usr/bin/env bash

set -euo pipefail
shopt -s nullglob

input_file="${1:-selected_run_paths.txt}"
directories_per_list="${2:-10}"

if [[ ! -f "$input_file" ]]; then
    echo "Error: input file does not exist: $input_file" >&2
    echo "Usage: $0 [selected_run_paths.txt] [directories_per_list]" >&2
    exit 1
fi

if [[ ! "$directories_per_list" =~ ^[1-9][0-9]*$ ]]; then
    echo "Error: directories_per_list must be a positive integer" >&2
    exit 1
fi

# Collect valid run directories. Each directory counts as one path when the
# script divides the input into output lists.
run_directories=()
while IFS= read -r run_directory || [[ -n "$run_directory" ]]; do
    run_directory="${run_directory%$'\r'}"
    [[ -z "$run_directory" || "$run_directory" == \#* ]] && continue

    run_directory="${run_directory%/}"
    run_name="${run_directory##*/}"
    if [[ ! "$run_name" =~ ^[Rr][0-9]+$ ]]; then
        echo "Warning: skipping path that does not end in R<number>: $run_directory" >&2
        continue
    fi
    if [[ ! -d "$run_directory" ]]; then
        echo "Warning: skipping missing directory: $run_directory" >&2
        continue
    fi
    run_directories+=("$run_directory")
done < "$input_file"

if (( ${#run_directories[@]} == 0 )); then
    echo "Error: no valid run directories were found in $input_file" >&2
    exit 1
fi

total_file_count=0
list_count=0

for ((group_start = 0; group_start < ${#run_directories[@]}; group_start += directories_per_list)); do
    group_end=$((group_start + directories_per_list))
    if (( group_end > ${#run_directories[@]} )); then
        group_end=${#run_directories[@]}
    fi

    # Determine the run range for this group of directories.
    minimum_run=""
    maximum_run=""
    for ((i = group_start; i < group_end; ++i)); do
        run_name="${run_directories[i]##*/}"
        run_number=$((10#${run_name:1}))
        if [[ -z "$minimum_run" ]] || (( run_number < minimum_run )); then
            minimum_run=$run_number
        fi
        if [[ -z "$maximum_run" ]] || (( run_number > maximum_run )); then
            maximum_run=$run_number
        fi
    done

    # Collect every regular file from every run directory in this group. This
    # lets the filename include the exact number of files in the list.
    group_files=()
    for ((i = group_start; i < group_end; ++i)); do
        entries=("${run_directories[i]}"/*)
        for path in "${entries[@]}"; do
            [[ -f "$path" ]] || continue
            group_files+=("$path")
        done
    done

    group_file_count=${#group_files[@]}
    output_file="file_list_R${minimum_run}_R${maximum_run}_${group_file_count}.txt"

    if [[ -e "$output_file" ]]; then
        echo "Error: output file already exists: $output_file" >&2
        exit 1
    fi
    : > "$output_file"
    for path in "${group_files[@]}"; do
        printf '%s\n' "$path" >> "$output_file"
    done

    ((list_count += 1))
    ((total_file_count += group_file_count))
    echo "Created $output_file from $((group_end - group_start)) run paths ($group_file_count files)."
done

echo "Found $total_file_count files across ${#run_directories[@]} run paths."
echo "Created $list_count list files in the current directory."
