; =============================================================================
; asm/06_barriers_and_guardians.asm
; GODS (DOS) — Destructible-Block Queue, Line-Barrier Obstacles (Sel 7-10),
;              Guardian/Hazard Helpers & Master Level Init (CS:0x8C34)
; Target: Borland TASM 2.0 (16-bit 8086 real mode, JUMPS /m)
; Source: game/GAME.EXE via analysis/disasm/cs_full.asm (linear = CS + 0x10000)
; Note:   CS:0x7B67 is a 1-byte 0x00 alignment pad before sub_7B68
; =============================================================================
; RANGE: 0x73EC-0x8FEE

        .8086
        JUMPS
        INCLUDE include/driver_api.inc
        INCLUDE include/constants.inc
        INCLUDE include/structs.inc

CODE    SEGMENT PUBLIC 'CODE'
        ASSUME CS:CODE


; -----------------------------------------------------------------------------
; destr_queue_push  (CS:0x73EC-0x743D)
; Enqueues a destructible-block tile break into g_destr_queue (DS:0xD0C6,
; 40 x 6B), increments g_destr_queue_cnt, and arms smc_gate_7500 (NOP).
; Ref: docs/destructible-and-hazards.md [PROVEN]
; -----------------------------------------------------------------------------
destr_queue_push:
        push si                                 ; CS:73EC  56
        push ax                                 ; CS:73ED  50
        push bx                                 ; CS:73EE  53
        push cx                                 ; CS:73EF  51
        call destr_block_damage                 ; CS:73F0  E84B00
        mov si, 0D0C6h                          ; CS:73F3  BEC6D0
        mov cx, 28h                             ; CS:73F6  B92800
loc_73F9:
        cmp word ptr [si], 0                    ; CS:73F9  833C00
        js loc_7408                             ; CS:73FC  780A
        add si, 6                               ; CS:73FE  83C606
        loop loc_73F9                           ; CS:7401  E2F6
        pop cx                                  ; CS:7403  59
        pop bx                                  ; CS:7404  5B
        pop ax                                  ; CS:7405  58
        pop si                                  ; CS:7406  5E
        ret                                     ; CS:7407  C3
loc_7408:
        mov ax, bp                              ; CS:7408  8BC5
        sub ax, 5004h                           ; CS:740A  2D0450
        mov bx, ax                              ; CS:740D  8BD8
        and bx, 0FF80h                          ; CS:740F  83E380
        and ax, 7Fh                             ; CS:7412  257F00
        shl ax, 1                               ; CS:7415  D1E0
        shl ax, 1                               ; CS:7417  D1E0
        shl ax, 1                               ; CS:7419  D1E0
        shl ax, 1                               ; CS:741B  D1E0
        shl ax, 1                               ; CS:741D  D1E0
        shr bx, 1                               ; CS:741F  D1EB
        shr bx, 1                               ; CS:7421  D1EB
        shr bx, 1                               ; CS:7423  D1EB
        mov [si], ax                            ; CS:7425  8904
        mov [si+2], bx                          ; CS:7427  895C02
        mov word ptr [si+4], 0FFFFh             ; CS:742A  C74404FFFF
        inc byte ptr [g_destr_queue_cnt]        ; CS:742F  FE06C003
        mov byte ptr [cs:smc_gate_7500], 90h    ; CS:7433  2EC606007590  | SMC -> smc_gate_7500
loc_7439:
        pop cx                                  ; CS:7439  59
        pop bx                                  ; CS:743A  5B
        pop ax                                  ; CS:743B  58
        pop si                                  ; CS:743C  5E
        ret                                     ; CS:743D  C3

; -----------------------------------------------------------------------------
; destr_block_damage  (CS:0x743E-0x74CC)
; Applies weapon damage to a destructible block in world != 3.
; Ref: docs/destructible-and-hazards.md [PROVEN]
; -----------------------------------------------------------------------------
destr_block_damage:
        push si                                 ; CS:743E  56
        push ax                                 ; CS:743F  50
        push bx                                 ; CS:7440  53
        push cx                                 ; CS:7441  51
        mov ax, bp                              ; CS:7442  8BC5
        sub ax, 5004h                           ; CS:7444  2D0450
        mov bx, ax                              ; CS:7447  8BD8
        and bx, 0FF80h                          ; CS:7449  83E380
        and ax, 7Fh                             ; CS:744C  257F00
        shl ax, 1                               ; CS:744F  D1E0
        shl ax, 1                               ; CS:7451  D1E0
        shl ax, 1                               ; CS:7453  D1E0
        shl ax, 1                               ; CS:7455  D1E0
        shl ax, 1                               ; CS:7457  D1E0
        shr bx, 1                               ; CS:7459  D1EB
        shr bx, 1                               ; CS:745B  D1EB
        shr bx, 1                               ; CS:745D  D1EB
        mov cx, 28h                             ; CS:745F  B92800
        mov si, 0D0C6h                          ; CS:7462  BEC6D0
loc_7465:
        cmp ax, [si]                            ; CS:7465  3B04
        jnz loc_7474                            ; CS:7467  750B
        cmp bx, [si+2]                          ; CS:7469  3B5C02
        jnz loc_7474                            ; CS:746C  7506
        cmp word ptr [si+4], 0                  ; CS:746E  837C0400
        js loc_747E                             ; CS:7472  780A
loc_7474:
        add si, 6                               ; CS:7474  83C606
        loop loc_7465                           ; CS:7477  E2EC
        pop cx                                  ; CS:7479  59
        pop bx                                  ; CS:747A  5B
        pop ax                                  ; CS:747B  58
        pop si                                  ; CS:747C  5E
        ret                                     ; CS:747D  C3
loc_747E:
        pop cx                                  ; CS:747E  59
        pop bx                                  ; CS:747F  5B
        pop ax                                  ; CS:7480  58
        pop dx                                  ; CS:7481  5A
        xchg dx, si                             ; CS:7482  87D6
        mov ax, [si+8]                          ; CS:7484  8B4408
        xchg dx, si                             ; CS:7487  87D6
        cmp byte ptr [33Fh], 0                  ; CS:7489  803E3F0300
        jnz loc_7494                            ; CS:748E  7504
        mov bx, [0DD10h]                        ; CS:7490  8B1E10DD
loc_7494:
        cmp byte ptr [33Fh], 1                  ; CS:7494  803E3F0301
        jnz loc_749F                            ; CS:7499  7504
        mov bx, [0DDA2h]                        ; CS:749B  8B1EA2DD
loc_749F:
        cmp byte ptr [33Fh], 2                  ; CS:749F  803E3F0302
        jnz loc_74AA                            ; CS:74A4  7504
        mov bx, [0DE34h]                        ; CS:74A6  8B1E34DE
loc_74AA:
        cmp bl, 0Ah                             ; CS:74AA  80FB0A
        jnz loc_74B2                            ; CS:74AD  7503
        add ax, 32h                             ; CS:74AF  053200
loc_74B2:
        sub [si+4], ax                          ; CS:74B2  294404
        cmp word ptr [si+4], 0FF38h             ; CS:74B5  817C0438FF
        jl loc_74C2                             ; CS:74BA  7C06
        mov si, dx                              ; CS:74BC  8BF2
        pop ax                                  ; CS:74BE  58
        jmp loc_7439                            ; CS:74BF  E977FF
loc_74C2:
        mov word ptr [si+4], 0                  ; CS:74C2  C744040000
        mov si, dx                              ; CS:74C7  8BF2
        pop ax                                  ; CS:74C9  58
        jmp loc_7439                            ; CS:74CA  E96CFF

destr_clear_state:
        mov di, 0D0C6h                          ; CS:74CD  BFC6D0
        mov cx, 78h                             ; CS:74D0  B97800
        mov ax, 0FFFFh                          ; CS:74D3  B8FFFF
        push ds                                 ; CS:74D6  1E
        pop es                                  ; CS:74D7  07
        rep stosw                               ; CS:74D8  F3AB
        ret                                     ; CS:74DA  C3

destr_restore_state:
        mov bp, 46B0h                           ; CS:74DB  BDB046
        mov cx, 64h                             ; CS:74DE  B96400
loc_74E1:
        mov di, [bp+0]                          ; CS:74E1  8B7E00
        cmp di, 0FFFFh                          ; CS:74E4  83FFFF
        jz loc_74FA                             ; CS:74E7  7411
        mov si, di                              ; CS:74E9  8BF7
        sub si, 2000h                           ; CS:74EB  81EE0020
        mov byte ptr [si], 6Dh                  ; CS:74EF  C6046D
        mov byte ptr [di], 1                    ; CS:74F2  C60501
        mov word ptr [bp+0], 0FFFFh             ; CS:74F5  C74600FFFF
loc_74FA:
        add bp, 4                               ; CS:74FA  83C504
        loop loc_74E1                           ; CS:74FD  E2E2
        ret                                     ; CS:74FF  C3

; -----------------------------------------------------------------------------
; smc_gate_7500  (CS:0x7500-0x75A8)
; Self-modifying NOP/RET gate for destructible-block per-tick animation.
; -----------------------------------------------------------------------------
smc_gate_7500:
        ret                                     ; CS:7500  C3
        cmp byte ptr [g_destr_queue_cnt], 0     ; CS:7501  803EC00300
        jnz loc_750E                            ; CS:7506  7506
        mov byte ptr [cs:smc_gate_7500], 0C3h   ; CS:7508  2EC6060075C3  | SMC -> smc_gate_7500
loc_750E:
        mov cx, 28h                             ; CS:750E  B92800
        mov si, 0D0C6h                          ; CS:7511  BEC6D0
loc_7514:
        cmp word ptr [si], 0                    ; CS:7514  833C00
        js loc_7560                             ; CS:7517  7847
        mov ax, [si]                            ; CS:7519  8B04
        sub ax, [g_cam_x]                       ; CS:751B  2B060A00
        mov [g_blit_x], ax                      ; CS:751F  A30400
        mov ax, [si+2]                          ; CS:7522  8B4402
        sub ax, [g_cam_y]                       ; CS:7525  2B060C00
        mov [g_blit_y], ax                      ; CS:7529  A30600
        mov ax, [si+4]                          ; CS:752C  8B4404
        or ax, ax                               ; CS:752F  0BC0
        js loc_7560                             ; CS:7531  782D
        add ax, [158h]                          ; CS:7533  03065801
        mov [g_blit_sprite_id], ax              ; CS:7537  A30800
        push si                                 ; CS:753A  56
        push cx                                 ; CS:753B  51
        call gfx_thunk_blit_spr1                ; CS:753C  E82AC0
        pop cx                                  ; CS:753F  59
        pop si                                  ; CS:7540  5E
        inc byte ptr [g_destr_queue_cnt]        ; CS:7541  FE06C003
        cmp byte ptr [g_tick_flip], 0           ; CS:7545  803E6C0300
        jz loc_7560                             ; CS:754A  7414
        inc word ptr [si+4]                     ; CS:754C  FF4404
        cmp word ptr [si+4], 3                  ; CS:754F  837C0403
        jng loc_7560                            ; CS:7553  7E0B
        call loc_7566                           ; CS:7555  E80E00
        mov word ptr [si], 0FFFFh               ; CS:7558  C704FFFF
        dec byte ptr [g_destr_queue_cnt]        ; CS:755C  FE0EC003
loc_7560:
        add si, 6                               ; CS:7560  83C606
        loop loc_7514                           ; CS:7563  E2AF
        ret                                     ; CS:7565  C3
loc_7566:
        mov bx, [si]                            ; CS:7566  8B1C
        mov dx, [si+2]                          ; CS:7568  8B5402
        and bx, 0FFE0h                          ; CS:756B  83E3E0
        and dx, 0FFF0h                          ; CS:756E  83E2F0
        mov di, 5004h                           ; CS:7571  BF0450
        sar bx, 1                               ; CS:7574  D1FB
        sar bx, 1                               ; CS:7576  D1FB
        sar bx, 1                               ; CS:7578  D1FB
        sar bx, 1                               ; CS:757A  D1FB
        sar bx, 1                               ; CS:757C  D1FB
        shl dx, 1                               ; CS:757E  D1E2
        shl dx, 1                               ; CS:7580  D1E2
        shl dx, 1                               ; CS:7582  D1E2
        add di, bx                              ; CS:7584  03FB
        add di, dx                              ; CS:7586  03FA
        mov bl, 63h                             ; CS:7588  B363
        mov bp, 46B0h                           ; CS:758A  BDB046
loc_758D:
        cmp word ptr [bp+0], 0                  ; CS:758D  837E0000
        js loc_759B                             ; CS:7591  7808
        add bp, 4                               ; CS:7593  83C504
        dec bl                                  ; CS:7596  FECB
        jns loc_758D                            ; CS:7598  79F3
        ret                                     ; CS:759A  C3
loc_759B:
        mov [bp+0], di                          ; CS:759B  897E00
        mov byte ptr [di], 0                    ; CS:759E  C60500
        sub di, 2000h                           ; CS:75A1  81EF0020
        mov byte ptr [di], 1                    ; CS:75A5  C60501
        ret                                     ; CS:75A8  C3

barrier_pool_reset:
        push ds                                 ; CS:75A9  1E
        pop es                                  ; CS:75AA  07
        mov di, 1CA6h                           ; CS:75AB  BFA61C
        mov si, 1EFEh                           ; CS:75AE  BEFE1E
        mov cx, 19h                             ; CS:75B1  B91900
        mov ax, 0FFFFh                          ; CS:75B4  B8FFFF
loc_75B7:
        mov [di], ax                            ; CS:75B7  8905
        mov [di+2], ax                          ; CS:75B9  894502
        mov [di+4], al                          ; CS:75BC  884504
        add di, 18h                             ; CS:75BF  83C718
        loop loc_75B7                           ; CS:75C2  E2F3
        mov cx, 32h                             ; CS:75C4  B93200

barrier_restore_planeb:
        mov di, [si]                            ; CS:75C7  8B3C
        or di, di                               ; CS:75C9  0BFF
        jz loc_75E0                             ; CS:75CB  7413
        mov al, [si+2]                          ; CS:75CD  8A4402
        mov [di], al                            ; CS:75D0  8805
        mov word ptr [si], 0                    ; CS:75D2  C7040000
        mov word ptr [si+2], 0                  ; CS:75D6  C744020000
        add si, 4                               ; CS:75DB  83C604
        loop barrier_restore_planeb             ; CS:75DE  E2E7
loc_75E0:
        ret                                     ; CS:75E0  C3
        mov di, 46B0h                           ; CS:75E1  BFB046
        mov ax, 0FFFFh                          ; CS:75E4  B8FFFF
        mov cx, 0C8h                            ; CS:75E7  B9C800
        push ss                                 ; CS:75EA  16
        pop es                                  ; CS:75EB  07
        rep stosw                               ; CS:75EC  F3AB
        ret                                     ; CS:75EE  C3

barrier_init_75EF:
        mov di, 1EFEh                           ; CS:75EF  BFFE1E
        mov cx, 64h                             ; CS:75F2  B96400
        xor ax, ax                              ; CS:75F5  33C0
        push ds                                 ; CS:75F7  1E
        pop es                                  ; CS:75F8  07
        rep stosw                               ; CS:75F9  F3AB
        ret                                     ; CS:75FB  C3

; -----------------------------------------------------------------------------
; planeb_sel07..10_barrier / barrier_arm_common  (CS:0x75FC-0x7679)
; Selectors 7..10 share one arm routine (CX = sel - 7). Indexes 25-entry
; g_barrier_def_tbl (DS:0xA8A4, stride 0x1C), consumes event, arms smc_gate_767A,
; clears DI+5, dispatches type handler (78C2), and seeds Bresenham walker (7A2A).
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
planeb_sel07_barrier:
        sub cx, cx                              ; CS:75FC  2BC9
        jmp short barrier_arm_common            ; CS:75FE  EB0D

planeb_sel08_barrier:
        mov cx, 1                               ; CS:7600  B90100
        jmp short barrier_arm_common            ; CS:7603  EB08

planeb_sel09_barrier:
        mov cx, 2                               ; CS:7605  B90200
        jmp short barrier_arm_common            ; CS:7608  EB03

planeb_sel10_barrier:
        mov cx, 3                               ; CS:760A  B90300

barrier_arm_common:
        mov ax, [si+2]                          ; CS:760D  8B4402
        mov bx, ax                              ; CS:7610  8BD8
        mov di, 0A8A4h                          ; CS:7612  BFA4A8
        mov dl, 1Ch                             ; CS:7615  B21C
        mul dl                                  ; CS:7617  F6E2
        add di, ax                              ; CS:7619  03F8
        mov ax, [di+6]                          ; CS:761B  8B4506
        or ax, [di+0Ah]                         ; CS:761E  0B450A
        or ax, [di+0Eh]                         ; CS:7621  0B450E
        or ax, [di+12h]                         ; CS:7624  0B4512
        jnz loc_762A                            ; CS:7627  7501
        ret                                     ; CS:7629  C3
loc_762A:
        mov word ptr [si], 0FFFFh               ; CS:762A  C704FFFF
        mov ax, [si+2]                          ; CS:762E  8B4402
        inc byte ptr [g_barrier_active_cnt]     ; CS:7631  FE066403
        mov byte ptr [cs:smc_gate_767A], 90h    ; CS:7635  2EC6067A7690  | SMC -> smc_gate_767A
        mov si, di                              ; CS:763B  8BF7
        mov di, 1CA6h                           ; CS:763D  BFA61C
        mov bx, ax                              ; CS:7640  8BD8
        mov dl, 18h                             ; CS:7642  B218
        mul dl                                  ; CS:7644  F6E2
        add di, ax                              ; CS:7646  03F8
        cmp byte ptr [di+4], 0                  ; CS:7648  807D0400
        js loc_7655                             ; CS:764C  7807
        mov ax, [di]                            ; CS:764E  8B05
        mov bx, [di+2]                          ; CS:7650  8B5D02
        jmp short loc_765A                      ; CS:7653  EB05
loc_7655:
        mov ax, [si]                            ; CS:7655  8B04
        mov bx, [si+2]                          ; CS:7657  8B5C02
loc_765A:
        mov dl, [si+5]                          ; CS:765A  8A5405
        sub dh, dh                              ; CS:765D  2AF6
        inc dl                                  ; CS:765F  FEC2
        mov [g_barrier_step_budget], dx         ; CS:7661  8916F001
        mov byte ptr [di+5], 0                  ; CS:7665  C6450500
        call barrier_type_dispatch              ; CS:7669  E85602
        push di                                 ; CS:766C  57
        add di, 6                               ; CS:766D  83C706
        call barrier_bresenham_seed             ; CS:7670  E8B703
        pop di                                  ; CS:7673  5F
        mov [di], ax                            ; CS:7674  8905
        mov [di+2], bx                          ; CS:7676  895D02
        ret                                     ; CS:7679  C3

; -----------------------------------------------------------------------------
; smc_gate_767A  (CS:0x767A-0x771F)  [line-barrier per-frame rescan]
; Self-modifying NOP/RET gate. Restores previous frame's plane-B stamps from
; DS:0x1EFE, then walks all 25 slots in DS:0x1CA6 (hit test, stamp, draw grid).
; Called from main_tick (0x01F2), player_death_driver (0x09C7), CS:0x9260.
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
smc_gate_767A:
        nop                                     ; CS:767A  90
        cmp byte ptr [g_barrier_active_cnt], 0  ; CS:767B  803E640300
        jnz loc_768F                            ; CS:7680  750D
        mov byte ptr [cs:smc_gate_767A], 0C3h   ; CS:7682  2EC6067A76C3  | SMC -> smc_gate_767A
        mov byte ptr [g_barrier_hit_flag], 0    ; CS:7688  C606950300
        jmp short loc_770C                      ; CS:768D  EB7D
loc_768F:
        mov al, [g_barrier_hit_flag]            ; CS:768F  A09503
        push ax                                 ; CS:7692  50
        mov byte ptr [g_barrier_hit_flag], 0    ; CS:7693  C606950300
        mov cx, 32h                             ; CS:7698  B93200
        mov si, 1EFEh                           ; CS:769B  BEFE1E
        mov [g_barrier_restore_cnt], si         ; CS:769E  89362C02
        call barrier_restore_planeb             ; CS:76A2  E822FF
        mov di, 1CA6h                           ; CS:76A5  BFA61C
        mov si, 0A8A4h                          ; CS:76A8  BEA4A8
        mov ax, 18h                             ; CS:76AB  B81800
        mov word ptr [ss:428h], 18h             ; CS:76AE  36C70628041800
        mov byte ptr [ss:434h], 0               ; CS:76B5  36C606340400
loc_76BB:
        cmp byte ptr [di+4], 0                  ; CS:76BB  807D0400
        js loc_76E5                             ; CS:76BF  7824
        push si                                 ; CS:76C1  56
        push di                                 ; CS:76C2  57
        les ax, word ptr [di]                   ; CS:76C3  C405
        push ax                                 ; CS:76C5  50
        push es                                 ; CS:76C6  06
        call barrier_step_slot                  ; CS:76C7  E87B01
        pop bx                                  ; CS:76CA  5B
        pop ax                                  ; CS:76CB  58
        pop di                                  ; CS:76CC  5F
        pop si                                  ; CS:76CD  5E
        cmp ax, [di]                            ; CS:76CE  3B05
        jnz loc_76D7                            ; CS:76D0  7505
        cmp bx, [di+2]                          ; CS:76D2  3B5D02
        jz loc_76DA                             ; CS:76D5  7403
loc_76D7:
        call barrier_hero_hittest               ; CS:76D7  E84600
loc_76DA:
        mov ax, [di]                            ; CS:76DA  8B05
        mov bx, [di+2]                          ; CS:76DC  8B5D02
        call barrier_stamp_planeb               ; CS:76DF  E8F400
        call barrier_draw_grid                  ; CS:76E2  E89400
loc_76E5:
        add di, 18h                             ; CS:76E5  83C718
        add si, 1Ch                             ; CS:76E8  83C61C
        inc byte ptr [ss:434h]                  ; CS:76EB  36FE063404
        dec word ptr [ss:428h]                  ; CS:76F0  36FF0E2804
        jns loc_76BB                            ; CS:76F5  79C4
        pop ax                                  ; CS:76F7  58
        cmp byte ptr [g_barrier_hit_flag], 0    ; CS:76F8  803E950300
        jz loc_770C                             ; CS:76FD  740D
        or al, al                               ; CS:76FF  0AC0
        jnz loc_770B                            ; CS:7701  7508
        push ax                                 ; CS:7703  50
        mov ax, 8C5h                            ; CS:7704  B8C508
        call snd_play_sfx_thunk                 ; CS:7707  E8C0AB
        pop ax                                  ; CS:770A  58
loc_770B:
        ret                                     ; CS:770B  C3
loc_770C:
        cmp byte ptr [85h], 2                   ; CS:770C  803E850002
        jnz loc_771A                            ; CS:7711  7507
        cmp byte ptr [3DFh], 0                  ; CS:7713  803EDF0300
        jnz loc_771F                            ; CS:7718  7505
loc_771A:
        mov al, 0C5h                            ; CS:771A  B0C5
        call snd_stop_sfx_thunk                 ; CS:771C  E8B7AB
loc_771F:
        ret                                     ; CS:771F  C3

barrier_hero_hittest:
        mov ax, [di]                            ; CS:7720  8B05
        mov bx, [di+2]                          ; CS:7722  8B5D02
        sub ax, [g_cam_x]                       ; CS:7725  2B060A00
        sub bx, [g_cam_y]                       ; CS:7729  2B1E0C00
        cmp ax, 0FFE0h                          ; CS:772D  3DE0FF
        jng loc_7748                            ; CS:7730  7E16
        cmp ax, 160h                            ; CS:7732  3D6001
        jg loc_7747                             ; CS:7735  7F10
        cmp bx, 0FFF0h                          ; CS:7737  83FBF0
        jng loc_7748                            ; CS:773A  7E0C
        cmp bx, 0C0h                            ; CS:773C  81FBC000
        jg loc_7747                             ; CS:7740  7F05
        mov byte ptr [g_barrier_hit_flag], 0FFh ; CS:7742  C6069503FF
loc_7747:
        ret                                     ; CS:7747  C3
loc_7748:
        mov cl, [si+1Ah]                        ; CS:7748  8A4C1A
        xor ch, ch                              ; CS:774B  32ED
        mov dl, [si+1Bh]                        ; CS:774D  8A541B
        and dx, 7                               ; CS:7750  83E207
        shl cx, 1                               ; CS:7753  D1E1
        shl cx, 1                               ; CS:7755  D1E1
        shl cx, 1                               ; CS:7757  D1E1
        shl cx, 1                               ; CS:7759  D1E1
        shl cx, 1                               ; CS:775B  D1E1
        shl dx, 1                               ; CS:775D  D1E2
        shl dx, 1                               ; CS:775F  D1E2
        shl dx, 1                               ; CS:7761  D1E2
        shl dx, 1                               ; CS:7763  D1E2
        add cx, ax                              ; CS:7765  03C8
        add dx, bx                              ; CS:7767  03D3
        cmp cx, 0FFE0h                          ; CS:7769  83F9E0
        jng loc_7747                            ; CS:776C  7ED9
        cmp dx, 0FFF0h                          ; CS:776E  83FAF0
        jng loc_7747                            ; CS:7771  7ED4
        mov byte ptr [g_barrier_hit_flag], 0FFh ; CS:7773  C6069503FF
        ret                                     ; CS:7778  C3

barrier_draw_grid:
        push cx                                 ; CS:7779  51
        mov cl, [ss:434h]                       ; CS:777A  368A0E3404
        xor ch, ch                              ; CS:777F  32ED
        add cx, [78h]                           ; CS:7781  030E7800
        sub ax, [g_cam_x]                       ; CS:7785  2B060A00
        sub bx, [g_cam_y]                       ; CS:7789  2B1E0C00
        mov [g_blit_x], ax                      ; CS:778D  A30400
        mov [g_blit_y], bx                      ; CS:7790  891E0600
        mov [g_blit_sprite_id], cx              ; CS:7794  890E0800
        push ax                                 ; CS:7798  50
        push bx                                 ; CS:7799  53
        push dx                                 ; CS:779A  52
        push bp                                 ; CS:779B  55
        push si                                 ; CS:779C  56
        push di                                 ; CS:779D  57
        mov bl, [si+1Bh]                        ; CS:779E  8A5C1B
        inc bl                                  ; CS:77A1  FEC3
        sub bh, bh                              ; CS:77A3  2AFF
        mov bp, bx                              ; CS:77A5  8BEB
loc_77A7:
        push ax                                 ; CS:77A7  50
        mov cl, [si+1Ah]                        ; CS:77A8  8A4C1A
        and cl, 7                               ; CS:77AB  80E107
        inc cl                                  ; CS:77AE  FEC1
        sub ch, ch                              ; CS:77B0  2AED
loc_77B2:
        push cx                                 ; CS:77B2  51
        push bp                                 ; CS:77B3  55
        push si                                 ; CS:77B4  56
        call gfx_thunk_blit_spr1                ; CS:77B5  E8B1BD
        pop si                                  ; CS:77B8  5E
        pop bp                                  ; CS:77B9  5D
        pop cx                                  ; CS:77BA  59
        add word ptr [g_blit_x], 20h            ; CS:77BB  8306040020
        loop loc_77B2                           ; CS:77C0  E2F0
        pop ax                                  ; CS:77C2  58
        mov [g_blit_x], ax                      ; CS:77C3  A30400
        add word ptr [g_blit_y], 10h            ; CS:77C6  8306060010
        dec bp                                  ; CS:77CB  4D
        jnz loc_77A7                            ; CS:77CC  75D9
        pop di                                  ; CS:77CE  5F
        pop si                                  ; CS:77CF  5E
        pop bp                                  ; CS:77D0  5D
        pop dx                                  ; CS:77D1  5A
        pop bx                                  ; CS:77D2  5B
        pop ax                                  ; CS:77D3  58
        pop cx                                  ; CS:77D4  59
loc_77D5:
        ret                                     ; CS:77D5  C3

barrier_stamp_planeb:
        test byte ptr [si+1Ah], 80h             ; CS:77D6  F6441A80
        jnz loc_77D5                            ; CS:77DA  75F9
        mov cx, ax                              ; CS:77DC  8BC8
        mov dx, bx                              ; CS:77DE  8BD3
        add cx, 10h                             ; CS:77E0  83C110
        add dx, 8                               ; CS:77E3  83C208
        and cx, 0FFE0h                          ; CS:77E6  83E1E0
        and dx, 0FFF0h                          ; CS:77E9  83E2F0
        push di                                 ; CS:77EC  57
        mov di, 5004h                           ; CS:77ED  BF0450
        sar cx, 1                               ; CS:77F0  D1F9
        sar cx, 1                               ; CS:77F2  D1F9
        sar cx, 1                               ; CS:77F4  D1F9
        sar cx, 1                               ; CS:77F6  D1F9
        sar cx, 1                               ; CS:77F8  D1F9
        shl dx, 1                               ; CS:77FA  D1E2
        shl dx, 1                               ; CS:77FC  D1E2
        shl dx, 1                               ; CS:77FE  D1E2
        add di, cx                              ; CS:7800  03F9
        add di, dx                              ; CS:7802  03FA
        push ax                                 ; CS:7804  50
        mov al, [si+1Bh]                        ; CS:7805  8A441B
        cbw                                     ; CS:7808  98
        mov dx, ax                              ; CS:7809  8BD0
        push bp                                 ; CS:780B  55
        mov bp, di                              ; CS:780C  8BEF
        xor ch, ch                              ; CS:780E  32ED
        push bx                                 ; CS:7810  53
        push ax                                 ; CS:7811  50
        xor ah, ah                              ; CS:7812  32E4
        mov bx, [g_barrier_restore_cnt]         ; CS:7814  8B1E2C02
loc_7818:
        mov cl, [si+1Ah]                        ; CS:7818  8A4C1A
        and cl, 7                               ; CS:781B  80E107
        inc cl                                  ; CS:781E  FEC1
loc_7820:
        mov [bx], di                            ; CS:7820  893F
        add bx, 2                               ; CS:7822  83C302
        mov al, [di]                            ; CS:7825  8A05
        mov [bx], ax                            ; CS:7827  8907
        add bx, 2                               ; CS:7829  83C302
        mov byte ptr [di], 1                    ; CS:782C  C60501
        inc di                                  ; CS:782F  47
        loop loc_7820                           ; CS:7830  E2EE
        add bp, 80h                             ; CS:7832  81C58000
        mov di, bp                              ; CS:7836  8BFD
        dec dx                                  ; CS:7838  4A
        jns loc_7818                            ; CS:7839  79DD
        mov [g_barrier_restore_cnt], bx         ; CS:783B  891E2C02
        pop ax                                  ; CS:783F  58
        pop bx                                  ; CS:7840  5B
        pop bp                                  ; CS:7841  5D
        pop ax                                  ; CS:7842  58
        pop di                                  ; CS:7843  5F
        ret                                     ; CS:7844  C3

; -----------------------------------------------------------------------------
; barrier_step_slot  (CS:0x7845-0x78C1)
; Advances one active line-barrier slot using bresenham_resume (0x7A0B). On
; arrival (rem < 0): settle snaps display to target and sets DI+5=0xFF; cycler
; bumps 1-based point index and re-seeds from walker pos.
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
barrier_step_slot:
        push cx                                 ; CS:7845  51
        push dx                                 ; CS:7846  52
        push bp                                 ; CS:7847  55
        push si                                 ; CS:7848  56
        mov al, [si+5]                          ; CS:7849  8A4405
        inc al                                  ; CS:784C  FEC0
        cbw                                     ; CS:784E  98
        mov [g_barrier_step_budget], ax         ; CS:784F  A3F001
        cmp byte ptr [di+5], 0                  ; CS:7852  807D0500
        js loc_7871                             ; CS:7856  7819
        push di                                 ; CS:7858  57
        lea di, [di+6]                          ; CS:7859  8D7D06
        call bresenham_resume                   ; CS:785C  E8AC01
        pop di                                  ; CS:785F  5F
        pop si                                  ; CS:7860  5E
        mov [di], ax                            ; CS:7861  8905
        mov [di+2], bx                          ; CS:7863  895D02
        pop bp                                  ; CS:7866  5D
        pop dx                                  ; CS:7867  5A
        pop cx                                  ; CS:7868  59
        cmp word ptr [g_barrier_rem_dist], 0    ; CS:7869  833EEE0100
        js loc_7876                             ; CS:786E  7806
        ret                                     ; CS:7870  C3
loc_7871:
        pop si                                  ; CS:7871  5E
        pop bp                                  ; CS:7872  5D
        pop dx                                  ; CS:7873  5A
        pop cx                                  ; CS:7874  59
        ret                                     ; CS:7875  C3
loc_7876:
        push ax                                 ; CS:7876  50
        push bx                                 ; CS:7877  53
        mov bl, [di+5]                          ; CS:7878  8A5D05
        dec bl                                  ; CS:787B  FECB
        sub bh, bh                              ; CS:787D  2AFF
        shl bx, 1                               ; CS:787F  D1E3
        shl bx, 1                               ; CS:7881  D1E3
        mov ax, [bx+si+6]                       ; CS:7883  8B4006
        mov [di], ax                            ; CS:7886  8905
        mov ax, [bx+si+8]                       ; CS:7888  8B4008
        mov [di+2], ax                          ; CS:788B  894502
        cmp byte ptr [di+4], 1                  ; CS:788E  807D0401
        jng loc_789B                            ; CS:7892  7E07
        mov byte ptr [di+5], 0FFh               ; CS:7894  C64505FF
        pop bx                                  ; CS:7898  5B
        pop ax                                  ; CS:7899  58
        ret                                     ; CS:789A  C3
loc_789B:
        mov cx, si                              ; CS:789B  8BCE
        mov dx, di                              ; CS:789D  8BD7
        cmp byte ptr [di+4], 0                  ; CS:789F  807D0400
        jnz loc_78AA                            ; CS:78A3  7505
        call barrier_type_cycle_fwd             ; CS:78A5  E84100
        jmp short loc_78AD                      ; CS:78A8  EB03
loc_78AA:
        call barrier_type_cycle_bwd             ; CS:78AA  E86100
loc_78AD:
        pop bx                                  ; CS:78AD  5B
        mov al, [si+5]                          ; CS:78AE  8A4405
        inc al                                  ; CS:78B1  FEC0
        sub ah, ah                              ; CS:78B3  2AE4
        mov [g_barrier_step_budget], ax         ; CS:78B5  A3F001
        pop ax                                  ; CS:78B8  58
        push di                                 ; CS:78B9  57
        add di, 6                               ; CS:78BA  83C706
        call barrier_bresenham_seed             ; CS:78BD  E86A01
        pop di                                  ; CS:78C0  5F
        ret                                     ; CS:78C1  C3

; -----------------------------------------------------------------------------
; barrier_type_dispatch & handlers  (CS:0x78C2-0x7A0A)
; Signed-byte index into ss_barrier_type_tbl (SS:0x35EC, -1 sentinel at 35EA):
;   -1 disable, 0 cycle fwd, 1/6 cycle bwd, 2..5 & 7..10 settle fallback rings.
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
barrier_type_dispatch:
        lea bp, [si+16h]                        ; CS:78C2  8D6C16
        add bp, cx                              ; CS:78C5  03E9
        mov cl, [ds:bp+0]                       ; CS:78C7  3E8A4E00
        xchg ax, cx                             ; CS:78CB  91
        cbw                                     ; CS:78CC  98
        xchg ax, cx                             ; CS:78CD  91
        shl cx, 1                               ; CS:78CE  D1E1
        push si                                 ; CS:78D0  56
        mov si, 35ECh                           ; CS:78D1  BEEC35
        add si, cx                              ; CS:78D4  03F1
        mov cx, [ss:si]                         ; CS:78D6  368B0C
        pop si                                  ; CS:78D9  5E
        jmp cx                                  ; CS:78DA  FFE1

barrier_type_disable:
        mov cx, ax                              ; CS:78DC  8BC8
        mov dx, bx                              ; CS:78DE  8BD3
        mov byte ptr [di+4], 0FFh               ; CS:78E0  C64504FF
        dec byte ptr [g_barrier_active_cnt]     ; CS:78E4  FE0E6403
        ret                                     ; CS:78E8  C3

barrier_type_cycle_fwd:
        mov byte ptr [di+4], 0                  ; CS:78E9  C6450400
        mov cl, [di+5]                          ; CS:78ED  8A4D05
        inc cl                                  ; CS:78F0  FEC1
        cmp cl, 4                               ; CS:78F2  80F904
        jng loc_78F9                            ; CS:78F5  7E02
        mov cl, 1                               ; CS:78F7  B101
loc_78F9:
        xor ch, ch                              ; CS:78F9  32ED
        shl cx, 1                               ; CS:78FB  D1E1
        push si                                 ; CS:78FD  56
        mov si, 35EEh                           ; CS:78FE  BEEE35
        add si, cx                              ; CS:7901  03F1
        mov cx, [ss:si]                         ; CS:7903  368B0C
        pop si                                  ; CS:7906  5E
        call cx                                 ; CS:7907  FFD1
        mov byte ptr [di+4], 0                  ; CS:7909  C6450400
        ret                                     ; CS:790D  C3

barrier_type_cycle_bwd:
        mov byte ptr [di+4], 1                  ; CS:790E  C6450401
        mov cl, [di+5]                          ; CS:7912  8A4D05
        dec cl                                  ; CS:7915  FEC9
        cmp cl, 1                               ; CS:7917  80F901
        jnl loc_791E                            ; CS:791A  7D02
        mov cl, 4                               ; CS:791C  B104
loc_791E:
        xor ch, ch                              ; CS:791E  32ED
        shl cx, 1                               ; CS:7920  D1E1
        push si                                 ; CS:7922  56
        mov si, 35F8h                           ; CS:7923  BEF835
        add si, cx                              ; CS:7926  03F1
        mov cx, [ss:si]                         ; CS:7928  368B0C
        pop si                                  ; CS:792B  5E
        call cx                                 ; CS:792C  FFD1
        mov byte ptr [di+4], 1                  ; CS:792E  C6450401
        ret                                     ; CS:7932  C3

barrier_type_02_pt0:
        lea bp, [si+6]                          ; CS:7933  8D6C06
        mov cx, [ds:bp+0]                       ; CS:7936  3E8B4E00
        or cx, cx                               ; CS:793A  0BC9
        jz barrier_type_03_pt1                  ; CS:793C  7410
        add bp, 2                               ; CS:793E  83C502
        mov dx, [ds:bp+0]                       ; CS:7941  3E8B5600
        mov byte ptr [di+5], 1                  ; CS:7945  C6450501
        mov byte ptr [di+4], 2                  ; CS:7949  C6450402
        ret                                     ; CS:794D  C3

barrier_type_03_pt1:
        lea bp, [si+0Ah]                        ; CS:794E  8D6C0A
        mov cx, [ds:bp+0]                       ; CS:7951  3E8B4E00
        or cx, cx                               ; CS:7955  0BC9
        jz barrier_type_04_pt2                  ; CS:7957  7410
        add bp, 2                               ; CS:7959  83C502
        mov dx, [ds:bp+0]                       ; CS:795C  3E8B5600
        mov byte ptr [di+5], 2                  ; CS:7960  C6450502
        mov byte ptr [di+4], 2                  ; CS:7964  C6450402
        ret                                     ; CS:7968  C3

barrier_type_04_pt2:
        lea bp, [si+0Eh]                        ; CS:7969  8D6C0E
        mov cx, [ds:bp+0]                       ; CS:796C  3E8B4E00
        or cx, cx                               ; CS:7970  0BC9
        jz barrier_type_05_pt3                  ; CS:7972  7410
        add bp, 2                               ; CS:7974  83C502
        mov dx, [ds:bp+0]                       ; CS:7977  3E8B5600
        mov byte ptr [di+5], 3                  ; CS:797B  C6450503
        mov byte ptr [di+4], 2                  ; CS:797F  C6450402
        ret                                     ; CS:7983  C3

barrier_type_05_pt3:
        lea bp, [si+12h]                        ; CS:7984  8D6C12
        mov cx, [ds:bp+0]                       ; CS:7987  3E8B4E00
        or cx, cx                               ; CS:798B  0BC9
        jz barrier_type_02_pt0                  ; CS:798D  74A4
        add bp, 2                               ; CS:798F  83C502
        mov dx, [ds:bp+0]                       ; CS:7992  3E8B5600
        mov byte ptr [di+5], 4                  ; CS:7996  C6450504
        mov byte ptr [di+4], 2                  ; CS:799A  C6450402
        ret                                     ; CS:799E  C3

barrier_type_07_pt0:
        lea bp, [si+6]                          ; CS:799F  8D6C06
        mov cx, [ds:bp+0]                       ; CS:79A2  3E8B4E00
        or cx, cx                               ; CS:79A6  0BC9
        jz barrier_type_10_pt3                  ; CS:79A8  7446
        add bp, 2                               ; CS:79AA  83C502
        mov dx, [ds:bp+0]                       ; CS:79AD  3E8B5600
        mov byte ptr [di+5], 1                  ; CS:79B1  C6450501
        mov byte ptr [di+4], 2                  ; CS:79B5  C6450402
        ret                                     ; CS:79B9  C3

barrier_type_08_pt1:
        lea bp, [si+0Ah]                        ; CS:79BA  8D6C0A
        mov cx, [ds:bp+0]                       ; CS:79BD  3E8B4E00
        or cx, cx                               ; CS:79C1  0BC9
        jz barrier_type_07_pt0                  ; CS:79C3  74DA
        add bp, 2                               ; CS:79C5  83C502
        mov dx, [ds:bp+0]                       ; CS:79C8  3E8B5600
        mov byte ptr [di+5], 2                  ; CS:79CC  C6450502
        mov byte ptr [di+4], 2                  ; CS:79D0  C6450402
        ret                                     ; CS:79D4  C3

barrier_type_09_pt2:
        lea bp, [si+0Eh]                        ; CS:79D5  8D6C0E
        mov cx, [ds:bp+0]                       ; CS:79D8  3E8B4E00
        or cx, cx                               ; CS:79DC  0BC9
        jz barrier_type_08_pt1                  ; CS:79DE  74DA
        add bp, 2                               ; CS:79E0  83C502
        mov dx, [ds:bp+0]                       ; CS:79E3  3E8B5600
        mov byte ptr [di+5], 3                  ; CS:79E7  C6450503
        mov byte ptr [di+4], 2                  ; CS:79EB  C6450402
        ret                                     ; CS:79EF  C3

barrier_type_10_pt3:
        lea bp, [si+12h]                        ; CS:79F0  8D6C12
        mov cx, [ds:bp+0]                       ; CS:79F3  3E8B4E00
        or cx, cx                               ; CS:79F7  0BC9
        jz barrier_type_09_pt2                  ; CS:79F9  74DA
        add bp, 2                               ; CS:79FB  83C502
        mov dx, [ds:bp+0]                       ; CS:79FE  3E8B5600
        mov byte ptr [di+5], 4                  ; CS:7A02  C6450504
        mov byte ptr [di+4], 2                  ; CS:7A06  C6450402
        ret                                     ; CS:7A0A  C3

; -----------------------------------------------------------------------------
; bresenham_resume / barrier_bresenham_seed  (CS:0x7A0B-0x7B66)
; Shared Bresenham resume trampoline and 4-octant line stepper seed (loop bodies
; at 0x7A4D, 0x7A90, 0x7AE8, 0x7B2C).
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
bresenham_resume:
        mov es, di                              ; CS:7A0B  8EC7
        mov ax, [di+2]                          ; CS:7A0D  8B4502
        mov bx, [di+4]                          ; CS:7A10  8B5D04
        mov bp, [di+6]                          ; CS:7A13  8B6D06
        mov si, [di+8]                          ; CS:7A16  8B7508
        mov dx, [di+0Ah]                        ; CS:7A19  8B550A
        mov cx, [di+0Eh]                        ; CS:7A1C  8B4D0E
        mov [g_barrier_rem_dist], cx            ; CS:7A1F  890EEE01
        mov cx, [di+0Ch]                        ; CS:7A23  8B4D0C
        mov di, [di]                            ; CS:7A26  8B3D
        jmp di                                  ; CS:7A28  FFE7

barrier_bresenham_seed:
        mov es, di                              ; CS:7A2A  8EC7
        cmp ax, cx                              ; CS:7A2C  3BC1
        jng loc_7A33                            ; CS:7A2E  7E03
        jmp loc_7ACB                            ; CS:7A30  E99800
loc_7A33:
        sub cx, ax                              ; CS:7A33  2BC8
        mov bp, 1                               ; CS:7A35  BD0100
        sub dx, bx                              ; CS:7A38  2BD3
        jns loc_7A41                            ; CS:7A3A  7905
        neg dx                                  ; CS:7A3C  F7DA
        mov bp, 0FFFFh                          ; CS:7A3E  BDFFFF
loc_7A41:
        cmp cx, dx                              ; CS:7A41  3BCA
        jc loc_7A88                             ; CS:7A43  7243
        mov [g_barrier_rem_dist], cx            ; CS:7A45  890EEE01
        mov si, cx                              ; CS:7A49  8BF1
        shr cx, 1                               ; CS:7A4B  D1E9
loc_7A4D:
        sub cx, dx                              ; CS:7A4D  2BCA
        jns loc_7A55                            ; CS:7A4F  7904
        add cx, si                              ; CS:7A51  03CE
        add bx, bp                              ; CS:7A53  03DD
loc_7A55:
        inc ax                                  ; CS:7A55  40
        dec word ptr [g_barrier_step_budget]    ; CS:7A56  FF0EF001
        jz loc_7A62                             ; CS:7A5A  7406
        dec word ptr [g_barrier_rem_dist]       ; CS:7A5C  FF0EEE01
        jns loc_7A4D                            ; CS:7A60  79EB
loc_7A62:
        dec word ptr [g_barrier_rem_dist]       ; CS:7A62  FF0EEE01
        mov di, es                              ; CS:7A66  8CC7
        push ds                                 ; CS:7A68  1E
        pop es                                  ; CS:7A69  07
        mov word ptr [di], 7A4Dh                ; CS:7A6A  C7054D7A
        add di, 2                               ; CS:7A6E  83C702
        stosw                                   ; CS:7A71  AB
        push ax                                 ; CS:7A72  50
        mov ax, bx                              ; CS:7A73  8BC3
        stosw                                   ; CS:7A75  AB
        mov ax, bp                              ; CS:7A76  8BC5
        stosw                                   ; CS:7A78  AB
        mov ax, si                              ; CS:7A79  8BC6
        stosw                                   ; CS:7A7B  AB
        mov ax, dx                              ; CS:7A7C  8BC2
        stosw                                   ; CS:7A7E  AB
        mov ax, cx                              ; CS:7A7F  8BC1
        stosw                                   ; CS:7A81  AB
        mov ax, [g_barrier_rem_dist]            ; CS:7A82  A1EE01
        stosw                                   ; CS:7A85  AB
        pop ax                                  ; CS:7A86  58
        ret                                     ; CS:7A87  C3
loc_7A88:
        mov [g_barrier_rem_dist], dx            ; CS:7A88  8916EE01
        mov si, dx                              ; CS:7A8C  8BF2
        shr dx, 1                               ; CS:7A8E  D1EA
loc_7A90:
        add bx, bp                              ; CS:7A90  03DD
        sub dx, cx                              ; CS:7A92  2BD1
        jns loc_7A99                            ; CS:7A94  7903
        add dx, si                              ; CS:7A96  03D6
        inc ax                                  ; CS:7A98  40
loc_7A99:
        dec word ptr [g_barrier_step_budget]    ; CS:7A99  FF0EF001
        jz loc_7AA5                             ; CS:7A9D  7406
        dec word ptr [g_barrier_rem_dist]       ; CS:7A9F  FF0EEE01
        jns loc_7A90                            ; CS:7AA3  79EB
loc_7AA5:
        dec word ptr [g_barrier_rem_dist]       ; CS:7AA5  FF0EEE01
        mov di, es                              ; CS:7AA9  8CC7
        push ds                                 ; CS:7AAB  1E
        pop es                                  ; CS:7AAC  07
        mov word ptr [di], 7A90h                ; CS:7AAD  C705907A
        add di, 2                               ; CS:7AB1  83C702
        stosw                                   ; CS:7AB4  AB
        push ax                                 ; CS:7AB5  50
        mov ax, bx                              ; CS:7AB6  8BC3
        stosw                                   ; CS:7AB8  AB
        mov ax, bp                              ; CS:7AB9  8BC5
        stosw                                   ; CS:7ABB  AB
        mov ax, si                              ; CS:7ABC  8BC6
        stosw                                   ; CS:7ABE  AB
        mov ax, dx                              ; CS:7ABF  8BC2
        stosw                                   ; CS:7AC1  AB
        mov ax, cx                              ; CS:7AC2  8BC1
        stosw                                   ; CS:7AC4  AB
        mov ax, [g_barrier_rem_dist]            ; CS:7AC5  A1EE01
        stosw                                   ; CS:7AC8  AB
        pop ax                                  ; CS:7AC9  58
        ret                                     ; CS:7ACA  C3
loc_7ACB:
        push ax                                 ; CS:7ACB  50
        sub ax, cx                              ; CS:7ACC  2BC1
        xchg ax, cx                             ; CS:7ACE  91
        mov bp, 1                               ; CS:7ACF  BD0100
        sub dx, bx                              ; CS:7AD2  2BD3
        jns loc_7ADB                            ; CS:7AD4  7905
        neg dx                                  ; CS:7AD6  F7DA
        mov bp, 0FFFFh                          ; CS:7AD8  BDFFFF
loc_7ADB:
        cmp cx, dx                              ; CS:7ADB  3BCA
        jc loc_7B23                             ; CS:7ADD  7244
        mov [g_barrier_rem_dist], cx            ; CS:7ADF  890EEE01
        mov si, cx                              ; CS:7AE3  8BF1
        shr cx, 1                               ; CS:7AE5  D1E9
        pop ax                                  ; CS:7AE7  58
loc_7AE8:
        sub cx, dx                              ; CS:7AE8  2BCA
        jns loc_7AF0                            ; CS:7AEA  7904
        add cx, si                              ; CS:7AEC  03CE
        add bx, bp                              ; CS:7AEE  03DD
loc_7AF0:
        dec ax                                  ; CS:7AF0  48
        dec word ptr [g_barrier_step_budget]    ; CS:7AF1  FF0EF001
        jz loc_7AFD                             ; CS:7AF5  7406
        dec word ptr [g_barrier_rem_dist]       ; CS:7AF7  FF0EEE01
        jns loc_7AE8                            ; CS:7AFB  79EB
loc_7AFD:
        dec word ptr [g_barrier_rem_dist]       ; CS:7AFD  FF0EEE01
        mov di, es                              ; CS:7B01  8CC7
        push ds                                 ; CS:7B03  1E
        pop es                                  ; CS:7B04  07
        mov word ptr [di], 7AE8h                ; CS:7B05  C705E87A
        add di, 2                               ; CS:7B09  83C702
        stosw                                   ; CS:7B0C  AB
        push ax                                 ; CS:7B0D  50
        mov ax, bx                              ; CS:7B0E  8BC3
        stosw                                   ; CS:7B10  AB
        mov ax, bp                              ; CS:7B11  8BC5
        stosw                                   ; CS:7B13  AB
        mov ax, si                              ; CS:7B14  8BC6
        stosw                                   ; CS:7B16  AB
        mov ax, dx                              ; CS:7B17  8BC2
        stosw                                   ; CS:7B19  AB
        mov ax, cx                              ; CS:7B1A  8BC1
        stosw                                   ; CS:7B1C  AB
        mov ax, [g_barrier_rem_dist]            ; CS:7B1D  A1EE01
        stosw                                   ; CS:7B20  AB
        pop ax                                  ; CS:7B21  58
        ret                                     ; CS:7B22  C3
loc_7B23:
        mov [g_barrier_rem_dist], dx            ; CS:7B23  8916EE01
        mov si, dx                              ; CS:7B27  8BF2
        shr dx, 1                               ; CS:7B29  D1EA
        pop ax                                  ; CS:7B2B  58
loc_7B2C:
        add bx, bp                              ; CS:7B2C  03DD
        sub dx, cx                              ; CS:7B2E  2BD1
        jns loc_7B35                            ; CS:7B30  7903
        add dx, si                              ; CS:7B32  03D6
        dec ax                                  ; CS:7B34  48
loc_7B35:
        dec word ptr [g_barrier_step_budget]    ; CS:7B35  FF0EF001
        jz loc_7B41                             ; CS:7B39  7406
        dec word ptr [g_barrier_rem_dist]       ; CS:7B3B  FF0EEE01
        jns loc_7B2C                            ; CS:7B3F  79EB
loc_7B41:
        dec word ptr [g_barrier_rem_dist]       ; CS:7B41  FF0EEE01
        mov di, es                              ; CS:7B45  8CC7
        push ds                                 ; CS:7B47  1E
        pop es                                  ; CS:7B48  07
        mov word ptr [di], 7B2Ch                ; CS:7B49  C7052C7B
        add di, 2                               ; CS:7B4D  83C702
        stosw                                   ; CS:7B50  AB
        push ax                                 ; CS:7B51  50
        mov ax, bx                              ; CS:7B52  8BC3
        stosw                                   ; CS:7B54  AB
        mov ax, bp                              ; CS:7B55  8BC5
        stosw                                   ; CS:7B57  AB
        mov ax, si                              ; CS:7B58  8BC6
        stosw                                   ; CS:7B5A  AB
        mov ax, dx                              ; CS:7B5B  8BC2
        stosw                                   ; CS:7B5D  AB
        mov ax, cx                              ; CS:7B5E  8BC1
        stosw                                   ; CS:7B60  AB
        mov ax, [g_barrier_rem_dist]            ; CS:7B61  A1EE01
        stosw                                   ; CS:7B64  AB
        pop ax                                  ; CS:7B65  58
        ret                                     ; CS:7B66  C3
        db 0                                    ; CS:7B67  00  | alignment pad

sub_7B68:
        cmp byte ptr [g_world_num], 1           ; CS:7B68  803E420001
        add [bx+di], al                         ; CS:7B6B  0001
        jnz loc_7B80                            ; CS:7B6D  7511
        mov di, 0CDECh                          ; CS:7B6F  BFECCD
        mov cx, 0Ah                             ; CS:7B72  B90A00
loc_7B75:
        cmp word ptr [di+4], 0                  ; CS:7B75  837D0400
        jnz loc_7B81                            ; CS:7B79  7506
loc_7B7B:
        add di, 0Ch                             ; CS:7B7B  83C70C
        loop loc_7B75                           ; CS:7B7E  E2F5
loc_7B80:
        ret                                     ; CS:7B80  C3
loc_7B81:
        push cx                                 ; CS:7B81  51
        mov ax, [di]                            ; CS:7B82  8B05
        mov bx, [di+2]                          ; CS:7B84  8B5D02
        mov cx, [di+8]                          ; CS:7B87  8B4D08
        mov dx, [di+0Ah]                        ; CS:7B8A  8B550A
        mov bp, [di+4]                          ; CS:7B8D  8B6D04
        or bp, bp                               ; CS:7B90  0BED
        js loc_7C07                             ; CS:7B92  7873
        cmp bp, 10h                             ; CS:7B94  83FD10
        jg loc_7BDE                             ; CS:7B97  7F45
        cmp word ptr [g_invuln_timer], 0        ; CS:7B99  833EFA0200
        jnz loc_7BDE                            ; CS:7B9E  753E
        cmp ax, [g_hero_x]                      ; CS:7BA0  3B067A01
        jg loc_7BB1                             ; CS:7BA4  7F0B
        inc cx                                  ; CS:7BA6  41
        cmp cx, 4                               ; CS:7BA7  83F904
        jl loc_7BBA                             ; CS:7BAA  7C0E
        mov cx, 3                               ; CS:7BAC  B90300
        jmp short loc_7BBA                      ; CS:7BAF  EB09
loc_7BB1:
        dec cx                                  ; CS:7BB1  49
        cmp cx, 0FFFCh                          ; CS:7BB2  83F9FC
        jg loc_7BBA                             ; CS:7BB5  7F03
        mov cx, 0FFFDh                          ; CS:7BB7  B9FDFF
loc_7BBA:
        cmp bx, [g_hero_y]                      ; CS:7BBA  3B1E7C01
        jg loc_7BCB                             ; CS:7BBE  7F0B
        inc dx                                  ; CS:7BC0  42
        cmp dx, 5                               ; CS:7BC1  83FA05
        jl loc_7BD4                             ; CS:7BC4  7C0E
        mov dx, 4                               ; CS:7BC6  BA0400
        jmp short loc_7BD4                      ; CS:7BC9  EB09
loc_7BCB:
        dec dx                                  ; CS:7BCB  4A
        cmp dx, 0FFFBh                          ; CS:7BCC  83FAFB
        jg loc_7BD4                             ; CS:7BCF  7F03
        mov dx, 0FFFCh                          ; CS:7BD1  BAFCFF
loc_7BD4:
        add ax, cx                              ; CS:7BD4  03C1
        add bx, dx                              ; CS:7BD6  03DA
        mov [di+8], cx                          ; CS:7BD8  894D08
        mov [di+0Ah], dx                        ; CS:7BDB  89550A
loc_7BDE:
        mov [di], ax                            ; CS:7BDE  8905
        mov [di+2], bx                          ; CS:7BE0  895D02
        mov dx, [di+6]                          ; CS:7BE3  8B5506
        call loc_7C4B                           ; CS:7BE6  E86200
        call loc_7C7C                           ; CS:7BE9  E89000
        sub ax, [g_cam_x]                       ; CS:7BEC  2B060A00
        sub bx, [g_cam_y]                       ; CS:7BF0  2B1E0C00
        mov [di+6], dx                          ; CS:7BF4  895506
        push di                                 ; CS:7BF7  57
        mov [g_blit_x], ax                      ; CS:7BF8  A30400
        mov [g_blit_y], bx                      ; CS:7BFB  891E0600
        call gfx_thunk_blit_spr1                ; CS:7BFF  E867B9
        pop di                                  ; CS:7C02  5F
        pop cx                                  ; CS:7C03  59
        jmp loc_7B7B                            ; CS:7C04  E974FF
loc_7C07:
        add ax, cx                              ; CS:7C07  03C1
        add bx, dx                              ; CS:7C09  03DA
        mov [di], ax                            ; CS:7C0B  8905
        mov [di+2], bx                          ; CS:7C0D  895D02
        sub ax, [g_cam_x]                       ; CS:7C10  2B060A00
        sub bx, [g_cam_y]                       ; CS:7C14  2B1E0C00
        mov word ptr [g_blit_sprite_id], 5Bh    ; CS:7C18  C70608005B00
        mov [g_blit_x], ax                      ; CS:7C1E  A30400
        mov [g_blit_y], bx                      ; CS:7C21  891E0600
        mov ax, [di+6]                          ; CS:7C25  8B4506
        add [g_blit_sprite_id], ax              ; CS:7C28  01060800
        push di                                 ; CS:7C2C  57
        call gfx_thunk_blit_spr1                ; CS:7C2D  E839B9
        pop di                                  ; CS:7C30  5F
        inc word ptr [di+6]                     ; CS:7C31  FF4506
        cmp word ptr [di+6], 11h                ; CS:7C34  837D0611
        pop cx                                  ; CS:7C38  59
        jnl loc_7C3E                            ; CS:7C39  7D03
        jmp loc_7B7B                            ; CS:7C3B  E93DFF
loc_7C3E:
        mov word ptr [di+4], 0                  ; CS:7C3E  C745040000
        mov word ptr [di+6], 0                  ; CS:7C43  C745060000
        jmp loc_7B7B                            ; CS:7C48  E930FF
loc_7C4B:
        cmp byte ptr [g_tick_flip], 0           ; CS:7C4B  803E6C0300
        jz loc_7C60                             ; CS:7C50  740E
        cmp bp, 4                               ; CS:7C52  83FD04
        jng loc_7C5C                            ; CS:7C55  7E05
        dec word ptr [di+4]                     ; CS:7C57  FF4D04
        jmp short loc_7C60                      ; CS:7C5A  EB04
loc_7C5C:
        inc dx                                  ; CS:7C5C  42
        and dx, 3                               ; CS:7C5D  83E203
loc_7C60:
        mov bp, dx                              ; CS:7C60  8BEA
        mov si, 0DF68h                          ; CS:7C62  BE68DF
        add bp, bp                              ; CS:7C65  03ED
        add si, bp                              ; CS:7C67  03F5
        mov bp, [si]                            ; CS:7C69  8B2C
        mov [g_blit_sprite_id], bp              ; CS:7C6B  892E0800
        cmp word ptr [di+8], 0                  ; CS:7C6F  837D0800
        jns loc_7C76                            ; CS:7C73  7901
        ret                                     ; CS:7C75  C3
loc_7C76:
        add word ptr [g_blit_sprite_id], 3      ; CS:7C76  8306080003
        ret                                     ; CS:7C7B  C3
loc_7C7C:
        mov bp, [di+4]                          ; CS:7C7C  8B6D04
        mov word ptr [1E2h], 20h                ; CS:7C7F  C706E2012000
        mov word ptr [1E4h], 20h                ; CS:7C85  C706E4012000
        mov byte ptr [35Eh], 0FFh               ; CS:7C8B  C6065E03FF
        call 0A9E4h                             ; CS:7C90  E8512D
        mov byte ptr [35Eh], 0                  ; CS:7C93  C6065E0300
        or bp, bp                               ; CS:7C98  0BED
        jns loc_7CB9                            ; CS:7C9A  791D
        mov cx, 10h                             ; CS:7C9C  B91000
        push ax                                 ; CS:7C9F  50
        push bx                                 ; CS:7CA0  53
        push di                                 ; CS:7CA1  57
        call item_popup_spawn                   ; CS:7CA2  E8BA42
        pop di                                  ; CS:7CA5  5F
        mov word ptr [di+4], 0FFFFh             ; CS:7CA6  C74504FFFF
        mov word ptr [di+6], 0                  ; CS:7CAB  C745060000
        mov dl, 5                               ; CS:7CB0  B205
        clc                                     ; CS:7CB2  F8
        call 0C8Bh                              ; CS:7CB3  E8D58F
        pop bx                                  ; CS:7CB6  5B
        pop ax                                  ; CS:7CB7  58
        ret                                     ; CS:7CB8  C3
loc_7CB9:
        mov [di+4], bp                          ; CS:7CB9  896D04
        ret                                     ; CS:7CBC  C3

; -----------------------------------------------------------------------------
; world1_statue_or_brood_tick / world1b_statue_scan  (CS:0x7CBD-0x7F5B)
; World-1 sublevel-B hidden-statue wake/attack mechanic sharing DS:0x8014.
; Ref: docs/destructible-and-hazards.md [PROVEN]/[STATIC]
; -----------------------------------------------------------------------------
world1_statue_or_brood_tick:
        cmp byte ptr [g_world_num], 1           ; CS:7CBD  803E420001
        jnz loc_7D1F                            ; CS:7CC2  755B
        mov si, 8014h                           ; CS:7CC4  BE1480
        mov ax, [24Eh]                          ; CS:7CC7  A14E02
        add si, ax                              ; CS:7CCA  03F0
        mov ax, [si]                            ; CS:7CCC  8B04
        mov bx, [si+2]                          ; CS:7CCE  8B5C02
        mov bp, [si+4]                          ; CS:7CD1  8B6C04
        or bp, bp                               ; CS:7CD4  0BED
        jnz loc_7D08                            ; CS:7CD6  7530
        mov cx, [g_cam_x]                       ; CS:7CD8  8B0E0A00
        mov dx, [g_cam_y]                       ; CS:7CDC  8B160C00
        sar cx, 1                               ; CS:7CE0  D1F9
        sar cx, 1                               ; CS:7CE2  D1F9
        sar cx, 1                               ; CS:7CE4  D1F9
        sar cx, 1                               ; CS:7CE6  D1F9
        sar cx, 1                               ; CS:7CE8  D1F9
        sar dx, 1                               ; CS:7CEA  D1FA
        sar dx, 1                               ; CS:7CEC  D1FA
        sar dx, 1                               ; CS:7CEE  D1FA
        sar dx, 1                               ; CS:7CF0  D1FA
        cmp ax, cx                              ; CS:7CF2  3BC1
        jng loc_7D08                            ; CS:7CF4  7E12
        cmp bx, dx                              ; CS:7CF6  3BDA
        jng loc_7D08                            ; CS:7CF8  7E0E
        add cx, 9                               ; CS:7CFA  83C109
        add dx, 0Bh                             ; CS:7CFD  83C20B
        cmp ax, cx                              ; CS:7D00  3BC1
        jnl loc_7D08                            ; CS:7D02  7D04
        cmp bx, dx                              ; CS:7D04  3BDA
        jl loc_7D30                             ; CS:7D06  7C28
loc_7D08:
        mov bp, [24Eh]                          ; CS:7D08  8B2E4E02
        add bp, 8                               ; CS:7D0C  83C508
        cmp bp, 100h                            ; CS:7D0F  81FD0001
        jnl loc_7D1F                            ; CS:7D13  7D0A
        cmp word ptr [si], 0                    ; CS:7D15  833C00
        js loc_7D1F                             ; CS:7D18  7805
        mov [24Eh], bp                          ; CS:7D1A  892E4E02
        ret                                     ; CS:7D1E  C3
loc_7D1F:
        mov word ptr [24Eh], 0                  ; CS:7D1F  C7064E020000
        ret                                     ; CS:7D25  C3
loc_7D26:
        mov bp, [250h]                          ; CS:7D26  8B2E5002
        mov [g_hero_hp], bp                     ; CS:7D2A  892E9201
        jmp short loc_7D08                      ; CS:7D2E  EBD8
loc_7D30:
        push ax                                 ; CS:7D30  50
        push bx                                 ; CS:7D31  53
        push cx                                 ; CS:7D32  51
        push dx                                 ; CS:7D33  52
        shl ax, 1                               ; CS:7D34  D1E0
        shl ax, 1                               ; CS:7D36  D1E0
        shl ax, 1                               ; CS:7D38  D1E0
        shl ax, 1                               ; CS:7D3A  D1E0
        shl ax, 1                               ; CS:7D3C  D1E0
        shl bx, 1                               ; CS:7D3E  D1E3
        shl bx, 1                               ; CS:7D40  D1E3
        shl bx, 1                               ; CS:7D42  D1E3
        shl bx, 1                               ; CS:7D44  D1E3
        mov bp, 32h                             ; CS:7D46  BD3200
        sub ax, 8                               ; CS:7D49  2D0800
        sub bx, 8                               ; CS:7D4C  83EB08
        mov word ptr [1E2h], 30h                ; CS:7D4F  C706E2013000
        mov word ptr [1E4h], 30h                ; CS:7D55  C706E4013000
        push word ptr [cs:smc_gate_071D]        ; CS:7D5B  2EFF361D07  | SMC -> smc_gate_071D
        mov byte ptr [cs:smc_gate_071D], 90h    ; CS:7D60  2EC6061D0790  | SMC -> smc_gate_071D
        mov cx, [g_hero_hp]                     ; CS:7D66  8B0E9201
        mov [250h], cx                          ; CS:7D6A  890E5002
        call 0AC59h                             ; CS:7D6E  E8E82E
        pop word ptr [cs:smc_gate_071D]         ; CS:7D71  2E8F061D07  | SMC -> smc_gate_071D
        pop dx                                  ; CS:7D76  5A
        pop cx                                  ; CS:7D77  59
        pop bx                                  ; CS:7D78  5B
        pop ax                                  ; CS:7D79  58
        or bp, bp                               ; CS:7D7A  0BED
        js loc_7D26                             ; CS:7D7C  78A8
        mov bp, ax                              ; CS:7D7E  8BE8
        call 3836h                              ; CS:7D80  E8B3BA
        cmp ax, 3E80h                           ; CS:7D83  3D803E
        mov ax, bp                              ; CS:7D86  8BC5
        jna loc_7D8D                            ; CS:7D88  7603
        jmp loc_7D08                            ; CS:7D8A  E97BFF
loc_7D8D:
        mov di, 3004h                           ; CS:7D8D  BF0430
        mov bp, 0CDECh                          ; CS:7D90  BDECCD
        mov word ptr [252h], 9                  ; CS:7D93  C70652020900
loc_7D99:
        cmp word ptr [ds:bp+4], 0               ; CS:7D99  3E837E0400
        jz loc_7DAC                             ; CS:7D9E  740C
        add bp, 0Ch                             ; CS:7DA0  83C50C
        inc word ptr [252h]                     ; CS:7DA3  FF065202
        jns loc_7D99                            ; CS:7DA7  79F0
        jmp loc_7D08                            ; CS:7DA9  E95CFF
loc_7DAC:
        mov cx, ax                              ; CS:7DAC  8BC8
        mov dx, bx                              ; CS:7DAE  8BD3
        shl cx, 1                               ; CS:7DB0  D1E1
        shl cx, 1                               ; CS:7DB2  D1E1
        shl cx, 1                               ; CS:7DB4  D1E1
        shl cx, 1                               ; CS:7DB6  D1E1
        shl cx, 1                               ; CS:7DB8  D1E1
        shl dx, 1                               ; CS:7DBA  D1E2
        shl dx, 1                               ; CS:7DBC  D1E2
        shl dx, 1                               ; CS:7DBE  D1E2
        shl dx, 1                               ; CS:7DC0  D1E2
        push bx                                 ; CS:7DC2  53
        shl bx, 1                               ; CS:7DC3  D1E3
        shl bx, 1                               ; CS:7DC5  D1E3
        shl bx, 1                               ; CS:7DC7  D1E3
        shl bx, 1                               ; CS:7DC9  D1E3
        shl bx, 1                               ; CS:7DCB  D1E3
        shl bx, 1                               ; CS:7DCD  D1E3
        shl bx, 1                               ; CS:7DCF  D1E3
        add di, bx                              ; CS:7DD1  03FB
        pop bx                                  ; CS:7DD3  5B
        add di, ax                              ; CS:7DD4  03F8
        mov bl, [di]                            ; CS:7DD6  8A1D
        mov byte ptr [di], 0Dh                  ; CS:7DD8  C6050D
        mov byte ptr [di+80h], 0Dh              ; CS:7DDB  C68580000D
        mov word ptr [si+4], 0FFFFh             ; CS:7DE0  C74404FFFF
        cmp bl, 23h                             ; CS:7DE5  80FB23
        jz loc_7E23                             ; CS:7DE8  7439
        mov [ds:bp+0], cx                       ; CS:7DEA  3E894E00
        add bp, 2                               ; CS:7DEE  83C502
        mov [ds:bp+0], dx                       ; CS:7DF1  3E895600
        add bp, 2                               ; CS:7DF5  83C502
        inc word ptr [ds:bp-4]                  ; CS:7DF8  3EFF46FC
        mov word ptr [ds:bp+0], 20h             ; CS:7DFC  3EC746002000
        add bp, 2                               ; CS:7E02  83C502
        mov word ptr [ds:bp+0], 2               ; CS:7E05  3EC746000200
        add bp, 2                               ; CS:7E0B  83C502
        mov word ptr [ds:bp+0], 4               ; CS:7E0E  3EC746000400
        add bp, 2                               ; CS:7E14  83C502
        mov word ptr [ds:bp+0], 0               ; CS:7E17  3EC746000000
        add bp, 2                               ; CS:7E1D  83C502
        jmp loc_7D08                            ; CS:7E20  E9E5FE
loc_7E23:
        mov [ds:bp+0], cx                       ; CS:7E23  3E894E00
        add bp, 2                               ; CS:7E27  83C502
        mov [ds:bp+0], dx                       ; CS:7E2A  3E895600
        add bp, 2                               ; CS:7E2E  83C502
        mov word ptr [ds:bp+0], 20h             ; CS:7E31  3EC746002000
        add bp, 2                               ; CS:7E37  83C502
        mov word ptr [ds:bp+0], 0               ; CS:7E3A  3EC746000000
        add bp, 2                               ; CS:7E40  83C502
        mov word ptr [ds:bp+0], 0FFFCh          ; CS:7E43  3EC74600FCFF
        add bp, 2                               ; CS:7E49  83C502
        mov word ptr [ds:bp+0], 0               ; CS:7E4C  3EC746000000
        add bp, 2                               ; CS:7E52  83C502
        jmp loc_7D08                            ; CS:7E55  E9B0FE
loc_7E58:
        call loc_7EFC                           ; CS:7E58  E8A100
        cmp byte ptr [g_world_num], 1           ; CS:7E5B  803E420001
        jnz loc_7E94                            ; CS:7E60  7532
        mov di, 8014h                           ; CS:7E62  BF1480
        mov cx, 20h                             ; CS:7E65  B92000
loc_7E68:
        cmp word ptr [di], 0                    ; CS:7E68  833D00
        js loc_7E94                             ; CS:7E6B  7827
        mov word ptr [di+4], 0                  ; CS:7E6D  C745040000
        mov bx, [di+6]                          ; CS:7E72  8B5D06
        mov ax, [di+2]                          ; CS:7E75  8B4502
        mov bp, 80h                             ; CS:7E78  BD8000
        imul bp                                 ; CS:7E7B  F7ED
        add ax, [di]                            ; CS:7E7D  0305
        mov si, 3004h                           ; CS:7E7F  BE0430
        add si, ax                              ; CS:7E82  03F0
        mov [si], bl                            ; CS:7E84  881C
        add si, 80h                             ; CS:7E86  81C68000
        add bl, 0Ah                             ; CS:7E8A  80C30A
        mov [si], bl                            ; CS:7E8D  881C
        add di, 8                               ; CS:7E8F  83C708
        loop loc_7E68                           ; CS:7E92  E2D4
loc_7E94:
        mov word ptr [24Eh], 0                  ; CS:7E94  C7064E020000
        ret                                     ; CS:7E9A  C3

world1b_statue_scan:
        mov ax, 0FFDh                           ; CS:7E9B  B8FD0F
        mov ds, ax                              ; CS:7E9E  8ED8
        mov es, ax                              ; CS:7EA0  8EC0
        mov si, 3004h                           ; CS:7EA2  BE0430
        mov di, 8014h                           ; CS:7EA5  BF1480
        mov bp, 0                               ; CS:7EA8  BD0000
        cmp byte ptr [g_sublevel], 0            ; CS:7EAB  803E430000
        jz loc_7EC7                             ; CS:7EB0  7415
        mov cx, 2000h                           ; CS:7EB2  B90020
loc_7EB5:
        lodsb                                   ; CS:7EB5  AC
        cmp byte ptr [g_world_num], 1           ; CS:7EB6  803E420001
        jnz loc_7EC5                            ; CS:7EBB  7508
        cmp al, 23h                             ; CS:7EBD  3C23
        jz loc_7ED4                             ; CS:7EBF  7413
        cmp al, 24h                             ; CS:7EC1  3C24
        jz loc_7ED4                             ; CS:7EC3  740F
loc_7EC5:
        loop loc_7EB5                           ; CS:7EC5  E2EE
loc_7EC7:
        cmp bp, 20h                             ; CS:7EC7  83FD20
        jz loc_7ED3                             ; CS:7ECA  7407
        mov ax, 0FFFFh                          ; CS:7ECC  B8FFFF
        mov cx, 4                               ; CS:7ECF  B90400
        stosw                                   ; CS:7ED2  AB
loc_7ED3:
        ret                                     ; CS:7ED3  C3
loc_7ED4:
        cmp bp, 20h                             ; CS:7ED4  83FD20
        jnl loc_7EC5                            ; CS:7ED7  7DEC
        mov bx, si                              ; CS:7ED9  8BDE
        dec bx                                  ; CS:7EDB  4B
        sub bx, 3004h                           ; CS:7EDC  81EB0430
        push cx                                 ; CS:7EE0  51
        mov cl, 7                               ; CS:7EE1  B107
        push bx                                 ; CS:7EE3  53
        shr bx, cl                              ; CS:7EE4  D3EB
        mov [di+2], bx                          ; CS:7EE6  895D02
        pop bx                                  ; CS:7EE9  5B
        and bx, 7Fh                             ; CS:7EEA  83E37F
        mov [di], bx                            ; CS:7EED  891D
        pop cx                                  ; CS:7EEF  59
        mov word ptr [di+4], 0                  ; CS:7EF0  C745040000
        add di, 6                               ; CS:7EF5  83C706
        stosw                                   ; CS:7EF8  AB
        inc bp                                  ; CS:7EF9  45
        jmp short loc_7EC5                      ; CS:7EFA  EBC9
loc_7EFC:
        mov si, 0CDECh                          ; CS:7EFC  BEECCD
        mov cx, 0Ah                             ; CS:7EFF  B90A00
loc_7F02:
        mov word ptr [si+4], 0                  ; CS:7F02  C744040000
        add si, 0Ch                             ; CS:7F07  83C60C
        loop loc_7F02                           ; CS:7F0A  E2F6
        ret                                     ; CS:7F0C  C3
        push si                                 ; CS:7F0D  56
        push cx                                 ; CS:7F0E  51
        mov si, 0CE64h                          ; CS:7F0F  BE64CE
        mov cx, 0Ah                             ; CS:7F12  B90A00
loc_7F15:
        cmp word ptr [si], 0                    ; CS:7F15  833C00
        js loc_7F23                             ; CS:7F18  7809
        add si, 0Ah                             ; CS:7F1A  83C60A
        loop loc_7F15                           ; CS:7F1D  E2F6
        pop cx                                  ; CS:7F1F  59
        pop si                                  ; CS:7F20  5E
        stc                                     ; CS:7F21  F9
        ret                                     ; CS:7F22  C3
loc_7F23:
        add ax, [g_cam_x]                       ; CS:7F23  03060A00
        mov [si], ax                            ; CS:7F27  8904
        mov [si+2], bx                          ; CS:7F29  895C02
        mov word ptr [si+4], 0C8h               ; CS:7F2C  C74404C800
        mov word ptr [si+6], 0                  ; CS:7F31  C744060000
        mov word ptr [si+8], 0Ah                ; CS:7F36  C744080A00
        mov byte ptr [cs:smc_gate_7F5C], 90h    ; CS:7F3B  2EC6065C7F90  | SMC -> smc_gate_7F5C
        pop cx                                  ; CS:7F41  59
        pop si                                  ; CS:7F42  5E
        clc                                     ; CS:7F43  F8
        ret                                     ; CS:7F44  C3
loc_7F45:
        mov si, 0CE64h                          ; CS:7F45  BE64CE
loc_7F48:
        mov cx, 0Ah                             ; CS:7F48  B90A00
        mov ax, 0FFFFh                          ; CS:7F4B  B8FFFF
loc_7F4E:
        mov [si], ax                            ; CS:7F4E  8904
        add si, 0Ah                             ; CS:7F50  83C60A
        loop loc_7F4E                           ; CS:7F53  E2F9
        mov byte ptr [cs:smc_gate_7F5C], 0C3h   ; CS:7F55  2EC6065C7FC3  | SMC -> smc_gate_7F5C
        ret                                     ; CS:7F5B  C3

smc_gate_7F5C:
        ret                                     ; CS:7F5C  C3
        mov si, 0CE64h                          ; CS:7F5D  BE64CE
        mov cx, 0Ah                             ; CS:7F60  B90A00
        mov byte ptr [3AFh], 0                  ; CS:7F63  C606AF0300
loc_7F68:
        cmp word ptr [si], 0                    ; CS:7F68  833C00
        jns loc_7F70                            ; CS:7F6B  7903
        jmp loc_8022                            ; CS:7F6D  E9B200
loc_7F70:
        inc byte ptr [3AFh]                     ; CS:7F70  FE06AF03
        cmp word ptr [si+4], 0                  ; CS:7F74  837C0400
        jns loc_7F7D                            ; CS:7F78  7903
        jmp loc_8076                            ; CS:7F7A  E9F900
loc_7F7D:
        cmp word ptr [g_invuln_timer], 0        ; CS:7F7D  833EFA0200
        jnz loc_7FB5                            ; CS:7F82  7531
        cmp word ptr [si+6], 0                  ; CS:7F84  837C0600
        jnz loc_7FA2                            ; CS:7F88  7518
        dec word ptr [si+8]                     ; CS:7F8A  FF4C08
        jns loc_7FB5                            ; CS:7F8D  7926
        mov word ptr [si+8], 28h                ; CS:7F8F  C744082800
        call 3836h                              ; CS:7F94  E89FB8
        and ax, 1Fh                             ; CS:7F97  251F00
        add [si+8], ax                          ; CS:7F9A  014408
        inc word ptr [si+6]                     ; CS:7F9D  FF4406
        jmp short loc_7FB5                      ; CS:7FA0  EB13
loc_7FA2:
        inc word ptr [si+6]                     ; CS:7FA2  FF4406
        cmp word ptr [si+6], 3                  ; CS:7FA5  837C0603
        jl loc_7FB5                             ; CS:7FA9  7C0A
        jnz loc_7FB0                            ; CS:7FAB  7503
        jmp loc_803A                            ; CS:7FAD  E98A00
loc_7FB0:
        mov word ptr [si+6], 0                  ; CS:7FB0  C744060000
loc_7FB5:
        mov ax, [si]                            ; CS:7FB5  8B04
        mov bx, [si+2]                          ; CS:7FB7  8B5C02
        mov bp, [si+4]                          ; CS:7FBA  8B6C04
        sub ax, 8                               ; CS:7FBD  2D0800
        sub bx, 8                               ; CS:7FC0  83EB08
        mov word ptr [1E2h], 20h                ; CS:7FC3  C706E2012000
        mov word ptr [1E4h], 28h                ; CS:7FC9  C706E4012800
        mov dl, [g_guardian_gate]               ; CS:7FCF  8A163400
        push dx                                 ; CS:7FD3  52
        mov byte ptr [g_guardian_gate], 1       ; CS:7FD4  C606340001
        call 0A9E4h                             ; CS:7FD9  E8082A
        pop dx                                  ; CS:7FDC  5A
        mov [g_guardian_gate], dl               ; CS:7FDD  88163400
        add ax, 8                               ; CS:7FE1  050800
        add bx, 8                               ; CS:7FE4  83C308
        mov [si+4], bp                          ; CS:7FE7  896C04
        or bp, bp                               ; CS:7FEA  0BED
        jns loc_7FFB                            ; CS:7FEC  790D
        mov word ptr [si+6], 0                  ; CS:7FEE  C744060000
        call loc_80B4                           ; CS:7FF3  E8BE00
        mov ax, [si]                            ; CS:7FF6  8B04
        mov bx, [si+2]                          ; CS:7FF8  8B5C02
loc_7FFB:
        sub ax, [g_cam_x]                       ; CS:7FFB  2B060A00
        sub bx, [g_cam_y]                       ; CS:7FFF  2B1E0C00
        mov bp, [si+6]                          ; CS:8003  8B6C06
        add bp, bp                              ; CS:8006  03ED
        mov di, 3602h                           ; CS:8008  BF0236
        add di, bp                              ; CS:800B  03FD
        mov bp, [ss:di]                         ; CS:800D  368B2D
        mov [g_blit_x], ax                      ; CS:8010  A30400
        mov [g_blit_y], bx                      ; CS:8013  891E0600
        mov [g_blit_sprite_id], bp              ; CS:8017  892E0800
        push si                                 ; CS:801B  56
        push cx                                 ; CS:801C  51
        call gfx_thunk_blit_spr1                ; CS:801D  E849B5
        pop cx                                  ; CS:8020  59
        pop si                                  ; CS:8021  5E
loc_8022:
        add si, 0Ah                             ; CS:8022  83C60A
        loop loc_8029                           ; CS:8025  E202
        jmp short loc_802C                      ; CS:8027  EB03
loc_8029:
        jmp loc_7F68                            ; CS:8029  E93CFF
loc_802C:
        cmp byte ptr [3AFh], 0                  ; CS:802C  803EAF0300
        jnz loc_8039                            ; CS:8031  7506
        mov byte ptr [cs:smc_gate_7F5C], 0C3h   ; CS:8033  2EC6065C7FC3  | SMC -> smc_gate_7F5C
loc_8039:
        ret                                     ; CS:8039  C3
loc_803A:
        mov ax, [si]                            ; CS:803A  8B04
        mov bx, [si+2]                          ; CS:803C  8B5C02
        sub ax, [g_cam_x]                       ; CS:803F  2B060A00
        sub bx, [g_cam_y]                       ; CS:8043  2B1E0C00
        cmp ax, 140h                            ; CS:8047  3D4001
        jng loc_804F                            ; CS:804A  7E03
        jmp loc_7FB5                            ; CS:804C  E966FF
loc_804F:
        cmp ax, 0FFE0h                          ; CS:804F  3DE0FF
        jnl loc_8057                            ; CS:8052  7D03
        jmp loc_7FB5                            ; CS:8054  E95EFF
loc_8057:
        cmp bx, 0FFF8h                          ; CS:8057  83FBF8
        jnl loc_805F                            ; CS:805A  7D03
        jmp loc_7FB5                            ; CS:805C  E956FF
loc_805F:
        cmp bx, 0C8h                            ; CS:805F  81FBC800
        jng loc_8068                            ; CS:8063  7E03
        jmp loc_7FB5                            ; CS:8065  E94DFF
loc_8068:
        mov ax, [si]                            ; CS:8068  8B04
        mov bx, [si+2]                          ; CS:806A  8B5C02
        sub bx, 0Ah                             ; CS:806D  83EB0A
        call loc_80BB                           ; CS:8070  E84800
        jmp loc_7FB5                            ; CS:8073  E93FFF
loc_8076:
        mov ax, [si]                            ; CS:8076  8B04
        mov bx, [si+2]                          ; CS:8078  8B5C02
        sub ax, 4                               ; CS:807B  2D0400
        sub bx, 8                               ; CS:807E  83EB08
        mov bp, [si+6]                          ; CS:8081  8B6C06
        add bp, 6Ch                             ; CS:8084  83C56C
        sub ax, [g_cam_x]                       ; CS:8087  2B060A00
        sub bx, [g_cam_y]                       ; CS:808B  2B1E0C00
        mov [g_blit_x], ax                      ; CS:808F  A30400
        mov [g_blit_y], bx                      ; CS:8092  891E0600
        mov [g_blit_sprite_id], bp              ; CS:8096  892E0800
        push si                                 ; CS:809A  56
        push cx                                 ; CS:809B  51
        call gfx_thunk_blit_spr1                ; CS:809C  E8CAB4
        pop cx                                  ; CS:809F  59
        pop si                                  ; CS:80A0  5E
        inc word ptr [si+6]                     ; CS:80A1  FF4406
        cmp word ptr [si+6], 7                  ; CS:80A4  837C0607
        jnl loc_80AD                            ; CS:80A8  7D03
        jmp loc_8022                            ; CS:80AA  E975FF
loc_80AD:
        mov word ptr [si], 0FFFFh               ; CS:80AD  C704FFFF
        jmp loc_8022                            ; CS:80B1  E96EFF
loc_80B4:
        mov dl, 10h                             ; CS:80B4  B210
        clc                                     ; CS:80B6  F8
        call 0C8Bh                              ; CS:80B7  E8D18B
        ret                                     ; CS:80BA  C3
loc_80BB:
        push si                                 ; CS:80BB  56
        cmp byte ptr [3B0h], 0Ah                ; CS:80BC  803EB0030A
        jz loc_80E1                             ; CS:80C1  741E
        call loc_80E3                           ; CS:80C3  E81D00
        mov [si], ax                            ; CS:80C6  8904
        mov [si+2], bx                          ; CS:80C8  895C02
        mov byte ptr [si+9], 0F6h               ; CS:80CB  C64409F6
        mov word ptr [si+6], 0FFF6h             ; CS:80CF  C74406F6FF
        mov word ptr [si+4], 0                  ; CS:80D4  C744040000
        mov byte ptr [si+8], 0                  ; CS:80D9  C6440800
        inc byte ptr [3B0h]                     ; CS:80DD  FE06B003
loc_80E1:
        pop si                                  ; CS:80E1  5E
        ret                                     ; CS:80E2  C3
loc_80E3:
        push cx                                 ; CS:80E3  51
        mov si, 0CEC8h                          ; CS:80E4  BEC8CE
        mov cx, 0Ah                             ; CS:80E7  B90A00
loc_80EA:
        cmp byte ptr [si+9], 0                  ; CS:80EA  807C0900
        jz loc_80F5                             ; CS:80EE  7405
        add si, 0Ch                             ; CS:80F0  83C60C
        loop loc_80EA                           ; CS:80F3  E2F5
loc_80F5:
        pop cx                                  ; CS:80F5  59
        ret                                     ; CS:80F6  C3
loc_80F7:
        mov byte ptr [3B0h], 0                  ; CS:80F7  C606B00300
        mov si, 0CEC8h                          ; CS:80FC  BEC8CE
        mov cx, 0Ah                             ; CS:80FF  B90A00
loc_8102:
        mov byte ptr [si+9], 0                  ; CS:8102  C6440900
        add si, 0Ch                             ; CS:8106  83C60C
        loop loc_8102                           ; CS:8109  E2F7
        ret                                     ; CS:810B  C3
loc_810C:
        ret                                     ; CS:810C  C3
        cmp byte ptr [3B0h], 0                  ; CS:810D  803EB00300
        jz loc_810C                             ; CS:8112  74F8
        mov si, 0CEC8h                          ; CS:8114  BEC8CE
        mov cx, 0Ah                             ; CS:8117  B90A00
loc_811A:
        mov dl, [si+9]                          ; CS:811A  8A5409
        or dl, dl                               ; CS:811D  0AD2
        jnz loc_8124                            ; CS:811F  7503
        jmp loc_8217                            ; CS:8121  E9F300
loc_8124:
        jns loc_8129                            ; CS:8124  7903
        jmp loc_8234                            ; CS:8126  E90B01
loc_8129:
        cmp byte ptr [si+8], 0                  ; CS:8129  807C0800
        jns loc_8132                            ; CS:812D  7903
        jmp loc_82BB                            ; CS:812F  E98901
loc_8132:
        inc byte ptr [si+8]                     ; CS:8132  FE4408
        and byte ptr [si+8], 3                  ; CS:8135  80640803
        cmp word ptr [g_invuln_timer], 0        ; CS:8139  833EFA0200
        jz loc_8143                             ; CS:813E  7403
        jmp loc_8222                            ; CS:8140  E9DF00
loc_8143:
        cmp word ptr [si+0Ah], 0                ; CS:8143  837C0A00
        jnz loc_8196                            ; CS:8147  754D
        mov bx, [si+2]                          ; CS:8149  8B5C02
loc_814C:
        call 3836h                              ; CS:814C  E8E7B6
        mov bx, ax                              ; CS:814F  8BD8
        call 3836h                              ; CS:8151  E8E2B6
        and ax, 7                               ; CS:8154  250700
        and bx, 7                               ; CS:8157  83E307
        add ax, 2                               ; CS:815A  050200
        add bx, 2                               ; CS:815D  83C302
        push cx                                 ; CS:8160  51
        mov cx, [si]                            ; CS:8161  8B0C
        mov dx, [si+2]                          ; CS:8163  8B5402
        add cx, 4                               ; CS:8166  83C104
        add dx, 0Ch                             ; CS:8169  83C20C
        cmp cx, [g_hero_x]                      ; CS:816C  3B0E7A01
        jl loc_8174                             ; CS:8170  7C02
        neg ax                                  ; CS:8172  F7D8
loc_8174:
        cmp dx, [g_hero_y]                      ; CS:8174  3B167C01
        jl loc_817C                             ; CS:8178  7C02
        neg bx                                  ; CS:817A  F7DB
loc_817C:
        mov [si+4], ax                          ; CS:817C  894404
        mov [si+6], bx                          ; CS:817F  895C06
        call 3836h                              ; CS:8182  E8B1B6
        and ax, 7                               ; CS:8185  250700
        add ax, 3                               ; CS:8188  050300
        mov [si+0Ah], ax                        ; CS:818B  89440A
        mov ax, [si]                            ; CS:818E  8B04
        mov bx, [si+2]                          ; CS:8190  8B5C02
        pop cx                                  ; CS:8193  59
        jmp short loc_81C8                      ; CS:8194  EB32
loc_8196:
        mov ax, [si]                            ; CS:8196  8B04
        mov bx, [si+2]                          ; CS:8198  8B5C02
        add ax, [si+4]                          ; CS:819B  034404
        add bx, [si+6]                          ; CS:819E  035C06
        mov [si], ax                            ; CS:81A1  8904
        mov [si+2], bx                          ; CS:81A3  895C02
        dec word ptr [si+0Ah]                   ; CS:81A6  FF4C0A
        jnz loc_81C8                            ; CS:81A9  751D
        mov dx, [si+4]                          ; CS:81AB  8B5404
        or dx, [si+6]                           ; CS:81AE  0B5406
        jz loc_814C                             ; CS:81B1  7499
        call 3836h                              ; CS:81B3  E880B6
        and ax, 0Fh                             ; CS:81B6  250F00
        mov [si+0Ah], ax                        ; CS:81B9  89440A
        mov word ptr [si+4], 0                  ; CS:81BC  C744040000
        mov word ptr [si+6], 0                  ; CS:81C1  C744060000
        mov ax, [si]                            ; CS:81C6  8B04
loc_81C8:
        sub dx, dx                              ; CS:81C8  2BD2
        cmp word ptr [si+4], 0                  ; CS:81CA  837C0400
        jz loc_81D8                             ; CS:81CE  7408
        js loc_81D5                             ; CS:81D0  7803
        mov dx, 4                               ; CS:81D2  BA0400
loc_81D5:
        add dx, 4                               ; CS:81D5  83C204
loc_81D8:
        add dl, [si+8]                          ; CS:81D8  025408
        add dx, 1EDh                            ; CS:81DB  81C2ED01
        mov [g_blit_sprite_id], dx              ; CS:81DF  89160800
        push si                                 ; CS:81E3  56
        push ax                                 ; CS:81E4  50
        push bx                                 ; CS:81E5  53
        push cx                                 ; CS:81E6  51
        push dx                                 ; CS:81E7  52
        call loc_827E                           ; CS:81E8  E89300
        sub ax, [g_cam_x]                       ; CS:81EB  2B060A00
        sub bx, [g_cam_y]                       ; CS:81EF  2B1E0C00
        cmp ax, 0FFE0h                          ; CS:81F3  3DE0FF
        jl loc_8229                             ; CS:81F6  7C31
        cmp ax, 160h                            ; CS:81F8  3D6001
        jnl loc_8229                            ; CS:81FB  7D2C
        cmp bx, 0FFE0h                          ; CS:81FD  83FBE0
        jl loc_8229                             ; CS:8200  7C27
        cmp bx, 0E0h                            ; CS:8202  81FBE000
        jnl loc_8229                            ; CS:8206  7D21
        mov [g_blit_x], ax                      ; CS:8208  A30400
        mov [g_blit_y], bx                      ; CS:820B  891E0600
        call gfx_thunk_blit_spr1                ; CS:820F  E857B3
        pop dx                                  ; CS:8212  5A
        pop cx                                  ; CS:8213  59
        pop bx                                  ; CS:8214  5B
        pop ax                                  ; CS:8215  58
        pop si                                  ; CS:8216  5E
loc_8217:
        add si, 0Ch                             ; CS:8217  83C60C
        loop loc_821E                           ; CS:821A  E202
        jmp short loc_8221                      ; CS:821C  EB03
loc_821E:
        jmp loc_811A                            ; CS:821E  E9F9FE
loc_8221:
        ret                                     ; CS:8221  C3
loc_8222:
        mov ax, [si]                            ; CS:8222  8B04
        mov bx, [si+2]                          ; CS:8224  8B5C02
        jmp short loc_81C8                      ; CS:8227  EB9F
loc_8229:
        pop dx                                  ; CS:8229  5A
        pop cx                                  ; CS:822A  59
        pop bx                                  ; CS:822B  5B
        pop ax                                  ; CS:822C  58
        pop si                                  ; CS:822D  5E
        mov byte ptr [si+9], 0                  ; CS:822E  C6440900
        jmp short loc_8217                      ; CS:8232  EBE3
loc_8234:
        mov ax, [si]                            ; CS:8234  8B04
        mov bx, [si+2]                          ; CS:8236  8B5C02
        add bx, [si+6]                          ; CS:8239  035C06
        inc word ptr [si+6]                     ; CS:823C  FF4406
        inc byte ptr [si+9]                     ; CS:823F  FE4409
        js loc_8257                             ; CS:8242  7813
        mov byte ptr [si+9], 14h                ; CS:8244  C6440914
        mov word ptr [si+4], 0                  ; CS:8248  C744040000
        mov word ptr [si+6], 0                  ; CS:824D  C744060000
        mov word ptr [si+0Ah], 0Fh              ; CS:8252  C7440A0F00
loc_8257:
        mov [si+2], bx                          ; CS:8257  895C02
        mov word ptr [g_blit_sprite_id], 1ECh   ; CS:825A  C7060800EC01
        push ax                                 ; CS:8260  50
        push bx                                 ; CS:8261  53
        push cx                                 ; CS:8262  51
        push dx                                 ; CS:8263  52
        push si                                 ; CS:8264  56
        sub ax, [g_cam_x]                       ; CS:8265  2B060A00
        sub bx, [g_cam_y]                       ; CS:8269  2B1E0C00
        mov [g_blit_x], ax                      ; CS:826D  A30400
        mov [g_blit_y], bx                      ; CS:8270  891E0600
        call gfx_thunk_blit_spr1                ; CS:8274  E8F2B2
        pop si                                  ; CS:8277  5E
        pop dx                                  ; CS:8278  5A
        pop cx                                  ; CS:8279  59
        pop bx                                  ; CS:827A  5B
        pop ax                                  ; CS:827B  58
        jmp short loc_8217                      ; CS:827C  EB99
loc_827E:
        push ax                                 ; CS:827E  50
        mov al, [si+9]                          ; CS:827F  8A4409
        cbw                                     ; CS:8282  98
        mov bp, ax                              ; CS:8283  8BE8
        pop ax                                  ; CS:8285  58
        mov word ptr [1E2h], 18h                ; CS:8286  C706E2011800
        mov word ptr [1E4h], 18h                ; CS:828C  C706E4011800
        call 0A9E4h                             ; CS:8292  E84F27
        or bp, bp                               ; CS:8295  0BED
        js loc_82A1                             ; CS:8297  7808
        push ax                                 ; CS:8299  50
        mov ax, bp                              ; CS:829A  8BC5
        mov [si+9], al                          ; CS:829C  884409
        pop ax                                  ; CS:829F  58
        ret                                     ; CS:82A0  C3
loc_82A1:
        mov byte ptr [si+8], 0FFh               ; CS:82A1  C64408FF
        mov byte ptr [si+9], 1                  ; CS:82A5  C6440901
        sub word ptr [si], 4                    ; CS:82A9  832C04
        sub word ptr [si+2], 4                  ; CS:82AC  836C0204
        mov dl, 5                               ; CS:82B0  B205
        clc                                     ; CS:82B2  F8
        push ax                                 ; CS:82B3  50
        push bx                                 ; CS:82B4  53
        call 0C8Bh                              ; CS:82B5  E8D389
        pop bx                                  ; CS:82B8  5B
        pop ax                                  ; CS:82B9  58
        ret                                     ; CS:82BA  C3
loc_82BB:
        mov dx, [si]                            ; CS:82BB  8B14
        mov bx, [si+2]                          ; CS:82BD  8B5C02
        add dx, [si+4]                          ; CS:82C0  035404
        add bx, [si+6]                          ; CS:82C3  035C06
        mov [si], dx                            ; CS:82C6  8914
        mov [si+2], bx                          ; CS:82C8  895C02
        sub dx, [g_cam_x]                       ; CS:82CB  2B160A00
        sub bx, [g_cam_y]                       ; CS:82CF  2B1E0C00
        mov al, [si+8]                          ; CS:82D3  8A4408
        cbw                                     ; CS:82D6  98
        neg ax                                  ; CS:82D7  F7D8
        dec ax                                  ; CS:82D9  48
        add ax, 5Bh                             ; CS:82DA  055B00
        mov [g_blit_x], dx                      ; CS:82DD  89160400
        mov [g_blit_y], bx                      ; CS:82E1  891E0600
        mov [g_blit_sprite_id], ax              ; CS:82E5  A30800
        push si                                 ; CS:82E8  56
        push cx                                 ; CS:82E9  51
        call gfx_thunk_blit_spr1                ; CS:82EA  E87CB2
        pop cx                                  ; CS:82ED  59
        pop si                                  ; CS:82EE  5E
        dec byte ptr [si+8]                     ; CS:82EF  FE4C08
        cmp byte ptr [si+8], 0EEh               ; CS:82F2  807C08EE
        jng loc_82FB                            ; CS:82F6  7E03
        jmp loc_8217                            ; CS:82F8  E91CFF
loc_82FB:
        mov byte ptr [si+9], 0                  ; CS:82FB  C6440900
        dec byte ptr [3B0h]                     ; CS:82FF  FE0EB003
        jmp loc_8217                            ; CS:8303  E911FF
        push si                                 ; CS:8306  56
        push cx                                 ; CS:8307  51
        mov si, 0CF40h                          ; CS:8308  BE40CF
        mov cx, 0Ah                             ; CS:830B  B90A00
loc_830E:
        cmp word ptr [si+4], 0                  ; CS:830E  837C0400
        js loc_831D                             ; CS:8312  7809
        add si, 0Eh                             ; CS:8314  83C60E
        loop loc_830E                           ; CS:8317  E2F5
        pop cx                                  ; CS:8319  59
        pop si                                  ; CS:831A  5E
        stc                                     ; CS:831B  F9
        ret                                     ; CS:831C  C3
loc_831D:
        mov word ptr [si+4], 19h                ; CS:831D  C744041900
        add ax, [g_cam_x]                       ; CS:8322  03060A00
        mov [si], ax                            ; CS:8326  8904
        mov [si+2], bx                          ; CS:8328  895C02
        mov word ptr [si+8], 0                  ; CS:832B  C744080000
        mov word ptr [si+0Ah], 0                ; CS:8330  C7440A0000
        mov word ptr [si+0Ch], 0                ; CS:8335  C7440C0000
        mov word ptr [si+6], 0FFFFh             ; CS:833A  C74406FFFF
        mov byte ptr [cs:smc_gate_835C], 90h    ; CS:833F  2EC6065C8390  | SMC -> smc_gate_835C
        pop cx                                  ; CS:8345  59
        pop si                                  ; CS:8346  5E
        clc                                     ; CS:8347  F8
        ret                                     ; CS:8348  C3
loc_8349:
        mov di, 0CF40h                          ; CS:8349  BF40CF
        mov cx, 8Ch                             ; CS:834C  B98C00
        push ds                                 ; CS:834F  1E
        pop es                                  ; CS:8350  07
        mov al, 0FFh                            ; CS:8351  B0FF
        rep stosb                               ; CS:8353  F3AA
        mov byte ptr [cs:smc_gate_835C], 0C3h   ; CS:8355  2EC6065C83C3  | SMC -> smc_gate_835C
        ret                                     ; CS:835B  C3

smc_gate_835C:
        ret                                     ; CS:835C  C3
        mov si, 0CF40h                          ; CS:835D  BE40CF
        mov cx, 0Ah                             ; CS:8360  B90A00
        mov byte ptr [3B1h], 0                  ; CS:8363  C606B10300
loc_8368:
        cmp word ptr [si+4], 0                  ; CS:8368  837C0400
        js loc_8377                             ; CS:836C  7809
        inc byte ptr [3B1h]                     ; CS:836E  FE06B103
        push cx                                 ; CS:8372  51
        call loc_838A                           ; CS:8373  E81400
        pop cx                                  ; CS:8376  59
loc_8377:
        add si, 0Eh                             ; CS:8377  83C60E
        loop loc_8368                           ; CS:837A  E2EC
        cmp byte ptr [3B1h], 0                  ; CS:837C  803EB10300
        jnz loc_8389                            ; CS:8381  7506
        mov byte ptr [cs:smc_gate_835C], 0C3h   ; CS:8383  2EC6065C83C3  | SMC -> smc_gate_835C
loc_8389:
        ret                                     ; CS:8389  C3
loc_838A:
        cmp word ptr [si+6], 1234h              ; CS:838A  817C063412
        jnz loc_8394                            ; CS:838F  7503
        jmp loc_85CE                            ; CS:8391  E93A02
loc_8394:
        call loc_8591                           ; CS:8394  E8FA01
        cmp word ptr [si+6], 1234h              ; CS:8397  817C063412
        jnz loc_83A1                            ; CS:839C  7503
        jmp loc_85CE                            ; CS:839E  E92D02
loc_83A1:
        jng loc_83A6                            ; CS:83A1  7E03
        jmp loc_8460                            ; CS:83A3  E9BA00
loc_83A6:
        cmp word ptr [si+6], 0                  ; CS:83A6  837C0600
        jns loc_83AF                            ; CS:83AA  7903
        jmp loc_84C2                            ; CS:83AC  E91301
loc_83AF:
        cmp word ptr [g_invuln_timer], 0        ; CS:83AF  833EFA0200
        jnz loc_83C1                            ; CS:83B4  750B
        mov ax, [si+0Ch]                        ; CS:83B6  8B440C
        add [si+2], ax                          ; CS:83B9  014402
        mov ax, [si+0Ah]                        ; CS:83BC  8B440A
        add [si], ax                            ; CS:83BF  0104
loc_83C1:
        mov ax, [si]                            ; CS:83C1  8B04
        mov bx, [si+2]                          ; CS:83C3  8B5C02
        sub ax, [g_cam_x]                       ; CS:83C6  2B060A00
        sub bx, [g_cam_y]                       ; CS:83CA  2B1E0C00
        jns loc_83D3                            ; CS:83CE  7903
        jmp loc_84C1                            ; CS:83D0  E9EE00
loc_83D3:
        mov cx, 1F9h                            ; CS:83D3  B9F901
        add cx, [si+8]                          ; CS:83D6  034C08
        add cx, [si+6]                          ; CS:83D9  034C06
        push si                                 ; CS:83DC  56
        mov [g_blit_x], ax                      ; CS:83DD  A30400
        mov [g_blit_y], bx                      ; CS:83E0  891E0600
        mov [g_blit_sprite_id], cx              ; CS:83E4  890E0800
        call gfx_thunk_blit_spr1                ; CS:83E8  E87EB1
        pop si                                  ; CS:83EB  5E
        cmp word ptr [g_invuln_timer], 0        ; CS:83EC  833EFA0200
        jnz loc_83F6                            ; CS:83F1  7503
        call loc_83FE                           ; CS:83F3  E80800
loc_83F6:
        inc word ptr [si+6]                     ; CS:83F6  FF4406
        and word ptr [si+6], 3                  ; CS:83F9  83640603
        ret                                     ; CS:83FD  C3
loc_83FE:
        mov ax, [si]                            ; CS:83FE  8B04
        mov bx, [si+2]                          ; CS:8400  8B5C02
        mov cx, [si+0Ah]                        ; CS:8403  8B4C0A
        mov dx, [si+0Ch]                        ; CS:8406  8B540C
        cmp ax, [g_hero_x]                      ; CS:8409  3B067A01
        jl loc_8414                             ; CS:840D  7C05
        jz loc_8415                             ; CS:840F  7404
        dec cx                                  ; CS:8411  49
        jmp short loc_8415                      ; CS:8412  EB01
loc_8414:
        inc cx                                  ; CS:8414  41
loc_8415:
        cmp bx, [g_hero_y]                      ; CS:8415  3B1E7C01
        jl loc_8420                             ; CS:8419  7C05
        jz loc_8421                             ; CS:841B  7404
        dec dx                                  ; CS:841D  4A
        jmp short loc_8421                      ; CS:841E  EB01
loc_8420:
        inc dx                                  ; CS:8420  42
loc_8421:
        cmp cx, 2                               ; CS:8421  83F902
        jl loc_842B                             ; CS:8424  7C05
        mov word ptr [si+8], 4                  ; CS:8426  C744080400
loc_842B:
        cmp cx, 0FFFEh                          ; CS:842B  83F9FE
        jg loc_8435                             ; CS:842E  7F05
        mov word ptr [si+8], 0                  ; CS:8430  C744080000
loc_8435:
        cmp cx, 3                               ; CS:8435  83F903
        jng loc_843F                            ; CS:8438  7E05
        mov cx, 3                               ; CS:843A  B90300
        jmp short loc_8447                      ; CS:843D  EB08
loc_843F:
        cmp cx, 0FFFDh                          ; CS:843F  83F9FD
        jnl loc_8447                            ; CS:8442  7D03
        mov cx, 0FFFDh                          ; CS:8444  B9FDFF
loc_8447:
        cmp dx, 2                               ; CS:8447  83FA02
        jng loc_8451                            ; CS:844A  7E05
        mov dx, 2                               ; CS:844C  BA0200
        jmp short loc_8459                      ; CS:844F  EB08
loc_8451:
        cmp dx, 0FFFEh                          ; CS:8451  83FAFE
        jnl loc_8459                            ; CS:8454  7D03
        mov dx, 0FFFEh                          ; CS:8456  BAFEFF
loc_8459:
        mov [si+0Ah], cx                        ; CS:8459  894C0A
        mov [si+0Ch], dx                        ; CS:845C  89540C
        ret                                     ; CS:845F  C3
loc_8460:
        cmp word ptr [g_invuln_timer], 0        ; CS:8460  833EFA0200
        jnz loc_846D                            ; CS:8465  7506
        mov ax, [si+0Ch]                        ; CS:8467  8B440C
        add [si+2], ax                          ; CS:846A  014402
loc_846D:
        mov ax, [si]                            ; CS:846D  8B04
        mov bx, [si+2]                          ; CS:846F  8B5C02
        sub ax, [g_cam_x]                       ; CS:8472  2B060A00
        sub bx, [g_cam_y]                       ; CS:8476  2B1E0C00
        mov cx, 1F9h                            ; CS:847A  B9F901
        mov dx, [g_hero_x]                      ; CS:847D  8B167A01
        sub dx, [g_cam_x]                       ; CS:8481  2B160A00
        mov word ptr [si+8], 0                  ; CS:8485  C744080000
        cmp ax, dx                              ; CS:848A  3BC2
        jg loc_8495                             ; CS:848C  7F07
        add cx, 4                               ; CS:848E  83C104
        add word ptr [si+8], 4                  ; CS:8491  83440804
loc_8495:
        push si                                 ; CS:8495  56
        mov [g_blit_x], ax                      ; CS:8496  A30400
        mov [g_blit_y], bx                      ; CS:8499  891E0600
        mov [g_blit_sprite_id], cx              ; CS:849D  890E0800
        call gfx_thunk_blit_spr1                ; CS:84A1  E8C5B0
        pop si                                  ; CS:84A4  5E
        cmp byte ptr [g_tick_flip], 0           ; CS:84A5  803E6C0300
        jz loc_84C1                             ; CS:84AA  7415
        cmp word ptr [g_invuln_timer], 0        ; CS:84AC  833EFA0200
        jnz loc_84C1                            ; CS:84B1  750E
        inc word ptr [si+0Ch]                   ; CS:84B3  FF440C
        cmp word ptr [si+0Ch], 8                ; CS:84B6  837C0C08
        jng loc_84C1                            ; CS:84BA  7E05
        mov word ptr [si+6], 0                  ; CS:84BC  C744060000
loc_84C1:
        ret                                     ; CS:84C1  C3
loc_84C2:
        mov ax, [si]                            ; CS:84C2  8B04
        mov bx, [si+2]                          ; CS:84C4  8B5C02
        sub ax, [g_cam_x]                       ; CS:84C7  2B060A00
        sub bx, [g_cam_y]                       ; CS:84CB  2B1E0C00
        mov cx, 1F9h                            ; CS:84CF  B9F901
        mov dx, [g_hero_x]                      ; CS:84D2  8B167A01
        sub dx, [g_cam_x]                       ; CS:84D6  2B160A00
        mov bp, dx                              ; CS:84DA  8BEA
        sub dx, 10h                             ; CS:84DC  83EA10
        add bp, 40h                             ; CS:84DF  83C540
        cmp ax, dx                              ; CS:84E2  3BC2
        jl loc_84EF                             ; CS:84E4  7C09
        cmp ax, bp                              ; CS:84E6  3BC5
        jg loc_84F4                             ; CS:84E8  7F0A
        add cx, 9                               ; CS:84EA  83C109
        jmp short loc_84F7                      ; CS:84ED  EB08
loc_84EF:
        add cx, 0Ah                             ; CS:84EF  83C10A
        jmp short loc_84F7                      ; CS:84F2  EB03
loc_84F4:
        add cx, 8                               ; CS:84F4  83C108
loc_84F7:
        push si                                 ; CS:84F7  56
        mov [g_blit_x], ax                      ; CS:84F8  A30400
        mov [g_blit_y], bx                      ; CS:84FB  891E0600
        mov [g_blit_sprite_id], cx              ; CS:84FF  890E0800
        call gfx_thunk_blit_spr1                ; CS:8503  E863B0
        pop si                                  ; CS:8506  5E
        mov ax, [si]                            ; CS:8507  8B04
        mov bx, [si+2]                          ; CS:8509  8B5C02
        sub ax, [g_cam_x]                       ; CS:850C  2B060A00
        sub bx, [g_cam_y]                       ; CS:8510  2B1E0C00
        js loc_8539                             ; CS:8514  7823
        or ax, ax                               ; CS:8516  0BC0
        js loc_8539                             ; CS:8518  781F
        cmp ax, 120h                            ; CS:851A  3D2001
        jg loc_8539                             ; CS:851D  7F1A
        cmp bx, 78h                             ; CS:851F  83FB78
        jnl loc_8539                            ; CS:8522  7D15
        call 3836h                              ; CS:8524  E80FB3
        cmp ax, 9C4h                            ; CS:8527  3DC409
        ja loc_8538                             ; CS:852A  770C
        cmp word ptr [g_invuln_timer], 0        ; CS:852C  833EFA0200
        jnz loc_8538                            ; CS:8531  7505
        mov word ptr [si+6], 2345h              ; CS:8533  C744064523
loc_8538:
        ret                                     ; CS:8538  C3
loc_8539:
        cmp ax, 158h                            ; CS:8539  3D5801
        jnl loc_854F                            ; CS:853C  7D11
        cmp ax, 0FFD0h                          ; CS:853E  3DD0FF
        jng loc_854F                            ; CS:8541  7E0C
        cmp bx, 0FFD0h                          ; CS:8543  83FBD0
        jng loc_854F                            ; CS:8546  7E07
        cmp bx, 0D8h                            ; CS:8548  81FBD800
        jnl loc_854F                            ; CS:854C  7D01
        ret                                     ; CS:854E  C3
loc_854F:
        add ax, [g_cam_x]                       ; CS:854F  03060A00
        add bx, [g_cam_y]                       ; CS:8553  031E0C00
        mov cx, 6Ch                             ; CS:8557  B96C00
        push si                                 ; CS:855A  56
        call loc_8565                           ; CS:855B  E80700
        pop si                                  ; CS:855E  5E
        mov word ptr [si+4], 0FFFFh             ; CS:855F  C74404FFFF
        ret                                     ; CS:8564  C3
loc_8565:
        push cx                                 ; CS:8565  51
        call obj_alloc_slot                     ; CS:8566  E86EB3
        pop cx                                  ; CS:8569  59
        js loc_8590                             ; CS:856A  7824
        mov [ds:bp+0], ax                       ; CS:856C  3E894600
        add bp, 2                               ; CS:8570  83C502
        mov [ds:bp+0], bx                       ; CS:8573  3E895E00
        add bp, 2                               ; CS:8577  83C502
        sub cx, 0Bh                             ; CS:857A  83E90B
        mov [ds:bp+0], cx                       ; CS:857D  3E894E00
        mov word ptr [ds:bp+2], 0               ; CS:8581  3EC746020000
        mov bp, 438h                            ; CS:8587  BD3804
        add bp, dx                              ; CS:858A  03EA
        mov byte ptr [bp+0], 0FFh               ; CS:858C  C64600FF
loc_8590:
        ret                                     ; CS:8590  C3
loc_8591:
        mov word ptr [1E2h], 18h                ; CS:8591  C706E2011800
        mov word ptr [1E4h], 18h                ; CS:8597  C706E4011800
        mov ax, [si]                            ; CS:859D  8B04
        mov bx, [si+2]                          ; CS:859F  8B5C02
        mov bp, [si+4]                          ; CS:85A2  8B6C04
        call 0A9E4h                             ; CS:85A5  E83C24
        or bp, bp                               ; CS:85A8  0BED
        js loc_85B0                             ; CS:85AA  7804
        mov [si+4], bp                          ; CS:85AC  896C04
        ret                                     ; CS:85AF  C3
loc_85B0:
        mov word ptr [si+4], 0                  ; CS:85B0  C744040000
        mov word ptr [si+8], 0                  ; CS:85B5  C744080000
        mov dl, 5                               ; CS:85BA  B205
        cmp word ptr [si+6], 0                  ; CS:85BC  837C0600
        js loc_85C4                             ; CS:85C0  7802
        mov dl, 25h                             ; CS:85C2  B225
loc_85C4:
        clc                                     ; CS:85C4  F8
        call 0C8Bh                              ; CS:85C5  E8C386
        mov word ptr [si+6], 1234h              ; CS:85C8  C744063412
        ret                                     ; CS:85CD  C3
loc_85CE:
        mov ax, [si+0Ah]                        ; CS:85CE  8B440A
        add [si], ax                            ; CS:85D1  0104
        mov ax, [si+0Ch]                        ; CS:85D3  8B440C
        add [si+2], ax                          ; CS:85D6  014402
        mov ax, [si]                            ; CS:85D9  8B04
        mov bx, [si+2]                          ; CS:85DB  8B5C02
        sub ax, [g_cam_x]                       ; CS:85DE  2B060A00
        sub bx, [g_cam_y]                       ; CS:85E2  2B1E0C00
        mov cx, [si+8]                          ; CS:85E6  8B4C08
        add cx, 5Bh                             ; CS:85E9  83C15B
        push si                                 ; CS:85EC  56
        sub ax, 8                               ; CS:85ED  2D0800
        sub bx, 8                               ; CS:85F0  83EB08
        mov [g_blit_x], ax                      ; CS:85F3  A30400
        mov [g_blit_y], bx                      ; CS:85F6  891E0600
        mov [g_blit_sprite_id], cx              ; CS:85FA  890E0800
        call gfx_thunk_blit_spr1                ; CS:85FE  E868AF
        pop si                                  ; CS:8601  5E
        inc word ptr [si+8]                     ; CS:8602  FF4408
        cmp word ptr [si+8], 11h                ; CS:8605  837C0811
        jl loc_8610                             ; CS:8609  7C05
        mov word ptr [si+4], 0FFFFh             ; CS:860B  C74404FFFF
loc_8610:
        ret                                     ; CS:8610  C3
        cmp byte ptr [g_world_num], 2           ; CS:8611  803E420002
        jz loc_8619                             ; CS:8616  7401
        ret                                     ; CS:8618  C3
loc_8619:
        mov si, 0CFCCh                          ; CS:8619  BECCCF
        mov cx, 0Ah                             ; CS:861C  B90A00
loc_861F:
        cmp word ptr [si], 0                    ; CS:861F  833C00
        js loc_862B                             ; CS:8622  7807
        add si, 0Ah                             ; CS:8624  83C60A
        loop loc_861F                           ; CS:8627  E2F6
        stc                                     ; CS:8629  F9
        ret                                     ; CS:862A  C3
loc_862B:
        add ax, [g_cam_x]                       ; CS:862B  03060A00
        sub bx, 18h                             ; CS:862F  83EB18
        add ax, 3                               ; CS:8632  050300
        mov [si], ax                            ; CS:8635  8904
        add si, 2                               ; CS:8637  83C602
        mov [si], bx                            ; CS:863A  891C
        add si, 2                               ; CS:863C  83C602
        mov word ptr [si], 0FFFCh               ; CS:863F  C704FCFF
        add si, 2                               ; CS:8643  83C602
        mov word ptr [si], 3Ch                  ; CS:8646  C7043C00
        add si, 2                               ; CS:864A  83C602
        mov word ptr [si], 28h                  ; CS:864D  C7042800
        call 3836h                              ; CS:8651  E8E2B1
        and ax, 0Fh                             ; CS:8654  250F00
        add [si], ax                            ; CS:8657  0104
        mov byte ptr [cs:smc_gate_8687], 90h    ; CS:8659  2EC606878690  | SMC -> smc_gate_8687
        clc                                     ; CS:865F  F8
        ret                                     ; CS:8660  C3
loc_8661:
        mov byte ptr [cs:smc_gate_8687], 0C3h   ; CS:8661  2EC6068786C3  | SMC -> smc_gate_8687
        mov byte ptr [cs:smc_gate_894D], 0C3h   ; CS:8667  2EC6064D89C3  | SMC -> smc_gate_894D
        cmp byte ptr [g_world_num], 2           ; CS:866D  803E420002
        jnz loc_8681                            ; CS:8672  750D
        push ds                                 ; CS:8674  1E
        pop es                                  ; CS:8675  07
        mov di, 8014h                           ; CS:8676  BF1480
        mov ax, 0FFFFh                          ; CS:8679  B8FFFF
        mov cx, 80h                             ; CS:867C  B98000
        rep stosw                               ; CS:867F  F3AB
loc_8681:
        mov si, 0CFCCh                          ; CS:8681  BECCCF
        jmp loc_7F48                            ; CS:8684  E9C1F8

smc_gate_8687:
        ret                                     ; CS:8687  C3
        mov si, 0CFCCh                          ; CS:8688  BECCCF
        mov cx, 0Ah                             ; CS:868B  B90A00
        mov byte ptr [3B2h], 0                  ; CS:868E  C606B20300
loc_8693:
        cmp word ptr [si], 0                    ; CS:8693  833C00
        jns loc_869B                            ; CS:8696  7903
        jmp loc_878C                            ; CS:8698  E9F100
loc_869B:
        inc byte ptr [3B2h]                     ; CS:869B  FE06B203
        cmp word ptr [si+6], 0                  ; CS:869F  837C0600
        jns loc_86A8                            ; CS:86A3  7903
        jmp loc_87A4                            ; CS:86A5  E9FC00
loc_86A8:
        cmp word ptr [si+4], 0                  ; CS:86A8  837C0400
        jns loc_86B1                            ; CS:86AC  7903
        jmp loc_882E                            ; CS:86AE  E97D01
loc_86B1:
        cmp word ptr [g_invuln_timer], 0        ; CS:86B1  833EFA0200
        jz loc_86BB                             ; CS:86B6  7403
        jmp loc_873B                            ; CS:86B8  E98000
loc_86BB:
        cmp word ptr [si+8], 28h                ; CS:86BB  837C0828
        jg loc_8731                             ; CS:86BF  7F70
        mov ax, [si]                            ; CS:86C1  8B04
        mov bx, [g_hero_x]                      ; CS:86C3  8B1E7A01
        add bx, 20h                             ; CS:86C7  83C320
        cmp bx, ax                              ; CS:86CA  3BD8
        jl loc_8703                             ; CS:86CC  7C35
        sub bx, 38h                             ; CS:86CE  83EB38
        cmp bx, ax                              ; CS:86D1  3BD8
        jl loc_8736                             ; CS:86D3  7C61
        mov word ptr [si+4], 3                  ; CS:86D5  C744040300
        dec word ptr [si+8]                     ; CS:86DA  FF4C08
        jns loc_873B                            ; CS:86DD  795C
        mov word ptr [si+8], 2Ah                ; CS:86DF  C744082A00
        mov word ptr [206h], 5                  ; CS:86E4  C70606020500
        mov ax, [si]                            ; CS:86EA  8B04
        mov bx, [si+2]                          ; CS:86EC  8B5C02
        add ax, 18h                             ; CS:86EF  051800
        add bx, 6                               ; CS:86F2  83C306
        push si                                 ; CS:86F5  56
        push cx                                 ; CS:86F6  51
        call 2039h                              ; CS:86F7  E83F99
        pop cx                                  ; CS:86FA  59
        pop si                                  ; CS:86FB  5E
        mov word ptr [si+4], 4                  ; CS:86FC  C744040400
        jmp short loc_873B                      ; CS:8701  EB38
loc_8703:
        mov word ptr [si+4], 0                  ; CS:8703  C744040000
        dec word ptr [si+8]                     ; CS:8708  FF4C08
        jns loc_873B                            ; CS:870B  792E
        mov word ptr [si+8], 2Ah                ; CS:870D  C744082A00
        mov word ptr [206h], 0FFFBh             ; CS:8712  C7060602FBFF
        mov ax, [si]                            ; CS:8718  8B04
        mov bx, [si+2]                          ; CS:871A  8B5C02
        sub ax, 6                               ; CS:871D  2D0600
        add bx, 6                               ; CS:8720  83C306
        push si                                 ; CS:8723  56
        push cx                                 ; CS:8724  51
        call 1FE7h                              ; CS:8725  E8BF98
        pop cx                                  ; CS:8728  59
        pop si                                  ; CS:8729  5E
        mov word ptr [si+4], 1                  ; CS:872A  C744040100
        jmp short loc_873B                      ; CS:872F  EB0A
loc_8731:
        dec word ptr [si+8]                     ; CS:8731  FF4C08
        jmp short loc_873B                      ; CS:8734  EB05
loc_8736:
        mov word ptr [si+4], 2                  ; CS:8736  C744040200
loc_873B:
        mov ax, [si]                            ; CS:873B  8B04
        mov bx, [si+2]                          ; CS:873D  8B5C02
        mov word ptr [1E2h], 18h                ; CS:8740  C706E2011800
        mov word ptr [1E4h], 18h                ; CS:8746  C706E4011800
        mov bp, [si+6]                          ; CS:874C  8B6C06
        call 0A9E4h                             ; CS:874F  E89222
        mov [si+6], bp                          ; CS:8752  896C06
        mov ax, [si]                            ; CS:8755  8B04
        mov bx, [si+2]                          ; CS:8757  8B5C02
        mov dx, [si+4]                          ; CS:875A  8B5404
        sub ax, [g_cam_x]                       ; CS:875D  2B060A00
        sub bx, [g_cam_y]                       ; CS:8761  2B1E0C00
        add dx, 204h                            ; CS:8765  81C20402
        push si                                 ; CS:8769  56
        push cx                                 ; CS:876A  51
        mov [g_blit_x], ax                      ; CS:876B  A30400
        mov [g_blit_y], bx                      ; CS:876E  891E0600
        mov [g_blit_sprite_id], dx              ; CS:8772  89160800
        call gfx_thunk_blit_spr1                ; CS:8776  E8F0AD
        pop cx                                  ; CS:8779  59
        pop si                                  ; CS:877A  5E
        call loc_8806                           ; CS:877B  E88800
loc_877E:
        cmp word ptr [si+6], 0                  ; CS:877E  837C0600
        jns loc_878C                            ; CS:8782  7908
        mov word ptr [si+4], 0                  ; CS:8784  C744040000
        call loc_87EF                           ; CS:8789  E86300
loc_878C:
        add si, 0Ah                             ; CS:878C  83C60A
        loop loc_8793                           ; CS:878F  E202
        jmp short loc_8796                      ; CS:8791  EB03
loc_8793:
        jmp loc_8693                            ; CS:8793  E9FDFE
loc_8796:
        cmp byte ptr [3B2h], 0                  ; CS:8796  803EB20300
        jnz loc_87A3                            ; CS:879B  7506
        mov byte ptr [cs:smc_gate_8687], 0C3h   ; CS:879D  2EC6068786C3  | SMC -> smc_gate_8687
loc_87A3:
        ret                                     ; CS:87A3  C3
loc_87A4:
        mov ax, [si]                            ; CS:87A4  8B04
        mov bx, [si+2]                          ; CS:87A6  8B5C02
        mov dx, [si+4]                          ; CS:87A9  8B5404
        sub ax, 4                               ; CS:87AC  2D0400
        sub bx, 8                               ; CS:87AF  83EB08
        add dx, 6Ch                             ; CS:87B2  83C26C
        sub ax, [g_cam_x]                       ; CS:87B5  2B060A00
        sub bx, [g_cam_y]                       ; CS:87B9  2B1E0C00
        push si                                 ; CS:87BD  56
        push cx                                 ; CS:87BE  51
        mov [g_blit_x], ax                      ; CS:87BF  A30400
        mov [g_blit_y], bx                      ; CS:87C2  891E0600
        mov [g_blit_sprite_id], dx              ; CS:87C6  89160800
        call gfx_thunk_blit_spr1                ; CS:87CA  E89CAD
        add word ptr [g_blit_y], 18h            ; CS:87CD  8306060018
        call gfx_thunk_blit_spr1                ; CS:87D2  E894AD
        pop cx                                  ; CS:87D5  59
        pop si                                  ; CS:87D6  5E
        inc word ptr [si+4]                     ; CS:87D7  FF4404
        cmp word ptr [si+4], 4                  ; CS:87DA  837C0404
        jnz loc_87E3                            ; CS:87DE  7503
        jmp loc_88E5                            ; CS:87E0  E90201
loc_87E3:
        cmp word ptr [si+4], 7                  ; CS:87E3  837C0407
        jl loc_878C                             ; CS:87E7  7CA3
        mov word ptr [si], 0FFFFh               ; CS:87E9  C704FFFF
        jmp short loc_878C                      ; CS:87ED  EB9D
loc_87EF:
        mov ax, [si]                            ; CS:87EF  8B04
        mov bx, [si+2]                          ; CS:87F1  8B5C02
        add ax, 4                               ; CS:87F4  050400
        add bx, 18h                             ; CS:87F7  83C318
        push cx                                 ; CS:87FA  51
        mov cx, 2Dh                             ; CS:87FB  B92D00
        mov dx, 25h                             ; CS:87FE  BA2500
        call loc_8A27                           ; CS:8801  E82302
        pop cx                                  ; CS:8804  59
        ret                                     ; CS:8805  C3
loc_8806:
        mov ax, [si]                            ; CS:8806  8B04
        mov bx, [si+2]                          ; CS:8808  8B5C02
        sub ax, [g_cam_x]                       ; CS:880B  2B060A00
        sub bx, [g_cam_y]                       ; CS:880F  2B1E0C00
        add bx, 18h                             ; CS:8813  83C318
        sub ax, 3                               ; CS:8816  2D0300
        mov word ptr [g_blit_sprite_id], 11Dh   ; CS:8819  C70608001D01
        push cx                                 ; CS:881F  51
        push si                                 ; CS:8820  56
        mov [g_blit_x], ax                      ; CS:8821  A30400
        mov [g_blit_y], bx                      ; CS:8824  891E0600
        call gfx_thunk_blit_spr1                ; CS:8828  E83EAD
        pop si                                  ; CS:882B  5E
        pop cx                                  ; CS:882C  59
        ret                                     ; CS:882D  C3
loc_882E:
        cmp word ptr [si+4], 0FFFCh             ; CS:882E  837C04FC
        jz loc_8843                             ; CS:8832  740F
        cmp byte ptr [g_tick_flip], 0           ; CS:8834  803E6C0300
        jz loc_8878                             ; CS:8839  743D
        inc word ptr [si+4]                     ; CS:883B  FF4404
        jnz loc_8878                            ; CS:883E  7538
        jmp loc_86B1                            ; CS:8840  E96EFE
loc_8843:
        mov ax, [si]                            ; CS:8843  8B04
        mov bx, [si+2]                          ; CS:8845  8B5C02
        sub ax, [g_cam_x]                       ; CS:8848  2B060A00
        sub bx, [g_cam_y]                       ; CS:884C  2B1E0C00
        cmp ax, 140h                            ; CS:8850  3D4001
        jng loc_8858                            ; CS:8853  7E03
        jmp loc_88DE                            ; CS:8855  E98600
loc_8858:
        cmp ax, 0FFE8h                          ; CS:8858  3DE8FF
        jnl loc_8860                            ; CS:885B  7D03
        jmp loc_88DE                            ; CS:885D  E97E00
loc_8860:
        cmp bx, 8                               ; CS:8860  83FB08
        jl loc_88DE                             ; CS:8863  7C79
        cmp bx, 0B0h                            ; CS:8865  81FBB000
        jg loc_88DE                             ; CS:8869  7F73
        dec word ptr [si+8]                     ; CS:886B  FF4C08
        jns loc_8878                            ; CS:886E  7908
        mov word ptr [si+8], 27h                ; CS:8870  C744082700
        inc word ptr [si+4]                     ; CS:8875  FF4404
loc_8878:
        mov ax, [si]                            ; CS:8878  8B04
        mov bx, [si+2]                          ; CS:887A  8B5C02
        add bx, 0Fh                             ; CS:887D  83C30F
        add ax, 8                               ; CS:8880  050800
        mov word ptr [1E2h], 8                  ; CS:8883  C706E2010800
        mov word ptr [1E4h], 8                  ; CS:8889  C706E4010800
        mov bp, [si+6]                          ; CS:888F  8B6C06
        call 0A9E4h                             ; CS:8892  E84F21
        mov [si+6], bp                          ; CS:8895  896C06
        mov ax, [si]                            ; CS:8898  8B04
        mov bx, [si+2]                          ; CS:889A  8B5C02
        sub ax, [g_cam_x]                       ; CS:889D  2B060A00
        sub bx, [g_cam_y]                       ; CS:88A1  2B1E0C00
        mov [g_blit_x], ax                      ; CS:88A5  A30400
        mov [g_blit_y], bx                      ; CS:88A8  891E0600
        mov dx, [si+4]                          ; CS:88AC  8B5404
        cmp dx, 0FFFFh                          ; CS:88AF  83FAFF
        jnl loc_88C9                            ; CS:88B2  7D15
        add dx, 204h                            ; CS:88B4  81C20402
        push si                                 ; CS:88B8  56
        push cx                                 ; CS:88B9  51
        mov [g_blit_sprite_id], dx              ; CS:88BA  89160800
        call gfx_thunk_blit_spr2                ; CS:88BE  E8ADAC
        pop cx                                  ; CS:88C1  59
        pop si                                  ; CS:88C2  5E
        call loc_8806                           ; CS:88C3  E840FF
        jmp loc_877E                            ; CS:88C6  E9B5FE
loc_88C9:
        add dx, 204h                            ; CS:88C9  81C20402
        push si                                 ; CS:88CD  56
        push cx                                 ; CS:88CE  51
        mov [g_blit_sprite_id], dx              ; CS:88CF  89160800
        call gfx_thunk_blit_spr1                ; CS:88D3  E893AC
        pop cx                                  ; CS:88D6  59
        pop si                                  ; CS:88D7  5E
        call loc_8806                           ; CS:88D8  E82BFF
        jmp loc_877E                            ; CS:88DB  E9A0FE
loc_88DE:
        mov word ptr [si+8], 27h                ; CS:88DE  C744082700
        jmp short loc_8878                      ; CS:88E3  EB93
loc_88E5:
        push ds                                 ; CS:88E5  1E
        pop es                                  ; CS:88E6  07
        mov dx, 2                               ; CS:88E7  BA0200
        call 3836h                              ; CS:88EA  E849AF
        and ax, 1                               ; CS:88ED  250100
        add dx, ax                              ; CS:88F0  03D0
loc_88F2:
        mov di, 8014h                           ; CS:88F2  BF1480
        mov bp, 0Fh                             ; CS:88F5  BD0F00
loc_88F8:
        cmp word ptr [di+4], 0                  ; CS:88F8  837D0400
        js loc_8907                             ; CS:88FC  7809
        add di, 10h                             ; CS:88FE  83C710
        dec bp                                  ; CS:8901  4D
        jns loc_88F8                            ; CS:8902  79F4
        jmp loc_878C                            ; CS:8904  E985FE
loc_8907:
        movsw                                   ; CS:8907  A5
        movsw                                   ; CS:8908  A5
        sub si, 4                               ; CS:8909  83EE04
        sub di, 4                               ; CS:890C  83EF04
        add word ptr [di+2], 18h                ; CS:890F  83450218
        call 3836h                              ; CS:8913  E820AF
        and ax, 3                               ; CS:8916  250300
        neg ax                                  ; CS:8919  F7D8
        sub ax, 2                               ; CS:891B  2D0200
        mov [di+0Ah], ax                        ; CS:891E  89450A
        call 3836h                              ; CS:8921  E812AF
        mov bx, ax                              ; CS:8924  8BD8
        and ax, 3                               ; CS:8926  250300
        or bx, bx                               ; CS:8929  0BDB
        jns loc_892F                            ; CS:892B  7902
        neg ax                                  ; CS:892D  F7D8
loc_892F:
        mov [di+8], ax                          ; CS:892F  894508
        mov word ptr [di+6], 2Bh                ; CS:8932  C745062B00
        mov word ptr [di+4], 0                  ; CS:8937  C745040000
        mov word ptr [di+0Ch], 1                ; CS:893C  C7450C0100
        mov byte ptr [cs:smc_gate_894D], 90h    ; CS:8941  2EC6064D8990  | SMC -> smc_gate_894D
        dec dx                                  ; CS:8947  4A
        jns loc_88F2                            ; CS:8948  79A8
        jmp loc_878C                            ; CS:894A  E93FFE

smc_gate_894D:
        ret                                     ; CS:894D  C3
        mov si, 8014h                           ; CS:894E  BE1480
        mov cx, 10h                             ; CS:8951  B91000
        mov byte ptr [3AFh], 0                  ; CS:8954  C606AF0300
loc_8959:
        push cx                                 ; CS:8959  51
        cmp word ptr [si+4], 0                  ; CS:895A  837C0400
        jns loc_8963                            ; CS:895E  7903
        jmp loc_8A07                            ; CS:8960  E9A400
loc_8963:
        inc byte ptr [3AFh]                     ; CS:8963  FE06AF03
        cmp word ptr [si+6], 0                  ; CS:8967  837C0600
        jns loc_8970                            ; CS:896B  7903
        jmp loc_8A33                            ; CS:896D  E9C300
loc_8970:
        cmp word ptr [si+0Ch], 0                ; CS:8970  837C0C00
        jz loc_8979                             ; CS:8974  7403
        jmp loc_8AB1                            ; CS:8976  E93801
loc_8979:
        cmp word ptr [g_invuln_timer], 0        ; CS:8979  833EFA0200
        jnz loc_8983                            ; CS:897E  7503
        call loc_8A6C                           ; CS:8980  E8E900
loc_8983:
        mov ax, [si]                            ; CS:8983  8B04
        mov bx, [si+2]                          ; CS:8985  8B5C02
        mov bp, [si+6]                          ; CS:8988  8B6C06
        mov word ptr [1E2h], 18h                ; CS:898B  C706E2011800
        mov word ptr [1E4h], 10h                ; CS:8991  C706E4011000
        call 0A9E4h                             ; CS:8997  E84A20
        mov [si+6], bp                          ; CS:899A  896C06
        mov dx, [si+4]                          ; CS:899D  8B5404
        shl dx, 1                               ; CS:89A0  D1E2
        mov di, 360Ah                           ; CS:89A2  BF0A36
        add di, dx                              ; CS:89A5  03FA
        mov dx, [ss:di]                         ; CS:89A7  368B15
        cmp word ptr [si+8], 0                  ; CS:89AA  837C0800
        js loc_89B3                             ; CS:89AE  7803
        add dx, 3                               ; CS:89B0  83C203
loc_89B3:
        cmp bx, 400h                            ; CS:89B3  81FB0004
        jnl loc_8A20                            ; CS:89B7  7D67
        sub ax, [g_cam_x]                       ; CS:89B9  2B060A00
        sub bx, [g_cam_y]                       ; CS:89BD  2B1E0C00
        cmp ax, 0FF06h                          ; CS:89C1  3D06FF
        jl loc_8A20                             ; CS:89C4  7C5A
        cmp ax, 23Ah                            ; CS:89C6  3D3A02
        jg loc_8A20                             ; CS:89C9  7F55
        cmp bx, 0FF88h                          ; CS:89CB  83FB88
        jl loc_8A20                             ; CS:89CE  7C50
        cmp bx, 138h                            ; CS:89D0  81FB3801
        jg loc_8A20                             ; CS:89D4  7F4A
        push si                                 ; CS:89D6  56
        mov [g_blit_x], ax                      ; CS:89D7  A30400
        mov [g_blit_y], bx                      ; CS:89DA  891E0600
        mov [g_blit_sprite_id], dx              ; CS:89DE  89160800
        call gfx_thunk_blit_spr1                ; CS:89E2  E884AB
        pop si                                  ; CS:89E5  5E
        cmp word ptr [si+6], 0                  ; CS:89E6  837C0600
        jns loc_8A00                            ; CS:89EA  7914
        mov ax, [si]                            ; CS:89EC  8B04
        mov bx, [si+2]                          ; CS:89EE  8B5C02
        add ax, 4                               ; CS:89F1  050400
        dec bx                                  ; CS:89F4  4B
        mov dl, 10h                             ; CS:89F5  B210
        clc                                     ; CS:89F7  F8
        call 0C8Bh                              ; CS:89F8  E89082
        mov word ptr [si+4], 0                  ; CS:89FB  C744040000
loc_8A00:
        inc word ptr [si+4]                     ; CS:8A00  FF4404
        and word ptr [si+4], 3                  ; CS:8A03  83640403
loc_8A07:
        pop cx                                  ; CS:8A07  59
        add si, 10h                             ; CS:8A08  83C610
        loop loc_8A0F                           ; CS:8A0B  E202
        jmp short loc_8A12                      ; CS:8A0D  EB03
loc_8A0F:
        jmp loc_8959                            ; CS:8A0F  E947FF
loc_8A12:
        cmp byte ptr [3AFh], 0                  ; CS:8A12  803EAF0300
        jnz loc_8A1F                            ; CS:8A17  7506
        mov byte ptr [cs:smc_gate_894D], 0C3h   ; CS:8A19  2EC6064D89C3  | SMC -> smc_gate_894D
loc_8A1F:
        ret                                     ; CS:8A1F  C3
loc_8A20:
        mov word ptr [si+4], 0FFFFh             ; CS:8A20  C74404FFFF
        jmp short loc_8A07                      ; CS:8A25  EBE0
loc_8A27:
        push si                                 ; CS:8A27  56
        push dx                                 ; CS:8A28  52
        call item_popup_spawn                   ; CS:8A29  E83335
        pop dx                                  ; CS:8A2C  5A
        pop si                                  ; CS:8A2D  5E
        clc                                     ; CS:8A2E  F8
        call 0C8Bh                              ; CS:8A2F  E85982
        ret                                     ; CS:8A32  C3
loc_8A33:
        mov ax, [si]                            ; CS:8A33  8B04
        mov bx, [si+2]                          ; CS:8A35  8B5C02
        mov dx, [si+4]                          ; CS:8A38  8B5404
        sub ax, [g_cam_x]                       ; CS:8A3B  2B060A00
        sub bx, [g_cam_y]                       ; CS:8A3F  2B1E0C00
        sub ax, 4                               ; CS:8A43  2D0400
        sub bx, 11h                             ; CS:8A46  83EB11
        add dx, 6Ch                             ; CS:8A49  83C26C
        push si                                 ; CS:8A4C  56
        mov [g_blit_x], ax                      ; CS:8A4D  A30400
        mov [g_blit_y], bx                      ; CS:8A50  891E0600
        mov [g_blit_sprite_id], dx              ; CS:8A54  89160800
        call gfx_thunk_blit_spr1                ; CS:8A58  E80EAB
        pop si                                  ; CS:8A5B  5E
        inc word ptr [si+4]                     ; CS:8A5C  FF4404
        cmp word ptr [si+4], 7                  ; CS:8A5F  837C0407
        jl loc_8A07                             ; CS:8A63  7CA2
        mov word ptr [si+4], 0FFFFh             ; CS:8A65  C74404FFFF
        jmp short loc_8A07                      ; CS:8A6A  EB9B
loc_8A6C:
        mov dx, [si+8]                          ; CS:8A6C  8B5408
        add [si], dx                            ; CS:8A6F  0114
        mov ax, [si]                            ; CS:8A71  8B04
        mov bx, [si+2]                          ; CS:8A73  8B5C02
        add bx, 4                               ; CS:8A76  83C304
        or dx, dx                               ; CS:8A79  0BD2
        js loc_8A80                             ; CS:8A7B  7803
        add ax, 18h                             ; CS:8A7D  051800
loc_8A80:
        call loc_8A93                           ; CS:8A80  E81000
        cmp byte ptr [di], 1                    ; CS:8A83  803D01
        jz loc_8A8F                             ; CS:8A86  7407
        cmp byte ptr [di+80h], 1                ; CS:8A88  80BD800001
        jz loc_8A92                             ; CS:8A8D  7403
loc_8A8F:
        neg word ptr [si+8]                     ; CS:8A8F  F75C08
loc_8A92:
        ret                                     ; CS:8A92  C3
loc_8A93:
        and ax, 0FFE0h                          ; CS:8A93  25E0FF
        and bx, 0FFF0h                          ; CS:8A96  83E3F0
        mov di, 5004h                           ; CS:8A99  BF0450
        sar ax, 1                               ; CS:8A9C  D1F8
        sar ax, 1                               ; CS:8A9E  D1F8
        sar ax, 1                               ; CS:8AA0  D1F8
        sar ax, 1                               ; CS:8AA2  D1F8
        sar ax, 1                               ; CS:8AA4  D1F8
        shl bx, 1                               ; CS:8AA6  D1E3
        shl bx, 1                               ; CS:8AA8  D1E3
        shl bx, 1                               ; CS:8AAA  D1E3
        add di, ax                              ; CS:8AAC  03F8
        add di, bx                              ; CS:8AAE  03FB
        ret                                     ; CS:8AB0  C3
loc_8AB1:
        mov ax, [si]                            ; CS:8AB1  8B04
        mov bx, [si+2]                          ; CS:8AB3  8B5C02
        add ax, [si+8]                          ; CS:8AB6  034408
        add bx, [si+0Ah]                        ; CS:8AB9  035C0A
        inc word ptr [si+0Ah]                   ; CS:8ABC  FF440A
        cmp word ptr [si+0Ah], 8                ; CS:8ABF  837C0A08
        jng loc_8AC8                            ; CS:8AC3  7E03
        dec word ptr [si+0Ah]                   ; CS:8AC5  FF4C0A
loc_8AC8:
        mov [si], ax                            ; CS:8AC8  8904
        mov [si+2], bx                          ; CS:8ACA  895C02
        add ax, 0Ch                             ; CS:8ACD  050C00
        add bx, 0Fh                             ; CS:8AD0  83C30F
        call loc_8A93                           ; CS:8AD3  E8BDFF
        cmp byte ptr [di-80h], 1                ; CS:8AD6  807D8001
        jnz loc_8ADF                            ; CS:8ADA  7503
        jmp loc_8983                            ; CS:8ADC  E9A4FE
loc_8ADF:
        cmp byte ptr [di], 1                    ; CS:8ADF  803D01
        jz loc_8AE7                             ; CS:8AE2  7403
        jmp loc_8983                            ; CS:8AE4  E99CFE
loc_8AE7:
        and word ptr [si+2], 0FFF0h             ; CS:8AE7  836402F0
        inc word ptr [si+2]                     ; CS:8AEB  FF4402
        mov word ptr [si+0Ch], 0                ; CS:8AEE  C7440C0000
        mov word ptr [si+0Ah], 0                ; CS:8AF3  C7440A0000
        cmp word ptr [si+8], 0                  ; CS:8AF8  837C0800
        jns loc_8B06                            ; CS:8AFC  7908
        mov word ptr [si+8], 0FFFEh             ; CS:8AFE  C74408FEFF
        jmp loc_8983                            ; CS:8B03  E97DFE
loc_8B06:
        mov word ptr [si+8], 2                  ; CS:8B06  C744080200
        jmp loc_8983                            ; CS:8B0B  E975FE
        push cx                                 ; CS:8B0E  51
        push si                                 ; CS:8B0F  56
        mov si, 0CFCCh                          ; CS:8B10  BECCCF
        mov cx, 0Ah                             ; CS:8B13  B90A00
loc_8B16:
        cmp word ptr [si], 0                    ; CS:8B16  833C00
        js loc_8B23                             ; CS:8B19  7808
        add si, 0Ah                             ; CS:8B1B  83C60A
        loop loc_8B16                           ; CS:8B1E  E2F6
        pop si                                  ; CS:8B20  5E
        pop cx                                  ; CS:8B21  59
        ret                                     ; CS:8B22  C3
loc_8B23:
        mov byte ptr [cs:smc_gate_8B56], 90h    ; CS:8B23  2EC606568B90  | SMC -> smc_gate_8B56
        push ax                                 ; CS:8B29  50
        push bx                                 ; CS:8B2A  53
        add ax, [g_cam_x]                       ; CS:8B2B  03060A00
        add ax, 0Bh                             ; CS:8B2F  050B00
        add bx, [g_cam_y]                       ; CS:8B32  031E0C00
        mov [si], ax                            ; CS:8B36  8904
        mov [si+2], bx                          ; CS:8B38  895C02
        mov word ptr [si+4], 0                  ; CS:8B3B  C744040000
        mov word ptr [si+6], 4                  ; CS:8B40  C744060400
        pop bx                                  ; CS:8B45  5B
        pop ax                                  ; CS:8B46  58
        pop si                                  ; CS:8B47  5E
        pop cx                                  ; CS:8B48  59
        ret                                     ; CS:8B49  C3
loc_8B4A:
        mov byte ptr [cs:smc_gate_8B56], 0C3h   ; CS:8B4A  2EC606568BC3  | SMC -> smc_gate_8B56
        mov si, 0CFCCh                          ; CS:8B50  BECCCF
        jmp loc_7F48                            ; CS:8B53  E9F2F3

smc_gate_8B56:
        ret                                     ; CS:8B56  C3
        mov si, 0CFCCh                          ; CS:8B57  BECCCF
        mov cx, 0Ah                             ; CS:8B5A  B90A00
        mov byte ptr [3B2h], 0                  ; CS:8B5D  C606B20300
loc_8B62:
        mov ax, [si]                            ; CS:8B62  8B04
        jns loc_8B69                            ; CS:8B64  7903
        jmp loc_8C1C                            ; CS:8B66  E9B300
loc_8B69:
        inc byte ptr [3B2h]                     ; CS:8B69  FE06B203
        mov dx, [si+6]                          ; CS:8B6D  8B5406
        mov bx, [si+2]                          ; CS:8B70  8B5C02
        add bx, dx                              ; CS:8B73  03DA
        mov [si+2], bx                          ; CS:8B75  895C02
        cmp byte ptr [g_tick_toggle], 0         ; CS:8B78  803E6D0300
        jnz loc_8B8D                            ; CS:8B7D  750E
        inc word ptr [si+6]                     ; CS:8B7F  FF4406
        cmp word ptr [si+6], 10h                ; CS:8B82  837C0610
        jng loc_8B8D                            ; CS:8B86  7E05
        mov word ptr [si+6], 10h                ; CS:8B88  C744061000
loc_8B8D:
        mov di, 3004h                           ; CS:8B8D  BF0430
        mov dx, ax                              ; CS:8B90  8BD0
        add dx, 5                               ; CS:8B92  83C205
        and dx, 0FFE0h                          ; CS:8B95  83E2E0
        sar dx, 1                               ; CS:8B98  D1FA
        sar dx, 1                               ; CS:8B9A  D1FA
        sar dx, 1                               ; CS:8B9C  D1FA
        sar dx, 1                               ; CS:8B9E  D1FA
        sar dx, 1                               ; CS:8BA0  D1FA
        add di, dx                              ; CS:8BA2  03FA
        mov dx, bx                              ; CS:8BA4  8BD3
        and dx, 0FFF0h                          ; CS:8BA6  83E2F0
        shl dx, 1                               ; CS:8BA9  D1E2
        shl dx, 1                               ; CS:8BAB  D1E2
        shl dx, 1                               ; CS:8BAD  D1E2
        add di, dx                              ; CS:8BAF  03FA
        add di, 100h                            ; CS:8BB1  81C70001
        cmp byte ptr [di], 6Dh                  ; CS:8BB5  803D6D
        jnz loc_8BCD                            ; CS:8BB8  7513
        mov word ptr [si+8], 0FAh               ; CS:8BBA  C74408FA00
        mov byte ptr [33Fh], 0                  ; CS:8BBF  C6063F0300
        add di, 2000h                           ; CS:8BC4  81C70020
        mov bp, di                              ; CS:8BC8  8BEF
        call destr_queue_push                   ; CS:8BCA  E81FE8
loc_8BCD:
        mov word ptr [1E2h], 5                  ; CS:8BCD  C706E2010500
        mov word ptr [1E4h], 10h                ; CS:8BD3  C706E4011000
        mov bp, [si+4]                          ; CS:8BD9  8B6C04
        add bx, 8                               ; CS:8BDC  83C308
        mov bp, 3                               ; CS:8BDF  BD0300
        call 0AC59h                             ; CS:8BE2  E87420
        or bp, bp                               ; CS:8BE5  0BED
        jns loc_8BEF                            ; CS:8BE7  7906
        mov word ptr [si], 0FFFFh               ; CS:8BE9  C704FFFF
        jmp short loc_8C1C                      ; CS:8BED  EB2D
loc_8BEF:
        sub ax, [g_cam_x]                       ; CS:8BEF  2B060A00
        sub bx, [g_cam_y]                       ; CS:8BF3  2B1E0C00
        cmp bx, 0C0h                            ; CS:8BF7  81FBC000
        jl loc_8C03                             ; CS:8BFB  7C06
        mov word ptr [si], 0FFFFh               ; CS:8BFD  C704FFFF
        jmp short loc_8C1C                      ; CS:8C01  EB19
loc_8C03:
        mov bp, [si+4]                          ; CS:8C03  8B6C04
        add bp, 21Fh                            ; CS:8C06  81C51F02
        mov [g_blit_x], ax                      ; CS:8C0A  A30400
        mov [g_blit_y], bx                      ; CS:8C0D  891E0600
        mov [g_blit_sprite_id], bp              ; CS:8C11  892E0800
        push si                                 ; CS:8C15  56
        push cx                                 ; CS:8C16  51
        call gfx_thunk_blit_spr2                ; CS:8C17  E854A9
        pop cx                                  ; CS:8C1A  59
        pop si                                  ; CS:8C1B  5E
loc_8C1C:
        add si, 0Ah                             ; CS:8C1C  83C60A
        loop loc_8C23                           ; CS:8C1F  E202
        jmp short loc_8C26                      ; CS:8C21  EB03
loc_8C23:
        jmp loc_8B62                            ; CS:8C23  E93CFF
loc_8C26:
        cmp byte ptr [3B2h], 0                  ; CS:8C26  803EB20300
        jnz loc_8C33                            ; CS:8C2B  7506
        mov byte ptr [cs:smc_gate_8B56], 0C3h   ; CS:8C2D  2EC606568BC3  | SMC -> smc_gate_8B56
loc_8C33:
        ret                                     ; CS:8C33  C3

; -----------------------------------------------------------------------------
; level_init_state  (CS:0x8C34-0x8FEE)
; Master level-entry initializer (called from main_tick 0x0092): sets state=4,
; copies spawn coords (DS:0x15A/15C) to hero & respawn base, initializes camera,
; disables SMC gates 071D/767A/D9CA, resets pools/gates/trapdoors, clears
; g_cam_mode, and on g_new_game_flag resets difficulty, inventory, and score.
; Ref: docs/camera-and-world-nav.md, docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
level_init_state:
        mov byte ptr [g_cutscene_flag], 0       ; CS:8C34  C606750300
        mov byte ptr [376h], 0                  ; CS:8C39  C606760300
        mov byte ptr [g_hero_state], 4          ; CS:8C3E  C606770304
        mov byte ptr [378h], 0                  ; CS:8C43  C606780300
        mov ax, [g_level_spawn_x]               ; CS:8C48  A15A01
        mov [g_hero_x], ax                      ; CS:8C4B  A37A01
        mov bx, [g_level_spawn_y]               ; CS:8C4E  8B1E5C01
        mov [g_hero_y], bx                      ; CS:8C52  891E7C01
        cmp word ptr [g_tele_alt_flag], 0       ; CS:8C56  833E680100
        js loc_8C69                             ; CS:8C5B  780C
        mov [g_tele_alt_x], ax                  ; CS:8C5D  A36A01
        mov [g_tele_alt_y], bx                  ; CS:8C60  891E6C01
        sub word ptr [g_tele_alt_y], 28h        ; CS:8C64  832E6C0128
loc_8C69:
        and ax, 0FF80h                          ; CS:8C69  2580FF
        and bx, 0FF80h                          ; CS:8C6C  83E380
        mov [8B34h], ax                         ; CS:8C6F  A3348B
        mov [8B36h], bx                         ; CS:8C72  891E368B
        mov [8B38h], ax                         ; CS:8C76  A3388B
        mov [8B3Ah], bx                         ; CS:8C79  891E3A8B
        mov [8B3Ch], ax                         ; CS:8C7D  A33C8B
        mov [8B3Eh], bx                         ; CS:8C80  891E3E8B
        mov [8B40h], ax                         ; CS:8C84  A3408B
        mov [8B42h], bx                         ; CS:8C87  891E428B
        mov [8B44h], ax                         ; CS:8C8B  A3448B
        mov [8B46h], bx                         ; CS:8C8E  891E468B
        mov [8B48h], ax                         ; CS:8C92  A3488B
        mov [8B4Ah], bx                         ; CS:8C95  891E4A8B
        mov ax, [g_level_spawn_x]               ; CS:8C99  A15A01
        mov [g_respawn_base_x], ax              ; CS:8C9C  A36E01
        mov bx, [g_level_spawn_y]               ; CS:8C9F  8B1E5C01
        mov [g_respawn_base_y], bx              ; CS:8CA3  891E7001
        call camera_init_from_spawn             ; CS:8CA7  E8DF94
        sub ax, ax                              ; CS:8CAA  2BC0
        mov [g_hero_anim_phase], al             ; CS:8CAC  A26B03
        mov [g_tick_flip], al                   ; CS:8CAF  A26C03
        mov [g_tick_toggle], al                 ; CS:8CB2  A26D03
        mov [36Eh], al                          ; CS:8CB5  A26E03
        mov [36Fh], al                          ; CS:8CB8  A26F03
        mov [g_tele_pending], al                ; CS:8CBB  A27003
        mov [379h], al                          ; CS:8CBE  A27903
        mov [371h], al                          ; CS:8CC1  A27103
        mov [372h], al                          ; CS:8CC4  A27203
        mov [g_sfx_loop_timer], ax              ; CS:8CC7  A37201
        mov [373h], al                          ; CS:8CCA  A27303
        mov [374h], al                          ; CS:8CCD  A27403
        mov [174h], ax                          ; CS:8CD0  A37401
        mov [368h], al                          ; CS:8CD3  A26803
        mov [369h], al                          ; CS:8CD6  A26903
        mov [g_exit_pending], al                ; CS:8CD9  A26A03
        mov [g_fall_damage_acc], ax             ; CS:8CDC  A37601
        mov [0B654h], ax                        ; CS:8CDF  A354B6
        mov [35Ah], al                          ; CS:8CE2  A25A03
        mov [35Bh], al                          ; CS:8CE5  A25B03
        mov [g_guardian_setup_flag], al         ; CS:8CE8  A25C03
        mov [g_guardian_phase], al              ; CS:8CEB  A25D03
        mov [ss:411h], al                       ; CS:8CEE  36A21104
        mov [35Eh], al                          ; CS:8CF2  A25E03
        mov [g_invuln_timer], ax                ; CS:8CF5  A3FA02
        mov byte ptr [35Fh], 1                  ; CS:8CF8  C6065F0301
        mov [360h], al                          ; CS:8CFD  A26003
        mov [361h], al                          ; CS:8D00  A26103
        mov [362h], al                          ; CS:8D03  A26203
        mov byte ptr [cs:smc_gate_071D], 0C3h   ; CS:8D06  2EC6061D07C3  | SMC -> smc_gate_071D
        mov byte ptr [g_player_gate], 0FFh      ; CS:8D0C  C6066303FF
        mov byte ptr [cs:smc_gate_767A], 0C3h   ; CS:8D11  2EC6067A76C3  | SMC -> smc_gate_767A
        mov byte ptr [g_barrier_active_cnt], 0  ; CS:8D17  C606640300
        mov byte ptr [cs:smc_gate_D9CA], 0C3h   ; CS:8D1C  2EC606CAD9C3  | SMC -> smc_gate_D9CA
        mov si, 0E674h                          ; CS:8D22  BE74E6
        mov al, [g_world_num]                   ; CS:8D25  A04200
        dec al                                  ; CS:8D28  FEC8
        xor ah, ah                              ; CS:8D2A  32E4
        shl ax, 1                               ; CS:8D2C  D1E0
        add si, ax                              ; CS:8D2E  03F0
        lodsw                                   ; CS:8D30  AD
        mov [g_exit_dest_ptr], ax               ; CS:8D31  A37801
        mov ax, [g_cam_y]                       ; CS:8D34  A10C00
        mov [g_saved_cam_y], ax                 ; CS:8D37  A36401
        call gate_state_init                    ; CS:8D3A  E87FB4
        call trapdoor_init_patch                ; CS:8D3D  E880B3
        call 9196h                              ; CS:8D40  E85304
        cmp byte ptr [g_cam_mode], 0            ; CS:8D43  803E320000
        jz loc_8D58                             ; CS:8D48  740E
        mov dx, 298Ah                           ; CS:8D4A  BA8A29
        add dx, 4Ah                             ; CS:8D4D  83C24A
        call msg_or_gfx_exp17_call              ; CS:8D50  E890AA
        mov byte ptr [g_cam_mode], 0            ; CS:8D53  C606320000
loc_8D58:
        cmp byte ptr [g_new_game_flag], 0       ; CS:8D58  803E910300
        jnz loc_8D62                            ; CS:8D5D  7503
        jmp loc_8DFE                            ; CS:8D5F  E99C00
loc_8D62:
        mov byte ptr [g_difficulty_scalar], 0   ; CS:8D62  C606650300
        cmp byte ptr [g_world_num], 4           ; CS:8D67  803E420004
        jnz loc_8D73                            ; CS:8D6C  7505
        mov byte ptr [g_difficulty_scalar], 1   ; CS:8D6E  C606650301
loc_8D73:
        mov byte ptr [g_inv_sel_shown], 0       ; CS:8D73  C606660300
        mov byte ptr [g_inv_sel_pending], 0     ; CS:8D78  C606670300
        mov ax, 0FFFFh                          ; CS:8D7D  B8FFFF
        mov [g_inv_slot0], ax                   ; CS:8D80  A37E01
        mov [g_inv_slot1], ax                   ; CS:8D83  A38001
        mov [g_inv_slot2], ax                   ; CS:8D86  A38201
        mov [g_inv_slot3], ax                   ; CS:8D89  A38401
        call inv_panel_mark_dirty               ; CS:8D8C  E8FF94
        sub al, al                              ; CS:8D8F  2AC0
        mov [g_score_bcd0], al                  ; CS:8D91  A2B503
        mov [3B6h], al                          ; CS:8D94  A2B603
        mov [3B7h], al                          ; CS:8D97  A2B703
        mov [3B8h], al                          ; CS:8D9A  A2B803
        mov al, [g_world_num]                   ; CS:8D9D  A04200
        dec al                                  ; CS:8DA0  FEC8
        xor ah, ah                              ; CS:8DA2  32E4
        shl ax, 1                               ; CS:8DA4  D1E0
        shl ax, 1                               ; CS:8DA6  D1E0
        mov si, 0D7F0h                          ; CS:8DA8  BEF0D7
        mov bx, ax                              ; CS:8DAB  8BD8
        mov ax, [bx+si]                         ; CS:8DAD  8B00
        mov [186h], ax                          ; CS:8DAF  A38601
        mov ax, [bx+si+2]                       ; CS:8DB2  8B4002
        mov [188h], ax                          ; CS:8DB5  A38801
        mov si, 0D804h                          ; CS:8DB8  BE04D8
        mov ax, [bx+si]                         ; CS:8DBB  8B00
        mov [18Ah], ax                          ; CS:8DBD  A38A01
        mov ax, [bx+si+2]                       ; CS:8DC0  8B4002
        mov [18Ch], ax                          ; CS:8DC3  A38C01
        mov [18Eh], bx                          ; CS:8DC6  891E8E01
        mov [190h], bx                          ; CS:8DCA  891E9001
        mov byte ptr [34Bh], 1                  ; CS:8DCE  C6064B0301
        mov word ptr [g_hero_hp], 18h           ; CS:8DD3  C70692011800
        call 914Ch                              ; CS:8DD9  E87003
        call 95B5h                              ; CS:8DDC  E8D607
        call 0C440h                             ; CS:8DDF  E85E36
        mov word ptr [g_lives], 2               ; CS:8DE2  C70624020200
        sub ax, ax                              ; CS:8DE8  2BC0
        mov [g_w3_cam_nudge_latch], al          ; CS:8DEA  A2D503
        mov [g_money_lo], ax                    ; CS:8DED  A39401
        mov [g_money_hi], ax                    ; CS:8DF0  A39601
        mov byte ptr [cs:smc_gate_CC67], 0C3h   ; CS:8DF3  2EC60667CCC3  | SMC -> smc_gate_CC67
        mov byte ptr [34Ah], 0                  ; CS:8DF9  C6064A0300
loc_8DFE:
        mov si, 0E66Ch                          ; CS:8DFE  BE6CE6
        mov al, [g_world_num]                   ; CS:8E01  A04200
        xor ah, ah                              ; CS:8E04  32E4
        dec al                                  ; CS:8E06  FEC8
        shl ax, 1                               ; CS:8E08  D1E0
        add si, ax                              ; CS:8E0A  03F0
        mov ax, [si]                            ; CS:8E0C  8B04
        mov [198h], ax                          ; CS:8E0E  A39801
        mov byte ptr [34Ch], 0                  ; CS:8E11  C6064C0300
        mov word ptr [g_hero_hp_bar], 1         ; CS:8E16  C7069A010100
        mov word ptr [24Ch], 0FFFFh             ; CS:8E1C  C7064C02FFFF
        mov word ptr [19Ch], 0FFFFh             ; CS:8E22  C7069C01FFFF
        mov word ptr [g_level_pal_slot1], 247h  ; CS:8E28  C70640044702
        call 9020h                              ; CS:8E2E  E8EF01
        call sub_9026                           ; CS:8E31  E8F201
        call 0B0C3h                             ; CS:8E34  E88C22
        call 0DBFBh                             ; CS:8E37  E8C14D
        call 1221h                              ; CS:8E3A  E8E483
        call barrier_pool_reset                 ; CS:8E3D  E869E7
        call destr_restore_state                ; CS:8E40  E898E6
        call destr_clear_state                  ; CS:8E43  E887E6
        call loc_7E58                           ; CS:8E46  E80FF0
        call loc_80F7                           ; CS:8E49  E8ABF2
        call loc_7F45                           ; CS:8E4C  E8F6F0
        call loc_8661                           ; CS:8E4F  E80FF8
        call loc_8B4A                           ; CS:8E52  E8F5FC
        call loc_8349                           ; CS:8E55  E8F1F4
        call 0DE34h                             ; CS:8E58  E8D94F
        call sub_DE6F                           ; CS:8E5B  E81150
        call 0B263h                             ; CS:8E5E  E80224
        call 0B3B2h                             ; CS:8E61  E84E25
        mov byte ptr [cs:smc_gate_DF39], 90h    ; CS:8E64  2EC60639DF90  | SMC -> smc_gate_DF39
        mov byte ptr [cs:smc_gate_ED15], 90h    ; CS:8E6A  2EC60615ED90  | SMC -> smc_gate_ED15
        mov byte ptr [cs:smc_gate_AD88], 90h    ; CS:8E70  2EC60688AD90  | SMC -> smc_gate_AD88
        call snd_stop_loops_thunk               ; CS:8E76  E85794
        mov si, 0E62Eh                          ; CS:8E79  BE2EE6
        mov al, [g_world_num]                   ; CS:8E7C  A04200
        dec al                                  ; CS:8E7F  FEC8
        shl al, 1                               ; CS:8E81  D0E0
        xor ah, ah                              ; CS:8E83  32E4
        add si, ax                              ; CS:8E85  03F0
        lodsw                                   ; CS:8E87  AD
        mov [19Eh], ax                          ; CS:8E88  A39E01
        call 90D3h                              ; CS:8E8B  E84502
        mov cx, 14h                             ; CS:8E8E  B91400
        mov di, 8B4Ch                           ; CS:8E91  BF4C8B
        push ds                                 ; CS:8E94  1E
        pop es                                  ; CS:8E95  07
        mov ax, 0FFFFh                          ; CS:8E96  B8FFFF
loc_8E99:
        stosw                                   ; CS:8E99  AB
        add di, 0Ah                             ; CS:8E9A  83C70A
        loop loc_8E99                           ; CS:8E9D  E2FA
        mov cx, 50h                             ; CS:8E9F  B95000
        mov di, 8CFAh                           ; CS:8EA2  BFFA8C
loc_8EA5:
        stosw                                   ; CS:8EA5  AB
        stosw                                   ; CS:8EA6  AB
        stosw                                   ; CS:8EA7  AB
        loop loc_8EA5                           ; CS:8EA8  E2FB
        mov byte ptr [34Dh], 0                  ; CS:8EAA  C6064D0300
        mov byte ptr [349h], 0                  ; CS:8EAF  C606490300
        mov word ptr [1D6h], 0                  ; CS:8EB4  C706D6010000
        mov byte ptr [34Eh], 4                  ; CS:8EBA  C6064E0304
        mov [34Fh], al                          ; CS:8EBF  A24F03
        mov [g_smoke_puff_pool], ax             ; CS:8EC2  A33C8C
        mov [8C42h], ax                         ; CS:8EC5  A3428C
        mov [8C48h], ax                         ; CS:8EC8  A3488C
        mov [8C4Eh], ax                         ; CS:8ECB  A34E8C
        mov byte ptr [350h], 0FFh               ; CS:8ECE  C6065003FF
        mov word ptr [1A0h], 0FFFFh             ; CS:8ED3  C706A001FFFF
        mov byte ptr [352h], 0                  ; CS:8ED9  C606520300
        sub ax, ax                              ; CS:8EDE  2BC0
        mov [g_rng_state_a], ax                 ; CS:8EE0  A31E01
        mov [g_rng_state_b], ax                 ; CS:8EE3  A32001
        mov di, 8CEAh                           ; CS:8EE6  BFEA8C
        mov cx, 10h                             ; CS:8EE9  B91000
        push ds                                 ; CS:8EEC  1E
        pop es                                  ; CS:8EED  07
        xor al, al                              ; CS:8EEE  32C0
        rep stosb                               ; CS:8EF0  F3AA
        cmp byte ptr [g_world_num], 1           ; CS:8EF2  803E420001
        jnz loc_8F16                            ; CS:8EF7  751D
        mov word ptr [1A2h], 214h               ; CS:8EF9  C706A2011402
        mov word ptr [1A4h], 215h               ; CS:8EFF  C706A4011502
        mov word ptr [1A6h], 216h               ; CS:8F05  C706A6011602
        mov word ptr [1A8h], 215h               ; CS:8F0B  C706A8011502
        call sub_8FEF                           ; CS:8F11  E8DB00
        jmp short loc_8F31                      ; CS:8F14  EB1B
loc_8F16:
        mov word ptr [1A2h], 20Dh               ; CS:8F16  C706A2010D02
        mov word ptr [1A4h], 20Eh               ; CS:8F1C  C706A4010E02
        mov word ptr [1A6h], 20Fh               ; CS:8F22  C706A6010F02
        mov word ptr [1A8h], 20Eh               ; CS:8F28  C706A8010E02
        call sub_8FEF                           ; CS:8F2E  E8BE00
loc_8F31:
        cmp byte ptr [3E7h], 0                  ; CS:8F31  803EE70300
        jnz loc_8F3B                            ; CS:8F36  7503
        jmp loc_8FC9                            ; CS:8F38  E98E00
loc_8F3B:
        mov byte ptr [3E7h], 0                  ; CS:8F3B  C606E70300
        cmp byte ptr [g_flag_3e6], 2            ; CS:8F40  803EE60302
        jnz loc_8F7C                            ; CS:8F45  7535
        mov word ptr [g_cam_x], 0CE0h           ; CS:8F47  C7060A00E00C
        mov word ptr [g_cam_y], 200h            ; CS:8F4D  C7060C000002
        mov word ptr [g_hero_x], 0D60h          ; CS:8F53  C7067A01600D
        mov word ptr [g_hero_y], 260h           ; CS:8F59  C7067C016002
        mov bx, 2                               ; CS:8F5F  BB0200
        mov cx, 3                               ; CS:8F62  B90300
        call loc_8FE5                           ; CS:8F65  E87D00
        mov bx, 5                               ; CS:8F68  BB0500
        mov cx, 5                               ; CS:8F6B  B90500
        call loc_8FE5                           ; CS:8F6E  E87400
        mov bx, 4                               ; CS:8F71  BB0400
        mov cx, 1                               ; CS:8F74  B90100
        call loc_8FE5                           ; CS:8F77  E86B00
        jmp short loc_8FBE                      ; CS:8F7A  EB42
loc_8F7C:
        cmp byte ptr [g_flag_3e6], 4            ; CS:8F7C  803EE60304
        jnz loc_8FA0                            ; CS:8F81  751D
        mov word ptr [g_cam_x], 0A0h            ; CS:8F83  C7060A00A000
        mov word ptr [g_cam_y], 340h            ; CS:8F89  C7060C004003
        mov word ptr [g_hero_x], 0A0h           ; CS:8F8F  C7067A01A000
        mov word ptr [g_hero_y], 3C0h           ; CS:8F95  C7067C01C003
        call loc_8FD2                           ; CS:8F9B  E83400
        jmp short loc_8FBE                      ; CS:8F9E  EB1E
loc_8FA0:
        cmp byte ptr [g_flag_3e6], 0            ; CS:8FA0  803EE60300
        jnz loc_8FC9                            ; CS:8FA5  7522
        mov word ptr [g_hero_x], 60h            ; CS:8FA7  C7067A016000
        mov word ptr [g_hero_y], 50h            ; CS:8FAD  C7067C015000
        sub ax, ax                              ; CS:8FB3  2BC0
        mov [g_cam_x], ax                       ; CS:8FB5  A30A00
        mov [g_cam_y], ax                       ; CS:8FB8  A30C00
        call loc_8FD2                           ; CS:8FBB  E81400
loc_8FBE:
        mov byte ptr [g_pause_or_quit_req], 1   ; CS:8FBE  C606BD0301
        mov word ptr [282h], 0                  ; CS:8FC3  C70682020000
loc_8FC9:
        call 9020h                              ; CS:8FC9  E85400
        mov byte ptr [g_msg_active], 0          ; CS:8FCC  C606930300
        ret                                     ; CS:8FD1  C3
loc_8FD2:
        mov bx, 2                               ; CS:8FD2  BB0200
        mov cx, 5                               ; CS:8FD5  B90500
        call loc_8FE5                           ; CS:8FD8  E80A00
        mov bx, 6                               ; CS:8FDB  BB0600
        mov cx, 3                               ; CS:8FDE  B90300
        call loc_8FE5                           ; CS:8FE1  E80100
        ret                                     ; CS:8FE4  C3
loc_8FE5:
        push cx                                 ; CS:8FE5  51
        push bx                                 ; CS:8FE6  53
        call 94A7h                              ; CS:8FE7  E8BD04
        pop bx                                  ; CS:8FEA  5B
        pop cx                                  ; CS:8FEB  59
        loop loc_8FE5                           ; CS:8FEC  E2F7
        ret                                     ; CS:8FEE  C3

CODE    ENDS
        END
