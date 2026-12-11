# cli-tools

![ShellCheck](https://github.com/Egenes1978/cli-tools/actions/workflows/lint.yml/badge.svg)
![Shell](https://img.shields.io/badge/Shell-Bash-4EAA25?logo=gnu-bash&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-blue.svg)
![Platform](https://img.shields.io/badge/Platform-Linux-FCC624?logo=linux&logoColor=black)

A lightweight collection of modular Bash functions and CLI utilities built to streamline daily terminal workflows.

## Installation

    git clone https://github.com/Egenes1978/cli-tools.git
    cd cli-tools
    chmod +x install.sh
    ./install.sh
    source ~/.bashrc

## Tools

### `path`
Resolves the absolute path of files, directories, or installed commands in a single step. Checks the current working directory first, falls back to `$PATH` binaries, and finally searches recursively under `$HOME`.

    path                  # Print current working directory path
    path john             # Resolve binary path -> /usr/sbin/john
    path -d 8 report.pdf  # Search up to 8 levels deep under $HOME

### `up`
Navigate upward in the directory tree by level count or by jumping directly to a named parent directory.

    up                    # Move up 1 directory (cd ..)
    up 3                  # Move up 3 directories
    up cli-tools          # Jump directly to the 'cli-tools' ancestor directory

### `hasher`
Automatic hash identification and cracking wrapper powered by `hashcat` (`-O -w 3`). Detects raw hashes, `hash:salt` pairs, HMAC formats, and modular crypt strings (`$2y$`, `$6$`, etc.), and automatically extracts hashes from `/etc/shadow`, Windows SAM, or `user:hash` lines. Press `Enter` while cracking to view live completion percentage, speed, and ETA.

    hasher 5f4dcc3b5aa765d61d8327deb882cf99                     # Auto-detect and crack raw hash
    hasher e5d8870e5bdd26602cab8dbe07a942c8669e56d6:tryhackme # Crack salted hash (hash:salt)
    hasher 'root:$6$xyz...:19000:0:99999:7:::'                 # Auto-extract and crack from shadow line
    hasher --format e5d8870e5bdd26602cab8dbe07a942c8669e56d6  # Inspect format and candidate modes only
    hasher --set-wordlist ~/wordlists/seclists.txt            # Persistently change default wordlist
    hasher -r 5f4dcc3b5aa765d61d8327deb882cf99                # Apply rule-based mutations (best64)
    hasher -f hashes.txt                                      # Batch-crack hashes from a file
    hasher --history                                          # View previously cracked hashes

### `uninstall`
Safely disable a specific tool, restore it later, or remove the entire toolkit from `~/.bashrc` with interactive confirmation.

    uninstall                   # List all currently active tools
    uninstall "up"              # Disable the 'up' command (with confirmation)
    uninstall --restore "up"    # Re-enable a disabled command
    uninstall --all             # Remove cli-tools integration from ~/.bashrc

## Adding New Tools

Drop any new `.sh` function file into the `functions/` directory (or standalone executables into `bin/`). They will be loaded automatically on your next shell session (or immediately after running `source ~/.bashrc`).

## License

This project is licensed under the [MIT License](LICENSE).
