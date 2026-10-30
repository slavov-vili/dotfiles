#!/bin/sh

. "./commons.sh"

_script_name=$(basename "$0")
print_usage() {
    echo "Usage: $_script_name <mode> [profile]" >&2
    echo "" >&2
    echo "Modes:" >&2
    echo "  install: copies the project configurations to their specified directories" >&2
    echo "  fetch: copies the project configuration files from the system back to here" >&2
    echo "" >&2
    echo "Profile:" >&2
    echo "  string, used as a suffix to identify profile-specific files" >&2
    exit 1
}

_mode="${1:-}"
_profile="${2:-}"

_reversed=0
case "$_mode" in
    "install")
        _reversed=0
        ;;
    "fetch")
        _reversed=1
        ;;
    *)
        echo "Error: Invalid mode '$_mode'." >&2
        echo "" >&2
        print_usage
        exit 1
        ;;
esac

_cwd="$(pwd)"

_projects_file=$(get_filename_for_profile "projects_to_setup.txt" "$_profile")

while IFS= read -r _line || [ -n "$_line" ]; do
  case "$_line" in
    # Skip empty or commented lines
    ""|\#*) continue ;;
  esac

  if [ -d "$_line" ]; then
    echo "Processing $_line:"
    cd "$_line"

    _setup_script=$(get_filename_for_profile "setup.sh" "$_profile")
    if [ -f "$_setup_script" ]; then
      echo "Executing custom setup script $_setup_script"
      sh "./$_setup_script"
    else
      _file_mapping_txt=$(get_filename_for_profile "file_mapping.txt" "$_profile")
      copy_items . "$_profile" $_reversed < "$_file_mapping_txt"
    fi

    cd "$_cwd"
  else
    echo "Warning: Directory '$_line' does NOT exist!"
  fi
done < "$_projects_file"

