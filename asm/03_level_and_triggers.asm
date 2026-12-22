; =============================================================================
; asm/03_level_and_triggers.asm
; GODS (DOS) — Level/Map/Asset Loaders, GFX Driver Thunks, Plane-B Sel 3 & 6,
;              17 Trigger Condition Predicates, 15 Trigger Action Verbs, Doors
; Target: Borland TASM 2.0 (16-bit 8086 real mode, JUMPS /m)
; Source: game/GAME.EXE via analysis/disasm/cs_full.asm (linear = CS + 0x10000)
; Note:   CS:0x3561 is a 1-byte 0x00 alignment pad before gfx_thunk_draw_tiles
; =============================================================================
; RANGE: 0x30D4-0x434D

        .8086
        JUMPS
        INCLUDE include/driver_api.inc
        INCLUDE include/constants.inc
        INCLUDE include/structs.inc

CODE    SEGMENT PUBLIC 'CODE'
        ASSUME CS:CODE

        call ensure_backscr_and_smallfnt        ; CS:30D4  E82F04
        mov si, [146h]                          ; CS:30D7  8B364601
        xor ah, ah                              ; CS:30DB  32E4
        mov bh, ah                              ; CS:30DD  8AFC
        mov al, [37Eh]                          ; CS:30DF  A07E03
        mov bl, [37Fh]                          ; CS:30E2  8A1E7F03
        call font_draw_godfont                  ; CS:30E6  E865F1
        mov word ptr [g_blit_y], 28h            ; CS:30E9  C70606002800
        mov dl, 5                               ; CS:30EF  B205
        mov word ptr [g_blit_sprite_id], 80h    ; CS:30F1  C70608008000
loc_30F7:
        mov word ptr [g_blit_x], 28h            ; CS:30F7  C70604002800
        mov cx, 8                               ; CS:30FD  B90800
loc_3100:
        push cx                                 ; CS:3100  51
        push dx                                 ; CS:3101  52
        call gfx_thunk_blit_spr2                ; CS:3102  E86904
        pop dx                                  ; CS:3105  5A
        pop cx                                  ; CS:3106  59
        add word ptr [g_blit_x], 20h            ; CS:3107  8306040020
        inc word ptr [g_blit_sprite_id]         ; CS:310C  FF060800
        loop loc_3100                           ; CS:3110  E2EE
        add word ptr [g_blit_y], 18h            ; CS:3112  8306060018
        dec dl                                  ; CS:3117  FECA
        jnz loc_30F7                            ; CS:3119  75DC
        ret                                     ; CS:311B  C3
        call ensure_backscr_and_smallfnt        ; CS:311C  E8E703
        call loc_3418                           ; CS:311F  E8F602
        mov si, 0EB62h                          ; CS:3122  BE62EB
        mov byte ptr [389h], 52h                ; CS:3125  C606890352
        call sub_646F                           ; CS:312A  E84233
        mov si, 0EB6Eh                          ; CS:312D  BE6EEB
        mov byte ptr [389h], 72h                ; CS:3130  C606890372
        call sub_646F                           ; CS:3135  E83733
        mov byte ptr [386h], 2                  ; CS:3138  C606860302
        mov byte ptr [389h], 92h                ; CS:313D  C606890392
        mov si, 0EB7Dh                          ; CS:3142  BE7DEB
        call sub_646F                           ; CS:3145  E82733
        mov word ptr [g_blit_x], 18h            ; CS:3148  C70604001800
        mov bx, 52h                             ; CS:314E  BB5200
        xor dh, dh                              ; CS:3151  32F6
        mov dl, [385h]                          ; CS:3153  8A168503
        mov cl, 5                               ; CS:3157  B105
        shl dx, cl                              ; CS:3159  D3E2
        add bx, dx                              ; CS:315B  03DA
        mov [g_blit_y], bx                      ; CS:315D  891E0600
        mov word ptr [g_blit_sprite_id], 0A8h   ; CS:3161  C7060800A800
        call gfx_thunk_blit_spr2                ; CS:3167  E80404
        mov word ptr [g_blit_sprite_id], 0A6h   ; CS:316A  C7060800A600
        mov word ptr [g_blit_x], 118h           ; CS:3170  C70604001801
        call gfx_thunk_blit_spr2                ; CS:3176  E8F503
        call gfx_thunk_frame_sync               ; CS:3179  E82C04
        ret                                     ; CS:317C  C3

title_menu_draw:
        push ax                                 ; CS:317D  50
        inc word ptr [g_rng_state_a]            ; CS:317E  FF061E01
        cmp word ptr [g_rng_state_a], 0         ; CS:3182  833E1E0100
        jnz loc_318D                            ; CS:3187  7504
        inc word ptr [g_rng_state_b]            ; CS:3189  FF062001
loc_318D:
        pop ax                                  ; CS:318D  58
        ret                                     ; CS:318E  C3

gameover_screen_a:
        mov byte ptr [g_world_num], 0           ; CS:318F  C606420000
        cmp byte ptr [g_flag_38d], 0            ; CS:3194  803E8D0300
        jnz loc_3210                            ; CS:3199  7575
        call loc_351F                           ; CS:319B  E88103
        call loc_32B8                           ; CS:319E  E81701
        mov si, 46Eh                            ; CS:31A1  BE6E04
        mov bp, 9                               ; CS:31A4  BD0900
loc_31A7:
        cmp dh, [si]                            ; CS:31A7  3A34
        jg loc_31CF                             ; CS:31A9  7F24
        jl loc_31C0                             ; CS:31AB  7C13
        cmp dl, [si+1]                          ; CS:31AD  3A5401
        jg loc_31CF                             ; CS:31B0  7F1D
        jl loc_31C0                             ; CS:31B2  7C0C
        cmp ah, [si+2]                          ; CS:31B4  3A6402
        jg loc_31CF                             ; CS:31B7  7F16
        jl loc_31C0                             ; CS:31B9  7C05
        cmp al, [si+3]                          ; CS:31BB  3A4403
        jg loc_31CF                             ; CS:31BE  7F0F
loc_31C0:
        add si, 14h                             ; CS:31C0  83C614
        dec bp                                  ; CS:31C3  4D
        jns loc_31A7                            ; CS:31C4  79E1
        mov byte ptr [3AEh], 1                  ; CS:31C6  C606AE0301
        call loc_3211                           ; CS:31CB  E84300
        ret                                     ; CS:31CE  C3
loc_31CF:
        add si, 4                               ; CS:31CF  83C604
        sub si, 14h                             ; CS:31D2  83EE14
        call loc_329A                           ; CS:31D5  E8C200
        mov [si+10h], dh                        ; CS:31D8  887410
        mov [si+11h], dl                        ; CS:31DB  885411
        mov [si+12h], ah                        ; CS:31DE  886412
        mov [si+13h], al                        ; CS:31E1  884413
        push si                                 ; CS:31E4  56
        call ensure_backscr_and_smallfnt        ; CS:31E5  E81E03
        mov word ptr [146h], 0EBA7h             ; CS:31E8  C7064601A7EB
        mov byte ptr [37Eh], 0                  ; CS:31EE  C6067E0300
        mov byte ptr [37Fh], 8                  ; CS:31F3  C6067F0308
        call 2EB0h                              ; CS:31F8  E8B5FC
        pop si                                  ; CS:31FB  5E
        mov di, 3004h                           ; CS:31FC  BF0430
        xchg si, di                             ; CS:31FF  87F7
        push ds                                 ; CS:3201  1E
        pop es                                  ; CS:3202  07
        mov cx, 8                               ; CS:3203  B90800
        rep movsw                               ; CS:3206  F3A5
        mov byte ptr [3AEh], 1                  ; CS:3208  C606AE0301
        call loc_3211                           ; CS:320D  E80100
loc_3210:
        ret                                     ; CS:3210  C3
loc_3211:
        mov si, 526h                            ; CS:3211  BE2605
        cmp byte ptr [384h], 2                  ; CS:3214  803E840302
        jl loc_3299                             ; CS:3219  7C7E
        mov ax, [432h]                          ; CS:321B  A13204
        mov bx, [434h]                          ; CS:321E  8B1E3404
        mov cx, ax                              ; CS:3222  8BC8
        or cx, bx                               ; CS:3224  0BCB
        jz loc_322F                             ; CS:3226  7407
        xor ax, 616Fh                           ; CS:3228  356F61
        xor bx, 4368h                           ; CS:322B  81F36843
loc_322F:
        mov [si], ax                            ; CS:322F  8904
        mov [si+2], bx                          ; CS:3231  895C02
        add si, 4                               ; CS:3234  83C604
        mov ax, [432h]                          ; CS:3237  A13204
        mov bx, [434h]                          ; CS:323A  8B1E3404
        mov cx, ax                              ; CS:323E  8BC8
        or cx, bx                               ; CS:3240  0BCB
        jz loc_324B                             ; CS:3242  7407
        xor ax, 6E67h                           ; CS:3244  35676E
        xor bx, 7345h                           ; CS:3247  81F34573
loc_324B:
        mov [si], ax                            ; CS:324B  8904
        mov [si+2], bx                          ; CS:324D  895C02
        add si, 4                               ; CS:3250  83C604
        mov ax, [436h]                          ; CS:3253  A13604
        mov bx, [438h]                          ; CS:3256  8B1E3804
        mov cx, ax                              ; CS:325A  8BC8
        or cx, bx                               ; CS:325C  0BCB
        jz loc_3267                             ; CS:325E  7407
        xor ax, 654Dh                           ; CS:3260  354D65
        xor bx, 696Eh                           ; CS:3263  81F36E69
loc_3267:
        mov [si], ax                            ; CS:3267  8904
        mov [si+2], bx                          ; CS:3269  895C02
        add si, 4                               ; CS:326C  83C604
        mov ax, [43Ah]                          ; CS:326F  A13A04
        mov bx, [43Ch]                          ; CS:3272  8B1E3C04
        mov cx, ax                              ; CS:3276  8BC8
        or cx, bx                               ; CS:3278  0BCB
        jz loc_3283                             ; CS:327A  7407
        xor ax, 6F6Eh                           ; CS:327C  356E6F
        xor bx, 656Ch                           ; CS:327F  81F36C65
loc_3283:
        mov [si], ax                            ; CS:3283  8904
        mov [si+2], bx                          ; CS:3285  895C02
        add si, 4                               ; CS:3288  83C604
        mov dx, 0EA7Fh                          ; CS:328B  BA7FEA
        mov bx, 45Eh                            ; CS:328E  BB5E04
        push ds                                 ; CS:3291  1E
        pop es                                  ; CS:3292  07
        mov cx, 0D8h                            ; CS:3293  B9D800
        call 27E5h                              ; CS:3296  E84CF5
loc_3299:
        ret                                     ; CS:3299  C3
loc_329A:
        push ds                                 ; CS:329A  1E
        pop es                                  ; CS:329B  07
        mov bp, si                              ; CS:329C  8BEE
        mov di, 512h                            ; CS:329E  BF1205
loc_32A1:
        cmp di, bp                              ; CS:32A1  3BFD
        jnz loc_32A8                            ; CS:32A3  7503
        jmp loc_3210                            ; CS:32A5  E968FF
loc_32A8:
        lea si, [di-14h]                        ; CS:32A8  8D75EC
        mov cx, 0Ah                             ; CS:32AB  B90A00
        rep movsw                               ; CS:32AE  F3A5
        sub si, 14h                             ; CS:32B0  83EE14
        sub di, 28h                             ; CS:32B3  83EF28
        jmp short loc_32A1                      ; CS:32B6  EBE9
loc_32B8:
        mov ax, [g_score_bcd0]                  ; CS:32B8  A1B503
        mov dx, [3B7h]                          ; CS:32BB  8B16B703
        ret                                     ; CS:32BF  C3

gameover_screen_b:
        call loc_351F                           ; CS:32C0  E85C02
        call ensure_backscr_and_smallfnt        ; CS:32C3  E84002
        mov si, 0EB89h                          ; CS:32C6  BE89EB
        mov ax, 40h                             ; CS:32C9  B84000
        mov bx, 8                               ; CS:32CC  BB0800
        call font_draw_godfont                  ; CS:32CF  E87CEF
        call loc_337C                           ; CS:32D2  E8A700
        call loc_32FE                           ; CS:32D5  E82600
        call gfx_thunk_frame_sync               ; CS:32D8  E8CD02
        call gfx_thunk_copy_vis                 ; CS:32DB  E8C402
        mov si, 86h                             ; CS:32DE  BE8600
        mov ax, 1                               ; CS:32E1  B80100
        call gfx_thunk_pal_fade_in              ; CS:32E4  E8AF02
        call 24F0h                              ; CS:32E7  E806F2
        mov ax, 1F4h                            ; CS:32EA  B8F401
        call 255Dh                              ; CS:32ED  E86DF2
        jnc loc_32F7                            ; CS:32F0  7305
        mov byte ptr [3D7h], 0                  ; CS:32F2  C606D70300
loc_32F7:
        mov ax, 2                               ; CS:32F7  B80200
        call gfx_thunk_pal_fade_out             ; CS:32FA  E8A002
        ret                                     ; CS:32FD  C3
loc_32FE:
        mov si, 432h                            ; CS:32FE  BE3204
        mov cx, 3                               ; CS:3301  B90300
        mov word ptr [g_blit_x], 0Ah            ; CS:3304  C70604000A00
        mov word ptr [g_blit_y], 0BEh           ; CS:330A  C7060600BE00
        mov word ptr [ss:ss_param_40a], 0C8h    ; CS:3310  36C7060A04C800
        mov dl, 32h                             ; CS:3317  B232
loc_3319:
        mov [0EBC1h], dl                        ; CS:3319  8816C1EB
        cmp byte ptr [si], 0                    ; CS:331D  803C00
        jz loc_334A                             ; CS:3320  7428
        mov al, [si]                            ; CS:3322  8A04
        add al, 60h                             ; CS:3324  0460
        mov [0EBC4h], al                        ; CS:3326  A2C4EB
        mov al, [si+1]                          ; CS:3329  8A4401
        add al, 60h                             ; CS:332C  0460
        mov [0EBC5h], al                        ; CS:332E  A2C5EB
        mov al, [si+2]                          ; CS:3331  8A4402
        add al, 60h                             ; CS:3334  0460
        mov [0EBC6h], al                        ; CS:3336  A2C6EB
        mov byte ptr [0EBC7h], 0                ; CS:3339  C606C7EB00
        push si                                 ; CS:333E  56
        push dx                                 ; CS:333F  52
        push cx                                 ; CS:3340  51
        mov si, 0EBBCh                          ; CS:3341  BEBCEB
        call loc_3358                           ; CS:3344  E81100
        pop cx                                  ; CS:3347  59
        pop dx                                  ; CS:3348  5A
        pop si                                  ; CS:3349  5E
loc_334A:
        add dl, 1                               ; CS:334A  80C201
        add si, 4                               ; CS:334D  83C604
        add word ptr [g_blit_x], 64h            ; CS:3350  8306040064
        loop loc_3319                           ; CS:3355  E2C2
        ret                                     ; CS:3357  C3
loc_3358:
        push word ptr [g_blit_x]                ; CS:3358  FF360400
        push si                                 ; CS:335C  56
loc_335D:
        lodsb                                   ; CS:335D  AC
        cmp al, 0                               ; CS:335E  3C00
        jz loc_3376                             ; CS:3360  7414
        cbw                                     ; CS:3362  98
        add ax, [g_smallfnt_base_idx]           ; CS:3363  03063801
        mov [g_blit_sprite_id], ax              ; CS:3367  A30800
        push si                                 ; CS:336A  56
        call gfx_thunk_blit_spr2                ; CS:336B  E80002
        pop si                                  ; CS:336E  5E
        add word ptr [g_blit_x], 8              ; CS:336F  8306040008
        jmp short loc_335D                      ; CS:3374  EBE7
loc_3376:
        pop si                                  ; CS:3376  5E
        pop word ptr [g_blit_x]                 ; CS:3377  8F060400
        ret                                     ; CS:337B  C3
loc_337C:
        mov bx, 28h                             ; CS:337C  BB2800
        mov si, 45Eh                            ; CS:337F  BE5E04
        mov cx, 0Ah                             ; CS:3382  B90A00
loc_3385:
        mov ax, 14h                             ; CS:3385  B81400
        call loc_33EA                           ; CS:3388  E85F00
        add ax, 28h                             ; CS:338B  052800
        call loc_3397                           ; CS:338E  E80600
        add bx, 0Dh                             ; CS:3391  83C30D
        loop loc_3385                           ; CS:3394  E2EF
        ret                                     ; CS:3396  C3
loc_3397:
        push ax                                 ; CS:3397  50
        push bx                                 ; CS:3398  53
        push cx                                 ; CS:3399  51
        push si                                 ; CS:339A  56
        mov cx, 4                               ; CS:339B  B90400
loc_339E:
        mov dx, ax                              ; CS:339E  8BD0
        xor ah, ah                              ; CS:33A0  32E4
        lodsb                                   ; CS:33A2  AC
        push ax                                 ; CS:33A3  50
        shr al, 1                               ; CS:33A4  D0E8
        shr al, 1                               ; CS:33A6  D0E8
        shr al, 1                               ; CS:33A8  D0E8
        shr al, 1                               ; CS:33AA  D0E8
        call loc_33C1                           ; CS:33AC  E81200
        pop ax                                  ; CS:33AF  58
        and al, 0Fh                             ; CS:33B0  240F
        call loc_33C1                           ; CS:33B2  E80C00
        mov ax, dx                              ; CS:33B5  8BC2
        loop loc_339E                           ; CS:33B7  E2E5
        pop si                                  ; CS:33B9  5E
        pop cx                                  ; CS:33BA  59
        pop bx                                  ; CS:33BB  5B
        pop ax                                  ; CS:33BC  58
        add si, 4                               ; CS:33BD  83C604
        ret                                     ; CS:33C0  C3
loc_33C1:
        cbw                                     ; CS:33C1  98
        add ax, [g_smallfnt_base_idx]           ; CS:33C2  03063801
        mov [g_blit_sprite_id], ax              ; CS:33C6  A30800
        mov [g_blit_x], dx                      ; CS:33C9  89160400
        mov [g_blit_y], bx                      ; CS:33CD  891E0600
        push ax                                 ; CS:33D1  50
        push bx                                 ; CS:33D2  53
        push cx                                 ; CS:33D3  51
        push dx                                 ; CS:33D4  52
        push bp                                 ; CS:33D5  55
        push si                                 ; CS:33D6  56
        push di                                 ; CS:33D7  57
        push es                                 ; CS:33D8  06
        push ds                                 ; CS:33D9  1E
        call gfx_thunk_blit_spr2                ; CS:33DA  E89101
        pop ds                                  ; CS:33DD  1F
        pop es                                  ; CS:33DE  07
        pop di                                  ; CS:33DF  5F
        pop si                                  ; CS:33E0  5E
        pop bp                                  ; CS:33E1  5D
        pop dx                                  ; CS:33E2  5A
        pop cx                                  ; CS:33E3  59
        pop bx                                  ; CS:33E4  5B
        pop ax                                  ; CS:33E5  58
        add dx, 0Ah                             ; CS:33E6  83C20A
        ret                                     ; CS:33E9  C3
loc_33EA:
        push cx                                 ; CS:33EA  51
        mov cx, 10h                             ; CS:33EB  B91000
        mov dx, ax                              ; CS:33EE  8BD0
loc_33F0:
        xor ah, ah                              ; CS:33F0  32E4
        lodsb                                   ; CS:33F2  AC
        cmp al, 0                               ; CS:33F3  3C00
        jz loc_3414                             ; CS:33F5  741D
        cmp al, 1Bh                             ; CS:33F7  3C1B
        jl loc_340C                             ; CS:33F9  7C11
        jz loc_3410                             ; CS:33FB  7413
        cmp al, 1Ch                             ; CS:33FD  3C1C
        jz loc_3414                             ; CS:33FF  7413
        sub al, 1Dh                             ; CS:3401  2C1D
loc_3403:
        call loc_33C1                           ; CS:3403  E8BBFF
        loop loc_33F0                           ; CS:3406  E2E8
        pop cx                                  ; CS:3408  59
        mov ax, dx                              ; CS:3409  8BC2
        ret                                     ; CS:340B  C3
loc_340C:
        add al, 40h                             ; CS:340C  0440
        jmp short loc_3403                      ; CS:340E  EBF3
loc_3410:
        mov al, 2Eh                             ; CS:3410  B02E
        jmp short loc_3403                      ; CS:3412  EBEF
loc_3414:
        mov al, 20h                             ; CS:3414  B020
        jmp short loc_3403                      ; CS:3416  EBEB
loc_3418:
        mov ax, 7Bh                             ; CS:3418  B87B00
        add ax, [g_smallfnt_base_idx]           ; CS:341B  03063801
        mov [g_blit_sprite_id], ax              ; CS:341F  A30800
        mov word ptr [g_blit_x], 40h            ; CS:3422  C70604004000
        mov word ptr [g_blit_y], 5              ; CS:3428  C70606000500
        mov cx, 6                               ; CS:342E  B90600
loc_3431:
        push cx                                 ; CS:3431  51
        call gfx_thunk_blit_spr1                ; CS:3432  E83401
        pop cx                                  ; CS:3435  59
        add word ptr [g_blit_x], 20h            ; CS:3436  8306040020
        inc word ptr [g_blit_sprite_id]         ; CS:343B  FF060800
        loop loc_3431                           ; CS:343F  E2F0
        call gfx_thunk_blit_spr2                ; CS:3441  E82A01
        ret                                     ; CS:3444  C3

hiscores_load_or_init:
        cmp byte ptr [390h], 0                  ; CS:3445  803E900300
        jz loc_344F                             ; CS:344A  7403
        jmp loc_34D4                            ; CS:344C  E98500
loc_344F:
        call ensure_backscr_and_smallfnt        ; CS:344F  E8B400
        mov byte ptr [390h], 1                  ; CS:3452  C606900301
        mov dx, 0EA7Fh                          ; CS:3457  BA7FEA
        mov bx, ds                              ; CS:345A  8CDB
        mov es, bx                              ; CS:345C  8EC3
        mov bx, 45Eh                            ; CS:345E  BB5E04
        mov cx, 0D8h                            ; CS:3461  B9D800
        call 27D1h                              ; CS:3464  E86AF3
        mov si, 526h                            ; CS:3467  BE2605
        lodsw                                   ; CS:346A  AD
        mov bx, [si]                            ; CS:346B  8B1C
        add si, 2                               ; CS:346D  83C602
        mov dx, bx                              ; CS:3470  8BD3
        or dx, ax                               ; CS:3472  0BD0
        jz loc_347D                             ; CS:3474  7407
        xor ax, 616Fh                           ; CS:3476  356F61
        xor bx, 4368h                           ; CS:3479  81F36843
loc_347D:
        mov [432h], ax                          ; CS:347D  A33204
        mov [434h], bx                          ; CS:3480  891E3404
        lodsw                                   ; CS:3484  AD
        mov bx, [si]                            ; CS:3485  8B1C
        add si, 2                               ; CS:3487  83C602
        mov dx, bx                              ; CS:348A  8BD3
        or dx, ax                               ; CS:348C  0BD0
        jz loc_3497                             ; CS:348E  7407
        xor ax, 6E67h                           ; CS:3490  35676E
        xor bx, 7345h                           ; CS:3493  81F34573
loc_3497:
        mov [432h], ax                          ; CS:3497  A33204
        mov [434h], bx                          ; CS:349A  891E3404
        lodsw                                   ; CS:349E  AD
        mov bx, [si]                            ; CS:349F  8B1C
        add si, 2                               ; CS:34A1  83C602
        mov dx, bx                              ; CS:34A4  8BD3
        or dx, ax                               ; CS:34A6  0BD0
        jz loc_34B1                             ; CS:34A8  7407
        xor ax, 654Dh                           ; CS:34AA  354D65
        xor bx, 696Eh                           ; CS:34AD  81F36E69
loc_34B1:
        mov [436h], ax                          ; CS:34B1  A33604
        mov [438h], bx                          ; CS:34B4  891E3804
        lodsw                                   ; CS:34B8  AD
        mov bx, [si]                            ; CS:34B9  8B1C
        add si, 2                               ; CS:34BB  83C602
        mov dx, bx                              ; CS:34BE  8BD3
        or dx, ax                               ; CS:34C0  0BD0
        jz loc_34CB                             ; CS:34C2  7407
        xor ax, 6F6Eh                           ; CS:34C4  356E6F
        xor bx, 656Ch                           ; CS:34C7  81F36C65
loc_34CB:
        mov [43Ah], ax                          ; CS:34CB  A33A04
        mov [43Ch], bx                          ; CS:34CE  891E3C04
        xor ax, ax                              ; CS:34D2  33C0
loc_34D4:
        ret                                     ; CS:34D4  C3

backscr_load_once:
        cmp byte ptr [g_backscr_loaded], 0      ; CS:34D5  803E870300
        jnz loc_3505                            ; CS:34DA  7529
        push es                                 ; CS:34DC  06
        mov ax, 251Bh                           ; CS:34DD  B81B25
        mov es, ax                              ; CS:34E0  8EC0
        xor bx, bx                              ; CS:34E2  33DB
        mov dx, 0EA8Ch                          ; CS:34E4  BA8CEA
        mov cx, 7D22h                           ; CS:34E7  B9227D
        call io_load_dcl_asset                  ; CS:34EA  E891F0
        push ds                                 ; CS:34ED  1E
        push es                                 ; CS:34EE  06
        pop ds                                  ; CS:34EF  1F
        mov di, 0                               ; CS:34F0  BF0000
        mov si, 22h                             ; CS:34F3  BE2200
        mov ax, 0A44Ch                          ; CS:34F6  B84CA4
        mov es, ax                              ; CS:34F9  8EC0
        call gfx_thunk_st_to_ega                ; CS:34FB  E87500
        pop ds                                  ; CS:34FE  1F
        pop es                                  ; CS:34FF  07
        mov byte ptr [g_backscr_loaded], 1      ; CS:3500  C606870301
loc_3505:
        ret                                     ; CS:3505  C3

; -----------------------------------------------------------------------------
; ensure_backscr_and_smallfnt  (CS:0x3506-0x3560)
; Refreshes PBACKSCR.PI1 into video memory (exp 4) and one-shot loads the
; `smallfnt` sprite atlas group via graphics export 22 (sets latch DS:0x38A=3).
; Ref: docs/drivers-and-memory.md [STATIC]
; -----------------------------------------------------------------------------
ensure_backscr_and_smallfnt:
        call backscr_load_once                  ; CS:3506  E8CCFF
        push ds                                 ; CS:3509  1E
        mov ax, [g_vram_page_seg]               ; CS:350A  A10000
        mov es, ax                              ; CS:350D  8EC0
        mov ax, 0A44Ch                          ; CS:350F  B84CA4
        mov ds, ax                              ; CS:3512  8ED8
        mov si, 0                               ; CS:3514  BE0000
        mov di, 0                               ; CS:3517  BF0000
        call gfx_thunk_copy_vram                ; CS:351A  E85D00
        pop ds                                  ; CS:351D  1F
        ret                                     ; CS:351E  C3
loc_351F:
        cmp byte ptr [g_sprite_overlay_latch], 3 ; CS:351F  803E8A0303
        jz loc_3560                             ; CS:3524  743A
        mov ax, [g_atlas_desc_ptr]              ; CS:3526  A13401
        sub ax, 1E00h                           ; CS:3529  2D001E
        mov cl, 3                               ; CS:352C  B103
        shr ax, cl                              ; CS:352E  D3E8
        mov [g_smallfnt_base_idx], ax           ; CS:3530  A33801
        mov byte ptr [ss:ss_atlas_mode_flag], 0FFh ; CS:3533  36C6061404FF
        mov ax, [g_atlas_desc_ptr]              ; CS:3539  A13401
        push ax                                 ; CS:353C  50
        mov ax, [g_atlas_arg1]                  ; CS:353D  A13201
        push ax                                 ; CS:3540  50
        mov ax, [g_atlas_arg0]                  ; CS:3541  A13001
        push ax                                 ; CS:3544  50
        mov ax, 43Eh                            ; CS:3545  B83E04
        push ax                                 ; CS:3548  50
        mov ax, 0EA75h                          ; CS:3549  B875EA
        push ax                                 ; CS:354C  50
        mov bp, sp                              ; CS:354D  8BEC
        call gfx_load_atlas_thunk               ; CS:354F  E8F0ED
        add sp, 0Ah                             ; CS:3552  83C40A
        mov word ptr [g_level_pal_buf], 0       ; CS:3555  C7063E040000
        mov byte ptr [g_sprite_overlay_latch], 3 ; CS:355B  C6068A0303
loc_3560:
        ret                                     ; CS:3560  C3
        db 0                                    ; CS:3561  00  | alignment pad

; -----------------------------------------------------------------------------
; GFX Driver Thunks  (CS:0x3562-0x35B6)  [pad byte 0x00 at CS:0x3561]
; Shared `mov bp, <slot> / call far [bp+0]` trampolines into SS:0x5252..0x528E
; (VGA exports 0..5, 6..9, 11, 13..15).
; Ref: docs/drivers-and-memory.md [PROVEN]
; -----------------------------------------------------------------------------
gfx_thunk_draw_tiles:
        mov bp, 5252h                           ; CS:3562  BD5252  | slot GFX_DRAW_TILES
loc_3565:
        call dword ptr [bp+0]                   ; CS:3565  FF5E00
        ret                                     ; CS:3568  C3

gfx_thunk_blit_spr1:
        mov bp, 5256h                           ; CS:3569  BD5652  | slot GFX_BLIT_SPRITE_1
        jmp short loc_3565                      ; CS:356C  EBF7

gfx_thunk_blit_spr2:
        mov bp, 525Ah                           ; CS:356E  BD5A52  | slot GFX_BLIT_SPRITE_2
        jmp short loc_3565                      ; CS:3571  EBF2

gfx_thunk_st_to_ega:
        mov bp, 525Eh                           ; CS:3573  BD5E52  | slot GFX_ST_TO_EGA_PLANAR
loc_3576:
        call dword ptr [bp+0]                   ; CS:3576  FF5E00
        ret                                     ; CS:3579  C3

gfx_thunk_copy_vram:
        mov bp, 5262h                           ; CS:357A  BD6252  | slot GFX_COPY_VRAM_PAGE
        jmp short loc_3576                      ; CS:357D  EBF7

gfx_thunk_wait_retrace_end:
        push bp                                 ; CS:357F  55
        mov bp, 5266h                           ; CS:3580  BD6652  | slot GFX_WAIT_RETRACE_END
        call dword ptr [bp+0]                   ; CS:3583  FF5E00
        pop bp                                  ; CS:3586  5D
        ret                                     ; CS:3587  C3

gfx_thunk_pal_blank_alt:
        mov bp, 526Eh                           ; CS:3588  BD6E52  | slot GFX_PALETTE_BLANK
        jmp short loc_3576                      ; CS:358B  EBE9

gfx_thunk_pal_blank:
        push bp                                 ; CS:358D  55
        mov bp, 526Ah                           ; CS:358E  BD6A52  | slot GFX_WAIT_RETRACE_START
loc_3591:
        call dword ptr [bp+0]                   ; CS:3591  FF5E00
        pop bp                                  ; CS:3594  5D
        ret                                     ; CS:3595  C3

gfx_thunk_pal_fade_in:
        mov bp, 5276h                           ; CS:3596  BD7652  | slot GFX_PALETTE_FADE_IN
loc_3599:
        call dword ptr [bp+0]                   ; CS:3599  FF5E00
        ret                                     ; CS:359C  C3

gfx_thunk_pal_fade_out:
        mov bp, 5272h                           ; CS:359D  BD7252  | slot GFX_PALETTE_FADE_OUT
        jmp short loc_3599                      ; CS:35A0  EBF7

gfx_thunk_copy_vis:
        push bp                                 ; CS:35A2  55
        mov bp, 527Eh                           ; CS:35A3  BD7E52  | slot GFX_COPY_VISIBLE_PAGE
        jmp short loc_3591                      ; CS:35A6  EBE9

gfx_thunk_frame_sync:
        mov bp, 5286h                           ; CS:35A8  BD8652  | slot GFX_FRAME_SYNC
        jmp short loc_3599                      ; CS:35AB  EBEC

gfx_thunk_frame_flip:
        mov bp, 528Ah                           ; CS:35AD  BD8A52  | slot GFX_FRAME_FLIP_SCROLL
        jmp short loc_3599                      ; CS:35B0  EBE7

gfx_thunk_clear_page:
        mov bp, 528Eh                           ; CS:35B2  BD8E52  | slot GFX_CLEAR_PAGE
        jmp short loc_3599                      ; CS:35B5  EBE2
        push ds                                 ; CS:35B7  1E
        pop es                                  ; CS:35B8  07
        mov si, 0E2B6h                          ; CS:35B9  BEB6E2
        mov di, 2F76h                           ; CS:35BC  BF762F
        mov cx, 0Bh                             ; CS:35BF  B90B00
loc_35C2:
        mov ax, [si+0Ch]                        ; CS:35C2  8B440C
        stosw                                   ; CS:35C5  AB
        mov ax, [si+1Eh]                        ; CS:35C6  8B441E
        stosw                                   ; CS:35C9  AB
        add si, 50h                             ; CS:35CA  83C650
        loop loc_35C2                           ; CS:35CD  E2F3
        ret                                     ; CS:35CF  C3
loc_35D0:
        push ds                                 ; CS:35D0  1E
        pop es                                  ; CS:35D1  07
        mov di, 0E2B6h                          ; CS:35D2  BFB6E2
        mov si, 2F76h                           ; CS:35D5  BE762F
        mov cx, 0Bh                             ; CS:35D8  B90B00
loc_35DB:
        lodsw                                   ; CS:35DB  AD
        mov [di+0Ch], ax                        ; CS:35DC  89450C
        lodsw                                   ; CS:35DF  AD
        mov [di+1Eh], ax                        ; CS:35E0  89451E
        add di, 50h                             ; CS:35E3  83C750
        loop loc_35DB                           ; CS:35E6  E2F3
        ret                                     ; CS:35E8  C3
        push si                                 ; CS:35E9  56
        cmp byte ptr [g_sublevel], 0            ; CS:35EA  803E430000
        jnz loc_35F9                            ; CS:35EF  7508
        call load_pweapons_file                 ; CS:35F1  E87900
        pop si                                  ; CS:35F4  5E
        push si                                 ; CS:35F5  56
        call load_pobjects_file                 ; CS:35F6  E80200
loc_35F9:
        pop si                                  ; CS:35F9  5E
        ret                                     ; CS:35FA  C3

; -----------------------------------------------------------------------------
; load_pobjects_file / load_pweapons_file / load_map_file  (CS:0x35FB-0x379A)
; Level asset loaders invoked from level_load_all (CS:0x2A37): POBJECTS.00?,
; PWEAPONS.00? (sublevel-A refresh), and PLEV<N><X>.MAP (21,824 B bulk + objs).
; Ref: docs/map-format-and-filenames.md [PROVEN]
; -----------------------------------------------------------------------------
load_pobjects_file:
        add si, 16h                             ; CS:35FB  83C616
        mov dx, si                              ; CS:35FE  8BD6
        mov ax, 251Bh                           ; CS:3600  B81B25
        mov es, ax                              ; CS:3603  8EC0
        xor bx, bx                              ; CS:3605  33DB
        call io_load_dcl_asset                  ; CS:3607  E874EF
        mov bx, 1FC6h                           ; CS:360A  BBC61F
        push ds                                 ; CS:360D  1E
        mov ax, 251Bh                           ; CS:360E  B81B25
        mov ds, ax                              ; CS:3611  8ED8
        pop es                                  ; CS:3613  07
        push es                                 ; CS:3614  06
        mov si, 0                               ; CS:3615  BE0000
        mov di, 2A4Eh                           ; CS:3618  BF4E2A
        mov cx, 84h                             ; CS:361B  B98400
        xor dx, dx                              ; CS:361E  33D2
loc_3620:
        movsw                                   ; CS:3620  A5
        movsw                                   ; CS:3621  A5
        movsw                                   ; CS:3622  A5
        movsw                                   ; CS:3623  A5
        mov [es:di], dx                         ; CS:3624  268915
        inc di                                  ; CS:3627  47
        inc di                                  ; CS:3628  47
        mov bp, bx                              ; CS:3629  8BEB
        push cx                                 ; CS:362B  51
        push di                                 ; CS:362C  57
        push si                                 ; CS:362D  56
        xor cx, cx                              ; CS:362E  33C9
        mov di, bx                              ; CS:3630  8BFB
loc_3632:
        inc cx                                  ; CS:3632  41
        lodsb                                   ; CS:3633  AC
        stosb                                   ; CS:3634  AA
        cmp al, 0                               ; CS:3635  3C00
        jnz loc_3632                            ; CS:3637  75F9
        pop si                                  ; CS:3639  5E
        add si, 10h                             ; CS:363A  83C610
        push si                                 ; CS:363D  56
loc_363E:
        inc cx                                  ; CS:363E  41
        lodsb                                   ; CS:363F  AC
        stosb                                   ; CS:3640  AA
        cmp al, 0                               ; CS:3641  3C00
        jnz loc_363E                            ; CS:3643  75F9
        pop si                                  ; CS:3645  5E
        cmp cx, 2                               ; CS:3646  83F902
        mov bx, di                              ; CS:3649  8BDF
        pop di                                  ; CS:364B  5F
        pop cx                                  ; CS:364C  59
        jg loc_3658                             ; CS:364D  7F09
        sub bx, 2                               ; CS:364F  83EB02
        mov word ptr [es:di-2], 0FFFFh          ; CS:3652  26C745FEFFFF
loc_3658:
        add si, 18h                             ; CS:3658  83C618
        mov ax, bx                              ; CS:365B  8BC3
        sub ax, bp                              ; CS:365D  2BC5
        add dx, ax                              ; CS:365F  03D0
        loop loc_3620                           ; CS:3661  E2BD
        pop ds                                  ; CS:3663  1F
        mov [14Ah], bx                          ; CS:3664  891E4A01
        mov [14Ch], bx                          ; CS:3668  891E4C01
        ret                                     ; CS:366C  C3

load_pweapons_file:
        push ds                                 ; CS:366D  1E
        pop es                                  ; CS:366E  07
        add si, 22h                             ; CS:366F  83C622
        mov dx, si                              ; CS:3672  8BD6
        mov bx, 0E2B6h                          ; CS:3674  BBB6E2
        mov cx, 0Bh                             ; CS:3677  B90B00
        mov si, 0E2BEh                          ; CS:367A  BEBEE2
loc_367D:
        lodsw                                   ; CS:367D  AD
        push ax                                 ; CS:367E  50
        add si, 4Eh                             ; CS:367F  83C64E
        loop loc_367D                           ; CS:3682  E2F9
        push si                                 ; CS:3684  56
        call io_load_dcl_asset                  ; CS:3685  E8F6EE
        pop si                                  ; CS:3688  5E
        mov cx, 0Bh                             ; CS:3689  B90B00
loc_368C:
        sub si, 50h                             ; CS:368C  83EE50
        pop ax                                  ; CS:368F  58
        xchg al, ah                             ; CS:3690  86C4
        mov [si], ax                            ; CS:3692  8904
        loop loc_368C                           ; CS:3694  E2F6
        mov bx, 0Bh                             ; CS:3696  BB0B00
        mov si, 0E2B6h                          ; CS:3699  BEB6E2
loc_369C:
        mov cx, 10h                             ; CS:369C  B91000
loc_369F:
        lodsw                                   ; CS:369F  AD
        xchg al, ah                             ; CS:36A0  86C4
        mov [si-2], ax                          ; CS:36A2  8944FE
        loop loc_369F                           ; CS:36A5  E2F8
        add si, 30h                             ; CS:36A7  83C630
        dec bx                                  ; CS:36AA  4B
        jnz loc_369C                            ; CS:36AB  75EF
        call loc_35D0                           ; CS:36AD  E820FF
        ret                                     ; CS:36B0  C3
        mov bx, [es:14Ch]                       ; CS:36B1  268B1E4C01
        mov dx, si                              ; CS:36B6  8BD6
        add dx, 50h                             ; CS:36B8  83C250
        mov cx, 28h                             ; CS:36BB  B92800
        mov bp, bx                              ; CS:36BE  8BEB
        sub bp, 1FC6h                           ; CS:36C0  81EDC61F
loc_36C4:
        lodsw                                   ; CS:36C4  AD
        xchg al, ah                             ; CS:36C5  86C4
        mov [es:di], ax                         ; CS:36C7  268905
        cmp ax, 0                               ; CS:36CA  3D0000
        js loc_36EA                             ; CS:36CD  781B
        mov [es:di+50h], bp                     ; CS:36CF  26896D50
        push si                                 ; CS:36D3  56
        push di                                 ; CS:36D4  57
        mov di, bx                              ; CS:36D5  8BFB
        mov si, dx                              ; CS:36D7  8BF2
        cmp byte ptr [si], 0                    ; CS:36D9  803C00
        jz loc_36E8                             ; CS:36DC  740A
loc_36DE:
        inc bp                                  ; CS:36DE  45
        movsb                                   ; CS:36DF  A4
        cmp byte ptr [si-1], 0                  ; CS:36E0  807CFF00
        jnz loc_36DE                            ; CS:36E4  75F8
        mov bx, di                              ; CS:36E6  8BDF
loc_36E8:
        pop di                                  ; CS:36E8  5F
        pop si                                  ; CS:36E9  5E
loc_36EA:
        add dx, 28h                             ; CS:36EA  83C228
        add di, 2                               ; CS:36ED  83C702
        loop loc_36C4                           ; CS:36F0  E2D2
        mov [es:14Ah], bx                       ; CS:36F2  26891E4A01
        ret                                     ; CS:36F7  C3

load_map_file:
        mov dx, [15Eh]                          ; CS:36F8  8B165E01
        mov bx, 251Bh                           ; CS:36FC  BB1B25
        mov es, bx                              ; CS:36FF  8EC3
        xor bx, bx                              ; CS:3701  33DB
        mov cx, 7D00h                           ; CS:3703  B9007D
        call io_load_dcl_asset                  ; CS:3706  E875EE
        mov bx, 251Bh                           ; CS:3709  BB1B25
        push ds                                 ; CS:370C  1E
        push ds                                 ; CS:370D  1E
        pop es                                  ; CS:370E  07
        mov ds, bx                              ; CS:370F  8EDB
        mov si, 0                               ; CS:3711  BE0000
        lodsw                                   ; CS:3714  AD
        xchg al, ah                             ; CS:3715  86C4
        add si, 2                               ; CS:3717  83C602
        shl ax, 1                               ; CS:371A  D1E0
        add si, ax                              ; CS:371C  03F0
        mov di, 3004h                           ; CS:371E  BF0430
        mov cx, 2000h                           ; CS:3721  B90020
        rep movsw                               ; CS:3724  F3A5
        call loc_373E                           ; CS:3726  E81500
        call loc_374B                           ; CS:3729  E81F00
        call loc_3731                           ; CS:372C  E80200
        pop ds                                  ; CS:372F  1F
        ret                                     ; CS:3730  C3
loc_3731:
        mov di, 7004h                           ; CS:3731  BF0470
        mov cx, 4B0h                            ; CS:3734  B9B004
loc_3737:
        lodsw                                   ; CS:3737  AD
        xchg al, ah                             ; CS:3738  86C4
        stosw                                   ; CS:373A  AB
        loop loc_3737                           ; CS:373B  E2FA
        ret                                     ; CS:373D  C3
loc_373E:
        mov di, 7964h                           ; CS:373E  BF6479
        mov cx, 258h                            ; CS:3741  B95802
loc_3744:
        lodsw                                   ; CS:3744  AD
        xchg al, ah                             ; CS:3745  86C4
        stosw                                   ; CS:3747  AB
        loop loc_3744                           ; CS:3748  E2FA
        ret                                     ; CS:374A  C3
loc_374B:
        mov bx, 0AC00h                          ; CS:374B  BB00AC
        mov cx, 28h                             ; CS:374E  B92800
        mov dx, [es:14Ah]                       ; CS:3751  268B164A01
        sub dx, 1FC6h                           ; CS:3756  81EAC61F
        mov bp, si                              ; CS:375A  8BEE
loc_375C:
        mov [es:bx], dx                         ; CS:375C  268917
        inc bx                                  ; CS:375F  43
        inc bx                                  ; CS:3760  43
        lodsw                                   ; CS:3761  AD
        lodsw                                   ; CS:3762  AD
        push si                                 ; CS:3763  56
        xchg al, ah                             ; CS:3764  86C4
        cmp ax, 0                               ; CS:3766  3D0000
        jns loc_3773                            ; CS:3769  7908
loc_376B:
        mov word ptr [es:bx-2], 0FFFFh          ; CS:376B  26C747FEFFFF
        jmp short loc_3791                      ; CS:3771  EB1E
loc_3773:
        jz loc_376B                             ; CS:3773  74F6
        mov si, ax                              ; CS:3775  8BF0
        add si, bp                              ; CS:3777  03F5
        cmp byte ptr [si], 0                    ; CS:3779  803C00
        jz loc_376B                             ; CS:377C  74ED
        push di                                 ; CS:377E  57
        mov di, [es:14Ah]                       ; CS:377F  268B3E4A01
loc_3784:
        inc dx                                  ; CS:3784  42
        lodsb                                   ; CS:3785  AC
        stosb                                   ; CS:3786  AA
        cmp al, 0                               ; CS:3787  3C00
        jnz loc_3784                            ; CS:3789  75F9
        mov [es:14Ah], di                       ; CS:378B  26893E4A01
        pop di                                  ; CS:3790  5F
loc_3791:
        pop si                                  ; CS:3791  5E
        loop loc_375C                           ; CS:3792  E2C8
        mov si, bp                              ; CS:3794  8BF5
        add si, 730h                            ; CS:3796  81C63007
        ret                                     ; CS:379A  C3

tile_pos_to_planea_ptr:
        mov di, 3004h                           ; CS:379B  BF0430
        sar ax, 1                               ; CS:379E  D1F8
        sar ax, 1                               ; CS:37A0  D1F8
        sar ax, 1                               ; CS:37A2  D1F8
        sar ax, 1                               ; CS:37A4  D1F8
        sar ax, 1                               ; CS:37A6  D1F8
        shl bx, 1                               ; CS:37A8  D1E3
        shl bx, 1                               ; CS:37AA  D1E3
        shl bx, 1                               ; CS:37AC  D1E3
        add di, bx                              ; CS:37AE  03FB
        add di, ax                              ; CS:37B0  03F8
        ret                                     ; CS:37B2  C3
        mov di, 5004h                           ; CS:37B3  BF0450
        sar ax, 1                               ; CS:37B6  D1F8
        sar ax, 1                               ; CS:37B8  D1F8
        sar ax, 1                               ; CS:37BA  D1F8
        sar ax, 1                               ; CS:37BC  D1F8
        sar ax, 1                               ; CS:37BE  D1F8
        shl bx, 1                               ; CS:37C0  D1E3
        shl bx, 1                               ; CS:37C2  D1E3
        shl bx, 1                               ; CS:37C4  D1E3
        add di, bx                              ; CS:37C6  03FB
        add di, ax                              ; CS:37C8  03F8
        ret                                     ; CS:37CA  C3
        mov si, 5004h                           ; CS:37CB  BE0450
        sar ax, 1                               ; CS:37CE  D1F8
        sar ax, 1                               ; CS:37D0  D1F8
        sar ax, 1                               ; CS:37D2  D1F8
        sar ax, 1                               ; CS:37D4  D1F8
        sar ax, 1                               ; CS:37D6  D1F8
        shl bx, 1                               ; CS:37D8  D1E3
        shl bx, 1                               ; CS:37DA  D1E3
        shl bx, 1                               ; CS:37DC  D1E3
        add si, bx                              ; CS:37DE  03F3
        add si, ax                              ; CS:37E0  03F0
        ret                                     ; CS:37E2  C3

msg_or_gfx_exp17_call:
        mov word ptr [3Eh], 2A40h               ; CS:37E3  C7063E00402A
        mov word ptr [48h], 0E90Ah              ; CS:37E9  C70648000AE9
        mov bp, 5296h                           ; CS:37EF  BD9652  | slot GFX_BUILD_TILE_CACHE
        call dword ptr [bp+0]                   ; CS:37F2  FF5E00
        ret                                     ; CS:37F5  C3

; -----------------------------------------------------------------------------
; rng_init_table  (CS:0x37F6-0x3854)
; Seeds and fills the 512-byte replayed random table using rng_mix16 (0x2375).
; Ref: docs/camera-and-world-nav.md [PROVEN]
; -----------------------------------------------------------------------------
rng_init_table:
        mov cx, 100h                            ; CS:37F6  B90001
        mov di, 7E14h                           ; CS:37F9  BF147E
        mov dx, 0FFDh                           ; CS:37FC  BAFD0F
        mov es, dx                              ; CS:37FF  8EC2
        xor dx, dx                              ; CS:3801  33D2
loc_3803:
        call rng_mix16                          ; CS:3803  E86FEB
        or dx, ax                               ; CS:3806  0BD0
        stosw                                   ; CS:3808  AB
        loop loc_3803                           ; CS:3809  E2F8
        cmp dx, 0                               ; CS:380B  83FA00
        jnz loc_3812                            ; CS:380E  7502
        jmp short rng_init_table                ; CS:3810  EBE4
loc_3812:
        mov word ptr [160h], 0                  ; CS:3812  C70660010000
        mov di, 7E14h                           ; CS:3818  BF147E
        call rng_mix16                          ; CS:381B  E857EB
        and ax, 0FEh                            ; CS:381E  25FE00
        mov bx, ax                              ; CS:3821  8BD8
        mov word ptr [es:bx+di], 0              ; CS:3823  26C7010000
        call rng_mix16                          ; CS:3828  E84AEB
        and ax, 1FEh                            ; CS:382B  25FE01
        mov bx, ax                              ; CS:382E  8BD8
        mov word ptr [es:bx+di], 0              ; CS:3830  26C7010000
        ret                                     ; CS:3835  C3
        push si                                 ; CS:3836  56
        push ds                                 ; CS:3837  1E
        mov ax, 0FFDh                           ; CS:3838  B8FD0F
        mov ds, ax                              ; CS:383B  8ED8
        mov si, 7E14h                           ; CS:383D  BE147E
        mov ax, [160h]                          ; CS:3840  A16001
        add si, ax                              ; CS:3843  03F0
        mov ax, [si]                            ; CS:3845  8B04
        add word ptr [160h], 2                  ; CS:3847  8306600102
        and word ptr [160h], 1FFh               ; CS:384C  81266001FF01
        pop ds                                  ; CS:3852  1F
        pop si                                  ; CS:3853  5E
        ret                                     ; CS:3854  C3

load_pat_file:
        cmp byte ptr [g_sublevel], 0            ; CS:3855  803E430000
        jnz loc_386A                            ; CS:385A  750E
        add dx, 56h                             ; CS:385C  83C256
        mov bx, 500h                            ; CS:385F  BB0005
        push ss                                 ; CS:3862  16
        pop es                                  ; CS:3863  07
        call io_load_dcl_asset                  ; CS:3864  E817ED
        call loc_38A8                           ; CS:3867  E83E00
loc_386A:
        call loc_386E                           ; CS:386A  E80100
        ret                                     ; CS:386D  C3
loc_386E:
        push ds                                 ; CS:386E  1E
        pop es                                  ; CS:386F  07
        mov si, 932Ch                           ; CS:3870  BE2C93
        mov di, 8114h                           ; CS:3873  BF1481
        mov cx, 1FAh                            ; CS:3876  B9FA01
loc_3879:
        lodsw                                   ; CS:3879  AD
        xchg al, ah                             ; CS:387A  86C4
        stosb                                   ; CS:387C  AA
        loop loc_3879                           ; CS:387D  E2FA
        ret                                     ; CS:387F  C3

; -----------------------------------------------------------------------------
; event_tbl_unpack  (CS:0x3880-0x38A7)
; Unpacks 506-word event master table (DS:0x8114) into DS:0x932C and hard-
; patches event records 251/252 to {11,0} and {6,0}. Re-arms consumed events
; on level/sublevel load (called from main_tick 0x0095 and CS:0x485E).
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
event_tbl_unpack:
        push ds                                 ; CS:3880  1E
        pop es                                  ; CS:3881  07
        mov di, 932Ch                           ; CS:3882  BF2C93
        mov si, 8114h                           ; CS:3885  BE1481
        mov cx, 1FAh                            ; CS:3888  B9FA01
        xor ah, ah                              ; CS:388B  32E4
loc_388D:
        lodsb                                   ; CS:388D  AC
        stosw                                   ; CS:388E  AB
        loop loc_388D                           ; CS:388F  E2FC
        sub di, 8                               ; CS:3891  83EF08
        mov word ptr [di], 0Bh                  ; CS:3894  C7050B00
        mov word ptr [di+2], 0                  ; CS:3898  C745020000
        mov word ptr [di+4], 6                  ; CS:389D  C745040600
        mov word ptr [di+6], 0                  ; CS:38A2  C745060000
        ret                                     ; CS:38A7  C3
loc_38A8:
        mov si, 500h                            ; CS:38A8  BE0005
        push ds                                 ; CS:38AB  1E
        push ss                                 ; CS:38AC  16
        pop ds                                  ; CS:38AD  1F
        lea dx, [si+190h]                       ; CS:38AE  8D949001
        mov cx, [si+2]                          ; CS:38B2  8B4C02
        xchg cl, ch                             ; CS:38B5  86CD
loc_38B7:
        mov bx, [si]                            ; CS:38B7  8B1C
        mov ax, [si+2]                          ; CS:38B9  8B4402
        xchg bl, bh                             ; CS:38BC  86DF
        xchg al, ah                             ; CS:38BE  86C4
        or bx, bx                               ; CS:38C0  0BDB
        js loc_38D5                             ; CS:38C2  7811
        mov [si], dx                            ; CS:38C4  8914
        mov bx, [si+6]                          ; CS:38C6  8B5C06
        xchg bl, bh                             ; CS:38C9  86DF
        add dx, bx                              ; CS:38CB  03D3
        mov [si+6], bx                          ; CS:38CD  895C06
        add si, 8                               ; CS:38D0  83C608
        jmp short loc_38B7                      ; CS:38D3  EBE2
loc_38D5:
        pop ds                                  ; CS:38D5  1F
        ret                                     ; CS:38D6  C3

obj_alloc_slot:
        mov bp, si                              ; CS:38D7  8BEE
        mov si, 8314h                           ; CS:38D9  BE1483
        mov cx, 0C8h                            ; CS:38DC  B9C800
loc_38DF:
        cmp word ptr [si+4], 0                  ; CS:38DF  837C0400
        js loc_38EA                             ; CS:38E3  7805
        add si, 8                               ; CS:38E5  83C608
        loop loc_38DF                           ; CS:38E8  E2F5
loc_38EA:
        dec cx                                  ; CS:38EA  49
        mov dx, 0C7h                            ; CS:38EB  BAC700
        sub dx, cx                              ; CS:38EE  2BD1
        xchg si, bp                             ; CS:38F0  87F5
        or cx, cx                               ; CS:38F2  0BC9
        ret                                     ; CS:38F4  C3

planeb_sel06_marker:
        push ax                                 ; CS:38F5  50
        push bx                                 ; CS:38F6  53
        push cx                                 ; CS:38F7  51
        push dx                                 ; CS:38F8  52
        mov ax, [g_hero_x]                      ; CS:38F9  A17A01
        mov [g_respawn_base_x], ax              ; CS:38FC  A36E01
        mov bx, [g_hero_y]                      ; CS:38FF  8B1E7C01
        mov [g_respawn_base_y], bx              ; CS:3903  891E7001
        mov cx, [8B34h]                         ; CS:3907  8B0E348B
        mov dx, [8B36h]                         ; CS:390B  8B16368B
        call loc_3988                           ; CS:390F  E87600
        jnc loc_3983                            ; CS:3912  736F
        mov cx, [8B34h]                         ; CS:3914  8B0E348B
        mov dx, [8B36h]                         ; CS:3918  8B16368B
        call loc_3988                           ; CS:391C  E86900
        jnc loc_3983                            ; CS:391F  7362
        mov cx, [8B38h]                         ; CS:3921  8B0E388B
        mov dx, [8B3Ah]                         ; CS:3925  8B163A8B
        call loc_3988                           ; CS:3929  E85C00
        jnc loc_3983                            ; CS:392C  7355
        mov cx, [8B3Ch]                         ; CS:392E  8B0E3C8B
        mov dx, [8B3Eh]                         ; CS:3932  8B163E8B
        call loc_3988                           ; CS:3936  E84F00
        jnc loc_3983                            ; CS:3939  7348
        mov cx, [8B40h]                         ; CS:393B  8B0E408B
        mov dx, [8B42h]                         ; CS:393F  8B16428B
        call loc_3988                           ; CS:3943  E84200
        jnc loc_3983                            ; CS:3946  733B
        mov cx, [8B44h]                         ; CS:3948  8B0E448B
        mov dx, [8B46h]                         ; CS:394C  8B16468B
        call loc_3988                           ; CS:3950  E83500
        jnc loc_3983                            ; CS:3953  732E
        mov cx, [8B48h]                         ; CS:3955  8B0E488B
        mov dx, [8B4Ah]                         ; CS:3959  8B164A8B
        call loc_3988                           ; CS:395D  E82800
        jnc loc_3983                            ; CS:3960  7321
        inc byte ptr [368h]                     ; CS:3962  FE066803
        inc byte ptr [369h]                     ; CS:3966  FE066903
        mov si, 8B46h                           ; CS:396A  BE468B
        mov di, 8B4Ah                           ; CS:396D  BF4A8B
        push ds                                 ; CS:3970  1E
        pop es                                  ; CS:3971  07
        mov cx, 0Ah                             ; CS:3972  B90A00
        std                                     ; CS:3975  FD
        rep movsw                               ; CS:3976  F3A5
        cld                                     ; CS:3978  FC
        mov [8B34h], ax                         ; CS:3979  A3348B
        mov [8B36h], bx                         ; CS:397C  891E368B
        call 64E3h                              ; CS:3980  E8602B
loc_3983:
        pop dx                                  ; CS:3983  5A
        pop cx                                  ; CS:3984  59
        pop bx                                  ; CS:3985  5B
        pop ax                                  ; CS:3986  58
        ret                                     ; CS:3987  C3
loc_3988:
        mov bp, cx                              ; CS:3988  8BE9
        sub bp, 40h                             ; CS:398A  83ED40
        cmp bp, ax                              ; CS:398D  3BE8
        jg loc_39AC                             ; CS:398F  7F1B
        add bp, 80h                             ; CS:3991  81C58000
        cmp bp, ax                              ; CS:3995  3BE8
        jl loc_39AC                             ; CS:3997  7C13
        mov bp, dx                              ; CS:3999  8BEA
        sub bp, 40h                             ; CS:399B  83ED40
        cmp bp, bx                              ; CS:399E  3BEB
        jg loc_39AC                             ; CS:39A0  7F0A
        add bp, 80h                             ; CS:39A2  81C58000
        cmp bp, bx                              ; CS:39A6  3BEB
        jl loc_39AC                             ; CS:39A8  7C02
        clc                                     ; CS:39AA  F8
        ret                                     ; CS:39AB  C3
loc_39AC:
        stc                                     ; CS:39AC  F9
        ret                                     ; CS:39AD  C3

; -----------------------------------------------------------------------------
; planeb_sel03_trig_eval  (CS:0x39AE-0x3A57)  [plane-B selector 3]
; Evaluates a 24-byte trigger record in g_trigger_tbl (DS:0x7004): runs all 3
; condition predicates (ANDed, initialized 0xFF, fail writes 0), shows message,
; optionally consumes key (verbs 2,3,4,7,8) and inventory item (action bit15),
; then tail-jumps into ss_trig_action_tbl[verb] (SS:0x3592).
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
planeb_sel03_trig_eval:
        cmp byte ptr [g_exit_pending], 0        ; CS:39AE  803E6A0300
        jz loc_39B6                             ; CS:39B3  7401
        ret                                     ; CS:39B5  C3
loc_39B6:
        mov ax, [si+2]                          ; CS:39B6  8B4402
        mov di, 7004h                           ; CS:39B9  BF0470
        mov bl, 18h                             ; CS:39BC  B318
        mul bl                                  ; CS:39BE  F6E3
        add di, ax                              ; CS:39C0  03F8
        mov byte ptr [g_trig_cond0_res], 0FFh   ; CS:39C2  C606A303FF
        mov byte ptr [g_trig_cond1_res], 0FFh   ; CS:39C7  C606A403FF
        mov byte ptr [g_trig_cond2_res], 0FFh   ; CS:39CC  C606A503FF
        mov cx, [di]                            ; CS:39D1  8B0D
        mov dx, [di+2]                          ; CS:39D3  8B5502
        mov bp, 3A3h                            ; CS:39D6  BDA303
        call trig_eval_cond                     ; CS:39D9  E87C00
        mov cx, [di+4]                          ; CS:39DC  8B4D04
        mov dx, [di+6]                          ; CS:39DF  8B5506
        inc bp                                  ; CS:39E2  45
        call trig_eval_cond                     ; CS:39E3  E87200
        mov cx, [di+8]                          ; CS:39E6  8B4D08
        mov dx, [di+0Ah]                        ; CS:39E9  8B550A
        inc bp                                  ; CS:39EC  45
        call trig_eval_cond                     ; CS:39ED  E86800
        mov al, [g_trig_cond0_res]              ; CS:39F0  A0A303
        and al, [g_trig_cond1_res]              ; CS:39F3  2206A403
        and al, [g_trig_cond2_res]              ; CS:39F7  2206A503
        js loc_39FE                             ; CS:39FB  7801
        ret                                     ; CS:39FD  C3
loc_39FE:
        mov word ptr [si], 0FFFFh               ; CS:39FE  C704FFFF
        push ax                                 ; CS:3A02  50
        push bx                                 ; CS:3A03  53
        push cx                                 ; CS:3A04  51
        push dx                                 ; CS:3A05  52
        push bp                                 ; CS:3A06  55
        push si                                 ; CS:3A07  56
        push di                                 ; CS:3A08  57
        push es                                 ; CS:3A09  06
        push ds                                 ; CS:3A0A  1E
        mov ax, [di+14h]                        ; CS:3A0B  8B4514
        mov bp, 0AC00h                          ; CS:3A0E  BD00AC
        shl ax, 1                               ; CS:3A11  D1E0
        add bp, ax                              ; CS:3A13  03E8
        cmp word ptr [ds:bp+0], 0               ; CS:3A15  3E837E0000
        js loc_3A37                             ; CS:3A1A  781B
        mov bp, [ds:bp+0]                       ; CS:3A1C  3E8B6E00
        add bp, 1FC6h                           ; CS:3A20  81C5C61F
        mov [g_msg_submit_ptr], bp              ; CS:3A24  892E1202
        push dx                                 ; CS:3A28  52
        mov si, bp                              ; CS:3A29  8BF5
        cmp byte ptr [si], 0                    ; CS:3A2B  803C00
        jz loc_3A36                             ; CS:3A2E  7406
        mov dx, 32h                             ; CS:3A30  BA3200
        call msg_submit                         ; CS:3A33  E81809
loc_3A36:
        pop dx                                  ; CS:3A36  5A
loc_3A37:
        pop ds                                  ; CS:3A37  1F
        pop es                                  ; CS:3A38  07
        pop di                                  ; CS:3A39  5F
        pop si                                  ; CS:3A3A  5E
        pop bp                                  ; CS:3A3B  5D
        pop dx                                  ; CS:3A3C  5A
        pop cx                                  ; CS:3A3D  59
        pop bx                                  ; CS:3A3E  5B
        pop ax                                  ; CS:3A3F  58
        call trig_consume_key                   ; CS:3A40  E8A800
        call trig_consume_inv_item              ; CS:3A43  E82300
        mov ax, [di+10h]                        ; CS:3A46  8B4510
        and ax, 7FFFh                           ; CS:3A49  25FF7F
        shl ax, 1                               ; CS:3A4C  D1E0
        mov bp, 3592h                           ; CS:3A4E  BD9235
        add bp, ax                              ; CS:3A51  03E8
        mov bp, [bp+0]                          ; CS:3A53  8B6E00
        jmp bp                                  ; CS:3A56  FFE5

trig_eval_cond:
        mov ax, cx                              ; CS:3A58  8BC1
        shl ax, 1                               ; CS:3A5A  D1E0
        push bp                                 ; CS:3A5C  55
        mov bp, 35B0h                           ; CS:3A5D  BDB035
        add bp, ax                              ; CS:3A60  03E8
        mov ax, [bp+0]                          ; CS:3A62  8B4600
        pop bp                                  ; CS:3A65  5D
        call ax                                 ; CS:3A66  FFD0
        ret                                     ; CS:3A68  C3

trig_consume_inv_item:
        test byte ptr [di+11h], 80h             ; CS:3A69  F6451180
        jnz loc_3A70                            ; CS:3A6D  7501
        ret                                     ; CS:3A6F  C3
loc_3A70:
        cmp word ptr [di], 1                    ; CS:3A70  833D01
        jnz loc_3A7B                            ; CS:3A73  7506
        lea bp, [di+2]                          ; CS:3A75  8D6D02
        call loc_3A94                           ; CS:3A78  E81900
loc_3A7B:
        cmp word ptr [di+4], 1                  ; CS:3A7B  837D0401
        jnz loc_3A87                            ; CS:3A7F  7506
        lea bp, [di+6]                          ; CS:3A81  8D6D06
        call loc_3A94                           ; CS:3A84  E80D00
loc_3A87:
        cmp word ptr [di+8], 1                  ; CS:3A87  837D0801
        jnz loc_3A93                            ; CS:3A8B  7506
        lea bp, [di+0Ah]                        ; CS:3A8D  8D6D0A
        call loc_3A94                           ; CS:3A90  E80100
loc_3A93:
        ret                                     ; CS:3A93  C3
loc_3A94:
        push si                                 ; CS:3A94  56
        mov cx, [ds:bp+0]                       ; CS:3A95  3E8B4E00
        mov si, 2A4Eh                           ; CS:3A99  BE4E2A
        shl cx, 1                               ; CS:3A9C  D1E1
        add si, cx                              ; CS:3A9E  03F1
        shl cx, 1                               ; CS:3AA0  D1E1
        shl cx, 1                               ; CS:3AA2  D1E1
        add si, cx                              ; CS:3AA4  03F1
        cmp word ptr [si+4], 2                  ; CS:3AA6  837C0402
        jz loc_3AB2                             ; CS:3AAA  7406
        cmp word ptr [si+4], 0                  ; CS:3AAC  837C0400
        jnz loc_3AE6                            ; CS:3AB0  7534
loc_3AB2:
        mov cx, [ds:bp+0]                       ; CS:3AB2  3E8B4E00
        cmp cx, [g_inv_slot0]                   ; CS:3AB6  3B0E7E01
        jnz loc_3AC2                            ; CS:3ABA  7506
        mov word ptr [g_inv_slot0], 0FFFFh      ; CS:3ABC  C7067E01FFFF
loc_3AC2:
        cmp cx, [g_inv_slot1]                   ; CS:3AC2  3B0E8001
        jnz loc_3ACE                            ; CS:3AC6  7506
        mov word ptr [g_inv_slot1], 0FFFFh      ; CS:3AC8  C7068001FFFF
loc_3ACE:
        cmp cx, [g_inv_slot2]                   ; CS:3ACE  3B0E8201
        jnz loc_3ADA                            ; CS:3AD2  7506
        mov word ptr [g_inv_slot2], 0FFFFh      ; CS:3AD4  C7068201FFFF
loc_3ADA:
        cmp cx, [g_inv_slot3]                   ; CS:3ADA  3B0E8401
        jnz loc_3AE6                            ; CS:3ADE  7506
        mov word ptr [g_inv_slot3], 0FFFFh      ; CS:3AE0  C7068401FFFF
loc_3AE6:
        call inv_panel_mark_dirty               ; CS:3AE6  E8A5E7
        pop si                                  ; CS:3AE9  5E
        ret                                     ; CS:3AEA  C3

trig_consume_key:
        mov cx, [di+10h]                        ; CS:3AEB  8B4D10
        and cx, 7FFFh                           ; CS:3AEE  81E1FF7F
        cmp cx, 2                               ; CS:3AF2  83F902
        jz loc_3B0C                             ; CS:3AF5  7415
        cmp cx, 3                               ; CS:3AF7  83F903
        jz loc_3B0C                             ; CS:3AFA  7410
        cmp cx, 4                               ; CS:3AFC  83F904
        jz loc_3B0C                             ; CS:3AFF  740B
        cmp cx, 7                               ; CS:3B01  83F907
        jz loc_3B0C                             ; CS:3B04  7406
        cmp cx, 8                               ; CS:3B06  83F908
        jz loc_3B0C                             ; CS:3B09  7401
        ret                                     ; CS:3B0B  C3
loc_3B0C:
        mov cx, [di]                            ; CS:3B0C  8B0D
        cmp cx, 1                               ; CS:3B0E  83F901
        jnz loc_3B32                            ; CS:3B11  751F
        cmp word ptr [di+2], 12h                ; CS:3B13  837D0212
        jl loc_3B32                             ; CS:3B17  7C19
        cmp word ptr [di+2], 17h                ; CS:3B19  837D0217
        jng loc_3B2C                            ; CS:3B1D  7E0D
        cmp word ptr [di+2], 7Fh                ; CS:3B1F  837D027F
        jl loc_3B32                             ; CS:3B23  7C0D
        cmp word ptr [di+2], 81h                ; CS:3B25  817D028100
        jg loc_3B32                             ; CS:3B2A  7F06
loc_3B2C:
        mov dx, [di+2]                          ; CS:3B2C  8B5502
        call loc_3B81                           ; CS:3B2F  E84F00
loc_3B32:
        mov cx, [di+4]                          ; CS:3B32  8B4D04
        cmp cx, 1                               ; CS:3B35  83F901
        jnz loc_3B59                            ; CS:3B38  751F
        cmp word ptr [di+6], 12h                ; CS:3B3A  837D0612
        jl loc_3B59                             ; CS:3B3E  7C19
        cmp word ptr [di+6], 17h                ; CS:3B40  837D0617
        jng loc_3B53                            ; CS:3B44  7E0D
        cmp word ptr [di+6], 7Fh                ; CS:3B46  837D067F
        jl loc_3B59                             ; CS:3B4A  7C0D
        cmp word ptr [di+6], 81h                ; CS:3B4C  817D068100
        jg loc_3B59                             ; CS:3B51  7F06
loc_3B53:
        mov dx, [di+6]                          ; CS:3B53  8B5506
        call loc_3B81                           ; CS:3B56  E82800
loc_3B59:
        mov cx, [di+8]                          ; CS:3B59  8B4D08
        cmp cx, 1                               ; CS:3B5C  83F901
        jnz loc_3B80                            ; CS:3B5F  751F
        cmp word ptr [di+0Ah], 12h              ; CS:3B61  837D0A12
        jl loc_3B80                             ; CS:3B65  7C19
        cmp word ptr [di+0Ah], 17h              ; CS:3B67  837D0A17
        jng loc_3B7A                            ; CS:3B6B  7E0D
        cmp word ptr [di+0Ah], 7Fh              ; CS:3B6D  837D0A7F
        jl loc_3B80                             ; CS:3B71  7C0D
        cmp word ptr [di+0Ah], 81h              ; CS:3B73  817D0A8100
        jg loc_3B80                             ; CS:3B78  7F06
loc_3B7A:
        mov dx, [di+0Ah]                        ; CS:3B7A  8B550A
        call loc_3B81                           ; CS:3B7D  E80100
loc_3B80:
        ret                                     ; CS:3B80  C3
loc_3B81:
        cmp dx, [g_inv_slot0]                   ; CS:3B81  3B167E01
        jnz loc_3B91                            ; CS:3B85  750A
        mov word ptr [g_inv_slot0], 0FFFFh      ; CS:3B87  C7067E01FFFF
        call inv_panel_mark_dirty               ; CS:3B8D  E8FEE6
        ret                                     ; CS:3B90  C3
loc_3B91:
        cmp dx, [g_inv_slot1]                   ; CS:3B91  3B168001
        jnz loc_3BA1                            ; CS:3B95  750A
        mov word ptr [g_inv_slot1], 0FFFFh      ; CS:3B97  C7068001FFFF
        call inv_panel_mark_dirty               ; CS:3B9D  E8EEE6
        ret                                     ; CS:3BA0  C3
loc_3BA1:
        cmp dx, [g_inv_slot2]                   ; CS:3BA1  3B168201
        jnz loc_3BB1                            ; CS:3BA5  750A
        mov word ptr [g_inv_slot2], 0FFFFh      ; CS:3BA7  C7068201FFFF
        call inv_panel_mark_dirty               ; CS:3BAD  E8DEE6
        ret                                     ; CS:3BB0  C3
loc_3BB1:
        cmp dx, [g_inv_slot3]                   ; CS:3BB1  3B168401
        jnz loc_3BC0                            ; CS:3BB5  7509
        mov word ptr [g_inv_slot3], 0FFFFh      ; CS:3BB7  C7068401FFFF
        call inv_panel_mark_dirty               ; CS:3BBD  E8CEE6
loc_3BC0:
        ret                                     ; CS:3BC0  C3

trig_cond00_act13_noop:
        ret                                     ; CS:3BC1  C3

trig_act14_zero_timer:
        mov word ptr [g_rng_state_a], 0         ; CS:3BC2  C7061E010000
        mov word ptr [g_rng_state_b], 0         ; CS:3BC8  C70620010000
        ret                                     ; CS:3BCE  C3

trig_act11_noop:
        ret                                     ; CS:3BCF  C3

trig_act12_noop:
        ret                                     ; CS:3BD0  C3

; -----------------------------------------------------------------------------
; trig_act06_kill_cat4  (CS:0x3BD1-0x3CC6)  [ACTION verb 6]
; Kills up to 2 category-4 objects (e.g. spikes) within +/-12 px of trigger
; point, plays SFX 0xF22, and queues a 7-frame smoke puff in DS:0x8C3C.
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
trig_act06_kill_cat4:
        push cx                                 ; CS:3BD1  51
        mov ax, [di+0Ch]                        ; CS:3BD2  8B450C
        mov bx, [di+0Eh]                        ; CS:3BD5  8B5D0E
        mov cx, ax                              ; CS:3BD8  8BC8
        mov dx, bx                              ; CS:3BDA  8BD3
        sub ax, 0Ch                             ; CS:3BDC  2D0C00
        sub bx, 0Ch                             ; CS:3BDF  83EB0C
        add cx, 0Ch                             ; CS:3BE2  83C10C
        add dx, 0Ch                             ; CS:3BE5  83C20C
        mov [g_act6_min_x], ax                  ; CS:3BE8  A31402
        mov [g_act6_min_y], bx                  ; CS:3BEB  891E1602
        mov [g_act6_max_x], cx                  ; CS:3BEF  890E1802
        mov [g_act6_max_y], dx                  ; CS:3BF3  89161A02
        mov byte ptr [g_act6_kill_cnt], 0       ; CS:3BF7  C606A60300
        mov si, 8314h                           ; CS:3BFC  BE1483
        mov di, 2A4Eh                           ; CS:3BFF  BF4E2A
        push bp                                 ; CS:3C02  55
        mov cx, 4                               ; CS:3C03  B90400
        mov bp, 8C3Ch                           ; CS:3C06  BD3C8C
loc_3C09:
        cmp word ptr [ds:bp+0], 0               ; CS:3C09  3E837E0000
        js loc_3C18                             ; CS:3C0E  7808
        add bp, 6                               ; CS:3C10  83C506
        loop loc_3C09                           ; CS:3C13  E2F4
        sub bp, 6                               ; CS:3C15  83ED06
loc_3C18:
        mov cx, 0C8h                            ; CS:3C18  B9C800
loc_3C1B:
        cmp word ptr [si+4], 0                  ; CS:3C1B  837C0400
        js loc_3C36                             ; CS:3C1F  7815
        mov ax, [si+4]                          ; CS:3C21  8B4404
        push di                                 ; CS:3C24  57
        shl ax, 1                               ; CS:3C25  D1E0
        add di, ax                              ; CS:3C27  03F8
        shl ax, 1                               ; CS:3C29  D1E0
        shl ax, 1                               ; CS:3C2B  D1E0
        add di, ax                              ; CS:3C2D  03F8
        cmp byte ptr [di+4], 4                  ; CS:3C2F  807D0404
        pop di                                  ; CS:3C33  5F
        jz loc_3C48                             ; CS:3C34  7412
loc_3C36:
        add si, 8                               ; CS:3C36  83C608
        loop loc_3C1B                           ; CS:3C39  E2E0
        cmp byte ptr [g_act6_kill_cnt], 0       ; CS:3C3B  803EA60300
        jz loc_3C45                             ; CS:3C40  7403
        jmp loc_3CC4                            ; CS:3C42  E97F00
loc_3C45:
        pop bp                                  ; CS:3C45  5D
        pop cx                                  ; CS:3C46  59
        ret                                     ; CS:3C47  C3
loc_3C48:
        mov ax, [si]                            ; CS:3C48  8B04
        mov bx, [si+2]                          ; CS:3C4A  8B5C02
        cmp [g_act6_min_x], ax                  ; CS:3C4D  39061402
        jg loc_3C36                             ; CS:3C51  7FE3
        cmp [g_act6_max_x], ax                  ; CS:3C53  39061802
        jl loc_3C36                             ; CS:3C57  7CDD
        cmp [g_act6_min_y], bx                  ; CS:3C59  391E1602
        jg loc_3C36                             ; CS:3C5D  7FD7
        cmp [g_act6_max_y], bx                  ; CS:3C5F  391E1A02
        jl loc_3C36                             ; CS:3C63  7CD1
        cmp word ptr [si+4], 60h                ; CS:3C65  837C0460
        jnz loc_3C90                            ; CS:3C69  7525
        mov word ptr [si+4], 0FFFFh             ; CS:3C6B  C74404FFFF
        mov word ptr [si+6], 0                  ; CS:3C70  C744060000
        sub ax, 8                               ; CS:3C75  2D0800
        mov word ptr [ds:bp+0], 0               ; CS:3C78  3EC746000000
        mov [ds:bp+2], ax                       ; CS:3C7E  3E894602
        mov [ds:bp+4], bx                       ; CS:3C82  3E895E04
        add bp, 6                               ; CS:3C86  83C506
        sub word ptr [ds:bp-2], 8               ; CS:3C89  3E836EFE08
        jmp short loc_3CAE                      ; CS:3C8E  EB1E
loc_3C90:
        mov word ptr [si+4], 0FFFFh             ; CS:3C90  C74404FFFF
        mov word ptr [si+6], 0                  ; CS:3C95  C744060000
        sub ax, 8                               ; CS:3C9A  2D0800
        mov word ptr [ds:bp+0], 0               ; CS:3C9D  3EC746000000
        mov [ds:bp+2], ax                       ; CS:3CA3  3E894602
        mov [ds:bp+4], bx                       ; CS:3CA7  3E895E04
        add bp, 6                               ; CS:3CAB  83C506
loc_3CAE:
        push ax                                 ; CS:3CAE  50
        mov ax, 0F22h                           ; CS:3CAF  B8220F
        call snd_play_sfx_thunk                 ; CS:3CB2  E815E6
        pop ax                                  ; CS:3CB5  58
        inc byte ptr [g_act6_kill_cnt]          ; CS:3CB6  FE06A603
        cmp byte ptr [g_act6_kill_cnt], 2       ; CS:3CBA  803EA60302
        jz loc_3CC4                             ; CS:3CBF  7403
        jmp loc_3C36                            ; CS:3CC1  E972FF
loc_3CC4:
        pop bp                                  ; CS:3CC4  5D
        pop cx                                  ; CS:3CC5  59
        ret                                     ; CS:3CC6  C3

; -----------------------------------------------------------------------------
; smoke_puff_tick  (CS:0x3CC7-0x3D07)
; Steps the 4-slot ACT6 smoke-puff pool (DS:0x8C3C), drawing sprites 108..114.
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
smoke_puff_tick:
        mov si, 8C3Ch                           ; CS:3CC7  BE3C8C
        mov cx, 4                               ; CS:3CCA  B90400
loc_3CCD:
        cmp word ptr [si], 0                    ; CS:3CCD  833C00
        js loc_3D02                             ; CS:3CD0  7830
        mov ax, [si+2]                          ; CS:3CD2  8B4402
        mov bx, [si+4]                          ; CS:3CD5  8B5C04
        sub ax, [g_cam_x]                       ; CS:3CD8  2B060A00
        sub bx, [g_cam_y]                       ; CS:3CDC  2B1E0C00
        mov dx, [si]                            ; CS:3CE0  8B14
        add dx, 6Ch                             ; CS:3CE2  83C26C
        mov [g_blit_x], ax                      ; CS:3CE5  A30400
        mov [g_blit_y], bx                      ; CS:3CE8  891E0600
        mov [g_blit_sprite_id], dx              ; CS:3CEC  89160800
        push si                                 ; CS:3CF0  56
        push cx                                 ; CS:3CF1  51
        call gfx_thunk_blit_spr1                ; CS:3CF2  E874F8
        pop cx                                  ; CS:3CF5  59
        pop si                                  ; CS:3CF6  5E
        inc byte ptr [si]                       ; CS:3CF7  FE04
        cmp byte ptr [si], 7                    ; CS:3CF9  803C07
        jl loc_3D02                             ; CS:3CFC  7C04
        mov word ptr [si], 0FFFFh               ; CS:3CFE  C704FFFF
loc_3D02:
        add si, 6                               ; CS:3D02  83C606
        loop loc_3CCD                           ; CS:3D05  E2C6
        ret                                     ; CS:3D07  C3

trig_act05_dispatch_event:
        push si                                 ; CS:3D08  56
        push cx                                 ; CS:3D09  51
        mov ax, [di+12h]                        ; CS:3D0A  8B4512
        dec ax                                  ; CS:3D0D  48
        pop cx                                  ; CS:3D0E  59
        jmp 6029h                               ; CS:3D0F  E91723

trig_act04_exit_zone:
        push si                                 ; CS:3D12  56
        push cx                                 ; CS:3D13  51
        mov si, 8F68h                           ; CS:3D14  BE688F
        mov cx, 0Ah                             ; CS:3D17  B90A00
loc_3D1A:
        cmp word ptr [si+4], 0                  ; CS:3D1A  837C0400
        js loc_3D28                             ; CS:3D1E  7808
        add si, 8                               ; CS:3D20  83C608
        loop loc_3D1A                           ; CS:3D23  E2F5
        pop cx                                  ; CS:3D25  59
        pop si                                  ; CS:3D26  5E
        ret                                     ; CS:3D27  C3
loc_3D28:
        mov ax, [di+0Ch]                        ; CS:3D28  8B450C
        mov bx, [di+0Eh]                        ; CS:3D2B  8B5D0E
        add bx, 8                               ; CS:3D2E  83C308
        and ax, 0FFE0h                          ; CS:3D31  25E0FF
        and bx, 0FFF0h                          ; CS:3D34  83E3F0
        sub ax, 10h                             ; CS:3D37  2D1000
        call loc_4257                           ; CS:3D3A  E81A05
        mov [si], ax                            ; CS:3D3D  8904
        add si, 2                               ; CS:3D3F  83C602
        mov [si], bx                            ; CS:3D42  891C
        add si, 2                               ; CS:3D44  83C602
        mov word ptr [si], 3                    ; CS:3D47  C7040300
        add si, 2                               ; CS:3D4B  83C602
        mov ax, [di+12h]                        ; CS:3D4E  8B4512
        mov [si], ax                            ; CS:3D51  8904
        pop cx                                  ; CS:3D53  59
        pop si                                  ; CS:3D54  5E
        ret                                     ; CS:3D55  C3

trig_act03_teleport_zone:
        push cx                                 ; CS:3D56  51
        push si                                 ; CS:3D57  56
        mov si, 8F68h                           ; CS:3D58  BE688F
        mov cx, 14h                             ; CS:3D5B  B91400
loc_3D5E:
        cmp word ptr [si+4], 0                  ; CS:3D5E  837C0400
        js loc_3D6B                             ; CS:3D62  7807
        add si, 8                               ; CS:3D64  83C608
        loop loc_3D5E                           ; CS:3D67  E2F5
        jmp short loc_3D9E                      ; CS:3D69  EB33
loc_3D6B:
        mov ax, [di+0Ch]                        ; CS:3D6B  8B450C
        mov bx, [di+0Eh]                        ; CS:3D6E  8B5D0E
        add bx, 8                               ; CS:3D71  83C308
        and ax, 0FFE0h                          ; CS:3D74  25E0FF
        and bx, 0FFF0h                          ; CS:3D77  83E3F0
        sub ax, 10h                             ; CS:3D7A  2D1000
        call loc_4257                           ; CS:3D7D  E8D704
        mov [si], ax                            ; CS:3D80  8904
        add si, 2                               ; CS:3D82  83C602
        mov [si], bx                            ; CS:3D85  891C
        add si, 2                               ; CS:3D87  83C602
        mov word ptr [si], 1                    ; CS:3D8A  C7040100
        add si, 2                               ; CS:3D8E  83C602
        mov ax, [di+12h]                        ; CS:3D91  8B4512
        mov [si], ax                            ; CS:3D94  8904
        push ax                                 ; CS:3D96  50
        mov ax, 537h                            ; CS:3D97  B83705
        call snd_play_sfx_thunk                 ; CS:3D9A  E82DE5
        pop ax                                  ; CS:3D9D  58
loc_3D9E:
        pop si                                  ; CS:3D9E  5E
        pop cx                                  ; CS:3D9F  59
        ret                                     ; CS:3DA0  C3

trig_act00_spawn_obj:
        mov ax, [di+0Ch]                        ; CS:3DA1  8B450C
        mov bx, [di+0Eh]                        ; CS:3DA4  8B5D0E
        mov cx, [di+12h]                        ; CS:3DA7  8B4D12
        push cx                                 ; CS:3DAA  51
        call obj_alloc_slot                     ; CS:3DAB  E829FB
        pop cx                                  ; CS:3DAE  59
        js loc_3E07                             ; CS:3DAF  7856
        mov [ds:bp+0], ax                       ; CS:3DB1  3E894600
        mov [ds:bp+2], bx                       ; CS:3DB5  3E895E02
        mov [ds:bp+4], cx                       ; CS:3DB9  3E894E04
        mov word ptr [ds:bp+6], 1               ; CS:3DBD  3EC746060100
        mov bp, 438h                            ; CS:3DC3  BD3804
        add bp, dx                              ; CS:3DC6  03EA
        mov byte ptr [bp+0], 0FFh               ; CS:3DC8  C64600FF
        cmp cx, 40h                             ; CS:3DCC  83F940
        jl loc_3DD6                             ; CS:3DCF  7C05
        cmp cx, 44h                             ; CS:3DD1  83F944
        jng loc_3E07                            ; CS:3DD4  7E31
loc_3DD6:
        cmp cx, 53h                             ; CS:3DD6  83F953
        jnz loc_3DE0                            ; CS:3DD9  7505
        mov byte ptr [361h], 1                  ; CS:3DDB  C606610301
loc_3DE0:
        mov [21Eh], ax                          ; CS:3DE0  A31E02
        mov [220h], bx                          ; CS:3DE3  891E2002
        mov [222h], cx                          ; CS:3DE7  890E2202
        mov byte ptr [34Fh], 0                  ; CS:3DEB  C6064F0300
        inc dx                                  ; CS:3DF0  42
        neg dx                                  ; CS:3DF1  F7DA
        push si                                 ; CS:3DF3  56
        mov si, 0EF78h                          ; CS:3DF4  BE78EF
        add si, cx                              ; CS:3DF7  03F1
        cmp byte ptr [si], 4                    ; CS:3DF9  803C04
        jz loc_3E06                             ; CS:3DFC  7408
        push ax                                 ; CS:3DFE  50
        mov ax, 1E15h                           ; CS:3DFF  B8151E
        call snd_play_sfx_thunk                 ; CS:3E02  E8C5E4
        pop ax                                  ; CS:3E05  58
loc_3E06:
        pop si                                  ; CS:3E06  5E
loc_3E07:
        ret                                     ; CS:3E07  C3

trig_act01_spawn_weapon:
        mov ax, [di+0Ch]                        ; CS:3E08  8B450C
        mov bx, [di+0Eh]                        ; CS:3E0B  8B5D0E
        mov cx, [di+12h]                        ; CS:3E0E  8B4D12
        push cx                                 ; CS:3E11  51
        call obj_alloc_slot                     ; CS:3E12  E8C2FA
        pop cx                                  ; CS:3E15  59
        js loc_3E2E                             ; CS:3E16  7816
        mov [ds:bp+0], ax                       ; CS:3E18  3E894600
        mov [ds:bp+2], bx                       ; CS:3E1C  3E895E02
        add cx, 0C0h                            ; CS:3E20  81C1C000
        mov [ds:bp+4], cx                       ; CS:3E24  3E894E04
        mov word ptr [ds:bp+6], 1               ; CS:3E28  3EC746060100
loc_3E2E:
        mov [21Eh], ax                          ; CS:3E2E  A31E02
        mov [220h], bx                          ; CS:3E31  891E2002
        mov [222h], cx                          ; CS:3E35  890E2202
        mov byte ptr [34Fh], 0                  ; CS:3E39  C6064F0300
        ret                                     ; CS:3E3E  C3

trig_act10_clear_weapon:
        mov cx, [di+12h]                        ; CS:3E3F  8B4D12
        cmp cx, [0DD10h]                        ; CS:3E42  3B0E10DD
        jnz loc_3E4F                            ; CS:3E46  7507
        mov word ptr [0DD10h], 0FFFFh           ; CS:3E48  C70610DDFFFF
        ret                                     ; CS:3E4E  C3
loc_3E4F:
        cmp cx, [0DDA2h]                        ; CS:3E4F  3B0EA2DD
        jnz loc_3E5C                            ; CS:3E53  7507
        mov word ptr [0DDA2h], 0FFFFh           ; CS:3E55  C706A2DDFFFF
        ret                                     ; CS:3E5B  C3
loc_3E5C:
        cmp cx, [0DE34h]                        ; CS:3E5C  3B0E34DE
        jnz loc_3E68                            ; CS:3E60  7506
        mov word ptr [0DE34h], 0FFFFh           ; CS:3E62  C70634DEFFFF
loc_3E68:
        ret                                     ; CS:3E68  C3

; -----------------------------------------------------------------------------
; trig_cond01..16  (CS:0x3E69-0x402A)  [SS:0x35B0 condition predicate table]
; Strict comparisons; fail writes word 0 to [DS:BP], pass leaves 0xFF intact.
;   01/02 inventory has/not   03/04 weapon has/not   05/06 event <0 / >=0
;   07/08 health > / <        09/10 timer/17 > / <   11/12 lever on / off
;   13/14 BCD score > / <     15/16 lives > / <
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
trig_cond01_has_item:
        cmp dx, [g_inv_slot0]                   ; CS:3E69  3B167E01
        jz loc_3E87                             ; CS:3E6D  7418
        cmp dx, [g_inv_slot1]                   ; CS:3E6F  3B168001
        jz loc_3E87                             ; CS:3E73  7412
        cmp dx, [g_inv_slot2]                   ; CS:3E75  3B168201
        jz loc_3E87                             ; CS:3E79  740C
        cmp dx, [g_inv_slot3]                   ; CS:3E7B  3B168401
        jz loc_3E87                             ; CS:3E7F  7406
        mov word ptr [ds:bp+0], 0               ; CS:3E81  3EC746000000
loc_3E87:
        ret                                     ; CS:3E87  C3

trig_cond02_not_has_item:
        cmp dx, [g_inv_slot0]                   ; CS:3E88  3B167E01
        jz loc_3EA1                             ; CS:3E8C  7413
        cmp dx, [g_inv_slot1]                   ; CS:3E8E  3B168001
        jz loc_3EA1                             ; CS:3E92  740D
        cmp dx, [g_inv_slot2]                   ; CS:3E94  3B168201
        jz loc_3EA1                             ; CS:3E98  7407
        cmp dx, [g_inv_slot3]                   ; CS:3E9A  3B168401
        jz loc_3EA1                             ; CS:3E9E  7401
        ret                                     ; CS:3EA0  C3
loc_3EA1:
        mov word ptr [ds:bp+0], 0               ; CS:3EA1  3EC746000000
        ret                                     ; CS:3EA7  C3

trig_cond03_has_weapon:
        cmp dx, [0DD10h]                        ; CS:3EA8  3B1610DD
        jz loc_3EC0                             ; CS:3EAC  7412
        cmp dx, [0DDA2h]                        ; CS:3EAE  3B16A2DD
        jz loc_3EC0                             ; CS:3EB2  740C
        cmp dx, [0DE34h]                        ; CS:3EB4  3B1634DE
        jz loc_3EC0                             ; CS:3EB8  7406
        mov word ptr [ds:bp+0], 0               ; CS:3EBA  3EC746000000
loc_3EC0:
        ret                                     ; CS:3EC0  C3

trig_cond04_not_has_weapon:
        cmp dx, [0DD10h]                        ; CS:3EC1  3B1610DD
        jz loc_3ED4                             ; CS:3EC5  740D
        cmp dx, [0DDA2h]                        ; CS:3EC7  3B16A2DD
        jz loc_3ED4                             ; CS:3ECB  7407
        cmp dx, [0DE34h]                        ; CS:3ECD  3B1634DE
        jz loc_3ED4                             ; CS:3ED1  7401
        ret                                     ; CS:3ED3  C3
loc_3ED4:
        mov word ptr [ds:bp+0], 0               ; CS:3ED4  3EC746000000
        ret                                     ; CS:3EDA  C3

trig_cond05_event_neg:
        mov ax, dx                              ; CS:3EDB  8BC2
        dec ax                                  ; CS:3EDD  48
        shl ax, 1                               ; CS:3EDE  D1E0
        shl ax, 1                               ; CS:3EE0  D1E0
        push si                                 ; CS:3EE2  56
        mov si, 932Ch                           ; CS:3EE3  BE2C93
        add si, ax                              ; CS:3EE6  03F0
        cmp word ptr [si], 0                    ; CS:3EE8  833C00
        jns loc_3EEF                            ; CS:3EEB  7902
        pop si                                  ; CS:3EED  5E
        ret                                     ; CS:3EEE  C3
loc_3EEF:
        pop si                                  ; CS:3EEF  5E
        mov word ptr [ds:bp+0], 0               ; CS:3EF0  3EC746000000
        ret                                     ; CS:3EF6  C3

trig_cond06_event_nonneg:
        mov ax, dx                              ; CS:3EF7  8BC2
        dec ax                                  ; CS:3EF9  48
        shl ax, 1                               ; CS:3EFA  D1E0
        shl ax, 1                               ; CS:3EFC  D1E0
        push si                                 ; CS:3EFE  56
        mov si, 932Ch                           ; CS:3EFF  BE2C93
        add si, ax                              ; CS:3F02  03F0
        cmp word ptr [si], 0                    ; CS:3F04  833C00
        js loc_3F0B                             ; CS:3F07  7802
        pop si                                  ; CS:3F09  5E
        ret                                     ; CS:3F0A  C3
loc_3F0B:
        pop si                                  ; CS:3F0B  5E
        mov word ptr [ds:bp+0], 0               ; CS:3F0C  3EC746000000
        ret                                     ; CS:3F12  C3

trig_cond07_hp_gt:
        cmp dx, [g_hero_hp]                     ; CS:3F13  3B169201
        jnl loc_3F1A                            ; CS:3F17  7D01
        ret                                     ; CS:3F19  C3
loc_3F1A:
        mov word ptr [ds:bp+0], 0               ; CS:3F1A  3EC746000000
        ret                                     ; CS:3F20  C3

trig_cond08_hp_lt:
        cmp dx, [g_hero_hp]                     ; CS:3F21  3B169201
        jng loc_3F28                            ; CS:3F25  7E01
        ret                                     ; CS:3F27  C3
loc_3F28:
        mov word ptr [ds:bp+0], 0               ; CS:3F28  3EC746000000
        ret                                     ; CS:3F2E  C3

trig_cond09_timer_gt:
        push dx                                 ; CS:3F2F  52
        mov ax, [g_rng_state_a]                 ; CS:3F30  A11E01
        mov dx, [g_rng_state_b]                 ; CS:3F33  8B162001
        mov bx, 11h                             ; CS:3F37  BB1100
        div bx                                  ; CS:3F3A  F7F3
        pop dx                                  ; CS:3F3C  5A
        mov bx, dx                              ; CS:3F3D  8BDA
        shl dx, 1                               ; CS:3F3F  D1E2
        shl dx, 1                               ; CS:3F41  D1E2
        add dx, bx                              ; CS:3F43  03D3
        cmp dx, ax                              ; CS:3F45  3BD0
        jnc loc_3F4A                            ; CS:3F47  7301
        ret                                     ; CS:3F49  C3
loc_3F4A:
        mov word ptr [ds:bp+0], 0               ; CS:3F4A  3EC746000000
        ret                                     ; CS:3F50  C3

trig_cond10_timer_lt:
        push dx                                 ; CS:3F51  52
        mov ax, [g_rng_state_a]                 ; CS:3F52  A11E01
        mov dx, [g_rng_state_b]                 ; CS:3F55  8B162001
        mov bx, 11h                             ; CS:3F59  BB1100
        div bx                                  ; CS:3F5C  F7F3
        pop dx                                  ; CS:3F5E  5A
        mov bx, dx                              ; CS:3F5F  8BDA
        shl dx, 1                               ; CS:3F61  D1E2
        shl dx, 1                               ; CS:3F63  D1E2
        add dx, bx                              ; CS:3F65  03D3
        cmp dx, ax                              ; CS:3F67  3BD0
        jna loc_3F4A                            ; CS:3F69  76DF
        ret                                     ; CS:3F6B  C3

trig_cond11_lever_on:
        push si                                 ; CS:3F6C  56
        mov si, 0A5F8h                          ; CS:3F6D  BEF8A5
        shl dx, 1                               ; CS:3F70  D1E2
        add si, dx                              ; CS:3F72  03F2
        shl dx, 1                               ; CS:3F74  D1E2
        add si, dx                              ; CS:3F76  03F2
        test byte ptr [si+4], 1                 ; CS:3F78  F6440401
        pop si                                  ; CS:3F7C  5E
        jz loc_3F80                             ; CS:3F7D  7401
        ret                                     ; CS:3F7F  C3
loc_3F80:
        mov word ptr [ds:bp+0], 0               ; CS:3F80  3EC746000000
        ret                                     ; CS:3F86  C3

trig_cond12_lever_off:
        push si                                 ; CS:3F87  56
        mov si, 0A5F8h                          ; CS:3F88  BEF8A5
        shl dx, 1                               ; CS:3F8B  D1E2
        add si, dx                              ; CS:3F8D  03F2
        shl dx, 1                               ; CS:3F8F  D1E2
        add si, dx                              ; CS:3F91  03F2
        test byte ptr [si+4], 1                 ; CS:3F93  F6440401
        pop si                                  ; CS:3F97  5E
        jnz loc_3F9B                            ; CS:3F98  7501
        ret                                     ; CS:3F9A  C3
loc_3F9B:
        mov word ptr [ds:bp+0], 0               ; CS:3F9B  3EC746000000
        ret                                     ; CS:3FA1  C3

trig_cond15_lives_gt:
        cmp dx, [g_lives]                       ; CS:3FA2  3B162402
        jnl loc_3FA9                            ; CS:3FA6  7D01
        ret                                     ; CS:3FA8  C3
loc_3FA9:
        mov word ptr [ds:bp+0], 0               ; CS:3FA9  3EC746000000
        ret                                     ; CS:3FAF  C3

trig_cond16_lives_lt:
        cmp dx, [g_lives]                       ; CS:3FB0  3B162402
        jng loc_3FB7                            ; CS:3FB4  7E01
        ret                                     ; CS:3FB6  C3
loc_3FB7:
        mov word ptr [ds:bp+0], 0               ; CS:3FB7  3EC746000000
        ret                                     ; CS:3FBD  C3

trig_cond13_score_gt:
        mov ax, dx                              ; CS:3FBE  8BC2
        mov bx, 1388h                           ; CS:3FC0  BB8813
        imul bx                                 ; CS:3FC3  F7EB
        push di                                 ; CS:3FC5  57
        push si                                 ; CS:3FC6  56
        push cx                                 ; CS:3FC7  51
        call loc_401A                           ; CS:3FC8  E84F00
        mov si, 3D4h                            ; CS:3FCB  BED403
        mov di, 3B8h                            ; CS:3FCE  BFB803
        push ds                                 ; CS:3FD1  1E
        pop es                                  ; CS:3FD2  07
        std                                     ; CS:3FD3  FD
        cmpsb                                   ; CS:3FD4  A6
        jl loc_3FEC                             ; CS:3FD5  7C15
        jg loc_3FE6                             ; CS:3FD7  7F0D
        cmpsb                                   ; CS:3FD9  A6
        jl loc_3FEC                             ; CS:3FDA  7C10
        jg loc_3FE6                             ; CS:3FDC  7F08
        cmpsb                                   ; CS:3FDE  A6
        jl loc_3FEC                             ; CS:3FDF  7C0B
        jg loc_3FE6                             ; CS:3FE1  7F03
        cmpsb                                   ; CS:3FE3  A6
        jl loc_3FEC                             ; CS:3FE4  7C06
loc_3FE6:
        mov word ptr [ds:bp+0], 0               ; CS:3FE6  3EC746000000
loc_3FEC:
        cld                                     ; CS:3FEC  FC
        pop cx                                  ; CS:3FED  59
        pop si                                  ; CS:3FEE  5E
        pop di                                  ; CS:3FEF  5F
        ret                                     ; CS:3FF0  C3

trig_cond14_score_lt:
        mov ax, dx                              ; CS:3FF1  8BC2
        mov bx, 1388h                           ; CS:3FF3  BB8813
        imul bx                                 ; CS:3FF6  F7EB
        push si                                 ; CS:3FF8  56
        push cx                                 ; CS:3FF9  51
        call loc_401A                           ; CS:3FFA  E81D00
        mov si, 3D4h                            ; CS:3FFD  BED403
        mov di, 3B8h                            ; CS:4000  BFB803
        push ds                                 ; CS:4003  1E
        pop es                                  ; CS:4004  07
        std                                     ; CS:4005  FD
        cmpsb                                   ; CS:4006  A6
        jg loc_3FEC                             ; CS:4007  7FE3
        jl loc_3FE6                             ; CS:4009  7CDB
        cmpsb                                   ; CS:400B  A6
        jg loc_3FEC                             ; CS:400C  7FDE
        jl loc_3FE6                             ; CS:400E  7CD6
        cmpsb                                   ; CS:4010  A6
        jg loc_3FEC                             ; CS:4011  7FD9
        jl loc_3FE6                             ; CS:4013  7CD1
        cmpsb                                   ; CS:4015  A6
        jg loc_3FEC                             ; CS:4016  7FD4
        jmp short loc_3FE6                      ; CS:4018  EBCC
loc_401A:
        mov si, 3D1h                            ; CS:401A  BED103
        mov word ptr [si], 0                    ; CS:401D  C7040000
        mov word ptr [si+2], 0                  ; CS:4021  C744020000
        call 1953h                              ; CS:4026  E82AD9
        ret                                     ; CS:4029  C3
loc_402A:
        ret                                     ; CS:402A  C3
        cmp byte ptr [34Fh], 0                  ; CS:402B  803E4F0300
        js loc_402A                             ; CS:4030  78F8
        mov ax, [21Eh]                          ; CS:4032  A11E02
        mov bx, [220h]                          ; CS:4035  8B1E2002
        mov cx, [222h]                          ; CS:4039  8B0E2202
        cmp cx, 0C0h                            ; CS:403D  81F9C000
        jl loc_405F                             ; CS:4041  7C1C
        sub cx, 0C0h                            ; CS:4043  81E9C000
        shl cx, 1                               ; CS:4047  D1E1
        shl cx, 1                               ; CS:4049  D1E1
        shl cx, 1                               ; CS:404B  D1E1
        shl cx, 1                               ; CS:404D  D1E1
        mov si, 0E2B6h                          ; CS:404F  BEB6E2
        add si, cx                              ; CS:4052  03F1
        shl cx, 1                               ; CS:4054  D1E1
        shl cx, 1                               ; CS:4056  D1E1
        add si, cx                              ; CS:4058  03F1
        mov cx, [si+0Ch]                        ; CS:405A  8B4C0C
        jmp short loc_406E                      ; CS:405D  EB0F
loc_405F:
        mov si, 2A4Eh                           ; CS:405F  BE4E2A
        shl cx, 1                               ; CS:4062  D1E1
        add si, cx                              ; CS:4064  03F1
        shl cx, 1                               ; CS:4066  D1E1
        shl cx, 1                               ; CS:4068  D1E1
        add si, cx                              ; CS:406A  03F1
        mov cx, [si]                            ; CS:406C  8B0C
loc_406E:
        mov di, 1E00h                           ; CS:406E  BF001E
        mov dx, cx                              ; CS:4071  8BD1
        shl dx, 1                               ; CS:4073  D1E2
        shl dx, 1                               ; CS:4075  D1E2
        shl dx, 1                               ; CS:4077  D1E2
        add di, dx                              ; CS:4079  03FA
        mov dx, 10h                             ; CS:407B  BA1000
        add dx, [ss:di]                         ; CS:407E  360315
        sar dx, 1                               ; CS:4081  D1FA
        sub ax, dx                              ; CS:4083  2BC2
        mov dx, 10h                             ; CS:4085  BA1000
        sub dx, [ss:di+2]                       ; CS:4088  362B5502
        sar dx, 1                               ; CS:408C  D1FA
        sub bx, dx                              ; CS:408E  2BDA
        mov cl, [34Fh]                          ; CS:4090  8A0E4F03
        xor ch, ch                              ; CS:4094  32ED
        add cx, 50h                             ; CS:4096  83C150
        sub ax, [g_cam_x]                       ; CS:4099  2B060A00
        sub bx, [g_cam_y]                       ; CS:409D  2B1E0C00
        mov [g_blit_x], ax                      ; CS:40A1  A30400
        mov [g_blit_y], bx                      ; CS:40A4  891E0600
        mov [g_blit_sprite_id], cx              ; CS:40A8  890E0800
        call gfx_thunk_blit_spr2                ; CS:40AC  E8BFF4
        inc byte ptr [34Fh]                     ; CS:40AF  FE064F03
        cmp byte ptr [34Fh], 7                  ; CS:40B3  803E4F0307
        jl loc_40BF                             ; CS:40B8  7C05
        mov byte ptr [34Fh], 0FFh               ; CS:40BA  C6064F03FF
loc_40BF:
        ret                                     ; CS:40BF  C3

; -----------------------------------------------------------------------------
; trapdoor_init_patch  (CS:0x40C0-0x4143)
; Applies 20 trap-door records (DS:0xA82C, {x,y,open}) to plane A and plane B
; (solidity = open XOR 1) at level load/init.
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
trapdoor_init_patch:
        mov byte ptr [37Dh], 1                  ; CS:40C0  C6067D0301
        mov si, 0A82Ch                          ; CS:40C5  BE2CA8
        mov di, 2F8Ch                           ; CS:40C8  BF8C2F
        push ds                                 ; CS:40CB  1E
        pop es                                  ; CS:40CC  07
        mov cx, 14h                             ; CS:40CD  B91400
loc_40D0:
        lodsw                                   ; CS:40D0  AD
        xchg al, ah                             ; CS:40D1  86C4
        mov dx, ax                              ; CS:40D3  8BD0
        stosw                                   ; CS:40D5  AB
        lodsw                                   ; CS:40D6  AD
        xchg al, ah                             ; CS:40D7  86C4
        mov bx, ax                              ; CS:40D9  8BD8
        stosw                                   ; CS:40DB  AB
        lodsw                                   ; CS:40DC  AD
        xchg al, ah                             ; CS:40DD  86C4
        mov bp, ax                              ; CS:40DF  8BE8
        stosw                                   ; CS:40E1  AB
        cmp dx, 0                               ; CS:40E2  83FA00
        js loc_4109                             ; CS:40E5  7822
        push di                                 ; CS:40E7  57
        xchg ax, dx                             ; CS:40E8  92
        call tile_pos_to_planea_ptr             ; CS:40E9  E8AFF6
        cmp dx, 0                               ; CS:40EC  83FA00
        jz loc_40F9                             ; CS:40EF  7408
        mov bl, [152h]                          ; CS:40F1  8A1E5201
        mov [di], bl                            ; CS:40F5  881D
        jmp short loc_40FF                      ; CS:40F7  EB06
loc_40F9:
        mov bl, [154h]                          ; CS:40F9  8A1E5401
        mov [di], bl                            ; CS:40FD  881D
loc_40FF:
        add di, 2000h                           ; CS:40FF  81C70020
        xor dl, 1                               ; CS:4103  80F201
        mov [di], dl                            ; CS:4106  8815
        pop di                                  ; CS:4108  5F
loc_4109:
        loop loc_40D0                           ; CS:4109  E2C5
        ret                                     ; CS:410B  C3
loc_410C:
        mov si, 2F8Ch                           ; CS:410C  BE8C2F
        mov cx, 14h                             ; CS:410F  B91400
loc_4112:
        cmp [si], ax                            ; CS:4112  3904
        jnz loc_411F                            ; CS:4114  7509
        cmp [si+2], bx                          ; CS:4116  395C02
        jnz loc_411F                            ; CS:4119  7504
        xor cx, cx                              ; CS:411B  33C9
        clc                                     ; CS:411D  F8
        ret                                     ; CS:411E  C3
loc_411F:
        add si, 6                               ; CS:411F  83C606
        loop loc_4112                           ; CS:4122  E2EE
        mov cx, 0FFFFh                          ; CS:4124  B9FFFF
        stc                                     ; CS:4127  F9
        ret                                     ; CS:4128  C3
        mov si, 0A82Ch                          ; CS:4129  BE2CA8
        mov cx, 14h                             ; CS:412C  B91400
loc_412F:
        cmp [si], ax                            ; CS:412F  3904
        jnz loc_413B                            ; CS:4131  7508
        cmp [si+2], bx                          ; CS:4133  395C02
        jnz loc_413B                            ; CS:4136  7503
        xor cx, cx                              ; CS:4138  33C9
        ret                                     ; CS:413A  C3
loc_413B:
        add si, 6                               ; CS:413B  83C606
        loop loc_412F                           ; CS:413E  E2EF
        mov cx, 0FFFFh                          ; CS:4140  B9FFFF
        ret                                     ; CS:4143  C3

trig_act07_gate_open:
        mov ax, [di+0Ch]                        ; CS:4144  8B450C
        mov bx, [di+0Eh]                        ; CS:4147  8B5D0E
        call loc_410C                           ; CS:414A  E8BFFF
        jc loc_417F                             ; CS:414D  7230
        mov word ptr [si+4], 1                  ; CS:414F  C744040100
        mov si, 3004h                           ; CS:4154  BE0430
        sar ax, 1                               ; CS:4157  D1F8
        sar ax, 1                               ; CS:4159  D1F8
        sar ax, 1                               ; CS:415B  D1F8
        sar ax, 1                               ; CS:415D  D1F8
        sar ax, 1                               ; CS:415F  D1F8
        shl bx, 1                               ; CS:4161  D1E3
        shl bx, 1                               ; CS:4163  D1E3
        shl bx, 1                               ; CS:4165  D1E3
        add si, ax                              ; CS:4167  03F0
        add si, bx                              ; CS:4169  03F3
        mov al, [152h]                          ; CS:416B  A05201
        mov [si], al                            ; CS:416E  8804
        add si, 2000h                           ; CS:4170  81C60020
        mov byte ptr [si], 0                    ; CS:4174  C60400
        push ax                                 ; CS:4177  50
        mov ax, 548h                            ; CS:4178  B84805
        call snd_play_sfx_thunk                 ; CS:417B  E84CE1
        pop ax                                  ; CS:417E  58
loc_417F:
        ret                                     ; CS:417F  C3

trig_act08_gate_close:
        mov ax, [di+0Ch]                        ; CS:4180  8B450C
        mov bx, [di+0Eh]                        ; CS:4183  8B5D0E
        call loc_410C                           ; CS:4186  E883FF
        js loc_417F                             ; CS:4189  78F4
        mov word ptr [si+4], 0                  ; CS:418B  C744040000
        mov si, 3004h                           ; CS:4190  BE0430
        sar ax, 1                               ; CS:4193  D1F8
        sar ax, 1                               ; CS:4195  D1F8
        sar ax, 1                               ; CS:4197  D1F8
        sar ax, 1                               ; CS:4199  D1F8
        sar ax, 1                               ; CS:419B  D1F8
        shl bx, 1                               ; CS:419D  D1E3
        shl bx, 1                               ; CS:419F  D1E3
        shl bx, 1                               ; CS:41A1  D1E3
        add si, ax                              ; CS:41A3  03F0
        add si, bx                              ; CS:41A5  03F3
        mov al, [154h]                          ; CS:41A7  A05401
        mov [si], al                            ; CS:41AA  8804
        add si, 2000h                           ; CS:41AC  81C60020
        mov byte ptr [si], 1                    ; CS:41B0  C60401
        push ax                                 ; CS:41B3  50
        mov ax, 52Eh                            ; CS:41B4  B82E05
        call snd_play_sfx_thunk                 ; CS:41B7  E810E1
        pop ax                                  ; CS:41BA  58
        ret                                     ; CS:41BB  C3

gate_state_init:
        mov si, 8F68h                           ; CS:41BC  BE688F
        mov ax, 0FFFFh                          ; CS:41BF  B8FFFF
        mov cx, 0Ah                             ; CS:41C2  B90A00
        sub bx, bx                              ; CS:41C5  2BDB
loc_41C7:
        mov [bx+si], ax                         ; CS:41C7  8900
        mov [bx+si+2], ax                       ; CS:41C9  894002
        mov [bx+si+4], ax                       ; CS:41CC  894004
        add bx, 8                               ; CS:41CF  83C308
        loop loc_41C7                           ; CS:41D2  E2F3
        mov si, 3004h                           ; CS:41D4  BE0430
        lea di, [si+2000h]                      ; CS:41D7  8DBC0020
        push ds                                 ; CS:41DB  1E
        pop es                                  ; CS:41DC  07
        mov cx, 2000h                           ; CS:41DD  B90020
        mov dl, [14Eh]                          ; CS:41E0  8A164E01
        mov dh, [150h]                          ; CS:41E4  8A365001
loc_41E8:
        lodsb                                   ; CS:41E8  AC
        cmp al, dl                              ; CS:41E9  3AC2
        jz loc_41F1                             ; CS:41EB  7404
        cmp al, dh                              ; CS:41ED  3AC6
        jnz loc_421E                            ; CS:41EF  752D
loc_41F1:
        mov byte ptr [di], 1                    ; CS:41F1  C60501
        mov byte ptr [di+80h], 1                ; CS:41F4  C685800001
        mov byte ptr [di+100h], 1               ; CS:41F9  C685000101
        mov [si-1], dh                          ; CS:41FE  8874FF
        add dh, 0Ah                             ; CS:4201  80C60A
        mov [si+7Fh], dh                        ; CS:4204  88747F
        add dh, 0Ah                             ; CS:4207  80C60A
        mov [si+0FFh], dh                       ; CS:420A  88B4FF00
        sub dh, 14h                             ; CS:420E  80EE14
        mov al, [156h]                          ; CS:4211  A05601
        mov [si], al                            ; CS:4214  8804
        mov [si+80h], al                        ; CS:4216  88848000
        mov [si+100h], al                       ; CS:421A  88840001
loc_421E:
        inc di                                  ; CS:421E  47
        loop loc_41E8                           ; CS:421F  E2C7
        ret                                     ; CS:4221  C3
        mov si, 8F68h                           ; CS:4222  BE688F
        mov cx, 0Ah                             ; CS:4225  B90A00
loc_4228:
        cmp word ptr [si+4], 0                  ; CS:4228  837C0400
        jns loc_4234                            ; CS:422C  7906
loc_422E:
        add si, 8                               ; CS:422E  83C608
        loop loc_4228                           ; CS:4231  E2F5
        ret                                     ; CS:4233  C3
loc_4234:
        mov ax, [si]                            ; CS:4234  8B04
        mov bx, [si+2]                          ; CS:4236  8B5C02
        sub ax, [g_cam_x]                       ; CS:4239  2B060A00
        sub bx, [g_cam_y]                       ; CS:423D  2B1E0C00
        mov [g_blit_x], ax                      ; CS:4241  A30400
        mov [g_blit_y], bx                      ; CS:4244  891E0600
        mov ax, [1AAh]                          ; CS:4248  A1AA01
        mov [g_blit_sprite_id], ax              ; CS:424B  A30800
        push cx                                 ; CS:424E  51
        push si                                 ; CS:424F  56
        call gfx_thunk_blit_spr1                ; CS:4250  E816F3
        pop si                                  ; CS:4253  5E
        pop cx                                  ; CS:4254  59
        jmp short loc_422E                      ; CS:4255  EBD7
loc_4257:
        push di                                 ; CS:4257  57
        push cx                                 ; CS:4258  51
        mov di, 8F68h                           ; CS:4259  BF688F
        mov cx, 0Ah                             ; CS:425C  B90A00
loc_425F:
        cmp ax, [di]                            ; CS:425F  3B05
        jnz loc_4268                            ; CS:4261  7505
        cmp bx, [di+2]                          ; CS:4263  3B5D02
        jz loc_4270                             ; CS:4266  7408
loc_4268:
        add di, 8                               ; CS:4268  83C708
        loop loc_425F                           ; CS:426B  E2F2
        pop cx                                  ; CS:426D  59
        pop di                                  ; CS:426E  5F
        ret                                     ; CS:426F  C3
loc_4270:
        pop cx                                  ; CS:4270  59
        pop di                                  ; CS:4271  5F
        add sp, 2                               ; CS:4272  83C402
        ret                                     ; CS:4275  C3

; -----------------------------------------------------------------------------
; trig_act02_door_open / trig_act09_door_close  (CS:0x4276-0x434D)
; Opens (plane B = 0) or closes (plane B = 1) a 2x3 door footprint in plane A/B.
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
trig_act02_door_open:
        mov ax, [di+0Ch]                        ; CS:4276  8B450C
        mov bx, [di+0Eh]                        ; CS:4279  8B5D0E
        add bx, 8                               ; CS:427C  83C308
        and ax, 0FFE0h                          ; CS:427F  25E0FF
        and bx, 0FFF0h                          ; CS:4282  83E3F0
        add ax, 0Ch                             ; CS:4285  050C00
        call loc_4294                           ; CS:4288  E80900
        push ax                                 ; CS:428B  50
        mov ax, 537h                            ; CS:428C  B83705
        call snd_play_sfx_thunk                 ; CS:428F  E838E0
        pop ax                                  ; CS:4292  58
        ret                                     ; CS:4293  C3
loc_4294:
        push si                                 ; CS:4294  56
        mov si, 3004h                           ; CS:4295  BE0430
        and ax, 0FFE0h                          ; CS:4298  25E0FF
        sar ax, 1                               ; CS:429B  D1F8
        sar ax, 1                               ; CS:429D  D1F8
        sar ax, 1                               ; CS:429F  D1F8
        sar ax, 1                               ; CS:42A1  D1F8
        sar ax, 1                               ; CS:42A3  D1F8
        shl bx, 1                               ; CS:42A5  D1E3
        shl bx, 1                               ; CS:42A7  D1E3
        shl bx, 1                               ; CS:42A9  D1E3
        add si, ax                              ; CS:42AB  03F0
        add si, bx                              ; CS:42AD  03F3
        mov al, [14Eh]                          ; CS:42AF  A04E01
        mov [si], al                            ; CS:42B2  8804
        inc al                                  ; CS:42B4  FEC0
        mov [si+1], al                          ; CS:42B6  884401
        add al, 9                               ; CS:42B9  0409
        mov [si+80h], al                        ; CS:42BB  88848000
        inc al                                  ; CS:42BF  FEC0
        mov [si+81h], al                        ; CS:42C1  88848100
        add al, 9                               ; CS:42C5  0409
        mov [si+100h], al                       ; CS:42C7  88840001
        inc al                                  ; CS:42CB  FEC0
        mov [si+101h], al                       ; CS:42CD  88840101
        add si, 2000h                           ; CS:42D1  81C60020
        xor al, al                              ; CS:42D5  32C0
        mov [si], al                            ; CS:42D7  8804
        add si, 80h                             ; CS:42D9  81C68000
        mov [si], al                            ; CS:42DD  8804
        add si, 80h                             ; CS:42DF  81C68000
        mov [si], al                            ; CS:42E3  8804
        pop si                                  ; CS:42E5  5E
        ret                                     ; CS:42E6  C3

trig_act09_door_close:
        mov ax, [di+0Ch]                        ; CS:42E7  8B450C
        mov bx, [di+0Eh]                        ; CS:42EA  8B5D0E
        add bx, 8                               ; CS:42ED  83C308
        and ax, 0FFE0h                          ; CS:42F0  25E0FF
        and bx, 0FFF0h                          ; CS:42F3  83E3F0
        push di                                 ; CS:42F6  57
        mov di, 3004h                           ; CS:42F7  BF0430
        and ax, 0FFE0h                          ; CS:42FA  25E0FF
        sar ax, 1                               ; CS:42FD  D1F8
        sar ax, 1                               ; CS:42FF  D1F8
        sar ax, 1                               ; CS:4301  D1F8
        sar ax, 1                               ; CS:4303  D1F8
        sar ax, 1                               ; CS:4305  D1F8
        shl bx, 1                               ; CS:4307  D1E3
        shl bx, 1                               ; CS:4309  D1E3
        shl bx, 1                               ; CS:430B  D1E3
        add di, ax                              ; CS:430D  03F8
        add di, bx                              ; CS:430F  03FB
        mov al, [150h]                          ; CS:4311  A05001
        mov [di], al                            ; CS:4314  8805
        add al, 0Ah                             ; CS:4316  040A
        mov [di+80h], al                        ; CS:4318  88858000
        add al, 0Ah                             ; CS:431C  040A
        mov [di+100h], al                       ; CS:431E  88850001
        inc di                                  ; CS:4322  47
        mov al, [156h]                          ; CS:4323  A05601
        mov [di], al                            ; CS:4326  8805
        mov [di+80h], al                        ; CS:4328  88858000
        mov [di+100h], al                       ; CS:432C  88850001
        add di, 1FFFh                           ; CS:4330  81C7FF1F
        mov al, 1                               ; CS:4334  B001
        mov [di], al                            ; CS:4336  8805
        add di, 80h                             ; CS:4338  81C78000
        mov [di], al                            ; CS:433C  8805
        add di, 80h                             ; CS:433E  81C78000
        mov [di], al                            ; CS:4342  8805
        pop di                                  ; CS:4344  5F
        push ax                                 ; CS:4345  50
        mov ax, 53Fh                            ; CS:4346  B83F05
        call snd_play_sfx_thunk                 ; CS:4349  E87EDF
        pop ax                                  ; CS:434C  58
        ret                                     ; CS:434D  C3

CODE    ENDS
        END
