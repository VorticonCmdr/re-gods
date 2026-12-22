; =============================================================================
; asm/10_vga_hosted_logic.asm
; GODS (DOS) — 6 Pure Game-Logic Routines Hosted Inside VGA.EXE
; Zero port I/O, zero VRAM writes — shared asm logic hosted in the video overlay.
; Target: Borland TASM 2.0 (16-bit 8086 real mode, JUMPS /m)
; Source: game/VGA.EXE via analysis/disasm/vga_full.asm (offset 0 = seg offset)
; Exports: 37 (00B6), 38 (01B5), 39 (0203), 40 (022E), 36 (024C), 32 (06E6)
; =============================================================================
; RANGE: 0x00B6-0x0391
; RANGE: 0x06E6-0x0787

        .8086
        JUMPS
        INCLUDE include/constants.inc
        INCLUDE include/structs.inc

CODE    SEGMENT PUBLIC 'CODE'
        ASSUME CS:CODE


; -----------------------------------------------------------------------------
; vga_bezier_eval  (Graphics Export 37, SS:0x52E6, VGA:0x00B6-0x01B4)
; Evaluates a 2D cubic Bezier curve using BEZIER.DAT Bernstein basis tables.
;   In : DS:SI = BEZIER.DAT (4 tables x 200 u16 = 400 bytes stride 0x190)
;        DI    = curve parameter index t in [0..199]
;        DS:0x0106..0x0114 = control points (P0x,P0y, P1x,P1y, P2x,P2y, P3x,P3y)
;   Out: DS:0x0116 = B_x(t) = sum_i (q_i[t] * P_ix) >> 15  (Q1.15 fixed point)
;        DS:0x0118 = B_y(t) = sum_i (q_i[t] * P_iy) >> 15
;   Ref: docs/drivers-and-memory.md [PROVEN]
; -----------------------------------------------------------------------------
vga_bezier_eval PROC far
        mov cx, di                              ; VGA:00B6  8BCF
        shl cx, 1                               ; VGA:00B8  D1E1
        mov bp, si                              ; VGA:00BA  8BEE
        add bp, cx                              ; VGA:00BC  03E9
        mov cx, [bp+0]                          ; VGA:00BE  8B4E00
        mov ax, cx                              ; VGA:00C1  8BC1
        mov bx, [g_bezier_p0x]                  ; VGA:00C3  8B1E0601
        imul bx                                 ; VGA:00C7  F7EB
        mov bl, ah                              ; VGA:00C9  8ADC
        mov ax, dx                              ; VGA:00CB  8BC2
        shl ax, 1                               ; VGA:00CD  D1E0
        rol bl, 1                               ; VGA:00CF  D0C3
        and bl, 1                               ; VGA:00D1  80E301
        or al, bl                               ; VGA:00D4  0AC3
        mov [g_bezier_out_x], ax                ; VGA:00D6  A31601
        mov ax, cx                              ; VGA:00D9  8BC1
        mov bx, [g_bezier_p0y]                  ; VGA:00DB  8B1E0801
        imul bx                                 ; VGA:00DF  F7EB
        mov bl, ah                              ; VGA:00E1  8ADC
        mov ax, dx                              ; VGA:00E3  8BC2
        shl ax, 1                               ; VGA:00E5  D1E0
        rol bl, 1                               ; VGA:00E7  D0C3
        and bl, 1                               ; VGA:00E9  80E301
        or al, bl                               ; VGA:00EC  0AC3
        mov [g_bezier_out_y], ax                ; VGA:00EE  A31801
        mov cx, di                              ; VGA:00F1  8BCF
        shl cx, 1                               ; VGA:00F3  D1E1
        mov bp, si                              ; VGA:00F5  8BEE
        add bp, cx                              ; VGA:00F7  03E9
        add bp, 190h                            ; VGA:00F9  81C59001
        mov cx, [bp+0]                          ; VGA:00FD  8B4E00
        mov ax, cx                              ; VGA:0100  8BC1
        mov bx, [g_bezier_p1x]                  ; VGA:0102  8B1E0A01
        imul bx                                 ; VGA:0106  F7EB
        mov bl, ah                              ; VGA:0108  8ADC
        mov ax, dx                              ; VGA:010A  8BC2
        shl ax, 1                               ; VGA:010C  D1E0
        rol bl, 1                               ; VGA:010E  D0C3
        and bl, 1                               ; VGA:0110  80E301
        or al, bl                               ; VGA:0113  0AC3
        add [g_bezier_out_x], ax                ; VGA:0115  01061601
        mov ax, cx                              ; VGA:0119  8BC1
        mov bx, [g_bezier_p1y]                  ; VGA:011B  8B1E0C01
        imul bx                                 ; VGA:011F  F7EB
        mov bl, ah                              ; VGA:0121  8ADC
        mov ax, dx                              ; VGA:0123  8BC2
        shl ax, 1                               ; VGA:0125  D1E0
        rol bl, 1                               ; VGA:0127  D0C3
        and bl, 1                               ; VGA:0129  80E301
        or al, bl                               ; VGA:012C  0AC3
        add [g_bezier_out_y], ax                ; VGA:012E  01061801
        mov cx, di                              ; VGA:0132  8BCF
        shl cx, 1                               ; VGA:0134  D1E1
        mov bp, si                              ; VGA:0136  8BEE
        add bp, cx                              ; VGA:0138  03E9
        add bp, 320h                            ; VGA:013A  81C52003
        mov cx, [bp+0]                          ; VGA:013E  8B4E00
        mov ax, cx                              ; VGA:0141  8BC1
        mov bx, [g_bezier_p2x]                  ; VGA:0143  8B1E0E01
        imul bx                                 ; VGA:0147  F7EB
        mov bl, ah                              ; VGA:0149  8ADC
        mov ax, dx                              ; VGA:014B  8BC2
        shl ax, 1                               ; VGA:014D  D1E0
        rol bl, 1                               ; VGA:014F  D0C3
        and bl, 1                               ; VGA:0151  80E301
        or al, bl                               ; VGA:0154  0AC3
        add [g_bezier_out_x], ax                ; VGA:0156  01061601
        mov ax, cx                              ; VGA:015A  8BC1
        mov bx, [g_bezier_p2y]                  ; VGA:015C  8B1E1001
        imul bx                                 ; VGA:0160  F7EB
        mov bl, ah                              ; VGA:0162  8ADC
        mov ax, dx                              ; VGA:0164  8BC2
        shl ax, 1                               ; VGA:0166  D1E0
        rol bl, 1                               ; VGA:0168  D0C3
        and bl, 1                               ; VGA:016A  80E301
        or al, bl                               ; VGA:016D  0AC3
        add [g_bezier_out_y], ax                ; VGA:016F  01061801
        mov cx, di                              ; VGA:0173  8BCF
        shl cx, 1                               ; VGA:0175  D1E1
        mov bp, si                              ; VGA:0177  8BEE
        add bp, cx                              ; VGA:0179  03E9
        add bp, 4B0h                            ; VGA:017B  81C5B004
        mov cx, [bp+0]                          ; VGA:017F  8B4E00
        mov ax, cx                              ; VGA:0182  8BC1
        mov bx, [g_bezier_p3x]                  ; VGA:0184  8B1E1201
        imul bx                                 ; VGA:0188  F7EB
        mov bl, ah                              ; VGA:018A  8ADC
        mov ax, dx                              ; VGA:018C  8BC2
        shl ax, 1                               ; VGA:018E  D1E0
        rol bl, 1                               ; VGA:0190  D0C3
        and bl, 1                               ; VGA:0192  80E301
        or al, bl                               ; VGA:0195  0AC3
        add [g_bezier_out_x], ax                ; VGA:0197  01061601
        mov ax, cx                              ; VGA:019B  8BC1
        mov bx, [g_bezier_p3y]                  ; VGA:019D  8B1E1401
        imul bx                                 ; VGA:01A1  F7EB
        mov bl, ah                              ; VGA:01A3  8ADC
        mov ax, dx                              ; VGA:01A5  8BC2
        shl ax, 1                               ; VGA:01A7  D1E0
        rol bl, 1                               ; VGA:01A9  D0C3
        and bl, 1                               ; VGA:01AB  80E301
        or al, bl                               ; VGA:01AE  0AC3
        add [g_bezier_out_y], ax                ; VGA:01B0  01061801
        retf                                    ; VGA:01B4  CB

vga_bezier_eval ENDP

; -----------------------------------------------------------------------------
; vga_init_entity  (Graphics Export 38, SS:0x52EA, VGA:0x01B5-0x0202)
; Initializes a 0x28-byte (40-byte) entity/object record from a source entry.
;   In : DS:SI = source descriptor, DS:DI = target entity record, DX = accum
;   Out: DX += u8 [SI+0x14], DI += 0x28 (advanced to next record)
;   Ref: docs/drivers-and-memory.md [PROVEN]
; -----------------------------------------------------------------------------
vga_init_entity PROC far
        mov al, [si+6]                          ; VGA:01B5  8A4406
        and al, 0Fh                             ; VGA:01B8  240F
        jz loc_01C9                             ; VGA:01BA  740D
        mov bl, 10h                             ; VGA:01BC  B310
        sub bl, al                              ; VGA:01BE  2AD8
        xor bh, bh                              ; VGA:01C0  32FF
        shl bx, 1                               ; VGA:01C2  D1E3
        shl bx, 1                               ; VGA:01C4  D1E3
        mov [di+0Eh], bx                        ; VGA:01C6  895D0E
loc_01C9:
        mov word ptr [di+0Ah], 0                ; VGA:01C9  C7450A0000
        mov byte ptr [di+24h], 0FFh             ; VGA:01CE  C64524FF
        mov word ptr [di+12h], 0                ; VGA:01D2  C745120000
        mov word ptr [di+14h], 0                ; VGA:01D7  C745140000
        mov byte ptr [di+1Bh], 1                ; VGA:01DC  C6451B01
        mov word ptr [di+18h], 0                ; VGA:01E0  C745180000
        mov byte ptr [di+25h], 0                ; VGA:01E5  C6452500
        mov word ptr [di+16h], 2                ; VGA:01E9  C745160200
        mov word ptr [di+0Ch], 0FFFFh           ; VGA:01EE  C7450CFFFF
        mov word ptr [di+10h], 0FFFFh           ; VGA:01F3  C74510FFFF
        mov al, [si+14h]                        ; VGA:01F8  8A4414
        sub ah, ah                              ; VGA:01FB  2AE4
        add dx, ax                              ; VGA:01FD  03D0
        add di, 28h                             ; VGA:01FF  83C728
        retf                                    ; VGA:0202  CB

vga_init_entity ENDP

; -----------------------------------------------------------------------------
; vga_path_grid_idx  (Graphics Export 39, SS:0x52EE, VGA:0x0203-0x022D)
; Converts world pixel coordinates (CX, DX) to pathfinder visited-grid index:
;   idx = ((x - 8) >> 5) + 5 + 20 * ((y - 8) >> 4) + 0x50
;       = ((x - 8) >> 5) + 20 * ((y - 8) >> 4) + 0x55
;   Indexes SS:0x1C70 (20-column visited grid).
;   Ref: docs/drivers-and-memory.md [PROVEN]
; -----------------------------------------------------------------------------
vga_path_grid_idx PROC far
        sub cx, 8                               ; VGA:0203  83E908
        sub dx, 8                               ; VGA:0206  83EA08
        sar cx, 1                               ; VGA:0209  D1F9
        sar cx, 1                               ; VGA:020B  D1F9
        sar cx, 1                               ; VGA:020D  D1F9
        sar cx, 1                               ; VGA:020F  D1F9
        sar cx, 1                               ; VGA:0211  D1F9
        sar dx, 1                               ; VGA:0213  D1FA
        sar dx, 1                               ; VGA:0215  D1FA
        sar dx, 1                               ; VGA:0217  D1FA
        sar dx, 1                               ; VGA:0219  D1FA
        add cx, 5                               ; VGA:021B  83C105
        shl dx, 1                               ; VGA:021E  D1E2
        shl dx, 1                               ; VGA:0220  D1E2
        add cx, dx                              ; VGA:0222  03CA
        shl dx, 1                               ; VGA:0224  D1E2
        shl dx, 1                               ; VGA:0226  D1E2
        add cx, dx                              ; VGA:0228  03CA
        add cx, 50h                             ; VGA:022A  83C150
        retf                                    ; VGA:022D  CB

vga_path_grid_idx ENDP

; -----------------------------------------------------------------------------
; vga_planeb_ptr  (Graphics Export 40, SS:0x52F2, VGA:0x022E-0x024B)
; Advances plane-B map pointer BP by rounded cell offset:
;   bp += ((ax + 16) >> 5) + 128 * (bx >> 4)
;   (x rounded to nearest 32px column, y floored to 16px row, stride 128 B/row)
;   Ref: docs/drivers-and-memory.md [PROVEN]
; -----------------------------------------------------------------------------
vga_planeb_ptr PROC far
        add ax, 10h                             ; VGA:022E  051000
        and ax, 0FFE0h                          ; VGA:0231  25E0FF
        and bx, 0FFF0h                          ; VGA:0234  83E3F0
        sar ax, 1                               ; VGA:0237  D1F8
        sar ax, 1                               ; VGA:0239  D1F8
        sar ax, 1                               ; VGA:023B  D1F8
        sar ax, 1                               ; VGA:023D  D1F8
        sar ax, 1                               ; VGA:023F  D1F8
        shl bx, 1                               ; VGA:0241  D1E3
        shl bx, 1                               ; VGA:0243  D1E3
        shl bx, 1                               ; VGA:0245  D1E3
        add bp, ax                              ; VGA:0247  03E8
        add bp, bx                              ; VGA:0249  03EB
        retf                                    ; VGA:024B  CB

vga_planeb_ptr ENDP

; -----------------------------------------------------------------------------
; vga_spawn_particles  (Graphics Export 36, SS:0x52E2, VGA:0x024C-0x0391)
; Emits up to CX symmetric left/right debris particle pairs (5 x 2 max) at
; origin (AX, BX) into DS:SI. Each 10-byte record: { x, y, vx=+/-5, vy, 0 }.
; Pairs use vy = -8, -6, -4, -2, -10.
;   Ref: docs/drivers-and-memory.md [PROVEN]
; -----------------------------------------------------------------------------
vga_spawn_particles PROC far
        mov [si], ax                            ; VGA:024C  8904
        add si, 2                               ; VGA:024E  83C602
        mov [si], bx                            ; VGA:0251  891C
        add si, 2                               ; VGA:0253  83C602
        mov word ptr [si], 5                    ; VGA:0256  C7040500
        add si, 2                               ; VGA:025A  83C602
        mov word ptr [si], 0FFF8h               ; VGA:025D  C704F8FF
        add si, 2                               ; VGA:0261  83C602
        mov word ptr [si], 0                    ; VGA:0264  C7040000
        add si, 2                               ; VGA:0268  83C602
        mov [si], ax                            ; VGA:026B  8904
        add si, 2                               ; VGA:026D  83C602
        mov [si], bx                            ; VGA:0270  891C
        add si, 2                               ; VGA:0272  83C602
        mov word ptr [si], 0FFFBh               ; VGA:0275  C704FBFF
        add si, 2                               ; VGA:0279  83C602
        mov word ptr [si], 0FFF8h               ; VGA:027C  C704F8FF
        add si, 2                               ; VGA:0280  83C602
        mov word ptr [si], 0                    ; VGA:0283  C7040000
        add si, 2                               ; VGA:0287  83C602
        dec cx                                  ; VGA:028A  49
        jnz loc_0290                            ; VGA:028B  7503
        jmp loc_0391                            ; VGA:028D  E90101
loc_0290:
        mov [si], ax                            ; VGA:0290  8904
        add si, 2                               ; VGA:0292  83C602
        mov [si], bx                            ; VGA:0295  891C
        add si, 2                               ; VGA:0297  83C602
        mov word ptr [si], 5                    ; VGA:029A  C7040500
        add si, 2                               ; VGA:029E  83C602
        mov word ptr [si], 0FFFAh               ; VGA:02A1  C704FAFF
        add si, 2                               ; VGA:02A5  83C602
        mov word ptr [si], 0                    ; VGA:02A8  C7040000
        add si, 2                               ; VGA:02AC  83C602
        mov [si], ax                            ; VGA:02AF  8904
        add si, 2                               ; VGA:02B1  83C602
        mov [si], bx                            ; VGA:02B4  891C
        add si, 2                               ; VGA:02B6  83C602
        mov word ptr [si], 0FFFBh               ; VGA:02B9  C704FBFF
        add si, 2                               ; VGA:02BD  83C602
        mov word ptr [si], 0FFFAh               ; VGA:02C0  C704FAFF
        add si, 2                               ; VGA:02C4  83C602
        mov word ptr [si], 0                    ; VGA:02C7  C7040000
        add si, 2                               ; VGA:02CB  83C602
        dec cx                                  ; VGA:02CE  49
        jnz loc_02D4                            ; VGA:02CF  7503
        jmp loc_0391                            ; VGA:02D1  E9BD00
loc_02D4:
        mov [si], ax                            ; VGA:02D4  8904
        add si, 2                               ; VGA:02D6  83C602
        mov [si], bx                            ; VGA:02D9  891C
        add si, 2                               ; VGA:02DB  83C602
        mov word ptr [si], 5                    ; VGA:02DE  C7040500
        add si, 2                               ; VGA:02E2  83C602
        mov word ptr [si], 0FFFCh               ; VGA:02E5  C704FCFF
        add si, 2                               ; VGA:02E9  83C602
        mov word ptr [si], 0                    ; VGA:02EC  C7040000
        add si, 2                               ; VGA:02F0  83C602
        mov [si], ax                            ; VGA:02F3  8904
        add si, 2                               ; VGA:02F5  83C602
        mov [si], bx                            ; VGA:02F8  891C
        add si, 2                               ; VGA:02FA  83C602
        mov word ptr [si], 0FFFBh               ; VGA:02FD  C704FBFF
        add si, 2                               ; VGA:0301  83C602
        mov word ptr [si], 0FFFCh               ; VGA:0304  C704FCFF
        add si, 2                               ; VGA:0308  83C602
        mov word ptr [si], 0                    ; VGA:030B  C7040000
        add si, 2                               ; VGA:030F  83C602
        dec cx                                  ; VGA:0312  49
        jz loc_0391                             ; VGA:0313  747C
        mov [si], ax                            ; VGA:0315  8904
        add si, 2                               ; VGA:0317  83C602
        mov [si], bx                            ; VGA:031A  891C
        add si, 2                               ; VGA:031C  83C602
        mov word ptr [si], 5                    ; VGA:031F  C7040500
        add si, 2                               ; VGA:0323  83C602
        mov word ptr [si], 0FFFEh               ; VGA:0326  C704FEFF
        add si, 2                               ; VGA:032A  83C602
        mov word ptr [si], 0                    ; VGA:032D  C7040000
        add si, 2                               ; VGA:0331  83C602
        mov [si], ax                            ; VGA:0334  8904
        add si, 2                               ; VGA:0336  83C602
        mov [si], bx                            ; VGA:0339  891C
        add si, 2                               ; VGA:033B  83C602
        mov word ptr [si], 0FFFBh               ; VGA:033E  C704FBFF
        add si, 2                               ; VGA:0342  83C602
        mov word ptr [si], 0FFFEh               ; VGA:0345  C704FEFF
        add si, 2                               ; VGA:0349  83C602
        mov word ptr [si], 0                    ; VGA:034C  C7040000
        add si, 2                               ; VGA:0350  83C602
        dec cx                                  ; VGA:0353  49
        jz loc_0391                             ; VGA:0354  743B
        mov [si], ax                            ; VGA:0356  8904
        add si, 2                               ; VGA:0358  83C602
        mov [si], bx                            ; VGA:035B  891C
        add si, 2                               ; VGA:035D  83C602
        mov word ptr [si], 5                    ; VGA:0360  C7040500
        add si, 2                               ; VGA:0364  83C602
        mov word ptr [si], 0FFF6h               ; VGA:0367  C704F6FF
        add si, 2                               ; VGA:036B  83C602
        mov word ptr [si], 0                    ; VGA:036E  C7040000
        add si, 2                               ; VGA:0372  83C602
        mov [si], ax                            ; VGA:0375  8904
        add si, 2                               ; VGA:0377  83C602
        mov [si], bx                            ; VGA:037A  891C
        add si, 2                               ; VGA:037C  83C602
        mov word ptr [si], 0FFFBh               ; VGA:037F  C704FBFF
        add si, 2                               ; VGA:0383  83C602
        mov word ptr [si], 0FFF6h               ; VGA:0386  C704F6FF
        add si, 2                               ; VGA:038A  83C602
        mov word ptr [si], 0                    ; VGA:038D  C7040000
loc_0391:
        retf                                    ; VGA:0391  CB


vga_spawn_particles ENDP

; -----------------------------------------------------------------------------
; vga_partition_draw_order  (Graphics Export 32, SS:0x52D2, VGA:0x06E6-0x0787)
; Bubble-partitions 200 (0xC8) 8-byte draw records at [DS:0x7C] by priority
; using lookup table [DS:0x7E] (10-byte entries; priority key at +4).
; Records with key < 0 or >= 0xC0 sink right; types 3 and 5 sort ahead.
;   Ref: docs/drivers-and-memory.md [PROVEN]
; -----------------------------------------------------------------------------
vga_partition_draw_order PROC far
        mov si, [7Ch]                           ; VGA:06E6  8B367C00
        mov di, [7Eh]                           ; VGA:06EA  8B3E7E00
        push ds                                 ; VGA:06EE  1E
        pop es                                  ; VGA:06EF  07
        mov bp, 0C7h                            ; VGA:06F0  BDC700
loc_06F3:
        xor bx, bx                              ; VGA:06F3  33DB
        mov cx, 0C7h                            ; VGA:06F5  B9C700
loc_06F8:
        push si                                 ; VGA:06F8  56
        push di                                 ; VGA:06F9  57
        mov ax, [bx+si+4]                       ; VGA:06FA  8B4004
        cmp ax, 0                               ; VGA:06FD  3D0000
        js loc_0743                             ; VGA:0700  7841
        cmp ax, 0C0h                            ; VGA:0702  3DC000
        jnl loc_0743                            ; VGA:0705  7D3C
        mov dx, [bx+si+0Ch]                     ; VGA:0707  8B500C
        cmp dx, 0                               ; VGA:070A  83FA00
        js loc_0775                             ; VGA:070D  7866
        cmp dx, 0C0h                            ; VGA:070F  81FAC000
        jnl loc_0775                            ; VGA:0713  7D60
        mov si, di                              ; VGA:0715  8BF7
        shl ax, 1                               ; VGA:0717  D1E0
        shl dx, 1                               ; VGA:0719  D1E2
        add si, ax                              ; VGA:071B  03F0
        add di, dx                              ; VGA:071D  03FA
        shl ax, 1                               ; VGA:071F  D1E0
        shl dx, 1                               ; VGA:0721  D1E2
        shl ax, 1                               ; VGA:0723  D1E0
        shl dx, 1                               ; VGA:0725  D1E2
        add si, ax                              ; VGA:0727  03F0
        add di, dx                              ; VGA:0729  03FA
        cmp word ptr [si+4], 3                  ; VGA:072B  837C0403
        jz loc_0775                             ; VGA:072F  7444
        cmp word ptr [si+4], 5                  ; VGA:0731  837C0405
        jz loc_0775                             ; VGA:0735  743E
        cmp word ptr [di+4], 3                  ; VGA:0737  837D0403
        jz loc_0743                             ; VGA:073B  7406
        cmp word ptr [di+4], 5                  ; VGA:073D  837D0405
        jnz loc_0775                            ; VGA:0741  7532
loc_0743:
        pop di                                  ; VGA:0743  5F
        pop si                                  ; VGA:0744  5E
        mov ax, [bx+si]                         ; VGA:0745  8B00
        mov dx, [bx+si+8]                       ; VGA:0747  8B5008
        mov [bx+si], dx                         ; VGA:074A  8910
        mov [bx+si+8], ax                       ; VGA:074C  894008
        mov ax, [bx+si+2]                       ; VGA:074F  8B4002
        mov dx, [bx+si+0Ah]                     ; VGA:0752  8B500A
        mov [bx+si+2], dx                       ; VGA:0755  895002
        mov [bx+si+0Ah], ax                     ; VGA:0758  89400A
        mov ax, [bx+si+4]                       ; VGA:075B  8B4004
        mov dx, [bx+si+0Ch]                     ; VGA:075E  8B500C
        mov [bx+si+4], dx                       ; VGA:0761  895004
        mov [bx+si+0Ch], ax                     ; VGA:0764  89400C
        mov ax, [bx+si+6]                       ; VGA:0767  8B4006
        mov dx, [bx+si+0Eh]                     ; VGA:076A  8B500E
        mov [bx+si+6], dx                       ; VGA:076D  895006
        mov [bx+si+0Eh], ax                     ; VGA:0770  89400E
        jmp short loc_0777                      ; VGA:0773  EB02
loc_0775:
        pop di                                  ; VGA:0775  5F
        pop si                                  ; VGA:0776  5E
loc_0777:
        add bx, 8                               ; VGA:0777  83C308
        loop loc_077E                           ; VGA:077A  E202
        jmp short loc_0781                      ; VGA:077C  EB03
loc_077E:
        jmp loc_06F8                            ; VGA:077E  E977FF
loc_0781:
        dec bp                                  ; VGA:0781  4D
        jz loc_0787                             ; VGA:0782  7403
        jmp loc_06F3                            ; VGA:0784  E96CFF
loc_0787:
        retf                                    ; VGA:0787  CB
vga_partition_draw_order ENDP

CODE    ENDS
        END
