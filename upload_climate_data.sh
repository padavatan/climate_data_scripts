#!/bin/bash

################################################################################
# Script: upload_climate_data.sh
# Purpose: Upload climate data directories from local server to remote SFTP
# Author: Climate Data Scripts Project
# Version: 1.0
# Compatible with: LFTP 4.4.8+
#
# Description:
#   This script uses LFTP to upload climate model output directories from
#   gcint08.wits.ac.za to a remote SFTP server with parallel transfers and
#   resume capabilities.
#
# Requirements:
#   - LFTP 4.4.8 or higher
#   - SSH key authentication configured for remote server
#   - Sufficient disk space on remote server
#
# Usage:
#   ./upload_climate_data.sh [--dry-run]
#
# Options:
#   --dry-run    : Simulate transfers without uploading files
################################################################################

set -euo pipefail  # Exit on error, undefined vars, pipe failures

################################################################################
# CONFIGURATION
################################################################################

# Remote server configuration
REMOTE_HOST="146.141.21.223"
REMOTE_USER="jonathan"
REMOTE_BASE_PATH="/data/8km"

# LFTP settings
LFTP_PARALLEL_CONNECTIONS=12  # Number of parallel file transfers
LFTP_PGET_SEGMENTS=6          # Segments per file for parallel download
LFTP_TIMEOUT=300              # Connection timeout in seconds

# Directory mapping: local_path:remote_subdir
declare -a DIR_MAPPINGS=(
    "/dataJ/wpsm/ccam_install/ccam_install20240215/src/run_ACCESS_o8km/tippecc:ACCESS_o8km"
    "/dataJ/wpsm/ccam_install/ccam_install20240215/src/run_ACCESS_8km/tippecc:ACCESS_8km"
    "/dataJ/wpsm/ccam_install/ccam_install20240215/src/run_Nor_8km/tippecc:Nor_8km"
    "/dataJ/wpsm/ccam_install/ccam_install20240215/src/run_Nor_o8km/tippecc:Nor_o8km"
    "/dataJ/wpsm/ccam_install/ccam_install20240215/src/run_CNRM_8km/tippecc:CNRM_8km"
)

# Script variables
DRY_RUN=false
LOG_FILE="upload_climate_data_$(date +%Y%m%d_%H%M%S).log"
SUCCESS_COUNT=0
FAILURE_COUNT=0
declare -a FAILED_DIRS=()

# Colors for output (if terminal supports it)
if [[ -t 1 ]]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    BLUE='\033[0;34m'
    NC='\033[0m' # No Color
else
    RED=''
    GREEN=''
    YELLOW=''
    BLUE=''
    NC=''
fi

################################################################################
# FUNCTIONS
################################################################################

# Print usage information
usage() {
    cat << EOF
Usage: $0 [OPTIONS]

Upload climate data directories to remote SFTP server using LFTP.

Options:
    --dry-run       Simulate transfers without uploading files
    -h, --help      Display this help message

Examples:
    $0                  # Perform actual upload
    $0 --dry-run        # Test run without uploading

EOF
    exit 0
}

# Log message with timestamp
log() {
    local level="$1"
    shift
    local message="$*"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    echo "[${timestamp}] [${level}] ${message}" | tee -a "$LOG_FILE"
}

# Log info message
log_info() {
    echo -e "${BLUE}[INFO]${NC} $*" | tee -a "$LOG_FILE"
}

# Log success message
log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $*" | tee -a "$LOG_FILE"
}

# Log warning message
log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $*" | tee -a "$LOG_FILE"
}

# Log error message
log_error() {
    echo -e "${RED}[ERROR]${NC} $*" | tee -a "$LOG_FILE"
}

# Check prerequisites
check_prerequisites() {
    log_info "Checking prerequisites..."

    # Check if LFTP is installed
    if ! command -v lftp &> /dev/null; then
        log_error "LFTP is not installed. Please install it first."
        log_error "On Ubuntu/Debian: sudo apt-get install lftp"
        log_error "On RHEL/CentOS: sudo yum install lftp"
        exit 1
    fi

    # Check LFTP version
    local lftp_version=$(lftp --version | head -n1 | grep -oP '\d+\.\d+\.\d+' | head -n1)
    log_info "Found LFTP version: $lftp_version"

    # Verify SSH key authentication (check if key exists)
    if [[ ! -f "$HOME/.ssh/id_rsa" ]] && [[ ! -f "$HOME/.ssh/id_ed25519" ]]; then
        log_warning "No SSH key found in ~/.ssh/. Ensure SSH key authentication is set up."
    fi

    log_success "Prerequisites check completed"
}

# Create remote directory if it doesn't exist
create_remote_directory() {
    local remote_path="$1"

    log_info "Ensuring remote directory exists: $remote_path"

    lftp sftp://${REMOTE_USER}@${REMOTE_HOST} << EOF
set sftp:auto-confirm yes
set net:timeout ${LFTP_TIMEOUT}
set net:max-retries 3
set net:reconnect-interval-base 5
mkdir -p "$remote_path"
bye
EOF

    if [[ $? -eq 0 ]]; then
        log_success "Remote directory ready: $remote_path"
        return 0
    else
        log_error "Failed to create remote directory: $remote_path"
        return 1
    fi
}

# Upload a directory using LFTP mirror
upload_directory() {
    local local_path="$1"
    local remote_path="$2"
    local dir_name="$3"

    log_info "========================================="
    log_info "Starting upload: $dir_name"
    log_info "Local:  $local_path"
    log_info "Remote: $remote_path"
    log_info "========================================="

    # Check if local directory exists
    if [[ ! -d "$local_path" ]]; then
        log_error "Local directory does not exist: $local_path"
        return 1
    fi

    # Get directory size for reference
    local dir_size=$(du -sh "$local_path" 2>/dev/null | cut -f1 || echo "unknown")
    log_info "Directory size: $dir_size"

    # Create remote directory first
    if ! create_remote_directory "$remote_path"; then
        return 1
    fi

    # Build LFTP mirror command
    local mirror_cmd="mirror"
    mirror_cmd="$mirror_cmd -R"                          # Reverse (upload) mode
    mirror_cmd="$mirror_cmd -c"                          # Continue interrupted transfers
    mirror_cmd="$mirror_cmd -v"                          # Verbose output
    mirror_cmd="$mirror_cmd -P ${LFTP_PARALLEL_CONNECTIONS}"  # Parallel connections
    mirror_cmd="$mirror_cmd --use-pget-n=${LFTP_PGET_SEGMENTS}"  # Parallel segments per file

    # Add dry-run flag if enabled
    if [[ "$DRY_RUN" == true ]]; then
        mirror_cmd="$mirror_cmd --dry-run"
        log_warning "DRY-RUN MODE: No files will be uploaded"
    fi

    # Execute LFTP upload
    local start_time=$(date +%s)

    lftp sftp://${REMOTE_USER}@${REMOTE_HOST} << EOF 2>&1 | tee -a "$LOG_FILE"
# LFTP Settings for optimal performance and compatibility
set sftp:auto-confirm yes
set net:timeout ${LFTP_TIMEOUT}
set net:max-retries 3
set net:reconnect-interval-base 5
set net:reconnect-interval-multiplier 1
set net:connection-limit ${LFTP_PARALLEL_CONNECTIONS}

# Performance settings
set cmd:parallel ${LFTP_PARALLEL_CONNECTIONS}
set cmd:queue-parallel ${LFTP_PARALLEL_CONNECTIONS}
set pget:default-n ${LFTP_PGET_SEGMENTS}

# Transfer settings
set xfer:clobber on
set mirror:use-pget-n ${LFTP_PGET_SEGMENTS}

# Display settings
set cmd:trace true
set cmd:verbose true

# Execute mirror command
$mirror_cmd "$local_path" "$remote_path"

# Exit
bye
EOF

    local exit_code=$?
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    local duration_formatted=$(printf '%02d:%02d:%02d' $((duration/3600)) $((duration%3600/60)) $((duration%60)))

    if [[ $exit_code -eq 0 ]]; then
        log_success "Upload completed: $dir_name (Duration: $duration_formatted)"
        return 0
    else
        log_error "Upload failed: $dir_name (Exit code: $exit_code)"
        return 1
    fi
}

# Process all directory mappings
process_all_directories() {
    log_info "========================================="
    log_info "STARTING CLIMATE DATA UPLOAD"
    log_info "========================================="
    log_info "Remote server: ${REMOTE_USER}@${REMOTE_HOST}"
    log_info "Total directories to upload: ${#DIR_MAPPINGS[@]}"
    log_info "Parallel connections: ${LFTP_PARALLEL_CONNECTIONS}"
    log_info "Segments per file: ${LFTP_PGET_SEGMENTS}"

    if [[ "$DRY_RUN" == true ]]; then
        log_warning "========================================="
        log_warning "DRY-RUN MODE ENABLED"
        log_warning "No files will actually be uploaded"
        log_warning "========================================="
    fi

    log_info ""

    local index=1
    for mapping in "${DIR_MAPPINGS[@]}"; do
        # Parse mapping (format: local_path:remote_subdir)
        IFS=':' read -r local_path remote_subdir <<< "$mapping"

        local remote_path="${REMOTE_BASE_PATH}/${remote_subdir}"

        log_info "[$index/${#DIR_MAPPINGS[@]}] Processing: $remote_subdir"

        if upload_directory "$local_path" "$remote_path" "$remote_subdir"; then
            ((SUCCESS_COUNT++))
        else
            ((FAILURE_COUNT++))
            FAILED_DIRS+=("$remote_subdir")
        fi

        log_info ""
        ((index++))
    done
}

# Print final summary report
print_summary() {
    local total=$((SUCCESS_COUNT + FAILURE_COUNT))

    echo ""
    log_info "========================================="
    log_info "UPLOAD SUMMARY REPORT"
    log_info "========================================="
    log_info "Total directories:  $total"
    log_success "Successful uploads: $SUCCESS_COUNT"

    if [[ $FAILURE_COUNT -gt 0 ]]; then
        log_error "Failed uploads:     $FAILURE_COUNT"
        log_error "Failed directories:"
        for dir in "${FAILED_DIRS[@]}"; do
            log_error "  - $dir"
        done
    else
        log_success "All uploads completed successfully!"
    fi

    log_info "Log file: $LOG_FILE"
    log_info "========================================="

    if [[ "$DRY_RUN" == true ]]; then
        log_warning "This was a DRY-RUN. No files were uploaded."
    fi
}

################################################################################
# MAIN
################################################################################

main() {
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            --dry-run)
                DRY_RUN=true
                shift
                ;;
            -h|--help)
                usage
                ;;
            *)
                log_error "Unknown option: $1"
                usage
                ;;
        esac
    done

    # Print header
    echo "========================================="
    echo "Climate Data Upload Script"
    echo "Version: 1.0"
    echo "Started: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "========================================="
    echo ""

    # Initialize log file
    log_info "Log file created: $LOG_FILE"

    # Check prerequisites
    check_prerequisites

    # Process all directories
    process_all_directories

    # Print summary
    print_summary

    # Exit with appropriate code
    if [[ $FAILURE_COUNT -eq 0 ]]; then
        exit 0
    else
        exit 1
    fi
}

# Run main function
main "$@"
