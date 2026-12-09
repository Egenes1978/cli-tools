# cli-tools

A lightweight collection of practical Bash functions and CLI utilities for daily terminal workflows.

## Installation

    git clone https://github.com/Egenes1978/cli-tools.git
    cd cli-tools
    chmod +x install.sh
    ./install.sh
    source ~/.bashrc

## Tools

### path
Resolves the absolute path of files, directories, or installed commands in a single step.

### up
Navigate upward in the directory tree by level count (`up 3`) or by jumping directly to a named ancestor directory (`up projects`).

### uninstall
Safely disable a specific tool (`uninstall "up"`), restore it (`uninstall --restore "up"`), or remove the entire toolkit (`uninstall --all`) with interactive confirmation.
