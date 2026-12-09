#!/usr/bin/env bash

path() {
    local max_depth=5
    local target=""

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -h|--help)
                echo "Usage: path [-d N] [TARGET]"
                echo "Resolve and print the absolute path of a file, directory, or command."
                echo "  -d, --depth N   Max search depth under \$HOME (default: 5)"
                echo "  -h, --help      Show this help message"
                return 0
                ;;
            -d|--depth)
                if [[ -n "$2" && "$2" =~ ^[0-9]+$ ]]; then
                    max_depth="$2"
                    shift 2
                else
                    echo "Error: --depth requires a valid integer." >&2
                    return 1
                fi
                ;;
            *)
                target="$1"
                shift
                ;;
        esac
    done

    [[ -z "$target" ]] && pwd && return 0
    [[ -e "$target" ]] && realpath "$target" && return 0

    if command -v "$target" >/dev/null 2>&1; then
        local cmd_path
        cmd_path=$(type -P "$target")
        if [[ -n "$cmd_path" ]]; then
            realpath "$cmd_path"
        else
            echo "'$target' is a builtin, alias, or function:"
            type "$target"
        fi
        return 0
    fi

    local results
    results=$(find "$HOME" -maxdepth "$max_depth" -iname "$target" 2>/dev/null)
    if [[ -n "$results" ]]; then
        echo "$results"
    else
        echo "Not found: '$target'" >&2
        return 1
    fi
}
