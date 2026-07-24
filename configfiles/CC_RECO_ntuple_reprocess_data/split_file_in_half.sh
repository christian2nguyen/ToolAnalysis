#!/usr/bin/env bash
#
# split_file_in_half.sh
#
# Splits a text file into two roughly equal halves by line count.
#
# Usage:
#   ./split_file_in_half.sh input_file.txt [output_prefix]
#
# Example:
#   ./split_file_in_half.sh filelist.txt part_
#   -> creates part_00 and part_01
#
# If no prefix is given, defaults to "outfile_".

set -euo pipefail

if [ $# -lt 1 ]; then
    echo "Usage: $0 <input_file> [output_prefix]"
    exit 1
fi

infile="$1"
prefix="${2:-outfile_}"

if [ ! -f "$infile" ]; then
    echo "Error: file '$infile' not found"
    exit 1
fi

total=$(wc -l < "$infile")
half=$(( (total + 1) / 2 ))

split -l "$half" -d "$infile" "$prefix"

echo "Split '$infile' ($total lines) into:"
echo "  ${prefix}00"
echo "  ${prefix}01"
