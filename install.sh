#!/usr/bin/env sh

set -e

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
MARKER="# >>> cli-tools >>>"
END_MARKER="# <<< cli-tools <<<"

cat << 'EOM' > "$REPO_DIR/.cli-tools-init.sh"
CLI_TOOLS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd)"
[ -z "$CLI_TOOLS_DIR" ] && CLI_TOOLS_DIR="$HOME/cli-tools"

case ":$PATH:" in
    *":$CLI_TOOLS_DIR/bin:"*) ;;
    *) export PATH="$CLI_TOOLS_DIR/bin:$PATH" ;;
esac

if [ -n "$BASH_VERSION" ] || [ -n "$ZSH_VERSION" ]; then
    for func_file in "$CLI_TOOLS_DIR"/lib/*.sh "$CLI_TOOLS_DIR"/functions/*.sh "$CLI_TOOLS_DIR"/*.sh; do
        if [ -f "$func_file" ]; then
            base_name="$(basename "$func_file")"
            case "$base_name" in
                install.sh|.cli-tools-init.sh) continue ;;
                *) . "$func_file" ;;
            esac
        fi
    done
fi
EOM

RC_CANDIDATES="
$HOME/.bashrc
$HOME/.bash_profile
$HOME/.zshrc
$HOME/.profile
$HOME/.kshrc
$HOME/.mkshrc
"

CONFIGURED_COUNT=0

for rc in $RC_CANDIDATES; do
    if [ -f "$rc" ]; then
        if grep -q "$MARKER" "$rc" 2>/dev/null; then
            awk -v s="$MARKER" -v e="$END_MARKER" '$0==s{f=1;next} $0==e{f=0;next} !f' "$rc" > "${rc}.tmp" && mv "${rc}.tmp" "$rc"
        fi
        printf "\n%s\n[ -f \"%s/.cli-tools-init.sh\" ] && . \"%s/.cli-tools-init.sh\"\n%s\n" "$MARKER" "$REPO_DIR" "$REPO_DIR" "$END_MARKER" >> "$rc"
        echo "[+] Yapılandırıldı: $rc"
        CONFIGURED_COUNT=$((CONFIGURED_COUNT + 1))
    fi
done

FISH_CONFIG="$HOME/.config/fish/config.fish"
if command -v fish >/dev/null 2>&1 || [ -f "$FISH_CONFIG" ]; then
    mkdir -p "$(dirname "$FISH_CONFIG")"
    touch "$FISH_CONFIG"
    if grep -q "$MARKER" "$FISH_CONFIG" 2>/dev/null; then
        awk -v s="$MARKER" -v e="$END_MARKER" '$0==s{f=1;next} $0==e{f=0;next} !f' "$FISH_CONFIG" > "${FISH_CONFIG}.tmp" && mv "${FISH_CONFIG}.tmp" "$FISH_CONFIG"
    fi
    printf "\n%s\nif test -d \"%s/bin\"; fish_add_path \"%s/bin\"; end\n%s\n" "$MARKER" "$REPO_DIR" "$REPO_DIR" "$END_MARKER" >> "$FISH_CONFIG"
    echo "[+] Yapılandırıldı: $FISH_CONFIG (Fish Shell)"
    CONFIGURED_COUNT=$((CONFIGURED_COUNT + 1))
fi

if [ "$CONFIGURED_COUNT" -eq 0 ]; then
    touch "$HOME/.profile"
    printf "\n%s\n[ -f \"%s/.cli-tools-init.sh\" ] && . \"%s/.cli-tools-init.sh\"\n%s\n" "$MARKER" "$REPO_DIR" "$REPO_DIR" "$END_MARKER" >> "$HOME/.profile"
    echo "[+] Varsayılan profil oluşturuldu ve yapılandırıldı: $HOME/.profile"
fi

echo ""
echo "Kurulum tamamlandı! Aktif etmek için terminali yeniden başlatın veya şunu çalıştırın:"
echo "  exec \$SHELL"
