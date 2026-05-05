# =============================================================================
# Makefile for specnext-dev examples
# Usage:
#   make              — build all examples
#   make hello-asm    — build assembly example
#   make hello-c      — build C example
#   make run-asm      — build and run assembly example in ZEsarUX
#   make run-c        — build and run C example in ZEsarUX
#   make clean        — remove all build artifacts
# =============================================================================

SJASMPLUS = sjasmplus
ZCC       = zcc
BIN2TAP   = bin2tap
ZESARUX   = zesarux

ASM_DIR   = hello-asm
C_DIR     = hello-c

.PHONY: all hello-asm hello-c run-asm run-c clean

all: hello-asm hello-c

hello-asm:
	@echo ">>> Building hello-asm..."
	$(SJASMPLUS) --zxnext --nex=$(ASM_DIR)/main.nex --sym=$(ASM_DIR)/main.sym $(ASM_DIR)/main.asm
	@echo ">>> Built: $(ASM_DIR)/main.nex ($$(wc -c < $(ASM_DIR)/main.nex) bytes)"

hello-c:
	@echo ">>> Building hello-c..."
	$(ZCC) +zxn -O2 -o $(C_DIR)/main.bin $(C_DIR)/main.c
	$(BIN2TAP) $(C_DIR)/main.bin $(C_DIR)/main.tap 32768
	@echo ">>> Built: $(C_DIR)/main.tap"

run-asm: hello-asm
	$(ZESARUX) --machine tbblue --noconfigfile \
		--enable-dot-commands --enable-esxdos-handler \
		--autostart-nex $(ASM_DIR)/main.nex &

run-c: hello-c
	$(ZESARUX) --machine tbblue --noconfigfile \
		--enable-dot-commands \
		--autostart-tap $(C_DIR)/main.tap &

clean:
	rm -f $(ASM_DIR)/*.nex $(ASM_DIR)/*.sym \
	      $(C_DIR)/*.bin $(C_DIR)/*.tap $(C_DIR)/*.map $(C_DIR)/*.o
