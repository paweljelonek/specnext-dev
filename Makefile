# =============================================================================
# Makefile for ZX Spectrum Next — sjasmplus / z88dk
# Usage:
#   make PROJECT=name          — assemble/compile project
#   make run PROJECT=name      — build and launch in ZEsarUX
#   make run-cspect PROJECT=name — build and launch in CSpect
#   make clean PROJECT=name    — remove build artifacts
#   make list                  — show available projects
#
# Project type is determined by the presence of main.asm or main.c
# =============================================================================

SJASMPLUS = sjasmplus
ZCC       = zcc
SDCC      = sdcc
ZESARUX   = zesarux
CSPECT    = cspect
BIN2TAP   = bin2tap

-include .env

PROJ_DIR  = $(NEXT_PROJECTS)/$(PROJECT)
ASM_SRC   = $(PROJ_DIR)/main.asm
C_SRC     = $(PROJ_DIR)/main.c
NEX       = $(PROJ_DIR)/main.nex
TAP       = $(PROJ_DIR)/main.tap
BIN       = $(PROJ_DIR)/main.bin
SYM       = $(PROJ_DIR)/main.sym

.PHONY: all run run-cspect clean list _require_project

_require_project:
	@test -n "$(PROJECT)" || (echo "ERROR: PROJECT is required. Usage: make PROJECT=name" && exit 1)

all: _require_project
	@if [ -f $(ASM_SRC) ]; then \
		$(MAKE) $(NEX); \
	elif [ -f $(C_SRC) ]; then \
		$(MAKE) $(TAP); \
	else \
		echo "ERROR: No main.asm or main.c found in $(PROJ_DIR)"; exit 1; \
	fi

# --- ASM → NEX ---
$(NEX): $(ASM_SRC)
	@test -f $(ASM_SRC) || (echo "ERROR: $(ASM_SRC) not found" && exit 1)
	$(SJASMPLUS) --zxnext --nex=$(NEX) --sym=$(SYM) $(ASM_SRC)
	@echo ">>> Built: $(NEX) ($$(wc -c < $(NEX)) bytes)"

# --- C → TAP (z88dk, Spectrum Next target) ---
$(TAP): $(C_SRC)
	@test -f $(C_SRC) || (echo "ERROR: $(C_SRC) not found" && exit 1)
	$(ZCC) +zxn -O2 -o $(BIN) $(C_SRC)
	$(BIN2TAP) $(BIN) $(TAP) 32768
	@echo ">>> Built: $(TAP)"

run: _require_project all
	$(ZESARUX) --machine tbblue --noconfigfile \
		--enable-dot-commands --enable-esxdos-handler \
		--esxdos-root-dir $(NEXT_PROJECTS)/$(PROJECT) \
		--autostart-nex $(NEX) &

run-cspect: _require_project all
	$(CSPECT) -zxnext -mmc=$(NEXT_PROJECTS)/$(PROJECT) $(NEX) &

clean: _require_project
	rm -f $(PROJ_DIR)/*.nex $(PROJ_DIR)/*.tap $(PROJ_DIR)/*.bin \
	      $(PROJ_DIR)/*.sym $(PROJ_DIR)/*.o $(PROJ_DIR)/*.map

list:
	@echo "Available projects ($(NEXT_PROJECTS)):"
	@ls -1d $(NEXT_PROJECTS)/*/ 2>/dev/null | xargs -I{} basename {} || echo "  (directory not found)"
