#!/data/data/com.termux/files/usr/bin/bash
# ai-coder Termux Installer
# curl -sL https://ailinux.me/ai-coder-termux | bash

# CWD fix — curl|bash hat kein gültiges Verzeichnis (Termux-Bug)
cd "${HOME:-/data/data/com.termux/files/home}" 2>/dev/null || cd /tmp

set -e

RED='\033[0;31m'; GREEN='\033[0;32m'; CYAN='\033[0;36m'; NC='\033[0m'

echo -e "${CYAN}"
echo "╔══════════════════════════════════════╗"
echo "║   ai-coder — Termux Installer        ║"
echo "║   AILinux Agent für Android          ║"
echo "╚══════════════════════════════════════╝"
echo -e "${NC}"

# Separate installer runs must not move each other's source or launcher.
if [[ "${HOME:-}" != /* || ! -d "$HOME" || "$HOME" == / ]]; then
    echo "Installation abgebrochen: HOME-Verzeichnis ungueltig." >&2
    exit 1
fi
INSTALL_DIR="$HOME/.local/lib/aicoder-src"
BIN_DIR="$HOME/.local/bin"
WRAPPER_PATH="$BIN_DIR/aicoder"
LOCK_DIR="${INSTALL_DIR%/*}/.aicoder-install.lock"
mkdir -p -- "${INSTALL_DIR%/*}"
if ! mkdir -- "$LOCK_DIR"; then
    echo "Installation blockiert: $LOCK_DIR" >&2
    echo "Laeuft kein Installer mehr, pruefe zuerst die Sicherungen und entferne nur das leere Sperrverzeichnis." >&2
    exit 1
fi
STAGE=
PREVIOUS=
WRAPPER_STAGE=
PROMOTING=0
INSTALLED=0

cleanup_update() {
    if [ "$INSTALLED" -eq 0 ]; then
        # A successful same-directory wrapper rename commits the update.
        if [ "$PROMOTING" -eq 1 ] && [ -n "$WRAPPER_STAGE" ] &&
            [ ! -e "$WRAPPER_STAGE" ]; then
            INSTALLED=1
        else
            if [ "$PROMOTING" -eq 1 ] && [ ! -e "$STAGE/candidate" ] &&
                ! mv -T -- "$INSTALL_DIR" "$STAGE/candidate"; then
                echo "Rollback fehlgeschlagen. Sicherung pruefen: $STAGE" >&2
                return 1
            fi
            if { [ -e "$PREVIOUS" ] || [ -L "$PREVIOUS" ]; } &&
                ! mv -T -- "$PREVIOUS" "$INSTALL_DIR"; then
                echo "Rollback fehlgeschlagen. Vorherige Installation: $PREVIOUS" >&2
                return 1
            fi
        fi
    fi
    if [ -n "$WRAPPER_STAGE" ]; then rm -f -- "$WRAPPER_STAGE"; fi
    if [ -e "$PREVIOUS" ] || [ -L "$PREVIOUS" ]; then
        echo "Vorherige Installation gesichert: $PREVIOUS"
    else
        rm -rf -- "$STAGE"
    fi
}
finish_update() {
    local rc=$?
    trap - EXIT INT TERM
    if [ -n "$STAGE" ]; then cleanup_update || true; fi
    if ! rmdir -- "$LOCK_DIR"; then
        echo "Sperrverzeichnis konnte nicht aufgeloest werden: $LOCK_DIR" >&2
    fi
    exit "$rc"
}
trap finish_update EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# Deps installieren
echo -e "${CYAN}[1/4] Pakete installieren...${NC}"
pkg update -y -q
pkg install -y python git curl openssl-tool

# Optional official Mistral Vibe runtime. AICoder itself works without uv;
# Termux uses its native uv package, never a glibc Linux bootstrap binary.
if ! command -v uv >/dev/null 2>&1; then
    if pkg install -y uv && uv --version >/dev/null 2>&1; then
        echo -e "${GREEN}uv: Mistral-Vibe-Abhaengigkeit installiert.${NC}"
    else
        echo -e "${RED}Hinweis: uv nicht verfuegbar; nur Mistral Vibe bleibt deaktiviert.${NC}"
    fi
fi

# ai-coder deps (kein pip upgrade — kaputt in Termux)
echo -e "${CYAN}[2/4] Python-Deps installieren...${NC}"
PYTHONPATH="" pip3 install --quiet httpx rich typer certifi urllib3 markdown prompt-toolkit 2>/dev/null || \
  PYTHONPATH="" pip install --quiet httpx rich typer certifi urllib3 markdown prompt-toolkit

echo -e "${CYAN}[3/4] ai-coder holen...${NC}"

# Source neben der bestehenden Installation vorbereiten.
mkdir -p -- "$BIN_DIR"
STAGE=$(mktemp -d "${INSTALL_DIR%/*}/.aicoder-update.XXXXXX")
PREVIOUS="$STAGE/previous-source"
AICODER_REF="${AICODER_REF:-master}"
git clone --depth=1 --branch "$AICODER_REF" -q \
  https://github.com/derleiti/ai-coder.git "$STAGE/candidate"
ENTRY_POINT="$STAGE/candidate/aicoder/__main__.py"
if [ ! -f "$ENTRY_POINT" ]; then
    echo "Installation abgebrochen: Python-Einstiegspunkt fehlt." >&2
    exit 1
fi
python3 -c 'import pathlib, sys; p = pathlib.Path(sys.argv[1]); compile(p.read_bytes(), str(p), "exec")' "$ENTRY_POINT"

# Wrapper vorbereiten, bevor der bestehende Checkout verschoben wird.
WRAPPER_STAGE=$(mktemp "$BIN_DIR/.aicoder-wrapper.XXXXXX")
cat > "$WRAPPER_STAGE" << 'WRAPPER'
#!/data/data/com.termux/files/usr/bin/bash
# CWD fix — Python crasht wenn getcwd() fehlschlägt
cd "${HOME:-/data/data/com.termux/files/home}" 2>/dev/null || cd /tmp
export PYTHONPATH="$HOME/.local/lib/aicoder-src:$PYTHONPATH"
exec python3 -m aicoder "$@"
WRAPPER
chmod +x -- "$WRAPPER_STAGE"
if [ -e "$INSTALL_DIR" ] || [ -L "$INSTALL_DIR" ]; then
    if [ -e "$WRAPPER_PATH" ] || [ -L "$WRAPPER_PATH" ]; then
        cp -pP -- "$WRAPPER_PATH" "$STAGE/previous-wrapper"
    fi
    mv -T -- "$INSTALL_DIR" "$PREVIOUS"
fi
PROMOTING=1
mv -T -- "$STAGE/candidate" "$INSTALL_DIR"
mv -fT -- "$WRAPPER_STAGE" "$WRAPPER_PATH"
INSTALLED=1

# PATH sicherstellen
if ! grep -q 'local/bin' "$HOME/.bashrc" 2>/dev/null; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi

echo -e "${CYAN}[4/4] Fertig!${NC}"
echo ""
echo -e "${GREEN}✓ ai-coder installiert!${NC}"
echo ""
echo "  Starten:"
echo "    source ~/.bashrc"
echo "    aicoder"
echo ""
echo "  Oder direkt:"
echo "    $HOME/.local/bin/aicoder"
echo ""
echo -e "${CYAN}  Backend: https://api.ailinux.me${NC}"
echo -e "${CYAN}  Beta-Code: AILINUX2026${NC}"
