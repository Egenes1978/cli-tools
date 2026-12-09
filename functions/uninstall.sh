#!/usr/bin/env bash

uninstall() {
    local repo_dir="$HOME/cli-tools"
    local func_dir="$repo_dir/functions"

    # Prevent accidental execution when called with no arguments
    if [[ -z "$1" || "$1" == "-h" || "$1" == "--help" ]]; then
        echo "Usage: uninstall \"<tool_name>\" | --all | --restore \"<tool_name>\""
        echo "Safely disable a specific cli-tools command or the entire toolkit."
        echo ""
        echo "Examples:"
        echo "  uninstall \"up\"             Disable the 'up' command"
        echo "  uninstall --restore \"up\"   Re-enable a previously disabled command"
        echo "  uninstall --all            Remove cli-tools integration from ~/.bashrc"
        echo ""
        echo "Currently active tools:"
        for f in "$func_dir"/*.sh; do
            [[ -e "$f" ]] && echo "  - $(basename "$f" .sh)"
        done
        return 0
    fi

    # Option 1: Remove entire cli-tools integration from ~/.bashrc
    if [[ "$1" == "--all" ]]; then
        read -r -p "Are you sure you want to remove ALL cli-tools from ~/.bashrc? [y/N]: " confirm
        if [[ "$confirm" =~ ^[Yy]$ ]]; then
            sed -i "/# >>> cli-tools >>>/,/# <<< cli-tools <<</d" "$HOME/.bashrc"
            echo "Removed cli-tools from ~/.bashrc. Restart your terminal to apply."
        else
            echo "Cancelled."
        fi
        return 0
    fi

    # Option 2: Re-enable a disabled tool
    if [[ "$1" == "--restore" ]]; then
        local target="$2"
        if [[ -z "$target" ]]; then
            echo "Error: Specify a tool name to restore (e.g., uninstall --restore \"up\")." >&2
            return 1
        fi
        if [[ -f "$func_dir/$target.sh.disabled" ]]; then
            mv "$func_dir/$target.sh.disabled" "$func_dir/$target.sh"
            source "$func_dir/$target.sh"
            echo "Restored and activated '$target'."
        else
            echo "No disabled tool found named '$target'." >&2
            return 1
        fi
        return 0
    fi

    # Option 3: Disable a specific tool
    local target="$1"

    # Protect uninstall itself from being disabled accidentally
    if [[ "$target" == "uninstall" ]]; then
        echo "Error: Cannot disable 'uninstall' itself. Use 'uninstall --all' instead." >&2
        return 1
    fi

    local target_file="$func_dir/$target.sh"
    if [[ ! -f "$target_file" ]]; then
        echo "Tool not found: '$target'" >&2
        return 1
    fi

    read -r -p "Are you sure you want to disable '$target'? [y/N]: " confirm
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        mv "$target_file" "$target_file.disabled"
        unset -f "$target" 2>/dev/null || true
        echo "Disabled '$target' (renamed to $target.sh.disabled)."
    else
        echo "Cancelled."
    fi
}
