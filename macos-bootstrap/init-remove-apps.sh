#!/usr/bin/env bash

set -euo pipefail

# Remove only these optional Apple apps, never system apps or user data.
apps=("Numbers" "Pages" "Keynote" "GarageBand")
dry_run=false

case "${1:-}" in
    --dry-run) dry_run=true ;;
    --help|-h)
        printf 'Usage: %s [--dry-run]\n\nRemoves optional Apple apps after confirmation.\nUser documents and Library data are not removed.\n' "$0"
        exit 0
        ;;
    "")
        ;;
    *)
        printf 'Unknown option: %s\n' "$1" >&2
        exit 1
        ;;
esac

if [ "$#" -gt 1 ]; then
    printf 'Expected at most one option. Use --help for usage.\n' >&2
    exit 1
fi

if [ "$(uname -s)" != "Darwin" ]; then
    printf 'This script is only supported on macOS.\n' >&2
    exit 1
fi

targets=()
for app in "${apps[@]}"; do
    path="/Applications/${app}.app"
    if [ -L "$path" ]; then
        printf 'Refusing to remove a symbolic link: %s\n' "$path" >&2
        exit 1
    elif [ -d "$path" ]; then
        targets+=("$path")
    elif [ -e "$path" ]; then
        printf 'Expected an app directory: %s\n' "$path" >&2
        exit 1
    else
        printf 'Already absent: %s\n' "$path"
    fi
done

if [ "${#targets[@]}" -eq 0 ]; then
    printf 'No apps to remove.\n'
    exit 0
fi

printf '\nApps selected for permanent removal:\n'
printf '  %s\n' "${targets[@]}"
printf '\nDocuments, preferences and additional Library assets will be kept.\n'

if [ "$dry_run" = true ]; then
    printf 'Dry run: nothing was changed.\n'
    exit 0
fi

if [ ! -t 0 ]; then
    printf 'Run interactively to confirm removal, or use --dry-run.\n' >&2
    exit 1
fi

printf '\nType REMOVE to confirm: '
read -r confirmation
if [ "$confirmation" != "REMOVE" ]; then
    printf 'Cancelled; nothing was removed.\n'
    exit 0
fi

for path in "${targets[@]}"; do
    pattern="^${path//./\\.}/Contents/MacOS/"
    if /usr/bin/pgrep -f "$pattern" >/dev/null; then
        printf 'Quit this app before trying again: %s\n' "$path" >&2
        exit 1
    else
        status=$?
        if [ "$status" -ne 1 ]; then
            printf 'Could not check whether this app is running: %s\n' "$path" >&2
            exit 1
        fi
    fi
done

sudo -v
for path in "${targets[@]}"; do
    if [ -L "$path" ]; then
        printf 'Refusing to remove a symbolic link: %s\n' "$path" >&2
        exit 1
    fi
    if ! sudo /bin/rm -r -- "$path"; then
        printf 'Removal failed: %s (earlier removals may have succeeded).\n' "$path" >&2
        exit 1
    fi
    printf 'Removed: %s\n' "$path"
done
