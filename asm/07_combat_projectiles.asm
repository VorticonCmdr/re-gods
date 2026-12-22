; =============================================================================
; asm/07_combat_projectiles.asm
; GODS (DOS) — Respawn Tick, Damage-Tag Decode, Weapon Pickup/Swap/Fire,
;              Projectile Movers (Hunter/Time Bomb/Magic Axe), Starburst &
;              Occupancy-Grid Stamper
; Target: Borland TASM 2.0 (16-bit 8086 real mode, JUMPS /m)
; Source: game/GAME.EXE via analysis/disasm/cs_full.asm (linear = CS + 0x10000)
; =============================================================================
; RANGE: 0x8FEF-0xA90A

        .8086
        JUMPS
        INCLUDE include/driver_api.inc
        INCLUDE include/constants.inc
        INCLUDE include/structs.inc

CODE    SEGMENT PUBLIC 'CODE'
        ASSUME CS:CODE


sub_8FEF:
        call loc_904C                           ; CS:8FEF  E85A00
        mov si, 7964h                           ; CS:8FF2  BE6479
        mov di, 8314h                           ; CS:8FF5  BF1483
        push ds                                 ; CS:8FF8  1E
        pop es                                  ; CS:8FF9  07
        mov cx, 0C8h                            ; CS:8FFA  B9C800
        mov ax, 0FFFFh                          ; CS:8FFD  B8FFFF
loc_9000:
        cmp word ptr [si+4], 0                  ; CS:9000  837C0400
        jns loc_900E                            ; CS:9004  7908
        stosw                                   ; CS:9006  AB
        stosw                                   ; CS:9007  AB
        stosw                                   ; CS:9008  AB
        add si, 6                               ; CS:9009  83C606
        jmp short loc_9011                      ; CS:900C  EB03
loc_900E:
        movsw                                   ; CS:900E  A5
        movsw                                   ; CS:900F  A5
        movsw                                   ; CS:9010  A5
loc_9011:
        mov word ptr [di], 0                    ; CS:9011  C7050000
        inc di                                  ; CS:9015  47
        inc di                                  ; CS:9016  47
        loop loc_9000                           ; CS:9017  E2E7
        call obj_walk_110A                      ; CS:9019  E8EE80
        call obj_walk_1196                      ; CS:901C  E87781
        ret                                     ; CS:901F  C3
        CALL_GFX GFX_BUILD_SCROLL_PANEL_FULL    ; CS:9020  36FF1EC252  | SS:52C2h
        ret                                     ; CS:9025  C3

sub_9026:
        mov di, 0B6B8h                          ; CS:9026  BFB8B6
        sub ax, ax                              ; CS:9029  2BC0
        mov [di+4], ax                          ; CS:902B  894504
        mov [di+20h], ax                        ; CS:902E  894520
        mov [di+3Ch], ax                        ; CS:9031  89453C
        mov [di+58h], ax                        ; CS:9034  894558
        mov [di+74h], ax                        ; CS:9037  894574
        mov di, 0AEC0h                          ; CS:903A  BFC0AE
        mov cx, 0Ah                             ; CS:903D  B90A00
loc_9040:
        mov [di+6], ax                          ; CS:9040  894506
        add di, 20h                             ; CS:9043  83C720
        loop loc_9040                           ; CS:9046  E2F8
        call 80F7h                              ; CS:9048  E8ACF0
        ret                                     ; CS:904B  C3
loc_904C:
        mov si, 7964h                           ; CS:904C  BE6479
        mov di, 1666h                           ; CS:904F  BF6616
        mov ax, 0FFFFh                          ; CS:9052  B8FFFF
        mov cx, 80h                             ; CS:9055  B98000
        push ds                                 ; CS:9058  1E
        pop es                                  ; CS:9059  07
        rep stosw                               ; CS:905A  F3AB
        mov di, 2A4Eh                           ; CS:905C  BF4E2A
        mov cx, 0C8h                            ; CS:905F  B9C800
loc_9062:
        mov ax, [si+4]                          ; CS:9062  8B4404
        cmp ax, 0C0h                            ; CS:9065  3DC000
        jnl loc_9093                            ; CS:9068  7D29
        mov bl, 0Ah                             ; CS:906A  B30A
        mul bl                                  ; CS:906C  F6E3
        mov bx, ax                              ; CS:906E  8BD8
        cmp word ptr [bx+di+4], 3               ; CS:9070  83790403
        jnz loc_9093                            ; CS:9074  751D
        mov ax, [si]                            ; CS:9076  8B04
        mov bx, [si+2]                          ; CS:9078  8B5C02
        push si                                 ; CS:907B  56
        call lever_tbl_lookup                   ; CS:907C  E8DC80
        pop si                                  ; CS:907F  5E
        jns loc_9089                            ; CS:9080  7907
        mov word ptr [si+4], 0FFFFh             ; CS:9082  C74404FFFF
        jmp short loc_9093                      ; CS:9087  EB0A
loc_9089:
        call loc_90B6                           ; CS:9089  E82A00
        jnz loc_9099                            ; CS:908C  750B
        mov word ptr [si+4], 0FFFFh             ; CS:908E  C74404FFFF
loc_9093:
        add si, 6                               ; CS:9093  83C606
        loop loc_9062                           ; CS:9096  E2CA
        ret                                     ; CS:9098  C3
loc_9099:
        push di                                 ; CS:9099  57
        mov di, 1666h                           ; CS:909A  BF6616
        mov dl, 3Fh                             ; CS:909D  B23F
loc_909F:
        cmp word ptr [di], 0FFFFh               ; CS:909F  833DFF
        js loc_90AE                             ; CS:90A2  780A
        add di, 4                               ; CS:90A4  83C704
        dec dl                                  ; CS:90A7  FECA
        jns loc_909F                            ; CS:90A9  79F4
        pop di                                  ; CS:90AB  5F
        jmp short loc_9093                      ; CS:90AC  EBE5
loc_90AE:
        movsw                                   ; CS:90AE  A5
        movsw                                   ; CS:90AF  A5
        sub si, 4                               ; CS:90B0  83EE04
        pop di                                  ; CS:90B3  5F
        jmp short loc_9093                      ; CS:90B4  EBDD
loc_90B6:
        push di                                 ; CS:90B6  57
        mov di, 1666h                           ; CS:90B7  BF6616
        mov dl, 3Fh                             ; CS:90BA  B23F
        mov ax, [si]                            ; CS:90BC  8B04
        mov bx, [si+2]                          ; CS:90BE  8B5C02
loc_90C1:
        cmp ax, [di]                            ; CS:90C1  3B05
        jnz loc_90CA                            ; CS:90C3  7505
        cmp bx, [di+2]                          ; CS:90C5  3B5D02
        jz loc_90D1                             ; CS:90C8  7407
loc_90CA:
        add di, 4                               ; CS:90CA  83C704
        dec dl                                  ; CS:90CD  FECA
        jns loc_90C1                            ; CS:90CF  79F0
loc_90D1:
        pop di                                  ; CS:90D1  5F
        ret                                     ; CS:90D2  C3
        mov al, [g_world_num]                   ; CS:90D3  A04200
        dec al                                  ; CS:90D6  FEC8
        cbw                                     ; CS:90D8  98
        add ax, ax                              ; CS:90D9  03C0
        mov si, 0E626h                          ; CS:90DB  BE26E6
        add si, ax                              ; CS:90DE  03F0
        mov ax, [si]                            ; CS:90E0  8B04
        mov [1AAh], ax                          ; CS:90E2  A3AA01
        ret                                     ; CS:90E5  C3

sub_90E6:
        mov word ptr [7Ch], 8314h               ; CS:90E6  C7067C001483
        mov word ptr [7Eh], 2A4Eh               ; CS:90EC  C7067E004E2A
        mov bp, 52D2h                           ; CS:90F2  BDD252  | slot GFX_LOGIC_PARTITION
        call dword ptr [bp+0]                   ; CS:90F5  FF5E00
        ret                                     ; CS:90F8  C3
loc_90F9:
        push si                                 ; CS:90F9  56
        mov bp, bx                              ; CS:90FA  8BEB
        mov dx, ax                              ; CS:90FC  8BD0
        mov cl, 4                               ; CS:90FE  B104
        shl ax, cl                              ; CS:9100  D3E0
        mov di, 0E2B6h                          ; CS:9102  BFB6E2
        add di, ax                              ; CS:9105  03F8
        shl ax, 1                               ; CS:9107  D1E0
        shl ax, 1                               ; CS:9109  D1E0
        add di, ax                              ; CS:910B  03F8
        mov word ptr [di+4], 0                  ; CS:910D  C745040000
        mov ax, [di+6]                          ; CS:9112  8B4506
        mov [di+8], ax                          ; CS:9115  894508
        cmp word ptr [di+2], 3                  ; CS:9118  837D0203
        jnz loc_9123                            ; CS:911C  7505
        mov word ptr [di+2], 0                  ; CS:911E  C745020000
loc_9123:
        pop si                                  ; CS:9123  5E
        mov byte ptr [343h], 0FFh               ; CS:9124  C6064303FF
        cmp word ptr [g_tele_alt_flag], 0       ; CS:9129  833E680100
        jns loc_9146                            ; CS:912E  7916
        cmp word ptr [0DD10h], 8                ; CS:9130  833E10DD08
        jz loc_9146                             ; CS:9135  740F
        cmp word ptr [0DDA2h], 8                ; CS:9137  833EA2DD08
        jz loc_9146                             ; CS:913C  7408
        cmp word ptr [0DE34h], 8                ; CS:913E  833E34DE08
        jz loc_9146                             ; CS:9143  7401
        ret                                     ; CS:9145  C3
loc_9146:
        mov byte ptr [343h], 0                  ; CS:9146  C606430300
        ret                                     ; CS:914B  C3
        mov si, 0DD10h                          ; CS:914C  BE10DD
        mov word ptr [si], 0FFFFh               ; CS:914F  C704FFFF
        add si, 2                               ; CS:9153  83C602
        call loc_9177                           ; CS:9156  E81E00
        mov si, 0DDA2h                          ; CS:9159  BEA2DD
        mov word ptr [si], 0FFFFh               ; CS:915C  C704FFFF
        add si, 2                               ; CS:9160  83C602
        call loc_9177                           ; CS:9163  E81100
        mov si, 0DE34h                          ; CS:9166  BE34DE
        mov word ptr [si], 0FFFFh               ; CS:9169  C704FFFF
        add si, 2                               ; CS:916D  83C602
        call loc_9177                           ; CS:9170  E80400
        mov [343h], al                          ; CS:9173  A24303
        ret                                     ; CS:9176  C3
loc_9177:
        mov cx, 48h                             ; CS:9177  B94800
        mov bx, ax                              ; CS:917A  8BD8
        xor ax, ax                              ; CS:917C  33C0
loc_917E:
        mov [si], ax                            ; CS:917E  8904
        add si, 2                               ; CS:9180  83C602
        loop loc_917E                           ; CS:9183  E2F9
        mov ax, bx                              ; CS:9185  8BC3
        ret                                     ; CS:9187  C3

sub_9188:
        mov di, 438h                            ; CS:9188  BF3804
        push ss                                 ; CS:918B  16
        pop es                                  ; CS:918C  07
        mov cx, 64h                             ; CS:918D  B96400
        mov ax, 0FFFFh                          ; CS:9190  B8FFFF
        rep stosw                               ; CS:9193  F3AB
        ret                                     ; CS:9195  C3
        call loc_9200                           ; CS:9196  E86700
        sub cl, cl                              ; CS:9199  2AC9
        mov si, 40B0h                           ; CS:919B  BEB040
        mov di, 44B0h                           ; CS:919E  BFB044
        sub bx, bx                              ; CS:91A1  2BDB
        mov cx, 80h                             ; CS:91A3  B98000
        push ds                                 ; CS:91A6  1E
        mov bp, ss                              ; CS:91A7  8CD5
        mov ds, bp                              ; CS:91A9  8EDD
        mov es, bp                              ; CS:91AB  8EC5
        rep movsw                               ; CS:91AD  F3A5
        pop es                                  ; CS:91AF  07
        mov si, 40B0h                           ; CS:91B0  BEB040
        mov bp, 41B0h                           ; CS:91B3  BDB041
        mov di, 0AC50h                          ; CS:91B6  BF50AC
        mov cl, 20h                             ; CS:91B9  B120
        sub ch, ch                              ; CS:91BB  2AED
loc_91BD:
        mov al, ch                              ; CS:91BD  8AC5
        xor ah, ah                              ; CS:91BF  32E4
        shl ax, 1                               ; CS:91C1  D1E0
        shl ax, 1                               ; CS:91C3  D1E0
        shl ax, 1                               ; CS:91C5  D1E0
        shl ax, 1                               ; CS:91C7  D1E0
        shl ax, 1                               ; CS:91C9  D1E0
        push si                                 ; CS:91CB  56
        push bp                                 ; CS:91CC  55
        add si, ax                              ; CS:91CD  03F0
        add bp, ax                              ; CS:91CF  03E8
        mov ax, [si]                            ; CS:91D1  8B04
        xchg al, ah                             ; CS:91D3  86C4
        cwd                                     ; CS:91D5  99
        mov bx, 556h                            ; CS:91D6  BB5605
        idiv bx                                 ; CS:91D9  F7FB
        push ax                                 ; CS:91DB  50
        mov ax, [bp+0]                          ; CS:91DC  8B4600
        xchg al, ah                             ; CS:91DF  86C4
        cwd                                     ; CS:91E1  99
        mov bx, 400h                            ; CS:91E2  BB0004
        idiv bx                                 ; CS:91E5  F7FB
        pop bx                                  ; CS:91E7  5B
        pop bp                                  ; CS:91E8  5D
        pop si                                  ; CS:91E9  5E
        xchg ax, bx                             ; CS:91EA  93
        add ax, 9                               ; CS:91EB  050900
        add bx, 11h                             ; CS:91EE  83C311
        stosb                                   ; CS:91F1  AA
        mov al, bl                              ; CS:91F2  8AC3
        stosb                                   ; CS:91F4  AA
        inc ch                                  ; CS:91F5  FEC5
        dec cl                                  ; CS:91F7  FEC9
        jnz loc_91BD                            ; CS:91F9  75C2
        mov bp, es                              ; CS:91FB  8CC5
        mov ds, bp                              ; CS:91FD  8EDD
        ret                                     ; CS:91FF  C3
loc_9200:
        cmp byte ptr [3E3h], 0                  ; CS:9200  803EE30300
        jnz loc_921A                            ; CS:9205  7513
        mov dx, 0EAA1h                          ; CS:9207  BAA1EA
        mov cx, 500h                            ; CS:920A  B90005
        push ss                                 ; CS:920D  16
        pop es                                  ; CS:920E  07
        mov bx, 40B0h                           ; CS:920F  BBB040
        call 27D1h                              ; CS:9212  E8BC95
        mov byte ptr [3E3h], 1                  ; CS:9215  C606E30301
loc_921A:
        ret                                     ; CS:921A  C3

; -----------------------------------------------------------------------------
; sub_921B  (CS:0x921B-0x931F)
; Respawn / transition frame tick (also calls line-barrier rescan CS:0x767A,
; smoke_puff_tick CS:0x3CC7, and mirrors g_guardian_gate main-loop switches).
; Ref: docs/triggers-and-difficulty.md, docs/guardians.md [PROVEN]
; -----------------------------------------------------------------------------
sub_921B:
        call gfx_thunk_pal_blank                ; CS:921B  E86FA3
        call io_poll_input                      ; CS:921E  E8FC91
        not byte ptr [g_tick_flip]              ; CS:9221  F6166C03
        inc byte ptr [g_tick_toggle]            ; CS:9225  FE066D03
        cmp byte ptr [g_tick_toggle], 2         ; CS:9229  803E6D0302
        jl loc_9235                             ; CS:922E  7C05
        mov byte ptr [g_tick_toggle], 0         ; CS:9230  C6066D0300
loc_9235:
        test byte ptr [g_boss_flag_380], 1      ; CS:9235  F606800301
        jnz loc_9241                            ; CS:923A  7505
        mov byte ptr [351h], 0                  ; CS:923C  C606510300
loc_9241:
        mov ax, [g_hero_hp]                     ; CS:9241  A19201
        mov [1ACh], ax                          ; CS:9244  A3AC01
        call 0ACF6h                             ; CS:9247  E8AC1A
        call gfx_thunk_draw_tiles               ; CS:924A  E815A3
        call 4222h                              ; CS:924D  E8D2AF
        call smc_gate_7500                      ; CS:9250  E8ADE2
        cmp byte ptr [g_guardian_gate], 0       ; CS:9253  803E340000
        jz loc_9260                             ; CS:9258  7406
        mov si, [g_guardian_hook_ptr]           ; CS:925A  8B368602
        call si                                 ; CS:925E  FFD6
loc_9260:
        call smc_gate_767A                      ; CS:9260  E817E4
        cmp byte ptr [g_world_num], 2           ; CS:9263  803E420002
        jz loc_9271                             ; CS:9268  7407
        cmp byte ptr [g_guardian_gate], 1       ; CS:926A  803E340001
        jz loc_927D                             ; CS:926F  740C
loc_9271:
        call 1187h                              ; CS:9271  E8137F
        call destructible_update                ; CS:9274  E8BB81
        call 0BF80h                             ; CS:9277  E8062D
        call 132Dh                              ; CS:927A  E8B080
loc_927D:
        call projectiles_tick                   ; CS:927D  E8D501
        call loc_A4C1                           ; CS:9280  E83E12
        call 0C08Eh                             ; CS:9283  E8082E
        mov word ptr [1D2h], 8C54h              ; CS:9286  C706D201548C
        mov byte ptr [33Ch], 0FFh               ; CS:928C  C6063C03FF
        call smc_gate_AD88                      ; CS:9291  E8F41A
        cmp byte ptr [g_guardian_gate], 0       ; CS:9294  803E340000
        jnz loc_92AA                            ; CS:9299  750F
        call rock_pool_walker                   ; CS:929B  E8241F
        call smc_gate_B3CE                      ; CS:929E  E82D21
        call smc_gate_B4E7                      ; CS:92A1  E84322
        call 1280h                              ; CS:92A4  E8D97F
        call smoke_puff_tick                    ; CS:92A7  E81DAA
loc_92AA:
        mov ax, [g_cam_x]                       ; CS:92AA  A10A00
        mov [g_hero_cam_snap_x], ax             ; CS:92AD  A3AE01
        mov ax, [g_cam_y]                       ; CS:92B0  A10C00
        mov [g_hero_cam_snap_y], ax             ; CS:92B3  A3B001
        call player_state_machine               ; CS:92B6  E8DAB6
        call 0A931h                             ; CS:92B9  E87516
        cmp byte ptr [g_guardian_gate], 0       ; CS:92BC  803E340000
        jnz loc_92E6                            ; CS:92C1  7523
        call smc_gate_835C                      ; CS:92C3  E896F0
        call 402Bh                              ; CS:92C6  E862AD
        call smc_gate_8687                      ; CS:92C9  E8BBF3
        call smc_gate_ED15                      ; CS:92CC  E8465A
        call smc_gate_071D                      ; CS:92CF  E84B74
        call smc_gate_DF39                      ; CS:92D2  E8644C
        call 0B0EFh                             ; CS:92D5  E8171E
        call smc_gate_8B56                      ; CS:92D8  E87BF8
        call 0B987h                             ; CS:92DB  E8A926
        call smc_gate_7F5C                      ; CS:92DE  E87BEC
        call 810Dh                              ; CS:92E1  E829EE
        jmp short loc_92F2                      ; CS:92E4  EB0C
loc_92E6:
        mov si, [g_loop_state_word]             ; CS:92E6  8B368402
        call si                                 ; CS:92EA  FFD6
        call smc_gate_D211                      ; CS:92EC  E8223F
        call smc_gate_DA62                      ; CS:92EF  E87047
loc_92F2:
        call smc_gate_D557                      ; CS:92F2  E86242
        call 1F73h                              ; CS:92F5  E87B8C
        call 0C149h                             ; CS:92F8  E84E2E
        call 205Eh                              ; CS:92FB  E8608D
        call 0DC37h                             ; CS:92FE  E83649
        call inv_panel_draw                     ; CS:9301  E8568C
        call 1E1Ah                              ; CS:9304  E8138B
        call health_bar_chase                   ; CS:9307  E8F57A
        call hud_draw_health_bar                ; CS:930A  E86A7B
        call hud_draw_lives                     ; CS:930D  E8A177
        call hud_check_money_dirty              ; CS:9310  E80E78
        call hud_draw_money                     ; CS:9313  E82A78
        call hud_draw_score                     ; CS:9316  E8A678
        call 2274h                              ; CS:9319  E8588F
        call 0F4Dh                              ; CS:931C  E82E7C
        ret                                     ; CS:931F  C3

; -----------------------------------------------------------------------------
; proj_decode_damage_tag  (CS:0x9320-0x9454)
; Decodes a weapon occupancy-grid hit tag and writes raw damage to
; g_weapon_raw_dmg (DS:0x01EA).
; Ref: docs/combat-and-projectiles.md [PROVEN]
; -----------------------------------------------------------------------------
proj_decode_damage_tag:
        push di                                 ; CS:9320  57
        mov bp, si                              ; CS:9321  8BEE
        mov al, [si]                            ; CS:9323  8A04
        cbw                                     ; CS:9325  98
        or ax, ax                               ; CS:9326  0BC0
        js loc_938B                             ; CS:9328  7861
        mov si, 0DD10h                          ; CS:932A  BE10DD
        cmp al, 9                               ; CS:932D  3C09
        jng loc_933F                            ; CS:932F  7E0E
        mov si, 0DDA2h                          ; CS:9331  BEA2DD
        sub al, 9                               ; CS:9334  2C09
        cmp al, 9                               ; CS:9336  3C09
        jng loc_933F                            ; CS:9338  7E05
        mov si, 0DE34h                          ; CS:933A  BE34DE
        sub al, 9                               ; CS:933D  2C09
loc_933F:
        dec al                                  ; CS:933F  FEC8
        shl ax, 1                               ; CS:9341  D1E0
        shl ax, 1                               ; CS:9343  D1E0
        shl ax, 1                               ; CS:9345  D1E0
        mov bx, [si]                            ; CS:9347  8B1C
        add si, ax                              ; CS:9349  03F0
        mov di, 0E2B6h                          ; CS:934B  BFB6E2
        shl bx, 1                               ; CS:934E  D1E3
        shl bx, 1                               ; CS:9350  D1E3
        shl bx, 1                               ; CS:9352  D1E3
        shl bx, 1                               ; CS:9354  D1E3
        add di, bx                              ; CS:9356  03FB
        shl bx, 1                               ; CS:9358  D1E3
        shl bx, 1                               ; CS:935A  D1E3
        add di, bx                              ; CS:935C  03FB
        mov ax, [di+8]                          ; CS:935E  8B4508
        mov [g_weapon_raw_dmg], ax              ; CS:9361  A3EA01
        mov ax, [198h]                          ; CS:9364  A19801
        sub ax, [1BAh]                          ; CS:9367  2B06BA01
        jg loc_9399                             ; CS:936B  7F2C
loc_936D:
        cmp byte ptr [g_guardian_gate], 0       ; CS:936D  803E340000
        jz loc_937C                             ; CS:9372  7408
        push ax                                 ; CS:9374  50
        mov ax, 21Dh                            ; CS:9375  B81D02
        call snd_play_sfx_thunk                 ; CS:9378  E84F8F
        pop ax                                  ; CS:937B  58
loc_937C:
        cmp byte ptr [di+49h], 0                ; CS:937C  807D4900
        jz loc_9387                             ; CS:9380  7405
        mov word ptr [si+2], 0                  ; CS:9382  C744020000
loc_9387:
        sub ax, ax                              ; CS:9387  2BC0
        pop di                                  ; CS:9389  5F
        ret                                     ; CS:938A  C3
loc_938B:
        inc ax                                  ; CS:938B  40
        js loc_93A5                             ; CS:938C  7817
        mov ax, [210h]                          ; CS:938E  A11002
        mov [g_weapon_raw_dmg], ax              ; CS:9391  A3EA01
        mov ax, 1                               ; CS:9394  B80100
        pop di                                  ; CS:9397  5F
        ret                                     ; CS:9398  C3
loc_9399:
        sar ax, 1                               ; CS:9399  D1F8
        sar ax, 1                               ; CS:939B  D1F8
        sar ax, 1                               ; CS:939D  D1F8
        add [g_weapon_raw_dmg], ax              ; CS:939F  0106EA01
        jmp short loc_936D                      ; CS:93A3  EBC8
loc_93A5:
        inc ax                                  ; CS:93A5  40
        js loc_93BF                             ; CS:93A6  7817
        mov word ptr [g_weapon_raw_dmg], 2710h  ; CS:93A8  C706EA011027
        sub ax, ax                              ; CS:93AE  2BC0
        cmp byte ptr [g_guardian_gate], 0       ; CS:93B0  803E340000
        jz loc_93BD                             ; CS:93B5  7406
        mov word ptr [g_weapon_raw_dmg], 0      ; CS:93B7  C706EA010000
loc_93BD:
        pop di                                  ; CS:93BD  5F
        ret                                     ; CS:93BE  C3
loc_93BF:
        inc ax                                  ; CS:93BF  40
        js loc_93CC                             ; CS:93C0  780A
        mov word ptr [g_weapon_raw_dmg], 0      ; CS:93C2  C706EA010000
        sub ax, ax                              ; CS:93C8  2BC0
        pop di                                  ; CS:93CA  5F
        ret                                     ; CS:93CB  C3
loc_93CC:
        cmp byte ptr [g_guardian_gate], 0       ; CS:93CC  803E340000
        jz loc_93DD                             ; CS:93D1  740A
        mov word ptr [g_weapon_raw_dmg], 32h    ; CS:93D3  C706EA013200
        pop di                                  ; CS:93D9  5F
        sub al, al                              ; CS:93DA  2AC0
        ret                                     ; CS:93DC  C3
loc_93DD:
        mov word ptr [g_weapon_raw_dmg], 2710h  ; CS:93DD  C706EA011027
        mov ax, 0                               ; CS:93E3  B80000
        pop di                                  ; CS:93E6  5F
        push ax                                 ; CS:93E7  50
        push bx                                 ; CS:93E8  53
        push cx                                 ; CS:93E9  51
        push dx                                 ; CS:93EA  52
        push bp                                 ; CS:93EB  55
        push si                                 ; CS:93EC  56
        push di                                 ; CS:93ED  57
        push es                                 ; CS:93EE  06
        push ds                                 ; CS:93EF  1E
        mov ax, bp                              ; CS:93F0  8BC5
        sub ax, 16CAh                           ; CS:93F2  2DCA16
        js loc_941A                             ; CS:93F5  7823
        mov bl, 30h                             ; CS:93F7  B330
        div bl                                  ; CS:93F9  F6F3
        mov bl, al                              ; CS:93FB  8AD8
        mov al, ah                              ; CS:93FD  8AC4
        xor bh, bh                              ; CS:93FF  32FF
        xor ah, ah                              ; CS:9401  32E4
        shl ax, 1                               ; CS:9403  D1E0
        shl ax, 1                               ; CS:9405  D1E0
        shl ax, 1                               ; CS:9407  D1E0
        shl bx, 1                               ; CS:9409  D1E3
        shl bx, 1                               ; CS:940B  D1E3
        shl bx, 1                               ; CS:940D  D1E3
        add ax, [g_cam_x]                       ; CS:940F  03060A00
        add bx, [g_cam_y]                       ; CS:9413  031E0C00
        call starburst_potion_launch            ; CS:9417  E84710
loc_941A:
        pop ds                                  ; CS:941A  1F
        pop es                                  ; CS:941B  07
        pop di                                  ; CS:941C  5F
        pop si                                  ; CS:941D  5E
        pop bp                                  ; CS:941E  5D
        pop dx                                  ; CS:941F  5A
        pop cx                                  ; CS:9420  59
        pop bx                                  ; CS:9421  5B
        pop ax                                  ; CS:9422  58
        sub al, al                              ; CS:9423  2AC0
        ret                                     ; CS:9425  C3
        mov si, 0DD10h                          ; CS:9426  BE10DD
        call loc_9439                           ; CS:9429  E80D00
        mov si, 0DDA2h                          ; CS:942C  BEA2DD
        call loc_9439                           ; CS:942F  E80700
        mov si, 0DE34h                          ; CS:9432  BE34DE
        call loc_9439                           ; CS:9435  E80100
        ret                                     ; CS:9438  C3
loc_9439:
        lodsw                                   ; CS:9439  AD
        or ax, ax                               ; CS:943A  0BC0
        js loc_9454                             ; CS:943C  7816
        mov si, 0E2B6h                          ; CS:943E  BEB6E2
        shl ax, 1                               ; CS:9441  D1E0
        shl ax, 1                               ; CS:9443  D1E0
        shl ax, 1                               ; CS:9445  D1E0
        shl ax, 1                               ; CS:9447  D1E0
        add si, ax                              ; CS:9449  03F0
        shl ax, 1                               ; CS:944B  D1E0
        shl ax, 1                               ; CS:944D  D1E0
        add si, ax                              ; CS:944F  03F0
        inc word ptr [si+8]                     ; CS:9451  FF4408
loc_9454:
        ret                                     ; CS:9454  C3

; -----------------------------------------------------------------------------
; projectiles_tick  (CS:0x9455-0x94A6)
; Per-tick player projectile stepper and occupancy-grid update driver.
; Ref: docs/combat-and-projectiles.md [PROVEN]
; -----------------------------------------------------------------------------
projectiles_tick:
        mov di, 0DD10h                          ; CS:9455  BF10DD
        mov byte ptr [33Fh], 0                  ; CS:9458  C6063F0300
        call loc_9477                           ; CS:945D  E81700
        mov di, 0DDA2h                          ; CS:9460  BFA2DD
        mov byte ptr [33Fh], 1                  ; CS:9463  C6063F0301
        call loc_9477                           ; CS:9468  E80C00
        mov di, 0DE34h                          ; CS:946B  BF34DE
        mov byte ptr [33Fh], 2                  ; CS:946E  C6063F0302
        call loc_9477                           ; CS:9473  E80100
        ret                                     ; CS:9476  C3
loc_9477:
        cmp word ptr [di], 0                    ; CS:9477  833D00
        jns loc_947D                            ; CS:947A  7901
        ret                                     ; CS:947C  C3
loc_947D:
        mov si, 0E2B6h                          ; CS:947D  BEB6E2
        mov ax, [di]                            ; CS:9480  8B05
        shl ax, 1                               ; CS:9482  D1E0
        shl ax, 1                               ; CS:9484  D1E0
        shl ax, 1                               ; CS:9486  D1E0
        shl ax, 1                               ; CS:9488  D1E0
        add si, ax                              ; CS:948A  03F0
        shl ax, 1                               ; CS:948C  D1E0
        shl ax, 1                               ; CS:948E  D1E0
        add si, ax                              ; CS:9490  03F0
        add di, 2                               ; CS:9492  83C702
        xor ah, ah                              ; CS:9495  32E4
        mov al, [si+1Ah]                        ; CS:9497  8A441A
        shl al, 1                               ; CS:949A  D0E0
        push si                                 ; CS:949C  56
        mov si, 0D8ACh                          ; CS:949D  BEACD8
        add si, ax                              ; CS:94A0  03F0
        mov ax, [si]                            ; CS:94A2  8B04
        pop si                                  ; CS:94A4  5E
        jmp ax                                  ; CS:94A5  FFE0

; -----------------------------------------------------------------------------
; weapon_pickup_or_add / weapon_swap_slot  (CS:0x94A7-0x95C9)
; Arms/upgrades hero weapon slots (DS:0xDD10 / DS:0xDDA2 / DS:0xDE34).
; Ref: docs/combat-and-projectiles.md, docs/shop.md [PROVEN]
; -----------------------------------------------------------------------------
weapon_pickup_or_add:
        push cx                                 ; CS:94A7  51
        cmp bx, [0DD10h]                        ; CS:94A8  3B1E10DD
        jz loc_94D9                             ; CS:94AC  742B
        cmp bx, [0DDA2h]                        ; CS:94AE  3B1EA2DD
        jz loc_94D9                             ; CS:94B2  7425
        cmp bx, [0DE34h]                        ; CS:94B4  3B1E34DE
        jz loc_94D9                             ; CS:94B8  741F
        call weapon_swap_slot                   ; CS:94BA  E88100
        mov [si], dx                            ; CS:94BD  8914
        add si, 2                               ; CS:94BF  83C602
        push si                                 ; CS:94C2  56
        mov ax, dx                              ; CS:94C3  8BC2
        call loc_90F9                           ; CS:94C5  E831FC
        push di                                 ; CS:94C8  57
        call 474Ch                              ; CS:94C9  E880B2
        pop di                                  ; CS:94CC  5F
        pop si                                  ; CS:94CD  5E
        call loc_9177                           ; CS:94CE  E8A6FC
        call loc_94F5                           ; CS:94D1  E82100
        call 0C35Eh                             ; CS:94D4  E8872E
        pop cx                                  ; CS:94D7  59
        ret                                     ; CS:94D8  C3
loc_94D9:
        mov di, 0E2B6h                          ; CS:94D9  BFB6E2
        mov cl, 4                               ; CS:94DC  B104
        shl bx, cl                              ; CS:94DE  D3E3
        add di, bx                              ; CS:94E0  03FB
        shl bx, 1                               ; CS:94E2  D1E3
        shl bx, 1                               ; CS:94E4  D1E3
        add di, bx                              ; CS:94E6  03FB
        inc word ptr [di+8]                     ; CS:94E8  FF4508
        push di                                 ; CS:94EB  57
        call 474Ch                              ; CS:94EC  E85DB2
        pop di                                  ; CS:94EF  5F
        call loc_94F5                           ; CS:94F0  E80200
        pop cx                                  ; CS:94F3  59
        ret                                     ; CS:94F4  C3
loc_94F5:
        mov word ptr [1BAh], 0                  ; CS:94F5  C706BA010000
        mov ax, [0DD10h]                        ; CS:94FB  A110DD
        call loc_950E                           ; CS:94FE  E80D00
        mov ax, [0DDA2h]                        ; CS:9501  A1A2DD
        call loc_950E                           ; CS:9504  E80700
        mov ax, [0DE34h]                        ; CS:9507  A134DE
        call loc_950E                           ; CS:950A  E80100
        ret                                     ; CS:950D  C3
loc_950E:
        mov di, 0E2B6h                          ; CS:950E  BFB6E2
        mov cl, 4                               ; CS:9511  B104
        shl ax, cl                              ; CS:9513  D3E0
        js loc_953D                             ; CS:9515  7826
        add di, ax                              ; CS:9517  03F8
        shl ax, 1                               ; CS:9519  D1E0
        shl ax, 1                               ; CS:951B  D1E0
        add di, ax                              ; CS:951D  03F8
        mov ax, [di+6]                          ; CS:951F  8B4506
        mov bx, [di+8]                          ; CS:9522  8B5D08
        add [1BAh], ax                          ; CS:9525  0106BA01
        sub bx, ax                              ; CS:9529  2BD8
        jz loc_953D                             ; CS:952B  7410
        add [1BAh], ax                          ; CS:952D  0106BA01
        dec bx                                  ; CS:9531  4B
        jz loc_953D                             ; CS:9532  7409
        add [1BAh], ax                          ; CS:9534  0106BA01
        dec bx                                  ; CS:9538  4B
        add [1BAh], bx                          ; CS:9539  011EBA01
loc_953D:
        ret                                     ; CS:953D  C3

weapon_swap_slot:
        mov dx, bx                              ; CS:953E  8BD3
        mov cl, 4                               ; CS:9540  B104
        shl bx, cl                              ; CS:9542  D3E3
        mov di, 0E2B6h                          ; CS:9544  BFB6E2
        add di, bx                              ; CS:9547  03FB
        shl bx, 1                               ; CS:9549  D1E3
        shl bx, 1                               ; CS:954B  D1E3
        add di, bx                              ; CS:954D  03FB
        cmp dx, 2                               ; CS:954F  83FA02
        jz loc_95A8                             ; CS:9552  7454
        cmp word ptr [di], 0                    ; CS:9554  833D00
        jz loc_95A2                             ; CS:9557  7449
        cmp word ptr [0DDA2h], 0                ; CS:9559  833EA2DD00
        js loc_959A                             ; CS:955E  783A
        cmp word ptr [0DE34h], 0                ; CS:9560  833E34DE00
        jns loc_956F                            ; CS:9565  7908
loc_9567:
        mov si, 0DE34h                          ; CS:9567  BE34DE
        mov bx, 2                               ; CS:956A  BB0200
        jmp short loc_95A7                      ; CS:956D  EB38
loc_956F:
        mov bx, [0DDA2h]                        ; CS:956F  8B1EA2DD
        shl bx, cl                              ; CS:9573  D3E3
        mov di, 0E2B6h                          ; CS:9575  BFB6E2
        add di, bx                              ; CS:9578  03FB
        shl bx, 1                               ; CS:957A  D1E3
        shl bx, 1                               ; CS:957C  D1E3
        add di, bx                              ; CS:957E  03FB
        mov bx, [di+8]                          ; CS:9580  8B5D08
        mov ax, [0DE34h]                        ; CS:9583  A134DE
        shl ax, cl                              ; CS:9586  D3E0
        mov di, 0E2B6h                          ; CS:9588  BFB6E2
        add di, ax                              ; CS:958B  03F8
        shl ax, 1                               ; CS:958D  D1E0
        shl ax, 1                               ; CS:958F  D1E0
        add di, ax                              ; CS:9591  03F8
        cmp bx, [di+8]                          ; CS:9593  3B5D08
        jl loc_959A                             ; CS:9596  7C02
        jmp short loc_9567                      ; CS:9598  EBCD
loc_959A:
        mov si, 0DDA2h                          ; CS:959A  BEA2DD
        mov bx, 1                               ; CS:959D  BB0100
        jmp short loc_95A7                      ; CS:95A0  EB05
loc_95A2:
        mov si, 0DD10h                          ; CS:95A2  BE10DD
        xor bx, bx                              ; CS:95A5  33DB
loc_95A7:
        ret                                     ; CS:95A7  C3
loc_95A8:
        mov si, 0DE34h                          ; CS:95A8  BE34DE
        mov bx, 2                               ; CS:95AB  BB0200
        mov byte ptr [340h], 12h                ; CS:95AE  C606400312
        jmp short loc_95A7                      ; CS:95B3  EBF2
        mov si, 3612h                           ; CS:95B5  BE1236
        call loc_95BC                           ; CS:95B8  E80100
        ret                                     ; CS:95BB  C3
loc_95BC:
        mov di, 0DF0Eh                          ; CS:95BC  BF0EDF
        push ds                                 ; CS:95BF  1E
        pop es                                  ; CS:95C0  07
        mov cx, 0Ch                             ; CS:95C1  B90C00
loc_95C4:
        ss lodsw                                ; CS:95C4  36AD
        stosw                                   ; CS:95C6  AB
        loop loc_95C4                           ; CS:95C7  E2FB
        ret                                     ; CS:95C9  C3

; -----------------------------------------------------------------------------
; player_fire_weapon_r / _l / _up  (CS:0x95CA-0x9E35)
; Semi-automatic weapon fire handlers for right, left, and upward volleys.
; Ref: docs/combat-and-projectiles.md [PROVEN]
; -----------------------------------------------------------------------------
player_fire_weapon_r:
        push cx                                 ; CS:95CA  51
        cmp byte ptr [351h], 0                  ; CS:95CB  803E510300
        jz loc_95D5                             ; CS:95D0  7403
        jmp loc_971F                            ; CS:95D2  E94A01
loc_95D5:
        mov byte ptr [351h], 1                  ; CS:95D5  C606510301
        mov byte ptr [33Eh], 0                  ; CS:95DA  C6063E0300
        mov di, 0DD12h                          ; CS:95DF  BF12DD
        mov word ptr [1BCh], 0                  ; CS:95E2  C706BC010000
        mov cx, 1                               ; CS:95E8  B90100
        mov dx, cx                              ; CS:95EB  8BD1
        cmp word ptr [di-2], 0                  ; CS:95ED  837DFE00
        js loc_9645                             ; CS:95F1  7852
        mov bx, [di-2]                          ; CS:95F3  8B5DFE
        shl bx, 1                               ; CS:95F6  D1E3
        shl bx, 1                               ; CS:95F8  D1E3
        shl bx, 1                               ; CS:95FA  D1E3
        shl bx, 1                               ; CS:95FC  D1E3
        mov bp, bx                              ; CS:95FE  8BEB
        shl bx, 1                               ; CS:9600  D1E3
        shl bx, 1                               ; CS:9602  D1E3
        add bx, bp                              ; CS:9604  03DD
        mov si, 0E2B6h                          ; CS:9606  BEB6E2
        mov bx, [bx+si+0Ah]                     ; CS:9609  8B580A
        mov bp, bx                              ; CS:960C  8BEB
        call loc_9724                           ; CS:960E  E81301
        jz loc_9631                             ; CS:9611  741E
        dec bx                                  ; CS:9613  4B
        jz loc_9645                             ; CS:9614  742F
        add di, 18h                             ; CS:9616  83C718
        add dx, 3                               ; CS:9619  83C203
        call loc_9724                           ; CS:961C  E80501
        jz loc_9631                             ; CS:961F  7410
        dec bx                                  ; CS:9621  4B
        jz loc_9645                             ; CS:9622  7421
        add di, 18h                             ; CS:9624  83C718
        add dx, 3                               ; CS:9627  83C203
        call loc_9724                           ; CS:962A  E8F700
        jz loc_9631                             ; CS:962D  7402
        jmp short loc_9645                      ; CS:962F  EB14
loc_9631:
        mov [1BCh], di                          ; CS:9631  893EBC01
        mov [1C2h], dx                          ; CS:9635  8916C201
        xor cx, cx                              ; CS:9639  33C9
        cmp bp, 1                               ; CS:963B  83FD01
        jnz loc_9645                            ; CS:963E  7505
        mov byte ptr [33Eh], 1                  ; CS:9640  C6063E0301
loc_9645:
        mov di, 0DDA4h                          ; CS:9645  BFA4DD
        mov word ptr [1BEh], 0                  ; CS:9648  C706BE010000
        cmp word ptr [di-2], 0                  ; CS:964E  837DFE00
        js loc_96B0                             ; CS:9652  785C
        mov bx, [di-2]                          ; CS:9654  8B5DFE
        shl bx, 1                               ; CS:9657  D1E3
        shl bx, 1                               ; CS:9659  D1E3
        shl bx, 1                               ; CS:965B  D1E3
        shl bx, 1                               ; CS:965D  D1E3
        mov bp, bx                              ; CS:965F  8BEB
        shl bx, 1                               ; CS:9661  D1E3
        shl bx, 1                               ; CS:9663  D1E3
        add bx, bp                              ; CS:9665  03DD
        mov si, 0E2B6h                          ; CS:9667  BEB6E2
        mov bx, [bx+si+0Ah]                     ; CS:966A  8B580A
        mov bp, bx                              ; CS:966D  8BEB
        cmp bx, 0                               ; CS:966F  83FB00
        js loc_96B0                             ; CS:9672  783C
        mov dx, 0Ah                             ; CS:9674  BA0A00
        call loc_9724                           ; CS:9677  E8AA00
        jz loc_969A                             ; CS:967A  741E
        dec bx                                  ; CS:967C  4B
        jz loc_96B0                             ; CS:967D  7431
        add di, 18h                             ; CS:967F  83C718
        add dx, 3                               ; CS:9682  83C203
        call loc_9724                           ; CS:9685  E89C00
        jz loc_969A                             ; CS:9688  7410
        dec bx                                  ; CS:968A  4B
        jz loc_96B0                             ; CS:968B  7423
        add di, 18h                             ; CS:968D  83C718
        add dx, 3                               ; CS:9690  83C203
        call loc_9724                           ; CS:9693  E88E00
        jz loc_969A                             ; CS:9696  7402
        jmp short loc_96B0                      ; CS:9698  EB16
loc_969A:
        cmp bp, 1                               ; CS:969A  83FD01
        jnz loc_96A6                            ; CS:969D  7507
        cmp byte ptr [33Eh], 0                  ; CS:969F  803E3E0300
        jnz loc_96B0                            ; CS:96A4  750A
loc_96A6:
        mov [1BEh], di                          ; CS:96A6  893EBE01
        mov [1C4h], dx                          ; CS:96AA  8916C401
        xor cx, cx                              ; CS:96AE  33C9
loc_96B0:
        mov di, 0DE36h                          ; CS:96B0  BF36DE
        mov word ptr [1C0h], 0                  ; CS:96B3  C706C0010000
        cmp word ptr [di-2], 0                  ; CS:96B9  837DFE00
        js loc_971B                             ; CS:96BD  785C
        mov bx, [di-2]                          ; CS:96BF  8B5DFE
        shl bx, 1                               ; CS:96C2  D1E3
        shl bx, 1                               ; CS:96C4  D1E3
        shl bx, 1                               ; CS:96C6  D1E3
        shl bx, 1                               ; CS:96C8  D1E3
        mov bp, bx                              ; CS:96CA  8BEB
        shl bx, 1                               ; CS:96CC  D1E3
        shl bx, 1                               ; CS:96CE  D1E3
        add bx, bp                              ; CS:96D0  03DD
        mov si, 0E2B6h                          ; CS:96D2  BEB6E2
        mov bx, [bx+si+0Ah]                     ; CS:96D5  8B580A
        mov bp, bx                              ; CS:96D8  8BEB
        cmp bx, 0                               ; CS:96DA  83FB00
        js loc_971B                             ; CS:96DD  783C
        mov dx, 13h                             ; CS:96DF  BA1300
        call loc_9724                           ; CS:96E2  E83F00
        jz loc_9705                             ; CS:96E5  741E
        dec bx                                  ; CS:96E7  4B
        jz loc_971B                             ; CS:96E8  7431
        add di, 18h                             ; CS:96EA  83C718
        add dx, 3                               ; CS:96ED  83C203
        call loc_9724                           ; CS:96F0  E83100
        jz loc_9705                             ; CS:96F3  7410
        dec bx                                  ; CS:96F5  4B
        jz loc_971B                             ; CS:96F6  7423
        add di, 18h                             ; CS:96F8  83C718
        add dx, 3                               ; CS:96FB  83C203
        call loc_9724                           ; CS:96FE  E82300
        jz loc_9705                             ; CS:9701  7402
        jmp short loc_971B                      ; CS:9703  EB16
loc_9705:
        cmp bp, 1                               ; CS:9705  83FD01
        jnz loc_9711                            ; CS:9708  7507
        cmp byte ptr [33Eh], 0                  ; CS:970A  803E3E0300
        jnz loc_971B                            ; CS:970F  750A
loc_9711:
        mov [1C0h], di                          ; CS:9711  893EC001
        mov [1C6h], dx                          ; CS:9715  8916C601
        xor cx, cx                              ; CS:9719  33C9
loc_971B:
        mov ax, cx                              ; CS:971B  8BC1
        pop cx                                  ; CS:971D  59
        ret                                     ; CS:971E  C3
loc_971F:
        mov ax, 1                               ; CS:971F  B80100
        pop cx                                  ; CS:9722  59
        ret                                     ; CS:9723  C3
loc_9724:
        cmp word ptr [di], 0                    ; CS:9724  833D00
        jnz loc_9733                            ; CS:9727  750A
        cmp word ptr [di+8], 0                  ; CS:9729  837D0800
        jnz loc_9733                            ; CS:972D  7504
        cmp word ptr [di+10h], 0                ; CS:972F  837D1000
loc_9733:
        ret                                     ; CS:9733  C3

player_fire_weapon_l:
        cmp word ptr [1BCh], 0                  ; CS:9734  833EBC0100
        jz loc_9767                             ; CS:9739  742C
        mov di, [1BCh]                          ; CS:973B  8B3EBC01
        mov dx, [1C2h]                          ; CS:973F  8B16C201
        mov si, 0DD10h                          ; CS:9743  BE10DD
        mov ax, [g_hero_x]                      ; CS:9746  A17A01
        mov bx, [g_hero_y]                      ; CS:9749  8B1E7C01
        add bx, 18h                             ; CS:974D  83C318
        cmp byte ptr [33Dh], 0                  ; CS:9750  803E3D0300
        jnz loc_9764                            ; CS:9755  750D
        mov ax, [g_tele_alt_x]                  ; CS:9757  A16A01
        mov bx, [g_tele_alt_y]                  ; CS:975A  8B1E6C01
        add ax, 8                               ; CS:975E  050800
        add bx, 10h                             ; CS:9761  83C310
loc_9764:
        call loc_985F                           ; CS:9764  E8F800
loc_9767:
        cmp word ptr [1BEh], 0                  ; CS:9767  833EBE0100
        jz loc_979A                             ; CS:976C  742C
        mov di, [1BEh]                          ; CS:976E  8B3EBE01
        mov dx, [1C4h]                          ; CS:9772  8B16C401
        mov si, 0DDA2h                          ; CS:9776  BEA2DD
        mov ax, [g_hero_x]                      ; CS:9779  A17A01
        mov bx, [g_hero_y]                      ; CS:977C  8B1E7C01
        add bx, 18h                             ; CS:9780  83C318
        cmp byte ptr [33Dh], 1                  ; CS:9783  803E3D0301
        jnz loc_9797                            ; CS:9788  750D
        mov ax, [g_tele_alt_x]                  ; CS:978A  A16A01
        mov bx, [g_tele_alt_y]                  ; CS:978D  8B1E6C01
        add ax, 8                               ; CS:9791  050800
        add bx, 10h                             ; CS:9794  83C310
loc_9797:
        call loc_985F                           ; CS:9797  E8C500
loc_979A:
        cmp word ptr [1C0h], 0                  ; CS:979A  833EC00100
        jz loc_97CD                             ; CS:979F  742C
        mov di, [1C0h]                          ; CS:97A1  8B3EC001
        mov dx, [1C6h]                          ; CS:97A5  8B16C601
        mov si, 0DE34h                          ; CS:97A9  BE34DE
        mov ax, [g_hero_x]                      ; CS:97AC  A17A01
        mov bx, [g_hero_y]                      ; CS:97AF  8B1E7C01
        add bx, 18h                             ; CS:97B3  83C318
        cmp byte ptr [33Dh], 2                  ; CS:97B6  803E3D0302
        jnz loc_97CA                            ; CS:97BB  750D
        mov ax, [g_tele_alt_x]                  ; CS:97BD  A16A01
        mov bx, [g_tele_alt_y]                  ; CS:97C0  8B1E6C01
        add ax, 8                               ; CS:97C4  050800
        add bx, 10h                             ; CS:97C7  83C310
loc_97CA:
        call loc_985F                           ; CS:97CA  E89200
loc_97CD:
        ret                                     ; CS:97CD  C3

player_fire_weapon_up:
        cmp word ptr [1BCh], 0                  ; CS:97CE  833EBC0100
        jz loc_97FE                             ; CS:97D3  7429
        mov di, [1BCh]                          ; CS:97D5  8B3EBC01
        mov dx, [1C2h]                          ; CS:97D9  8B16C201
        mov si, 0DD10h                          ; CS:97DD  BE10DD
        mov ax, [g_hero_x]                      ; CS:97E0  A17A01
        mov bx, [g_hero_y]                      ; CS:97E3  8B1E7C01
        add bx, 18h                             ; CS:97E7  83C318
        cmp byte ptr [33Dh], 0                  ; CS:97EA  803E3D0300
        jnz loc_97FB                            ; CS:97EF  750A
        mov ax, [g_tele_alt_x]                  ; CS:97F1  A16A01
        mov bx, [g_tele_alt_y]                  ; CS:97F4  8B1E6C01
        add bx, 10h                             ; CS:97F8  83C310
loc_97FB:
        call loc_9895                           ; CS:97FB  E89700
loc_97FE:
        cmp word ptr [1BEh], 0                  ; CS:97FE  833EBE0100
        jz loc_982E                             ; CS:9803  7429
        mov di, [1BEh]                          ; CS:9805  8B3EBE01
        mov dx, [1C4h]                          ; CS:9809  8B16C401
        mov si, 0DDA2h                          ; CS:980D  BEA2DD
        mov ax, [g_hero_x]                      ; CS:9810  A17A01
        mov bx, [g_hero_y]                      ; CS:9813  8B1E7C01
        add bx, 18h                             ; CS:9817  83C318
        cmp byte ptr [33Dh], 1                  ; CS:981A  803E3D0301
        jnz loc_982B                            ; CS:981F  750A
        mov ax, [g_tele_alt_x]                  ; CS:9821  A16A01
        mov bx, [g_tele_alt_y]                  ; CS:9824  8B1E6C01
        add bx, 10h                             ; CS:9828  83C310
loc_982B:
        call loc_9895                           ; CS:982B  E86700
loc_982E:
        cmp word ptr [1C0h], 0                  ; CS:982E  833EC00100
        jz loc_985E                             ; CS:9833  7429
        mov di, [1C0h]                          ; CS:9835  8B3EC001
        mov dx, [1C6h]                          ; CS:9839  8B16C601
        mov si, 0DE34h                          ; CS:983D  BE34DE
        mov ax, [g_hero_x]                      ; CS:9840  A17A01
        mov bx, [g_hero_y]                      ; CS:9843  8B1E7C01
        add bx, 18h                             ; CS:9847  83C318
        cmp byte ptr [33Dh], 2                  ; CS:984A  803E3D0302
        jnz loc_985B                            ; CS:984F  750A
        mov ax, [g_tele_alt_x]                  ; CS:9851  A16A01
        mov bx, [g_tele_alt_y]                  ; CS:9854  8B1E6C01
        add bx, 10h                             ; CS:9858  83C310
loc_985B:
        call loc_9895                           ; CS:985B  E83700
loc_985E:
        ret                                     ; CS:985E  C3
loc_985F:
        push ax                                 ; CS:985F  50
        mov ax, 41Ch                            ; CS:9860  B81C04
        call snd_play_sfx_thunk                 ; CS:9863  E8648A
        pop ax                                  ; CS:9866  58
        push cx                                 ; CS:9867  51
        push ds                                 ; CS:9868  1E
        pop es                                  ; CS:9869  07
        mov cx, [si]                            ; CS:986A  8B0C
        shl cx, 1                               ; CS:986C  D1E1
        shl cx, 1                               ; CS:986E  D1E1
        shl cx, 1                               ; CS:9870  D1E1
        shl cx, 1                               ; CS:9872  D1E1
        mov si, 0E2B6h                          ; CS:9874  BEB6E2
        add si, cx                              ; CS:9877  03F1
        shl cx, 1                               ; CS:9879  D1E1
        shl cx, 1                               ; CS:987B  D1E1
        add si, cx                              ; CS:987D  03F1
        mov cl, [si+16h]                        ; CS:987F  8A4C16
        xor ch, ch                              ; CS:9882  32ED
        mov bp, si                              ; CS:9884  8BEE
        mov si, 0D88Ch                          ; CS:9886  BE8CD8
        shl cx, 1                               ; CS:9889  D1E1
        add si, cx                              ; CS:988B  03F1
        mov cx, [si]                            ; CS:988D  8B0C
        mov si, bp                              ; CS:988F  8BF5
        call cx                                 ; CS:9891  FFD1
        pop cx                                  ; CS:9893  59
        ret                                     ; CS:9894  C3
loc_9895:
        push ax                                 ; CS:9895  50
        mov ax, 41Ch                            ; CS:9896  B81C04
        call snd_play_sfx_thunk                 ; CS:9899  E82E8A
        pop ax                                  ; CS:989C  58
        push cx                                 ; CS:989D  51
        push ds                                 ; CS:989E  1E
        pop es                                  ; CS:989F  07
        mov cx, [si]                            ; CS:98A0  8B0C
        shl cx, 1                               ; CS:98A2  D1E1
        shl cx, 1                               ; CS:98A4  D1E1
        shl cx, 1                               ; CS:98A6  D1E1
        shl cx, 1                               ; CS:98A8  D1E1
        mov si, 0E2B6h                          ; CS:98AA  BEB6E2
        add si, cx                              ; CS:98AD  03F1
        shl cx, 1                               ; CS:98AF  D1E1
        shl cx, 1                               ; CS:98B1  D1E1
        add si, cx                              ; CS:98B3  03F1
        mov cl, [si+12h]                        ; CS:98B5  8A4C12
        xor ch, ch                              ; CS:98B8  32ED
        mov bp, si                              ; CS:98BA  8BEE
        mov si, 0D88Ch                          ; CS:98BC  BE8CD8
        shl cx, 1                               ; CS:98BF  D1E1
        add si, cx                              ; CS:98C1  03F1
        mov cx, [si]                            ; CS:98C3  8B0C
        mov si, bp                              ; CS:98C5  8BF5
        call cx                                 ; CS:98C7  FFD1
        pop cx                                  ; CS:98C9  59
        ret                                     ; CS:98CA  C3
        add ax, 10h                             ; CS:98CB  051000
        sub bx, 0Ch                             ; CS:98CE  83EB0C
loc_98D1:
        mov bp, [si+8]                          ; CS:98D1  8B6C08
        sub bp, [si+6]                          ; CS:98D4  2B6C06
        inc bp                                  ; CS:98D7  45
        mov [di], dx                            ; CS:98D8  8915
        add di, 2                               ; CS:98DA  83C702
        stosw                                   ; CS:98DD  AB
        mov [di], bx                            ; CS:98DE  891D
        add di, 2                               ; CS:98E0  83C702
        mov word ptr [di], 1                    ; CS:98E3  C7050100
        add di, 2                               ; CS:98E7  83C702
        mov word ptr [si+0Eh], 1                ; CS:98EA  C7440E0100
        dec bp                                  ; CS:98EF  4D
        jz loc_9918                             ; CS:98F0  7426
        inc dx                                  ; CS:98F2  42
        mov [di], dx                            ; CS:98F3  8915
        add di, 2                               ; CS:98F5  83C702
        stosw                                   ; CS:98F8  AB
        mov [di], bx                            ; CS:98F9  891D
        add di, 2                               ; CS:98FB  83C702
        mov word ptr [di], 0                    ; CS:98FE  C7050000
        add di, 2                               ; CS:9902  83C702
        dec bp                                  ; CS:9905  4D
        jz loc_9918                             ; CS:9906  7410
        inc dx                                  ; CS:9908  42
        mov [di], dx                            ; CS:9909  8915
        add di, 2                               ; CS:990B  83C702
        stosw                                   ; CS:990E  AB
        mov [di], bx                            ; CS:990F  891D
        add di, 2                               ; CS:9911  83C702
        mov word ptr [di], 2                    ; CS:9914  C7050200
loc_9918:
        ret                                     ; CS:9918  C3
        sub bx, 0Ch                             ; CS:9919  83EB0C
loc_991C:
        mov bp, [si+8]                          ; CS:991C  8B6C08
        sub bp, [si+6]                          ; CS:991F  2B6C06
        inc bp                                  ; CS:9922  45
        mov [di], dx                            ; CS:9923  8915
        add di, 2                               ; CS:9925  83C702
        stosw                                   ; CS:9928  AB
        mov [di], bx                            ; CS:9929  891D
        add di, 2                               ; CS:992B  83C702
        mov word ptr [di], 4                    ; CS:992E  C7050400
        add di, 2                               ; CS:9932  83C702
        mov word ptr [si+0Eh], 0FFFFh           ; CS:9935  C7440EFFFF
        dec bp                                  ; CS:993A  4D
        jz loc_9963                             ; CS:993B  7426
        inc dx                                  ; CS:993D  42
        mov [di], dx                            ; CS:993E  8915
        add di, 2                               ; CS:9940  83C702
        stosw                                   ; CS:9943  AB
        mov [di], bx                            ; CS:9944  891D
        add di, 2                               ; CS:9946  83C702
        mov word ptr [di], 3                    ; CS:9949  C7050300
        add di, 2                               ; CS:994D  83C702
        dec bp                                  ; CS:9950  4D
        jz loc_9963                             ; CS:9951  7410
        inc dx                                  ; CS:9953  42
        mov [di], dx                            ; CS:9954  8915
        add di, 2                               ; CS:9956  83C702
        stosw                                   ; CS:9959  AB
        mov [di], bx                            ; CS:995A  891D
        add di, 2                               ; CS:995C  83C702
        mov word ptr [di], 5                    ; CS:995F  C7050500
loc_9963:
        ret                                     ; CS:9963  C3
        sub bx, 8                               ; CS:9964  83EB08
        jmp loc_98D1                            ; CS:9967  E967FF
        sub bx, 8                               ; CS:996A  83EB08
        jmp short loc_991C                      ; CS:996D  EBAD
        add bx, 5                               ; CS:996F  83C305
        mov cx, dx                              ; CS:9972  8BCA
        sub cl, [340h]                          ; CS:9974  2A0E4003
        dec cx                                  ; CS:9978  49
        shl cx, 1                               ; CS:9979  D1E1
        mov bp, [si+8]                          ; CS:997B  8B6C08
        sub bp, [si+6]                          ; CS:997E  2B6C06
        inc bp                                  ; CS:9981  45
        mov [di], dx                            ; CS:9982  8915
        add di, 2                               ; CS:9984  83C702
        stosw                                   ; CS:9987  AB
        mov [di], bx                            ; CS:9988  891D
        add di, 2                               ; CS:998A  83C702
        mov word ptr [di], 1                    ; CS:998D  C7050100
        add di, 2                               ; CS:9991  83C702
        mov word ptr [si+0Eh], 1                ; CS:9994  C7440E0100
        mov si, 0DEFCh                          ; CS:9999  BEFCDE
        add si, cx                              ; CS:999C  03F1
        mov cx, 0FFFAh                          ; CS:999E  B9FAFF
        mov [si], cx                            ; CS:99A1  890C
        add si, 2                               ; CS:99A3  83C602
        dec bp                                  ; CS:99A6  4D
        jz loc_99D6                             ; CS:99A7  742D
        inc dx                                  ; CS:99A9  42
        mov [di], dx                            ; CS:99AA  8915
        add di, 2                               ; CS:99AC  83C702
        stosw                                   ; CS:99AF  AB
        mov [di], bx                            ; CS:99B0  891D
        add di, 2                               ; CS:99B2  83C702
        mov word ptr [di], 0                    ; CS:99B5  C7050000
        add di, 2                               ; CS:99B9  83C702
        mov [si], cx                            ; CS:99BC  890C
        add si, 2                               ; CS:99BE  83C602
        dec bp                                  ; CS:99C1  4D
        jz loc_99D6                             ; CS:99C2  7412
        inc dx                                  ; CS:99C4  42
        mov [di], dx                            ; CS:99C5  8915
        add di, 2                               ; CS:99C7  83C702
        stosw                                   ; CS:99CA  AB
        mov [di], bx                            ; CS:99CB  891D
        add di, 2                               ; CS:99CD  83C702
        mov word ptr [di], 2                    ; CS:99D0  C7050200
        mov [si], cx                            ; CS:99D4  890C
loc_99D6:
        ret                                     ; CS:99D6  C3
        add ax, 10h                             ; CS:99D7  051000
        sub bx, 6                               ; CS:99DA  83EB06
        mov cx, dx                              ; CS:99DD  8BCA
        sub cl, [340h]                          ; CS:99DF  2A0E4003
        dec cx                                  ; CS:99E3  49
        shl cx, 1                               ; CS:99E4  D1E1
        mov bp, [si+8]                          ; CS:99E6  8B6C08
        sub bp, [si+6]                          ; CS:99E9  2B6C06
        inc bp                                  ; CS:99EC  45
        mov [di], dx                            ; CS:99ED  8915
        add di, 2                               ; CS:99EF  83C702
        stosw                                   ; CS:99F2  AB
        mov [di], bx                            ; CS:99F3  891D
        add di, 2                               ; CS:99F5  83C702
        mov word ptr [di], 4                    ; CS:99F8  C7050400
        add di, 2                               ; CS:99FC  83C702
        mov word ptr [si+0Eh], 0FFFFh           ; CS:99FF  C7440EFFFF
        mov si, 0DEFCh                          ; CS:9A04  BEFCDE
        add si, cx                              ; CS:9A07  03F1
        mov cx, 0FFFAh                          ; CS:9A09  B9FAFF
        mov [si], cx                            ; CS:9A0C  890C
        add si, 2                               ; CS:9A0E  83C602
        dec bp                                  ; CS:9A11  4D
        jz loc_9A41                             ; CS:9A12  742D
        inc dx                                  ; CS:9A14  42
        mov [di], dx                            ; CS:9A15  8915
        add di, 2                               ; CS:9A17  83C702
        stosw                                   ; CS:9A1A  AB
        mov [di], bx                            ; CS:9A1B  891D
        add di, 2                               ; CS:9A1D  83C702
        mov word ptr [di], 3                    ; CS:9A20  C7050300
        add di, 2                               ; CS:9A24  83C702
        mov [si], cx                            ; CS:9A27  890C
        add si, 2                               ; CS:9A29  83C602
        dec bp                                  ; CS:9A2C  4D
        jz loc_9A41                             ; CS:9A2D  7412
        inc dx                                  ; CS:9A2F  42
        mov [di], dx                            ; CS:9A30  8915
        add di, 2                               ; CS:9A32  83C702
        stosw                                   ; CS:9A35  AB
        mov [di], bx                            ; CS:9A36  891D
        add di, 2                               ; CS:9A38  83C702
        mov word ptr [di], 5                    ; CS:9A3B  C7050500
        mov [si], cx                            ; CS:9A3F  890C
loc_9A41:
        ret                                     ; CS:9A41  C3
        sub bx, 4                               ; CS:9A42  83EB04
        jmp loc_98D1                            ; CS:9A45  E989FE
        sub bx, 4                               ; CS:9A48  83EB04
        sub ax, 18h                             ; CS:9A4B  2D1800
        jmp loc_991C                            ; CS:9A4E  E9CBFE
        add ax, 10h                             ; CS:9A51  051000
        mov word ptr [1C8h], 4                  ; CS:9A54  C706C8010400
loc_9A5A:
        mov word ptr [1CCh], 0FFFFh             ; CS:9A5A  C706CC01FFFF
        mov word ptr [1CAh], 0                  ; CS:9A60  C706CA010000
        sub bx, 20h                             ; CS:9A66  83EB20
        and bx, 0FFFCh                          ; CS:9A69  83E3FC
        mov [di], dx                            ; CS:9A6C  8915
        mov [di+2], ax                          ; CS:9A6E  894502
        mov [di+4], bx                          ; CS:9A71  895D04
        mov word ptr [di+6], 2Fh                ; CS:9A74  C745062F00
        ret                                     ; CS:9A79  C3
        mov word ptr [1C8h], 0FFFCh             ; CS:9A7A  C706C801FCFF
        jmp short loc_9A5A                      ; CS:9A80  EBD8
        neg dx                                  ; CS:9A82  F7DA
        sub bx, 0Ch                             ; CS:9A84  83EB0C
        mov bp, [si+8]                          ; CS:9A87  8B6C08
        sub bp, [si+6]                          ; CS:9A8A  2B6C06
        inc bp                                  ; CS:9A8D  45
        mov [di], dx                            ; CS:9A8E  8915
        add di, 2                               ; CS:9A90  83C702
        stosw                                   ; CS:9A93  AB
        mov [di], bx                            ; CS:9A94  891D
        add di, 2                               ; CS:9A96  83C702
        mov word ptr [di], 0B00h                ; CS:9A99  C705000B
        add di, 2                               ; CS:9A9D  83C702
        dec bp                                  ; CS:9AA0  4D
        jz loc_9AC9                             ; CS:9AA1  7426
        dec dx                                  ; CS:9AA3  4A
        mov [di], dx                            ; CS:9AA4  8915
        add di, 2                               ; CS:9AA6  83C702
        stosw                                   ; CS:9AA9  AB
        mov [di], bx                            ; CS:9AAA  891D
        add di, 2                               ; CS:9AAC  83C702
        mov word ptr [di], 0B07h                ; CS:9AAF  C705070B
        add di, 2                               ; CS:9AB3  83C702
        dec bp                                  ; CS:9AB6  4D
        jz loc_9AC9                             ; CS:9AB7  7410
        dec dx                                  ; CS:9AB9  4A
        mov [di], dx                            ; CS:9ABA  8915
        add di, 2                               ; CS:9ABC  83C702
        stosw                                   ; CS:9ABF  AB
        mov [di], bx                            ; CS:9AC0  891D
        add di, 2                               ; CS:9AC2  83C702
        mov word ptr [di], 0BF9h                ; CS:9AC5  C705F90B
loc_9AC9:
        ret                                     ; CS:9AC9  C3
        add ax, 10h                             ; CS:9ACA  051000
        neg dx                                  ; CS:9ACD  F7DA
        sub bx, 0Ch                             ; CS:9ACF  83EB0C
        mov bp, [si+8]                          ; CS:9AD2  8B6C08
        sub bp, [si+6]                          ; CS:9AD5  2B6C06
        inc bp                                  ; CS:9AD8  45
        mov [di], dx                            ; CS:9AD9  8915
        add di, 2                               ; CS:9ADB  83C702
        stosw                                   ; CS:9ADE  AB
        mov [di], bx                            ; CS:9ADF  891D
        add di, 2                               ; CS:9AE1  83C702
        mov word ptr [di], 0F500h               ; CS:9AE4  C70500F5
        add di, 2                               ; CS:9AE8  83C702
        dec bp                                  ; CS:9AEB  4D
        jz loc_9B14                             ; CS:9AEC  7426
        dec dx                                  ; CS:9AEE  4A
        mov [di], dx                            ; CS:9AEF  8915
        add di, 2                               ; CS:9AF1  83C702
        stosw                                   ; CS:9AF4  AB
        mov [di], bx                            ; CS:9AF5  891D
        add di, 2                               ; CS:9AF7  83C702
        mov word ptr [di], 0F507h               ; CS:9AFA  C70507F5
        add di, 2                               ; CS:9AFE  83C702
        dec bp                                  ; CS:9B01  4D
        jz loc_9B14                             ; CS:9B02  7410
        dec dx                                  ; CS:9B04  4A
        mov [di], dx                            ; CS:9B05  8915
        add di, 2                               ; CS:9B07  83C702
        stosw                                   ; CS:9B0A  AB
        mov [di], bx                            ; CS:9B0B  891D
        add di, 2                               ; CS:9B0D  83C702
        mov word ptr [di], 0F5F9h               ; CS:9B10  C705F9F5
loc_9B14:
        ret                                     ; CS:9B14  C3
        add ax, 10h                             ; CS:9B15  051000
        sub bx, 10h                             ; CS:9B18  83EB10
        mov cx, dx                              ; CS:9B1B  8BCA
        cmp cx, 0Ah                             ; CS:9B1D  83F90A
        jl loc_9B2D                             ; CS:9B20  7C0B
        sub cx, 9                               ; CS:9B22  83E909
        cmp cx, 0Ah                             ; CS:9B25  83F90A
        jl loc_9B2D                             ; CS:9B28  7C03
        sub cx, 9                               ; CS:9B2A  83E909
loc_9B2D:
        mov bp, [si+8]                          ; CS:9B2D  8B6C08
        sub bp, [si+6]                          ; CS:9B30  2B6C06
        inc bp                                  ; CS:9B33  45
        dec cx                                  ; CS:9B34  49
        shl cx, 1                               ; CS:9B35  D1E1
        mov si, 0DEC6h                          ; CS:9B37  BEC6DE
        add si, cx                              ; CS:9B3A  03F1
        shl cx, 1                               ; CS:9B3C  D1E1
        add si, cx                              ; CS:9B3E  03F1
        mov [di], dx                            ; CS:9B40  8915
        add di, 2                               ; CS:9B42  83C702
        stosw                                   ; CS:9B45  AB
        mov [di], bx                            ; CS:9B46  891D
        add di, 2                               ; CS:9B48  83C702
        mov word ptr [di], 1                    ; CS:9B4B  C7050100
        add di, 2                               ; CS:9B4F  83C702
        mov word ptr [si], 4                    ; CS:9B52  C7040400
        add si, 2                               ; CS:9B56  83C602
        mov cx, [0DF14h]                        ; CS:9B59  8B0E14DF
        mov [si], cx                            ; CS:9B5D  890C
        add si, 2                               ; CS:9B5F  83C602
        mov word ptr [si], 32h                  ; CS:9B62  C7043200
        add si, 2                               ; CS:9B66  83C602
        dec bp                                  ; CS:9B69  4D
        jz loc_9BC0                             ; CS:9B6A  7454
        inc dx                                  ; CS:9B6C  42
        mov [di], dx                            ; CS:9B6D  8915
        add di, 2                               ; CS:9B6F  83C702
        stosw                                   ; CS:9B72  AB
        mov [di], bx                            ; CS:9B73  891D
        add di, 2                               ; CS:9B75  83C702
        mov word ptr [di], 0                    ; CS:9B78  C7050000
        add di, 2                               ; CS:9B7C  83C702
        mov word ptr [si], 4                    ; CS:9B7F  C7040400
        add si, 2                               ; CS:9B83  83C602
        mov cx, [0DF10h]                        ; CS:9B86  8B0E10DF
        mov [si], cx                            ; CS:9B8A  890C
        add si, 2                               ; CS:9B8C  83C602
        mov word ptr [si], 32h                  ; CS:9B8F  C7043200
        add si, 2                               ; CS:9B93  83C602
        dec bp                                  ; CS:9B96  4D
        jz loc_9BC0                             ; CS:9B97  7427
        inc dx                                  ; CS:9B99  42
        mov [di], dx                            ; CS:9B9A  8915
        add di, 2                               ; CS:9B9C  83C702
        stosw                                   ; CS:9B9F  AB
        mov [di], bx                            ; CS:9BA0  891D
        add di, 2                               ; CS:9BA2  83C702
        mov word ptr [di], 2                    ; CS:9BA5  C7050200
        mov word ptr [si], 4                    ; CS:9BA9  C7040400
        add si, 2                               ; CS:9BAD  83C602
        mov cx, [0DF18h]                        ; CS:9BB0  8B0E18DF
        mov [si], cx                            ; CS:9BB4  890C
        add si, 2                               ; CS:9BB6  83C602
        mov word ptr [si], 32h                  ; CS:9BB9  C7043200
        add si, 2                               ; CS:9BBD  83C602
loc_9BC0:
        ret                                     ; CS:9BC0  C3
        add ax, 10h                             ; CS:9BC1  051000
        sub bx, 10h                             ; CS:9BC4  83EB10
        mov cx, dx                              ; CS:9BC7  8BCA
        cmp cx, 0Ah                             ; CS:9BC9  83F90A
        jl loc_9BD9                             ; CS:9BCC  7C0B
        sub cx, 9                               ; CS:9BCE  83E909
        cmp cx, 0Ah                             ; CS:9BD1  83F90A
        jl loc_9BD9                             ; CS:9BD4  7C03
        sub cx, 9                               ; CS:9BD6  83E909
loc_9BD9:
        mov bp, [si+8]                          ; CS:9BD9  8B6C08
        sub bp, [si+6]                          ; CS:9BDC  2B6C06
        inc bp                                  ; CS:9BDF  45
        dec cx                                  ; CS:9BE0  49
        shl cx, 1                               ; CS:9BE1  D1E1
        mov si, 0DEC6h                          ; CS:9BE3  BEC6DE
        add si, cx                              ; CS:9BE6  03F1
        shl cx, 1                               ; CS:9BE8  D1E1
        add si, cx                              ; CS:9BEA  03F1
        mov [di], dx                            ; CS:9BEC  8915
        add di, 2                               ; CS:9BEE  83C702
        stosw                                   ; CS:9BF1  AB
        mov [di], bx                            ; CS:9BF2  891D
        add di, 2                               ; CS:9BF4  83C702
        mov word ptr [di], 1                    ; CS:9BF7  C7050100
        add di, 2                               ; CS:9BFB  83C702
        mov word ptr [si], 0FFFCh               ; CS:9BFE  C704FCFF
        add si, 2                               ; CS:9C02  83C602
        mov cx, [0DF20h]                        ; CS:9C05  8B0E20DF
        mov [si], cx                            ; CS:9C09  890C
        add si, 2                               ; CS:9C0B  83C602
        mov word ptr [si], 32h                  ; CS:9C0E  C7043200
        add si, 2                               ; CS:9C12  83C602
        dec bp                                  ; CS:9C15  4D
        jz loc_9C6C                             ; CS:9C16  7454
        inc dx                                  ; CS:9C18  42
        mov [di], dx                            ; CS:9C19  8915
        add di, 2                               ; CS:9C1B  83C702
        stosw                                   ; CS:9C1E  AB
        mov [di], bx                            ; CS:9C1F  891D
        add di, 2                               ; CS:9C21  83C702
        mov word ptr [di], 0                    ; CS:9C24  C7050000
        add di, 2                               ; CS:9C28  83C702
        mov word ptr [si], 0FFFCh               ; CS:9C2B  C704FCFF
        add si, 2                               ; CS:9C2F  83C602
        mov cx, [0DF1Ch]                        ; CS:9C32  8B0E1CDF
        mov [si], cx                            ; CS:9C36  890C
        add si, 2                               ; CS:9C38  83C602
        mov word ptr [si], 32h                  ; CS:9C3B  C7043200
        add si, 2                               ; CS:9C3F  83C602
        dec bp                                  ; CS:9C42  4D
        jz loc_9C6C                             ; CS:9C43  7427
        inc dx                                  ; CS:9C45  42
        mov [di], dx                            ; CS:9C46  8915
        add di, 2                               ; CS:9C48  83C702
        stosw                                   ; CS:9C4B  AB
        mov [di], bx                            ; CS:9C4C  891D
        add di, 2                               ; CS:9C4E  83C702
        mov word ptr [di], 2                    ; CS:9C51  C7050200
        mov word ptr [si], 0FFFCh               ; CS:9C55  C704FCFF
        add si, 2                               ; CS:9C59  83C602
        mov cx, [0DF24h]                        ; CS:9C5C  8B0E24DF
        mov [si], cx                            ; CS:9C60  890C
        add si, 2                               ; CS:9C62  83C602
        mov word ptr [si], 32h                  ; CS:9C65  C7043200
        add si, 2                               ; CS:9C69  83C602
loc_9C6C:
        ret                                     ; CS:9C6C  C3
        mov cx, 9                               ; CS:9C6D  B90900
loc_9C70:
        cmp word ptr [di], 0                    ; CS:9C70  833D00
        jnz loc_9C78                            ; CS:9C73  7503
        jmp loc_9D6A                            ; CS:9C75  E9F200
loc_9C78:
        mov ax, [di+2]                          ; CS:9C78  8B4502
        mov bx, [di+4]                          ; CS:9C7B  8B5D04
        mov [1CEh], ax                          ; CS:9C7E  A3CE01
        mov [1D0h], bx                          ; CS:9C81  891ED001
        mov dx, [di+6]                          ; CS:9C85  8B5506
        shl dx, 1                               ; CS:9C88  D1E2
        shl dx, 1                               ; CS:9C8A  D1E2
        mov bp, si                              ; CS:9C8C  8BEE
        mov si, 0DF0Eh                          ; CS:9C8E  BE0EDF
        add si, dx                              ; CS:9C91  03F2
        add ax, [si]                            ; CS:9C93  0304
        add bx, [si+2]                          ; CS:9C95  035C02
        mov si, bp                              ; CS:9C98  8BF5
        mov [di+2], ax                          ; CS:9C9A  894502
        mov [di+4], bx                          ; CS:9C9D  895D04
        sub ax, [g_cam_x]                       ; CS:9CA0  2B060A00
        sub bx, [g_cam_y]                       ; CS:9CA4  2B1E0C00
        cmp ax, 0FFE0h                          ; CS:9CA8  3DE0FF
        jg loc_9CB0                             ; CS:9CAB  7F03
        jmp loc_9D91                            ; CS:9CAD  E9E100
loc_9CB0:
        cmp bx, 0FFE0h                          ; CS:9CB0  83FBE0
        jg loc_9CB8                             ; CS:9CB3  7F03
        jmp loc_9D91                            ; CS:9CB5  E9D900
loc_9CB8:
        cmp ax, 140h                            ; CS:9CB8  3D4001
        jl loc_9CC0                             ; CS:9CBB  7C03
        jmp loc_9D91                            ; CS:9CBD  E9D100
loc_9CC0:
        cmp bx, 0C0h                            ; CS:9CC0  81FBC000
        jl loc_9CC9                             ; CS:9CC4  7C03
        jmp loc_9D91                            ; CS:9CC6  E9C800
loc_9CC9:
        cmp word ptr [si+0Eh], 0                ; CS:9CC9  837C0E00
        jns loc_9CDD                            ; CS:9CCD  790E
        cmp word ptr [si+1Eh], 0                ; CS:9CCF  837C1E00
        jz loc_9CDD                             ; CS:9CD3  7408
        mov dx, [si+1Eh]                        ; CS:9CD5  8B541E
        add dx, [si+4]                          ; CS:9CD8  035404
        jmp short loc_9CE3                      ; CS:9CDB  EB06
loc_9CDD:
        mov dx, [si+4]                          ; CS:9CDD  8B5404
        add dx, [si+0Ch]                        ; CS:9CE0  03540C
loc_9CE3:
        mov [g_blit_x], ax                      ; CS:9CE3  A30400
        mov [g_blit_y], bx                      ; CS:9CE6  891E0600
        mov [g_blit_sprite_id], dx              ; CS:9CEA  89160800
        push cx                                 ; CS:9CEE  51
        push si                                 ; CS:9CEF  56
        push di                                 ; CS:9CF0  57
        mov cx, [si+2]                          ; CS:9CF1  8B4C02
        shl cx, 1                               ; CS:9CF4  D1E1
        mov di, 0DF26h                          ; CS:9CF6  BF26DF
        add di, cx                              ; CS:9CF9  03F9
        mov cx, [di]                            ; CS:9CFB  8B0D
        jmp cx                                  ; CS:9CFD  FFE1
        pop di                                  ; CS:9CFF  5F
        push di                                 ; CS:9D00  57
        call proj_stamp_occ_grid                ; CS:9D01  E8B20A
        call gfx_thunk_blit_spr2                ; CS:9D04  E86798
        pop di                                  ; CS:9D07  5F
        pop si                                  ; CS:9D08  5E
        pop cx                                  ; CS:9D09  59
        jmp short loc_9D6A                      ; CS:9D0A  EB5E
        pop di                                  ; CS:9D0C  5F
        push di                                 ; CS:9D0D  57
        call loc_A8B8                           ; CS:9D0E  E8A70B
        call gfx_thunk_blit_spr1                ; CS:9D11  E85598
        pop di                                  ; CS:9D14  5F
        pop si                                  ; CS:9D15  5E
        pop cx                                  ; CS:9D16  59
        jmp short loc_9D6A                      ; CS:9D17  EB51
        pop di                                  ; CS:9D19  5F
        push di                                 ; CS:9D1A  57
        cmp word ptr [si+0Eh], 0                ; CS:9D1B  837C0E00
        js loc_9D48                             ; CS:9D1F  7827
        sub bx, 10h                             ; CS:9D21  83EB10
        call loc_A8B8                           ; CS:9D24  E8910B
        add bx, 10h                             ; CS:9D27  83C310
        add word ptr [g_blit_y], 2              ; CS:9D2A  8306060002
        call gfx_thunk_blit_spr1                ; CS:9D2F  E83798
        add word ptr [g_blit_x], 20h            ; CS:9D32  8306040020
        sub word ptr [g_blit_y], 2              ; CS:9D37  832E060002
        inc word ptr [g_blit_sprite_id]         ; CS:9D3C  FF060800
        call gfx_thunk_blit_spr2                ; CS:9D40  E82B98
        pop di                                  ; CS:9D43  5F
        pop si                                  ; CS:9D44  5E
        pop cx                                  ; CS:9D45  59
        jmp short loc_9D6A                      ; CS:9D46  EB22
loc_9D48:
        sub bx, 10h                             ; CS:9D48  83EB10
        call loc_A8B8                           ; CS:9D4B  E86A0B
        add bx, 10h                             ; CS:9D4E  83C310
        call gfx_thunk_blit_spr2                ; CS:9D51  E81A98
        add word ptr [g_blit_x], 10h            ; CS:9D54  8306040010
        add word ptr [g_blit_y], 2              ; CS:9D59  8306060002
        inc word ptr [g_blit_sprite_id]         ; CS:9D5E  FF060800
        call gfx_thunk_blit_spr1                ; CS:9D62  E80498
        pop di                                  ; CS:9D65  5F
        pop si                                  ; CS:9D66  5E
        pop cx                                  ; CS:9D67  59
        jmp short loc_9D6A                      ; CS:9D68  EB00
loc_9D6A:
        add di, 8                               ; CS:9D6A  83C708
        loop loc_9D71                           ; CS:9D6D  E202
        jmp short loc_9D74                      ; CS:9D6F  EB03
loc_9D71:
        jmp loc_9C70                            ; CS:9D71  E9FCFE
loc_9D74:
        mov cx, [si+4]                          ; CS:9D74  8B4C04
        cmp word ptr [si+0Eh], 0                ; CS:9D77  837C0E00
        js loc_9D89                             ; CS:9D7B  780C
        inc cx                                  ; CS:9D7D  41
        cmp cx, [si+1Ch]                        ; CS:9D7E  3B4C1C
        jng loc_9D85                            ; CS:9D81  7E02
        xor cx, cx                              ; CS:9D83  33C9
loc_9D85:
        mov [si+4], cx                          ; CS:9D85  894C04
        ret                                     ; CS:9D88  C3
loc_9D89:
        dec cx                                  ; CS:9D89  49
        jns loc_9D85                            ; CS:9D8A  79F9
        mov cx, [si+1Ch]                        ; CS:9D8C  8B4C1C
        jmp short loc_9D85                      ; CS:9D8F  EBF4
loc_9D91:
        mov word ptr [di], 0                    ; CS:9D91  C7050000
        jmp short loc_9D6A                      ; CS:9D95  EBD3
        mov cx, 9                               ; CS:9D97  B90900
loc_9D9A:
        cmp word ptr [di], 0                    ; CS:9D9A  833D00
        jz loc_9E19                             ; CS:9D9D  747A
        mov ax, [di+2]                          ; CS:9D9F  8B4502
        mov bx, [di+4]                          ; CS:9DA2  8B5D04
        mov [1CEh], ax                          ; CS:9DA5  A3CE01
        mov [1D0h], bx                          ; CS:9DA8  891ED001
        mov dx, [di+6]                          ; CS:9DAC  8B5506
        shl dx, 1                               ; CS:9DAF  D1E2
        shl dx, 1                               ; CS:9DB1  D1E2
        mov bp, si                              ; CS:9DB3  8BEE
        mov si, 0DF0Eh                          ; CS:9DB5  BE0EDF
        add si, dx                              ; CS:9DB8  03F2
        add ax, [si]                            ; CS:9DBA  0304
        add bx, [si+2]                          ; CS:9DBC  035C02
        mov si, 0DEFCh                          ; CS:9DBF  BEFCDE
        mov dx, [di]                            ; CS:9DC2  8B15
        sub dl, [340h]                          ; CS:9DC4  2A164003
        dec dl                                  ; CS:9DC8  FECA
        shl dx, 1                               ; CS:9DCA  D1E2
        add si, dx                              ; CS:9DCC  03F2
        add bx, [si]                            ; CS:9DCE  031C
        inc word ptr [si]                       ; CS:9DD0  FF04
        mov si, bp                              ; CS:9DD2  8BF5
        mov [di+2], ax                          ; CS:9DD4  894502
        mov [di+4], bx                          ; CS:9DD7  895D04
        sub ax, [g_cam_x]                       ; CS:9DDA  2B060A00
        sub bx, [g_cam_y]                       ; CS:9DDE  2B1E0C00
        cmp ax, 0FFE0h                          ; CS:9DE2  3DE0FF
        jng loc_9E30                            ; CS:9DE5  7E49
        cmp bx, 0FFE0h                          ; CS:9DE7  83FBE0
        jng loc_9E30                            ; CS:9DEA  7E44
        cmp ax, 140h                            ; CS:9DEC  3D4001
        jnl loc_9E30                            ; CS:9DEF  7D3F
        cmp bx, 0C0h                            ; CS:9DF1  81FBC000
        jnl loc_9E30                            ; CS:9DF5  7D39
        mov dx, [si+4]                          ; CS:9DF7  8B5404
        add dx, [si+0Ch]                        ; CS:9DFA  03540C
        mov [g_blit_x], ax                      ; CS:9DFD  A30400
        mov [g_blit_y], bx                      ; CS:9E00  891E0600
        mov [g_blit_sprite_id], dx              ; CS:9E04  89160800
        push cx                                 ; CS:9E08  51
        push di                                 ; CS:9E09  57
        push si                                 ; CS:9E0A  56
        call proj_stamp_occ_grid                ; CS:9E0B  E8A809
        cmp word ptr [di], 0                    ; CS:9E0E  833D00
        jz loc_9E16                             ; CS:9E11  7403
        call gfx_thunk_blit_spr2                ; CS:9E13  E85897
loc_9E16:
        pop si                                  ; CS:9E16  5E
        pop di                                  ; CS:9E17  5F
        pop cx                                  ; CS:9E18  59
loc_9E19:
        add di, 8                               ; CS:9E19  83C708
        loop loc_9E20                           ; CS:9E1C  E202
        jmp short loc_9E23                      ; CS:9E1E  EB03
loc_9E20:
        jmp loc_9D9A                            ; CS:9E20  E977FF
loc_9E23:
        mov cl, [si+4]                          ; CS:9E23  8A4C04
        add cl, [si+0Eh]                        ; CS:9E26  024C0E
        and cl, 3                               ; CS:9E29  80E103
        mov [si+4], cl                          ; CS:9E2C  884C04
        ret                                     ; CS:9E2F  C3
loc_9E30:
        mov word ptr [di], 0                    ; CS:9E30  C7050000
        jmp short loc_9E19                      ; CS:9E34  EBE3

; -----------------------------------------------------------------------------
; hunter_select_target  (CS:0x9E36-0x9EF6)
; Maximum-key scan (seeded 0xFFFF) over live targets; zeroes winning record's
; key so subsequent hunter shots spread across targets.
; Ref: docs/combat-and-projectiles.md [PROVEN]
; -----------------------------------------------------------------------------
hunter_select_target:
        push bp                                 ; CS:9E36  55
        mov cl, [33Ch]                          ; CS:9E37  8A0E3C03
        mov si, 8C52h                           ; CS:9E3B  BE528C
        mov ax, 0FFFFh                          ; CS:9E3E  B8FFFF
        mov bx, ax                              ; CS:9E41  8BD8
        mov dx, ax                              ; CS:9E43  8BD0
loc_9E45:
        add si, 6                               ; CS:9E45  83C606
        cmp cl, 0                               ; CS:9E48  80F900
        js loc_9E67                             ; CS:9E4B  781A
        dec cl                                  ; CS:9E4D  FEC9
        cmp dx, [si]                            ; CS:9E4F  3B14
        jnl loc_9E45                            ; CS:9E51  7DF2
        mov ax, [si-4]                          ; CS:9E53  8B44FC
        mov bx, [si-2]                          ; CS:9E56  8B5CFE
        mov dx, [si]                            ; CS:9E59  8B14
        mov bp, si                              ; CS:9E5B  8BEE
        add ax, [g_cam_x]                       ; CS:9E5D  03060A00
        add bx, [g_cam_y]                       ; CS:9E61  031E0C00
        jmp short loc_9E45                      ; CS:9E65  EBDE
loc_9E67:
        cmp dx, 0                               ; CS:9E67  83FA00
        js loc_9E72                             ; CS:9E6A  7806
        mov word ptr [ds:bp+0], 0               ; CS:9E6C  3EC746000000
loc_9E72:
        pop bp                                  ; CS:9E72  5D
        ret                                     ; CS:9E73  C3
loc_9E74:
        add cx, 100h                            ; CS:9E74  81C10001
        mov [di+6], cx                          ; CS:9E78  894D06
        pop dx                                  ; CS:9E7B  5A
        push dx                                 ; CS:9E7C  52
        add dl, 2                               ; CS:9E7D  80C202
        and dl, 3                               ; CS:9E80  80E203
        shl dl, 1                               ; CS:9E83  D0E2
        shl dl, 1                               ; CS:9E85  D0E2
        xchg dh, dl                             ; CS:9E87  86F2
        add dx, 0F00h                           ; CS:9E89  81C2000F
        cmp cx, dx                              ; CS:9E8D  3BCA
        jnl loc_9E94                            ; CS:9E8F  7D03
        jmp loc_9FA3                            ; CS:9E91  E90F01
loc_9E94:
        mov word ptr [di+6], 0                  ; CS:9E94  C745060000
        neg word ptr [di]                       ; CS:9E99  F71D
        jmp loc_9FA3                            ; CS:9E9B  E90501
loc_9E9E:
        push cx                                 ; CS:9E9E  51
        mov ax, [di+2]                          ; CS:9E9F  8B4502
        mov bx, [di+4]                          ; CS:9EA2  8B5D04
        mov cx, [di+6]                          ; CS:9EA5  8B4D06
        cmp cx, 0F00h                           ; CS:9EA8  81F9000F
        jnl loc_9E74                            ; CS:9EAC  7DC6
        mov dl, cl                              ; CS:9EAE  8AD1
        mov cl, ch                              ; CS:9EB0  8ACD
        push ax                                 ; CS:9EB2  50
        mov al, cl                              ; CS:9EB3  8AC1
        cbw                                     ; CS:9EB5  98
        mov cx, ax                              ; CS:9EB6  8BC8
        mov al, dl                              ; CS:9EB8  8AC2
        cbw                                     ; CS:9EBA  98
        mov dx, ax                              ; CS:9EBB  8BD0
        pop ax                                  ; CS:9EBD  58
        add ax, cx                              ; CS:9EBE  03C1
        add bx, dx                              ; CS:9EC0  03DA
        cmp cl, 0                               ; CS:9EC2  80F900
        jz loc_9ECF                             ; CS:9EC5  7408
        js loc_9ECD                             ; CS:9EC7  7804
        dec cl                                  ; CS:9EC9  FEC9
        jmp short loc_9ECF                      ; CS:9ECB  EB02
loc_9ECD:
        inc cl                                  ; CS:9ECD  FEC1
loc_9ECF:
        cmp dl, 0                               ; CS:9ECF  80FA00
        jz loc_9EDC                             ; CS:9ED2  7408
        js loc_9EDA                             ; CS:9ED4  7804
        dec dl                                  ; CS:9ED6  FECA
        jmp short loc_9EDC                      ; CS:9ED8  EB02
loc_9EDA:
        inc dl                                  ; CS:9EDA  FEC2
loc_9EDC:
        mov [di+2], ax                          ; CS:9EDC  894502
        mov [di+4], bx                          ; CS:9EDF  895D04
        mov [di+7], cl                          ; CS:9EE2  884D07
        mov [di+6], dl                          ; CS:9EE5  885506
        or cl, dl                               ; CS:9EE8  0ACA
        jz loc_9EEF                             ; CS:9EEA  7403
        jmp loc_9FA3                            ; CS:9EEC  E9B400
loc_9EEF:
        mov word ptr [di+6], 0F00h              ; CS:9EEF  C74506000F
        jmp loc_9FA3                            ; CS:9EF4  E9AC00

; -----------------------------------------------------------------------------
; proj_mover_hunter  (CS:0x9EF7-0xA057)
; Homing hunter projectile mover (vx=hi byte, vy=lo byte; turn rate clamped
; to [1,2] from pickup count).
; Ref: docs/combat-and-projectiles.md [PROVEN]
; -----------------------------------------------------------------------------
proj_mover_hunter:
        mov cx, 9                               ; CS:9EF7  B90900
loc_9EFA:
        cmp word ptr [di], 0                    ; CS:9EFA  833D00
        jnz loc_9F02                            ; CS:9EFD  7503
        jmp loc_9FF2                            ; CS:9EFF  E9F000
loc_9F02:
        js loc_9E9E                             ; CS:9F02  789A
        push cx                                 ; CS:9F04  51
        push si                                 ; CS:9F05  56
        call hunter_select_target               ; CS:9F06  E82DFF
        pop si                                  ; CS:9F09  5E
        cmp dx, 0                               ; CS:9F0A  83FA00
        jns loc_9F12                            ; CS:9F0D  7903
        jmp loc_A00D                            ; CS:9F0F  E9FB00
loc_9F12:
        mov dx, [si+8]                          ; CS:9F12  8B5408
        sub dx, [si+6]                          ; CS:9F15  2B5406
        sub dx, 2                               ; CS:9F18  83EA02
        cmp dx, 1                               ; CS:9F1B  83FA01
        jg loc_9F25                             ; CS:9F1E  7F05
        mov dx, 1                               ; CS:9F20  BA0100
        jmp short loc_9F2D                      ; CS:9F23  EB08
loc_9F25:
        cmp dx, 2                               ; CS:9F25  83FA02
        jng loc_9F2D                            ; CS:9F28  7E03
        mov dx, 2                               ; CS:9F2A  BA0200
loc_9F2D:
        mov bp, dx                              ; CS:9F2D  8BEA
        mov [ss:420h], ax                       ; CS:9F2F  36A32004
        mov [ss:422h], bx                       ; CS:9F33  36891E2204
        mov ax, [di+2]                          ; CS:9F38  8B4502
        mov bx, [di+4]                          ; CS:9F3B  8B5D04
        mov cx, [di+6]                          ; CS:9F3E  8B4D06
        mov dl, cl                              ; CS:9F41  8AD1
        mov cl, ch                              ; CS:9F43  8ACD
        push ax                                 ; CS:9F45  50
        mov al, cl                              ; CS:9F46  8AC1
        cbw                                     ; CS:9F48  98
        mov cx, ax                              ; CS:9F49  8BC8
        mov al, dl                              ; CS:9F4B  8AC2
        cbw                                     ; CS:9F4D  98
        mov dx, ax                              ; CS:9F4E  8BD0
        pop ax                                  ; CS:9F50  58
        add ax, cx                              ; CS:9F51  03C1
        add bx, dx                              ; CS:9F53  03DA
        add word ptr [ss:420h], 6               ; CS:9F55  368306200406
        add word ptr [ss:422h], 6               ; CS:9F5B  368306220406
        cmp ax, [ss:420h]                       ; CS:9F61  363B062004
        jl loc_9F72                             ; CS:9F66  7C0A
        sub cx, bp                              ; CS:9F68  2BCD
        cmp cx, 0FFFAh                          ; CS:9F6A  83F9FA
        jnl loc_9F7C                            ; CS:9F6D  7D0D
        mov cx, 0FFFAh                          ; CS:9F6F  B9FAFF
loc_9F72:
        add cx, bp                              ; CS:9F72  03CD
        cmp cx, 6                               ; CS:9F74  83F906
        jng loc_9F7C                            ; CS:9F77  7E03
        mov cx, 6                               ; CS:9F79  B90600
loc_9F7C:
        cmp bx, [ss:422h]                       ; CS:9F7C  363B1E2204
        jl loc_9F8D                             ; CS:9F81  7C0A
        sub dx, bp                              ; CS:9F83  2BD5
        cmp dx, 0FFFAh                          ; CS:9F85  83FAFA
        jnl loc_9F97                            ; CS:9F88  7D0D
        mov dx, 0FFFAh                          ; CS:9F8A  BAFAFF
loc_9F8D:
        add dx, bp                              ; CS:9F8D  03D5
        cmp dx, 6                               ; CS:9F8F  83FA06
        jng loc_9F97                            ; CS:9F92  7E03
        mov dx, 6                               ; CS:9F94  BA0600
loc_9F97:
        mov [di+2], ax                          ; CS:9F97  894502
        mov [di+4], bx                          ; CS:9F9A  895D04
        mov [di+7], cl                          ; CS:9F9D  884D07
        mov [di+6], dl                          ; CS:9FA0  885506
loc_9FA3:
        push di                                 ; CS:9FA3  57
        push si                                 ; CS:9FA4  56
        mov ax, [di+2]                          ; CS:9FA5  8B4502
        mov bx, [di+4]                          ; CS:9FA8  8B5D04
        sub ax, [g_cam_x]                       ; CS:9FAB  2B060A00
        sub bx, [g_cam_y]                       ; CS:9FAF  2B1E0C00
        cmp ax, 140h                            ; CS:9FB3  3D4001
        jg loc_9FD9                             ; CS:9FB6  7F21
        cmp ax, 0FFF0h                          ; CS:9FB8  3DF0FF
        jl loc_9FD9                             ; CS:9FBB  7C1C
        cmp bx, 0C0h                            ; CS:9FBD  81FBC000
        jg loc_9FD9                             ; CS:9FC1  7F16
        cmp bx, 0FFF0h                          ; CS:9FC3  83FBF0
        jl loc_9FD9                             ; CS:9FC6  7C11
        cmp word ptr [di], 0                    ; CS:9FC8  833D00
        jns loc_9FD6                            ; CS:9FCB  7909
        neg word ptr [di]                       ; CS:9FCD  F71D
        call proj_stamp_occ_grid                ; CS:9FCF  E8E407
        neg word ptr [di]                       ; CS:9FD2  F71D
        jmp short loc_9FD9                      ; CS:9FD4  EB03
loc_9FD6:
        call proj_stamp_occ_grid                ; CS:9FD6  E8DD07
loc_9FD9:
        pop si                                  ; CS:9FD9  5E
        mov cx, [si+4]                          ; CS:9FDA  8B4C04
        add cx, [si+0Ch]                        ; CS:9FDD  034C0C
        mov [g_blit_x], ax                      ; CS:9FE0  A30400
        mov [g_blit_y], bx                      ; CS:9FE3  891E0600
        mov [g_blit_sprite_id], cx              ; CS:9FE7  890E0800
        push si                                 ; CS:9FEB  56
        call gfx_thunk_blit_spr2                ; CS:9FEC  E87F95
        pop si                                  ; CS:9FEF  5E
        pop di                                  ; CS:9FF0  5F
        pop cx                                  ; CS:9FF1  59
loc_9FF2:
        add di, 8                               ; CS:9FF2  83C708
        dec cl                                  ; CS:9FF5  FEC9
        cmp cl, 6                               ; CS:9FF7  80F906
        jng loc_9FFF                            ; CS:9FFA  7E03
        jmp loc_9EFA                            ; CS:9FFC  E9FBFE
loc_9FFF:
        inc byte ptr [si+4]                     ; CS:9FFF  FE4404
        and byte ptr [si+4], 3                  ; CS:A002  80640403
        ret                                     ; CS:A006  C3
loc_A007:
        mov word ptr [di], 0                    ; CS:A007  C7050000
        jmp short loc_9FF2                      ; CS:A00B  EBE5
loc_A00D:
        push si                                 ; CS:A00D  56
        mov si, 8B4Ch                           ; CS:A00E  BE4C8B
        mov cx, 14h                             ; CS:A011  B91400
loc_A014:
        cmp word ptr [si], 0                    ; CS:A014  833C00
        js loc_A022                             ; CS:A017  7809
        add si, 0Ch                             ; CS:A019  83C60C
        loop loc_A014                           ; CS:A01C  E2F6
        pop si                                  ; CS:A01E  5E
        pop cx                                  ; CS:A01F  59
        jmp short loc_A007                      ; CS:A020  EBE5
loc_A022:
        mov word ptr [si], 0                    ; CS:A022  C7040000
        add si, 2                               ; CS:A026  83C602
        mov ax, [di+2]                          ; CS:A029  8B4502
        mov [si], ax                            ; CS:A02C  8904
        add si, 2                               ; CS:A02E  83C602
        mov ax, [di+4]                          ; CS:A031  8B4504
        mov [si], ax                            ; CS:A034  8904
        add si, 2                               ; CS:A036  83C602
        mov al, [di+7]                          ; CS:A039  8A4507
        cbw                                     ; CS:A03C  98
        mov [si], ax                            ; CS:A03D  8904
        add si, 2                               ; CS:A03F  83C602
        mov al, [di+6]                          ; CS:A042  8A4506
        cbw                                     ; CS:A045  98
        mov [si], ax                            ; CS:A046  8904
        add si, 2                               ; CS:A048  83C602
        mov word ptr [si], 3Ah                  ; CS:A04B  C7043A00
        inc byte ptr [33Bh]                     ; CS:A04F  FE063B03
        pop si                                  ; CS:A053  5E
        pop cx                                  ; CS:A054  59
        jmp short loc_A007                      ; CS:A055  EBB0
loc_A057:
        ret                                     ; CS:A057  C3

; -----------------------------------------------------------------------------
; proj_mover_time_bomb  (CS:0xA058-0xA460)
; Time-bomb projectile mover (`dir` field is a countdown fuse). Applies gravity
; & vx decay on identical (fuse+2)&3 ticks; SFX 0x0609 bounce, 0x1022 blast.
; Ref: docs/combat-and-projectiles.md [PROVEN]
; -----------------------------------------------------------------------------
proj_mover_time_bomb:
        mov [ss:424h], si                       ; CS:A058  3689362404
        cmp word ptr [di], 0                    ; CS:A05D  833D00
        jz loc_A057                             ; CS:A060  74F5
        mov ax, [di+2]                          ; CS:A062  8B4502
        mov bx, [di+4]                          ; CS:A065  8B5D04
        mov dx, [di+6]                          ; CS:A068  8B5506
        cmp dx, 0                               ; CS:A06B  83FA00
        jns loc_A073                            ; CS:A06E  7903
        jmp loc_A273                            ; CS:A070  E90002
loc_A073:
        mov si, 5004h                           ; CS:A073  BE0450
        mov cx, ax                              ; CS:A076  8BC8
        and cx, 0FFE0h                          ; CS:A078  83E1E0
        sar cx, 1                               ; CS:A07B  D1F9
        sar cx, 1                               ; CS:A07D  D1F9
        sar cx, 1                               ; CS:A07F  D1F9
        sar cx, 1                               ; CS:A081  D1F9
        sar cx, 1                               ; CS:A083  D1F9
        add si, cx                              ; CS:A085  03F1
        mov cx, bx                              ; CS:A087  8BCB
        and cx, 0FFF0h                          ; CS:A089  83E1F0
        shl cx, 1                               ; CS:A08C  D1E1
        shl cx, 1                               ; CS:A08E  D1E1
        shl cx, 1                               ; CS:A090  D1E1
        add si, cx                              ; CS:A092  03F1
        cmp word ptr [1C8h], 0                  ; CS:A094  833EC80100
        jnz loc_A09E                            ; CS:A099  7503
        jmp loc_A188                            ; CS:A09B  E9EA00
loc_A09E:
        mov cx, dx                              ; CS:A09E  8BCA
        add dx, 2                               ; CS:A0A0  83C202
        and dx, 3                               ; CS:A0A3  83E203
        jnz loc_A0B9                            ; CS:A0A6  7511
        inc word ptr [1CAh]                     ; CS:A0A8  FF06CA01
        cmp word ptr [1CAh], 4                  ; CS:A0AC  833ECA0104
        jng loc_A0B9                            ; CS:A0B1  7E06
        mov word ptr [1CAh], 4                  ; CS:A0B3  C706CA010400
loc_A0B9:
        mov cx, bx                              ; CS:A0B9  8BCB
        mov bp, bx                              ; CS:A0BB  8BEB
        add cx, [1CAh]                          ; CS:A0BD  030ECA01
        and cx, 0FFF0h                          ; CS:A0C1  83E1F0
        and bp, 0FFF0h                          ; CS:A0C4  83E5F0
        cmp cx, bp                              ; CS:A0C7  3BCD
        jz loc_A118                             ; CS:A0C9  744D
        cmp byte ptr [si+100h], 1               ; CS:A0CB  80BC000101
        jnz loc_A0D9                            ; CS:A0D0  7507
        cmp byte ptr [si+80h], 1                ; CS:A0D2  80BC800001
        jnz loc_A0F1                            ; CS:A0D7  7518
loc_A0D9:
        mov cx, ax                              ; CS:A0D9  8BC8
        and cx, 1Fh                             ; CS:A0DB  83E11F
        cmp cx, 10h                             ; CS:A0DE  83F910
        jl loc_A118                             ; CS:A0E1  7C35
        cmp byte ptr [si+101h], 1               ; CS:A0E3  80BC010101
        jnz loc_A118                            ; CS:A0E8  752E
        cmp byte ptr [si+81h], 1                ; CS:A0EA  80BC810001
        jz loc_A118                             ; CS:A0EF  7427
loc_A0F1:
        add bx, [1CAh]                          ; CS:A0F1  031ECA01
        and bx, 0FFF0h                          ; CS:A0F5  83E3F0
        mov [di+4], bx                          ; CS:A0F8  895D04
        mov word ptr [1C8h], 0                  ; CS:A0FB  C706C8010000
        mov word ptr [1CAh], 0                  ; CS:A101  C706CA010000
        mov word ptr [1CCh], 0                  ; CS:A107  C706CC010000
        push ax                                 ; CS:A10D  50
        mov ax, 609h                            ; CS:A10E  B80906
        call snd_play_sfx_thunk                 ; CS:A111  E8B681
        pop ax                                  ; CS:A114  58
        jmp loc_A24D                            ; CS:A115  E93501
loc_A118:
        add bx, [1CAh]                          ; CS:A118  031ECA01
        mov cx, ax                              ; CS:A11C  8BC8
        add ax, [1C8h]                          ; CS:A11E  0306C801
        cmp word ptr [1C8h], 0                  ; CS:A122  833EC80100
        js loc_A176                             ; CS:A127  784D
        mov cx, dx                              ; CS:A129  8BCA
        and cx, 3                               ; CS:A12B  83E103
        jnz loc_A134                            ; CS:A12E  7504
        dec word ptr [1C8h]                     ; CS:A130  FF0EC801
loc_A134:
        mov si, 5004h                           ; CS:A134  BE0450
        mov cx, ax                              ; CS:A137  8BC8
        add cx, 0Fh                             ; CS:A139  83C10F
loc_A13C:
        and cx, 0FFE0h                          ; CS:A13C  83E1E0
        sar cx, 1                               ; CS:A13F  D1F9
        sar cx, 1                               ; CS:A141  D1F9
        sar cx, 1                               ; CS:A143  D1F9
        sar cx, 1                               ; CS:A145  D1F9
        sar cx, 1                               ; CS:A147  D1F9
        add si, cx                              ; CS:A149  03F1
        mov cx, bx                              ; CS:A14B  8BCB
        and cx, 0FFF0h                          ; CS:A14D  83E1F0
        shl cx, 1                               ; CS:A150  D1E1
        shl cx, 1                               ; CS:A152  D1E1
        shl cx, 1                               ; CS:A154  D1E1
        add si, cx                              ; CS:A156  03F1
        cmp byte ptr [si], 1                    ; CS:A158  803C01
        jz loc_A164                             ; CS:A15B  7407
        cmp byte ptr [si+80h], 1                ; CS:A15D  80BC800001
        jnz loc_A170                            ; CS:A162  750C
loc_A164:
        push ax                                 ; CS:A164  50
        mov ax, 609h                            ; CS:A165  B80906
        call snd_play_sfx_thunk                 ; CS:A168  E85F81
        pop ax                                  ; CS:A16B  58
        neg word ptr [1C8h]                     ; CS:A16C  F71EC801
loc_A170:
        mov [di+4], bx                          ; CS:A170  895D04
        jmp loc_A24D                            ; CS:A173  E9D700
loc_A176:
        mov cx, dx                              ; CS:A176  8BCA
        and cx, 3                               ; CS:A178  83E103
        jnz loc_A181                            ; CS:A17B  7504
        inc word ptr [1C8h]                     ; CS:A17D  FF06C801
loc_A181:
        mov si, 5004h                           ; CS:A181  BE0450
        mov cx, ax                              ; CS:A184  8BC8
        jmp short loc_A13C                      ; CS:A186  EBB4
loc_A188:
        cmp word ptr [1CCh], 0                  ; CS:A188  833ECC0100
        js loc_A1EC                             ; CS:A18D  785D
        jnz loc_A194                            ; CS:A18F  7503
        jmp loc_A24D                            ; CS:A191  E9B900
loc_A194:
        mov si, 0DF2Ch                          ; CS:A194  BE2CDF
        mov cx, [1CCh]                          ; CS:A197  8B0ECC01
        cmp cx, 64h                             ; CS:A19B  83F964
        jz loc_A1D7                             ; CS:A19E  7437
        push si                                 ; CS:A1A0  56
        mov si, 5450h                           ; CS:A1A1  BE5054
        add si, cx                              ; CS:A1A4  03F1
        cmp byte ptr [ss:si], 0                 ; CS:A1A6  36803C00
        jz loc_A1B4                             ; CS:A1AA  7408
        push ax                                 ; CS:A1AC  50
        mov ax, 609h                            ; CS:A1AD  B80906
        call snd_play_sfx_thunk                 ; CS:A1B0  E81781
        pop ax                                  ; CS:A1B3  58
loc_A1B4:
        pop si                                  ; CS:A1B4  5E
        add si, cx                              ; CS:A1B5  03F1
        push ax                                 ; CS:A1B7  50
        mov al, [si]                            ; CS:A1B8  8A04
        cbw                                     ; CS:A1BA  98
        mov bp, ax                              ; CS:A1BB  8BE8
        pop ax                                  ; CS:A1BD  58
        add bx, bp                              ; CS:A1BE  03DD
loc_A1C0:
        mov [di+4], bx                          ; CS:A1C0  895D04
        inc word ptr [1CCh]                     ; CS:A1C3  FF06CC01
        cmp cx, 17h                             ; CS:A1C7  83F917
        jnl loc_A1CF                            ; CS:A1CA  7D03
        jmp loc_A24D                            ; CS:A1CC  E97E00
loc_A1CF:
        mov word ptr [1CCh], 0                  ; CS:A1CF  C706CC010000
        jmp short loc_A24D                      ; CS:A1D5  EB76
loc_A1D7:
        push ax                                 ; CS:A1D7  50
        mov ax, 609h                            ; CS:A1D8  B80906
        call snd_play_sfx_thunk                 ; CS:A1DB  E8EC80
        pop ax                                  ; CS:A1DE  58
        mov word ptr [1CCh], 0                  ; CS:A1DF  C706CC010000
        sub bx, 4                               ; CS:A1E5  83EB04
        xor cx, cx                              ; CS:A1E8  33C9
        jmp short loc_A1C0                      ; CS:A1EA  EBD4
loc_A1EC:
        add bx, [1CAh]                          ; CS:A1EC  031ECA01
        mov si, 5004h                           ; CS:A1F0  BE0450
        mov cx, ax                              ; CS:A1F3  8BC8
        and cx, 0FFE0h                          ; CS:A1F5  83E1E0
        sar cx, 1                               ; CS:A1F8  D1F9
        sar cx, 1                               ; CS:A1FA  D1F9
        sar cx, 1                               ; CS:A1FC  D1F9
        sar cx, 1                               ; CS:A1FE  D1F9
        sar cx, 1                               ; CS:A200  D1F9
        add si, cx                              ; CS:A202  03F1
        mov cx, bx                              ; CS:A204  8BCB
        and cx, 0FFF0h                          ; CS:A206  83E1F0
        shl cx, 1                               ; CS:A209  D1E1
        shl cx, 1                               ; CS:A20B  D1E1
        shl cx, 1                               ; CS:A20D  D1E1
        add si, cx                              ; CS:A20F  03F1
        cmp byte ptr [si+80h], 1                ; CS:A211  80BC800001
        jnz loc_A21D                            ; CS:A216  7505
        cmp byte ptr [si], 1                    ; CS:A218  803C01
        jnz loc_A234                            ; CS:A21B  7517
loc_A21D:
        mov cx, ax                              ; CS:A21D  8BC8
        and cx, 1Fh                             ; CS:A21F  83E11F
        cmp cx, 0Fh                             ; CS:A222  83F90F
        jng loc_A248                            ; CS:A225  7E21
        cmp byte ptr [si+81h], 1                ; CS:A227  80BC810001
        jnz loc_A248                            ; CS:A22C  751A
        cmp byte ptr [si+1], 1                  ; CS:A22E  807C0101
        jz loc_A248                             ; CS:A232  7414
loc_A234:
        and bx, 0FFF0h                          ; CS:A234  83E3F0
        mov [di+4], bx                          ; CS:A237  895D04
        mov word ptr [1CAh], 0                  ; CS:A23A  C706CA010000
        mov word ptr [1CCh], 64h                ; CS:A240  C706CC016400
        jmp short loc_A24D                      ; CS:A246  EB05
loc_A248:
        mov [di+4], bx                          ; CS:A248  895D04
        jmp short loc_A24D                      ; CS:A24B  EB00
loc_A24D:
        mov [di+2], ax                          ; CS:A24D  894502
        sub ax, [g_cam_x]                       ; CS:A250  2B060A00
        sub bx, [g_cam_y]                       ; CS:A254  2B1E0C00
        mov cx, dx                              ; CS:A258  8BCA
        and dx, 3                               ; CS:A25A  83E203
        add dx, 153h                            ; CS:A25D  81C25301
        dec word ptr [di+6]                     ; CS:A261  FF4D06
        mov [g_blit_x], ax                      ; CS:A264  A30400
        mov [g_blit_y], bx                      ; CS:A267  891E0600
        mov [g_blit_sprite_id], dx              ; CS:A26B  89160800
        call gfx_thunk_blit_spr2                ; CS:A26F  E8FC92
        ret                                     ; CS:A272  C3
loc_A273:
        cmp dx, 0FFFFh                          ; CS:A273  83FAFF
        jz loc_A27B                             ; CS:A276  7403
        jmp loc_A326                            ; CS:A278  E9AB00
loc_A27B:
        push ax                                 ; CS:A27B  50
        mov ax, 1022h                           ; CS:A27C  B82210
        call snd_play_sfx_thunk                 ; CS:A27F  E84880
        pop ax                                  ; CS:A282  58
        mov si, 8EDAh                           ; CS:A283  BEDA8E
        mov cx, 0Ah                             ; CS:A286  B90A00
loc_A289:
        mov word ptr [si+8], 0FFFFh             ; CS:A289  C74408FFFF
        add si, 0Ah                             ; CS:A28E  83C60A
        loop loc_A289                           ; CS:A291  E2F6
        sub si, 64h                             ; CS:A293  83EE64
        push si                                 ; CS:A296  56
        mov si, [ss:424h]                       ; CS:A297  368B362404
        mov cx, [si+8]                          ; CS:A29C  8B4C08
        sub cx, [si+6]                          ; CS:A29F  2B4C06
        pop si                                  ; CS:A2A2  5E
        jz loc_A2AB                             ; CS:A2A3  7406
        mov bp, 52E2h                           ; CS:A2A5  BDE252  | slot GFX_LOGIC_SPAWN_PARTICLE
        call dword ptr [bp+0]                   ; CS:A2A8  FF5E00
loc_A2AB:
        push ax                                 ; CS:A2AB  50
        push bx                                 ; CS:A2AC  53
        sub ax, 8                               ; CS:A2AD  2D0800
        sub bx, 10h                             ; CS:A2B0  83EB10
        mov si, 8F3Eh                           ; CS:A2B3  BE3E8F
        mov cx, 7                               ; CS:A2B6  B90700
        mov bp, 0FFF4h                          ; CS:A2B9  BDF4FF
        sub bx, 7Eh                             ; CS:A2BC  83EB7E
loc_A2BF:
        mov [si], ax                            ; CS:A2BF  8904
        add si, 2                               ; CS:A2C1  83C602
        mov [si], bx                            ; CS:A2C4  891C
        add si, 2                               ; CS:A2C6  83C602
        mov [si], bp                            ; CS:A2C9  892C
        add si, 2                               ; CS:A2CB  83C602
        add bx, 15h                             ; CS:A2CE  83C315
        add bp, 2                               ; CS:A2D1  83C502
        loop loc_A2BF                           ; CS:A2D4  E2E9
        pop bx                                  ; CS:A2D6  5B
        pop ax                                  ; CS:A2D7  58
        dec word ptr [di+6]                     ; CS:A2D8  FF4D06
        push si                                 ; CS:A2DB  56
        mov si, [ss:424h]                       ; CS:A2DC  368B362404
        mov dx, [si+8]                          ; CS:A2E1  8B5408
        sub dx, [si+6]                          ; CS:A2E4  2B5406
        pop si                                  ; CS:A2E7  5E
        add dx, 2                               ; CS:A2E8  83C202
        mov cx, 7                               ; CS:A2EB  B90700
        mov bp, 0D8F0h                          ; CS:A2EE  BDF0D8
loc_A2F1:
        dec dx                                  ; CS:A2F1  4A
        jns loc_A2F7                            ; CS:A2F2  7903
        mov [si-2], bp                          ; CS:A2F4  896CFE
loc_A2F7:
        sub si, 6                               ; CS:A2F7  83EE06
        loop loc_A2F1                           ; CS:A2FA  E2F5
        push ax                                 ; CS:A2FC  50
        push bx                                 ; CS:A2FD  53
        push cx                                 ; CS:A2FE  51
        push dx                                 ; CS:A2FF  52
        push bp                                 ; CS:A300  55
        push si                                 ; CS:A301  56
        push di                                 ; CS:A302  57
        push es                                 ; CS:A303  06
        push ds                                 ; CS:A304  1E
        mov cx, 0A31Dh                          ; CS:A305  B91DA3
        push cx                                 ; CS:A308  51
        push cx                                 ; CS:A309  51
        mov cx, ax                              ; CS:A30A  8BC8
        mov dx, bx                              ; CS:A30C  8BD3
        sub ax, 10h                             ; CS:A30E  2D1000
        sub bx, 14h                             ; CS:A311  83EB14
        add cx, 10h                             ; CS:A314  83C110
        add dx, 4                               ; CS:A317  83C204
        jmp 3BE8h                               ; CS:A31A  E9CB98
        pop ds                                  ; CS:A31D  1F
        pop es                                  ; CS:A31E  07
        pop di                                  ; CS:A31F  5F
        pop si                                  ; CS:A320  5E
        pop bp                                  ; CS:A321  5D
        pop dx                                  ; CS:A322  5A
        pop cx                                  ; CS:A323  59
        pop bx                                  ; CS:A324  5B
        pop ax                                  ; CS:A325  58
loc_A326:
        mov si, 8EDAh                           ; CS:A326  BEDA8E
        mov cx, 0Ah                             ; CS:A329  B90A00
        mov bp, 0                               ; CS:A32C  BD0000
loc_A32F:
        mov ax, [si+8]                          ; CS:A32F  8B4408
        mov dx, [si+6]                          ; CS:A332  8B5406
        cmp ax, 0                               ; CS:A335  3D0000
        js loc_A3B6                             ; CS:A338  787C
        inc bp                                  ; CS:A33A  45
        inc ax                                  ; CS:A33B  40
        cmp ax, 3                               ; CS:A33C  3D0300
        jl loc_A344                             ; CS:A33F  7C03
        xor ax, ax                              ; CS:A341  33C0
        inc dx                                  ; CS:A343  42
loc_A344:
        mov [si+8], ax                          ; CS:A344  894408
        mov [si+6], dx                          ; CS:A347  895406
        mov ax, [si]                            ; CS:A34A  8B04
        mov bx, [si+2]                          ; CS:A34C  8B5C02
        add ax, [si+4]                          ; CS:A34F  034404
        add bx, dx                              ; CS:A352  03DA
        mov [si], ax                            ; CS:A354  8904
        mov [si+2], bx                          ; CS:A356  895C02
        sub ax, [g_cam_x]                       ; CS:A359  2B060A00
        sub bx, [g_cam_y]                       ; CS:A35D  2B1E0C00
        cmp ax, 15Fh                            ; CS:A361  3D5F01
        jg loc_A376                             ; CS:A364  7F10
        cmp ax, 0FFF8h                          ; CS:A366  3DF8FF
        jl loc_A376                             ; CS:A369  7C0B
        cmp bx, 0FFF8h                          ; CS:A36B  83FBF8
        jl loc_A376                             ; CS:A36E  7C06
        cmp bx, 0BFh                            ; CS:A370  81FBBF00
        jng loc_A380                            ; CS:A374  7E0A
loc_A376:
        mov word ptr [si+8], 0FFFFh             ; CS:A376  C74408FFFF
        add si, 0Ah                             ; CS:A37B  83C60A
        jmp short loc_A3B9                      ; CS:A37E  EB39
loc_A380:
        mov dx, [si+8]                          ; CS:A380  8B5408
        add dx, 4Dh                             ; CS:A383  83C24D
        push cx                                 ; CS:A386  51
        push di                                 ; CS:A387  57
        push bp                                 ; CS:A388  55
        push si                                 ; CS:A389  56
        mov [g_blit_x], ax                      ; CS:A38A  A30400
        mov [g_blit_y], bx                      ; CS:A38D  891E0600
        mov [g_blit_sprite_id], dx              ; CS:A391  89160800
        mov si, [ss:424h]                       ; CS:A395  368B362404
        call proj_stamp_occ_grid                ; CS:A39A  E81904
        cmp word ptr [di], 0                    ; CS:A39D  833D00
        jnz loc_A3AF                            ; CS:A3A0  750D
        mov word ptr [di], 1                    ; CS:A3A2  C7050100
        pop si                                  ; CS:A3A6  5E
        push si                                 ; CS:A3A7  56
        mov word ptr [si+8], 0FFFFh             ; CS:A3A8  C74408FFFF
        jmp short loc_A3B2                      ; CS:A3AD  EB03
loc_A3AF:
        call gfx_thunk_blit_spr2                ; CS:A3AF  E8BC91
loc_A3B2:
        pop si                                  ; CS:A3B2  5E
        pop bp                                  ; CS:A3B3  5D
        pop di                                  ; CS:A3B4  5F
        pop cx                                  ; CS:A3B5  59
loc_A3B6:
        add si, 0Ah                             ; CS:A3B6  83C60A
loc_A3B9:
        loop loc_A3BD                           ; CS:A3B9  E202
        jmp short loc_A3C0                      ; CS:A3BB  EB03
loc_A3BD:
        jmp loc_A32F                            ; CS:A3BD  E96FFF
loc_A3C0:
        mov si, 8F3Eh                           ; CS:A3C0  BE3E8F
        mov dx, 6                               ; CS:A3C3  BA0600
loc_A3C6:
        lodsw                                   ; CS:A3C6  AD
        mov bx, [si]                            ; CS:A3C7  8B1C
        add si, 2                               ; CS:A3C9  83C602
        mov cx, [si]                            ; CS:A3CC  8B0C
        add si, 2                               ; CS:A3CE  83C602
        cmp cx, 0                               ; CS:A3D1  83F900
        js loc_A405                             ; CS:A3D4  782F
        inc bp                                  ; CS:A3D6  45
        sub ax, [g_cam_x]                       ; CS:A3D7  2B060A00
        sub bx, [g_cam_y]                       ; CS:A3DB  2B1E0C00
        add cx, 6Ch                             ; CS:A3DF  83C16C
        push dx                                 ; CS:A3E2  52
        push di                                 ; CS:A3E3  57
        push si                                 ; CS:A3E4  56
        push bp                                 ; CS:A3E5  55
        mov [g_blit_x], ax                      ; CS:A3E6  A30400
        mov [g_blit_y], bx                      ; CS:A3E9  891E0600
        mov [g_blit_sprite_id], cx              ; CS:A3ED  890E0800
        call loc_A8B8                           ; CS:A3F1  E8C404
        cmp word ptr [g_sfx_loop_timer], 0      ; CS:A3F4  833E720100
        jnz loc_A3FE                            ; CS:A3F9  7503
        call loc_A421                           ; CS:A3FB  E82300
loc_A3FE:
        call gfx_thunk_blit_spr1                ; CS:A3FE  E86891
        pop bp                                  ; CS:A401  5D
        pop si                                  ; CS:A402  5E
        pop di                                  ; CS:A403  5F
        pop dx                                  ; CS:A404  5A
loc_A405:
        inc word ptr [si-2]                     ; CS:A405  FF44FE
        cmp word ptr [si-2], 7                  ; CS:A408  837CFE07
        jl loc_A413                             ; CS:A40C  7C05
        mov word ptr [si-2], 0FF9Ch             ; CS:A40E  C744FE9CFF
loc_A413:
        dec dx                                  ; CS:A413  4A
        jns loc_A3C6                            ; CS:A414  79B0
        cmp bp, 0                               ; CS:A416  83FD00
        jz loc_A41C                             ; CS:A419  7401
        ret                                     ; CS:A41B  C3
loc_A41C:
        mov word ptr [di], 0                    ; CS:A41C  C7050000
loc_A420:
        ret                                     ; CS:A420  C3
loc_A421:
        mov dx, [g_blit_sprite_id]              ; CS:A421  8B160800
        and dx, 3                               ; CS:A425  83E203
        jnz loc_A420                            ; CS:A428  75F6
        mov cx, [g_hero_x]                      ; CS:A42A  8B0E7A01
        mov dx, [g_hero_y]                      ; CS:A42E  8B167C01
        sub cx, [g_cam_x]                       ; CS:A432  2B0E0A00
        sub dx, [g_cam_y]                       ; CS:A436  2B160C00
        add cx, 10h                             ; CS:A43A  83C110
        add dx, 19h                             ; CS:A43D  83C219
        sub ax, 0Bh                             ; CS:A440  2D0B00
        sub bx, 14h                             ; CS:A443  83EB14
        cmp ax, cx                              ; CS:A446  3BC1
        jg loc_A460                             ; CS:A448  7F16
        cmp bx, dx                              ; CS:A44A  3BDA
        jg loc_A460                             ; CS:A44C  7F12
        add ax, 36h                             ; CS:A44E  053600
        add bx, 48h                             ; CS:A451  83C348
        cmp ax, cx                              ; CS:A454  3BC1
        jl loc_A460                             ; CS:A456  7C08
        cmp bx, dx                              ; CS:A458  3BDA
        jl loc_A460                             ; CS:A45A  7C04
        dec word ptr [g_hero_hp]                ; CS:A45C  FF0E9201
loc_A460:
        ret                                     ; CS:A460  C3

; -----------------------------------------------------------------------------
; starburst_potion_launch  (CS:0xA461-0xA632)
; Launches starburst potion chain reaction projectiles around the hero.
; Ref: docs/consumables-and-treasure.md [PROVEN]
; -----------------------------------------------------------------------------
starburst_potion_launch:
        push ds                                 ; CS:A461  1E
        pop es                                  ; CS:A462  07
        cmp byte ptr [34Dh], 0                  ; CS:A463  803E4D0300
        jz loc_A473                             ; CS:A468  7409
        cmp word ptr [1D6h], 0BEh               ; CS:A46A  813ED601BE00
        jl loc_A473                             ; CS:A470  7C01
        ret                                     ; CS:A472  C3
loc_A473:
        mov di, 8CFAh                           ; CS:A473  BFFA8C
        mov si, 0DD00h                          ; CS:A476  BE00DD
        mov cx, 50h                             ; CS:A479  B95000
        mov dl, 7                               ; CS:A47C  B207
        mov bp, 6                               ; CS:A47E  BD0600
loc_A481:
        cmp word ptr [di], 0                    ; CS:A481  833D00
        js loc_A48C                             ; CS:A484  7806
        add di, bp                              ; CS:A486  03FD
        loop loc_A481                           ; CS:A488  E2F7
        jmp short loc_A4B0                      ; CS:A48A  EB24
loc_A48C:
        stosw                                   ; CS:A48C  AB
        mov [di], bx                            ; CS:A48D  891D
        add di, 2                               ; CS:A48F  83C702
        movsw                                   ; CS:A492  A5
        cmp byte ptr [34Dh], 0                  ; CS:A493  803E4D0300
        js loc_A4AA                             ; CS:A498  7810
        mov word ptr [1D6h], 0                  ; CS:A49A  C706D6010000
        mov byte ptr [34Dh], 0FFh               ; CS:A4A0  C6064D03FF
        mov byte ptr [374h], 0F6h               ; CS:A4A5  C6067403F6
loc_A4AA:
        dec dl                                  ; CS:A4AA  FECA
        js loc_A4B0                             ; CS:A4AC  7802
        loop loc_A481                           ; CS:A4AE  E2D1
loc_A4B0:
        push ax                                 ; CS:A4B0  50
        mov ax, 1427h                           ; CS:A4B1  B82714
        call snd_play_sfx_thunk                 ; CS:A4B4  E8137E
        pop ax                                  ; CS:A4B7  58
        ret                                     ; CS:A4B8  C3
loc_A4B9:
        add si, 6                               ; CS:A4B9  83C606
        loop loc_A4F3                           ; CS:A4BC  E235
        jmp loc_A599                            ; CS:A4BE  E9D800
loc_A4C1:
        cmp byte ptr [34Dh], 0                  ; CS:A4C1  803E4D0300
        js loc_A4C9                             ; CS:A4C6  7801
        ret                                     ; CS:A4C8  C3
loc_A4C9:
        add word ptr [1D6h], 2                  ; CS:A4C9  8306D60102
        inc byte ptr [374h]                     ; CS:A4CE  FE067403
        inc byte ptr [349h]                     ; CS:A4D2  FE064903
        cmp byte ptr [349h], 3                  ; CS:A4D6  803E490303
        jl loc_A4E2                             ; CS:A4DB  7C05
        mov byte ptr [349h], 0                  ; CS:A4DD  C606490300
loc_A4E2:
        inc word ptr [1D4h]                     ; CS:A4E2  FF06D401
        and word ptr [1D4h], 7                  ; CS:A4E6  8326D40107
        mov si, 8CFAh                           ; CS:A4EB  BEFA8C
        mov cx, 50h                             ; CS:A4EE  B95000
        sub bp, bp                              ; CS:A4F1  2BED
loc_A4F3:
        cmp word ptr [si], 0                    ; CS:A4F3  833C00
        js loc_A4B9                             ; CS:A4F6  78C1
        inc bp                                  ; CS:A4F8  45
        lodsw                                   ; CS:A4F9  AD
        mov bx, ax                              ; CS:A4FA  8BD8
        lodsw                                   ; CS:A4FC  AD
        mov dx, ax                              ; CS:A4FD  8BD0
        lodsb                                   ; CS:A4FF  AC
        cbw                                     ; CS:A500  98
        add bx, ax                              ; CS:A501  03D8
        lodsb                                   ; CS:A503  AC
        cbw                                     ; CS:A504  98
        add dx, ax                              ; CS:A505  03D0
        mov [si-6], bx                          ; CS:A507  895CFA
        mov [si-4], dx                          ; CS:A50A  8954FC
        cmp word ptr [1D4h], 0                  ; CS:A50D  833ED40100
        jnz loc_A517                            ; CS:A512  7503
        inc byte ptr [si-1]                     ; CS:A514  FE44FF
loc_A517:
        mov al, [349h]                          ; CS:A517  A04903
        xor ah, ah                              ; CS:A51A  32E4
        add ax, 4Dh                             ; CS:A51C  054D00
        sub bx, [g_cam_x]                       ; CS:A51F  2B1E0A00
        sub dx, [g_cam_y]                       ; CS:A523  2B160C00
        cmp bx, 15Fh                            ; CS:A527  81FB5F01
        jg loc_A53D                             ; CS:A52B  7F10
        cmp bx, 0FFF8h                          ; CS:A52D  83FBF8
        jl loc_A53D                             ; CS:A530  7C0B
        cmp dx, 0FFF8h                          ; CS:A532  83FAF8
        jl loc_A53D                             ; CS:A535  7C06
        cmp dx, 0BFh                            ; CS:A537  81FABF00
        jng loc_A546                            ; CS:A53B  7E09
loc_A53D:
        mov word ptr [si-6], 0FFFFh             ; CS:A53D  C744FAFFFF
        loop loc_A4F3                           ; CS:A542  E2AF
        jmp short loc_A599                      ; CS:A544  EB53
loc_A546:
        push bp                                 ; CS:A546  55
        push cx                                 ; CS:A547  51
        push si                                 ; CS:A548  56
        mov di, 0DCFEh                          ; CS:A549  BFFEDC
        mov [g_blit_x], bx                      ; CS:A54C  891E0400
        mov [g_blit_y], dx                      ; CS:A550  89160600
        mov [g_blit_sprite_id], ax              ; CS:A554  A30800
        mov ax, 0A563h                          ; CS:A557  B863A5
        push ax                                 ; CS:A55A  50
        push si                                 ; CS:A55B  56
        mov ax, bx                              ; CS:A55C  8BC3
        mov bx, dx                              ; CS:A55E  8BDA
        jmp loc_A860                            ; CS:A560  E9FD02
        call gfx_thunk_blit_spr2                ; CS:A563  E80890
        pop si                                  ; CS:A566  5E
        push si                                 ; CS:A567  56
        cmp byte ptr [374h], 0                  ; CS:A568  803E740300
        js loc_A58F                             ; CS:A56D  7820
        call 3836h                              ; CS:A56F  E8C492
        pop si                                  ; CS:A572  5E
        push si                                 ; CS:A573  56
        mov dx, 0BEh                            ; CS:A574  BABE00
        sub dx, [1D6h]                          ; CS:A577  2B16D601
        shl dx, 1                               ; CS:A57B  D1E2
        cmp ax, dx                              ; CS:A57D  3BC2
        ja loc_A58F                             ; CS:A57F  770E
        mov byte ptr [374h], 0F6h               ; CS:A581  C6067403F6
        mov ax, [si-6]                          ; CS:A586  8B44FA
        mov bx, [si-4]                          ; CS:A589  8B5CFC
        call starburst_potion_launch            ; CS:A58C  E8D2FE
loc_A58F:
        pop si                                  ; CS:A58F  5E
        pop cx                                  ; CS:A590  59
        pop bp                                  ; CS:A591  5D
        loop loc_A596                           ; CS:A592  E202
        jmp short loc_A599                      ; CS:A594  EB03
loc_A596:
        jmp loc_A4F3                            ; CS:A596  E95AFF
loc_A599:
        cmp bp, 0                               ; CS:A599  83FD00
        jz loc_A59F                             ; CS:A59C  7401
        ret                                     ; CS:A59E  C3
loc_A59F:
        mov byte ptr [34Dh], 0                  ; CS:A59F  C6064D0300
        ret                                     ; CS:A5A4  C3
loc_A5A5:
        push ax                                 ; CS:A5A5  50
        push bx                                 ; CS:A5A6  53
        mov si, 5004h                           ; CS:A5A7  BE0450
        and ax, 0FFE0h                          ; CS:A5AA  25E0FF
        and bx, 0FFF0h                          ; CS:A5AD  83E3F0
        sar ax, 1                               ; CS:A5B0  D1F8
        sar ax, 1                               ; CS:A5B2  D1F8
        sar ax, 1                               ; CS:A5B4  D1F8
        sar ax, 1                               ; CS:A5B6  D1F8
        sar ax, 1                               ; CS:A5B8  D1F8
        shl bx, 1                               ; CS:A5BA  D1E3
        shl bx, 1                               ; CS:A5BC  D1E3
        shl bx, 1                               ; CS:A5BE  D1E3
        add si, ax                              ; CS:A5C0  03F0
        add si, bx                              ; CS:A5C2  03F3
        pop bx                                  ; CS:A5C4  5B
        push bx                                 ; CS:A5C5  53
        and bx, 0Fh                             ; CS:A5C6  83E30F
        jz loc_A5D2                             ; CS:A5C9  7407
        cmp byte ptr [si+81h], 1                ; CS:A5CB  80BC810001
        jz loc_A5D6                             ; CS:A5D0  7404
loc_A5D2:
        cmp byte ptr [si+1], 1                  ; CS:A5D2  807C0101
loc_A5D6:
        pop bx                                  ; CS:A5D6  5B
        pop ax                                  ; CS:A5D7  58
        ret                                     ; CS:A5D8  C3
loc_A5D9:
        push ax                                 ; CS:A5D9  50
        push bx                                 ; CS:A5DA  53
        mov si, 5004h                           ; CS:A5DB  BE0450
        and ax, 0FFE0h                          ; CS:A5DE  25E0FF
        and bx, 0FFF0h                          ; CS:A5E1  83E3F0
        sar ax, 1                               ; CS:A5E4  D1F8
        sar ax, 1                               ; CS:A5E6  D1F8
        sar ax, 1                               ; CS:A5E8  D1F8
        sar ax, 1                               ; CS:A5EA  D1F8
        sar ax, 1                               ; CS:A5EC  D1F8
        shl bx, 1                               ; CS:A5EE  D1E3
        shl bx, 1                               ; CS:A5F0  D1E3
        shl bx, 1                               ; CS:A5F2  D1E3
        add si, ax                              ; CS:A5F4  03F0
        add si, bx                              ; CS:A5F6  03F3
        pop bx                                  ; CS:A5F8  5B
        push bx                                 ; CS:A5F9  53
        and bx, 0Fh                             ; CS:A5FA  83E30F
        jz loc_A605                             ; CS:A5FD  7406
        cmp byte ptr [si+7Fh], 1                ; CS:A5FF  807C7F01
        jz loc_A609                             ; CS:A603  7404
loc_A605:
        cmp byte ptr [si-1], 1                  ; CS:A605  807CFF01
loc_A609:
        pop bx                                  ; CS:A609  5B
        pop ax                                  ; CS:A60A  58
        ret                                     ; CS:A60B  C3
loc_A60C:
        push ax                                 ; CS:A60C  50
        push bx                                 ; CS:A60D  53
        mov si, 5004h                           ; CS:A60E  BE0450
        and ax, 0FFE0h                          ; CS:A611  25E0FF
        and bx, 0FFF0h                          ; CS:A614  83E3F0
        sar ax, 1                               ; CS:A617  D1F8
        sar ax, 1                               ; CS:A619  D1F8
        sar ax, 1                               ; CS:A61B  D1F8
        sar ax, 1                               ; CS:A61D  D1F8
        sar ax, 1                               ; CS:A61F  D1F8
        shl bx, 1                               ; CS:A621  D1E3
        shl bx, 1                               ; CS:A623  D1E3
        shl bx, 1                               ; CS:A625  D1E3
        add si, ax                              ; CS:A627  03F0
        add si, bx                              ; CS:A629  03F3
        cmp byte ptr [si+80h], 1                ; CS:A62B  80BC800001
        pop bx                                  ; CS:A630  5B
        pop ax                                  ; CS:A631  58
        ret                                     ; CS:A632  C3

sub_A633:
        push es                                 ; CS:A633  06
        push di                                 ; CS:A634  57
        push bp                                 ; CS:A635  55
        push ax                                 ; CS:A636  50
        push bx                                 ; CS:A637  53
        push ds                                 ; CS:A638  1E
        pop es                                  ; CS:A639  07
        mov di, 8B4Ch                           ; CS:A63A  BF4C8B
        mov bp, 13h                             ; CS:A63D  BD1300
loc_A640:
        cmp word ptr [di], 0                    ; CS:A640  833D00
        js loc_A651                             ; CS:A643  780C
        add di, 0Ch                             ; CS:A645  83C70C
        dec bp                                  ; CS:A648  4D
        jns loc_A640                            ; CS:A649  79F5
        pop bx                                  ; CS:A64B  5B
        pop ax                                  ; CS:A64C  58
        pop bp                                  ; CS:A64D  5D
        pop di                                  ; CS:A64E  5F
        pop es                                  ; CS:A64F  07
        ret                                     ; CS:A650  C3
loc_A651:
        mov word ptr [di], 0                    ; CS:A651  C7050000
        add di, 2                               ; CS:A655  83C702
        add ax, [g_cam_x]                       ; CS:A658  03060A00
        add bx, [g_cam_y]                       ; CS:A65C  031E0C00
        stosw                                   ; CS:A660  AB
        mov ax, bx                              ; CS:A661  8BC3
        stosw                                   ; CS:A663  AB
        mov ax, cx                              ; CS:A664  8BC1
        stosw                                   ; CS:A666  AB
        mov ax, dx                              ; CS:A667  8BC2
        stosw                                   ; CS:A669  AB
        mov ax, 3Ah                             ; CS:A66A  B83A00
        stosw                                   ; CS:A66D  AB
        inc byte ptr [33Bh]                     ; CS:A66E  FE063B03
        pop bx                                  ; CS:A672  5B
        pop ax                                  ; CS:A673  58
        pop bp                                  ; CS:A674  5D
        pop di                                  ; CS:A675  5F
        pop es                                  ; CS:A676  07
        ret                                     ; CS:A677  C3

; -----------------------------------------------------------------------------
; proj_mover_magic_axe  (CS:0xA678-0xA7B5)
; Bouncing magic axe projectile mover.
; Ref: docs/combat-and-projectiles.md [PROVEN]
; -----------------------------------------------------------------------------
proj_mover_magic_axe:
        mov bp, 8                               ; CS:A678  BD0800
        mov [ss:426h], si                       ; CS:A67B  3689362604
        mov si, 0DEC6h                          ; CS:A680  BEC6DE
loc_A683:
        cmp word ptr [di], 0                    ; CS:A683  833D00
        jnz loc_A68B                            ; CS:A686  7503
        jmp loc_A77A                            ; CS:A688  E9EF00
loc_A68B:
        mov ax, [di+2]                          ; CS:A68B  8B4502
        mov bx, [di+4]                          ; CS:A68E  8B5D04
        mov cx, [si]                            ; CS:A691  8B0C
        cmp cx, 0                               ; CS:A693  83F900
        js loc_A6B3                             ; CS:A696  781B
        mov dx, ax                              ; CS:A698  8BD0
        and dx, 1Fh                             ; CS:A69A  83E21F
        cmp dx, 0Ch                             ; CS:A69D  83FA0C
        jng loc_A6CC                            ; CS:A6A0  7E2A
        push si                                 ; CS:A6A2  56
        call loc_A5A5                           ; CS:A6A3  E8FFFE
        pop si                                  ; CS:A6A6  5E
        jnz loc_A6CC                            ; CS:A6A7  7523
        mov cx, 0FFFCh                          ; CS:A6A9  B9FCFF
        mov [si], cx                            ; CS:A6AC  890C
        call loc_A7AD                           ; CS:A6AE  E8FC00
        jmp short loc_A6CC                      ; CS:A6B1  EB19
loc_A6B3:
        mov dx, ax                              ; CS:A6B3  8BD0
        and dx, 1Fh                             ; CS:A6B5  83E21F
        cmp dx, 4                               ; CS:A6B8  83FA04
        jnl loc_A6CC                            ; CS:A6BB  7D0F
        push si                                 ; CS:A6BD  56
        call loc_A5D9                           ; CS:A6BE  E818FF
        pop si                                  ; CS:A6C1  5E
        jnz loc_A6CC                            ; CS:A6C2  7508
        mov cx, 4                               ; CS:A6C4  B90400
        mov [si], cx                            ; CS:A6C7  890C
        call loc_A7AD                           ; CS:A6C9  E8E100
loc_A6CC:
        xor dl, dl                              ; CS:A6CC  32D2
        add ax, cx                              ; CS:A6CE  03C1
        add bx, [si+2]                          ; CS:A6D0  035C02
        mov [di+2], ax                          ; CS:A6D3  894502
        mov cx, [si+2]                          ; CS:A6D6  8B4C02
        push si                                 ; CS:A6D9  56
        cmp cx, 0                               ; CS:A6DA  83F900
        js loc_A702                             ; CS:A6DD  7823
        call loc_A60C                           ; CS:A6DF  E82AFF
        jnz loc_A702                            ; CS:A6E2  751E
        cmp byte ptr [si], 1                    ; CS:A6E4  803C01
        jz loc_A702                             ; CS:A6E7  7419
        pop si                                  ; CS:A6E9  5E
        and bx, 0FFF0h                          ; CS:A6EA  83E3F0
        mov dl, 1                               ; CS:A6ED  B201
        neg cx                                  ; CS:A6EF  F7D9
        call loc_A7AD                           ; CS:A6F1  E8B900
        mov [si+2], cx                          ; CS:A6F4  894C02
        cmp cx, 0                               ; CS:A6F7  83F900
        jnz loc_A711                            ; CS:A6FA  7515
        sub word ptr [si+2], 4                  ; CS:A6FC  836C0204
        jmp short loc_A711                      ; CS:A700  EB0F
loc_A702:
        pop si                                  ; CS:A702  5E
        add cx, 2                               ; CS:A703  83C102
        cmp cx, 8                               ; CS:A706  83F908
        jng loc_A70E                            ; CS:A709  7E03
        sub cx, 2                               ; CS:A70B  83E902
loc_A70E:
        mov [si+2], cx                          ; CS:A70E  894C02
loc_A711:
        mov [di+4], bx                          ; CS:A711  895D04
        mov ax, [di+2]                          ; CS:A714  8B4502
        sub ax, [g_cam_x]                       ; CS:A717  2B060A00
        sub bx, [g_cam_y]                       ; CS:A71B  2B1E0C00
        cmp ax, 0FFE0h                          ; CS:A71F  3DE0FF
        jg loc_A727                             ; CS:A722  7F03
        jmp loc_A7A7                            ; CS:A724  E98000
loc_A727:
        cmp bx, 0FFE0h                          ; CS:A727  83FBE0
        jng loc_A7A7                            ; CS:A72A  7E7B
        cmp ax, 140h                            ; CS:A72C  3D4001
        jnl loc_A7A7                            ; CS:A72F  7D76
        cmp bx, 0C0h                            ; CS:A731  81FBC000
        jnl loc_A7A7                            ; CS:A735  7D70
        dec word ptr [si+4]                     ; CS:A737  FF4C04
        js loc_A799                             ; CS:A73A  785D
        mov cx, 1AAh                            ; CS:A73C  B9AA01
        cmp dl, 0                               ; CS:A73F  80FA00
        jnz loc_A763                            ; CS:A742  751F
        push si                                 ; CS:A744  56
        mov si, [ss:426h]                       ; CS:A745  368B362604
        mov dx, [si+4]                          ; CS:A74A  8B5404
        pop si                                  ; CS:A74D  5E
        add dx, bp                              ; CS:A74E  03D5
        cmp dx, 6                               ; CS:A750  83FA06
        jl loc_A760                             ; CS:A753  7C0B
        sub dx, 6                               ; CS:A755  83EA06
        cmp dx, 6                               ; CS:A758  83FA06
        jl loc_A760                             ; CS:A75B  7C03
        sub dx, 6                               ; CS:A75D  83EA06
loc_A760:
        add cx, dx                              ; CS:A760  03CA
        inc cx                                  ; CS:A762  41
loc_A763:
        push bp                                 ; CS:A763  55
        push si                                 ; CS:A764  56
        push di                                 ; CS:A765  57
        mov [g_blit_x], ax                      ; CS:A766  A30400
        mov [g_blit_y], bx                      ; CS:A769  891E0600
        mov [g_blit_sprite_id], cx              ; CS:A76D  890E0800
        call proj_stamp_occ_grid                ; CS:A771  E84200
        call gfx_thunk_blit_spr2                ; CS:A774  E8F78D
        pop di                                  ; CS:A777  5F
        pop si                                  ; CS:A778  5E
        pop bp                                  ; CS:A779  5D
loc_A77A:
        add di, 8                               ; CS:A77A  83C708
        add si, 6                               ; CS:A77D  83C606
        dec bp                                  ; CS:A780  4D
        js loc_A786                             ; CS:A781  7803
        jmp loc_A683                            ; CS:A783  E9FDFE
loc_A786:
        mov si, [ss:426h]                       ; CS:A786  368B362604
        inc byte ptr [si+4]                     ; CS:A78B  FE4404
        cmp byte ptr [si+4], 6                  ; CS:A78E  807C0406
        jl loc_A798                             ; CS:A792  7C04
        mov byte ptr [si+4], 0                  ; CS:A794  C6440400
loc_A798:
        ret                                     ; CS:A798  C3
loc_A799:
        mov cx, [si]                            ; CS:A799  8B0C
        mov dx, [si+2]                          ; CS:A79B  8B5402
        push bp                                 ; CS:A79E  55
        push si                                 ; CS:A79F  56
        push di                                 ; CS:A7A0  57
        call sub_A633                           ; CS:A7A1  E88FFE
        pop di                                  ; CS:A7A4  5F
        pop si                                  ; CS:A7A5  5E
        pop bp                                  ; CS:A7A6  5D
loc_A7A7:
        mov word ptr [di], 0                    ; CS:A7A7  C7050000
        jmp short loc_A77A                      ; CS:A7AB  EBCD
loc_A7AD:
        push ax                                 ; CS:A7AD  50
        mov ax, 209h                            ; CS:A7AE  B80902
        call snd_play_sfx_thunk                 ; CS:A7B1  E8167B
        pop ax                                  ; CS:A7B4  58
        ret                                     ; CS:A7B5  C3

; -----------------------------------------------------------------------------
; proj_stamp_occ_grid  (CS:0xA7B6-0xA90A)
; Stamps a 3x3 projectile occupancy-grid footprint (bounds 0x1696..0x1C42).
; Ref: docs/combat-and-projectiles.md [PROVEN]
; -----------------------------------------------------------------------------
proj_stamp_occ_grid:
        push si                                 ; CS:A7B6  56
        cmp byte ptr [si+48h], 0                ; CS:A7B7  807C4800
        jnz loc_A7C0                            ; CS:A7BB  7503
        jmp loc_A860                            ; CS:A7BD  E9A000
loc_A7C0:
        mov cx, ax                              ; CS:A7C0  8BC8
        mov dx, bx                              ; CS:A7C2  8BD3
        add cx, [g_cam_x]                       ; CS:A7C4  030E0A00
        add dx, [g_cam_y]                       ; CS:A7C8  03160C00
        add cx, 8                               ; CS:A7CC  83C108
        add dx, 8                               ; CS:A7CF  83C208
        and cx, 0FFE0h                          ; CS:A7D2  83E1E0
        and dx, 0FFF0h                          ; CS:A7D5  83E2F0
        mov bp, 5004h                           ; CS:A7D8  BD0450
        sar cx, 1                               ; CS:A7DB  D1F9
        sar cx, 1                               ; CS:A7DD  D1F9
        sar cx, 1                               ; CS:A7DF  D1F9
        sar cx, 1                               ; CS:A7E1  D1F9
        sar cx, 1                               ; CS:A7E3  D1F9
        shl dx, 1                               ; CS:A7E5  D1E2
        shl dx, 1                               ; CS:A7E7  D1E2
        shl dx, 1                               ; CS:A7E9  D1E2
        add bp, dx                              ; CS:A7EB  03EA
        add bp, cx                              ; CS:A7ED  03E9
        cmp byte ptr [ds:bp+0], 1               ; CS:A7EF  3E807E0001
        jnz loc_A860                            ; CS:A7F4  756A
        push ax                                 ; CS:A7F6  50
        mov ax, 21Dh                            ; CS:A7F7  B81D02
        call snd_play_sfx_thunk                 ; CS:A7FA  E8CD7A
        pop ax                                  ; CS:A7FD  58
        cmp byte ptr [ds:bp-2000h], 6Dh         ; CS:A7FE  3E80BE00E06D
        jnz loc_A816                            ; CS:A804  7510
        cmp byte ptr [g_world_num], 3           ; CS:A806  803E420003
        jl loc_A816                             ; CS:A80B  7C09
        push ax                                 ; CS:A80D  50
        push bx                                 ; CS:A80E  53
        push di                                 ; CS:A80F  57
        call destr_queue_push                   ; CS:A810  E8D9CB
        pop di                                  ; CS:A813  5F
        pop bx                                  ; CS:A814  5B
        pop ax                                  ; CS:A815  58
loc_A816:
        mov cx, ax                              ; CS:A816  8BC8
        mov dx, bx                              ; CS:A818  8BD3
        mov si, 8B4Ch                           ; CS:A81A  BE4C8B
        mov bp, 14h                             ; CS:A81D  BD1400
loc_A820:
        cmp word ptr [si], 0                    ; CS:A820  833C00
        js loc_A82D                             ; CS:A823  7808
        add si, 0Ch                             ; CS:A825  83C60C
        dec bp                                  ; CS:A828  4D
        jnz loc_A820                            ; CS:A829  75F5
        jmp short loc_A85A                      ; CS:A82B  EB2D
loc_A82D:
        mov word ptr [si], 0                    ; CS:A82D  C7040000
        add si, 2                               ; CS:A831  83C602
        add cx, [g_cam_x]                       ; CS:A834  030E0A00
        add dx, [g_cam_y]                       ; CS:A838  03160C00
        mov [si], cx                            ; CS:A83C  890C
        add si, 2                               ; CS:A83E  83C602
        mov [si], dx                            ; CS:A841  8914
        add si, 2                               ; CS:A843  83C602
        xor cx, cx                              ; CS:A846  33C9
        mov [si], cx                            ; CS:A848  890C
        add si, 2                               ; CS:A84A  83C602
        mov [si], cx                            ; CS:A84D  890C
        add si, 2                               ; CS:A84F  83C602
        mov word ptr [si], 3Ah                  ; CS:A852  C7043A00
        inc byte ptr [33Bh]                     ; CS:A856  FE063B03
loc_A85A:
        pop si                                  ; CS:A85A  5E
        mov word ptr [di], 0                    ; CS:A85B  C7050000
        ret                                     ; CS:A85F  C3
loc_A860:
        mov si, 16CAh                           ; CS:A860  BECA16
        mov cx, ax                              ; CS:A863  8BC8
        sar cx, 1                               ; CS:A865  D1F9
        sar cx, 1                               ; CS:A867  D1F9
        sar cx, 1                               ; CS:A869  D1F9
        add si, cx                              ; CS:A86B  03F1
        mov cx, bx                              ; CS:A86D  8BCB
        and cx, 0FFF8h                          ; CS:A86F  83E1F8
        shl cx, 1                               ; CS:A872  D1E1
        add si, cx                              ; CS:A874  03F1
        shl cx, 1                               ; CS:A876  D1E1
        add si, cx                              ; CS:A878  03F1
        cmp si, 1696h                           ; CS:A87A  81FE9616
        jl loc_A8B6                             ; CS:A87E  7C36
        cmp si, 1C42h                           ; CS:A880  81FE421C
        jnl loc_A8B6                            ; CS:A884  7D30
        mov cl, [di]                            ; CS:A886  8A0D
        mov dl, bl                              ; CS:A888  8AD3
        and dl, 4                               ; CS:A88A  80E204
        jnz loc_A8A2                            ; CS:A88D  7513
        mov [si], cl                            ; CS:A88F  880C
        add si, 1                               ; CS:A891  83C601
        mov [si], cl                            ; CS:A894  880C
        add si, 2Fh                             ; CS:A896  83C62F
        mov [si], cl                            ; CS:A899  880C
        add si, 1                               ; CS:A89B  83C601
        mov [si], cl                            ; CS:A89E  880C
        pop si                                  ; CS:A8A0  5E
        ret                                     ; CS:A8A1  C3
loc_A8A2:
        add si, 30h                             ; CS:A8A2  83C630
        mov [si], cl                            ; CS:A8A5  880C
        add si, 1                               ; CS:A8A7  83C601
        mov [si], cl                            ; CS:A8AA  880C
        add si, 2Fh                             ; CS:A8AC  83C62F
        mov [si], cl                            ; CS:A8AF  880C
        add si, 1                               ; CS:A8B1  83C601
        mov [si], cl                            ; CS:A8B4  880C
loc_A8B6:
        pop si                                  ; CS:A8B6  5E
        ret                                     ; CS:A8B7  C3
loc_A8B8:
        push si                                 ; CS:A8B8  56
        mov si, 16CAh                           ; CS:A8B9  BECA16
        mov cx, ax                              ; CS:A8BC  8BC8
        sar cx, 1                               ; CS:A8BE  D1F9
        sar cx, 1                               ; CS:A8C0  D1F9
        sar cx, 1                               ; CS:A8C2  D1F9
        add si, cx                              ; CS:A8C4  03F1
        mov cx, bx                              ; CS:A8C6  8BCB
        and cx, 0FFF8h                          ; CS:A8C8  83E1F8
        shl cx, 1                               ; CS:A8CB  D1E1
        add si, cx                              ; CS:A8CD  03F1
        shl cx, 1                               ; CS:A8CF  D1E1
        add si, cx                              ; CS:A8D1  03F1
        mov cl, [di]                            ; CS:A8D3  8A0D
        mov dl, bl                              ; CS:A8D5  8AD3
        and dl, 4                               ; CS:A8D7  80E204
        jz loc_A8DF                             ; CS:A8DA  7403
        add si, 30h                             ; CS:A8DC  83C630
loc_A8DF:
        cmp si, 1696h                           ; CS:A8DF  81FE9616
        jl loc_A8B6                             ; CS:A8E3  7CD1
        cmp si, 1C42h                           ; CS:A8E5  81FE421C
        jnl loc_A8B6                            ; CS:A8E9  7DCB
        mov [si], cl                            ; CS:A8EB  880C
        inc si                                  ; CS:A8ED  46
        mov [si], cl                            ; CS:A8EE  880C
        inc si                                  ; CS:A8F0  46
        mov [si], cl                            ; CS:A8F1  880C
        add si, 2Eh                             ; CS:A8F3  83C62E
        mov [si], cl                            ; CS:A8F6  880C
        inc si                                  ; CS:A8F8  46
        mov [si], cl                            ; CS:A8F9  880C
        inc si                                  ; CS:A8FB  46
        mov [si], cl                            ; CS:A8FC  880C
        add si, 2Eh                             ; CS:A8FE  83C62E
        mov [si], cl                            ; CS:A901  880C
        inc si                                  ; CS:A903  46
        mov [si], cl                            ; CS:A904  880C
        inc si                                  ; CS:A906  46
        mov [si], cl                            ; CS:A907  880C
        pop si                                  ; CS:A909  5E
        ret                                     ; CS:A90A  C3

CODE    ENDS
        END
