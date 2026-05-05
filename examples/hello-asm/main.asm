; =============================================================================
; Hello World — ZX Spectrum Next / sjasmplus
; Prints "Hello, Spectrum Next!" to screen using ROM routines
; Build: sjasmplus --zxnext --nex=main.nex main.asm
; =============================================================================

    DEVICE ZXSPECTRUMNEXT, $BFFF

    ORG $8000

start:
    ; Open screen channel (2)
    ld   a, 2
    call $1601          ; ROM: OPEN-CHANNEL

    ; Print message character by character
    ld   hl, msg
.loop:
    ld   a, (hl)
    or   a
    jr   z, .done
    rst  $10            ; ROM: PRINT-A (output char in A)
    inc  hl
    jr   .loop

.done:
    jr   .done          ; hang — program finished

; -----------------------------------------------------------------------------
msg:
    db  "Hello, Spectrum Next!", 13, 0

; -----------------------------------------------------------------------------
; Save as NEX file (entry point: start, stack: $FF00)
    SAVENEX OPEN "main.nex", start, $FF00
    SAVENEX CORE 3, 1, 5
    SAVENEX AUTO
    SAVENEX CLOSE
