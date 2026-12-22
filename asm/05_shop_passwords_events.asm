; =============================================================================
; asm/05_shop_passwords_events.asm
; GODS (DOS) — Crouch Pickup/Drop, Consumables/Hints, Tally/Exit Dispatch,
;              Password Generator, World Advance & Shop Screen/Roster Pipeline
; Target: Borland TASM 2.0 (16-bit 8086 real mode, JUMPS /m)
; Source: game/GAME.EXE via analysis/disasm/cs_full.asm (linear = CS + 0x10000)
; Note:   CS:0x6DF0 (`mov cx, 11Bh`) immediate at CS:0x6DF1 is self-modified
;         by shop_transition (CS:0x0667 / 0x0696) via smc_patch_6DF1
; =============================================================================
; RANGE: 0x6069-0x73EB

        .8086
        JUMPS
        INCLUDE include/driver_api.inc
        INCLUDE include/constants.inc
        INCLUDE include/structs.inc

CODE    SEGMENT PUBLIC 'CODE'
        ASSUME CS:CODE


; -----------------------------------------------------------------------------
; crouch_key_scan / crouch_fire_arm / crouch_fire_tap  (CS:0x6069-0x61A0)
; Handles crouch key pickup (overwrites shown slot DS:0x0366) and FIRE-tap
; cycling of pending slot g_inv_sel_pending = (g_inv_sel_shown + 1) & 3.
; Ref: docs/player-state-machine.md [PROVEN]
; -----------------------------------------------------------------------------
crouch_key_scan:
        mov byte ptr [g_crouch_scanned], 1      ; CS:6069  C606540301
        mov si, 8314h                           ; CS:606E  BE1483
        mov ax, [g_hero_x]                      ; CS:6071  A17A01
        mov bx, [g_hero_y]                      ; CS:6074  8B1E7C01
        add ax, 10h                             ; CS:6078  051000
        add bx, 28h                             ; CS:607B  83C328
        push cx                                 ; CS:607E  51
        mov cx, 0C8h                            ; CS:607F  B9C800
loc_6082:
        cmp word ptr [si+4], 0                  ; CS:6082  837C0400
        js loc_60AF                             ; CS:6086  7827
        cmp word ptr [si+6], 0                  ; CS:6088  837C0600
        jz loc_60AF                             ; CS:608C  7421
        mov bp, [si]                            ; CS:608E  8B2C
        sub bp, 4                               ; CS:6090  83ED04
        cmp ax, bp                              ; CS:6093  3BC5
        jl loc_60AF                             ; CS:6095  7C18
        add bp, 18h                             ; CS:6097  83C518
        cmp ax, bp                              ; CS:609A  3BC5
        jg loc_60AF                             ; CS:609C  7F11
        mov bp, [si+2]                          ; CS:609E  8B6C02
        sub bp, 0Ch                             ; CS:60A1  83ED0C
        cmp bx, bp                              ; CS:60A4  3BDD
        jl loc_60AF                             ; CS:60A6  7C07
        add bp, 1Ch                             ; CS:60A8  83C51C
        cmp bx, bp                              ; CS:60AB  3BDD
        jng loc_60BD                            ; CS:60AD  7E0E
loc_60AF:
        add si, 8                               ; CS:60AF  83C608
        loop loc_6082                           ; CS:60B2  E2CE
        mov byte ptr [g_crouch_no_key], 1       ; CS:60B4  C606550301
        pop cx                                  ; CS:60B9  59
        jmp player_sm_epilogue                  ; CS:60BA  E9DEFD
loc_60BD:
        mov bp, 0EF78h                          ; CS:60BD  BD78EF
        mov dx, [si+4]                          ; CS:60C0  8B5404
        cmp dx, 0C0h                            ; CS:60C3  81FAC000
        jl loc_60CD                             ; CS:60C7  7C04
        pop cx                                  ; CS:60C9  59
        jmp player_sm_epilogue                  ; CS:60CA  E9CEFD
loc_60CD:
        add bp, dx                              ; CS:60CD  03EA
        cmp byte ptr [ds:bp+0], 2               ; CS:60CF  3E807E0002
        jnz loc_60AF                            ; CS:60D4  75D9
        mov bp, si                              ; CS:60D6  8BEE
        mov word ptr [si+4], 0FFFFh             ; CS:60D8  C74404FFFF
        mov word ptr [si+6], 0                  ; CS:60DD  C744060000
        jmp short loc_60E4                      ; CS:60E2  EB00
loc_60E4:
        test byte ptr [g_input_bits], 80h       ; CS:60E4  F606820380
        jnz loc_60FB                            ; CS:60E9  7510
        mov byte ptr [g_crouch_scanned], 0      ; CS:60EB  C606540300
        mov [si+4], dx                          ; CS:60F0  895404
        mov byte ptr [si+6], 1                  ; CS:60F3  C6440601
        pop cx                                  ; CS:60F7  59
        jmp player_sm_epilogue                  ; CS:60F8  E9A0FD
loc_60FB:
        mov byte ptr [g_crouch_fire_latch], 1   ; CS:60FB  C606410301
        mov di, 17Eh                            ; CS:6100  BF7E01
        mov cl, [g_inv_sel_shown]               ; CS:6103  8A0E6603
        xor ch, ch                              ; CS:6107  32ED
        shl cx, 1                               ; CS:6109  D1E1
        add di, cx                              ; CS:610B  03F9
        mov [di], dx                            ; CS:610D  8915
        push bp                                 ; CS:610F  55
        call 1DD1h                              ; CS:6110  E8BEBC
        pop bp                                  ; CS:6113  5D
        mov si, 17Eh                            ; CS:6114  BE7E01
        mov cl, [g_inv_sel_pending]             ; CS:6117  8A0E6703
        xor ch, ch                              ; CS:611B  32ED
        shl cx, 1                               ; CS:611D  D1E1
        add si, cx                              ; CS:611F  03F1
        mov cx, [si]                            ; CS:6121  8B0C
        mov byte ptr [g_msg_priority_barrier], 0 ; CS:6123  C606940300
        call msg_format_item_name               ; CS:6128  E8DEE4
        pop cx                                  ; CS:612B  59
        jmp player_sm_epilogue                  ; CS:612C  E96CFD

crouch_fire_arm:
        mov byte ptr [g_crouch_fire_latch], 1   ; CS:612F  C606410301

crouch_fire_tap:
        mov byte ptr [g_crouch_no_key], 0       ; CS:6134  C606550300
        call 1DD1h                              ; CS:6139  E895BC
        cmp byte ptr [g_crouch_fire_latch], 0   ; CS:613C  803E410300
        jz loc_6155                             ; CS:6141  7412
        test byte ptr [g_input_bits], 80h       ; CS:6143  F606820380
        jz loc_614D                             ; CS:6148  7403
        jmp player_sm_epilogue                  ; CS:614A  E94EFD
loc_614D:
        mov byte ptr [g_crouch_fire_latch], 0   ; CS:614D  C606410300
        jmp player_sm_epilogue                  ; CS:6152  E946FD
loc_6155:
        test byte ptr [g_input_bits], 80h       ; CS:6155  F606820380
        jnz loc_615F                            ; CS:615A  7503
        jmp player_sm_epilogue                  ; CS:615C  E93CFD
loc_615F:
        push ax                                 ; CS:615F  50
        mov ax, 2831h                           ; CS:6160  B83128
        call snd_play_sfx_thunk                 ; CS:6163  E864C1
        pop ax                                  ; CS:6166  58
        call 1DD1h                              ; CS:6167  E867BC
        mov al, [g_inv_sel_shown]               ; CS:616A  A06603
        inc al                                  ; CS:616D  FEC0
        and al, 3                               ; CS:616F  2403
        mov [g_inv_sel_pending], al             ; CS:6171  A26703
        mov byte ptr [g_crouch_fire_latch], 1   ; CS:6174  C606410301
        mov byte ptr [g_crouch_scanned], 1      ; CS:6179  C606540301
        mov si, 17Eh                            ; CS:617E  BE7E01
        push cx                                 ; CS:6181  51
        mov cl, [g_inv_sel_pending]             ; CS:6182  8A0E6703
        xor ch, ch                              ; CS:6186  32ED
        shl cx, 1                               ; CS:6188  D1E1
        add si, cx                              ; CS:618A  03F1
        mov cx, [si]                            ; CS:618C  8B0C
        or cx, cx                               ; CS:618E  0BC9
        js loc_619A                             ; CS:6190  7808
        mov byte ptr [g_msg_priority_barrier], 0 ; CS:6192  C606940300
        call msg_format_item_name               ; CS:6197  E86FE4
loc_619A:
        call inv_panel_mark_dirty               ; CS:619A  E8F1C0
        pop cx                                  ; CS:619D  59
        jmp player_sm_epilogue                  ; CS:619E  E9FAFC

; -----------------------------------------------------------------------------
; crouch_drop_item  (CS:0x61A1-0x61CE)
; Reads pending slot DS:0x0367, tests (item + 0xB) sign, clears slot to 0xFFFF,
; and spawns popup via item_popup_spawn (CS:0xBF5F).
; Ref: docs/player-state-machine.md [PROVEN]
; -----------------------------------------------------------------------------
crouch_drop_item:
        call 1DD1h                              ; CS:61A1  E82DBC
        mov si, 17Eh                            ; CS:61A4  BE7E01
        push cx                                 ; CS:61A7  51
        mov cl, [g_inv_sel_pending]             ; CS:61A8  8A0E6703
        xor ch, ch                              ; CS:61AC  32ED
        shl cx, 1                               ; CS:61AE  D1E1
        add si, cx                              ; CS:61B0  03F1
        mov cx, [si]                            ; CS:61B2  8B0C
        add cx, 0Bh                             ; CS:61B4  83C10B
        js loc_61CD                             ; CS:61B7  7814
        mov ax, [g_hero_x]                      ; CS:61B9  A17A01
        mov bx, [g_hero_y]                      ; CS:61BC  8B1E7C01
        add bx, 20h                             ; CS:61C0  83C320
        add ax, 8                               ; CS:61C3  050800
        mov word ptr [si], 0FFFFh               ; CS:61C6  C704FFFF
        call item_popup_spawn                   ; CS:61CA  E8925D
loc_61CD:
        pop cx                                  ; CS:61CD  59
        ret                                     ; CS:61CE  C3
        call 0C2F6h                             ; CS:61CF  E82461
loc_61D2:
        mov dx, 1                               ; CS:61D2  BA0100
        ret                                     ; CS:61D5  C3
        inc word ptr [304h]                     ; CS:61D6  FF060403
        mov dx, 1                               ; CS:61DA  BA0100
        jmp short loc_61D2                      ; CS:61DD  EBF3
        add word ptr [210h], 2                  ; CS:61DF  8306100202
        mov dx, 1                               ; CS:61E4  BA0100
        jmp short loc_61D2                      ; CS:61E7  EBE9
        mov byte ptr [g_player_gate], 41h       ; CS:61E9  C606630341
        mov dx, 2                               ; CS:61EE  BA0200
        mov byte ptr [g_cutscene_flag], 0       ; CS:61F1  C606750300
        ret                                     ; CS:61F6  C3
        mov ax, [g_hero_x]                      ; CS:61F7  A17A01
        mov bx, [g_hero_y]                      ; CS:61FA  8B1E7C01
        add ax, 8                               ; CS:61FE  050800
        add bx, 20h                             ; CS:6201  83C320
        push cx                                 ; CS:6204  51
        call 0A461h                             ; CS:6205  E85942
        pop cx                                  ; CS:6208  59
loc_6209:
        mov dx, 1                               ; CS:6209  BA0100
        ret                                     ; CS:620C  C3
        mov word ptr [g_invuln_timer], 0AAh     ; CS:620D  C706FA02AA00
        mov dx, 1                               ; CS:6213  BA0100
        ret                                     ; CS:6216  C3
        push si                                 ; CS:6217  56
        push di                                 ; CS:6218  57
        mov di, [20Ah]                          ; CS:6219  8B3E0A02
        mov ax, [di]                            ; CS:621D  8B05
        cmp byte ptr [g_world_num], 2           ; CS:621F  803E420002
        jnz loc_6241                            ; CS:6224  751B
        cmp byte ptr [g_sublevel], 0            ; CS:6226  803E430000
        jnz loc_6241                            ; CS:622B  7514
        cmp ax, 5C0h                            ; CS:622D  3DC005
        jl loc_6241                             ; CS:6230  7C0F
        cmp ax, 640h                            ; CS:6232  3D4006
        jg loc_6241                             ; CS:6235  7F0A
        mov word ptr [g_tele_arg], 202Eh        ; CS:6237  C7062E022E20
        pop di                                  ; CS:623D  5F
        pop si                                  ; CS:623E  5E
        jmp short loc_628B                      ; CS:623F  EB4A
loc_6241:
        mov si, 0A778h                          ; CS:6241  BE78A7
        push cx                                 ; CS:6244  51
        mov cx, 1Eh                             ; CS:6245  B91E00
        xchg al, ah                             ; CS:6248  86C4
loc_624A:
        cmp ax, [si]                            ; CS:624A  3B04
        jnz loc_6275                            ; CS:624C  7527
        mov ax, [si+2]                          ; CS:624E  8B4402
        mov bx, [si+4]                          ; CS:6251  8B5C04
        xchg al, ah                             ; CS:6254  86C4
        xchg bl, bh                             ; CS:6256  86DF
        sar ax, 1                               ; CS:6258  D1F8
        sar ax, 1                               ; CS:625A  D1F8
        sar ax, 1                               ; CS:625C  D1F8
        sar ax, 1                               ; CS:625E  D1F8
        sar ax, 1                               ; CS:6260  D1F8
        sar bx, 1                               ; CS:6262  D1FB
        sar bx, 1                               ; CS:6264  D1FB
        sar bx, 1                               ; CS:6266  D1FB
        sar bx, 1                               ; CS:6268  D1FB
        mov bh, al                              ; CS:626A  8AF8
        mov [g_tele_arg], bx                    ; CS:626C  891E2E02
        pop cx                                  ; CS:6270  59
        pop di                                  ; CS:6271  5F
        pop si                                  ; CS:6272  5E
        jmp short loc_628B                      ; CS:6273  EB16
loc_6275:
        add si, 6                               ; CS:6275  83C606
        loop loc_624A                           ; CS:6278  E2D0
        pop cx                                  ; CS:627A  59
        mov si, [19Eh]                          ; CS:627B  8B369E01
        mov ax, [si]                            ; CS:627F  8B04
        mov [g_tele_arg], ax                    ; CS:6281  A32E02
        pop di                                  ; CS:6284  5F
        pop si                                  ; CS:6285  5E
        add word ptr [19Eh], 2                  ; CS:6286  83069E0102
loc_628B:
        mov byte ptr [g_tele_pending], 1        ; CS:628B  C606700301
        mov byte ptr [g_tele_kind], 1           ; CS:6290  C606A80301
        push ax                                 ; CS:6295  50
        mov ax, 193Ah                           ; CS:6296  B83A19
        call snd_play_sfx_thunk                 ; CS:6299  E82EC0
        pop ax                                  ; CS:629C  58
        mov dx, 1                               ; CS:629D  BA0100
        ret                                     ; CS:62A0  C3
        mov si, 362Ah                           ; CS:62A1  BE2A36
        call 95BCh                              ; CS:62A4  E81533
        mov dx, 1                               ; CS:62A7  BA0100
        ret                                     ; CS:62AA  C3
        mov si, 3642h                           ; CS:62AB  BE4236
        call 95BCh                              ; CS:62AE  E80B33
        mov dx, 1                               ; CS:62B1  BA0100
        ret                                     ; CS:62B4  C3
        mov word ptr [174h], 154h               ; CS:62B5  C70674015401
        mov dx, 1                               ; CS:62BB  BA0100
        ret                                     ; CS:62BE  C3
        mov byte ptr [34Ch], 1                  ; CS:62BF  C6064C0301
        mov dx, 1                               ; CS:62C4  BA0100
        ret                                     ; CS:62C7  C3
        call 0A90Bh                             ; CS:62C8  E84046
        push ax                                 ; CS:62CB  50
        mov ax, 280h                            ; CS:62CC  B88002
        call snd_play_sfx_thunk                 ; CS:62CF  E8F8BF
        pop ax                                  ; CS:62D2  58
        mov dx, 1                               ; CS:62D3  BA0100
        ret                                     ; CS:62D6  C3
        call 9426h                              ; CS:62D7  E84C31
        call 9426h                              ; CS:62DA  E84931
        call 94F5h                              ; CS:62DD  E81532
        push ax                                 ; CS:62E0  50
        mov ax, 0A3Eh                           ; CS:62E1  B83E0A
        call snd_play_sfx_thunk                 ; CS:62E4  E8E3BF
        pop ax                                  ; CS:62E7  58
        mov dx, 1                               ; CS:62E8  BA0100
        ret                                     ; CS:62EB  C3
        push ax                                 ; CS:62EC  50
        mov ax, 6416h                           ; CS:62ED  B81664
        call snd_play_sfx_thunk                 ; CS:62F0  E8D7BF
        pop ax                                  ; CS:62F3  58
        inc word ptr [g_lives]                  ; CS:62F4  FF062402
        mov byte ptr [6Ch], 0FFh                ; CS:62F8  C6066C00FF
        mov byte ptr [6Dh], 0FFh                ; CS:62FD  C6066D00FF
        mov dx, 1                               ; CS:6302  BA0100
        ret                                     ; CS:6305  C3
        cmp word ptr [g_hero_hp_bar], 0         ; CS:6306  833E9A0100
        jns loc_6310                            ; CS:630B  7903
        jmp loc_6209                            ; CS:630D  E9F9FE
loc_6310:
        add word ptr [g_hero_hp], 2             ; CS:6310  8306920102
        cmp word ptr [g_hero_hp], 18h           ; CS:6315  833E920118
        jng loc_638F                            ; CS:631A  7E73
        mov ax, [g_hero_hp]                     ; CS:631C  A19201
        mov word ptr [g_hero_hp], 18h           ; CS:631F  C70692011800
        jmp short loc_6377                      ; CS:6325  EB50
        cmp word ptr [g_hero_hp_bar], 0         ; CS:6327  833E9A0100
        jns loc_6331                            ; CS:632C  7903
        jmp loc_6209                            ; CS:632E  E9D8FE
loc_6331:
        push ax                                 ; CS:6331  50
        mov ax, 3720h                           ; CS:6332  B82037
        call snd_play_sfx_thunk                 ; CS:6335  E892BF
        pop ax                                  ; CS:6338  58
        add word ptr [g_hero_hp], 0Ch           ; CS:6339  830692010C
        cmp word ptr [g_hero_hp], 18h           ; CS:633E  833E920118
        jng loc_638F                            ; CS:6343  7E4A
        mov ax, [g_hero_hp]                     ; CS:6345  A19201
        mov word ptr [g_hero_hp], 18h           ; CS:6348  C70692011800
        jmp short loc_6377                      ; CS:634E  EB27
        cmp word ptr [g_hero_hp_bar], 0         ; CS:6350  833E9A0100
        jns loc_635A                            ; CS:6355  7903
        jmp loc_6209                            ; CS:6357  E9AFFE
loc_635A:
        push ax                                 ; CS:635A  50
        mov ax, 3720h                           ; CS:635B  B82037
        call snd_play_sfx_thunk                 ; CS:635E  E869BF
        pop ax                                  ; CS:6361  58
        add word ptr [g_hero_hp], 18h           ; CS:6362  8306920118
        cmp word ptr [g_hero_hp], 18h           ; CS:6367  833E920118
        jng loc_638F                            ; CS:636C  7E21
        mov ax, [g_hero_hp]                     ; CS:636E  A19201
        mov word ptr [g_hero_hp], 18h           ; CS:6371  C70692011800
loc_6377:
        sub ax, 18h                             ; CS:6377  2D1800
        shl ax, 1                               ; CS:637A  D1E0
        shl ax, 1                               ; CS:637C  D1E0
        shl ax, 1                               ; CS:637E  D1E0
        shl ax, 1                               ; CS:6380  D1E0
        shl ax, 1                               ; CS:6382  D1E0
        cmp word ptr [g_tele_alt_flag], 0       ; CS:6384  833E680100
        js loc_638F                             ; CS:6389  7804
        add [g_tele_alt_flag], ax               ; CS:638B  01066801
loc_638F:
        mov dx, 1                               ; CS:638F  BA0100
        ret                                     ; CS:6392  C3
        cmp word ptr [g_hero_hp_bar], 0         ; CS:6393  833E9A0100
        jns loc_639D                            ; CS:6398  7903
        jmp loc_6209                            ; CS:639A  E96CFE
loc_639D:
        add word ptr [g_hero_hp], 4             ; CS:639D  8306920104
        cmp word ptr [g_hero_hp], 18h           ; CS:63A2  833E920118
        jng loc_638F                            ; CS:63A7  7EE6
        mov ax, [g_hero_hp]                     ; CS:63A9  A19201
        mov word ptr [g_hero_hp], 18h           ; CS:63AC  C70692011800
        jmp short loc_6377                      ; CS:63B2  EBC3
        cmp word ptr [g_hero_hp_bar], 0         ; CS:63B4  833E9A0100
        jns loc_63BE                            ; CS:63B9  7903
        jmp loc_6209                            ; CS:63BB  E94BFE
loc_63BE:
        add word ptr [g_hero_hp], 3             ; CS:63BE  8306920103
        cmp word ptr [g_hero_hp], 18h           ; CS:63C3  833E920118
        jng loc_638F                            ; CS:63C8  7EC5
        mov ax, [g_hero_hp]                     ; CS:63CA  A19201
        mov word ptr [g_hero_hp], 18h           ; CS:63CD  C70692011800
        jmp short loc_6377                      ; CS:63D3  EBA2
        push di                                 ; CS:63D5  57
        push bp                                 ; CS:63D6  55
        push ax                                 ; CS:63D7  50
        push cx                                 ; CS:63D8  51
        push si                                 ; CS:63D9  56
        mov di, 0AB60h                          ; CS:63DA  BF60AB
        mov bp, [208h]                          ; CS:63DD  8B2E0802
        mov ax, [ds:bp-6]                       ; CS:63E1  3E8B46FA
        add ax, [g_cam_x]                       ; CS:63E5  03060A00
        mov cx, 28h                             ; CS:63E9  B92800
        lea si, [di+50h]                        ; CS:63EC  8D7550
loc_63EF:
        add di, 2                               ; CS:63EF  83C702
        cmp ax, [di-2]                          ; CS:63F2  3B45FE
        jz loc_63FE                             ; CS:63F5  7407
        add si, 2                               ; CS:63F7  83C602
        loop loc_63EF                           ; CS:63FA  E2F3
        jmp short loc_6425                      ; CS:63FC  EB27
loc_63FE:
        mov [27Ch], si                          ; CS:63FE  89367C02
        pop si                                  ; CS:6402  5E
        pop cx                                  ; CS:6403  59
        pop ax                                  ; CS:6404  58
        pop bp                                  ; CS:6405  5D
        pop di                                  ; CS:6406  5F
        push si                                 ; CS:6407  56
        push dx                                 ; CS:6408  52
        call 4737h                              ; CS:6409  E82BE3
        push di                                 ; CS:640C  57
        mov si, 0ED0Eh                          ; CS:640D  BE0EED
        push ds                                 ; CS:6410  1E
        pop es                                  ; CS:6411  07
        movsw                                   ; CS:6412  A5
        movsw                                   ; CS:6413  A5
        movsw                                   ; CS:6414  A5
        movsw                                   ; CS:6415  A5
        mov al, 20h                             ; CS:6416  B020
        stosb                                   ; CS:6418  AA
        mov si, [27Ch]                          ; CS:6419  8B367C02
        mov si, [si]                            ; CS:641D  8B34
        add si, 1FC6h                           ; CS:641F  81C6C61F
        jmp short loc_644E                      ; CS:6423  EB29
loc_6425:
        pop ds                                  ; CS:6425  1F
        pop es                                  ; CS:6426  07
        pop di                                  ; CS:6427  5F
        pop si                                  ; CS:6428  5E
        pop bp                                  ; CS:6429  5D
        pop dx                                  ; CS:642A  5A
        pop cx                                  ; CS:642B  59
        pop bx                                  ; CS:642C  5B
        pop ax                                  ; CS:642D  58
        push si                                 ; CS:642E  56
        push dx                                 ; CS:642F  52
        call 4737h                              ; CS:6430  E804E3
        push di                                 ; CS:6433  57
        mov si, 0ED0Eh                          ; CS:6434  BE0EED
        push ds                                 ; CS:6437  1E
        pop es                                  ; CS:6438  07
        movsw                                   ; CS:6439  A5
        movsw                                   ; CS:643A  A5
        movsw                                   ; CS:643B  A5
        movsw                                   ; CS:643C  A5
        mov al, 20h                             ; CS:643D  B020
        stosb                                   ; CS:643F  AA
        mov si, 0E94Ah                          ; CS:6440  BE4AE9
        mov al, [368h]                          ; CS:6443  A06803
        sub ah, ah                              ; CS:6446  2AE4
        shl ax, 1                               ; CS:6448  D1E0
        add si, ax                              ; CS:644A  03F0
        mov si, [si]                            ; CS:644C  8B34
loc_644E:
        movsb                                   ; CS:644E  A4
        cmp byte ptr [si-1], 0                  ; CS:644F  807CFF00
        jnz loc_644E                            ; CS:6453  75F9
        dec di                                  ; CS:6455  4F
        mov al, 20h                             ; CS:6456  B020
        stosb                                   ; CS:6458  AA
        mov al, 11h                             ; CS:6459  B011
        stosb                                   ; CS:645B  AA
        sub al, al                              ; CS:645C  2AC0
        stosb                                   ; CS:645E  AA
        pop si                                  ; CS:645F  5E
        mov [g_msg_submit_ptr], si              ; CS:6460  89361202
        mov dx, 64h                             ; CS:6464  BA6400
        call msg_submit                         ; CS:6467  E8E4DE
        pop dx                                  ; CS:646A  5A
        pop si                                  ; CS:646B  5E
        sub dx, dx                              ; CS:646C  2BD2
        ret                                     ; CS:646E  C3

sub_646F:
        push si                                 ; CS:646F  56
        mov cx, 0FFF8h                          ; CS:6470  B9F8FF
loc_6473:
        add cx, 8                               ; CS:6473  83C108
        lodsb                                   ; CS:6476  AC
        cmp al, 0                               ; CS:6477  3C00
        jnz loc_6473                            ; CS:6479  75F8
        pop si                                  ; CS:647B  5E
        mov ax, 0A0h                            ; CS:647C  B8A000
        sub ax, cx                              ; CS:647F  2BC1
        mov bl, [389h]                          ; CS:6481  8A1E8903
        xor bh, bh                              ; CS:6485  32FF
        call font_draw_godfont                  ; CS:6487  E8C4BD
        ret                                     ; CS:648A  C3
        push si                                 ; CS:648B  56
        mov ax, 2                               ; CS:648C  B80200
        call gfx_thunk_pal_fade_out             ; CS:648F  E80BD1
        call ensure_backscr_and_smallfnt        ; CS:6492  E871D0
        mov byte ptr [g_fine_scroll_phase], 0   ; CS:6495  C606330000
        mov si, 0EBF1h                          ; CS:649A  BEF1EB
        mov byte ptr [389h], 46h                ; CS:649D  C606890346
        call sub_646F                           ; CS:64A2  E8CAFF
        mov al, [g_world_num]                   ; CS:64A5  A04200
        dec al                                  ; CS:64A8  FEC8
        cbw                                     ; CS:64AA  98
        add ax, ax                              ; CS:64AB  03C0
        mov si, 0EB5Ah                          ; CS:64AD  BE5AEB
        add si, ax                              ; CS:64B0  03F0
        mov si, [si]                            ; CS:64B2  8B34
        mov byte ptr [389h], 64h                ; CS:64B4  C606890364
        call sub_646F                           ; CS:64B9  E8B3FF
        call gfx_thunk_frame_sync               ; CS:64BC  E8E9D0
        mov si, 86h                             ; CS:64BF  BE8600
        mov ax, 1                               ; CS:64C2  B80100
        push word ptr [g_world_num]             ; CS:64C5  FF364200
        mov byte ptr [g_world_num], 0           ; CS:64C9  C606420000
        call gfx_thunk_pal_fade_in              ; CS:64CE  E8C5D0
        pop word ptr [g_world_num]              ; CS:64D1  8F064200
        pop si                                  ; CS:64D5  5E
        ret                                     ; CS:64D6  C3
loc_64D7:
        mov byte ptr [39h], 0                   ; CS:64D7  C606390000
loc_64DC:
        cmp al, [39h]                           ; CS:64DC  3A063900
        jnl loc_64DC                            ; CS:64E0  7DFA
        ret                                     ; CS:64E2  C3
        push si                                 ; CS:64E3  56
        mov si, [g_exit_dest_ptr]               ; CS:64E4  8B367801
        mov ax, [si]                            ; CS:64E8  8B04
        cmp al, [369h]                          ; CS:64EA  3A066903
        jnz loc_64F7                            ; CS:64EE  7507
loc_64F0:
        mov byte ptr [g_exit_pending], 1        ; CS:64F0  C6066A0301
loc_64F5:
        pop si                                  ; CS:64F5  5E
        ret                                     ; CS:64F6  C3
loc_64F7:
        cmp byte ptr [g_world_num], 3           ; CS:64F7  803E420003
        jnz loc_64F5                            ; CS:64FC  75F7
        cmp byte ptr [g_sublevel], 0            ; CS:64FE  803E430000
        jnz loc_64F5                            ; CS:6503  75F0
        cmp word ptr [g_hero_x], 450h           ; CS:6505  813E7A015004
        jl loc_64F5                             ; CS:650B  7CE8
        cmp word ptr [g_hero_y], 310h           ; CS:650D  813E7C011003
        jg loc_64F5                             ; CS:6513  7FE0
        cmp word ptr [g_hero_y], 300h           ; CS:6515  813E7C010003
        jl loc_64F5                             ; CS:651B  7CD8
        mov byte ptr [369h], 0                  ; CS:651D  C606690300
        jmp short loc_64F0                      ; CS:6522  EBCC
loc_6524:
        xor ax, ax                              ; CS:6524  33C0
        mov bx, 12h                             ; CS:6526  BB1200
        push si                                 ; CS:6529  56
        call font_draw_godfont                  ; CS:652A  E821BD
        mov ax, 58h                             ; CS:652D  B85800
        mov bx, 26h                             ; CS:6530  BB2600
        mov si, 0EBF9h                          ; CS:6533  BEF9EB
        call font_draw_godfont                  ; CS:6536  E815BD
        mov ax, 30h                             ; CS:6539  B83000
        mov bx, 88h                             ; CS:653C  BB8800
        mov si, 0EC03h                          ; CS:653F  BE03EC
        call font_draw_godfont                  ; CS:6542  E809BD
        pop si                                  ; CS:6545  5E
        ret                                     ; CS:6546  C3
loc_6547:
        mov bp, 52B6h                           ; CS:6547  BDB652  | slot GFX_SAVE_BLOCK_24X16
loc_654A:
        call dword ptr [bp+0]                   ; CS:654A  FF5E00
        ret                                     ; CS:654D  C3
loc_654E:
        mov bp, 52BAh                           ; CS:654E  BDBA52  | slot GFX_RESTORE_BLOCK_24X16
        jmp short loc_654A                      ; CS:6551  EBF7

; -----------------------------------------------------------------------------
; level_tally_screen  (CS:0x6553-0x694C)
; End-of-world score/time/health bonus tally UI; reads exit record +0x1E flags
; from g_exit_dest_ptr (DS:0x0178) and invokes level_exit_bit_dispatch (0x694D).
; Ref: docs/camera-and-world-nav.md [PROVEN]
; -----------------------------------------------------------------------------
level_tally_screen:
        mov si, [g_exit_dest_ptr]               ; CS:6553  8B367801
        add word ptr [g_exit_dest_ptr], 22h     ; CS:6557  8306780122
        call gfx_thunk_frame_sync               ; CS:655C  E849D0
        call gfx_thunk_copy_vis                 ; CS:655F  E840D0
        mov dx, [si+1Eh]                        ; CS:6562  8B541E
        cmp word ptr [si+4], 0                  ; CS:6565  837C0400
        jnz loc_656E                            ; CS:6569  7503
        jmp level_exit_bit_dispatch             ; CS:656B  E9DF03
loc_656E:
        mov byte ptr [34Ch], 0                  ; CS:656E  C6064C0300
        call snd_stop_loops_thunk               ; CS:6573  E85ABD
        CALL_SND SND_MUTE                       ; CS:6576  36FF1E1E53  | SS:531Eh
        call loc_67F5                           ; CS:657B  E87702
        call 24F0h                              ; CS:657E  E86FBF
        push si                                 ; CS:6581  56
        lea si, [si+6]                          ; CS:6582  8D7406
        mov word ptr [234h], 0                  ; CS:6585  C70634020000
        mov word ptr [236h], 0                  ; CS:658B  C70636020000
        call loc_6524                           ; CS:6591  E890FF
        mov si, 1774h                           ; CS:6594  BE7417
        call loc_6547                           ; CS:6597  E8ADFF
        mov ax, [g_hero_hp_bar]                 ; CS:659A  A19A01
        push ax                                 ; CS:659D  50
        call loc_67DA                           ; CS:659E  E83902
        call gfx_thunk_frame_sync               ; CS:65A1  E804D0
        call gfx_thunk_copy_vis                 ; CS:65A4  E8FBCF
        call snd_stop_loops_thunk               ; CS:65A7  E826BD
        CALL_SND SND_UNMUTE                     ; CS:65AA  36FF1E2253  | SS:5322h
        mov si, sp                              ; CS:65AF  8BF4
        add si, 2                               ; CS:65B1  83C602
        mov si, [ss:si]                         ; CS:65B4  368B34
        xor dx, dx                              ; CS:65B7  33D2
        mov cx, [g_lives]                       ; CS:65B9  8B0E2402
        mov ax, 2Ch                             ; CS:65BD  B82C00
        mov bx, 40h                             ; CS:65C0  BB4000
        call loc_680E                           ; CS:65C3  E84802
        mov word ptr [g_blit_x], 30h            ; CS:65C6  C70604003000
        mov word ptr [g_blit_y], 3Bh            ; CS:65CC  C70606003B00
        mov word ptr [g_blit_sprite_id], 77h    ; CS:65D2  C70608007700
        call gfx_thunk_blit_spr1                ; CS:65D8  E88ECF
        mov word ptr [g_blit_x], 34h            ; CS:65DB  C70604003400
        mov word ptr [g_blit_y], 3Fh            ; CS:65E1  C70606003F00
        mov word ptr [g_blit_sprite_id], 0D4h   ; CS:65E7  C7060800D400
        call gfx_thunk_blit_spr2                ; CS:65ED  E87ECF
        mov ax, 9Ah                             ; CS:65F0  B89A00
        mov bx, 40h                             ; CS:65F3  BB4000
        mov si, 0EC09h                          ; CS:65F6  BE09EC
        call font_draw_godfont                  ; CS:65F9  E852BC
        call gfx_thunk_frame_sync               ; CS:65FC  E8A9CF
        call gfx_thunk_copy_vis                 ; CS:65FF  E8A0CF
        push ax                                 ; CS:6602  50
        mov ax, 52Fh                            ; CS:6603  B82F05
        call snd_play_sfx_thunk                 ; CS:6606  E8C1BC
        pop ax                                  ; CS:6609  58
        mov bp, 7D0h                            ; CS:660A  BDD007
        mov dx, [g_lives]                       ; CS:660D  8B162402
        or dx, dx                               ; CS:6611  0BD2
        jz loc_661A                             ; CS:6613  7405
        xor cx, cx                              ; CS:6615  33C9
        call loc_67B8                           ; CS:6617  E89E01
loc_661A:
        mov ax, 1Eh                             ; CS:661A  B81E00
        call loc_64D7                           ; CS:661D  E8B7FE
        cmp word ptr [g_hero_hp], 0             ; CS:6620  833E920100
        jns loc_662D                            ; CS:6625  7906
        mov word ptr [g_hero_hp], 0             ; CS:6627  C70692010000
loc_662D:
        xor dx, dx                              ; CS:662D  33D2
        mov cx, [g_hero_hp]                     ; CS:662F  8B0E9201
        mov ax, 2Ch                             ; CS:6633  B82C00
        mov bx, 58h                             ; CS:6636  BB5800
        call loc_680E                           ; CS:6639  E8D201
        call 0E3Ch                              ; CS:663C  E8FDA7
        mov ax, 9Ah                             ; CS:663F  B89A00
        mov bx, 58h                             ; CS:6642  BB5800
        mov si, 0EC11h                          ; CS:6645  BE11EC
        call font_draw_godfont                  ; CS:6648  E803BC
        call gfx_thunk_frame_sync               ; CS:664B  E85ACF
        call gfx_thunk_copy_vis                 ; CS:664E  E851CF
        push ax                                 ; CS:6651  50
        mov ax, 52Fh                            ; CS:6652  B82F05
        call snd_play_sfx_thunk                 ; CS:6655  E872BC
        pop ax                                  ; CS:6658  58
        mov dx, [g_hero_hp]                     ; CS:6659  8B169201
        or dx, dx                               ; CS:665D  0BD2
        jz loc_666A                             ; CS:665F  7409
        mov bp, 50h                             ; CS:6661  BD5000
        mov cx, 1                               ; CS:6664  B90100
        call loc_67B8                           ; CS:6667  E84E01
loc_666A:
        mov ax, 1Eh                             ; CS:666A  B81E00
        call loc_64D7                           ; CS:666D  E867FE
        mov dx, [g_money_hi]                    ; CS:6670  8B169601
        mov ax, [g_money_lo]                    ; CS:6674  A19401
        mov bx, ax                              ; CS:6677  8BD8
        or bx, dx                               ; CS:6679  0BDA
        jz loc_668C                             ; CS:667B  740F
        clc                                     ; CS:667D  F8
        rcr dx, 1                               ; CS:667E  D1DA
        rcr ax, 1                               ; CS:6680  D1D8
        clc                                     ; CS:6682  F8
        rcr dx, 1                               ; CS:6683  D1DA
        rcr ax, 1                               ; CS:6685  D1D8
        clc                                     ; CS:6687  F8
        rcr dx, 1                               ; CS:6688  D1DA
        rcr ax, 1                               ; CS:668A  D1D8
loc_668C:
        cwd                                     ; CS:668C  99
        push ax                                 ; CS:668D  50
        push dx                                 ; CS:668E  52
        mov cx, ax                              ; CS:668F  8BC8
        mov ax, 0ACh                            ; CS:6691  B8AC00
        mov bx, 70h                             ; CS:6694  BB7000
        call loc_680E                           ; CS:6697  E87401
        mov ax, 7Ah                             ; CS:669A  B87A00
        mov bx, 70h                             ; CS:669D  BB7000
        mov si, 0EC19h                          ; CS:66A0  BE19EC
        call font_draw_godfont                  ; CS:66A3  E8A8BB
        mov word ptr [g_blit_x], 30h            ; CS:66A6  C70604003000
        mov word ptr [g_blit_y], 6Ch            ; CS:66AC  C70606006C00
        mov word ptr [g_blit_sprite_id], 77h    ; CS:66B2  C70608007700
        call gfx_thunk_blit_spr1                ; CS:66B8  E8AECE
        mov word ptr [g_blit_x], 34h            ; CS:66BB  C70604003400
        mov word ptr [g_blit_y], 70h            ; CS:66C1  C70606007000
        mov word ptr [g_blit_sprite_id], 0AFh   ; CS:66C7  C7060800AF00
        call gfx_thunk_blit_spr2                ; CS:66CD  E89ECE
        call gfx_thunk_frame_sync               ; CS:66D0  E8D5CE
        call gfx_thunk_copy_vis                 ; CS:66D3  E8CCCE
        pop dx                                  ; CS:66D6  5A
        pop ax                                  ; CS:66D7  58
        push ax                                 ; CS:66D8  50
        mov ax, 52Fh                            ; CS:66D9  B82F05
        call snd_play_sfx_thunk                 ; CS:66DC  E8EBBB
        pop ax                                  ; CS:66DF  58
        mov bx, ax                              ; CS:66E0  8BD8
        or bx, dx                               ; CS:66E2  0BDA
        jz loc_66F0                             ; CS:66E4  740A
        mov dx, ax                              ; CS:66E6  8BD0
        mov bp, 1                               ; CS:66E8  BD0100
        xor cx, cx                              ; CS:66EB  33C9
        call loc_67B8                           ; CS:66ED  E8C800
loc_66F0:
        mov ax, 1Eh                             ; CS:66F0  B81E00
        call loc_64D7                           ; CS:66F3  E8E1FD
        mov ax, [234h]                          ; CS:66F6  A13402
        mov dx, [236h]                          ; CS:66F9  8B163602
        sub bp, bp                              ; CS:66FD  2BED
        mov word ptr [23Ah], 90h                ; CS:66FF  C7063A029000
        mov word ptr [23Eh], 5Ah                ; CS:6705  C7063E025A00
loc_670B:
        mov bx, [23Eh]                          ; CS:670B  8B1E3E02
        mov cx, ax                              ; CS:670F  8BC8
        or cx, dx                               ; CS:6711  0BCA
        jnz loc_6718                            ; CS:6713  7503
        jmp loc_679B                            ; CS:6715  E98300
loc_6718:
        xor cx, cx                              ; CS:6718  33C9
        push ax                                 ; CS:671A  50
        push dx                                 ; CS:671B  52
        sub ax, bx                              ; CS:671C  2BC3
        sbb dx, cx                              ; CS:671E  1BD1
        jns loc_6745                            ; CS:6720  7923
        pop dx                                  ; CS:6722  5A
        pop ax                                  ; CS:6723  58
        cmp bl, 0Ah                             ; CS:6724  80FB0A
        jz loc_6737                             ; CS:6727  740E
        mov word ptr [23Ah], 10h                ; CS:6729  C7063A021000
        mov word ptr [23Eh], 0Ah                ; CS:672F  C7063E020A00
        jmp short loc_670B                      ; CS:6735  EBD4
loc_6737:
        mov word ptr [23Ah], 1                  ; CS:6737  C7063A020100
        mov word ptr [23Eh], 1                  ; CS:673D  C7063E020100
        jmp short loc_670B                      ; CS:6743  EBC6
loc_6745:
        add sp, 4                               ; CS:6745  83C404
        push ax                                 ; CS:6748  50
        push dx                                 ; CS:6749  52
        mov dx, [23Ah]                          ; CS:674A  8B163A02
        clc                                     ; CS:674E  F8
        push bp                                 ; CS:674F  55
        call 0C80h                              ; CS:6750  E82DA5
        call hud_draw_score                     ; CS:6753  E869A4
        call hud_draw_lives                     ; CS:6756  E858A3
        pop bp                                  ; CS:6759  5D
        push bp                                 ; CS:675A  55
        mov di, sp                              ; CS:675B  8BFC
        add di, 2                               ; CS:675D  83C702
        mov dx, [ss:di]                         ; CS:6760  368B15
        mov ax, [ss:di+2]                       ; CS:6763  368B4502
        mov [234h], ax                          ; CS:6767  A33402
        mov [236h], dx                          ; CS:676A  89163602
        call loc_67DA                           ; CS:676E  E86900
        pop bp                                  ; CS:6771  5D
        pop dx                                  ; CS:6772  5A
        pop ax                                  ; CS:6773  58
        inc bp                                  ; CS:6774  45
        cmp bp, 3                               ; CS:6775  83FD03
        jc loc_6784                             ; CS:6778  720A
        push ax                                 ; CS:677A  50
        mov ax, 511h                            ; CS:677B  B81105
        call snd_play_sfx_thunk                 ; CS:677E  E849BB
        pop ax                                  ; CS:6781  58
        sub bp, bp                              ; CS:6782  2BED
loc_6784:
        push ax                                 ; CS:6784  50
        push bx                                 ; CS:6785  53
        push bp                                 ; CS:6786  55
        push si                                 ; CS:6787  56
        push dx                                 ; CS:6788  52
        call 2274h                              ; CS:6789  E8E8BA
        pop dx                                  ; CS:678C  5A
        pop si                                  ; CS:678D  5E
        pop bp                                  ; CS:678E  5D
        pop bx                                  ; CS:678F  5B
        push bp                                 ; CS:6790  55
        sub ax, ax                              ; CS:6791  2BC0
        call gfx_thunk_frame_flip               ; CS:6793  E817CE
        pop bp                                  ; CS:6796  5D
        pop ax                                  ; CS:6797  58
        jmp loc_670B                            ; CS:6798  E970FF
loc_679B:
        pop ax                                  ; CS:679B  58
        mov [g_hero_hp_bar], ax                 ; CS:679C  A39A01
        mov ax, 32h                             ; CS:679F  B83200
        call loc_64D7                           ; CS:67A2  E832FD
        call snd_stop_loops_thunk               ; CS:67A5  E828BB
        call gfx_erase_msg_strip                ; CS:67A8  E857DE
        mov byte ptr [g_msg_active], 0          ; CS:67AB  C606930300
        pop si                                  ; CS:67B0  5E
        mov dx, [si+1Eh]                        ; CS:67B1  8B541E
        call level_exit_bit_dispatch            ; CS:67B4  E89601
        ret                                     ; CS:67B7  C3
loc_67B8:
        mov ax, dx                              ; CS:67B8  8BC2
        mul bp                                  ; CS:67BA  F7E5
        add [234h], ax                          ; CS:67BC  01063402
        adc [236h], dx                          ; CS:67C0  11163602
        push si                                 ; CS:67C4  56
        push ax                                 ; CS:67C5  50
        push bx                                 ; CS:67C6  53
        push cx                                 ; CS:67C7  51
        push dx                                 ; CS:67C8  52
        push bp                                 ; CS:67C9  55
        call loc_67DA                           ; CS:67CA  E80D00
        pop bp                                  ; CS:67CD  5D
        pop dx                                  ; CS:67CE  5A
        pop cx                                  ; CS:67CF  59
        pop bx                                  ; CS:67D0  5B
        pop ax                                  ; CS:67D1  58
        pop si                                  ; CS:67D2  5E
        call gfx_thunk_frame_sync               ; CS:67D3  E8D2CD
        call gfx_thunk_copy_vis                 ; CS:67D6  E8C9CD
        ret                                     ; CS:67D9  C3
loc_67DA:
        mov di, 1774h                           ; CS:67DA  BF7417
        call loc_654E                           ; CS:67DD  E86EFD
        mov cx, [234h]                          ; CS:67E0  8B0E3402
        mov dx, [236h]                          ; CS:67E4  8B163602
        mov ax, 0ACh                            ; CS:67E8  B8AC00
        mov bx, 88h                             ; CS:67EB  BB8800
        mov byte ptr [3AAh], 1                  ; CS:67EE  C606AA0301
        jmp short loc_6813                      ; CS:67F3  EB1E
loc_67F5:
        cmp word ptr [si+2], 3E8h               ; CS:67F5  817C02E803
        jl loc_6805                             ; CS:67FA  7C09
        push ax                                 ; CS:67FC  50
        mov ax, 7914h                           ; CS:67FD  B81479
        call snd_play_sfx_thunk                 ; CS:6800  E8C7BA
        pop ax                                  ; CS:6803  58
        ret                                     ; CS:6804  C3
loc_6805:
        push ax                                 ; CS:6805  50
        mov ax, 7928h                           ; CS:6806  B82879
        call snd_play_sfx_thunk                 ; CS:6809  E8BEBA
        pop ax                                  ; CS:680C  58
        ret                                     ; CS:680D  C3
loc_680E:
        mov byte ptr [3AAh], 0                  ; CS:680E  C606AA0300
loc_6813:
        cmp dx, 0Ah                             ; CS:6813  83FA0A
        jl loc_681B                             ; CS:6816  7C03
        mov dx, 9                               ; CS:6818  BA0900
loc_681B:
        push ax                                 ; CS:681B  50
        push bx                                 ; CS:681C  53
        mov ax, cx                              ; CS:681D  8BC1
        mov bx, 0Ah                             ; CS:681F  BB0A00
        div bx                                  ; CS:6822  F7F3
        mov [242h], dx                          ; CS:6824  89164202
        cwd                                     ; CS:6828  99
        div bx                                  ; CS:6829  F7F3
        mov [244h], dx                          ; CS:682B  89164402
        cwd                                     ; CS:682F  99
        div bx                                  ; CS:6830  F7F3
        mov [246h], dx                          ; CS:6832  89164602
        cwd                                     ; CS:6836  99
        div bx                                  ; CS:6837  F7F3
        mov [248h], dx                          ; CS:6839  89164802
        cwd                                     ; CS:683D  99
        div bx                                  ; CS:683E  F7F3
        mov [24Ah], dx                          ; CS:6840  89164A02
        cwd                                     ; CS:6844  99
        div bx                                  ; CS:6845  F7F3
        mov cx, dx                              ; CS:6847  8BCA
        pop bx                                  ; CS:6849  5B
        pop ax                                  ; CS:684A  58
        or cx, cx                               ; CS:684B  0BC9
        jnz loc_6858                            ; CS:684D  7509
        cmp byte ptr [3AAh], 0                  ; CS:684F  803EAA0300
        jz loc_6872                             ; CS:6854  741C
        jmp short loc_685C                      ; CS:6856  EB04
loc_6858:
        mov [3AAh], cl                          ; CS:6858  880EAA03
loc_685C:
        add cx, 9Ch                             ; CS:685C  81C19C00
        push ax                                 ; CS:6860  50
        push bx                                 ; CS:6861  53
        mov [g_blit_x], ax                      ; CS:6862  A30400
        mov [g_blit_y], bx                      ; CS:6865  891E0600
        mov [g_blit_sprite_id], cx              ; CS:6869  890E0800
        call gfx_thunk_blit_spr2                ; CS:686D  E8FECC
        pop bx                                  ; CS:6870  5B
        pop ax                                  ; CS:6871  58
loc_6872:
        add ax, 10h                             ; CS:6872  051000
        mov cx, [24Ah]                          ; CS:6875  8B0E4A02
        or cx, cx                               ; CS:6879  0BC9
        jnz loc_6886                            ; CS:687B  7509
        cmp byte ptr [3AAh], 0                  ; CS:687D  803EAA0300
        jz loc_68A0                             ; CS:6882  741C
        jmp short loc_688A                      ; CS:6884  EB04
loc_6886:
        mov [3AAh], cl                          ; CS:6886  880EAA03
loc_688A:
        add cx, 9Ch                             ; CS:688A  81C19C00
        push ax                                 ; CS:688E  50
        push bx                                 ; CS:688F  53
        mov [g_blit_x], ax                      ; CS:6890  A30400
        mov [g_blit_y], bx                      ; CS:6893  891E0600
        mov [g_blit_sprite_id], cx              ; CS:6897  890E0800
        call gfx_thunk_blit_spr2                ; CS:689B  E8D0CC
        pop bx                                  ; CS:689E  5B
        pop ax                                  ; CS:689F  58
loc_68A0:
        add ax, 10h                             ; CS:68A0  051000
        mov cx, [248h]                          ; CS:68A3  8B0E4802
        or cx, cx                               ; CS:68A7  0BC9
        jnz loc_68B4                            ; CS:68A9  7509
        cmp byte ptr [3AAh], 0                  ; CS:68AB  803EAA0300
        jz loc_68CE                             ; CS:68B0  741C
        jmp short loc_68B8                      ; CS:68B2  EB04
loc_68B4:
        mov [3AAh], cl                          ; CS:68B4  880EAA03
loc_68B8:
        add cx, 9Ch                             ; CS:68B8  81C19C00
        push ax                                 ; CS:68BC  50
        push bx                                 ; CS:68BD  53
        mov [g_blit_x], ax                      ; CS:68BE  A30400
        mov [g_blit_y], bx                      ; CS:68C1  891E0600
        mov [g_blit_sprite_id], cx              ; CS:68C5  890E0800
        call gfx_thunk_blit_spr2                ; CS:68C9  E8A2CC
        pop bx                                  ; CS:68CC  5B
        pop ax                                  ; CS:68CD  58
loc_68CE:
        add ax, 10h                             ; CS:68CE  051000
        mov cx, [246h]                          ; CS:68D1  8B0E4602
        or cx, cx                               ; CS:68D5  0BC9
        jnz loc_68E2                            ; CS:68D7  7509
        cmp byte ptr [3AAh], 0                  ; CS:68D9  803EAA0300
        jz loc_68FC                             ; CS:68DE  741C
        jmp short loc_68E6                      ; CS:68E0  EB04
loc_68E2:
        mov [3AAh], cl                          ; CS:68E2  880EAA03
loc_68E6:
        add cx, 9Ch                             ; CS:68E6  81C19C00
        push ax                                 ; CS:68EA  50
        push bx                                 ; CS:68EB  53
        mov [g_blit_x], ax                      ; CS:68EC  A30400
        mov [g_blit_y], bx                      ; CS:68EF  891E0600
        mov [g_blit_sprite_id], cx              ; CS:68F3  890E0800
        call gfx_thunk_blit_spr2                ; CS:68F7  E874CC
        pop bx                                  ; CS:68FA  5B
        pop ax                                  ; CS:68FB  58
loc_68FC:
        add ax, 10h                             ; CS:68FC  051000
        mov cx, [244h]                          ; CS:68FF  8B0E4402
        or cx, cx                               ; CS:6903  0BC9
        jnz loc_6910                            ; CS:6905  7509
        cmp byte ptr [3AAh], 0                  ; CS:6907  803EAA0300
        jz loc_692A                             ; CS:690C  741C
        jmp short loc_6914                      ; CS:690E  EB04
loc_6910:
        mov [3AAh], cl                          ; CS:6910  880EAA03
loc_6914:
        add cx, 9Ch                             ; CS:6914  81C19C00
        push ax                                 ; CS:6918  50
        push bx                                 ; CS:6919  53
        mov [g_blit_x], ax                      ; CS:691A  A30400
        mov [g_blit_y], bx                      ; CS:691D  891E0600
        mov [g_blit_sprite_id], cx              ; CS:6921  890E0800
        call gfx_thunk_blit_spr2                ; CS:6925  E846CC
        pop bx                                  ; CS:6928  5B
        pop ax                                  ; CS:6929  58
loc_692A:
        add ax, 10h                             ; CS:692A  051000
        mov cx, [242h]                          ; CS:692D  8B0E4202
        add cx, 9Ch                             ; CS:6931  81C19C00
        push ax                                 ; CS:6935  50
        push bx                                 ; CS:6936  53
        mov [g_blit_x], ax                      ; CS:6937  A30400
        mov [g_blit_y], bx                      ; CS:693A  891E0600
        mov [g_blit_sprite_id], cx              ; CS:693E  890E0800
        call gfx_thunk_blit_spr2                ; CS:6942  E829CC
        pop bx                                  ; CS:6945  5B
        pop ax                                  ; CS:6946  58
        mov byte ptr [3AAh], 1                  ; CS:6947  C606AA0301
        ret                                     ; CS:694C  C3

; -----------------------------------------------------------------------------
; level_exit_bit_dispatch  (CS:0x694D-0x6991)
; Walks ss_exit_bit_dispatch_tbl (SS:0x35AA, 32 words) backward:
;   bit 11 -> sublevel_b_transition (4828)   bit 10 -> password_gen_and_show (69D7)
;   bit  9 -> level_runtime_pool_reset (6992) bit  8 -> world_exit_clear_keys (6AD4)
;   bit  1 -> world_advance_next (6B00)
; Ref: docs/camera-and-world-nav.md [PROVEN]
; -----------------------------------------------------------------------------
level_exit_bit_dispatch:
        mov ax, 1Fh                             ; CS:694D  B81F00
        mov si, 35EAh                           ; CS:6950  BEEA35
        mov cx, 4                               ; CS:6953  B90400
        shl dx, cl                              ; CS:6956  D3E2
loc_6958:
        sub si, 2                               ; CS:6958  83EE02
        mov di, [ss:si]                         ; CS:695B  368B3C
        shl dx, 1                               ; CS:695E  D1E2
        jnc loc_696A                            ; CS:6960  7308
        push si                                 ; CS:6962  56
        push ax                                 ; CS:6963  50
        push dx                                 ; CS:6964  52
        call di                                 ; CS:6965  FFD7
        pop dx                                  ; CS:6967  5A
        pop ax                                  ; CS:6968  58
        pop si                                  ; CS:6969  5E
loc_696A:
        dec ax                                  ; CS:696A  48
        jns loc_6958                            ; CS:696B  79EB
        mov byte ptr [g_exit_pending], 0        ; CS:696D  C6066A0300
        ret                                     ; CS:6972  C3
        mov si, [g_exit_dest_ptr]               ; CS:6973  8B367801
        sub si, 22h                             ; CS:6977  83EE22
        mov ax, [si+20h]                        ; CS:697A  8B4420
        mov si, 0E62Eh                          ; CS:697D  BE2EE6
        mov bl, [g_world_num]                   ; CS:6980  8A1E4200
        sub bh, bh                              ; CS:6984  2AFF
        dec bx                                  ; CS:6986  4B
        shl bx, 1                               ; CS:6987  D1E3
        mov si, [bx+si]                         ; CS:6989  8B30
        add si, ax                              ; CS:698B  03F0
        mov [19Eh], si                          ; CS:698D  89369E01
        ret                                     ; CS:6991  C3

level_runtime_pool_reset:
        push ax                                 ; CS:6992  50
        push bx                                 ; CS:6993  53
        push cx                                 ; CS:6994  51
        push dx                                 ; CS:6995  52
        push bp                                 ; CS:6996  55
        push si                                 ; CS:6997  56
        push di                                 ; CS:6998  57
        push es                                 ; CS:6999  06
        push ds                                 ; CS:699A  1E
        call sub_9026                           ; CS:699B  E88826
        call 0B0C3h                             ; CS:699E  E82247
        call 0DBFBh                             ; CS:69A1  E85772
        call 1221h                              ; CS:69A4  E87AA8
        call barrier_pool_reset                 ; CS:69A7  E8FF0B
        cmp byte ptr [g_world_num], 3           ; CS:69AA  803E420003
        jz loc_69B4                             ; CS:69AF  7403
        call destr_restore_state                ; CS:69B1  E8270B
loc_69B4:
        call destr_clear_state                  ; CS:69B4  E8160B
        call 7E58h                              ; CS:69B7  E89E14
        call 80F7h                              ; CS:69BA  E83A17
        call 7F45h                              ; CS:69BD  E88515
        call 8661h                              ; CS:69C0  E89E1C
        call 0DE34h                             ; CS:69C3  E86E74
        call sub_DE6F                           ; CS:69C6  E8A674
        call 0B263h                             ; CS:69C9  E89748
        pop ds                                  ; CS:69CC  1F
        pop es                                  ; CS:69CD  07
        pop di                                  ; CS:69CE  5F
        pop si                                  ; CS:69CF  5E
        pop bp                                  ; CS:69D0  5D
        pop dx                                  ; CS:69D1  5A
        pop cx                                  ; CS:69D2  59
        pop bx                                  ; CS:69D3  5B
        pop ax                                  ; CS:69D4  58
        ret                                     ; CS:69D5  C3
        ret                                     ; CS:69D6  C3

; -----------------------------------------------------------------------------
; password_gen_and_show / password_rng_draw  (CS:0x69D7-0x6AD3)
; Generates a world password once if slot in g_password_ptr_tbl (DS:0x042A) is
; empty, drawing characters from the shared RNG, and displays it.
; Ref: docs/passwords.md [PROVEN]
; -----------------------------------------------------------------------------
password_gen_and_show:
        mov al, [g_world_num]                   ; CS:69D7  A04200
        mov si, 42Ah                            ; CS:69DA  BE2A04
        shl ax, 1                               ; CS:69DD  D1E0
        add si, ax                              ; CS:69DF  03F0
        mov si, [si]                            ; CS:69E1  8B34
        cmp byte ptr [si], 0                    ; CS:69E3  803C00
        jnz loc_6A48                            ; CS:69E6  7560
        call password_rng_draw                  ; CS:69E8  E88000
        mov [si], bx                            ; CS:69EB  891C
        mov [si+2], al                          ; CS:69ED  884402
        push si                                 ; CS:69F0  56
        call sub_921B                           ; CS:69F1  E82728
        mov si, 0ED22h                          ; CS:69F4  BE22ED
        mov cl, [g_world_num]                   ; CS:69F7  8A0E4200
        inc cl                                  ; CS:69FB  FEC1
        add cl, 5Dh                             ; CS:69FD  80C15D
        mov [0ED28h], cl                        ; CS:6A00  880E28ED
        mov byte ptr [389h], 14h                ; CS:6A04  C606890314
        call sub_646F                           ; CS:6A09  E863FA
        pop si                                  ; CS:6A0C  5E
        mov di, 0ED33h                          ; CS:6A0D  BF33ED
        call loc_6A5B                           ; CS:6A10  E84800
        mov si, 0ED33h                          ; CS:6A13  BE33ED
        mov byte ptr [389h], 34h                ; CS:6A16  C606890334
        call sub_646F                           ; CS:6A1B  E851FA
        mov byte ptr [389h], 8Ch                ; CS:6A1E  C60689038C
        mov si, 0ED37h                          ; CS:6A23  BE37ED
        call sub_646F                           ; CS:6A26  E846FA
        mov ax, 2                               ; CS:6A29  B80200
        call gfx_thunk_pal_fade_out             ; CS:6A2C  E86ECB
        call gfx_thunk_frame_sync               ; CS:6A2F  E876CB
        call gfx_thunk_copy_vis                 ; CS:6A32  E86DCB
        mov si, 43Eh                            ; CS:6A35  BE3E04
        sub ax, ax                              ; CS:6A38  2BC0
        call gfx_thunk_pal_fade_in              ; CS:6A3A  E859CB
        call 24F0h                              ; CS:6A3D  E8B0BA
        call 252Ch                              ; CS:6A40  E8E9BA
        call 3211h                              ; CS:6A43  E8CBC7
        jc loc_6A49                             ; CS:6A46  7201
loc_6A48:
        ret                                     ; CS:6A48  C3
loc_6A49:
        mov word ptr [g_msg_submit_ptr], 0ED48h ; CS:6A49  C706120248ED
        mov byte ptr [g_msg_priority_barrier], 0 ; CS:6A4F  C606940300
        mov dx, 64h                             ; CS:6A54  BA6400
        call msg_submit                         ; CS:6A57  E8F4D8
        ret                                     ; CS:6A5A  C3
loc_6A5B:
        push ds                                 ; CS:6A5B  1E
        pop es                                  ; CS:6A5C  07
        mov cx, 3                               ; CS:6A5D  B90300
loc_6A60:
        lodsb                                   ; CS:6A60  AC
        dec al                                  ; CS:6A61  FEC8
        cbw                                     ; CS:6A63  98
        add ax, 41h                             ; CS:6A64  054100
        stosb                                   ; CS:6A67  AA
        loop loc_6A60                           ; CS:6A68  E2F6
        ret                                     ; CS:6A6A  C3

password_rng_draw:
        mov bp, 64h                             ; CS:6A6B  BD6400
loc_6A6E:
        sub bx, bx                              ; CS:6A6E  2BDB
        mov cx, 9D9h                            ; CS:6A70  B9D909
        call 3836h                              ; CS:6A73  E8C0CD
        mov [g_rng_seed], ax                    ; CS:6A76  A32201
        call rng_mix16                          ; CS:6A79  E8F9B8
        sub dx, dx                              ; CS:6A7C  2BD2
        div cx                                  ; CS:6A7E  F7F1
        inc ax                                  ; CS:6A80  40
        sub ah, ah                              ; CS:6A81  2AE4
        push ax                                 ; CS:6A83  50
        call rng_mix16                          ; CS:6A84  E8EEB8
        sub dx, dx                              ; CS:6A87  2BD2
        div cx                                  ; CS:6A89  F7F1
        inc ax                                  ; CS:6A8B  40
        mov bh, al                              ; CS:6A8C  8AF8
        call rng_mix16                          ; CS:6A8E  E8E4B8
        sub dx, dx                              ; CS:6A91  2BD2
        div cx                                  ; CS:6A93  F7F1
        inc ax                                  ; CS:6A95  40
        mov bl, al                              ; CS:6A96  8AD8
        pop ax                                  ; CS:6A98  58
        dec bp                                  ; CS:6A99  4D
        js loc_6AC1                             ; CS:6A9A  7825
        cmp bx, [432h]                          ; CS:6A9C  3B1E3204
        jnz loc_6AA8                            ; CS:6AA0  7506
        cmp al, [434h]                          ; CS:6AA2  3A063404
        jz loc_6A6E                             ; CS:6AA6  74C6
loc_6AA8:
        cmp bx, [436h]                          ; CS:6AA8  3B1E3604
        jnz loc_6AB4                            ; CS:6AAC  7506
        cmp al, [438h]                          ; CS:6AAE  3A063804
        jz loc_6A6E                             ; CS:6AB2  74BA
loc_6AB4:
        cmp bx, [43Ah]                          ; CS:6AB4  3B1E3A04
        jnz loc_6AC0                            ; CS:6AB8  7506
        cmp al, [43Ch]                          ; CS:6ABA  3A063C04
        jz loc_6A6E                             ; CS:6ABE  74AE
loc_6AC0:
        ret                                     ; CS:6AC0  C3
loc_6AC1:
        mov bx, 102h                            ; CS:6AC1  BB0201
        mov ax, 3                               ; CS:6AC4  B80300
        mov dh, [g_world_num]                   ; CS:6AC7  8A364200
        sub dl, dl                              ; CS:6ACB  2AD2
        add bx, dx                              ; CS:6ACD  03DA
        ret                                     ; CS:6ACF  C3
        call gate_state_init                    ; CS:6AD0  E8E9D6
        ret                                     ; CS:6AD3  C3

; -----------------------------------------------------------------------------
; world_exit_clear_keys / world_advance_next  (CS:0x6AD4-0x6B2D)
; Clears non-potion (category != 0) inventory slots; increments g_world_num
; (wrapping 5 -> 1) and resets g_sublevel = 0.
; Ref: docs/camera-and-world-nav.md [PROVEN]
; -----------------------------------------------------------------------------
world_exit_clear_keys:
        mov si, 17Eh                            ; CS:6AD4  BE7E01
        mov cx, 4                               ; CS:6AD7  B90400
loc_6ADA:
        mov ax, [si]                            ; CS:6ADA  8B04
        or ax, ax                               ; CS:6ADC  0BC0
        js loc_6AF7                             ; CS:6ADE  7817
        mov di, 2A4Eh                           ; CS:6AE0  BF4E2A
        add ax, ax                              ; CS:6AE3  03C0
        add di, ax                              ; CS:6AE5  03F8
        add ax, ax                              ; CS:6AE7  03C0
        add ax, ax                              ; CS:6AE9  03C0
        add di, ax                              ; CS:6AEB  03F8
        cmp word ptr [di+4], 0                  ; CS:6AED  837D0400
        jz loc_6AF7                             ; CS:6AF1  7404
        mov word ptr [si], 0FFFFh               ; CS:6AF3  C704FFFF
loc_6AF7:
        add si, 2                               ; CS:6AF7  83C602
        loop loc_6ADA                           ; CS:6AFA  E2DE
        call inv_panel_mark_dirty               ; CS:6AFC  E88FB7
        ret                                     ; CS:6AFF  C3

world_advance_next:
        mov al, [g_world_num]                   ; CS:6B00  A04200
        inc al                                  ; CS:6B03  FEC0
        cmp al, 5                               ; CS:6B05  3C05
        jl loc_6B0B                             ; CS:6B07  7C02
        mov al, 1                               ; CS:6B09  B001
loc_6B0B:
        mov [g_world_num], al                   ; CS:6B0B  A24200
        mov byte ptr [g_sublevel], 0            ; CS:6B0E  C606430000
        mov ax, 2                               ; CS:6B13  B80200
        call gfx_thunk_pal_fade_out             ; CS:6B16  E884CA
        mov byte ptr [34Bh], 0FFh               ; CS:6B19  C6064B03FF
        jmp level_load_all                      ; CS:6B1E  E916BF
        mov word ptr [g_rng_state_a], 0         ; CS:6B21  C7061E010000
        mov word ptr [g_rng_state_b], 0         ; CS:6B27  C70620010000
        ret                                     ; CS:6B2D  C3

shop_load_pi1:
        cmp byte ptr [g_shop_pi1_load_flag], 0  ; CS:6B2E  803EB30300
        jnz loc_6B66                            ; CS:6B33  7531
        mov bx, 251Bh                           ; CS:6B35  BB1B25
        mov es, bx                              ; CS:6B38  8EC3
        sub bx, bx                              ; CS:6B3A  2BDB
        mov dx, 0E9A8h                          ; CS:6B3C  BAA8E9
        call io_load_dcl_asset                  ; CS:6B3F  E83CBA
loc_6B42:
        push ds                                 ; CS:6B42  1E
        mov ax, 0A986h                          ; CS:6B43  B886A9
        mov es, ax                              ; CS:6B46  8EC0
        sub di, di                              ; CS:6B48  2BFF
        mov si, 22h                             ; CS:6B4A  BE2200
        mov ax, 251Bh                           ; CS:6B4D  B81B25
        mov ds, ax                              ; CS:6B50  8ED8
        call gfx_thunk_st_to_ega                ; CS:6B52  E81ECA
        pop ds                                  ; CS:6B55  1F
        call 2A13h                              ; CS:6B56  E8BABE
        call 9020h                              ; CS:6B59  E8C424
        mov ax, [25Eh]                          ; CS:6B5C  A15E02
        add ax, 2Bh                             ; CS:6B5F  052B00
        mov [27Eh], ax                          ; CS:6B62  A37E02
        ret                                     ; CS:6B65  C3
loc_6B66:
        push ds                                 ; CS:6B66  1E
        mov ax, 251Bh                           ; CS:6B67  B81B25
        mov es, ax                              ; CS:6B6A  8EC0
        mov ax, 0A986h                          ; CS:6B6C  B886A9
        mov ds, ax                              ; CS:6B6F  8ED8
        mov di, 22h                             ; CS:6B71  BF2200
        sub si, si                              ; CS:6B74  2BF6
        call loc_6B7C                           ; CS:6B76  E80300
        pop ds                                  ; CS:6B79  1F
        jmp short loc_6B42                      ; CS:6B7A  EBC6
loc_6B7C:
        mov bp, 52B2h                           ; CS:6B7C  BDB252  | slot GFX_VGA_TO_ST_PLANAR
        call dword ptr [bp+0]                   ; CS:6B7F  FF5E00
        ret                                     ; CS:6B82  C3
loc_6B83:
        push ds                                 ; CS:6B83  1E
        call 2287h                              ; CS:6B84  E800B7
        add di, 1FCCh                           ; CS:6B87  81C7CC1F
        mov si, 44Ch                            ; CS:6B8B  BE4C04
        mov ds, ax                              ; CS:6B8E  8ED8
        mov cx, 294h                            ; CS:6B90  B99402
        rep movsb                               ; CS:6B93  F3A4
        pop ds                                  ; CS:6B95  1F
        ret                                     ; CS:6B96  C3
loc_6B97:
        cmp byte ptr [g_tick_flip], 0           ; CS:6B97  803E6C0300
        jnz loc_6BA7                            ; CS:6B9C  7509
        inc byte ptr [g_hp_shimmer_phase]       ; CS:6B9E  FE06B403
        and byte ptr [g_hp_shimmer_phase], 3    ; CS:6BA2  8026B40303
loc_6BA7:
        mov al, [g_fine_scroll_phase]           ; CS:6BA7  A03300
        push ax                                 ; CS:6BAA  50
        push word ptr [g_vram_page_seg]         ; CS:6BAB  FF360000
        mov word ptr [g_blit_x], 0Ch            ; CS:6BAF  C70604000C00
        mov word ptr [g_blit_y], 0A1h           ; CS:6BB5  C7060600A100
        mov si, 21F0h                           ; CS:6BBB  BEF021
        mov word ptr [g_hp_bar_icon_base], 7Ah  ; CS:6BBE  C70612037A00
        mov al, 4                               ; CS:6BC4  B004
        sub al, [g_hp_shimmer_phase]            ; CS:6BC6  2A06B403
        sub ah, ah                              ; CS:6BCA  2AE4
        push ax                                 ; CS:6BCC  50
        jmp 0ED8h                               ; CS:6BCD  E908A3
loc_6BD0:
        mov ax, [g_vram_page_seg]               ; CS:6BD0  A10000
        mov es, ax                              ; CS:6BD3  8EC0
        mov word ptr [g_blit_x], 3Ah            ; CS:6BD5  C70604003A00
        mov word ptr [g_blit_y], 0A5h           ; CS:6BDB  C7060600A500
        mov word ptr [3Eh], 7                   ; CS:6BE1  C7063E000700
        sub dl, dl                              ; CS:6BE7  2AD2
        call hud_draw_lives_val                 ; CS:6BE9  E8049F
        ret                                     ; CS:6BEC  C3
        mov ax, [g_money_lo]                    ; CS:6BED  A19401
        mov [254h], ax                          ; CS:6BF0  A35402
        mov ax, [g_money_hi]                    ; CS:6BF3  A19601
        mov [256h], ax                          ; CS:6BF6  A35602
        mov byte ptr [g_ui_cursor], 0           ; CS:6BF9  C606850300
        mov byte ptr [g_shop_repeat_cnt], 0     ; CS:6BFE  C6063A0300
        mov byte ptr [g_shop_input_latch], 0    ; CS:6C03  C606390300
        mov word ptr [258h], 0FFFFh             ; CS:6C08  C7065802FFFF
        CALL_SND SND_FADE_OUT                   ; CS:6C0E  36FF1E1253  | SS:5312h
        mov ax, 2                               ; CS:6C13  B80200
        call gfx_thunk_pal_fade_out             ; CS:6C16  E884C9

; -----------------------------------------------------------------------------
; sub_6C19 / shop_exit_to_level  (CS:0x6C19-0x6E4F)
; Shop main loop: 3x6 (18-slot) flat cursor grid (slot 17 = EXIT), held-dir
; auto-repeat (DS:0x0339/0x033A), SFX 0x232 on cursor move.
; Note: CS:0x6DF0 (`mov cx, 11Bh`) immediate at smc_patch_6DF1 is patched by
;       shop_transition (CS:0x0667 / 0x0696).
; Ref: docs/shop.md [PROVEN]/[STATIC]
; -----------------------------------------------------------------------------
sub_6C19:
        mov al, 6                               ; CS:6C19  B006
        CALL_SND SND_SELECT_MUSIC_CTX           ; CS:6C1B  36FF1E2653  | SS:5326h
        mov al, 80h                             ; CS:6C20  B080
        CALL_SND SND_MUSIC_ON                   ; CS:6C22  36FF1E0E53  | SS:530Eh
        mov al, [g_fine_scroll_phase]           ; CS:6C27  A03300
        push ax                                 ; CS:6C2A  50
        mov byte ptr [g_fine_scroll_phase], 0   ; CS:6C2B  C606330000
        mov byte ptr [361h], 0                  ; CS:6C30  C606610300
        mov byte ptr [g_cutscene_flag], 0       ; CS:6C35  C606750300
        call shop_load_pi1                      ; CS:6C3A  E8F1FE
        push ds                                 ; CS:6C3D  1E
        mov ax, [2]                             ; CS:6C3E  A10200
        mov es, ax                              ; CS:6C41  8EC0
        mov ax, 0A986h                          ; CS:6C43  B886A9
        mov ds, ax                              ; CS:6C46  8ED8
        sub si, si                              ; CS:6C48  2BF6
        sub di, di                              ; CS:6C4A  2BFF
        call gfx_thunk_copy_vram                ; CS:6C4C  E82BC9
        pop ds                                  ; CS:6C4F  1F
        call gfx_thunk_copy_vis                 ; CS:6C50  E84FC9
        mov byte ptr [g_msg_active], 0          ; CS:6C53  C606930300
        mov byte ptr [g_flag_3ab], 1            ; CS:6C58  C606AB0301
        mov cx, 17h                             ; CS:6C5D  B91700
        sub al, al                              ; CS:6C60  2AC0
        mov di, 319h                            ; CS:6C62  BF1903
        push ds                                 ; CS:6C65  1E
        pop es                                  ; CS:6C66  07
        rep stosb                               ; CS:6C67  F3AA
        call shop_roster_copy                   ; CS:6C69  E8C705
        call shop_draw_grid                     ; CS:6C6C  E80E04
        call loc_718B                           ; CS:6C6F  E81905
        call loc_6BD0                           ; CS:6C72  E85BFF
        call health_bar_chase                   ; CS:6C75  E887A1
        call loc_6B97                           ; CS:6C78  E81CFF
        call 4569h                              ; CS:6C7B  E8EBD8
        call loc_6B83                           ; CS:6C7E  E802FF
        call gfx_thunk_frame_sync               ; CS:6C81  E824C9
        mov si, 43Eh                            ; CS:6C84  BE3E04
        mov ax, 1                               ; CS:6C87  B80100
        call gfx_thunk_pal_fade_in              ; CS:6C8A  E809C9
        call gfx_thunk_copy_vis                 ; CS:6C8D  E812C9
loc_6C90:
        call 24F0h                              ; CS:6C90  E85DB8
        call io_poll_input                      ; CS:6C93  E887B7
        call shop_can_buy_check                 ; CS:6C96  E8B701
        jnc loc_6C9E                            ; CS:6C99  7303
        jmp shop_exit_to_level                  ; CS:6C9B  E9DD00
loc_6C9E:
        not byte ptr [g_tick_flip]              ; CS:6C9E  F6166C03
        mov al, [g_ui_cursor]                   ; CS:6CA2  A08503
        sub ah, ah                              ; CS:6CA5  2AE4
        mov [g_shop_prev_cursor], ax            ; CS:6CA7  A35A02
        cmp byte ptr [g_input_bits], 0          ; CS:6CAA  803E820300
        jz loc_6CE5                             ; CS:6CAF  7434
        mov cl, [g_shop_input_latch]            ; CS:6CB1  8A0E3903
        or cl, cl                               ; CS:6CB5  0AC9
        jnz loc_6CC6                            ; CS:6CB7  750D
        mov byte ptr [g_shop_repeat_cnt], 1     ; CS:6CB9  C6063A0301
        mov al, [g_input_bits]                  ; CS:6CBE  A08203
        mov [g_shop_input_latch], al            ; CS:6CC1  A23903
        jmp short loc_6CEF                      ; CS:6CC4  EB29
loc_6CC6:
        cmp cl, [g_input_bits]                  ; CS:6CC6  3A0E8203
        jnz loc_6CDE                            ; CS:6CCA  7512
        inc byte ptr [g_shop_repeat_cnt]        ; CS:6CCC  FE063A03
        cmp byte ptr [g_shop_repeat_cnt], 8     ; CS:6CD0  803E3A0308
        jl loc_6D42                             ; CS:6CD5  7C6B
        mov byte ptr [g_shop_repeat_cnt], 6     ; CS:6CD7  C6063A0306
        jmp short loc_6CEF                      ; CS:6CDC  EB11
loc_6CDE:
        mov byte ptr [g_shop_repeat_cnt], 0     ; CS:6CDE  C6063A0300
        jmp short loc_6D42                      ; CS:6CE3  EB5D
loc_6CE5:
        mov byte ptr [g_shop_input_latch], 0    ; CS:6CE5  C606390300
        mov byte ptr [g_shop_repeat_cnt], 0     ; CS:6CEA  C6063A0300
loc_6CEF:
        mov ax, 11h                             ; CS:6CEF  B81100
        test byte ptr [g_input_bits], 8         ; CS:6CF2  F606820308
        jz loc_6D07                             ; CS:6CF7  740E
        inc byte ptr [g_ui_cursor]              ; CS:6CF9  FE068503
        cmp al, [g_ui_cursor]                   ; CS:6CFD  3A068503
        jnl loc_6D07                            ; CS:6D01  7D04
        dec byte ptr [g_ui_cursor]              ; CS:6D03  FE0E8503
loc_6D07:
        test byte ptr [g_input_bits], 4         ; CS:6D07  F606820304
        jz loc_6D18                             ; CS:6D0C  740A
        dec byte ptr [g_ui_cursor]              ; CS:6D0E  FE0E8503
        jns loc_6D18                            ; CS:6D12  7904
        inc byte ptr [g_ui_cursor]              ; CS:6D14  FE068503
loc_6D18:
        test byte ptr [g_input_bits], 1         ; CS:6D18  F606820301
        jz loc_6D2B                             ; CS:6D1D  740C
        sub byte ptr [g_ui_cursor], 6           ; CS:6D1F  802E850306
        jns loc_6D2B                            ; CS:6D24  7905
        add byte ptr [g_ui_cursor], 6           ; CS:6D26  8006850306
loc_6D2B:
        test byte ptr [g_input_bits], 2         ; CS:6D2B  F606820302
        jz loc_6D42                             ; CS:6D30  7410
        add byte ptr [g_ui_cursor], 6           ; CS:6D32  8006850306
        cmp al, [g_ui_cursor]                   ; CS:6D37  3A068503
        jnl loc_6D42                            ; CS:6D3B  7D05
        sub byte ptr [g_ui_cursor], 6           ; CS:6D3D  802E850306
loc_6D42:
        mov al, [g_ui_cursor]                   ; CS:6D42  A08503
        cmp al, [g_shop_prev_cursor]            ; CS:6D45  3A065A02
        jz loc_6D53                             ; CS:6D49  7408
        push ax                                 ; CS:6D4B  50
        mov ax, 232h                            ; CS:6D4C  B83202
        call snd_play_sfx_thunk                 ; CS:6D4F  E878B5
        pop ax                                  ; CS:6D52  58
loc_6D53:
        test byte ptr [g_input_bits], 80h       ; CS:6D53  F606820380
        jz loc_6D5D                             ; CS:6D58  7403
        jmp shop_buy_or_swap                    ; CS:6D5A  E90501
loc_6D5D:
        call shop_draw_grid                     ; CS:6D5D  E81D03
        call loc_718B                           ; CS:6D60  E82804
        call loc_6BD0                           ; CS:6D63  E86AFE
        call health_bar_chase                   ; CS:6D66  E896A0
        call loc_6B97                           ; CS:6D69  E82BFE
        call 4569h                              ; CS:6D6C  E8FAD7
        call loc_6B83                           ; CS:6D6F  E811FE
        mov ax, 2                               ; CS:6D72  B80200
        call gfx_thunk_frame_flip               ; CS:6D75  E835C8
        jmp loc_6C90                            ; CS:6D78  E915FF

shop_exit_to_level:
        cmp byte ptr [g_w3_cam_nudge_latch], 0  ; CS:6D7B  803ED50300
        jz loc_6D8C                             ; CS:6D80  740A
        mov byte ptr [g_w3_cam_nudge_latch], 0  ; CS:6D82  C606D50300
        add word ptr [g_cam_y], 20h             ; CS:6D87  83060C0020
loc_6D8C:
        call gfx_thunk_pal_blank                ; CS:6D8C  E8FEC7
        CALL_SND SND_FADE_OUT                   ; CS:6D8F  36FF1E1253  | SS:5312h
        call level_post_load_21C2               ; CS:6D94  E82BB4
        call 2A01h                              ; CS:6D97  E867BC
        call 9020h                              ; CS:6D9A  E88322
        mov ax, 2                               ; CS:6D9D  B80200
        call gfx_thunk_pal_fade_out             ; CS:6DA0  E8FAC7
        mov al, [g_world_num]                   ; CS:6DA3  A04200
        dec al                                  ; CS:6DA6  FEC8
        CALL_SND SND_SELECT_MUSIC_CTX           ; CS:6DA8  36FF1E2653  | SS:5326h
        mov byte ptr [g_music_delay_cnt], 5     ; CS:6DAD  C606E80305
        mov byte ptr [g_flag_3ab], 0            ; CS:6DB2  C606AB0300
        mov byte ptr [g_msg_active], 0          ; CS:6DB7  C606930300
        mov byte ptr [g_msg_priority_barrier], 0 ; CS:6DBC  C606940300
        mov word ptr [ss:ss_param_40a], 0A0h    ; CS:6DC1  36C7060A04A000
        call gfx_erase_msg_strip                ; CS:6DC8  E837D8
        call sub_921B                           ; CS:6DCB  E84D24
        call gfx_thunk_frame_sync               ; CS:6DCE  E8D7C7
        call inv_panel_mark_dirty               ; CS:6DD1  E8BAB4
        pop ax                                  ; CS:6DD4  58
        mov [g_fine_scroll_phase], al           ; CS:6DD5  A23300
        mov si, 43Eh                            ; CS:6DD8  BE3E04
        mov ax, 1                               ; CS:6DDB  B80100
        call gfx_thunk_pal_fade_in              ; CS:6DDE  E8B5C7
        mov byte ptr [g_new_game_flag], 0       ; CS:6DE1  C606910300
        mov byte ptr [g_flag_3ac], 0            ; CS:6DE6  C606AC0300
        mov byte ptr [g_msg_priority_barrier], 0 ; CS:6DEB  C606940300
        mov cx, 11Bh                            ; CS:6DF0  B91B01  | SMC immediate smc_patch_6DF1
        jmp cx                                  ; CS:6DF3  FFE1
loc_6DF5:
        push si                                 ; CS:6DF5  56
        push di                                 ; CS:6DF6  57
        push bp                                 ; CS:6DF7  55
        push ax                                 ; CS:6DF8  50
        push dx                                 ; CS:6DF9  52
        push cx                                 ; CS:6DFA  51
        push bx                                 ; CS:6DFB  53
        mov di, 0E2B6h                          ; CS:6DFC  BFB6E2
        shl cx, 1                               ; CS:6DFF  D1E1
        shl cx, 1                               ; CS:6E01  D1E1
        shl cx, 1                               ; CS:6E03  D1E1
        shl cx, 1                               ; CS:6E05  D1E1
        add di, cx                              ; CS:6E07  03F9
        shl cx, 1                               ; CS:6E09  D1E1
        shl cx, 1                               ; CS:6E0B  D1E1
        add di, cx                              ; CS:6E0D  03F9
        pop bx                                  ; CS:6E0F  5B
        pop cx                                  ; CS:6E10  59
        push cx                                 ; CS:6E11  51
        push bx                                 ; CS:6E12  53
        call 474Ch                              ; CS:6E13  E836D9
        pop bx                                  ; CS:6E16  5B
        pop cx                                  ; CS:6E17  59
        pop dx                                  ; CS:6E18  5A
        pop ax                                  ; CS:6E19  58
        pop bp                                  ; CS:6E1A  5D
        pop di                                  ; CS:6E1B  5F
        pop si                                  ; CS:6E1C  5E
        jmp loc_6C90                            ; CS:6E1D  E970FE
loc_6E20:
        push si                                 ; CS:6E20  56
        push di                                 ; CS:6E21  57
        push bp                                 ; CS:6E22  55
        push ax                                 ; CS:6E23  50
        push dx                                 ; CS:6E24  52
        push cx                                 ; CS:6E25  51
        push bx                                 ; CS:6E26  53
        mov dx, cx                              ; CS:6E27  8BD1
        sar cx, 1                               ; CS:6E29  D1F9
        sar cx, 1                               ; CS:6E2B  D1F9
        sar cx, 1                               ; CS:6E2D  D1F9
        and dx, 7                               ; CS:6E2F  83E207
        mov si, 8CEAh                           ; CS:6E32  BEEA8C
        add si, cx                              ; CS:6E35  03F1
        mov cx, dx                              ; CS:6E37  8BCA
        mov dl, 0FEh                            ; CS:6E39  B2FE
        rol dl, cl                              ; CS:6E3B  D2C2
        and [si], dl                            ; CS:6E3D  2014
        pop bx                                  ; CS:6E3F  5B
        pop cx                                  ; CS:6E40  59
        push cx                                 ; CS:6E41  51
        push bx                                 ; CS:6E42  53
        call msg_format_item_name               ; CS:6E43  E8C3D7
        pop bx                                  ; CS:6E46  5B
        pop cx                                  ; CS:6E47  59
        pop dx                                  ; CS:6E48  5A
        pop ax                                  ; CS:6E49  58
        pop bp                                  ; CS:6E4A  5D
        pop di                                  ; CS:6E4B  5F
        pop si                                  ; CS:6E4C  5E
        jmp loc_6C90                            ; CS:6E4D  E940FE

shop_can_buy_check:
        cmp byte ptr [g_pause_or_quit_req], 0   ; CS:6E50  803EBD0300
        jz loc_6E60                             ; CS:6E55  7409
        cmp byte ptr [g_input_bits], 0FFh       ; CS:6E57  803E8203FF
        jnz loc_6E60                            ; CS:6E5C  7502
        stc                                     ; CS:6E5E  F9
        ret                                     ; CS:6E5F  C3
loc_6E60:
        clc                                     ; CS:6E60  F8
        ret                                     ; CS:6E61  C3

; -----------------------------------------------------------------------------
; shop_buy_or_swap  (CS:0x6E62-0x707C)
; Two-press confirm buy/trade-in: id < 0xC0 buys consumable/key (refunds and
; shows "Inventory Full" at priority 0x19 if full); id >= 0xC0 swaps weapon.
; Ref: docs/shop.md [PROVEN]
; -----------------------------------------------------------------------------
shop_buy_or_swap:
        call io_poll_input                      ; CS:6E62  E8B8B5
        call shop_can_buy_check                 ; CS:6E65  E8E8FF
        jnc loc_6E6D                            ; CS:6E68  7303
        jmp shop_exit_to_level                  ; CS:6E6A  E90EFF
loc_6E6D:
        test byte ptr [g_input_bits], 80h       ; CS:6E6D  F606820380
        jnz shop_buy_or_swap                    ; CS:6E72  75EE
        mov al, [g_ui_cursor]                   ; CS:6E74  A08503
        sub ah, ah                              ; CS:6E77  2AE4
        cmp ax, 11h                             ; CS:6E79  3D1100
        jnz loc_6E81                            ; CS:6E7C  7503
        jmp shop_exit_to_level                  ; CS:6E7E  E9FAFE
loc_6E81:
        add ax, [25Ch]                          ; CS:6E81  03065C02
        add ax, ax                              ; CS:6E85  03C0
        mov si, 408Ch                           ; CS:6E87  BE8C40
        add si, ax                              ; CS:6E8A  03F0
        mov cx, [ss:si]                         ; CS:6E8C  368B0C
        or cx, cx                               ; CS:6E8F  0BC9
        jns loc_6E96                            ; CS:6E91  7903
        jmp loc_6C90                            ; CS:6E93  E9FAFD
loc_6E96:
        mov dx, [258h]                          ; CS:6E96  8B165802
        or dx, dx                               ; CS:6E9A  0BD2
        jns loc_6EA0                            ; CS:6E9C  7902
        neg dx                                  ; CS:6E9E  F7DA
loc_6EA0:
        cmp cx, dx                              ; CS:6EA0  3BCA
        jz loc_6EBD                             ; CS:6EA2  7419
        mov [258h], cx                          ; CS:6EA4  890E5802
        mov byte ptr [g_msg_priority_barrier], 0 ; CS:6EA8  C606940300
        cmp cx, 0C0h                            ; CS:6EAD  81F9C000
        jnl loc_6EB6                            ; CS:6EB1  7D03
        jmp loc_6E20                            ; CS:6EB3  E96AFF
loc_6EB6:
        sub cx, 0C0h                            ; CS:6EB6  81E9C000
        jmp loc_6DF5                            ; CS:6EBA  E938FF
loc_6EBD:
        mov al, [g_ui_cursor]                   ; CS:6EBD  A08503
        sub ah, ah                              ; CS:6EC0  2AE4
        add ax, [25Ch]                          ; CS:6EC2  03065C02
        shl ax, 1                               ; CS:6EC6  D1E0
        mov si, 408Ch                           ; CS:6EC8  BE8C40
        add si, ax                              ; CS:6ECB  03F0
        mov cx, [ss:si]                         ; CS:6ECD  368B0C
        or cx, cx                               ; CS:6ED0  0BC9
        jns loc_6ED7                            ; CS:6ED2  7903
        jmp shop_exit_to_level                  ; CS:6ED4  E9A4FE
loc_6ED7:
        cmp cx, 0C0h                            ; CS:6ED7  81F9C000
        jl loc_6EE0                             ; CS:6EDB  7C03
        jmp loc_6F7C                            ; CS:6EDD  E99C00
loc_6EE0:
        push ax                                 ; CS:6EE0  50
        mov ax, 333h                            ; CS:6EE1  B83303
        call snd_play_sfx_thunk                 ; CS:6EE4  E8E3B3
        pop ax                                  ; CS:6EE7  58
        mov si, 2A4Eh                           ; CS:6EE8  BE4E2A
        mov ax, cx                              ; CS:6EEB  8BC1
        add ax, ax                              ; CS:6EED  03C0
        add si, ax                              ; CS:6EEF  03F0
        shl ax, 1                               ; CS:6EF1  D1E0
        shl ax, 1                               ; CS:6EF3  D1E0
        add si, ax                              ; CS:6EF5  03F0
        mov ax, [si+6]                          ; CS:6EF7  8B4406
        xchg al, ah                             ; CS:6EFA  86C4
        mov bp, ax                              ; CS:6EFC  8BE8
        sub [g_money_lo], ax                    ; CS:6EFE  29069401
        sbb word ptr [g_money_hi], 0            ; CS:6F02  831E960100
        mov ax, cx                              ; CS:6F07  8BC1
        mov si, 0EF78h                          ; CS:6F09  BE78EF
        sub bx, bx                              ; CS:6F0C  2BDB
        mov dx, bx                              ; CS:6F0E  8BD3
        dec ax                                  ; CS:6F10  48
        js loc_6F1D                             ; CS:6F11  780A
loc_6F13:
        inc si                                  ; CS:6F13  46
        cmp bl, [si-1]                          ; CS:6F14  3A5CFF
        jnz loc_6F1A                            ; CS:6F17  7501
        inc dx                                  ; CS:6F19  42
loc_6F1A:
        dec ax                                  ; CS:6F1A  48
        jns loc_6F13                            ; CS:6F1B  79F6
loc_6F1D:
        mov si, 319h                            ; CS:6F1D  BE1903
        add si, dx                              ; CS:6F20  03F2
        mov byte ptr [si], 1                    ; CS:6F22  C60401
        mov si, 5060h                           ; CS:6F25  BE6050
        add si, dx                              ; CS:6F28  03F2
        cmp byte ptr [ss:si], 0                 ; CS:6F2A  36803C00
        jz loc_6F41                             ; CS:6F2E  7411
        shl dx, 1                               ; CS:6F30  D1E2
        mov si, 0D8B8h                          ; CS:6F32  BEB8D8
        add si, dx                              ; CS:6F35  03F2
        mov si, [si]                            ; CS:6F37  8B34
        call si                                 ; CS:6F39  FFD6
loc_6F3B:
        call shop_roster_copy                   ; CS:6F3B  E8F502
        jmp loc_6C90                            ; CS:6F3E  E94FFD
loc_6F41:
        mov si, 17Eh                            ; CS:6F41  BE7E01
        sub al, al                              ; CS:6F44  2AC0
loc_6F46:
        cmp word ptr [si], 0                    ; CS:6F46  833C00
        jns loc_6F55                            ; CS:6F49  790A
        cmp al, [g_inv_sel_shown]               ; CS:6F4B  3A066603
        jz loc_6F55                             ; CS:6F4F  7404
        mov [si], cx                            ; CS:6F51  890C
        jmp short loc_6F3B                      ; CS:6F53  EBE6
loc_6F55:
        inc al                                  ; CS:6F55  FEC0
        add si, 2                               ; CS:6F57  83C602
        cmp al, 4                               ; CS:6F5A  3C04
        jl loc_6F46                             ; CS:6F5C  7CE8
        add [g_money_lo], bp                    ; CS:6F5E  012E9401
        adc word ptr [g_money_hi], 0            ; CS:6F62  8316960100
        mov word ptr [g_msg_submit_ptr], 0EC8Bh ; CS:6F67  C70612028BEC
        mov dl, 19h                             ; CS:6F6D  B219
        mov byte ptr [g_msg_priority_barrier], 0 ; CS:6F6F  C606940300
        call msg_submit                         ; CS:6F74  E8D7D3
        call inv_panel_mark_dirty               ; CS:6F77  E814B3
        jmp short loc_6F3B                      ; CS:6F7A  EBBF
loc_6F7C:
        cmp word ptr [258h], 0                  ; CS:6F7C  833E580200
        js loc_6FA7                             ; CS:6F81  7824
        push cx                                 ; CS:6F83  51
        sub cx, 0C0h                            ; CS:6F84  81E9C000
        mov bx, cx                              ; CS:6F88  8BD9
        call 953Eh                              ; CS:6F8A  E8B125
        pop cx                                  ; CS:6F8D  59
        cmp word ptr [si], 0                    ; CS:6F8E  833C00
        js loc_6FA7                             ; CS:6F91  7814
        mov bx, cx                              ; CS:6F93  8BD9
        sub bx, 0C0h                            ; CS:6F95  81EBC000
        cmp bx, [si]                            ; CS:6F99  3B1C
        jz loc_6FA7                             ; CS:6F9B  740A
        call loc_703A                           ; CS:6F9D  E89A00
        neg word ptr [258h]                     ; CS:6FA0  F71E5802
        jmp loc_6C90                            ; CS:6FA4  E9E9FC
loc_6FA7:
        push ax                                 ; CS:6FA7  50
        mov ax, 333h                            ; CS:6FA8  B83303
        call snd_play_sfx_thunk                 ; CS:6FAB  E81CB3
        pop ax                                  ; CS:6FAE  58
        push cx                                 ; CS:6FAF  51
        mov bx, cx                              ; CS:6FB0  8BD9
        sub bx, 0C0h                            ; CS:6FB2  81EBC000
        call 953Eh                              ; CS:6FB6  E88525
        pop cx                                  ; CS:6FB9  59
        cmp word ptr [si], 0                    ; CS:6FBA  833C00
        js loc_6FF8                             ; CS:6FBD  7839
        mov ax, [si]                            ; CS:6FBF  8B04
        mov bx, cx                              ; CS:6FC1  8BD9
        sub bx, 0C0h                            ; CS:6FC3  81EBC000
        cmp ax, bx                              ; CS:6FC7  3BC3
        jz loc_6FF8                             ; CS:6FC9  742D
        mov si, 0E2B6h                          ; CS:6FCB  BEB6E2
        shl ax, 1                               ; CS:6FCE  D1E0
        shl ax, 1                               ; CS:6FD0  D1E0
        shl ax, 1                               ; CS:6FD2  D1E0
        shl ax, 1                               ; CS:6FD4  D1E0
        add si, ax                              ; CS:6FD6  03F0
        shl ax, 1                               ; CS:6FD8  D1E0
        shl ax, 1                               ; CS:6FDA  D1E0
        add si, ax                              ; CS:6FDC  03F0
        mov ax, [si+8]                          ; CS:6FDE  8B4408
        sub ax, [si+6]                          ; CS:6FE1  2B4406
        mov bx, [si+4Ah]                        ; CS:6FE4  8B5C4A
        xchg bl, bh                             ; CS:6FE7  86DF
        inc bx                                  ; CS:6FE9  43
        mul bx                                  ; CS:6FEA  F7E3
        sar dx, 1                               ; CS:6FEC  D1FA
        rcr ax, 1                               ; CS:6FEE  D1D8
        add [g_money_lo], ax                    ; CS:6FF0  01069401
        adc [g_money_hi], dx                    ; CS:6FF4  11169601
loc_6FF8:
        mov ax, cx                              ; CS:6FF8  8BC1
        sub ax, 0C0h                            ; CS:6FFA  2DC000
        mov si, 0E2B6h                          ; CS:6FFD  BEB6E2
        shl ax, 1                               ; CS:7000  D1E0
        shl ax, 1                               ; CS:7002  D1E0
        shl ax, 1                               ; CS:7004  D1E0
        shl ax, 1                               ; CS:7006  D1E0
        add si, ax                              ; CS:7008  03F0
        shl ax, 1                               ; CS:700A  D1E0
        shl ax, 1                               ; CS:700C  D1E0
        add si, ax                              ; CS:700E  03F0
        mov ax, [si+4Ah]                        ; CS:7010  8B444A
        xchg al, ah                             ; CS:7013  86C4
        sub [g_money_lo], ax                    ; CS:7015  29069401
        sbb word ptr [g_money_hi], 0            ; CS:7019  831E960100
        sub cx, 0C0h                            ; CS:701E  81E9C000
        mov bx, cx                              ; CS:7022  8BD9
        mov al, [g_msg_priority_barrier]        ; CS:7024  A09403
        push ax                                 ; CS:7027  50
        mov byte ptr [g_msg_priority_barrier], 32h ; CS:7028  C606940332
        call 94A7h                              ; CS:702D  E87724
        pop ax                                  ; CS:7030  58
        mov [g_msg_priority_barrier], al        ; CS:7031  A29403
        call shop_roster_copy                   ; CS:7034  E8FC01
        jmp loc_6C90                            ; CS:7037  E956FC
loc_703A:
        mov di, 0ECD9h                          ; CS:703A  BFD9EC
        push ds                                 ; CS:703D  1E
        pop es                                  ; CS:703E  07
        mov ax, [si]                            ; CS:703F  8B04
        shl ax, 1                               ; CS:7041  D1E0
        shl ax, 1                               ; CS:7043  D1E0
        shl ax, 1                               ; CS:7045  D1E0
        shl ax, 1                               ; CS:7047  D1E0
        mov si, 0E2B6h                          ; CS:7049  BEB6E2
        add si, ax                              ; CS:704C  03F0
        shl ax, 1                               ; CS:704E  D1E0
        shl ax, 1                               ; CS:7050  D1E0
        add si, ax                              ; CS:7052  03F0
        lea si, [si+20h]                        ; CS:7054  8D7420
loc_7057:
        movsb                                   ; CS:7057  A4
        cmp byte ptr [si-1], 0                  ; CS:7058  807CFF00
        jnz loc_7057                            ; CS:705C  75F9
        dec di                                  ; CS:705E  4F
        mov byte ptr [di], 20h                  ; CS:705F  C60520
        inc di                                  ; CS:7062  47
        mov byte ptr [di], 11h                  ; CS:7063  C60511
        inc di                                  ; CS:7066  47
        mov byte ptr [di], 0                    ; CS:7067  C60500
        inc di                                  ; CS:706A  47
        mov word ptr [g_msg_submit_ptr], 0ECB4h ; CS:706B  C7061202B4EC
        mov dx, 19h                             ; CS:7071  BA1900
        mov byte ptr [g_msg_priority_barrier], 0 ; CS:7074  C606940300
        call msg_submit                         ; CS:7079  E8D2D2
        ret                                     ; CS:707C  C3

shop_draw_grid:
        mov word ptr [g_blit_y], 35h            ; CS:707D  C70606003500
        mov di, 2                               ; CS:7083  BF0200
        sub dl, dl                              ; CS:7086  2AD2
        mov bp, 408Ch                           ; CS:7088  BD8C40
        mov word ptr [25Ch], 0                  ; CS:708B  C7065C020000
        cmp byte ptr [g_shop_roster_cnt], 11h   ; CS:7091  803E180311
        jng loc_70A9                            ; CS:7096  7E11
        mov dh, [g_shop_roster_cnt]             ; CS:7098  8A361803
        sub dh, 11h                             ; CS:709C  80EE11
        mov al, dh                              ; CS:709F  8AC6
        cbw                                     ; CS:70A1  98
        mov [25Ch], ax                          ; CS:70A2  A35C02
        add ax, ax                              ; CS:70A5  03C0
        add bp, ax                              ; CS:70A7  03E8
loc_70A9:
        mov dh, 5                               ; CS:70A9  B605
        mov word ptr [g_blit_x], 60h            ; CS:70AB  C70604006000
loc_70B1:
        mov cx, 10h                             ; CS:70B1  B91000
        cmp dl, [g_ui_cursor]                   ; CS:70B4  3A168503
        jnz loc_70BF                            ; CS:70B8  7505
        inc cx                                  ; CS:70BA  41
        cmp dl, [g_shop_prev_cursor]            ; CS:70BB  3A165A02
loc_70BF:
        add cx, [25Eh]                          ; CS:70BF  030E5E02
        push bx                                 ; CS:70C3  53
        push cx                                 ; CS:70C4  51
        push dx                                 ; CS:70C5  52
        push di                                 ; CS:70C6  57
        push bp                                 ; CS:70C7  55
        mov [g_blit_sprite_id], cx              ; CS:70C8  890E0800
        call gfx_thunk_blit_spr1                ; CS:70CC  E89AC4
        pop bp                                  ; CS:70CF  5D
        push bp                                 ; CS:70D0  55
        add word ptr [g_blit_x], 8              ; CS:70D1  8306040008
        add word ptr [g_blit_y], 7              ; CS:70D6  8306060007
        mov cx, [bp+0]                          ; CS:70DB  8B4E00
        or cx, cx                               ; CS:70DE  0BC9
        js loc_711E                             ; CS:70E0  783C
        cmp cx, 0C0h                            ; CS:70E2  81F9C000
        jl loc_70F2                             ; CS:70E6  7C0A
        sub cx, 0C0h                            ; CS:70E8  81E9C000
        add cx, 12Eh                            ; CS:70EC  81C12E01
        jmp short loc_70F6                      ; CS:70F0  EB04
loc_70F2:
        add cx, 0AAh                            ; CS:70F2  81C1AA00
loc_70F6:
        mov [g_blit_sprite_id], cx              ; CS:70F6  890E0800
        call gfx_thunk_blit_spr2                ; CS:70FA  E871C4
        pop bp                                  ; CS:70FD  5D
        pop di                                  ; CS:70FE  5F
        pop dx                                  ; CS:70FF  5A
        pop cx                                  ; CS:7100  59
        pop bx                                  ; CS:7101  5B
        add bp, 2                               ; CS:7102  83C502
        inc dl                                  ; CS:7105  FEC2
        add word ptr [g_blit_x], 18h            ; CS:7107  8306040018
        sub word ptr [g_blit_y], 7              ; CS:710C  832E060007
        dec dh                                  ; CS:7111  FECE
        jns loc_70B1                            ; CS:7113  799C
        add word ptr [g_blit_y], 20h            ; CS:7115  8306060020
        dec di                                  ; CS:711A  4F
        jns loc_70A9                            ; CS:711B  798C
        ret                                     ; CS:711D  C3
loc_711E:
        sub word ptr [g_blit_x], 8              ; CS:711E  832E040008
        sub word ptr [g_blit_y], 7              ; CS:7123  832E060007
        pop bp                                  ; CS:7128  5D
        pop di                                  ; CS:7129  5F
        pop dx                                  ; CS:712A  5A
        pop cx                                  ; CS:712B  59
        pop bx                                  ; CS:712C  5B
        mov cx, 10h                             ; CS:712D  B91000
        add cx, [25Eh]                          ; CS:7130  030E5E02
        jmp short loc_7156                      ; CS:7134  EB20
loc_7136:
        mov dh, 5                               ; CS:7136  B605
        mov word ptr [g_blit_x], 60h            ; CS:7138  C70604006000
loc_713E:
        push bx                                 ; CS:713E  53
        push cx                                 ; CS:713F  51
        push dx                                 ; CS:7140  52
        push di                                 ; CS:7141  57
        push bp                                 ; CS:7142  55
        cmp dl, [g_ui_cursor]                   ; CS:7143  3A168503
        jnz loc_714A                            ; CS:7147  7501
        inc cx                                  ; CS:7149  41
loc_714A:
        mov [g_blit_sprite_id], cx              ; CS:714A  890E0800
        call gfx_thunk_blit_spr1                ; CS:714E  E818C4
        pop bp                                  ; CS:7151  5D
        pop di                                  ; CS:7152  5F
        pop dx                                  ; CS:7153  5A
        pop cx                                  ; CS:7154  59
        pop bx                                  ; CS:7155  5B
loc_7156:
        inc dl                                  ; CS:7156  FEC2
        add word ptr [g_blit_x], 20h            ; CS:7158  8306040020
        dec dh                                  ; CS:715D  FECE
        jns loc_713E                            ; CS:715F  79DD
        add word ptr [g_blit_y], 20h            ; CS:7161  8306060020
        dec di                                  ; CS:7166  4F
        jns loc_7136                            ; CS:7167  79CD
        mov word ptr [g_blit_x], 100h           ; CS:7169  C70604000001
        sub word ptr [g_blit_y], 20h            ; CS:716F  832E060020
        mov cx, 12h                             ; CS:7174  B91200
        cmp byte ptr [g_ui_cursor], 11h         ; CS:7177  803E850311
        jnz loc_717F                            ; CS:717C  7501
        inc cx                                  ; CS:717E  41
loc_717F:
        add cx, [25Eh]                          ; CS:717F  030E5E02
        mov [g_blit_sprite_id], cx              ; CS:7183  890E0800
        call gfx_thunk_blit_spr1                ; CS:7187  E8DFC3
        ret                                     ; CS:718A  C3
loc_718B:
        mov ax, [254h]                          ; CS:718B  A15402
        mov dx, [256h]                          ; CS:718E  8B165602
        cmp dx, [g_money_hi]                    ; CS:7192  3B169601
        jl loc_71CE                             ; CS:7196  7C36
        jnz loc_71A2                            ; CS:7198  7508
        cmp ax, [g_money_lo]                    ; CS:719A  3B069401
        jz loc_71F8                             ; CS:719E  7458
        jc loc_71CE                             ; CS:71A0  722C
loc_71A2:
        push ax                                 ; CS:71A2  50
        mov ax, 111h                            ; CS:71A3  B81101
        call snd_play_sfx_thunk                 ; CS:71A6  E821B1
        pop ax                                  ; CS:71A9  58
        sub ax, 2EEh                            ; CS:71AA  2DEE02
        sbb dx, 0                               ; CS:71AD  83DA00
        cmp dx, [g_money_hi]                    ; CS:71B0  3B169601
        jg loc_71C5                             ; CS:71B4  7F0F
        jl loc_71BE                             ; CS:71B6  7C06
        cmp ax, [g_money_lo]                    ; CS:71B8  3B069401
        jnc loc_71C5                            ; CS:71BC  7307
loc_71BE:
        mov ax, [g_money_lo]                    ; CS:71BE  A19401
        mov dx, [g_money_hi]                    ; CS:71C1  8B169601
loc_71C5:
        mov [254h], ax                          ; CS:71C5  A35402
        mov [256h], dx                          ; CS:71C8  89165602
        jmp short loc_71F8                      ; CS:71CC  EB2A
loc_71CE:
        push ax                                 ; CS:71CE  50
        mov ax, 111h                            ; CS:71CF  B81101
        call snd_play_sfx_thunk                 ; CS:71D2  E8F5B0
        pop ax                                  ; CS:71D5  58
        add ax, 2EEh                            ; CS:71D6  05EE02
        adc dx, 0                               ; CS:71D9  83D200
        cmp dx, [g_money_hi]                    ; CS:71DC  3B169601
        jl loc_71F1                             ; CS:71E0  7C0F
        jg loc_71EA                             ; CS:71E2  7F06
        cmp ax, [g_money_lo]                    ; CS:71E4  3B069401
        jna loc_71F1                            ; CS:71E8  7607
loc_71EA:
        mov ax, [g_money_lo]                    ; CS:71EA  A19401
        mov dx, [g_money_hi]                    ; CS:71ED  8B169601
loc_71F1:
        mov [254h], ax                          ; CS:71F1  A35402
        mov [256h], dx                          ; CS:71F4  89165602
loc_71F8:
        mov word ptr [g_blit_x], 0C0h           ; CS:71F8  C7060400C000
        mov bl, [g_fine_scroll_phase]           ; CS:71FE  8A1E3300
        sub bh, bh                              ; CS:7202  2AFF
        add [g_blit_x], bx                      ; CS:7204  011E0400
        mov word ptr [g_blit_y], 0ABh           ; CS:7208  C7060600AB00
        mov cx, 6                               ; CS:720E  B90600
loc_7211:
        mov bx, 0Ah                             ; CS:7211  BB0A00
        div bx                                  ; CS:7214  F7F3
        push ax                                 ; CS:7216  50
        mov ax, dx                              ; CS:7217  8BC2
        mov bx, [g_vram_page_seg]               ; CS:7219  8B1E0000
        mov es, bx                              ; CS:721D  8EC3
        push cx                                 ; CS:721F  51
        call gfx_thunk_digit_glyph              ; CS:7220  E8D59B
        pop cx                                  ; CS:7223  59
        pop ax                                  ; CS:7224  58
        cwd                                     ; CS:7225  99
        sub word ptr [g_blit_x], 8              ; CS:7226  832E040008
        loop loc_7211                           ; CS:722B  E2E4
        sub al, al                              ; CS:722D  2AC0
        call gfx_thunk_digit_glyph              ; CS:722F  E8C69B
        ret                                     ; CS:7232  C3

; -----------------------------------------------------------------------------
; shop_roster_copy / shop_roster_filter_sort  (CS:0x7233-0x7391)
; Copies per-world source roster from ss_shop_source_roster_tbl (SS:0x51AA)
; into ss_shop_filtered_roster (SS:0x408C), filters eligibility, sorts by price.
; Ref: docs/shop.md [PROVEN]
; -----------------------------------------------------------------------------
shop_roster_copy:
        cmp byte ptr [g_shop_entry_flag], 0     ; CS:7233  803E8C0300
        jz loc_724B                             ; CS:7238  7411
        mov bp, 51AAh                           ; CS:723A  BDAA51
        mov al, [g_world_num]                   ; CS:723D  A04200
        cbw                                     ; CS:7240  98
        dec ax                                  ; CS:7241  48
        shl ax, 1                               ; CS:7242  D1E0
        add bp, ax                              ; CS:7244  03E8
        mov si, [bp+0]                          ; CS:7246  8B7600
        jmp short loc_7262                      ; CS:7249  EB17
loc_724B:
        mov bp, 5078h                           ; CS:724B  BD7850
        mov al, [g_world_num]                   ; CS:724E  A04200
        dec al                                  ; CS:7251  FEC8
        shl al, 1                               ; CS:7253  D0E0
        add al, [g_guardian_phase]              ; CS:7255  02065D03
        cbw                                     ; CS:7259  98
        dec ax                                  ; CS:725A  48
        shl ax, 1                               ; CS:725B  D1E0
        add bp, ax                              ; CS:725D  03E8
        mov si, [bp+0]                          ; CS:725F  8B7600
loc_7262:
        mov di, 408Ch                           ; CS:7262  BF8C40
        mov cx, 1Eh                             ; CS:7265  B91E00
        push ds                                 ; CS:7268  1E
        mov ax, ss                              ; CS:7269  8CD0
        mov es, ax                              ; CS:726B  8EC0
        mov ds, ax                              ; CS:726D  8ED8
        rep movsw                               ; CS:726F  F3A5
        pop ds                                  ; CS:7271  1F
        call shop_roster_filter_sort            ; CS:7272  E80100
        ret                                     ; CS:7275  C3

shop_roster_filter_sort:
        mov si, 408Ch                           ; CS:7276  BE8C40
        mov di, 4050h                           ; CS:7279  BF5040
        mov cx, 1Eh                             ; CS:727C  B91E00
        mov ax, ss                              ; CS:727F  8CD0
        mov es, ax                              ; CS:7281  8EC0
        mov ax, 0FFFFh                          ; CS:7283  B8FFFF
        rep stosw                               ; CS:7286  F3AB
        mov di, 4050h                           ; CS:7288  BF5040
loc_728B:
        ss lodsw                                ; CS:728B  36AD
        or ax, ax                               ; CS:728D  0BC0
        js loc_72DA                             ; CS:728F  7849
        cmp ax, 0C0h                            ; CS:7291  3DC000
        jl loc_7299                             ; CS:7294  7C03
        jmp loc_73D3                            ; CS:7296  E93A01
loc_7299:
        mov cx, ax                              ; CS:7299  8BC8
        mov bp, 0EF78h                          ; CS:729B  BD78EF
        sub bx, bx                              ; CS:729E  2BDB
        mov dl, bl                              ; CS:72A0  8AD3
        or cx, cx                               ; CS:72A2  0BC9
        jz loc_72B1                             ; CS:72A4  740B
loc_72A6:
        inc bp                                  ; CS:72A6  45
        cmp bl, [ds:bp-1]                       ; CS:72A7  3E3A5EFF
        jnz loc_72AF                            ; CS:72AB  7502
        inc dl                                  ; CS:72AD  FEC2
loc_72AF:
        loop loc_72A6                           ; CS:72AF  E2F5
loc_72B1:
        mov bp, 319h                            ; CS:72B1  BD1903
        sub dh, dh                              ; CS:72B4  2AF6
        add bp, dx                              ; CS:72B6  03EA
        cmp byte ptr [ds:bp+0], 0               ; CS:72B8  3E807E0000
        jnz loc_72DA                            ; CS:72BD  751B
        call loc_731B                           ; CS:72BF  E85900
        jz loc_72DA                             ; CS:72C2  7416
        call loc_7336                           ; CS:72C4  E86F00
        jz loc_72DA                             ; CS:72C7  7411
        call shop_get_item_price                ; CS:72C9  E8C600
        cmp word ptr [g_money_hi], 0            ; CS:72CC  833E960100
        jg loc_72D9                             ; CS:72D1  7F06
        cmp dx, [g_money_lo]                    ; CS:72D3  3B169401
        ja loc_72DA                             ; CS:72D7  7701
loc_72D9:
        stosw                                   ; CS:72D9  AB
loc_72DA:
        cmp ax, 0FFFFh                          ; CS:72DA  3DFFFF
        jnz loc_728B                            ; CS:72DD  75AC
        stosw                                   ; CS:72DF  AB
        mov di, 408Ch                           ; CS:72E0  BF8C40
        mov si, 4050h                           ; CS:72E3  BE5040
        mov cx, 1Eh                             ; CS:72E6  B91E00
        mov byte ptr [g_shop_roster_cnt], 0     ; CS:72E9  C606180300
        mov ax, ss                              ; CS:72EE  8CD0
        mov es, ax                              ; CS:72F0  8EC0
loc_72F2:
        es movsw                                ; CS:72F2  26A5
        cmp word ptr [es:si-2], 0               ; CS:72F4  26837CFE00
        js loc_72FF                             ; CS:72F9  7804
        inc byte ptr [g_shop_roster_cnt]        ; CS:72FB  FE061803
loc_72FF:
        loop loc_72F2                           ; CS:72FF  E2F1
        mov word ptr [es:di], 0FFFFh            ; CS:7301  26C705FFFF
        cmp byte ptr [g_shop_roster_cnt], 0     ; CS:7306  803E180300
        jnz loc_7313                            ; CS:730B  7506
        mov byte ptr [g_ui_cursor], 11h         ; CS:730D  C606850311
        ret                                     ; CS:7312  C3
loc_7313:
        cmp byte ptr [g_shop_roster_cnt], 1     ; CS:7313  803E180301
        jg loc_7347                             ; CS:7318  7F2D
        ret                                     ; CS:731A  C3
loc_731B:
        mov dx, [0DD10h]                        ; CS:731B  8B1610DD
        and dx, [0DDA2h]                        ; CS:731F  2316A2DD
        and dx, [0DE34h]                        ; CS:7323  231634DE
        cmp dx, 0FFFFh                          ; CS:7327  83FAFF
        jz loc_732D                             ; CS:732A  7401
        ret                                     ; CS:732C  C3
loc_732D:
        cmp ax, 2                               ; CS:732D  3D0200
        jz loc_7335                             ; CS:7330  7403
        cmp ax, 3                               ; CS:7332  3D0300
loc_7335:
        ret                                     ; CS:7335  C3
loc_7336:
        cmp word ptr [g_tele_alt_flag], 0FFFFh  ; CS:7336  833E6801FF
        jz loc_733E                             ; CS:733B  7401
        ret                                     ; CS:733D  C3
loc_733E:
        cmp ax, 28h                             ; CS:733E  3D2800
        jz loc_7335                             ; CS:7341  74F2
        cmp ax, 29h                             ; CS:7343  3D2900
        ret                                     ; CS:7346  C3
loc_7347:
        mov si, 408Ch                           ; CS:7347  BE8C40
        mov cl, [g_shop_roster_cnt]             ; CS:734A  8A0E1803
        sub ch, ch                              ; CS:734E  2AED
        mov bx, cx                              ; CS:7350  8BD9
loc_7352:
        ss lodsw                                ; CS:7352  36AD
        push ax                                 ; CS:7354  50
        loop loc_7352                           ; CS:7355  E2FB
        mov cx, bx                              ; CS:7357  8BCB
        dec cx                                  ; CS:7359  49
        mov bp, cx                              ; CS:735A  8BE9
loc_735C:
        mov cx, bp                              ; CS:735C  8BCD
        mov ax, sp                              ; CS:735E  8BC4
        mov si, ax                              ; CS:7360  8BF0
loc_7362:
        push bx                                 ; CS:7362  53
        ss lodsw                                ; CS:7363  36AD
        call shop_get_item_price                ; CS:7365  E82A00
        mov bx, dx                              ; CS:7368  8BDA
        mov ax, [ss:si]                         ; CS:736A  368B04
        call shop_get_item_price                ; CS:736D  E82200
        cmp bx, dx                              ; CS:7370  3BDA
        jng loc_737F                            ; CS:7372  7E0B
        mov bx, [ss:si-2]                       ; CS:7374  368B5CFE
        mov [ss:si], bx                         ; CS:7378  36891C
        mov [ss:si-2], ax                       ; CS:737B  368944FE
loc_737F:
        pop bx                                  ; CS:737F  5B
        loop loc_7362                           ; CS:7380  E2E0
        dec bx                                  ; CS:7382  4B
        jns loc_735C                            ; CS:7383  79D7
        mov di, 408Ch                           ; CS:7385  BF8C40
        push ss                                 ; CS:7388  16
        pop es                                  ; CS:7389  07
        mov cx, bp                              ; CS:738A  8BCD
        inc cx                                  ; CS:738C  41
loc_738D:
        pop ax                                  ; CS:738D  58
        stosw                                   ; CS:738E  AB
        loop loc_738D                           ; CS:738F  E2FC
        ret                                     ; CS:7391  C3

; -----------------------------------------------------------------------------
; shop_get_item_price  (CS:0x7392-0x73EB)
; Returns price for consumable/key (id < 0xC0) or weapon (id >= 0xC0).
; Ref: docs/shop.md [PROVEN]
; -----------------------------------------------------------------------------
shop_get_item_price:
        cmp ax, 0C0h                            ; CS:7392  3DC000
        jnl loc_73B1                            ; CS:7395  7D1A
        push di                                 ; CS:7397  57
        push cx                                 ; CS:7398  51
        mov di, 2A4Eh                           ; CS:7399  BF4E2A
        mov cx, ax                              ; CS:739C  8BC8
        shl cx, 1                               ; CS:739E  D1E1
        add di, cx                              ; CS:73A0  03F9
        shl cx, 1                               ; CS:73A2  D1E1
        shl cx, 1                               ; CS:73A4  D1E1
        add di, cx                              ; CS:73A6  03F9
        mov dh, [di+6]                          ; CS:73A8  8A7506
        mov dl, [di+7]                          ; CS:73AB  8A5507
        pop cx                                  ; CS:73AE  59
        pop di                                  ; CS:73AF  5F
        ret                                     ; CS:73B0  C3
loc_73B1:
        push di                                 ; CS:73B1  57
        mov di, 0E2B6h                          ; CS:73B2  BFB6E2
        mov dx, ax                              ; CS:73B5  8BD0
        sub dx, 0C0h                            ; CS:73B7  81EAC000
        shl dx, 1                               ; CS:73BB  D1E2
        shl dx, 1                               ; CS:73BD  D1E2
        shl dx, 1                               ; CS:73BF  D1E2
        shl dx, 1                               ; CS:73C1  D1E2
        add di, dx                              ; CS:73C3  03FA
        shl dx, 1                               ; CS:73C5  D1E2
        shl dx, 1                               ; CS:73C7  D1E2
        add di, dx                              ; CS:73C9  03FA
        mov dh, [di+4Ah]                        ; CS:73CB  8A754A
        mov dl, [di+4Bh]                        ; CS:73CE  8A554B
        pop di                                  ; CS:73D1  5F
        ret                                     ; CS:73D2  C3
loc_73D3:
        call shop_get_item_price                ; CS:73D3  E8BCFF
        cmp word ptr [g_money_hi], 0            ; CS:73D6  833E960100
        jng loc_73E0                            ; CS:73DB  7E03
        jmp loc_72D9                            ; CS:73DD  E9F9FE
loc_73E0:
        cmp dx, [g_money_lo]                    ; CS:73E0  3B169401
        ja loc_73E9                             ; CS:73E4  7703
        jmp loc_72D9                            ; CS:73E6  E9F0FE
loc_73E9:
        jmp loc_72DA                            ; CS:73E9  E9EEFE

CODE    ENDS
        END
