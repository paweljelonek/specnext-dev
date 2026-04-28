#!/usr/bin/env bash
# =============================================================================
# ZX Spectrum Next Development Environment Setup
# Supports: ZX Spectrum Next / N-GO
# CPU: Z80N (enhanced Z80 with Next extensions)
# Languages: Z80N Assembly, C (via z88dk / SDCC)
# For: Linux Mint / Ubuntu / Debian
# =============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

info()  { echo -e "${CYAN}[INFO]${NC} $*"; }
ok()    { echo -e "${GREEN}[ OK ]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERR ]${NC} $*"; exit 1; }

INSTALL_DIR="$HOME/.specnext-dev"
BIN_DIR="$HOME/.local/bin"
mkdir -p "$INSTALL_DIR" "$BIN_DIR"

# =============================================================================
# 1. SYSTEM DEPENDENCIES
# =============================================================================
info "Installing system dependencies..."
sudo apt-get update -qq
sudo apt-get install -y \
    build-essential \
    git \
    curl \
    wget \
    unzip \
    cmake \
    python3 \
    python3-pip \
    libsdl2-dev \
    libsdl2-image-dev \
    libpng-dev \
    zlib1g-dev \
    libboost-dev \
    dotnet-sdk-8.0 \
    sdcc \
    nasm
ok "Dependencies installed."

# =============================================================================
# 2. SJASMPLUS — Z80N ASSEMBLER (PRIMARY)
# =============================================================================
info "Installing sjasmplus assembler..."
if ! command -v sjasmplus &>/dev/null; then
    cd "$INSTALL_DIR"
    git clone --depth 1 https://github.com/z00m128/sjasmplus.git sjasmplus-src
    cd sjasmplus-src
    make -j"$(nproc)"
    cp sjasmplus "$BIN_DIR/"
    ok "sjasmplus installed."
    cd "$INSTALL_DIR"
else
    ok "sjasmplus already installed: $(sjasmplus --version 2>&1 | head -1)"
fi

# =============================================================================
# 3. Z88DK — C COMPILER WITH SPECTRUM NEXT TARGET
# =============================================================================
info "Installing z88dk (C compiler for Z80/Next)..."
Z88DK_DIR="$INSTALL_DIR/z88dk"
if [ ! -d "$Z88DK_DIR" ]; then
    cd "$INSTALL_DIR"
    git clone --depth 1 --recursive https://github.com/z88dk/z88dk.git z88dk
    cd z88dk
    chmod +x build.sh
    ./build.sh 2>&1 | tail -5
    cat > "$BIN_DIR/zcc" << EOF
#!/usr/bin/env bash
export PATH="$INSTALL_DIR/z88dk/bin:\$PATH"
export ZCCCFG="$INSTALL_DIR/z88dk/lib/config"
zcc "\$@"
EOF
    chmod +x "$BIN_DIR/zcc"
    ok "z88dk installed."
    cd "$INSTALL_DIR"
else
    ok "z88dk already installed."
fi

# =============================================================================
# 4. SDCC — SMALL DEVICE C COMPILER (Z80 BACKEND)
# =============================================================================
info "Checking SDCC..."
if command -v sdcc &>/dev/null; then
    ok "SDCC already installed: $(sdcc --version 2>&1 | head -1)"
else
    sudo apt-get install -y sdcc
    ok "SDCC installed."
fi

# =============================================================================
# 5. ZESARUX — ZX SPECTRUM NEXT EMULATOR (LINUX NATIVE)
# =============================================================================
info "Installing ZEsarUX emulator..."
if ! command -v zesarux &>/dev/null; then
    sudo apt-get install -y zesarux 2>/dev/null || {
        info "Building ZEsarUX from source..."
        cd "$INSTALL_DIR"
        git clone --depth 1 https://github.com/chernandezba/zesarux.git zesarux-src
        cd zesarux-src/src
        ./configure
        make -j"$(nproc)"
        cp zesarux "$BIN_DIR/"
        ok "ZEsarUX built."
        cd "$INSTALL_DIR"
    }
    ok "ZEsarUX installed."
else
    ok "ZEsarUX already installed."
fi

# =============================================================================
# 6. CSPECT — SPECTRUM NEXT EMULATOR (via .NET)
# =============================================================================
info "Installing CSpect emulator..."
CSPECT_DIR="$INSTALL_DIR/CSpect"
if [ ! -d "$CSPECT_DIR" ]; then
    mkdir -p "$CSPECT_DIR"
    warn "CSpect requires manual download."
    warn "  Download from: https://dailly.blogspot.com/"
    warn "  Extract to: $CSPECT_DIR/"
    warn "  Run with: dotnet $CSPECT_DIR/CSpect.dll <options>"
    # Wrapper script for convenience
    cat > "$BIN_DIR/cspect" << EOF
#!/usr/bin/env bash
dotnet "$CSPECT_DIR/CSpect.dll" "\$@"
EOF
    chmod +x "$BIN_DIR/cspect"
    ok "CSpect wrapper created (manual download required)."
else
    ok "CSpect directory found."
fi

# =============================================================================
# 7. NXTPACK / NEX TOOLS — .NEX FILE CREATION
# =============================================================================
info "Installing nex/nxt tools..."
NXTPACK_BIN="$BIN_DIR/nxtpack"
if [ ! -f "$NXTPACK_BIN" ]; then
    cd "$INSTALL_DIR"
    git clone --depth 1 https://github.com/squishykid/nex.git nex-src 2>/dev/null || {
        warn "nex tools not found — install manually if needed."
    }
    if [ -d "$INSTALL_DIR/nex-src" ]; then
        cd nex-src
        make -j"$(nproc)" 2>/dev/null || true
        find . -name "nxtpack" -o -name "nex" -type f -exec cp {} "$BIN_DIR/" \; 2>/dev/null || true
        ok "nex tools installed."
        cd "$INSTALL_DIR"
    fi
else
    ok "nxtpack already installed."
fi

# =============================================================================
# 8. BAS2TAP — BASIC TO TAP CONVERTER
# =============================================================================
info "Installing bas2tap..."
BAS2TAP_BIN="$BIN_DIR/bas2tap"
if [ ! -f "$BAS2TAP_BIN" ]; then
    cd "$INSTALL_DIR"
    git clone --depth 1 https://github.com/speccytools/bas2tap.git bas2tap-src
    cd bas2tap-src
    make -j"$(nproc)"
    cp bas2tap "$BIN_DIR/"
    ok "bas2tap installed."
    cd "$INSTALL_DIR"
else
    ok "bas2tap already installed."
fi

# =============================================================================
# 9. BIN2TAP — BINARY TO TAP CONVERTER
# =============================================================================
info "Installing bin2tap..."
BIN2TAP_BIN="$BIN_DIR/bin2tap"
if [ ! -f "$BIN2TAP_BIN" ]; then
    cd "$INSTALL_DIR"
    git clone --depth 1 https://github.com/speccytools/bin2tap.git bin2tap-src 2>/dev/null || {
        # Fallback: simple C implementation
        cat > /tmp/bin2tap.c << 'CSRC'
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(int argc, char *argv[]) {
    if (argc < 4) { fprintf(stderr, "Usage: bin2tap <input.bin> <output.tap> <load_addr>\n"); return 1; }
    FILE *in = fopen(argv[1], "rb"); if (!in) { perror("input"); return 1; }
    fseek(in, 0, SEEK_END); long len = ftell(in); rewind(in);
    unsigned char *buf = malloc(len); fread(buf, 1, len, in); fclose(in);
    int addr = (int)strtol(argv[3], NULL, 0);
    FILE *out = fopen(argv[2], "wb"); if (!out) { perror("output"); return 1; }
    // Header block
    unsigned char hdr[19] = {19,0,0,0,3};
    memset(hdr+5, 32, 10);
    hdr[15] = len & 0xFF; hdr[16] = (len >> 8) & 0xFF;
    hdr[17] = addr & 0xFF; hdr[18] = (addr >> 8) & 0xFF;
    unsigned char chk = 0; for (int i=2; i<19; i++) chk ^= hdr[i];
    fwrite(hdr, 1, 19, out);
    fputc(chk, out);
    // Data block
    unsigned short dlen = (unsigned short)(len + 2);
    fwrite(&dlen, 2, 1, out);
    fputc(0xFF, out); chk = 0xFF;
    fwrite(buf, 1, len, out);
    for (long i = 0; i < len; i++) chk ^= buf[i];
    fputc(chk, out);
    fclose(out); free(buf);
    printf("Written %ld bytes to %s (load addr: %d)\n", len, argv[2], addr);
    return 0;
}
CSRC
        gcc -o "$BIN_DIR/bin2tap" /tmp/bin2tap.c
        ok "bin2tap built from fallback source."
    }
    if [ -d "$INSTALL_DIR/bin2tap-src" ]; then
        cd bin2tap-src
        make -j"$(nproc)" 2>/dev/null && cp bin2tap "$BIN_DIR/" || true
        cd "$INSTALL_DIR"
    fi
else
    ok "bin2tap already installed."
fi

# =============================================================================
# 10. VORTEX TRACKER II — AY MUSIC TOOL
# =============================================================================
info "Checking Vortex Tracker II..."
VT_DIR="$INSTALL_DIR/VortexTracker"
if [ ! -d "$VT_DIR" ]; then
    mkdir -p "$VT_DIR"
    warn "Vortex Tracker II requires manual download."
    warn "  Download from: https://github.com/ivanpirog/vortextracker"
    warn "  or: https://bulba.untergrund.net/vortex_e.htm"
    warn "  Extract to: $VT_DIR/"
else
    ok "Vortex Tracker II directory found."
fi

# =============================================================================
# 11. DEZOG — VS CODE DEBUGGER FOR Z80
# =============================================================================
info "Checking DeZog (VS Code Z80 debugger)..."
if command -v code &>/dev/null; then
    code --install-extension maziac.dezog 2>/dev/null && ok "DeZog VS Code extension installed." || \
    warn "Could not install DeZog automatically — install manually: maziac.dezog"
else
    warn "VS Code not found — install DeZog extension manually: maziac.dezog"
fi

# =============================================================================
# 12. SPECTRUM NEXT SYSTEM ROMs / SD IMAGE
# =============================================================================
info "Checking Spectrum Next system files..."
ROMS_DIR="$INSTALL_DIR/roms"
if [ ! -d "$ROMS_DIR" ]; then
    mkdir -p "$ROMS_DIR"
    warn "Spectrum Next system ROMs and SD image are required for emulation."
    warn "  Download the official distribution SD image from:"
    warn "  https://www.specnext.com/downloads/"
    warn "  Extract to: $ROMS_DIR/"
fi

# =============================================================================
# 13. ADD ~/.local/bin TO PATH
# =============================================================================
SHELL_RC="$HOME/.bashrc"
[ -n "${ZSH_VERSION:-}" ] || [ -f "$HOME/.zshrc" ] && SHELL_RC="$HOME/.zshrc"

if ! grep -q 'specnext-dev\|\.local/bin' "$SHELL_RC" 2>/dev/null; then
    echo '' >> "$SHELL_RC"
    echo '# ZX Spectrum Next Development tools' >> "$SHELL_RC"
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$SHELL_RC"
    info "Added ~/.local/bin to PATH in $SHELL_RC"
fi

# =============================================================================
# SUMMARY
# =============================================================================
echo ""
echo -e "${GREEN}============================================================${NC}"
echo -e "${GREEN}  ZX Spectrum Next Dev environment ready!${NC}"
echo -e "${GREEN}============================================================${NC}"
echo ""
echo "  Installed tools:"
echo ""
echo "  ASSEMBLERS:"
echo "    sjasmplus — $(command -v sjasmplus && sjasmplus --version 2>&1 | head -1 || echo 'not available')"
echo "    nasm      — $(command -v nasm      && nasm --version 2>&1 | head -1     || echo 'not available')"
echo ""
echo "  C COMPILERS:"
echo "    zcc  — $(command -v zcc  && echo 'available (z88dk, target: +zxn)' || echo 'not available')"
echo "    sdcc — $(command -v sdcc && sdcc --version 2>&1 | head -1          || echo 'not available')"
echo ""
echo "  EMULATORS:"
echo "    zesarux — ZEsarUX (Linux native, Spectrum Next support)"
echo "    cspect  — CSpect via .NET (manual download required)"
echo ""
echo "  TAPE / FILE TOOLS:"
echo "    bas2tap — BASIC to TAP converter"
echo "    bin2tap — binary to TAP converter"
echo ""
echo "  MUSIC:"
echo "    Vortex Tracker II — AY tracker (manual download, see $INSTALL_DIR/VortexTracker)"
echo ""
echo "  DEBUGGER:"
echo "    DeZog — VS Code extension (maziac.dezog)"
echo ""
echo -e "${YELLOW}  Manual downloads required:${NC}"
echo "    CSpect:              https://dailly.blogspot.com/"
echo "    Vortex Tracker II:   https://github.com/ivanpirog/vortextracker"
echo "    Next SD image/ROMs:  https://www.specnext.com/downloads/"
echo ""
echo -e "${YELLOW}  Restart your terminal or run: source $SHELL_RC${NC}"
echo ""
echo "  Useful links:"
echo "    https://wiki.specnext.dev/"
echo "    https://www.specnext.com/category/tutorial/"
echo "    https://z88dk.org/site//"
echo ""
