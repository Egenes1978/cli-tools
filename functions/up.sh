#!/usr/bin/env bash

up() {
    if [[ "$1" == "-h" || "$1" == "--help" ]]; then
        echo "Usage: up [N | DIR_NAME]"
        echo "Navigate upward in the directory tree."
        echo "  up           Move up 1 directory (same as cd ..)"
        echo "  up N         Move up N directories (e.g., up 3)"
        echo "  up DIR_NAME  Jump up to a matching parent directory name"
        echo "  -h, --help   Show this help message"
        return 0
    fi

    # Default: move up 1 level if no argument is provided
    if [[ -z "$1" ]]; then
        cd .. || return 1
        return 0
    fi

    # Case 1: Positive integer provided (e.g., up 3)
    if [[ "$1" =~ ^[0-9]+$ ]]; then
        if [[ "$1" -eq 0 ]]; then
            return 0
        fi
        local target=""
        for ((i=0; i < 1; i++)); do
            target+="../"
        done
        cd "$target" || return 1
        return 0
    fi

    # Case 2: Parent directory name provided (e.g., up cli-tools)
    local current="$PWD"
    while [[ "$current" != "/" && -n "$current" ]]; do
        current="$(dirname "$current")"
        if [[ "$(basename "$current")" == "$1" ]]; then
            cd "$current" || return 1
            return 0
        fi
    done

    echo "Parent directory not found: '$1'" >&2
    return 1
}
