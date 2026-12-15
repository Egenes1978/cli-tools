# cli-tools

![ShellCheck](https://github.com/Egenes1978/cli-tools/actions/workflows/lint.yml/badge.svg)
![Shell](https://img.shields.io/badge/Shell-Bash-4EAA25?logo=gnu-bash&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.8+-3776AB?logo=python&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-blue.svg)
![Platform](https://img.shields.io/badge/Platform-Linux-FCC624?logo=linux&logoColor=black)

A lightweight collection of modular Bash functions and CLI utilities built to streamline daily terminal and security workflows.

## Installation

```bash
git clone https://github.com/Egenes1978/cli-tools.git
cd cli-tools
chmod +x install.sh
./install.sh
exec $SHELL
```

## Tools

### `path`
Resolves the absolute path of files, directories, or installed commands in a single step. Checks the current working directory first, falls back to `$PATH` binaries, and finally searches recursively under `$HOME`.

```bash
path                  # Print current working directory path
path john             # Resolve binary path -> /usr/sbin/john
path -d 8 report.pdf  # Search up to 8 levels deep under $HOME
```

### `up`
Navigate upward in the directory tree by level count or by jumping directly to a named parent directory.

```bash
up                    # Move up 1 directory (cd ..)
up 3                  # Move up 3 directories
up cli-tools          # Jump directly to the 'cli-tools' ancestor directory
```

### `hasher` (`v13.1.0`)
Smart hash identification, zero-flag autopilot extraction, and multi-stage cracking tool combining an **instant in-memory Python pre-scan engine** (with 16-thread GIL-free PBKDF2 and RFC-1320 MD4/NTLM) with **hardware-aware `hashcat` (`-O -w 3 -D 2`)** GPU/CPU acceleration. Press `Enter` during any Hashcat stage to view live completion percentage, speed, and ETA.

#### Key Capabilities
- **Instant Python Pre-Scan & 16-Thread PBKDF2 Engine:** Cracks empty passwords, built-in CTF pools, username/domain derivatives (`jdoe@corp.io` -> `Corp2026!`), small/partial masks (`<= 200K`), Django PBKDF2-SHA256 (`-m 10000`, 16-thread OpenSSL), and top wordlist tiers in milliseconds before spawning Hashcat.
- **Hardware-Aware GPU/CPU Engine & Tiered KDF Slicing:** Auto-detects discrete GPUs (`-D 2` priority with automatic CPU fallback) and slices slow KDF modes (`bcrypt`, `sha512crypt`, `PBKDF2`, `md5crypt`) into `Top-10K` -> `Top-100K` -> full wordlist tiers while sweeping multi-mode candidates across `Top-1M` first.
- **Zero-Flag Positional Autopilot & Auto Rule Packs:** Automatically classifies positional masks (`2026-?d?d-?d?d`), `.rule` files (`best64.rule`), target URLs, and keyword seeds without extra flags; `hasher --setup` downloads and manages 5 standard rule packs (~131K rules) in `~/.hasher/rules`.
- **Enterprise & CTF Format Support:** Raw hex (`MD5`, `MD4`, `NTLM`, `SHA1`, `SHA2-224/256/384/512`, `SHA3`, `BLAKE2`, `Keccak`, `RIPEMD-160`, `Whirlpool`), double hashes (`md5(md5)`, `sha1(sha1)`), salted (`hash:salt`, `salt:hash`, HMAC), **Kerberoast TGS-REP (`-m 13100`)**, **AS-REP Roast (`-m 18200`)**, **NetNTLMv1/v2 (`-m 5500/5600`)**, **JWT (`-m 16500`)**, **MySQL 4.1/5 (`-m 300`)**, **Django PBKDF2-SHA256 (`-m 10000`)**, **Apache `.htpasswd` APR1 (`-m 1600`)**, **LDAP `{SHA}`/`{SSHA}` (`-m 101/111`)**, and Linux modular crypt (`$1$`, `$5$`, `$6$`, `$2a$`/`$2b$`/`$2y$`, `$P$`).
- **Smart Input Extractor:** Automatically extracts hashes from `/etc/shadow`, Windows SAM dumps, `.htpasswd`, `user:hash:salt`, **JSON**, **CSV**, **Markdown**, URL-encoded strings, `0x`-prefixed hex, Base64-encoded digests, and multi-block CTF prompts.

#### Usage Examples

```bash
# Initial Setup & Diagnostics
hasher --setup                                                # Download standard rule packs & verify GPU/OpenCL
hasher --doctor                                               # Inspect GPU/CPU devices, PBKDF2 threads & rules

# Basic, Smart Extraction & Zero-Flag Autopilot
hasher 5f4dcc3b5aa765d61d8327deb882cf99                       # Auto-detect and crack raw hash
hasher e5d8870e5bdd26602cab8dbe07a942c8669e56d6:tryhackme     # Crack salted hash (hash:salt)
hasher 'root:$6$xyz...:19000:0:99999:7:::'                    # Extract and crack from /etc/shadow
hasher <hash> '2026-?d?d-?d?d'                                # Zero-flag partial/full mask attack (-a 3)
hasher <hash> best64.rule                                     # Zero-flag external rule attack
hasher <hash> https://target.example                          # Zero-flag webpage scrape + crack
hasher -p                                                     # Interactive paste mode (prompt + hints + hashes)
cat dump.txt | hasher                                         # Pipe stdin (SAM, JSON, CSV, or mixed blocks)

# Batch Processing & Reporting
hasher -f hashes.txt -o cracked.txt --json report.json        # Batch crack and export TXT + JSON reports
hasher --format e5d8870e5bdd26602cab8dbe07a942c8669e56d6      # Inspect format and candidate modes only
hasher --history                                              # View previously cracked hashes

# Explicit Targeted Attacks & Configuration
hasher --mask '?d?d?d?d?d?d' --increment --inc-min 4 <hash>   # Incremental brute-force (4-6 digits)
hasher --hybrid '?d?d?s' <hash>                               # Hybrid wordlist + mask (-a 6)
hasher --combine second.txt --sep '-' <hash>                  # Combinator attack with separator (-a 1)
hasher -M leet,chained <hash>                                 # Built-in CTF mutation matrix
hasher --seed 'john doe' <hash>                               # Generate permutations from target keywords
hasher --set-wordlist ~/wordlists/rockyou.txt                 # Persistently set default wordlist
```

#### Flags Reference

| Category | Flag | Description |
| :--- | :--- | :--- |
| **Wordlists & Sources** | `-w, --wordlist FILE` | Use a specific wordlist for this run |
| | `--set-wordlist PATH` | Persistently change the default wordlist |
| | `--seed WORDS` | Generate a dynamic wordlist from target names/keywords |
| | `--scrape URL` | Scrape text from a webpage to build a temporary wordlist |
| | `--min-len N` | Minimum word length for `--scrape` (default: `4`) |
| **Attack Modes** | `-p, --paste` | Interactive multi-line paste mode for prompt + hash blocks |
| | `--fast` | Disable autopilot mutations; run a straight wordlist pass only |
| | `--deep` | Run full-wordlist mutations and heavy rule packs (`d3ad0ne`, `OneRuleToRuleThemAll`) |
| | `-M, --mutate [TYPES]` | Run specific mutations: `all`, `case`, `reverse`, `repeat`, `leet`, `chained`, `border`, `strip` |
| | `-r, --rules RULE` | External Hashcat rule file (repeatable; `auto` = `best64.rule`) |
| | `--mask MASK` | Mask/brute-force attack (`-a 3`) |
| | `--hybrid MASK` | Hybrid Wordlist + Mask (`-a 6`) |
| | `--hybrid-pre MASK` | Hybrid Mask + Wordlist (`-a 7`) |
| | `--increment`, `--inc-min`, `--inc-max` | Enable incremental length range for mask/hybrid attacks |
| | `--combine FILE`, `--sep CHAR` | Combinator attack (`-a 1`) with optional word separator |
| **Detection & Output** | `-m, --mode ID` | Manually force a specific Hashcat mode ID |
| | `-i, --identify-only, --format` | Identify hash structure and candidate modes without cracking |
| | `--max-modes N` | Max candidate modes to test in stage 1 (default: `5`) |
| | `--all-modes` | Unlock algorithm lock and test all candidate modes |
| | `-f, --file` | Read hashes/context blocks from a file |
| | `-o, --output FILE` | Write cracked `hash:password` pairs to a file |
| | `--json FILE` | Export detailed cracking results to JSON |
| **Runtime & Diagnostics** | `--setup` | Download standard rule packs (`~/.hasher/rules`) and run diagnostics |
| | `--doctor` | Inspect Hashcat, GPU/OpenCL devices, PBKDF2 threads, and rule packs |
| | `--list-rules` | List all available `.rule` files in `~/.hasher/rules` and system paths |
| | `--cpu` | Force CPU execution even when a GPU is available |
| | `--no-py-fast` | Bypass instant Python pre-scan engine; use Hashcat directly |
| | `--no-cache` | Ignore potfile cache and perform a cold scan |
| | `--no-opt` | Disable Hashcat `-O` (Optimized Kernel) |
| | `--force` | Pass `--force` to Hashcat (ignore driver/OpenCL warnings) |
| | `--history` | Show all previously cracked hashes from `~/.hasher/hasher.pot` |
| | `-v, --version` | Display `hasher` version |

> **Environment Variables:** `HASHER_WORDLIST_DIR` (default `~/wordlists`), `HASHER_DEFAULT_WORDLIST` (default `rockyou.txt`), and `HASHER_CONFIG_DIR` (default `~/.hasher`).

### `peel` (`v1.5.4`)
Zero-dependency automatic multi-layer encoding, classical cipher, image steganography, archive, and binary/PCAP decoder powered by a built-in English & Turkish language model. Automatically detects one-way cryptographic hashes (standalone or unwrapped from encoding layers) and prints ready-to-run `hasher` commands.

#### Key Capabilities
- **Multi-Layer BFS Solver:** Recursively peels nested encodings, compressions, and ciphers up to 8 layers deep (configurable up to 16 via `--max-depth`), including unwrapping encoded inner CTF flags.
- **Encodings & Compression:** `Base64` (standard/URL-safe), `Base32`, `Base45`, `Base58`, `Base62`, `Base85/Ascii85`, `Base91`, `Hex`, `Binary`, `Decimal / Big-Decimal`, `Octal`, `A1Z26`, `URL`, `HTML entities`, `Unicode escapes`, `Quoted-Printable`, `UUencode`, `JWT` (auto-decodes nested claims), `Brainfuck`, `Morse`, `Bacon`, `Polybius`, `Tap Code`, `NATO Phonetic`, `Braille`, `Zero-width` & `Whitespace` stego, plus `Gzip`, `Zlib`, `Bzip2`, and `LZMA/XZ`.
- **Keyless & Keyed Cipher Crackers:** Keyless auto-cracking for `Caesar / ROT13 / ROT18 / ROT47`, `Atbash`, `Reverse`, `Rail Fence`, `Affine`, `Single-Byte XOR`, `Repeating-Key XOR`, and `Vigenère`; explicit key support (`-k` or inline `text:key`) for `Vigenère`, `Beaufort`, `Autokey`, `XOR` (text/hex), `RC4`, `Rail Fence`, and `Caesar`.
- **Image Steganography, Visual Stegsolve & Carving:** Inspects `PNG`, `JPEG`, `GIF`, `BMP`, `WebP`, `TIFF`, and `SVG` — extracts EXIF/XMP/IPTC/comments/custom chunks, repairs corrupted headers & tampered PNG IHDR heights, scans 1-bit & 2-bit LSB channels, generates Stegsolve bit-planes / auto-contrast / random colormaps / contact sheets (`-p`), carves trailing EOF data and embedded `ZIP`/`RAR4`/`RAR5`/`7z`/`PNG`/`JPEG`, and optionally invokes `steghide`, `outguess`, `zbarimg` (QR), and `tesseract` (OCR).
- **Binary, PCAP & Archive Triage:** Extracts ASCII/UTF-16/Base64/Hex flags and embedded archives from `ELF`/`PE`/`Mach-O` binaries, decodes HTTP Basic Auth & payloads from `PCAP`/`PCAPNG` captures, and unpacks `ZIP`/`RAR`/`7z` archives with optional password or wordlist cracking.

#### Usage Examples

```bash
# Strings, Files, Stdin & Clipboard
peel 'U29tZSBlbmNvZGVkIHN0cmluZw=='            # Auto-detect and peel multi-layer encoding
peel 'ciphertext:mysecretkey'                  # Decode using inline key syntax (text:key)
peel -k mysecretkey ciphertext.txt             # Decode with explicit key (Vigenere/XOR/RC4/ZIP/steghide)
peel -a                                        # Decode directly from system clipboard
echo '68656c6c6f20776f726c64' | peel -q        # Quiet pipe mode (raw output only)
peel                                           # Interactive multi-line paste mode

# Image Steganography, Stegsolve & Forensics
peel challenge.png                             # Full metadata, LSB, EOF carving & corruption repair scan
peel -p challenge.png                          # Stegsolve mode: generate bit-planes & contact sheet
peel -x challenge.jpg                          # Extract all carved/embedded files to ./peel_extracted
peel -X ./loot challenge.png                   # Extract carved/embedded files to custom directory
peel -w ~/wordlists/rockyou.txt stego.jpg      # Crack steghide / password-protected ZIP & RAR archives

# Binary, PCAP & Automation
peel capture.pcapng                            # Extract flags, HTTP Basic Auth & carved payloads
peel --json challenge.png                      # Machine-readable JSON output
peel -o decoded.txt encoded.txt                # Save decoded output to file
```

#### Flags Reference

| Category | Flag | Description |
| :--- | :--- | :--- |
| **Input & Keys** | `-k, --key KEY` | Explicit key for Vigenère, Beaufort, Autokey, XOR, RC4, ZIP/RAR, or steghide |
| | `-w, --wordlist PATH` | Wordlist for cracking steghide or password-protected ZIP/RAR archives |
| | `-f, --file PATH` | Explicitly read ciphertext, binary, archive, or image from a file |
| | `-a, --clipboard` | Read input from clipboard (`wl-paste`, `xclip`, `xsel`, `pbpaste`, PowerShell) |
| **Stego & Extraction** | `-p, --planes` | Stegsolve mode: generate visual bit-planes, auto-contrast, colormap & sheet |
| | `-x, --extract` | Save all carved/embedded/repaired files to `./peel_extracted` |
| | `-X, --extract-dir DIR` | Save all carved/embedded/repaired files to a custom directory |
| **Output & Solver** | `-o, --output PATH` | Write decoded output to file |
| | `-s INPUT OUT` | Save decoded output to file (legacy positional syntax) |
| | `-q, --quiet` | Print decoded output only (suppress chain and status banners) |
| | `--json` | Emit machine-readable JSON output |
| | `--max-depth 1-16` | Maximum multi-layer decoding depth (default: `8`) |
| | `--timeout SEC` | Solver timeout in seconds (default: `20`) |
| | `-V, --version` | Display `peel` version |

### `uninstall`
Safely disable a specific tool, restore it later, or remove the entire toolkit from `~/.bashrc` with interactive confirmation.

```bash
uninstall                   # List all currently active tools
uninstall "up"              # Disable the 'up' command (with confirmation)
uninstall --restore "up"    # Re-enable a disabled command
uninstall --all             # Remove cli-tools integration from ~/.bashrc
```

## Adding New Tools

Drop any new `.sh` function file into the `functions/` directory (or standalone executables into `bin/`). They will be loaded automatically on your next shell session (or immediately after running `source ~/.bashrc`).

## License

This project is licensed under the [MIT License](LICENSE).
