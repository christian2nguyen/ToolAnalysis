#!/usr/bin/bash
set -euo pipefail

# ---- Config ----
RUN_DIR="."                                                        # directory where ./Analyse is run from
CONFIG_DIR="./configfiles/CC_RECO_ntuple_reprocess_data"
TOOLCHAIN_CONFIG="${CONFIG_DIR}/ToolChainConfig"                    # passed to ./Analyse
EVENT_CONFIG="${CONFIG_DIR}/LoadANNIEEventConfig"                   # contains the FileForListOfInputs line
LIST_OF_RUNS="${RUN_DIR}/ListofDataRuns_sample.txt"                        # file containing list of file_list_R*.txt names, one per line
FILE_LIST_DIR="${CONFIG_DIR}"                                       # where the actual file_list_R*.txt files live
PLACEHOLDER="file_list_to_replace.txt"
OUTPUT_ROOT_FILE="PhaseIITree_0.0.0.root"
DEST_DIR="/pnfs/annie/persistent/users/cnguyen/PhaseIITree_ProcessingDATA"

# ---- Parse args ----
DRY_RUN=false
for arg in "$@"; do
    case "$arg" in
        --test|--dry-run)
            DRY_RUN=true
            ;;
        *)
            echo "Unknown argument: $arg" >&2
            echo "Usage: $0 [--test|--dry-run]" >&2
            exit 1
            ;;
    esac
done

if $DRY_RUN; then
    echo "########################################"
    echo "# DRY RUN MODE - no files will be modified"
    echo "# no commands will actually be run"
    echo "########################################"
fi

if [ ! -f "$LIST_OF_RUNS" ]; then
    echo "ERROR: ${LIST_OF_RUNS} not found" >&2
    exit 1
fi

# Keep a pristine copy of the event config so we can always restore the placeholder line exactly
if $DRY_RUN; then
    echo "[TEST] Would back up ${EVENT_CONFIG} -> ${EVENT_CONFIG}.orig"
else
    cp "$EVENT_CONFIG" "${EVENT_CONFIG}.orig"
fi

# Read the list of file_list_R*.txt names from ListofDataRuns.txt
while IFS= read -r fname || [ -n "$fname" ]; do
    # skip blank lines
    [ -z "$fname" ] && continue

    list_file="${FILE_LIST_DIR}/${fname}"

    if [ ! -f "$list_file" ]; then
        echo "WARNING: ${list_file} listed in ${LIST_OF_RUNS} but not found - skipping" >&2
        continue
    fi

    # Pull out the tag, e.g. file_list_R3241_R3320_5698.txt -> R3241_R3320_5698
    tag=$(echo "$fname" | sed -E 's/^file_list_(.+)\.txt$/\1/')

    echo "=== Processing $fname (tag: $tag) ==="

    # 1. Point the event config at this file list
    if $DRY_RUN; then
        echo "[TEST] Would replace '${PLACEHOLDER}' with '${fname}' in ${EVENT_CONFIG}"
    else
        sed -i "s|${PLACEHOLDER}|${fname}|" "$EVENT_CONFIG"
    fi

    # 2. Run the analysis (from RUN_DIR), passing the ToolChainConfig
    if $DRY_RUN; then
        echo "[TEST] Would run (from ${RUN_DIR}): ./Analyse ${TOOLCHAIN_CONFIG#./}"
    else
        (cd "$RUN_DIR" && ./Analyse "${TOOLCHAIN_CONFIG}")
    fi

    # 3. Rename and move the output
    new_name="PhaseIITree_${tag}.root"
    output_path="${RUN_DIR}/${OUTPUT_ROOT_FILE}"
    if $DRY_RUN; then
        echo "[TEST] Would check for ${output_path}"
        echo "[TEST] Would rename ${output_path} -> ${RUN_DIR}/${new_name}"
        echo "[TEST] Would move ${RUN_DIR}/${new_name} -> ${DEST_DIR}/"
    else
        if [ -f "$output_path" ]; then
            mv "$output_path" "${RUN_DIR}/${new_name}"
            mv "${RUN_DIR}/${new_name}" "$DEST_DIR/"
            echo "Moved ${new_name} to ${DEST_DIR}/"
        else
            echo "WARNING: ${output_path} not found after running Analyse for ${fname}" >&2
        fi
    fi

    # 4. Restore the event config back to the placeholder for the next loop iteration
    if $DRY_RUN; then
        echo "[TEST] Would restore ${EVENT_CONFIG} from ${EVENT_CONFIG}.orig"
    else
        cp "${EVENT_CONFIG}.orig" "$EVENT_CONFIG"
    fi

    echo "=== Done with $fname ==="
    echo

done < "$LIST_OF_RUNS"

# Clean up the backup copy
if $DRY_RUN; then
    echo "[TEST] Would remove ${EVENT_CONFIG}.orig"
    echo "DRY RUN complete. No files were modified, no commands were run."
else
    rm -f "${EVENT_CONFIG}.orig"
    echo "All file lists processed."
fi
