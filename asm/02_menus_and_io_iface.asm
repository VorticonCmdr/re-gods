; =============================================================================
; asm/02_menus_and_io_iface.asm
; GODS (DOS) — Font/Panel Helpers, Hardware/OS/Overlay I/O Boundary
;              (CS:0x229A-0x2C81; pure-logic rng_mix16 at CS:0x2375),
;              Title Menu, Attract Sublevel-B Load, Password & Letter-Grid UI
; Target: Borland TASM 2.0 (16-bit 8086 real mode, JUMPS /m)
; Source: game/GAME.EXE via analysis/disasm/cs_full.asm (linear = CS + 0x10000)
; Note:   CS:0x2299 is a 0x00 pad byte; CS:0x28F1-0x28F5 are 3 inline save words
; =============================================================================
; RANGE: 0x224E-0x30D3

        .8086
        JUMPS
        INCLUDE include/driver_api.inc
        INCLUDE include/constants.inc
        INCLUDE include/structs.inc

CODE    SEGMENT PUBLIC 'CODE'
        ASSUME CS:CODE


; -----------------------------------------------------------------------------
; font_draw_godfont / inv_panel_mark_dirty  (CS:0x224E-0x2298)
; Renders PGODFONT string (`byte + 0x3F` glyph index); marks inventory panel
; dirty flags (DS:0x03BB/0x03BC = 0xFF).
; Ref: CLAUDE.md, docs/camera-and-world-nav.md [PROVEN]
; -----------------------------------------------------------------------------
font_draw_godfont:
        mov [g_blit_x], ax                      ; CS:224E  A30400
        mov [g_blit_y], bx                      ; CS:2251  891E0600
loc_2255:
        lodsb                                   ; CS:2255  AC
        cbw                                     ; CS:2256  98
        cmp ax, 0                               ; CS:2257  3D0000
        jz loc_2273                             ; CS:225A  7417
        cmp ax, 20h                             ; CS:225C  3D2000
        jz loc_226C                             ; CS:225F  740B
        add ax, 3Fh                             ; CS:2261  053F00
        mov [g_blit_sprite_id], ax              ; CS:2264  A30800
        push si                                 ; CS:2267  56
        call gfx_thunk_blit_spr2                ; CS:2268  E80313
        pop si                                  ; CS:226B  5E
loc_226C:
        add word ptr [g_blit_x], 10h            ; CS:226C  8306040010
        jmp short loc_2255                      ; CS:2271  EBE2
loc_2273:
        ret                                     ; CS:2273  C3
        push ds                                 ; CS:2274  1E
        call loc_2287                           ; CS:2275  E80F00
        add di, 1B80h                           ; CS:2278  81C7801B
        sub si, si                              ; CS:227C  2BF6
        mov ds, ax                              ; CS:227E  8ED8
        mov cx, 6DDh                            ; CS:2280  B9DD06
        rep movsb                               ; CS:2283  F3A4
        pop ds                                  ; CS:2285  1F
        ret                                     ; CS:2286  C3
loc_2287:
        mov bp, 52BEh                           ; CS:2287  BDBE52  | slot GFX_SELECT_SCROLL_PHASE
        call dword ptr [bp+0]                   ; CS:228A  FF5E00
        ret                                     ; CS:228D  C3

inv_panel_mark_dirty:
        mov byte ptr [3BCh], 0FFh               ; CS:228E  C606BC03FF
        mov byte ptr [3BBh], 0FFh               ; CS:2293  C606BB03FF
        ret                                     ; CS:2298  C3
        db 0                                    ; CS:2299  00  | data/alignment

; =============================================================================
; HARDWARE / OS / OVERLAY I/O BOUNDARY  (CS:0x229A-0x2C81)
; Contains 24/25 INT calls and 11/11 IN/OUT instructions in GAME.EXE:
;   DOS file/overlay loads, BIOS tick/keyboard, joystick port polling,
;   driver thunk wrappers, and asset-load callback trampoline (0x27FB).
;   Pure game-logic exception inside this block: rng_mix16 (CS:0x2375).
; =============================================================================
; -----------------------------------------------------------------------------
; io_init_callbacks  (CS:0x229A-0x22C9)  [pad byte 0x00 at CS:0x2299]
; Queries current drive (g_install_drive, DS:0x0384), hooks driver callbacks.
; -----------------------------------------------------------------------------
io_init_callbacks:
        mov ax, 0FFDh                           ; CS:229A  B8FD0F
        mov ds, ax                              ; CS:229D  8ED8
        mov ah, 19h                             ; CS:229F  B419
        int 21h                                 ; CS:22A1  CD21
        mov [g_install_drive], al               ; CS:22A3  A28403
        call loc_22E1                           ; CS:22A6  E83800
        call loc_22E6                           ; CS:22A9  E83A00
        call loc_236C                           ; CS:22AC  E8BD00
        CALL_SND SND_TIMER_1                    ; CS:22AF  36FF1EFA52  | SS:52FAh
        call loc_2304                           ; CS:22B4  E84D00
        call loc_22BE                           ; CS:22B7  E80400
        call loc_23A6                           ; CS:22BA  E8E900
        ret                                     ; CS:22BD  C3
loc_22BE:
        CALL_GFX GFX_INSTALL_INT9_KBD           ; CS:22BE  36FF1ED652  | SS:52D6h
        ret                                     ; CS:22C3  C3
loc_22C4:
        CALL_GFX GFX_REMOVE_INT9_KBD            ; CS:22C4  36FF1EDA52  | SS:52DAh
        ret                                     ; CS:22C9  C3

snd_play_sfx_thunk:
        CALL_SND SND_PLAY_SFX                   ; CS:22CA  36FF1E0253  | SS:5302h
        ret                                     ; CS:22CF  C3

snd_stop_loops_thunk:
        CALL_SND SND_STOP_LOOPS                 ; CS:22D0  36FF1E0653  | SS:5306h
        ret                                     ; CS:22D5  C3

snd_stop_sfx_thunk:
        CALL_SND SND_STOP_SFX                   ; CS:22D6  36FF1E0A53  | SS:530Ah
        ret                                     ; CS:22DB  C3
loc_22DC:
        mov bp, 5292h                           ; CS:22DC  BD9252  | slot GFX_RESTORE_VIDEO_MODE
        jmp short loc_22E9                      ; CS:22DF  EB08
loc_22E1:
        mov bp, 5282h                           ; CS:22E1  BD8252  | slot GFX_INIT_MODE
        jmp short loc_22E9                      ; CS:22E4  EB03
loc_22E6:
        mov bp, 527Ah                           ; CS:22E6  BD7A52  | slot GFX_CALIBRATE_RETRACE
loc_22E9:
        call dword ptr [bp+0]                   ; CS:22E9  FF5E00
        ret                                     ; CS:22EC  C3
loc_22ED:
        push cx                                 ; CS:22ED  51
        call loc_22C4                           ; CS:22EE  E8D3FF
        call loc_2320                           ; CS:22F1  E82C00
        CALL_SND SND_TIMER_2                    ; CS:22F4  36FF1EFE52  | SS:52FEh
        call loc_22DC                           ; CS:22F9  E8E0FF
        pop cx                                  ; CS:22FC  59
        mov ah, 4Ch                             ; CS:22FD  B44C
        mov al, [11Ah]                          ; CS:22FF  A01A01
        int 21h                                 ; CS:2302  CD21
loc_2304:
        mov al, 24h                             ; CS:2304  B024
        mov ah, 35h                             ; CS:2306  B435
        int 21h                                 ; CS:2308  CD21
        mov [314h], bx                          ; CS:230A  891E1403
        mov word ptr [316h], es                 ; CS:230E  8C061603
        push ds                                 ; CS:2312  1E
        push cs                                 ; CS:2313  0E
        pop ds                                  ; CS:2314  1F
        mov dx, 2333h                           ; CS:2315  BA3323
        mov al, 24h                             ; CS:2318  B024
        mov ah, 25h                             ; CS:231A  B425
        int 21h                                 ; CS:231C  CD21
        pop ds                                  ; CS:231E  1F
        ret                                     ; CS:231F  C3
loc_2320:
        push ds                                 ; CS:2320  1E
        lds dx, word ptr [314h]                 ; CS:2321  C5161403
        mov ax, ds                              ; CS:2325  8CD8
        or ax, dx                               ; CS:2327  0BC2
        jz loc_2331                             ; CS:2329  7406
        mov ah, 25h                             ; CS:232B  B425
        mov al, 24h                             ; CS:232D  B024
        int 21h                                 ; CS:232F  CD21
loc_2331:
        pop ds                                  ; CS:2331  1F
        ret                                     ; CS:2332  C3
        push ds                                 ; CS:2333  1E
        mov ax, 0FFDh                           ; CS:2334  B8FD0F
        mov ds, ax                              ; CS:2337  8ED8
        mov byte ptr [3E1h], 1                  ; CS:2339  C606E10301
        sub al, al                              ; CS:233E  2AC0
        pop ds                                  ; CS:2340  1F
        iret                                    ; CS:2341  CF

gfx_load_atlas_thunk:
        CALL_GFX GFX_LOAD_ATLAS_GROUP           ; CS:2342  36FF1EAA52  | SS:52AAh
        call 0DE34h                             ; CS:2347  E8EABA
        ret                                     ; CS:234A  C3
        mov ah, 0Eh                             ; CS:234B  B40E
        mov dl, [g_install_drive]               ; CS:234D  8A168403
        int 21h                                 ; CS:2351  CD21
        mov dx, 3EAh                            ; CS:2353  BAEA03
        mov ah, 3Bh                             ; CS:2356  B43B
        int 21h                                 ; CS:2358  CD21
        ret                                     ; CS:235A  C3

io_wait_tick_235B:
        push ax                                 ; CS:235B  50
        push dx                                 ; CS:235C  52
        call gfx_thunk_clear_page               ; CS:235D  E85212
        call gfx_thunk_frame_sync               ; CS:2360  E84512
        call gfx_thunk_clear_page               ; CS:2363  E84C12
        call gfx_thunk_frame_sync               ; CS:2366  E83F12
        pop dx                                  ; CS:2369  5A
        pop ax                                  ; CS:236A  58
        ret                                     ; CS:236B  C3
loc_236C:
        sub ah, ah                              ; CS:236C  2AE4
        int 1Ah                                 ; CS:236E  CD1A
        mov [g_rng_seed], dx                    ; CS:2370  89162201
        ret                                     ; CS:2374  C3

; -----------------------------------------------------------------------------
; rng_mix16  (CS:0x2375-0x239F)  [PURE LOGIC inside I/O region]
; 16-bit seed mixer called 258 times by rng_init_table (CS:0x37F6) with CF=0.
; Only seed 0 maps to 0.
; Ref: docs/camera-and-world-nav.md [PROVEN]
; -----------------------------------------------------------------------------
rng_mix16:
        push cx                                 ; CS:2375  51
        push dx                                 ; CS:2376  52
        mov ax, [g_rng_seed]                    ; CS:2377  A12201
        mov dl, al                              ; CS:237A  8AD0
        mov cl, ah                              ; CS:237C  8ACC
        mov al, cl                              ; CS:237E  8AC1
        rcr al, 1                               ; CS:2380  D0D8
        xor cl, al                              ; CS:2382  32C8
        rcr al, 1                               ; CS:2384  D0D8
        rcr al, 1                               ; CS:2386  D0D8
        xor cl, al                              ; CS:2388  32C8
        rcr al, 1                               ; CS:238A  D0D8
        xor dl, al                              ; CS:238C  32D0
        rcr al, 1                               ; CS:238E  D0D8
        rcr al, 1                               ; CS:2390  D0D8
        and al, 1                               ; CS:2392  2401
        shl dl, 1                               ; CS:2394  D0E2
        rcl cl, 1                               ; CS:2396  D0D1
        add al, dl                              ; CS:2398  02C2
        mov dl, al                              ; CS:239A  8AD0
        mov ah, cl                              ; CS:239C  8AE1
        mov al, dl                              ; CS:239E  8AC2
        mov [g_rng_seed], ax                    ; CS:23A0  A32201
        pop dx                                  ; CS:23A3  5A
        pop cx                                  ; CS:23A4  59
        ret                                     ; CS:23A5  C3
loc_23A6:
        cli                                     ; CS:23A6  FA
        mov dx, 201h                            ; CS:23A7  BA0102
        xor bx, bx                              ; CS:23AA  33DB
        in al, dx                               ; CS:23AC  EC
        test al, 0Fh                            ; CS:23AD  A80F
        jnz loc_23B4                            ; CS:23AF  7503
        mov bx, 1                               ; CS:23B1  BB0100
loc_23B4:
        mov bp, 100h                            ; CS:23B4  BD0001
        out dx, al                              ; CS:23B7  EE
        xor bx, bx                              ; CS:23B8  33DB
        mov cx, bx                              ; CS:23BA  8BCB
loc_23BC:
        in al, dx                               ; CS:23BC  EC
        test al, 1                              ; CS:23BD  A801
        jz loc_23C3                             ; CS:23BF  7402
        inc bh                                  ; CS:23C1  FEC7
loc_23C3:
        in al, dx                               ; CS:23C3  EC
        test al, 2                              ; CS:23C4  A802
        jz loc_23CA                             ; CS:23C6  7402
        inc bl                                  ; CS:23C8  FEC3
loc_23CA:
        in al, dx                               ; CS:23CA  EC
        test al, 4                              ; CS:23CB  A804
        jz loc_23D1                             ; CS:23CD  7402
        inc ch                                  ; CS:23CF  FEC5
loc_23D1:
        in al, dx                               ; CS:23D1  EC
        test al, 8                              ; CS:23D2  A808
        jz loc_23D8                             ; CS:23D4  7402
        inc cl                                  ; CS:23D6  FEC1
loc_23D8:
        dec bp                                  ; CS:23D8  4D
        jnz loc_23BC                            ; CS:23D9  75E1
        sti                                     ; CS:23DB  FB
        shr bh, 1                               ; CS:23DC  D0EF
        shr bl, 1                               ; CS:23DE  D0EB
        shr ch, 1                               ; CS:23E0  D0ED
        shr cl, 1                               ; CS:23E2  D0E9
        mov [140h], bx                          ; CS:23E4  891E4001
        mov [144h], cx                          ; CS:23E8  890E4401
        mov al, bh                              ; CS:23EC  8AC7
        shl bh, 1                               ; CS:23EE  D0E7
        add bh, al                              ; CS:23F0  02F8
        mov al, bl                              ; CS:23F2  8AC3
        shl bl, 1                               ; CS:23F4  D0E3
        add bl, al                              ; CS:23F6  02D8
        mov al, cl                              ; CS:23F8  8AC1
        shl cl, 1                               ; CS:23FA  D0E1
        add cl, al                              ; CS:23FC  02C8
        mov al, ch                              ; CS:23FE  8AC5
        shl ch, 1                               ; CS:2400  D0E5
        add ch, al                              ; CS:2402  02E8
        mov [13Eh], bx                          ; CS:2404  891E3E01
        mov [142h], cx                          ; CS:2408  890E4201
        mov ax, [13Fh]                          ; CS:240C  A13F01
        xchg ah, al                             ; CS:240F  86E0
        mov [13Fh], ax                          ; CS:2411  A33F01
        mov ax, [143h]                          ; CS:2414  A14301
        xchg ah, al                             ; CS:2417  86E0
        mov [143h], ax                          ; CS:2419  A34301
        ret                                     ; CS:241C  C3

io_poll_input:
        push bx                                 ; CS:241D  53
        push ax                                 ; CS:241E  50
        push dx                                 ; CS:241F  52
        push cx                                 ; CS:2420  51
        push si                                 ; CS:2421  56
        push di                                 ; CS:2422  57
        push bp                                 ; CS:2423  55
        cli                                     ; CS:2424  FA
        mov dx, 201h                            ; CS:2425  BA0102
        mov bp, 100h                            ; CS:2428  BD0001
        out dx, al                              ; CS:242B  EE
        xor bx, bx                              ; CS:242C  33DB
        mov cx, bx                              ; CS:242E  8BCB
loc_2430:
        in al, dx                               ; CS:2430  EC
        test al, 1                              ; CS:2431  A801
        jz loc_2437                             ; CS:2433  7402
        inc bh                                  ; CS:2435  FEC7
loc_2437:
        in al, dx                               ; CS:2437  EC
        test al, 2                              ; CS:2438  A802
        jz loc_243E                             ; CS:243A  7402
        inc bl                                  ; CS:243C  FEC3
loc_243E:
        in al, dx                               ; CS:243E  EC
        test al, 4                              ; CS:243F  A804
        jz loc_2445                             ; CS:2441  7402
        inc ch                                  ; CS:2443  FEC5
loc_2445:
        in al, dx                               ; CS:2445  EC
        test al, 8                              ; CS:2446  A808
        jz loc_244C                             ; CS:2448  7402
        inc cl                                  ; CS:244A  FEC1
loc_244C:
        dec bp                                  ; CS:244C  4D
        jnz loc_2430                            ; CS:244D  75E1
        sti                                     ; CS:244F  FB
        xor dx, dx                              ; CS:2450  33D2
        test al, 10h                            ; CS:2452  A810
        jnz loc_2458                            ; CS:2454  7502
        mov dl, 8                               ; CS:2456  B208
loc_2458:
        test al, 40h                            ; CS:2458  A840
        jnz loc_245E                            ; CS:245A  7502
        mov dh, 8                               ; CS:245C  B608
loc_245E:
        test al, 20h                            ; CS:245E  A820
        jnz loc_2465                            ; CS:2460  7503
        mov dh, 8                               ; CS:2462  B608
        nop                                     ; CS:2464  90
loc_2465:
        mov ax, [13Eh]                          ; CS:2465  A13E01
        cmp al, bh                              ; CS:2468  3AC7
        rcl dl, 1                               ; CS:246A  D0D2
        cmp bh, ah                              ; CS:246C  3AFC
        rcl dl, 1                               ; CS:246E  D0D2
        mov ax, [140h]                          ; CS:2470  A14001
        cmp al, bl                              ; CS:2473  3AC3
        rcl dl, 1                               ; CS:2475  D0D2
        cmp bl, ah                              ; CS:2477  3ADC
        rcl dl, 1                               ; CS:2479  D0D2
        xchg dl, dh                             ; CS:247B  86D6
        mov ax, [142h]                          ; CS:247D  A14201
        cmp al, ch                              ; CS:2480  3AC5
        rcl dl, 1                               ; CS:2482  D0D2
        cmp ch, ah                              ; CS:2484  3AEC
        rcl dl, 1                               ; CS:2486  D0D2
        mov ax, [144h]                          ; CS:2488  A14401
        cmp al, cl                              ; CS:248B  3AC1
        rcl dl, 1                               ; CS:248D  D0D2
        cmp cl, ah                              ; CS:248F  3ACC
        rcl dl, 1                               ; CS:2491  D0D2
        mov al, dh                              ; CS:2493  8AC6
        test byte ptr [84h], 1                  ; CS:2495  F606840001
        jnz loc_24A4                            ; CS:249A  7508
        CALL_GFX GFX_POLL_INT9_KBD              ; CS:249C  36FF1EDE52  | SS:52DEh
        mov al, [81h]                           ; CS:24A1  A08100
loc_24A4:
        mov [381h], al                          ; CS:24A4  A28103
        mov al, dl                              ; CS:24A7  8AC2
        test byte ptr [84h], 2                  ; CS:24A9  F606840002
        jnz loc_24B3                            ; CS:24AE  7503
        mov al, [383h]                          ; CS:24B0  A08303
loc_24B3:
        or al, [381h]                           ; CS:24B3  0A068103
        mov [g_input_bits], al                  ; CS:24B7  A28203
        cmp byte ptr [g_pause_or_quit_req], 0   ; CS:24BA  803EBD0300
        jz loc_24E8                             ; CS:24BF  7427
        mov bx, 2CF8h                           ; CS:24C1  BBF82C
        mov es, bx                              ; CS:24C4  8EC3
        mov si, [282h]                          ; CS:24C6  8B368202
        js loc_24E1                             ; CS:24CA  7815
        mov bl, al                              ; CS:24CC  8AD8
        mov al, [es:si]                         ; CS:24CE  268A04
        test bl, 80h                            ; CS:24D1  F6C380
        jz loc_24D8                             ; CS:24D4  7402
        mov al, 0FFh                            ; CS:24D6  B0FF
loc_24D8:
        mov [g_input_bits], al                  ; CS:24D8  A28203
        inc word ptr [282h]                     ; CS:24DB  FF068202
        jmp short loc_24E8                      ; CS:24DF  EB07
loc_24E1:
        mov [es:si], al                         ; CS:24E1  268804
        inc word ptr [282h]                     ; CS:24E4  FF068202
loc_24E8:
        pop bp                                  ; CS:24E8  5D
        pop di                                  ; CS:24E9  5F
        pop si                                  ; CS:24EA  5E
        pop cx                                  ; CS:24EB  59
        pop dx                                  ; CS:24EC  5A
        pop ax                                  ; CS:24ED  58
        pop bx                                  ; CS:24EE  5B
        ret                                     ; CS:24EF  C3
loc_24F0:
        push bx                                 ; CS:24F0  53
        push cx                                 ; CS:24F1  51
        push dx                                 ; CS:24F2  52
loc_24F3:
        mov ah, 1                               ; CS:24F3  B401
        int 16h                                 ; CS:24F5  CD16
        jz loc_24FF                             ; CS:24F7  7406
        xor ah, ah                              ; CS:24F9  32E4
        int 16h                                 ; CS:24FB  CD16
        jmp short loc_24F3                      ; CS:24FD  EBF4
loc_24FF:
        pop dx                                  ; CS:24FF  5A
        pop cx                                  ; CS:2500  59
        pop bx                                  ; CS:2501  5B
        ret                                     ; CS:2502  C3
loc_2503:
        push bx                                 ; CS:2503  53
        push cx                                 ; CS:2504  51
        push dx                                 ; CS:2505  52
        clc                                     ; CS:2506  F8
        mov ah, 1                               ; CS:2507  B401
        int 16h                                 ; CS:2509  CD16
        jz loc_2512                             ; CS:250B  7405
        xor ah, ah                              ; CS:250D  32E4
        int 16h                                 ; CS:250F  CD16
        stc                                     ; CS:2511  F9
loc_2512:
        pop dx                                  ; CS:2512  5A
        pop cx                                  ; CS:2513  59
        pop bx                                  ; CS:2514  5B
        ret                                     ; CS:2515  C3
loc_2516:
        dec ax                                  ; CS:2516  48
        jz loc_252B                             ; CS:2517  7412
        push ax                                 ; CS:2519  50
        call gfx_thunk_wait_retrace_end         ; CS:251A  E86210
        call gfx_thunk_pal_blank                ; CS:251D  E86D10
        call io_poll_input                      ; CS:2520  E8FAFE
        test byte ptr [g_input_bits], 80h       ; CS:2523  F606820380
        pop ax                                  ; CS:2528  58
        jz loc_2516                             ; CS:2529  74EB
loc_252B:
        ret                                     ; CS:252B  C3
loc_252C:
        call io_poll_input                      ; CS:252C  E8EEFE
        test byte ptr [g_input_bits], 80h       ; CS:252F  F606820380
        jz loc_252C                             ; CS:2534  74F6
loc_2536:
        call io_poll_input                      ; CS:2536  E8E4FE
        test byte ptr [g_input_bits], 80h       ; CS:2539  F606820380
        jnz loc_2536                            ; CS:253E  75F6
        ret                                     ; CS:2540  C3
loc_2541:
        mov [238h], ax                          ; CS:2541  A33802
loc_2544:
        call loc_2503                           ; CS:2544  E8BCFF
        jc loc_255C                             ; CS:2547  7213
        cmp word ptr [238h], 0                  ; CS:2549  833E380200
        js loc_2541                             ; CS:254E  78F1
        call gfx_thunk_wait_retrace_end         ; CS:2550  E82C10
        call gfx_thunk_pal_blank                ; CS:2553  E83710
        dec word ptr [238h]                     ; CS:2556  FF0E3802
        jnz loc_2544                            ; CS:255A  75E8
loc_255C:
        ret                                     ; CS:255C  C3
        push cx                                 ; CS:255D  51
        push ax                                 ; CS:255E  50
        mov cx, ax                              ; CS:255F  8BC8
loc_2561:
        push cx                                 ; CS:2561  51
        call gfx_thunk_pal_blank                ; CS:2562  E82810
        call io_poll_input                      ; CS:2565  E8B5FE
        call loc_2503                           ; CS:2568  E898FF
        pop cx                                  ; CS:256B  59
        jc loc_257A                             ; CS:256C  720C
        test byte ptr [g_input_bits], 80h       ; CS:256E  F606820380
        jnz loc_257A                            ; CS:2573  7505
        loop loc_2561                           ; CS:2575  E2EA
        clc                                     ; CS:2577  F8
        jmp short loc_257B                      ; CS:2578  EB01
loc_257A:
        stc                                     ; CS:257A  F9
loc_257B:
        pop ax                                  ; CS:257B  58
        pop cx                                  ; CS:257C  59
        ret                                     ; CS:257D  C3

io_load_dcl_asset:
        push ax                                 ; CS:257E  50
        push bx                                 ; CS:257F  53
        push cx                                 ; CS:2580  51
        push dx                                 ; CS:2581  52
        push bp                                 ; CS:2582  55
        push si                                 ; CS:2583  56
        push di                                 ; CS:2584  57
        push es                                 ; CS:2585  06
        push ds                                 ; CS:2586  1E
        push bx                                 ; CS:2587  53
        push es                                 ; CS:2588  06
        push ds                                 ; CS:2589  1E
        pop es                                  ; CS:258A  07
        mov si, dx                              ; CS:258B  8BF2
        mov di, 1666h                           ; CS:258D  BF6616
        mov al, 70h                             ; CS:2590  B070
        stosb                                   ; CS:2592  AA
        mov cx, 0Eh                             ; CS:2593  B90E00
        rep movsb                               ; CS:2596  F3A4
        mov dx, 1666h                           ; CS:2598  BA6616
        call loc_25BB                           ; CS:259B  E81D00
        mov ax, 79F3h                           ; CS:259E  B8F379
        pop es                                  ; CS:25A1  07
        pop di                                  ; CS:25A2  5F
        mov cx, [g_file_handle]                 ; CS:25A3  8B0E0201
        push ds                                 ; CS:25A7  1E
        call far ptr 30ECh:0                    ; CS:25A8  9A0000EC30  | relocated far call
        pop ds                                  ; CS:25AD  1F
        call loc_2843                           ; CS:25AE  E89202
        pop ds                                  ; CS:25B1  1F
        pop es                                  ; CS:25B2  07
        pop di                                  ; CS:25B3  5F
        pop si                                  ; CS:25B4  5E
        pop bp                                  ; CS:25B5  5D
        pop dx                                  ; CS:25B6  5A
        pop cx                                  ; CS:25B7  59
        pop bx                                  ; CS:25B8  5B
        pop ax                                  ; CS:25B9  58
        ret                                     ; CS:25BA  C3
loc_25BB:
        mov [2F6h], dx                          ; CS:25BB  8916F602
        mov word ptr [2F8h], ds                 ; CS:25BF  8C1EF802
        push ax                                 ; CS:25C3  50
        push bx                                 ; CS:25C4  53
        push cx                                 ; CS:25C5  51
        push dx                                 ; CS:25C6  52
        xor al, al                              ; CS:25C7  32C0
        mov ah, 3Dh                             ; CS:25C9  B43D
        int 21h                                 ; CS:25CB  CD21
        mov [g_file_handle], ax                 ; CS:25CD  A30201
        pop dx                                  ; CS:25D0  5A
        pop cx                                  ; CS:25D1  59
        pop bx                                  ; CS:25D2  5B
        pop ax                                  ; CS:25D3  58
        jc loc_25DE                             ; CS:25D4  7208
        cmp byte ptr [3E1h], 0                  ; CS:25D6  803EE10300
        jnz loc_25DE                            ; CS:25DB  7501
        ret                                     ; CS:25DD  C3
loc_25DE:
        cmp byte ptr [g_install_drive], 2       ; CS:25DE  803E840302
        jnl loc_25FF                            ; CS:25E3  7D1A
        mov byte ptr [3E1h], 0                  ; CS:25E5  C606E10300
        push bx                                 ; CS:25EA  53
        push es                                 ; CS:25EB  06
        push cx                                 ; CS:25EC  51
        call loc_2606                           ; CS:25ED  E81600
        pushf                                   ; CS:25F0  9C
        mov ah, 0Dh                             ; CS:25F1  B40D
        int 21h                                 ; CS:25F3  CD21
        popf                                    ; CS:25F5  9D
        lds dx, word ptr [2F6h]                 ; CS:25F6  C516F602
        pop cx                                  ; CS:25FA  59
        pop es                                  ; CS:25FB  07
        pop bx                                  ; CS:25FC  5B
        jnc loc_25BB                            ; CS:25FD  73BC
loc_25FF:
        mov cx, 1                               ; CS:25FF  B90100
        stc                                     ; CS:2602  F9
        jmp loc_22ED                            ; CS:2603  E9E7FC
loc_2606:
        cmp byte ptr [3E2h], 0                  ; CS:2606  803EE20300
        js loc_2617                             ; CS:260B  780A
        call loc_2619                           ; CS:260D  E80900
        jc loc_2617                             ; CS:2610  7205
        call loc_266B                           ; CS:2612  E85600
        clc                                     ; CS:2615  F8
        ret                                     ; CS:2616  C3
loc_2617:
        stc                                     ; CS:2617  F9
        ret                                     ; CS:2618  C3
loc_2619:
        mov si, 581Eh                           ; CS:2619  BE1E58
loc_261C:
        mov dx, si                              ; CS:261C  8BD6
        les di, word ptr [2F6h]                 ; CS:261E  C43EF602
        cmp byte ptr [ss:si], 0FFh              ; CS:2622  36803CFF
        jz loc_265B                             ; CS:2626  7433
loc_2628:
        ss cmpsb                                ; CS:2628  36A6
        jnz loc_265D                            ; CS:262A  7531
        cmp byte ptr [ss:si], 0                 ; CS:262C  36803C00
        jz loc_2634                             ; CS:2630  7402
        jmp short loc_2628                      ; CS:2632  EBF4
loc_2634:
        mov bl, [3E2h]                          ; CS:2634  8A1EE203
        inc si                                  ; CS:2638  46
        ss lodsb                                ; CS:2639  36AC
        or al, al                               ; CS:263B  0AC0
        jz loc_2659                             ; CS:263D  741A
        cmp al, bl                              ; CS:263F  3AC3
        jz loc_2659                             ; CS:2641  7416
        mov cl, 2                               ; CS:2643  B102
loc_2645:
        mov bh, al                              ; CS:2645  8AF8
        ss lodsb                                ; CS:2647  36AC
        or al, al                               ; CS:2649  0AC0
        js loc_2657                             ; CS:264B  780A
        cmp al, bl                              ; CS:264D  3AC3
        jz loc_2659                             ; CS:264F  7408
        dec cl                                  ; CS:2651  FEC9
        jnz loc_2645                            ; CS:2653  75F0
        jmp short loc_265B                      ; CS:2655  EB04
loc_2657:
        mov al, bh                              ; CS:2657  8AC7
loc_2659:
        clc                                     ; CS:2659  F8
        ret                                     ; CS:265A  C3
loc_265B:
        stc                                     ; CS:265B  F9
        ret                                     ; CS:265C  C3
loc_265D:
        ss lodsb                                ; CS:265D  36AC
        cmp al, 0FFh                            ; CS:265F  3CFF
        jnz loc_265D                            ; CS:2661  75FA
        cmp byte ptr [ss:si], 0FFh              ; CS:2663  36803CFF
        jz loc_265B                             ; CS:2667  74F2
        jmp short loc_261C                      ; CS:2669  EBB1
loc_266B:
        push word ptr [g_fine_scroll_phase]     ; CS:266B  FF363300
        mov byte ptr [g_fine_scroll_phase], 0   ; CS:266F  C606330000
        mov [3E2h], al                          ; CS:2674  A2E203
        push ax                                 ; CS:2677  50
        call gfx_thunk_clear_page               ; CS:2678  E8370F
        cmp byte ptr [g_backscr_loaded], 0      ; CS:267B  803E870300
        jz loc_2685                             ; CS:2680  7403
        call ensure_backscr_and_smallfnt        ; CS:2682  E8810E
loc_2685:
        pop ax                                  ; CS:2685  58
        call loc_2792                           ; CS:2686  E80901
        mov si, 12h                             ; CS:2689  BE1200
        mov cx, 10h                             ; CS:268C  B91000
loc_268F:
        lodsw                                   ; CS:268F  AD
        push ax                                 ; CS:2690  50
        loop loc_268F                           ; CS:2691  E2FC
        mov ax, 1                               ; CS:2693  B80100
        call gfx_thunk_pal_fade_out             ; CS:2696  E8040F
        call gfx_thunk_frame_sync               ; CS:2699  E80C0F
        mov si, 86h                             ; CS:269C  BE8600
        mov ax, 1                               ; CS:269F  B80100
        call gfx_thunk_pal_fade_in              ; CS:26A2  E8F10E
        call loc_26DC                           ; CS:26A5  E83400
        mov ax, 1                               ; CS:26A8  B80100
        call gfx_thunk_pal_fade_out             ; CS:26AB  E8EF0E
        call gfx_thunk_frame_sync               ; CS:26AE  E8F70E
        mov di, 1C8Eh                           ; CS:26B1  BF8E1C
        push ds                                 ; CS:26B4  1E
        pop es                                  ; CS:26B5  07
        std                                     ; CS:26B6  FD
        mov cx, 10h                             ; CS:26B7  B91000
loc_26BA:
        pop ax                                  ; CS:26BA  58
        xchg al, ah                             ; CS:26BB  86C4
        stosw                                   ; CS:26BD  AB
        loop loc_26BA                           ; CS:26BE  E2FA
        cld                                     ; CS:26C0  FC
        pop word ptr [g_fine_scroll_phase]      ; CS:26C1  8F063300
        mov ax, 1                               ; CS:26C5  B80100
        mov si, 1C70h                           ; CS:26C8  BE701C
        push word ptr [g_world_num]             ; CS:26CB  FF364200
        mov byte ptr [g_world_num], 0           ; CS:26CF  C606420000
        call gfx_thunk_pal_fade_in              ; CS:26D4  E8BF0E
        pop word ptr [g_world_num]              ; CS:26D7  8F064200
        ret                                     ; CS:26DB  C3
loc_26DC:
        sub ah, ah                              ; CS:26DC  2AE4
        int 13h                                 ; CS:26DE  CD13
        call loc_277A                           ; CS:26E0  E89700
        jnc loc_26F2                            ; CS:26E3  730D
        mov cx, 64h                             ; CS:26E5  B96400
loc_26E8:
        call gfx_thunk_pal_blank                ; CS:26E8  E8A20E
        call gfx_thunk_wait_retrace_end         ; CS:26EB  E8910E
        loop loc_26E8                           ; CS:26EE  E2F8
        jmp short loc_26DC                      ; CS:26F0  EBEA
loc_26F2:
        mov al, [es:10h]                        ; CS:26F2  26A01000
        mov bl, [es:16h]                        ; CS:26F6  268A1E1600
        mul bl                                  ; CS:26FB  F6E3
        inc al                                  ; CS:26FD  FEC0
        call loc_2765                           ; CS:26FF  E86300
        jc loc_26DC                             ; CS:2702  72D8
        call loc_270A                           ; CS:2704  E80300
        jc loc_26DC                             ; CS:2707  72D3
        ret                                     ; CS:2709  C3
loc_270A:
        sub si, si                              ; CS:270A  2BF6
        mov cx, 10h                             ; CS:270C  B91000
loc_270F:
        test byte ptr [es:si+0Bh], 8            ; CS:270F  26F6440B08
        jnz loc_271D                            ; CS:2714  7507
        add si, 20h                             ; CS:2716  83C620
        loop loc_270F                           ; CS:2719  E2F4
loc_271B:
        stc                                     ; CS:271B  F9
        ret                                     ; CS:271C  C3
loc_271D:
        mov al, [es:si+0Ah]                     ; CS:271D  268A440A
        cmp al, 58h                             ; CS:2721  3C58
        jz loc_2763                             ; CS:2723  743E
        cmp byte ptr [g_prot_verdict], 41h      ; CS:2725  803EE50341
        jz loc_273D                             ; CS:272A  7411
        sub al, 30h                             ; CS:272C  2C30
        cmp byte ptr [3E2h], 0                  ; CS:272E  803EE20300
        jz loc_275B                             ; CS:2733  7426
        cmp al, [3E2h]                          ; CS:2735  3A06E203
        jnz loc_271B                            ; CS:2739  75E0
        clc                                     ; CS:273B  F8
        ret                                     ; CS:273C  C3
loc_273D:
        mov ah, [3E2h]                          ; CS:273D  8A26E203
        sub al, 41h                             ; CS:2741  2C41
        or ah, ah                               ; CS:2743  0AE4
        jz loc_2751                             ; CS:2745  740A
        dec ah                                  ; CS:2747  FECC
        shr ah, 1                               ; CS:2749  D0EC
        cmp al, ah                              ; CS:274B  3AC4
        jz loc_2763                             ; CS:274D  7414
        jmp short loc_271B                      ; CS:274F  EBCA
loc_2751:
        or al, al                               ; CS:2751  0AC0
        jz loc_2763                             ; CS:2753  740E
        cmp al, 1                               ; CS:2755  3C01
        jz loc_2763                             ; CS:2757  740A
        jmp short loc_271B                      ; CS:2759  EBC0
loc_275B:
        cmp al, 1                               ; CS:275B  3C01
        jl loc_271B                             ; CS:275D  7CBC
        cmp al, 4                               ; CS:275F  3C04
        jg loc_271B                             ; CS:2761  7FB8
loc_2763:
        clc                                     ; CS:2763  F8
        ret                                     ; CS:2764  C3
loc_2765:
        push ds                                 ; CS:2765  1E
        sub bx, bx                              ; CS:2766  2BDB
        sub dx, dx                              ; CS:2768  2BD2
        mov dl, al                              ; CS:276A  8AD0
        mov al, [g_install_drive]               ; CS:276C  A08403
        sub ch, ch                              ; CS:276F  2AED
        mov cl, 1                               ; CS:2771  B101
        push es                                 ; CS:2773  06
        pop ds                                  ; CS:2774  1F
        int 25h                                 ; CS:2775  CD25
        pop ax                                  ; CS:2777  58
        pop ds                                  ; CS:2778  1F
        ret                                     ; CS:2779  C3
loc_277A:
        mov bx, 79F3h                           ; CS:277A  BBF379
        mov es, bx                              ; CS:277D  8EC3
        sub bx, bx                              ; CS:277F  2BDB
        sub dh, dh                              ; CS:2781  2AF6
        mov dl, [g_install_drive]               ; CS:2783  8A168403
        sub cx, cx                              ; CS:2787  2BC9
        mov cl, 1                               ; CS:2789  B101
        mov al, 1                               ; CS:278B  B001
        mov ah, 2                               ; CS:278D  B402
        int 13h                                 ; CS:278F  CD13
        ret                                     ; CS:2791  C3
loc_2792:
        push ax                                 ; CS:2792  50
        mov si, 0EC32h                          ; CS:2793  BE32EC
        mov byte ptr [389h], 3Ch                ; CS:2796  C60689033C
        call sub_646F                           ; CS:279B  E8D13C
        mov byte ptr [389h], 5Ah                ; CS:279E  C60689035A
        pop ax                                  ; CS:27A3  58
        or al, al                               ; CS:27A4  0AC0
        jz loc_27CA                             ; CS:27A6  7422
        cmp byte ptr [g_prot_verdict], 31h      ; CS:27A8  803EE50331
        jz loc_27BE                             ; CS:27AD  740F
        dec al                                  ; CS:27AF  FEC8
        shr al, 1                               ; CS:27B1  D0E8
        inc al                                  ; CS:27B3  FEC0
        cmp byte ptr [g_prot_verdict], 58h      ; CS:27B5  803EE50358
        jnz loc_27BE                            ; CS:27BA  7502
        mov al, 1                               ; CS:27BC  B001
loc_27BE:
        add al, 5Dh                             ; CS:27BE  045D
        mov [0EC58h], al                        ; CS:27C0  A258EC
        mov si, 0EC4Eh                          ; CS:27C3  BE4EEC
        call sub_646F                           ; CS:27C6  E8A63C
        ret                                     ; CS:27C9  C3
loc_27CA:
        mov si, 0EC40h                          ; CS:27CA  BE40EC
        call sub_646F                           ; CS:27CD  E89F3C
        ret                                     ; CS:27D0  C3
        call loc_25BB                           ; CS:27D1  E8E7FD
        push ds                                 ; CS:27D4  1E
        push dx                                 ; CS:27D5  52
        mov dx, es                              ; CS:27D6  8CC2
        mov ds, dx                              ; CS:27D8  8EDA
        mov dx, bx                              ; CS:27DA  8BD3
        call loc_282B                           ; CS:27DC  E84C00
        pop dx                                  ; CS:27DF  5A
        pop ds                                  ; CS:27E0  1F
        call loc_2843                           ; CS:27E1  E85F00
        ret                                     ; CS:27E4  C3
        call loc_27FF                           ; CS:27E5  E81700
        jc loc_27FA                             ; CS:27E8  7210
        push ds                                 ; CS:27EA  1E
        push dx                                 ; CS:27EB  52
        mov dx, es                              ; CS:27EC  8CC2
        mov ds, dx                              ; CS:27EE  8EDA
        mov dx, bx                              ; CS:27F0  8BD3
        call loc_2813                           ; CS:27F2  E81E00
        pop dx                                  ; CS:27F5  5A
        pop ds                                  ; CS:27F6  1F
        call loc_2843                           ; CS:27F7  E84900
loc_27FA:
        ret                                     ; CS:27FA  C3

; -----------------------------------------------------------------------------
; io_vga_asset_trampoline  (CS:0x27FB-0x27FE)
; Far-call callback installed at DS:0x0044 so VGA.EXE exports 17 & 22 can
; load PBITS/PXTRA/POBJ1/POBJ2 on demand via io_load_dcl_asset (CS:0x257E).
; Ref: docs/map-format-and-filenames.md [PROVEN]
; -----------------------------------------------------------------------------
io_vga_asset_trampoline:
        call io_load_dcl_asset                  ; CS:27FB  E880FD
        retf                                    ; CS:27FE  CB
loc_27FF:
        push ax                                 ; CS:27FF  50
        push bx                                 ; CS:2800  53
        push cx                                 ; CS:2801  51
        push dx                                 ; CS:2802  52
        xor al, al                              ; CS:2803  32C0
        mov ah, 3Ch                             ; CS:2805  B43C
        sub cx, cx                              ; CS:2807  2BC9
        int 21h                                 ; CS:2809  CD21
        mov [104h], ax                          ; CS:280B  A30401
        pop dx                                  ; CS:280E  5A
        pop cx                                  ; CS:280F  59
        pop bx                                  ; CS:2810  5B
        pop ax                                  ; CS:2811  58
        ret                                     ; CS:2812  C3
loc_2813:
        push ax                                 ; CS:2813  50
        push bx                                 ; CS:2814  53
        push cx                                 ; CS:2815  51
        push dx                                 ; CS:2816  52
        push ds                                 ; CS:2817  1E
        mov bx, 0FFDh                           ; CS:2818  BBFD0F
        mov ds, bx                              ; CS:281B  8EDB
        mov bx, [104h]                          ; CS:281D  8B1E0401
        pop ds                                  ; CS:2821  1F
        mov ah, 40h                             ; CS:2822  B440
        int 21h                                 ; CS:2824  CD21
        pop dx                                  ; CS:2826  5A
        pop cx                                  ; CS:2827  59
        pop bx                                  ; CS:2828  5B
        pop ax                                  ; CS:2829  58
        ret                                     ; CS:282A  C3
loc_282B:
        push ax                                 ; CS:282B  50
        push bx                                 ; CS:282C  53
        push cx                                 ; CS:282D  51
        push dx                                 ; CS:282E  52
        push ds                                 ; CS:282F  1E
        mov bx, 0FFDh                           ; CS:2830  BBFD0F
        mov ds, bx                              ; CS:2833  8EDB
        mov bx, [g_file_handle]                 ; CS:2835  8B1E0201
        pop ds                                  ; CS:2839  1F
        mov ah, 3Fh                             ; CS:283A  B43F
        int 21h                                 ; CS:283C  CD21
        pop dx                                  ; CS:283E  5A
        pop cx                                  ; CS:283F  59
        pop bx                                  ; CS:2840  5B
        pop ax                                  ; CS:2841  58
        ret                                     ; CS:2842  C3
loc_2843:
        call loc_284A                           ; CS:2843  E80400
        call loc_2866                           ; CS:2846  E81D00
        ret                                     ; CS:2849  C3
loc_284A:
        push ax                                 ; CS:284A  50
        push bx                                 ; CS:284B  53
        push cx                                 ; CS:284C  51
        push dx                                 ; CS:284D  52
        mov bx, [g_file_handle]                 ; CS:284E  8B1E0201
        cmp bx, 0                               ; CS:2852  83FB00
        jz loc_285B                             ; CS:2855  7404
        mov ah, 3Eh                             ; CS:2857  B43E
        int 21h                                 ; CS:2859  CD21
loc_285B:
        mov word ptr [g_file_handle], 0         ; CS:285B  C70602010000
        pop dx                                  ; CS:2861  5A
        pop cx                                  ; CS:2862  59
        pop bx                                  ; CS:2863  5B
        pop ax                                  ; CS:2864  58
        ret                                     ; CS:2865  C3
loc_2866:
        push ax                                 ; CS:2866  50
        push bx                                 ; CS:2867  53
        push cx                                 ; CS:2868  51
        push dx                                 ; CS:2869  52
        mov bx, [104h]                          ; CS:286A  8B1E0401
        cmp bx, 0                               ; CS:286E  83FB00
        jz loc_2877                             ; CS:2871  7404
        mov ah, 3Eh                             ; CS:2873  B43E
        int 21h                                 ; CS:2875  CD21
loc_2877:
        mov word ptr [104h], 0                  ; CS:2877  C70604010000
        pop dx                                  ; CS:287D  5A
        pop cx                                  ; CS:287E  59
        pop bx                                  ; CS:287F  5B
        pop ax                                  ; CS:2880  58
        ret                                     ; CS:2881  C3

game_boot_assets:
        mov byte ptr [g_world_num], 1           ; CS:2882  C606420001
        mov byte ptr [38Eh], 1                  ; CS:2887  C6068E0301
        mov byte ptr [ss:ss_atlas_mode_flag], 0FFh ; CS:288C  36C6061404FF
        mov byte ptr [3E2h], 0FFh               ; CS:2892  C606E203FF
        mov ax, 1E00h                           ; CS:2897  B8001E
        push ax                                 ; CS:289A  50
        xor ax, ax                              ; CS:289B  33C0
        push ax                                 ; CS:289D  50
        mov ax, 3300h                           ; CS:289E  B80033
        push ax                                 ; CS:28A1  50
        mov ax, 43Eh                            ; CS:28A2  B83E04
        push ax                                 ; CS:28A5  50
        mov ax, 0E9A0h                          ; CS:28A6  B8A0E9
        push ax                                 ; CS:28A9  50
        mov bp, sp                              ; CS:28AA  8BEC
        call gfx_load_atlas_thunk               ; CS:28AC  E893FA
        mov ax, [bp+4]                          ; CS:28AF  8B4604
        mov [g_atlas_arg0], ax                  ; CS:28B2  A33001
        mov [12Ah], ax                          ; CS:28B5  A32A01
        mov ax, [bp+6]                          ; CS:28B8  8B4606
        mov [g_atlas_arg1], ax                  ; CS:28BB  A33201
        mov [12Ch], ax                          ; CS:28BE  A32C01
        mov ax, [bp+8]                          ; CS:28C1  8B4608
        mov [g_atlas_desc_ptr], ax              ; CS:28C4  A33401
        mov [12Eh], ax                          ; CS:28C7  A32E01
        add sp, 0Ah                             ; CS:28CA  83C40A
        mov byte ptr [3E2h], 1                  ; CS:28CD  C606E20301
        mov byte ptr [38Eh], 0                  ; CS:28D2  C6068E0300
        sub word ptr [g_atlas_desc_ptr], 8      ; CS:28D7  832E340108
        mov [136h], sp                          ; CS:28DC  89263601
        call loc_2A01                           ; CS:28E0  E81E01
        call 9200h                              ; CS:28E3  E81A69
        CALL_SND SND_INIT                       ; CS:28E6  36FF1EF652  | SS:52F6h
        call gfx_thunk_pal_blank_alt            ; CS:28EB  E89A0C
        jmp title_menu_loop                     ; CS:28EE  E99103

; -----------------------------------------------------------------------------
; io_load_unpack_overlay / _gfx_driver / _snd_driver  (CS:0x28F7-0x2A00)
; Unconditional INT 21h AX=4B03h overlay loads at boot:
;   UNPACK.EXE -> DS:0xD7EC (raw 0x30EC), VGA/EGA.EXE -> DS:0xD7E8 (raw 0x2DB3),
;   BPR/ADL/ROL/TDY.EXE -> SS:0x52F8 (raw 0x3031).
; Preceded by 3 inline CS save words at CS:0x28F1-0x28F5.
; Ref: docs/execution-and-boot.md, docs/drivers-and-memory.md [PROVEN]
; -----------------------------------------------------------------------------
cs_saved_ds:
        dw 0                                    ; CS:28F1  0000  | data/alignment

cs_saved_bp_a:
        dw 0                                    ; CS:28F3  0000  | data/alignment

cs_saved_bp_b:
        dw 0                                    ; CS:28F5  0000  | data/alignment

io_load_unpack_overlay:
        mov dx, 0EB45h                          ; CS:28F7  BA45EB
        mov ax, 4B03h                           ; CS:28FA  B8034B
        mov bx, 0D7ECh                          ; CS:28FD  BBECD7
        push ds                                 ; CS:2900  1E
        pop es                                  ; CS:2901  07
        call loc_2975                           ; CS:2902  E87000
        ret                                     ; CS:2905  C3

io_load_gfx_driver:
        mov dx, 0EAEBh                          ; CS:2906  BAEBEA
        mov es, word ptr [g_psp_seg]            ; CS:2909  8E068200
        mov al, [es:81h]                        ; CS:290D  26A08100
        cmp al, 61h                             ; CS:2911  3C61
        jnz loc_291A                            ; CS:2913  7505
        mov byte ptr [0EAEBh], 65h              ; CS:2915  C606EBEA65
loc_291A:
        mov ax, 4B03h                           ; CS:291A  B8034B
        mov bx, 0D7E8h                          ; CS:291D  BBE8D7
        push ds                                 ; CS:2920  1E
        pop es                                  ; CS:2921  07
        call loc_2975                           ; CS:2922  E85000
        jnc loc_292D                            ; CS:2925  7306
        mov cx, 1                               ; CS:2927  B90100
        jmp loc_22ED                            ; CS:292A  E9C0F9
loc_292D:
        mov ax, 2DB3h                           ; CS:292D  B8B32D
        mov es, ax                              ; CS:2930  8EC0
        sub si, si                              ; CS:2932  2BF6
        mov bp, 5252h                           ; CS:2934  BD5252  | slot GFX_DRAW_TILES
loc_2937:
        es lodsw                                ; CS:2937  26AD
        or ax, ax                               ; CS:2939  0BC0
        jz loc_2945                             ; CS:293B  7408
        mov [bp+0], ax                          ; CS:293D  894600
        add bp, 4                               ; CS:2940  83C504
        jmp short loc_2937                      ; CS:2943  EBF2
loc_2945:
        mov word ptr [10h], 3004h               ; CS:2945  C70610000430
        mov word ptr [g_sprite_desc_base], 1E00h ; CS:294B  C7060E00001E
        mov word ptr [40h], 0A672h              ; CS:2951  C706400072A6
        mov word ptr [3Ah], 251Bh               ; CS:2957  C7063A001B25
        mov word ptr [6Ah], 536h                ; CS:295D  C7066A003605
        mov word ptr [7Ah], 0A8A4h              ; CS:2963  C7067A00A4A8
        mov word ptr [44h], 27FBh               ; CS:2969  C7064400FB27
        mov ax, cs                              ; CS:296F  8CC8
        mov [46h], ax                           ; CS:2971  A34600
        ret                                     ; CS:2974  C3
loc_2975:
        mov bp, ds                              ; CS:2975  8CDD
        mov [cs:cs_saved_ds], bp                ; CS:2977  2E892EF128  | SMC -> cs_saved_ds
        mov bp, ss                              ; CS:297C  8CD5
        mov [cs:cs_saved_bp_a], bp              ; CS:297E  2E892EF328  | SMC -> cs_saved_bp_a
        mov bp, sp                              ; CS:2983  8BEC
        mov [cs:cs_saved_bp_b], bp              ; CS:2985  2E892EF528  | SMC -> cs_saved_bp_b
        int 21h                                 ; CS:298A  CD21
        mov ds, word ptr [cs:cs_saved_ds]       ; CS:298C  2E8E1EF128  | SMC -> cs_saved_ds
        mov bp, [cs:cs_saved_bp_a]              ; CS:2991  2E8B2EF328  | SMC -> cs_saved_bp_a
        mov ss, bp                              ; CS:2996  8ED5
        mov bp, [cs:cs_saved_bp_b]              ; CS:2998  2E8B2EF528  | SMC -> cs_saved_bp_b
        mov sp, bp                              ; CS:299D  8BE5
        ret                                     ; CS:299F  C3

io_load_snd_driver:
        mov si, 0EB50h                          ; CS:29A0  BE50EB
        mov es, word ptr [g_psp_seg]            ; CS:29A3  8E068200
        mov al, [es:88h]                        ; CS:29A7  26A08800
        sub al, 61h                             ; CS:29AB  2C61
        cbw                                     ; CS:29AD  98
        add ax, ax                              ; CS:29AE  03C0
        add si, ax                              ; CS:29B0  03F0
        mov dx, [si]                            ; CS:29B2  8B14
        mov ax, 4B03h                           ; CS:29B4  B8034B
        mov bx, 52F8h                           ; CS:29B7  BBF852
        push ss                                 ; CS:29BA  16
        pop es                                  ; CS:29BB  07
        call loc_2975                           ; CS:29BC  E8B6FF
        jnc loc_29C7                            ; CS:29BF  7306
        mov cx, 1                               ; CS:29C1  B90100
        jmp loc_22ED                            ; CS:29C4  E926F9
loc_29C7:
        mov ax, 3031h                           ; CS:29C7  B83130
        mov es, ax                              ; CS:29CA  8EC0
        sub si, si                              ; CS:29CC  2BF6
        mov bp, 52F6h                           ; CS:29CE  BDF652  | slot SND_INIT
loc_29D1:
        es lodsw                                ; CS:29D1  26AD
        or ax, ax                               ; CS:29D3  0BC0
        jz loc_29DF                             ; CS:29D5  7408
        mov [bp+0], ax                          ; CS:29D7  894600
        add bp, 4                               ; CS:29DA  83C504
        jmp short loc_29D1                      ; CS:29DD  EBF2
loc_29DF:
        mov word ptr [0F6h], 0                  ; CS:29DF  C706F6000000
        mov word ptr [0F8h], 666Bh              ; CS:29E5  C706F8006B66
        mov word ptr [0A6h], 666Bh              ; CS:29EB  C706A6006B66
        mov word ptr [0FAh], 29FDh              ; CS:29F1  C706FA00FD29
        mov ax, cs                              ; CS:29F7  8CC8
        mov [0FCh], ax                          ; CS:29F9  A3FC00
        ret                                     ; CS:29FC  C3
        call 3836h                              ; CS:29FD  E8360E
        retf                                    ; CS:2A00  CB
loc_2A01:
        mov dx, 0EAB6h                          ; CS:2A01  BAB6EA
        mov byte ptr [g_panel_is_stat3], 0      ; CS:2A04  C606E00300

load_panel_pi1_body:
        mov ax, 251Bh                           ; CS:2A09  B81B25
        mov es, ax                              ; CS:2A0C  8EC0
        sub bx, bx                              ; CS:2A0E  2BDB
        call io_load_dcl_asset                  ; CS:2A10  E86BFB
        call loc_2A32                           ; CS:2A13  E81C00
        push ds                                 ; CS:2A16  1E
        mov ax, 0AC7Ah                          ; CS:2A17  B87AAC
        mov es, ax                              ; CS:2A1A  8EC0
        sub di, di                              ; CS:2A1C  2BFF
        mov ax, 251Bh                           ; CS:2A1E  B81B25
        mov ds, ax                              ; CS:2A21  8ED8
        mov si, 6422h                           ; CS:2A23  BE2264
        call loc_2A2B                           ; CS:2A26  E80200
        pop ds                                  ; CS:2A29  1F
        ret                                     ; CS:2A2A  C3
loc_2A2B:
        mov bp, 52CEh                           ; CS:2A2B  BDCE52  | slot GFX_ST_TO_VGA_CONTIG
loc_2A2E:
        call dword ptr [bp+0]                   ; CS:2A2E  FF5E00
        ret                                     ; CS:2A31  C3
loc_2A32:
        mov bp, 52CAh                           ; CS:2A32  BDCA52  | slot GFX_RESET_GC
        jmp short loc_2A2E                      ; CS:2A35  EBF7

level_load_all:
        call 75E1h                              ; CS:2A37  E8A74B
        call barrier_init_75EF                  ; CS:2A3A  E8B24B
        call barrier_pool_reset                 ; CS:2A3D  E8694B
        mov sp, [136h]                          ; CS:2A40  8B263601
        call ensure_backscr_and_smallfnt        ; CS:2A44  E8BF0A
        call 648Bh                              ; CS:2A47  E8413A

level_load_all_sub_b:
        call loc_2C64                           ; CS:2A4A  E81702
        push ds                                 ; CS:2A4D  1E
        pop es                                  ; CS:2A4E  07
        mov dl, [g_world_num]                   ; CS:2A4F  8A164200
        mov dh, 61h                             ; CS:2A53  B661
        cmp byte ptr [g_sublevel], 0            ; CS:2A55  803E430000
        jz loc_2A5E                             ; CS:2A5A  7402
        mov dh, 62h                             ; CS:2A5C  B662
loc_2A5E:
        mov si, 0E9B1h                          ; CS:2A5E  BEB1E9
        mov di, 298Ah                           ; CS:2A61  BF8A29
loc_2A64:
        lodsb                                   ; CS:2A64  AC
        cmp al, 3Fh                             ; CS:2A65  3C3F
        jnz loc_2A6D                            ; CS:2A67  7504
        mov al, dl                              ; CS:2A69  8AC2
        add al, 30h                             ; CS:2A6B  0430
loc_2A6D:
        cmp al, 2Ah                             ; CS:2A6D  3C2A
        jnz loc_2A73                            ; CS:2A6F  7502
        mov al, dh                              ; CS:2A71  8AC6
loc_2A73:
        stosb                                   ; CS:2A73  AA
        cmp al, 0                               ; CS:2A74  3C00
        jns loc_2A64                            ; CS:2A76  79EC
        movsb                                   ; CS:2A78  A4
        call 35B7h                              ; CS:2A79  E83B0B
        mov si, 298Ah                           ; CS:2A7C  BE8A29
        push si                                 ; CS:2A7F  56
        call 35E9h                              ; CS:2A80  E8660B
        pop si                                  ; CS:2A83  5E
        mov byte ptr [37Bh], 0FFh               ; CS:2A84  C6067B03FF
        mov dx, si                              ; CS:2A89  8BD6
        add dx, 0AAh                            ; CS:2A8B  81C2AA00
        mov ax, 251Bh                           ; CS:2A8F  B81B25
        mov es, ax                              ; CS:2A92  8EC0
        xor bx, bx                              ; CS:2A94  33DB
        push si                                 ; CS:2A96  56
        call io_load_dcl_asset                  ; CS:2A97  E8E4FA
        pop si                                  ; CS:2A9A  5E
        push ds                                 ; CS:2A9B  1E
        pop es                                  ; CS:2A9C  07
        push ds                                 ; CS:2A9D  1E
        mov ax, 251Bh                           ; CS:2A9E  B81B25
        mov ds, ax                              ; CS:2AA1  8ED8
        mov si, 0                               ; CS:2AA3  BE0000
        mov di, 9008h                           ; CS:2AA6  BF0890
        mov cx, 1B58h                           ; CS:2AA9  B9581B
        rep movsb                               ; CS:2AAC  F3A4
        call 36B1h                              ; CS:2AAE  E8000C
        pop ds                                  ; CS:2AB1  1F
        call trapdoor_init_patch                ; CS:2AB2  E80B16
        mov si, 0E8CAh                          ; CS:2AB5  BECAE8
        mov bl, [g_world_num]                   ; CS:2AB8  8A1E4200
        dec bl                                  ; CS:2ABC  FECB
        xor bh, bh                              ; CS:2ABE  32FF
        shl bx, 1                               ; CS:2AC0  D1E3
        shl bx, 1                               ; CS:2AC2  D1E3
        mov ax, [bx+si]                         ; CS:2AC4  8B00
        mov [g_level_spawn_x], ax               ; CS:2AC6  A35A01
        mov ax, [bx+si+2]                       ; CS:2AC9  8B4002
        mov [g_level_spawn_y], ax               ; CS:2ACC  A35C01
        mov si, 0A5F8h                          ; CS:2ACF  BEF8A5
        mov cx, 0C0h                            ; CS:2AD2  B9C000
loc_2AD5:
        mov ax, [si]                            ; CS:2AD5  8B04
        xchg al, ah                             ; CS:2AD7  86C4
        mov [si], ax                            ; CS:2AD9  8904
        add si, 2                               ; CS:2ADB  83C602
        loop loc_2AD5                           ; CS:2ADE  E2F5
        mov si, 0A8A4h                          ; CS:2AE0  BEA4A8
        push ds                                 ; CS:2AE3  1E
        pop es                                  ; CS:2AE4  07
        mov cx, 19h                             ; CS:2AE5  B91900
loc_2AE8:
        mov bp, si                              ; CS:2AE8  8BEE
        mov di, si                              ; CS:2AEA  8BFE
        lodsw                                   ; CS:2AEC  AD
        xchg al, ah                             ; CS:2AED  86C4
        stosw                                   ; CS:2AEF  AB
        lodsw                                   ; CS:2AF0  AD
        xchg al, ah                             ; CS:2AF1  86C4
        stosw                                   ; CS:2AF3  AB
        add si, 2                               ; CS:2AF4  83C602
        mov di, si                              ; CS:2AF7  8BFE
        mov dx, cx                              ; CS:2AF9  8BD1
        mov cx, 8                               ; CS:2AFB  B90800
loc_2AFE:
        lodsw                                   ; CS:2AFE  AD
        xchg al, ah                             ; CS:2AFF  86C4
        stosw                                   ; CS:2B01  AB
        loop loc_2AFE                           ; CS:2B02  E2FA
        mov cx, dx                              ; CS:2B04  8BCA
        mov si, bp                              ; CS:2B06  8BF5
        add si, 1Ch                             ; CS:2B08  83C61C
        loop loc_2AE8                           ; CS:2B0B  E2DB
        push ds                                 ; CS:2B0D  1E
        mov si, 298Ah                           ; CS:2B0E  BE8A29
        mov dx, si                              ; CS:2B11  8BD6
        add dx, 0                               ; CS:2B13  83C200
        mov [15Eh], dx                          ; CS:2B16  89165E01
        push si                                 ; CS:2B1A  56
        call load_map_file                      ; CS:2B1B  E8DA0B
        pop si                                  ; CS:2B1E  5E
        push si                                 ; CS:2B1F  56
        mov dx, si                              ; CS:2B20  8BD6
        add dx, 4Ah                             ; CS:2B22  83C24A
        call msg_or_gfx_exp17_call              ; CS:2B25  E8BB0C
        pop si                                  ; CS:2B28  5E
        pop ds                                  ; CS:2B29  1F
        call rng_init_table                     ; CS:2B2A  E8C90C
        call world1b_statue_scan                ; CS:2B2D  E86B53
        call sub_2234                           ; CS:2B30  E801F7
        mov dx, 298Ah                           ; CS:2B33  BA8A29
        mov di, 500h                            ; CS:2B36  BF0005
        cmp byte ptr [g_sublevel], 0            ; CS:2B39  803E430000
        jnz loc_2B4A                            ; CS:2B3E  750A
        push ss                                 ; CS:2B40  16
        pop es                                  ; CS:2B41  07
        mov ax, 0FFFFh                          ; CS:2B42  B8FFFF
        mov cx, 4                               ; CS:2B45  B90400
        rep stosw                               ; CS:2B48  F3AB
loc_2B4A:
        call load_pat_file                      ; CS:2B4A  E8080D
        cmp byte ptr [g_sublevel], 0            ; CS:2B4D  803E430000
        jz loc_2B57                             ; CS:2B52  7403
        jmp loc_2C1F                            ; CS:2B54  E9C800
loc_2B57:
        mov ax, [12Ah]                          ; CS:2B57  A12A01
        mov [64h], ax                           ; CS:2B5A  A36400
        mov ax, [12Ch]                          ; CS:2B5D  A12C01
        mov [66h], ax                           ; CS:2B60  A36600
        mov ax, [12Eh]                          ; CS:2B63  A12E01
        mov [68h], ax                           ; CS:2B66  A36800
        mov dx, 0EA98h                          ; CS:2B69  BA98EA
        mov si, 51B2h                           ; CS:2B6C  BEB251
        mov byte ptr [ss:ss_atlas_mode_flag], 0 ; CS:2B6F  36C606140400
        mov al, [g_world_num]                   ; CS:2B75  A04200
        cbw                                     ; CS:2B78  98
        dec ax                                  ; CS:2B79  48
        shl ax, 1                               ; CS:2B7A  D1E0
        shl ax, 1                               ; CS:2B7C  D1E0
        shl ax, 1                               ; CS:2B7E  D1E0
        add si, ax                              ; CS:2B80  03F0
        shl ax, 1                               ; CS:2B82  D1E0
        shl ax, 1                               ; CS:2B84  D1E0
        add si, ax                              ; CS:2B86  03F0
        ss lodsw                                ; CS:2B88  36AD
        xchg al, ah                             ; CS:2B8A  86C4
        mov [ss:412h], ax                       ; CS:2B8C  36A31204
        mov [ss:416h], si                       ; CS:2B90  3689361604
        mov byte ptr [ss:415h], 0Fh             ; CS:2B95  36C60615040F
        mov ax, [68h]                           ; CS:2B9B  A16800
        push ax                                 ; CS:2B9E  50
        mov ax, [66h]                           ; CS:2B9F  A16600
        push ax                                 ; CS:2BA2  50
        mov ax, [64h]                           ; CS:2BA3  A16400
        push ax                                 ; CS:2BA6  50
        mov ax, 43Eh                            ; CS:2BA7  B83E04
        push ax                                 ; CS:2BAA  50
        push dx                                 ; CS:2BAB  52
        mov bp, sp                              ; CS:2BAC  8BEC
        call gfx_load_atlas_thunk               ; CS:2BAE  E891F7
        mov ax, [bp+4]                          ; CS:2BB1  8B4604
        mov [g_atlas_arg0], ax                  ; CS:2BB4  A33001
        mov ax, [bp+6]                          ; CS:2BB7  8B4606
        mov [g_atlas_arg1], ax                  ; CS:2BBA  A33201
        mov ax, [bp+8]                          ; CS:2BBD  8B4608
        mov [g_atlas_desc_ptr], ax              ; CS:2BC0  A33401
        add sp, 0Ah                             ; CS:2BC3  83C40A
        mov byte ptr [ss:ss_atlas_mode_flag], 0FFh ; CS:2BC6  36C6061404FF
        cmp byte ptr [g_sublevel_b_flag], 0     ; CS:2BCC  803E8B0300
        jnz loc_2C1F                            ; CS:2BD1  754C
        mov ax, 0FFDh                           ; CS:2BD3  B8FD0F
        mov ds, ax                              ; CS:2BD6  8ED8
        mov dx, 298Ah                           ; CS:2BD8  BA8A29
        add dx, 0Ah                             ; CS:2BDB  83C20A
        mov [162h], dx                          ; CS:2BDE  89166201
        mov ax, [68h]                           ; CS:2BE2  A16800
        push ax                                 ; CS:2BE5  50
        mov ax, [66h]                           ; CS:2BE6  A16600
        push ax                                 ; CS:2BE9  50
        mov ax, [64h]                           ; CS:2BEA  A16400
        push ax                                 ; CS:2BED  50
        mov ax, 43Eh                            ; CS:2BEE  B83E04
        push ax                                 ; CS:2BF1  50
        push dx                                 ; CS:2BF2  52
        mov bp, sp                              ; CS:2BF3  8BEC
        call gfx_load_atlas_thunk               ; CS:2BF5  E84AF7
        add sp, 0Ah                             ; CS:2BF8  83C40A
        mov byte ptr [g_sprite_overlay_latch], 0 ; CS:2BFB  C6068A0300
        call loc_2C4B                           ; CS:2C00  E84800
        mov ax, [68h]                           ; CS:2C03  A16800
        push ax                                 ; CS:2C06  50
        mov ax, [66h]                           ; CS:2C07  A16600
        push ax                                 ; CS:2C0A  50
        mov ax, [64h]                           ; CS:2C0B  A16400
        push ax                                 ; CS:2C0E  50
        mov ax, 172Eh                           ; CS:2C0F  B82E17
        push ax                                 ; CS:2C12  50
        mov dx, 0EA75h                          ; CS:2C13  BA75EA
        push dx                                 ; CS:2C16  52
        mov bp, sp                              ; CS:2C17  8BEC
        call gfx_load_atlas_thunk               ; CS:2C19  E826F7
        add sp, 0Ah                             ; CS:2C1C  83C40A
loc_2C1F:
        call 0AD62h                             ; CS:2C1F  E84081
        push es                                 ; CS:2C22  06
        mov ah, 0C0h                            ; CS:2C23  B4C0
        int 15h                                 ; CS:2C25  CD15
        mov ax, [es:bx+2]                       ; CS:2C27  268B4702
        pop es                                  ; CS:2C2B  07
        cmp ax, 1FCh                            ; CS:2C2C  3DFC01
        jz loc_2C31                             ; CS:2C2F  7400
loc_2C31:
        call loc_2C5B                           ; CS:2C31  E82700
        cmp byte ptr [3E7h], 0                  ; CS:2C34  803EE70300
        jz loc_2C3E                             ; CS:2C39  7403
        jmp attract_sublevel_b_load             ; CS:2C3B  E9B301
loc_2C3E:
        cmp byte ptr [g_sublevel_b_flag], 0     ; CS:2C3E  803E8B0300
        jnz loc_2C48                            ; CS:2C43  7503
        jmp main_tick                           ; CS:2C45  E927D4
loc_2C48:
        jmp guardian_init_484E                  ; CS:2C48  E9031C
loc_2C4B:
        mov ax, [68h]                           ; CS:2C4B  A16800
        sub ax, 1E00h                           ; CS:2C4E  2D001E
        sar ax, 1                               ; CS:2C51  D1F8
        sar ax, 1                               ; CS:2C53  D1F8
        sar ax, 1                               ; CS:2C55  D1F8
        mov [27Eh], ax                          ; CS:2C57  A37E02
        ret                                     ; CS:2C5A  C3
loc_2C5B:
        mov bp, 52C6h                           ; CS:2C5B  BDC652  | slot GFX_CACHE_BARRIER_SPRITES
        call dword ptr [bp+0]                   ; CS:2C5E  FF5E00
        sub cx, cx                              ; CS:2C61  2BC9
        ret                                     ; CS:2C63  C3
loc_2C64:
        mov al, [g_world_num]                   ; CS:2C64  A04200
        dec al                                  ; CS:2C67  FEC8
        cbw                                     ; CS:2C69  98
        mov si, 0E8DAh                          ; CS:2C6A  BEDAE8
        shl ax, 1                               ; CS:2C6D  D1E0
        shl ax, 1                               ; CS:2C6F  D1E0
        add si, ax                              ; CS:2C71  03F0
        shl ax, 1                               ; CS:2C73  D1E0
        add si, ax                              ; CS:2C75  03F0
        push ds                                 ; CS:2C77  1E
        pop es                                  ; CS:2C78  07
        mov di, 14Eh                            ; CS:2C79  BF4E01
        mov cx, 6                               ; CS:2C7C  B90600
        rep movsw                               ; CS:2C7F  F3A5
        ret                                     ; CS:2C81  C3

; =============================================================================
; END OF HARDWARE / OS / OVERLAY I/O BOUNDARY
; MENUS, ATTRACT DEMO & PASSWORD / LETTER-GRID UI  (CS:0x2C82-0x30D3)
; =============================================================================
; -----------------------------------------------------------------------------
; title_menu_loop  (CS:0x2C82-0x2DF0)
; 3-option title menu (BEGIN QUEST / ENTER PASSWORD / QUIT) + attract cycle.
; Ref: CLAUDE.md, docs/passwords.md [PROVEN]
; -----------------------------------------------------------------------------
title_menu_loop:
        CALL_SND SND_FADE_OUT                   ; CS:2C82  36FF1E1253  | SS:5312h
        call snd_stop_loops_thunk               ; CS:2C87  E846F6
        mov byte ptr [g_shop_entry_flag], 1     ; CS:2C8A  C6068C0301
        mov byte ptr [g_msg_active], 1          ; CS:2C8F  C606930301
        call 351Fh                              ; CS:2C94  E88808
        mov byte ptr [3D7h], 0                  ; CS:2C97  C606D70300
        mov byte ptr [g_world_num], 0           ; CS:2C9C  C606420000
        mov al, 4                               ; CS:2CA1  B004
        CALL_SND SND_SELECT_MUSIC_CTX           ; CS:2CA3  36FF1E2653  | SS:5326h
        mov al, 80h                             ; CS:2CA8  B080
        CALL_SND SND_MUSIC_ON                   ; CS:2CAA  36FF1E0E53  | SS:530Eh
loc_2CAF:
        inc byte ptr [3D7h]                     ; CS:2CAF  FE06D703
        cmp byte ptr [3D7h], 3                  ; CS:2CB3  803ED70303
        jl loc_2CC4                             ; CS:2CB8  7C0A
        cmp byte ptr [g_install_drive], 2       ; CS:2CBA  803E840302
        jl loc_2CC4                             ; CS:2CBF  7C03
        jmp loc_2DA6                            ; CS:2CC1  E9E200
loc_2CC4:
        mov byte ptr [g_flag_38d], 0            ; CS:2CC4  C6068D0300
        mov byte ptr [g_ui_cursor], 0           ; CS:2CC9  C606850300
        call hiscores_load_or_init              ; CS:2CCE  E87407
        call 311Ch                              ; CS:2CD1  E84804
        mov si, 86h                             ; CS:2CD4  BE8600
        mov ax, 1                               ; CS:2CD7  B80100
        call gfx_thunk_pal_fade_in              ; CS:2CDA  E8B908
        mov word ptr [g_rng_state_a], 0         ; CS:2CDD  C7061E010000
        mov word ptr [g_rng_state_b], 0         ; CS:2CE3  C70620010000
        mov byte ptr [386h], 0                  ; CS:2CE9  C606860300
        call loc_24F0                           ; CS:2CEE  E8FFF7
loc_2CF1:
        call title_menu_draw                    ; CS:2CF1  E88904
        call 311Ch                              ; CS:2CF4  E82504
        cmp word ptr [g_rng_state_a], 64h       ; CS:2CF7  833E1E0164
        jl loc_2D09                             ; CS:2CFC  7C0B
        mov ax, 2                               ; CS:2CFE  B80200
        call gfx_thunk_pal_fade_out             ; CS:2D01  E89908
        call gameover_screen_b                  ; CS:2D04  E8B905
        jmp short loc_2CAF                      ; CS:2D07  EBA6
loc_2D09:
        call io_poll_input                      ; CS:2D09  E811F7
        call loc_2503                           ; CS:2D0C  E8F4F7
        test byte ptr [g_input_bits], 1         ; CS:2D0F  F606820301
        jnz loc_2D47                            ; CS:2D14  7531
        test byte ptr [g_input_bits], 2         ; CS:2D16  F606820302
        jnz loc_2D26                            ; CS:2D1B  7509
        test byte ptr [g_input_bits], 80h       ; CS:2D1D  F606820380
        jz loc_2CF1                             ; CS:2D22  74CD
        jmp short loc_2D6B                      ; CS:2D24  EB45
loc_2D26:
        add byte ptr [g_ui_cursor], 1           ; CS:2D26  8006850301
        mov word ptr [g_rng_state_a], 0         ; CS:2D2B  C7061E010000
        mov word ptr [g_rng_state_b], 0         ; CS:2D31  C70620010000
        mov al, [386h]                          ; CS:2D37  A08603
        cmp al, [g_ui_cursor]                   ; CS:2D3A  3A068503
        jnl loc_2D61                            ; CS:2D3E  7D21
        sub byte ptr [g_ui_cursor], 1           ; CS:2D40  802E850301
        jmp short loc_2CF1                      ; CS:2D45  EBAA
loc_2D47:
        mov word ptr [g_rng_state_a], 0         ; CS:2D47  C7061E010000
        mov word ptr [g_rng_state_b], 0         ; CS:2D4D  C70620010000
        sub byte ptr [g_ui_cursor], 1           ; CS:2D53  802E850301
        jns loc_2D61                            ; CS:2D58  7907
        mov byte ptr [g_ui_cursor], 0           ; CS:2D5A  C606850300
        jmp short loc_2CF1                      ; CS:2D5F  EB90
loc_2D61:
        push ax                                 ; CS:2D61  50
        mov ax, 119h                            ; CS:2D62  B81901
        call snd_play_sfx_thunk                 ; CS:2D65  E862F5
        pop ax                                  ; CS:2D68  58
        jmp short loc_2CF1                      ; CS:2D69  EB86
loc_2D6B:
        push ax                                 ; CS:2D6B  50
        mov ax, 233h                            ; CS:2D6C  B83302
        call snd_play_sfx_thunk                 ; CS:2D6F  E858F5
        pop ax                                  ; CS:2D72  58
        cmp byte ptr [g_ui_cursor], 1           ; CS:2D73  803E850301
        jl loc_2D8F                             ; CS:2D78  7C15
        jg loc_2D7F                             ; CS:2D7A  7F03
        jmp password_entry_match                ; CS:2D7C  E9B000
loc_2D7F:
        mov ax, 2                               ; CS:2D7F  B80200
        call gfx_thunk_pal_fade_out             ; CS:2D82  E81808
        sub cx, cx                              ; CS:2D85  2BC9
        mov byte ptr [11Ah], 1                  ; CS:2D87  C6061A0101
        jmp loc_22ED                            ; CS:2D8C  E95EF5
loc_2D8F:
        mov byte ptr [g_world_num], 1           ; CS:2D8F  C606420001
        mov byte ptr [g_new_game_flag], 1       ; CS:2D94  C606910301
        mov byte ptr [g_shop_entry_flag], 0     ; CS:2D99  C6068C0300
loc_2D9E:
        mov byte ptr [g_sublevel], 0            ; CS:2D9E  C606430000
        jmp level_load_all                      ; CS:2DA3  E991FC
loc_2DA6:
        mov al, [g_flag_3e6]                    ; CS:2DA6  A0E603
        inc byte ptr [g_flag_3e6]               ; CS:2DA9  FE06E603
        cmp al, 5                               ; CS:2DAD  3C05
        jnz loc_2DB6                            ; CS:2DAF  7505
        mov byte ptr [g_flag_3e6], 0            ; CS:2DB1  C606E60300
loc_2DB6:
        test al, 1                              ; CS:2DB6  A801
        jnz loc_2DD5                            ; CS:2DB8  751B
        sar al, 1                               ; CS:2DBA  D0F8
        add al, 31h                             ; CS:2DBC  0431
        mov [0EAD0h], al                        ; CS:2DBE  A2D0EA
        mov dx, 0EACCh                          ; CS:2DC1  BACCEA
        call loc_2E21                           ; CS:2DC4  E85A00
        mov byte ptr [g_pause_or_quit_req], 1   ; CS:2DC7  C606BD0301
        mov word ptr [282h], 0                  ; CS:2DCC  C70682020000
        jmp loc_2CC4                            ; CS:2DD2  E9EFFE
loc_2DD5:
        dec al                                  ; CS:2DD5  FEC8
        sar al, 1                               ; CS:2DD7  D0F8
        push ax                                 ; CS:2DD9  50
        add al, 31h                             ; CS:2DDA  0431
        mov [0EADAh], al                        ; CS:2DDC  A2DAEA
        mov dx, 0EAD6h                          ; CS:2DDF  BAD6EA
        call loc_2E21                           ; CS:2DE2  E83C00
        pop ax                                  ; CS:2DE5  58
        mov [g_world_num], al                   ; CS:2DE6  A24200
        mov byte ptr [3E7h], 1                  ; CS:2DE9  C606E70301
        jmp world_advance_next                  ; CS:2DEE  E90F3D

; -----------------------------------------------------------------------------
; attract_sublevel_b_load  (CS:0x2DF1-0x2E2E)
; Double-loads world A then forces sublevel B before attract-mode joyg ticks.
; Ref: CLAUDE.md [PROVEN]
; -----------------------------------------------------------------------------
attract_sublevel_b_load:
        cmp byte ptr [3E7h], 1                  ; CS:2DF1  803EE70301
        ja loc_2E09                             ; CS:2DF6  7711
        mov byte ptr [g_sublevel_b_flag], 1     ; CS:2DF8  C6068B0301
        mov byte ptr [g_sublevel], 1            ; CS:2DFD  C606430001
        inc byte ptr [3E7h]                     ; CS:2E02  FE06E703
        jmp level_load_all_sub_b                ; CS:2E06  E941FC
loc_2E09:
        mov byte ptr [g_new_game_flag], 1       ; CS:2E09  C606910301
        mov byte ptr [g_sublevel_b_flag], 0     ; CS:2E0E  C6068B0300
        mov byte ptr [g_shop_entry_flag], 0     ; CS:2E13  C6068C0300
        mov ax, 1                               ; CS:2E18  B80100
        call gfx_thunk_pal_fade_out             ; CS:2E1B  E87F07
        jmp main_tick                           ; CS:2E1E  E94ED2
loc_2E21:
        mov ax, 2CF8h                           ; CS:2E21  B8F82C
        mov es, ax                              ; CS:2E24  8EC0
        sub bx, bx                              ; CS:2E26  2BDB
        mov cx, 0FFFFh                          ; CS:2E28  B9FFFF
        call io_load_dcl_asset                  ; CS:2E2B  E850F7
        ret                                     ; CS:2E2E  C3

; -----------------------------------------------------------------------------
; password_entry_match  (CS:0x2E2F-0x2EAF)
; Runs shared 8x5 letter-grid loop and compares typed buffer against the 4
; session passwords in g_password_ptr_tbl (DS:0x042A); supports attract "L2".
; Ref: docs/passwords.md [PROVEN]
; -----------------------------------------------------------------------------
password_entry_match:
        mov word ptr [146h], 0EB96h             ; CS:2E2F  C706460196EB
        mov byte ptr [37Eh], 20h                ; CS:2E35  C6067E0320
        mov byte ptr [37Fh], 8                  ; CS:2E3A  C6067F0308
        call letter_grid_input_loop             ; CS:2E3F  E86E00
        push ds                                 ; CS:2E42  1E
        pop es                                  ; CS:2E43  07
        mov si, 42Ah                            ; CS:2E44  BE2A04
        mov di, 3004h                           ; CS:2E47  BF0430
        cmp byte ptr [g_pause_or_quit_req], 0   ; CS:2E4A  803EBD0300
        jz loc_2E6C                             ; CS:2E4F  741B
        cmp byte ptr [di], 0Ch                  ; CS:2E51  803D0C
        jnz loc_2E6C                            ; CS:2E54  7516
        cmp byte ptr [di+1], 1Fh                ; CS:2E56  807D011F
        jl loc_2E6C                             ; CS:2E5A  7C10
        cmp byte ptr [di+1], 21h                ; CS:2E5C  807D0121
        jg loc_2E6C                             ; CS:2E60  7F0A
        xor dx, dx                              ; CS:2E62  33D2
        mov dl, [di+1]                          ; CS:2E64  8A5501
        sub dl, 1Dh                             ; CS:2E67  80EA1D
        jmp short loc_2EA0                      ; CS:2E6A  EB34
loc_2E6C:
        mov cx, 4                               ; CS:2E6C  B90400
        mov dl, 1                               ; CS:2E6F  B201
loc_2E71:
        lodsw                                   ; CS:2E71  AD
        mov di, ax                              ; CS:2E72  8BF8
        cmp byte ptr [di], 0                    ; CS:2E74  803D00
        jz loc_2E86                             ; CS:2E77  740D
        push si                                 ; CS:2E79  56
        mov si, 3004h                           ; CS:2E7A  BE0430
loc_2E7D:
        cmp byte ptr [di], 0                    ; CS:2E7D  803D00
        jz loc_2E93                             ; CS:2E80  7411
        cmpsb                                   ; CS:2E82  A6
        jz loc_2E7D                             ; CS:2E83  74F8
        pop si                                  ; CS:2E85  5E
loc_2E86:
        inc dl                                  ; CS:2E86  FEC2
        loop loc_2E71                           ; CS:2E88  E2E7
        mov ax, 2                               ; CS:2E8A  B80200
        call gfx_thunk_pal_fade_out             ; CS:2E8D  E80D07
        jmp loc_2CAF                            ; CS:2E90  E91CFE
loc_2E93:
        cmp byte ptr [si], 0                    ; CS:2E93  803C00
        pop si                                  ; CS:2E96  5E
        jnz loc_2E86                            ; CS:2E97  75ED
        cmp dl, 1                               ; CS:2E99  80FA01
        jnz loc_2EA0                            ; CS:2E9C  7502
        mov dl, 2                               ; CS:2E9E  B202
loc_2EA0:
        cmp dl, [g_world_num]                   ; CS:2EA0  3A164200
        mov [g_world_num], dl                   ; CS:2EA4  88164200
        mov byte ptr [g_new_game_flag], 1       ; CS:2EA8  C606910301
        jmp loc_2D9E                            ; CS:2EAD  E9EEFE

; -----------------------------------------------------------------------------
; letter_grid_input_loop  (CS:0x2EB0-0x3064)
; Shared 8x5 (40-cell) interactive letter-grid loop for passwords & hiscores.
; Ref: docs/passwords.md [PROVEN]
; -----------------------------------------------------------------------------
letter_grid_input_loop:
        mov byte ptr [3D7h], 0                  ; CS:2EB0  C606D70300
        mov byte ptr [g_world_num], 0           ; CS:2EB5  C606420000
        mov di, 3004h                           ; CS:2EBA  BF0430
        mov cx, 0Ah                             ; CS:2EBD  B90A00
        xor ax, ax                              ; CS:2EC0  33C0
        push ds                                 ; CS:2EC2  1E
        pop es                                  ; CS:2EC3  07
        rep stosw                               ; CS:2EC4  F3AB
        mov ax, 2                               ; CS:2EC6  B80200
        call gfx_thunk_pal_fade_out             ; CS:2EC9  E8D106
        call gfx_thunk_frame_sync               ; CS:2ECC  E8D906
        call gfx_thunk_copy_vis                 ; CS:2ECF  E8D006
        call 30D4h                              ; CS:2ED2  E8FF01
        call letter_grid_draw_buf               ; CS:2ED5  E88D01
        mov byte ptr [g_boss_flag_380], 0       ; CS:2ED8  C606800300
        mov byte ptr [g_ui_cursor], 0           ; CS:2EDD  C606850300
        call letter_grid_draw_cursor            ; CS:2EE2  E8B201
        call 32FEh                              ; CS:2EE5  E81604
        call gfx_thunk_frame_sync               ; CS:2EE8  E8BD06
        mov si, 86h                             ; CS:2EEB  BE8600
        mov ax, 1                               ; CS:2EEE  B80100
        call gfx_thunk_pal_fade_in              ; CS:2EF1  E8A206
        call loc_24F0                           ; CS:2EF4  E8F9F5
        xor bx, bx                              ; CS:2EF7  33DB
loc_2EF9:
        call gfx_thunk_pal_blank                ; CS:2EF9  E89106
        push bx                                 ; CS:2EFC  53
        call 30D4h                              ; CS:2EFD  E8D401
        call letter_grid_draw_buf               ; CS:2F00  E86201
        call letter_grid_draw_cursor            ; CS:2F03  E89101
        call 32FEh                              ; CS:2F06  E8F503
        call io_poll_input                      ; CS:2F09  E811F5
        mov byte ptr [37Ch], 1                  ; CS:2F0C  C6067C0301
        call loc_2503                           ; CS:2F11  E8EFF5
        mov byte ptr [37Ch], 0                  ; CS:2F14  C6067C0300
        pop bx                                  ; CS:2F19  5B
        cmp byte ptr [84h], 0                   ; CS:2F1A  803E840000
        jnz loc_2F26                            ; CS:2F1F  7505
        jnc loc_2F26                            ; CS:2F21  7303
        jmp loc_2FDA                            ; CS:2F23  E9B400
loc_2F26:
        test byte ptr [g_input_bits], 80h       ; CS:2F26  F606820380
        jnz loc_2F41                            ; CS:2F2B  7514
        mov byte ptr [g_boss_flag_380], 0       ; CS:2F2D  C606800300
        cmp byte ptr [g_input_bits], 0          ; CS:2F32  803E820300
        jnz loc_2F72                            ; CS:2F37  7539
loc_2F39:
        mov ax, 3                               ; CS:2F39  B80300
        call gfx_thunk_frame_flip               ; CS:2F3C  E86E06
        jmp short loc_2EF9                      ; CS:2F3F  EBB8
loc_2F41:
        cmp byte ptr [g_boss_flag_380], 0       ; CS:2F41  803E800300
        jnz loc_2F39                            ; CS:2F46  75F1
        mov byte ptr [g_boss_flag_380], 1       ; CS:2F48  C606800301
        push ax                                 ; CS:2F4D  50
        mov ax, 233h                            ; CS:2F4E  B83302
        call snd_play_sfx_thunk                 ; CS:2F51  E876F3
        pop ax                                  ; CS:2F54  58
        mov al, [g_ui_cursor]                   ; CS:2F55  A08503
        cmp al, 26h                             ; CS:2F58  3C26
        jnz loc_2F5F                            ; CS:2F5A  7503
        jmp loc_3053                            ; CS:2F5C  E9F400
loc_2F5F:
        jng loc_2F64                            ; CS:2F5F  7E03
        jmp loc_3030                            ; CS:2F61  E9CC00
loc_2F64:
        add al, 1                               ; CS:2F64  0401
        jmp loc_303F                            ; CS:2F66  E9D600
loc_2F69:
        push ax                                 ; CS:2F69  50
        mov ax, 119h                            ; CS:2F6A  B81901
        call snd_play_sfx_thunk                 ; CS:2F6D  E85AF3
        pop ax                                  ; CS:2F70  58
        ret                                     ; CS:2F71  C3
loc_2F72:
        test byte ptr [g_input_bits], 8         ; CS:2F72  F606820308
        jz loc_2F81                             ; CS:2F77  7408
        add byte ptr [g_ui_cursor], 1           ; CS:2F79  8006850301
        call loc_2F69                           ; CS:2F7E  E8E8FF
loc_2F81:
        test byte ptr [g_input_bits], 4         ; CS:2F81  F606820304
        jz loc_2F90                             ; CS:2F86  7408
        sub byte ptr [g_ui_cursor], 1           ; CS:2F88  802E850301
        call loc_2F69                           ; CS:2F8D  E8D9FF
loc_2F90:
        test byte ptr [g_input_bits], 1         ; CS:2F90  F606820301
        jz loc_2FA6                             ; CS:2F95  740F
        cmp byte ptr [g_ui_cursor], 8           ; CS:2F97  803E850308
        jl loc_2FA6                             ; CS:2F9C  7C08
        sub byte ptr [g_ui_cursor], 8           ; CS:2F9E  802E850308
        call loc_2F69                           ; CS:2FA3  E8C3FF
loc_2FA6:
        test byte ptr [g_input_bits], 2         ; CS:2FA6  F606820302
        jz loc_2FBC                             ; CS:2FAB  740F
        cmp byte ptr [g_ui_cursor], 20h         ; CS:2FAD  803E850320
        jnl loc_2FBC                            ; CS:2FB2  7D08
        add byte ptr [g_ui_cursor], 8           ; CS:2FB4  8006850308
        call loc_2F69                           ; CS:2FB9  E8ADFF
loc_2FBC:
        cmp byte ptr [g_ui_cursor], 27h         ; CS:2FBC  803E850327
        jng loc_2FC8                            ; CS:2FC1  7E05
        mov byte ptr [g_ui_cursor], 27h         ; CS:2FC3  C606850327
loc_2FC8:
        cmp byte ptr [g_ui_cursor], 0           ; CS:2FC8  803E850300
        js loc_2FD2                             ; CS:2FCD  7803
        jmp loc_2F39                            ; CS:2FCF  E967FF
loc_2FD2:
        mov byte ptr [g_ui_cursor], 0           ; CS:2FD2  C606850300
        jmp loc_2F39                            ; CS:2FD7  E95FFF
loc_2FDA:
        push si                                 ; CS:2FDA  56
        push ax                                 ; CS:2FDB  50
        mov si, 0EBC9h                          ; CS:2FDC  BEC9EB
        xor dl, dl                              ; CS:2FDF  32D2
loc_2FE1:
        inc si                                  ; CS:2FE1  46
        cmp al, [si-1]                          ; CS:2FE2  3A44FF
        jz loc_2FF0                             ; CS:2FE5  7409
        inc dl                                  ; CS:2FE7  FEC2
        cmp byte ptr [si], 0                    ; CS:2FE9  803C00
        js loc_2FF7                             ; CS:2FEC  7809
        jmp short loc_2FE1                      ; CS:2FEE  EBF1
loc_2FF0:
        call loc_2F69                           ; CS:2FF0  E876FF
        mov [g_ui_cursor], dl                   ; CS:2FF3  88168503
loc_2FF7:
        pop ax                                  ; CS:2FF7  58
        pop si                                  ; CS:2FF8  5E
        cmp al, 61h                             ; CS:2FF9  3C61
        jl loc_3007                             ; CS:2FFB  7C0A
        cmp al, 7Ah                             ; CS:2FFD  3C7A
        jg loc_3007                             ; CS:2FFF  7F06
        sub al, 61h                             ; CS:3001  2C61
        inc al                                  ; CS:3003  FEC0
        jmp short loc_303F                      ; CS:3005  EB38
loc_3007:
        cmp al, 8                               ; CS:3007  3C08
        jz loc_3053                             ; CS:3009  7448
        cmp al, 30h                             ; CS:300B  3C30
        jl loc_3019                             ; CS:300D  7C0A
        cmp al, 39h                             ; CS:300F  3C39
        jg loc_3019                             ; CS:3011  7F06
        sub al, 30h                             ; CS:3013  2C30
        add al, 1Dh                             ; CS:3015  041D
        jmp short loc_303F                      ; CS:3017  EB26
loc_3019:
        cmp al, 2Eh                             ; CS:3019  3C2E
        jnz loc_3021                            ; CS:301B  7504
        mov al, 1Bh                             ; CS:301D  B01B
        jmp short loc_303F                      ; CS:301F  EB1E
loc_3021:
        cmp al, 0Dh                             ; CS:3021  3C0D
        jz loc_3030                             ; CS:3023  740B
        cmp al, 20h                             ; CS:3025  3C20
        jz loc_302C                             ; CS:3027  7403
        jmp loc_2F39                            ; CS:3029  E90DFF
loc_302C:
        mov al, 1Ch                             ; CS:302C  B01C
        jmp short loc_303F                      ; CS:302E  EB0F
loc_3030:
        push ax                                 ; CS:3030  50
        mov ax, 233h                            ; CS:3031  B83302
        call snd_play_sfx_thunk                 ; CS:3034  E893F2
        pop ax                                  ; CS:3037  58
        mov ax, 2                               ; CS:3038  B80200
        call gfx_thunk_pal_fade_out             ; CS:303B  E85F05
        ret                                     ; CS:303E  C3
loc_303F:
        cmp bx, 10h                             ; CS:303F  83FB10
        jnz loc_3047                            ; CS:3042  7503
        jmp loc_2F39                            ; CS:3044  E9F2FE
loc_3047:
        mov si, 3004h                           ; CS:3047  BE0430
        mov [bx+si], al                         ; CS:304A  8800
        inc bx                                  ; CS:304C  43
        mov byte ptr [bx+si], 0                 ; CS:304D  C60000
        jmp loc_2F39                            ; CS:3050  E9E6FE
loc_3053:
        cmp bx, 0                               ; CS:3053  83FB00
        jnz loc_305B                            ; CS:3056  7503
        jmp loc_2F39                            ; CS:3058  E9DEFE
loc_305B:
        dec bx                                  ; CS:305B  4B
        mov si, 3004h                           ; CS:305C  BE0430
        mov byte ptr [bx+si], 0                 ; CS:305F  C60000
        jmp loc_2F39                            ; CS:3062  E9D4FE

; -----------------------------------------------------------------------------
; letter_grid_draw_buf / letter_grid_draw_cursor  (CS:0x3065-0x30D3)
; Renders 16-cell typed buffer readout (X=32, Y=168) and 4-frame cursor icon.
; Ref: docs/passwords.md [PROVEN]
; -----------------------------------------------------------------------------
letter_grid_draw_buf:
        mov si, 3004h                           ; CS:3065  BE0430
        mov word ptr [g_blit_x], 20h            ; CS:3068  C70604002000
        mov word ptr [g_blit_y], 0A8h           ; CS:306E  C7060600A800
        mov cx, 10h                             ; CS:3074  B91000
loc_3077:
        lodsb                                   ; CS:3077  AC
        cmp al, 0                               ; CS:3078  3C00
        jnz loc_307E                            ; CS:307A  7502
        mov al, 1Ch                             ; CS:307C  B01C
loc_307E:
        cbw                                     ; CS:307E  98
        add ax, 80h                             ; CS:307F  058000
        dec ax                                  ; CS:3082  48
        mov [g_blit_sprite_id], ax              ; CS:3083  A30800
        push si                                 ; CS:3086  56
        push dx                                 ; CS:3087  52
        push cx                                 ; CS:3088  51
        call gfx_thunk_blit_spr2                ; CS:3089  E8E204
        pop cx                                  ; CS:308C  59
        pop dx                                  ; CS:308D  5A
        pop si                                  ; CS:308E  5E
        add word ptr [g_blit_x], 10h            ; CS:308F  8306040010
        loop loc_3077                           ; CS:3094  E2E1
        ret                                     ; CS:3096  C3

letter_grid_draw_cursor:
        mov al, [g_ui_cursor]                   ; CS:3097  A08503
        xor ah, ah                              ; CS:309A  32E4
        mov bx, ax                              ; CS:309C  8BD8
        and ax, 7                               ; CS:309E  250700
        mov cl, 5                               ; CS:30A1  B105
        shl ax, cl                              ; CS:30A3  D3E0
        add ax, 28h                             ; CS:30A5  052800
        mov [g_blit_x], ax                      ; CS:30A8  A30400
        mov cl, 3                               ; CS:30AB  B103
        sar bx, cl                              ; CS:30AD  D3FB
        shl bx, cl                              ; CS:30AF  D3E3
        mov [g_blit_y], bx                      ; CS:30B1  891E0600
        shl bx, 1                               ; CS:30B5  D1E3
        add bx, 28h                             ; CS:30B7  83C328
        add [g_blit_y], bx                      ; CS:30BA  011E0600
        mov ax, [1E0h]                          ; CS:30BE  A1E001
        add ax, 57h                             ; CS:30C1  055700
        mov [g_blit_sprite_id], ax              ; CS:30C4  A30800
        call gfx_thunk_blit_spr2                ; CS:30C7  E8A404
        inc word ptr [1E0h]                     ; CS:30CA  FF06E001
        and word ptr [1E0h], 3                  ; CS:30CE  8326E00103
        ret                                     ; CS:30D3  C3

CODE    ENDS
        END
