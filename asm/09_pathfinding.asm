; =============================================================================
; asm/09_pathfinding.asm
; GODS (DOS) — Plane-B Coordinate Helpers, Cost-Bounded Graph-Search Enemy
;              Pathfinder (DS:0xD476 open list, SS:0x1C70 20x20 visited grid),
;              and Creature HP/Grid-Scan Entry (CS:0xFF93)
; Target: Borland TASM 2.0 (16-bit 8086 real mode, JUMPS /m)
; Source: game/GAME.EXE via analysis/disasm/cs_full.asm (linear = CS + 0x10000)
; Note:   CS:0xFFCA-0xFFCF are 6 zero pad bytes aligning CODE_0 to 0xFFD0
; =============================================================================
; RANGE: 0xF544-0xFFCE

        .8086
        JUMPS
        INCLUDE include/driver_api.inc
        INCLUDE include/constants.inc
        INCLUDE include/structs.inc

CODE    SEGMENT PUBLIC 'CODE'
        ASSUME CS:CODE


; -----------------------------------------------------------------------------
; planeb_hero_cell_dead_thunk  (CS:0xF544-0xF553)  [DEAD — 0 callers]
; Calls graphics export 40 (VGA:0x022E) for hero's rounded plane-B cell.
; Ref: docs/entity-ai-pathfinding.md [STATIC]
; -----------------------------------------------------------------------------
planeb_hero_cell_dead_thunk:
        mov ax, [g_hero_x]                      ; CS:F544  A17A01
        mov bx, [g_hero_y]                      ; CS:F547  8B1E7C01
        mov bp, 5004h                           ; CS:F54B  BD0450
        CALL_GFX GFX_LOGIC_PLANEB_PTR           ; CS:F54E  36FF1EF252  | SS:52F2h
        ret                                     ; CS:F553  C3

; -----------------------------------------------------------------------------
; planeb_entity_cell_di / _bp_dead / planeb_floor_offset  (CS:0xF554-0xF585)
; Floored-column plane-B cell helpers (stride 128 B/row, base 0x5004).
; Ref: docs/entity-ai-pathfinding.md [PROVEN]
; -----------------------------------------------------------------------------
planeb_entity_cell_di:
        mov di, 5004h                           ; CS:F554  BF0450
        call planeb_floor_offset                ; CS:F557  E81000
        add di, cx                              ; CS:F55A  03F9
        add di, dx                              ; CS:F55C  03FA
        ret                                     ; CS:F55E  C3

planeb_entity_cell_bp_dead:
        mov bp, 5004h                           ; CS:F55F  BD0450
        call planeb_floor_offset                ; CS:F562  E80500
        add bp, cx                              ; CS:F565  03E9
        add bp, dx                              ; CS:F567  03EA
        ret                                     ; CS:F569  C3

planeb_floor_offset:
        mov cx, ax                              ; CS:F56A  8BC8
        mov dx, bx                              ; CS:F56C  8BD3
        and cx, 0FFE0h                          ; CS:F56E  83E1E0
        and dx, 0FFF0h                          ; CS:F571  83E2F0
        sar cx, 1                               ; CS:F574  D1F9
        sar cx, 1                               ; CS:F576  D1F9
        sar cx, 1                               ; CS:F578  D1F9
        sar cx, 1                               ; CS:F57A  D1F9
        sar cx, 1                               ; CS:F57C  D1F9
        shl dx, 1                               ; CS:F57E  D1E2
        shl dx, 1                               ; CS:F580  D1E2
        shl dx, 1                               ; CS:F582  D1E2
        ret                                     ; CS:F584  C3
loc_F585:
        ret                                     ; CS:F585  C3

; -----------------------------------------------------------------------------
; enemy_pathfind_search  (CS:0xF586-0xF64C)
; Cost-bounded graph search (NOT BFS: first-fit push, cyclic pop cursor)
; over 32-slot open list g_path_open_list (DS:0xD476) and 20x20 visited grid
; ss_path_visited_grid (SS:0x1C70). Outputs g_path_verdict (DS:0x02AC):
;   0xFFFF none/patrol, 0/1 walk L/R, 2/3 hop 2, 4/5 hop 3, 6/7 hop 5.
; Stops early when g_path_best_cost <= 0x10.
; Ref: docs/entity-ai-pathfinding.md [PROVEN]
; -----------------------------------------------------------------------------
enemy_pathfind_search:
        mov word ptr [g_path_verdict], 0FFFFh   ; CS:F586  C706AC02FFFF
        mov word ptr [g_path_best_cost], 0FFFFh ; CS:F58C  C706AE02FFFF
        mov ax, [di]                            ; CS:F592  8B05
        mov bx, [di+2]                          ; CS:F594  8B5D02
        sub ax, [g_cam_x]                       ; CS:F597  2B060A00
        sub bx, [g_cam_y]                       ; CS:F59B  2B1E0C00
        cmp ax, 0FFC0h                          ; CS:F59F  3DC0FF
        jng loc_F585                            ; CS:F5A2  7EE1
        cmp ax, 160h                            ; CS:F5A4  3D6001
        jnl loc_F585                            ; CS:F5A7  7DDC
        cmp bx, 0FFC0h                          ; CS:F5A9  83FBC0
        jng loc_F585                            ; CS:F5AC  7ED7
        cmp bx, 0E0h                            ; CS:F5AE  81FBE000
        jnl loc_F585                            ; CS:F5B2  7DD1
        push si                                 ; CS:F5B4  56
        push di                                 ; CS:F5B5  57
        push bp                                 ; CS:F5B6  55
        call pathfind_open_clear                ; CS:F5B7  E8D500
        pop bp                                  ; CS:F5BA  5D
        pop di                                  ; CS:F5BB  5F
        pop si                                  ; CS:F5BC  5E
        push si                                 ; CS:F5BD  56
        push di                                 ; CS:F5BE  57
        push bp                                 ; CS:F5BF  55
        call pathfind_seed_grid                 ; CS:F5C0  E81801
        pop bp                                  ; CS:F5C3  5D
        pop di                                  ; CS:F5C4  5F
        pop si                                  ; CS:F5C5  5E
        mov word ptr [g_path_depth], 0          ; CS:F5C6  C706B0020000
        mov ax, [di]                            ; CS:F5CC  8B05
        mov bx, [di+2]                          ; CS:F5CE  8B5D02
        mov [2C8h], si                          ; CS:F5D1  8936C802
        call pathfind_expand_node               ; CS:F5D5  E87500
        cmp word ptr [g_path_best_cost], 10h    ; CS:F5D8  833EAE0210
        jna loc_F648                            ; CS:F5DD  7669
loc_F5DF:
        mov si, 0D476h                          ; CS:F5DF  BE76D4
        sub cx, cx                              ; CS:F5E2  2BC9
loc_F5E4:
        cmp word ptr [g_path_open_cnt], 0       ; CS:F5E4  833EB60200
        jz loc_F648                             ; CS:F5E9  745D
        mov ax, [si]                            ; CS:F5EB  8B04
        or ax, [si+2]                           ; CS:F5ED  0B4402
        jnz loc_F5FF                            ; CS:F5F0  750D
        add si, 8                               ; CS:F5F2  83C608
        add cx, 1                               ; CS:F5F5  83C101
        cmp cx, 20h                             ; CS:F5F8  83F920
        jl loc_F5E4                             ; CS:F5FB  7CE7
        jmp short loc_F5DF                      ; CS:F5FD  EBE0
loc_F5FF:
        inc cx                                  ; CS:F5FF  41
        push cx                                 ; CS:F600  51
        mov ax, [si]                            ; CS:F601  8B04
        mov bx, [si+2]                          ; CS:F603  8B5C02
        mov cx, [si+4]                          ; CS:F606  8B4C04
        mov dx, [si+6]                          ; CS:F609  8B5406
        mov word ptr [si], 0                    ; CS:F60C  C7040000
        mov word ptr [si+2], 0                  ; CS:F610  C744020000
        mov word ptr [si+4], 0                  ; CS:F615  C744040000
        mov word ptr [si+6], 0                  ; CS:F61A  C744060000
        dec word ptr [g_path_open_cnt]          ; CS:F61F  FF0EB602
        mov [g_path_depth], cx                  ; CS:F623  890EB002
        mov [g_path_first_move], dx             ; CS:F627  8916B202
        push si                                 ; CS:F62B  56
        push di                                 ; CS:F62C  57
        push bp                                 ; CS:F62D  55
        call pathfind_expand_node               ; CS:F62E  E81C00
        pop bp                                  ; CS:F631  5D
        pop di                                  ; CS:F632  5F
        pop si                                  ; CS:F633  5E
        pop cx                                  ; CS:F634  59
        cmp word ptr [g_path_best_cost], 10h    ; CS:F635  833EAE0210
        jna loc_F648                            ; CS:F63A  760C
        cmp cx, 20h                             ; CS:F63C  83F920
        jl loc_F5E4                             ; CS:F63F  7CA3
        mov si, 0D476h                          ; CS:F641  BE76D4
        sub cx, cx                              ; CS:F644  2BC9
        jmp short loc_F5E4                      ; CS:F646  EB9C
loc_F648:
        mov si, [2C8h]                          ; CS:F648  8B36C802
        ret                                     ; CS:F64C  C3

pathfind_expand_node:
        mov [2B4h], di                          ; CS:F64D  893EB402
        mov byte ptr [3CEh], 0                  ; CS:F651  C606CE0300
        mov word ptr [0D576h], 0                ; CS:F656  C70676D50000
        mov word ptr [0D578h], 0                ; CS:F65C  C70678D50000
        mov word ptr [0D57Ah], 0                ; CS:F662  C7067AD50000
        mov word ptr [0D57Ch], 0                ; CS:F668  C7067CD50000
        mov word ptr [0D57Eh], 0                ; CS:F66E  C7067ED50000
        mov word ptr [0D580h], 0                ; CS:F674  C70680D50000
        push bp                                 ; CS:F67A  55
        push ax                                 ; CS:F67B  50
        push bx                                 ; CS:F67C  53
        call loc_FD54                           ; CS:F67D  E8D406
        pop bx                                  ; CS:F680  5B
        pop ax                                  ; CS:F681  58
        call loc_FE36                           ; CS:F682  E8B107
        pop bp                                  ; CS:F685  5D
        push bp                                 ; CS:F686  55
        call loc_FCBC                           ; CS:F687  E83206
        pop bp                                  ; CS:F68A  5D
        call loc_FB4D                           ; CS:F68B  E8BF04
        ret                                     ; CS:F68E  C3

pathfind_open_clear:
        push di                                 ; CS:F68F  57
        push cx                                 ; CS:F690  51
        push ax                                 ; CS:F691  50
        mov di, 0D476h                          ; CS:F692  BF76D4
        mov cx, 80h                             ; CS:F695  B98000
        push ds                                 ; CS:F698  1E
        pop es                                  ; CS:F699  07
        sub ax, ax                              ; CS:F69A  2BC0
        rep stosw                               ; CS:F69C  F3AB
        pop ax                                  ; CS:F69E  58
        pop cx                                  ; CS:F69F  59
        pop di                                  ; CS:F6A0  5F
        mov word ptr [g_path_open_cnt], 0       ; CS:F6A1  C706B6020000
        ret                                     ; CS:F6A7  C3

pathfind_open_push:
        push bp                                 ; CS:F6A8  55
        mov si, 0D476h                          ; CS:F6A9  BE76D4
        mov bp, 1Fh                             ; CS:F6AC  BD1F00
        cmp bp, [g_path_open_cnt]               ; CS:F6AF  3B2EB602
        jnl loc_F6B7                            ; CS:F6B3  7D02
        pop bp                                  ; CS:F6B5  5D
        ret                                     ; CS:F6B6  C3
loc_F6B7:
        cmp word ptr [si], 0                    ; CS:F6B7  833C00
        jnz loc_F6C2                            ; CS:F6BA  7506
        cmp word ptr [si+2], 0                  ; CS:F6BC  837C0200
        jz loc_F6CA                             ; CS:F6C0  7408
loc_F6C2:
        add si, 8                               ; CS:F6C2  83C608
        dec bp                                  ; CS:F6C5  4D
        jns loc_F6B7                            ; CS:F6C6  79EF
        pop bp                                  ; CS:F6C8  5D
        ret                                     ; CS:F6C9  C3
loc_F6CA:
        pop bp                                  ; CS:F6CA  5D
        mov [si], ax                            ; CS:F6CB  8904
        mov [si+2], bx                          ; CS:F6CD  895C02
        mov [si+4], bp                          ; CS:F6D0  896C04
        mov [si+6], cx                          ; CS:F6D3  894C06
        inc word ptr [g_path_open_cnt]          ; CS:F6D6  FF06B602
        ret                                     ; CS:F6DA  C3

; -----------------------------------------------------------------------------
; pathfind_seed_grid  (CS:0xF6DB-0xFF92)
; Clears 20x20 visited grid, selects one of 4 goal strategies via DS:0xD966
; (descriptor +0x08 lo/hi nibbles, +0x09 7-bit weight), expands moves.
; Note the 5 non-uniform min-update tails (0xFB1A/FC98/FD3F/FE26/FF07).
; Ref: docs/entity-ai-pathfinding.md [PROVEN]
; -----------------------------------------------------------------------------
pathfind_seed_grid:
        push di                                 ; CS:F6DB  57
        push ss                                 ; CS:F6DC  16
        pop es                                  ; CS:F6DD  07
        push ax                                 ; CS:F6DE  50
        push cx                                 ; CS:F6DF  51
        sub ax, ax                              ; CS:F6E0  2BC0
        mov di, 1C70h                           ; CS:F6E2  BF701C
        mov cx, 0C8h                            ; CS:F6E5  B9C800
        rep stosw                               ; CS:F6E8  F3AB
        pop cx                                  ; CS:F6EA  59
        pop ax                                  ; CS:F6EB  58
        pop di                                  ; CS:F6EC  5F
        cmp byte ptr [399h], 0                  ; CS:F6ED  803E990300
        jz loc_F6F7                             ; CS:F6F2  7403
        jmp loc_F794                            ; CS:F6F4  E99D00
loc_F6F7:
        mov cl, [si+8]                          ; CS:F6F7  8A4C08
        mov dl, cl                              ; CS:F6FA  8AD1
        and cx, 0Fh                             ; CS:F6FC  83E10F
        and dx, 0F0h                            ; CS:F6FF  81E2F000
        shr dx, 1                               ; CS:F703  D1EA
        shr dx, 1                               ; CS:F705  D1EA
        shr dx, 1                               ; CS:F707  D1EA
        shr dx, 1                               ; CS:F709  D1EA
        mov bl, [si+9]                          ; CS:F70B  8A5C09
        sub bh, bh                              ; CS:F70E  2AFF
        call 3836h                              ; CS:F710  E82341
        and ax, 7Fh                             ; CS:F713  257F00
        cmp bx, ax                              ; CS:F716  3BD8
        jnl loc_F71C                            ; CS:F718  7D02
loc_F71A:
        xchg cx, dx                             ; CS:F71A  87CA
loc_F71C:
        mov si, 0D966h                          ; CS:F71C  BE66D9
        shl cl, 1                               ; CS:F71F  D0E1
        sub ch, ch                              ; CS:F721  2AED
        add si, cx                              ; CS:F723  03F1
        mov si, [si]                            ; CS:F725  8B34
        jmp si                                  ; CS:F727  FFE6
        mov ax, 0FFC0h                          ; CS:F729  B8C0FF
        mov bx, 0FFC0h                          ; CS:F72C  BBC0FF
        push bp                                 ; CS:F72F  55
        mov bp, 7                               ; CS:F730  BD0700
loc_F733:
        mov cx, ax                              ; CS:F733  8BC8
        mov dx, bx                              ; CS:F735  8BD3
        add cx, [g_hero_x]                      ; CS:F737  030E7A01
        add dx, [g_hero_y]                      ; CS:F73B  03167C01
        sub cx, [g_cam_x]                       ; CS:F73F  2B0E0A00
        sub dx, [g_cam_y]                       ; CS:F743  2B160C00
        call loc_F7DD                           ; CS:F747  E89300
        add ax, 10h                             ; CS:F74A  051000
        dec bp                                  ; CS:F74D  4D
        jns loc_F733                            ; CS:F74E  79E3
        or bx, bx                               ; CS:F750  0BDB
        jns loc_F75E                            ; CS:F752  790A
        neg bx                                  ; CS:F754  F7DB
        mov ax, 0FFC0h                          ; CS:F756  B8C0FF
        mov bp, 7                               ; CS:F759  BD0700
        jmp short loc_F733                      ; CS:F75C  EBD5
loc_F75E:
        mov ax, 0FFC0h                          ; CS:F75E  B8C0FF
        mov bx, 0FFC0h                          ; CS:F761  BBC0FF
        mov bp, 7                               ; CS:F764  BD0700
loc_F767:
        mov cx, ax                              ; CS:F767  8BC8
        mov dx, bx                              ; CS:F769  8BD3
        add cx, [g_hero_x]                      ; CS:F76B  030E7A01
        add dx, [g_hero_y]                      ; CS:F76F  03167C01
        sub cx, [g_cam_x]                       ; CS:F773  2B0E0A00
        sub dx, [g_cam_y]                       ; CS:F777  2B160C00
        call loc_F7DD                           ; CS:F77B  E85F00
        add bx, 10h                             ; CS:F77E  83C310
        dec bp                                  ; CS:F781  4D
        jns loc_F767                            ; CS:F782  79E3
        or ax, ax                               ; CS:F784  0BC0
        jns loc_F792                            ; CS:F786  790A
        neg ax                                  ; CS:F788  F7D8
        mov bx, 0FFC0h                          ; CS:F78A  BBC0FF
        mov bp, 7                               ; CS:F78D  BD0700
        jmp short loc_F767                      ; CS:F790  EBD5
loc_F792:
        pop bp                                  ; CS:F792  5D
        ret                                     ; CS:F793  C3
loc_F794:
        cmp byte ptr [398h], 0                  ; CS:F794  803E980300
        jnz loc_F79E                            ; CS:F799  7503
        jmp loc_F71A                            ; CS:F79B  E97CFF
loc_F79E:
        push cx                                 ; CS:F79E  51
        push dx                                 ; CS:F79F  52
        push si                                 ; CS:F7A0  56
        push bp                                 ; CS:F7A1  55
        push ax                                 ; CS:F7A2  50
        mov al, [398h]                          ; CS:F7A3  A09803
        sub ah, ah                              ; CS:F7A6  2AE4
        mov bp, ax                              ; CS:F7A8  8BE8
        pop ax                                  ; CS:F7AA  58
        cmp bp, 14h                             ; CS:F7AB  83FD14
        jng loc_F7B3                            ; CS:F7AE  7E03
        mov bp, 14h                             ; CS:F7B0  BD1400
loc_F7B3:
        mov si, 0B5DCh                          ; CS:F7B3  BEDCB5
        mov byte ptr [3CFh], 0                  ; CS:F7B6  C606CF0300
loc_F7BB:
        mov cx, [si]                            ; CS:F7BB  8B0C
        mov dx, [si+2]                          ; CS:F7BD  8B5402
        call loc_F7DD                           ; CS:F7C0  E81A00
        add si, 6                               ; CS:F7C3  83C606
        dec bp                                  ; CS:F7C6  4D
        jnz loc_F7BB                            ; CS:F7C7  75F2
        mov byte ptr [3CDh], 2                  ; CS:F7C9  C606CD0302
        pop bp                                  ; CS:F7CE  5D
        pop si                                  ; CS:F7CF  5E
        pop dx                                  ; CS:F7D0  5A
        pop cx                                  ; CS:F7D1  59
        cmp byte ptr [3CFh], 0                  ; CS:F7D2  803ECF0300
        jnz loc_F7DC                            ; CS:F7D7  7503
        jmp loc_F71A                            ; CS:F7D9  E93EFF
loc_F7DC:
        ret                                     ; CS:F7DC  C3
loc_F7DD:
        CALL_GFX GFX_LOGIC_PATH_GRID_IDX        ; CS:F7DD  36FF1EEE52  | SS:52EEh
        push si                                 ; CS:F7E2  56
        js loc_F7FE                             ; CS:F7E3  7819
        cmp cx, 17Ch                            ; CS:F7E5  81F97C01
        jnl loc_F7FE                            ; CS:F7E9  7D13
        mov si, 1C70h                           ; CS:F7EB  BE701C
        add si, cx                              ; CS:F7EE  03F1
        mov byte ptr [ss:si], 0FFh              ; CS:F7F0  36C604FF
        mov byte ptr [ss:si+14h], 0FFh          ; CS:F7F4  36C64414FF
        mov byte ptr [3CFh], 1                  ; CS:F7F9  C606CF0301
loc_F7FE:
        pop si                                  ; CS:F7FE  5E
        ret                                     ; CS:F7FF  C3
        mov al, [g_world_num]                   ; CS:F800  A04200
        dec al                                  ; CS:F803  FEC8
        cbw                                     ; CS:F805  98
        shl ax, 1                               ; CS:F806  D1E0
        push si                                 ; CS:F808  56
        mov si, 0DB28h                          ; CS:F809  BE28DB
        add si, ax                              ; CS:F80C  03F0
        mov si, [si]                            ; CS:F80E  8B34
loc_F810:
        lodsw                                   ; CS:F810  AD
        mov bx, [si]                            ; CS:F811  8B1C
        add si, 2                               ; CS:F813  83C602
        or bx, bx                               ; CS:F816  0BDB
        js loc_F852                             ; CS:F818  7838
        shl ax, 1                               ; CS:F81A  D1E0
        shl ax, 1                               ; CS:F81C  D1E0
        shl ax, 1                               ; CS:F81E  D1E0
        shl ax, 1                               ; CS:F820  D1E0
        shl ax, 1                               ; CS:F822  D1E0
        inc bx                                  ; CS:F824  43
        shl bx, 1                               ; CS:F825  D1E3
        shl bx, 1                               ; CS:F827  D1E3
        shl bx, 1                               ; CS:F829  D1E3
        shl bx, 1                               ; CS:F82B  D1E3
        sub ax, [g_cam_x]                       ; CS:F82D  2B060A00
        sub bx, [g_cam_y]                       ; CS:F831  2B1E0C00
        cmp ax, 0FFC0h                          ; CS:F835  3DC0FF
        jng loc_F810                            ; CS:F838  7ED6
        cmp ax, 160h                            ; CS:F83A  3D6001
        jnl loc_F810                            ; CS:F83D  7DD1
        cmp bx, 0FFC0h                          ; CS:F83F  83FBC0
        jng loc_F810                            ; CS:F842  7ECC
        cmp bx, 0E0h                            ; CS:F844  81FBE000
        jnl loc_F810                            ; CS:F848  7DC6
        mov byte ptr [3CDh], 1                  ; CS:F84A  C606CD0301
        pop si                                  ; CS:F84F  5E
        jmp short loc_F868                      ; CS:F850  EB16
loc_F852:
        pop si                                  ; CS:F852  5E
        ret                                     ; CS:F853  C3
        mov ax, [g_hero_x]                      ; CS:F854  A17A01
        mov bx, [g_hero_y]                      ; CS:F857  8B1E7C01
        sub ax, [g_cam_x]                       ; CS:F85B  2B060A00
        sub bx, [g_cam_y]                       ; CS:F85F  2B1E0C00
        mov byte ptr [3CDh], 0                  ; CS:F863  C606CD0300
loc_F868:
        sar ax, 1                               ; CS:F868  D1F8
        sar ax, 1                               ; CS:F86A  D1F8
        sar ax, 1                               ; CS:F86C  D1F8
        sar ax, 1                               ; CS:F86E  D1F8
        sar ax, 1                               ; CS:F870  D1F8
        sar bx, 1                               ; CS:F872  D1FB
        sar bx, 1                               ; CS:F874  D1FB
        sar bx, 1                               ; CS:F876  D1FB
        sar bx, 1                               ; CS:F878  D1FB
        add ax, 5                               ; CS:F87A  050500
        shl bx, 1                               ; CS:F87D  D1E3
        shl bx, 1                               ; CS:F87F  D1E3
        add ax, bx                              ; CS:F881  03C3
        shl bx, 1                               ; CS:F883  D1E3
        shl bx, 1                               ; CS:F885  D1E3
        add ax, bx                              ; CS:F887  03C3
        add ax, 50h                             ; CS:F889  055000
        push si                                 ; CS:F88C  56
        mov si, 1C70h                           ; CS:F88D  BE701C
        add si, ax                              ; CS:F890  03F0
        mov byte ptr [ss:si], 0FFh              ; CS:F892  36C604FF
        add si, 14h                             ; CS:F896  83C614
        mov byte ptr [ss:si], 0FFh              ; CS:F899  36C604FF
        add si, 14h                             ; CS:F89D  83C614
        mov byte ptr [ss:si], 0FFh              ; CS:F8A0  36C604FF
        pop si                                  ; CS:F8A4  5E
        ret                                     ; CS:F8A5  C3
loc_F8A6:
        mov cx, ax                              ; CS:F8A6  8BC8
        mov dx, bx                              ; CS:F8A8  8BD3
        sub cx, [g_cam_x]                       ; CS:F8AA  2B0E0A00
        sub dx, [g_cam_y]                       ; CS:F8AE  2B160C00
        sar cx, 1                               ; CS:F8B2  D1F9
        sar cx, 1                               ; CS:F8B4  D1F9
        sar cx, 1                               ; CS:F8B6  D1F9
        sar cx, 1                               ; CS:F8B8  D1F9
        sar cx, 1                               ; CS:F8BA  D1F9
        sar dx, 1                               ; CS:F8BC  D1FA
        sar dx, 1                               ; CS:F8BE  D1FA
        sar dx, 1                               ; CS:F8C0  D1FA
        sar dx, 1                               ; CS:F8C2  D1FA
        add cx, 5                               ; CS:F8C4  83C105
        shl dx, 1                               ; CS:F8C7  D1E2
        shl dx, 1                               ; CS:F8C9  D1E2
        add cx, dx                              ; CS:F8CB  03CA
        shl dx, 1                               ; CS:F8CD  D1E2
        shl dx, 1                               ; CS:F8CF  D1E2
        add cx, dx                              ; CS:F8D1  03CA
        add cx, 50h                             ; CS:F8D3  83C150
        mov si, 1C70h                           ; CS:F8D6  BE701C
        add si, cx                              ; CS:F8D9  03F1
        ret                                     ; CS:F8DB  C3
loc_F8DC:
        push si                                 ; CS:F8DC  56
        push di                                 ; CS:F8DD  57
        push bp                                 ; CS:F8DE  55
        call planeb_entity_cell_di              ; CS:F8DF  E872FC
        mov [2B8h], ax                          ; CS:F8E2  A3B802
        mov [2BAh], bx                          ; CS:F8E5  891EBA02
        mov cx, ax                              ; CS:F8E9  8BC8
        mov dx, bx                              ; CS:F8EB  8BD3
        and cx, 1Fh                             ; CS:F8ED  83E11F
        and dx, 0Fh                             ; CS:F8F0  83E20F
        mov bx, [2BCh]                          ; CS:F8F3  8B1EBC02
        add bx, bx                              ; CS:F8F7  03DB
        sub bp, bp                              ; CS:F8F9  2BED
loc_F8FB:
        inc bp                                  ; CS:F8FB  45
        cmp bx, 0FFF6h                          ; CS:F8FC  83FBF6
        jl loc_F920                             ; CS:F8FF  7C1F
        or cx, cx                               ; CS:F901  0BC9
        jnz loc_F912                            ; CS:F903  750D
        cmp byte ptr [di+1], 1                  ; CS:F905  807D0101
        jz loc_F920                             ; CS:F909  7415
        cmp byte ptr [di+81h], 1                ; CS:F90B  80BD810001
        jz loc_F920                             ; CS:F910  740E
loc_F912:
        add word ptr [2B8h], 4                  ; CS:F912  8306B80204
        add cx, 4                               ; CS:F917  83C104
        and cx, 1Fh                             ; CS:F91A  83E11F
        jnz loc_F920                            ; CS:F91D  7501
        inc di                                  ; CS:F91F  47
loc_F920:
        or bx, bx                               ; CS:F920  0BDB
        jg loc_F975                             ; CS:F922  7F51
        jl loc_F929                             ; CS:F924  7C03
        call loc_FAC5                           ; CS:F926  E89C01
loc_F929:
        cmp byte ptr [di+100h], 1               ; CS:F929  80BD000101
        jz loc_F93C                             ; CS:F92E  740C
        cmp cx, 8                               ; CS:F930  83F908
        jl loc_F975                             ; CS:F933  7C40
        cmp byte ptr [di+101h], 1               ; CS:F935  80BD010101
        jnz loc_F975                            ; CS:F93A  7539
loc_F93C:
        and word ptr [2BAh], 0FFF0h             ; CS:F93C  8326BA02F0
        or cx, cx                               ; CS:F941  0BC9
        jz loc_F950                             ; CS:F943  740B
        and word ptr [2B8h], 0FFE0h             ; CS:F945  8326B802E0
        add word ptr [2B8h], 20h                ; CS:F94A  8306B80220
        inc di                                  ; CS:F94F  47
loc_F950:
        call loc_FAC5                           ; CS:F950  E87201
        mov ax, [2B8h]                          ; CS:F953  A1B802
        mov bx, [2BAh]                          ; CS:F956  8B1EBA02
loc_F95A:
        cmp byte ptr [di+100h], 1               ; CS:F95A  80BD000101
        jz loc_F96D                             ; CS:F95F  740C
        add di, 80h                             ; CS:F961  81C78000
        add bx, 10h                             ; CS:F965  83C310
        add bp, 8                               ; CS:F968  83C508
        jmp short loc_F95A                      ; CS:F96B  EBED
loc_F96D:
        mov [2BEh], bp                          ; CS:F96D  892EBE02
        pop bp                                  ; CS:F971  5D
        pop di                                  ; CS:F972  5F
        pop si                                  ; CS:F973  5E
        ret                                     ; CS:F974  C3
loc_F975:
        mov si, 0DCDEh                          ; CS:F975  BEDEDC
        mov ax, [bx+si]                         ; CS:F978  8B00
        add [2BAh], ax                          ; CS:F97A  0106BA02
        add dx, ax                              ; CS:F97E  03D0
        jns loc_F98B                            ; CS:F980  7909
        add dx, 10h                             ; CS:F982  83C210
        sub di, 80h                             ; CS:F985  81EF8000
        jmp short loc_F997                      ; CS:F989  EB0C
loc_F98B:
        cmp dx, 0Fh                             ; CS:F98B  83FA0F
        jng loc_F997                            ; CS:F98E  7E07
        sub dx, 10h                             ; CS:F990  83EA10
        add di, 80h                             ; CS:F993  81C78000
loc_F997:
        cmp byte ptr [di], 1                    ; CS:F997  803D01
        jz loc_F9A7                             ; CS:F99A  740B
        cmp cx, 8                               ; CS:F99C  83F908
        jl loc_F9C3                             ; CS:F99F  7C22
        cmp byte ptr [di+1], 1                  ; CS:F9A1  807D0101
        jnz loc_F9C3                            ; CS:F9A5  751C
loc_F9A7:
        and word ptr [2BAh], 0FFF0h             ; CS:F9A7  8326BA02F0
        sub dx, dx                              ; CS:F9AC  2BD2
        add word ptr [2BAh], 10h                ; CS:F9AE  8306BA0210
        add di, 80h                             ; CS:F9B3  81C78000
        mov ax, bx                              ; CS:F9B7  8BC3
        add ax, 0Ch                             ; CS:F9B9  050C00
        sar ax, 1                               ; CS:F9BC  D1F8
        add bp, ax                              ; CS:F9BE  03E8
        mov bx, 0FFF6h                          ; CS:F9C0  BBF6FF
loc_F9C3:
        sub bx, 2                               ; CS:F9C3  83EB02
        cmp bx, 0FFF4h                          ; CS:F9C6  83FBF4
        jl loc_F9CE                             ; CS:F9C9  7C03
        jmp loc_F8FB                            ; CS:F9CB  E92DFF
loc_F9CE:
        mov bx, 0FFF6h                          ; CS:F9CE  BBF6FF
        jmp loc_F8FB                            ; CS:F9D1  E927FF
loc_F9D4:
        push si                                 ; CS:F9D4  56
        push di                                 ; CS:F9D5  57
        push bp                                 ; CS:F9D6  55
        call planeb_entity_cell_di              ; CS:F9D7  E87AFB
        mov cx, ax                              ; CS:F9DA  8BC8
        mov dx, bx                              ; CS:F9DC  8BD3
        mov [2B8h], ax                          ; CS:F9DE  A3B802
        mov [2BAh], bx                          ; CS:F9E1  891EBA02
        and cx, 1Fh                             ; CS:F9E5  83E11F
        and dx, 0Fh                             ; CS:F9E8  83E20F
        mov bx, [2BCh]                          ; CS:F9EB  8B1EBC02
        add bx, bx                              ; CS:F9EF  03DB
        sub bp, bp                              ; CS:F9F1  2BED
loc_F9F3:
        inc bp                                  ; CS:F9F3  45
        cmp bx, 0FFF6h                          ; CS:F9F4  83FBF6
        jl loc_FA17                             ; CS:F9F7  7C1E
        or cx, cx                               ; CS:F9F9  0BC9
        jnz loc_FA09                            ; CS:F9FB  750C
        cmp byte ptr [di-1], 1                  ; CS:F9FD  807DFF01
        jz loc_FA17                             ; CS:FA01  7414
        cmp byte ptr [di+7Fh], 1                ; CS:FA03  807D7F01
        jz loc_FA17                             ; CS:FA07  740E
loc_FA09:
        sub word ptr [2B8h], 4                  ; CS:FA09  832EB80204
        sub cx, 4                               ; CS:FA0E  83E904
        jns loc_FA17                            ; CS:FA11  7904
        dec di                                  ; CS:FA13  4F
        mov cx, 1Ch                             ; CS:FA14  B91C00
loc_FA17:
        or bx, bx                               ; CS:FA17  0BDB
        jg loc_FA66                             ; CS:FA19  7F4B
        jl loc_FA20                             ; CS:FA1B  7C03
        call loc_FAC5                           ; CS:FA1D  E8A500
loc_FA20:
        cmp byte ptr [di+100h], 1               ; CS:FA20  80BD000101
        jz loc_FA33                             ; CS:FA25  740C
        cmp cx, 8                               ; CS:FA27  83F908
        jl loc_FA66                             ; CS:FA2A  7C3A
        cmp byte ptr [di+101h], 1               ; CS:FA2C  80BD010101
        jnz loc_FA66                            ; CS:FA31  7533
loc_FA33:
        and word ptr [2BAh], 0FFF0h             ; CS:FA33  8326BA02F0
        or cx, cx                               ; CS:FA38  0BC9
        jz loc_FA41                             ; CS:FA3A  7405
        and word ptr [2B8h], 0FFE0h             ; CS:FA3C  8326B802E0
loc_FA41:
        call loc_FAC5                           ; CS:FA41  E88100
        mov ax, [2B8h]                          ; CS:FA44  A1B802
        mov bx, [2BAh]                          ; CS:FA47  8B1EBA02
loc_FA4B:
        cmp byte ptr [di+100h], 1               ; CS:FA4B  80BD000101
        jz loc_FA5E                             ; CS:FA50  740C
        add di, 80h                             ; CS:FA52  81C78000
        add bx, 10h                             ; CS:FA56  83C310
        add bp, 8                               ; CS:FA59  83C508
        jmp short loc_FA4B                      ; CS:FA5C  EBED
loc_FA5E:
        mov [2BEh], bp                          ; CS:FA5E  892EBE02
        pop bp                                  ; CS:FA62  5D
        pop di                                  ; CS:FA63  5F
        pop si                                  ; CS:FA64  5E
        ret                                     ; CS:FA65  C3
loc_FA66:
        mov si, 0DCDEh                          ; CS:FA66  BEDEDC
        mov ax, [bx+si]                         ; CS:FA69  8B00
        add [2BAh], ax                          ; CS:FA6B  0106BA02
        add dx, ax                              ; CS:FA6F  03D0
        jns loc_FA7C                            ; CS:FA71  7909
        add dx, 10h                             ; CS:FA73  83C210
        sub di, 80h                             ; CS:FA76  81EF8000
        jmp short loc_FA88                      ; CS:FA7A  EB0C
loc_FA7C:
        cmp dx, 0Fh                             ; CS:FA7C  83FA0F
        jng loc_FA88                            ; CS:FA7F  7E07
        sub dx, 10h                             ; CS:FA81  83EA10
        add di, 80h                             ; CS:FA84  81C78000
loc_FA88:
        cmp byte ptr [di], 1                    ; CS:FA88  803D01
        jz loc_FA98                             ; CS:FA8B  740B
        cmp cx, 8                               ; CS:FA8D  83F908
        jl loc_FAB4                             ; CS:FA90  7C22
        cmp byte ptr [di+1], 1                  ; CS:FA92  807D0101
        jnz loc_FAB4                            ; CS:FA96  751C
loc_FA98:
        and word ptr [2BAh], 0FFF0h             ; CS:FA98  8326BA02F0
        sub dx, dx                              ; CS:FA9D  2BD2
        add word ptr [2BAh], 10h                ; CS:FA9F  8306BA0210
        add di, 80h                             ; CS:FAA4  81C78000
        mov ax, bx                              ; CS:FAA8  8BC3
        add ax, 0Ch                             ; CS:FAAA  050C00
        sar ax, 1                               ; CS:FAAD  D1F8
        add bp, ax                              ; CS:FAAF  03E8
        mov bx, 0FFF6h                          ; CS:FAB1  BBF6FF
loc_FAB4:
        sub bx, 2                               ; CS:FAB4  83EB02
        cmp bx, 0FFF4h                          ; CS:FAB7  83FBF4
        jl loc_FABF                             ; CS:FABA  7C03
        jmp loc_F9F3                            ; CS:FABC  E934FF
loc_FABF:
        mov bx, 0FFF6h                          ; CS:FABF  BBF6FF
        jmp loc_F9F3                            ; CS:FAC2  E92EFF
loc_FAC5:
        push ax                                 ; CS:FAC5  50
        push bx                                 ; CS:FAC6  53
        push cx                                 ; CS:FAC7  51
        push dx                                 ; CS:FAC8  52
        push di                                 ; CS:FAC9  57
        push si                                 ; CS:FACA  56
        mov ax, bp                              ; CS:FACB  8BC5
        sar ax, 1                               ; CS:FACD  D1F8
        mov si, [2C0h]                          ; CS:FACF  8B36C002
        add ax, [si+4]                          ; CS:FAD3  034404
        mov si, [2C8h]                          ; CS:FAD6  8B36C802
        cmp al, [si+0Dh]                        ; CS:FADA  3A440D
        jg loc_FB45                             ; CS:FADD  7F66
        mov si, cx                              ; CS:FADF  8BF1
        mov ax, [2B8h]                          ; CS:FAE1  A1B802
        mov bx, [2BAh]                          ; CS:FAE4  8B1EBA02
        mov cx, ax                              ; CS:FAE8  8BC8
        mov dx, bx                              ; CS:FAEA  8BD3
        sub cx, [g_cam_x]                       ; CS:FAEC  2B0E0A00
        sub dx, [g_cam_y]                       ; CS:FAF0  2B160C00
        cmp cx, 0FFC0h                          ; CS:FAF4  83F9C0
        jng loc_FB45                            ; CS:FAF7  7E4C
        cmp cx, 160h                            ; CS:FAF9  81F96001
        jnl loc_FB45                            ; CS:FAFD  7D46
        cmp dx, 0FFC0h                          ; CS:FAFF  83FAC0
        jng loc_FB45                            ; CS:FB02  7E41
        cmp dx, 0E0h                            ; CS:FB04  81FAE000
        jnl loc_FB45                            ; CS:FB08  7D3B
        mov cx, si                              ; CS:FB0A  8BCE
        push cx                                 ; CS:FB0C  51
        call loc_F8A6                           ; CS:FB0D  E896FD
        add si, 14h                             ; CS:FB10  83C614
        cmp byte ptr [ss:si], 0                 ; CS:FB13  36803C00
        pop cx                                  ; CS:FB17  59
        jns loc_FB45                            ; CS:FB18  792B
        cmp cx, [g_path_best_cost]              ; CS:FB1A  3B0EAE02
        ja loc_FB45                             ; CS:FB1E  7725
        mov si, [2C0h]                          ; CS:FB20  8B36C002
        mov [2C2h], cx                          ; CS:FB24  890EC202
        mov cx, [si+6]                          ; CS:FB28  8B4C06
        mov [g_path_verdict], cx                ; CS:FB2B  890EAC02
        cmp word ptr [si+4], 0                  ; CS:FB2F  837C0400
        jnz loc_FB3D                            ; CS:FB33  7508
        mov cx, [2C4h]                          ; CS:FB35  8B0EC402
        mov [g_path_verdict], cx                ; CS:FB39  890EAC02
loc_FB3D:
        mov cx, [2C2h]                          ; CS:FB3D  8B0EC202
        mov [g_path_best_cost], cx              ; CS:FB41  890EAE02
loc_FB45:
        pop si                                  ; CS:FB45  5E
        pop di                                  ; CS:FB46  5F
        pop dx                                  ; CS:FB47  5A
        pop cx                                  ; CS:FB48  59
        pop bx                                  ; CS:FB49  5B
        pop ax                                  ; CS:FB4A  58
        ret                                     ; CS:FB4B  C3
loc_FB4C:
        ret                                     ; CS:FB4C  C3
loc_FB4D:
        mov di, [2B4h]                          ; CS:FB4D  8B3EB402
        mov si, 0D586h                          ; CS:FB51  BE86D5
        mov cl, [3CEh]                          ; CS:FB54  8A0ECE03
        sub ch, ch                              ; CS:FB58  2AED
        or cl, cl                               ; CS:FB5A  0AC9
        jz loc_FB4C                             ; CS:FB5C  74EE
loc_FB5E:
        mov [2C0h], si                          ; CS:FB5E  8936C002
        push cx                                 ; CS:FB62  51
        cmp word ptr [si], 0                    ; CS:FB63  833C00
        jnz loc_FB71                            ; CS:FB66  7509
        cmp word ptr [si+2], 0                  ; CS:FB68  837C0200
        jnz loc_FB71                            ; CS:FB6C  7503
        jmp loc_FC11                            ; CS:FB6E  E9A000
loc_FB71:
        mov ax, [si]                            ; CS:FB71  8B04
        mov bx, [si+2]                          ; CS:FB73  8B5C02
        mov word ptr [2C4h], 3                  ; CS:FB76  C706C4020300
        call planeb_entity_cell_di              ; CS:FB7C  E8D5F9
        cmp byte ptr [di-80h], 1                ; CS:FB7F  807D8001
        jnz loc_FB88                            ; CS:FB83  7503
        jmp loc_FC11                            ; CS:FB85  E98900
loc_FB88:
        mov word ptr [2BCh], 7                  ; CS:FB88  C706BC020700
        mov word ptr [2BEh], 0                  ; CS:FB8E  C706BE020000
        call loc_F8DC                           ; CS:FB94  E845FD
        call loc_FC21                           ; CS:FB97  E88700
        mov si, [2C8h]                          ; CS:FB9A  8B36C802
        cmp byte ptr [si+0Ch], 4                ; CS:FB9E  807C0C04
        jng loc_FBC5                            ; CS:FBA2  7E21
        mov word ptr [2C4h], 7                  ; CS:FBA4  C706C4020700
        mov word ptr [2BCh], 0Dh                ; CS:FBAA  C706BC020D00
        mov si, [2C0h]                          ; CS:FBB0  8B36C002
        mov ax, [si]                            ; CS:FBB4  8B04
        mov bx, [si+2]                          ; CS:FBB6  8B5C02
        mov word ptr [2BEh], 0                  ; CS:FBB9  C706BE020000
        call loc_F8DC                           ; CS:FBBF  E81AFD
        call loc_FC21                           ; CS:FBC2  E85C00
loc_FBC5:
        mov si, [2C0h]                          ; CS:FBC5  8B36C002
        mov word ptr [2BCh], 7                  ; CS:FBC9  C706BC020700
        mov ax, [si]                            ; CS:FBCF  8B04
        mov bx, [si+2]                          ; CS:FBD1  8B5C02
        mov word ptr [2C4h], 2                  ; CS:FBD4  C706C4020200
        mov word ptr [2BEh], 0                  ; CS:FBDA  C706BE020000
        call loc_F9D4                           ; CS:FBE0  E8F1FD
        call loc_FC21                           ; CS:FBE3  E83B00
        mov si, [2C8h]                          ; CS:FBE6  8B36C802
        cmp byte ptr [si+0Ch], 4                ; CS:FBEA  807C0C04
        jng loc_FC11                            ; CS:FBEE  7E21
        mov word ptr [2BCh], 0Dh                ; CS:FBF0  C706BC020D00
        mov word ptr [2C4h], 6                  ; CS:FBF6  C706C4020600
        mov si, [2C0h]                          ; CS:FBFC  8B36C002
        mov ax, [si]                            ; CS:FC00  8B04
        mov bx, [si+2]                          ; CS:FC02  8B5C02
        mov word ptr [2BEh], 0                  ; CS:FC05  C706BE020000
        call loc_F9D4                           ; CS:FC0B  E8C6FD
        call loc_FC21                           ; CS:FC0E  E81000
loc_FC11:
        pop cx                                  ; CS:FC11  59
        mov si, [2C0h]                          ; CS:FC12  8B36C002
        add si, 8                               ; CS:FC16  83C608
        loop loc_FC1D                           ; CS:FC19  E202
        jmp short loc_FC20                      ; CS:FC1B  EB03
loc_FC1D:
        jmp loc_FB5E                            ; CS:FC1D  E93EFF
loc_FC20:
        ret                                     ; CS:FC20  C3
loc_FC21:
        mov si, [2C0h]                          ; CS:FC21  8B36C002
        mov bp, ax                              ; CS:FC25  8BE8
        mov ax, [2BEh]                          ; CS:FC27  A1BE02
        sar ax, 1                               ; CS:FC2A  D1F8
        sar ax, 1                               ; CS:FC2C  D1F8
        add ax, [si+4]                          ; CS:FC2E  034404
        mov si, [2C8h]                          ; CS:FC31  8B36C802
        cmp al, [si+0Dh]                        ; CS:FC35  3A440D
        jg loc_FC96                             ; CS:FC38  7F5C
        mov cx, bp                              ; CS:FC3A  8BCD
        mov dx, bx                              ; CS:FC3C  8BD3
        sub cx, [g_cam_x]                       ; CS:FC3E  2B0E0A00
        sub dx, [g_cam_y]                       ; CS:FC42  2B160C00
        cmp cx, 0FFC0h                          ; CS:FC46  83F9C0
        jng loc_FC96                            ; CS:FC49  7E4B
        cmp cx, 160h                            ; CS:FC4B  81F96001
        jnl loc_FC96                            ; CS:FC4F  7D45
        cmp dx, 0FFC0h                          ; CS:FC51  83FAC0
        jng loc_FC96                            ; CS:FC54  7E40
        cmp dx, 0E0h                            ; CS:FC56  81FAE000
        jnl loc_FC96                            ; CS:FC5A  7D3A
        xchg ax, bp                             ; CS:FC5C  95
        call loc_F8A6                           ; CS:FC5D  E846FC
        xchg ax, bp                             ; CS:FC60  95
        add si, 14h                             ; CS:FC61  83C614
        cmp byte ptr [ss:si], 0                 ; CS:FC64  36803C00
        jz loc_FC71                             ; CS:FC68  7407
        js loc_FC97                             ; CS:FC6A  782B
        cmp al, [ss:si]                         ; CS:FC6C  363A04
        jnl loc_FC96                            ; CS:FC6F  7D25
loc_FC71:
        mov di, [2B4h]                          ; CS:FC71  8B3EB402
        cmp bp, [di]                            ; CS:FC75  3B2D
        jnz loc_FC7E                            ; CS:FC77  7505
        cmp bx, [di+2]                          ; CS:FC79  3B5D02
        jz loc_FC96                             ; CS:FC7C  7418
loc_FC7E:
        mov [ss:si], al                         ; CS:FC7E  368804
        xchg ax, bp                             ; CS:FC81  95
        mov si, [2C0h]                          ; CS:FC82  8B36C002
        mov cx, [si+6]                          ; CS:FC86  8B4C06
        cmp word ptr [si+4], 0                  ; CS:FC89  837C0400
        jnz loc_FC93                            ; CS:FC8D  7504
        mov cx, [2C4h]                          ; CS:FC8F  8B0EC402
loc_FC93:
        call pathfind_open_push                 ; CS:FC93  E812FA
loc_FC96:
        ret                                     ; CS:FC96  C3
loc_FC97:
        xchg ax, bp                             ; CS:FC97  95
        cmp bp, [g_path_best_cost]              ; CS:FC98  3B2EAE02
        ja loc_FC96                             ; CS:FC9C  77F8
        mov si, [2C0h]                          ; CS:FC9E  8B36C002
        mov dx, [si+6]                          ; CS:FCA2  8B5406
        mov [g_path_verdict], dx                ; CS:FCA5  8916AC02
        cmp word ptr [si+4], 0                  ; CS:FCA9  837C0400
        jnz loc_FCB7                            ; CS:FCAD  7508
        mov dx, [2C4h]                          ; CS:FCAF  8B16C402
        mov [g_path_verdict], dx                ; CS:FCB3  8916AC02
loc_FCB7:
        mov [g_path_best_cost], bp              ; CS:FCB7  892EAE02
        ret                                     ; CS:FCBB  C3
loc_FCBC:
        mov bp, 1                               ; CS:FCBC  BD0100
        mov di, [2B4h]                          ; CS:FCBF  8B3EB402
        mov si, [2C8h]                          ; CS:FCC3  8B36C802
        mov al, [si+0Dh]                        ; CS:FCC7  8A440D
        mov [3D0h], al                          ; CS:FCCA  A2D003
        mov si, 0D576h                          ; CS:FCCD  BE76D5
loc_FCD0:
        push si                                 ; CS:FCD0  56
        cmp word ptr [si], 0                    ; CS:FCD1  833C00
        jnz loc_FCDC                            ; CS:FCD4  7506
        cmp word ptr [si+2], 0                  ; CS:FCD6  837C0200
        jz loc_FD37                             ; CS:FCDA  745B
loc_FCDC:
        mov ax, [si]                            ; CS:FCDC  8B04
        mov bx, [si+2]                          ; CS:FCDE  8B5C02
        mov dx, [si+4]                          ; CS:FCE1  8B5404
        push dx                                 ; CS:FCE4  52
        call planeb_entity_cell_di              ; CS:FCE5  E86CF8
        call loc_F8A6                           ; CS:FCE8  E8BBFB
        pop dx                                  ; CS:FCEB  5A
        add si, 14h                             ; CS:FCEC  83C614
        mov cx, bx                              ; CS:FCEF  8BCB
        sub cx, [g_cam_y]                       ; CS:FCF1  2B0E0C00
loc_FCF5:
        add cx, 10h                             ; CS:FCF5  83C110
        cmp cx, 0C0h                            ; CS:FCF8  81F9C000
        jnl loc_FD37                            ; CS:FCFC  7D39
        add bx, 10h                             ; CS:FCFE  83C310
        inc dx                                  ; CS:FD01  42
        add di, 80h                             ; CS:FD02  81C78000
        add si, 14h                             ; CS:FD06  83C614
        cmp byte ptr [di+100h], 1               ; CS:FD09  80BD000101
        jnz loc_FCF5                            ; CS:FD0E  75E5
        cmp dl, [3D0h]                          ; CS:FD10  3A16D003
        jg loc_FD37                             ; CS:FD14  7F21
        cmp byte ptr [ss:si], 0                 ; CS:FD16  36803C00
        jz loc_FD23                             ; CS:FD1A  7407
        js loc_FD3F                             ; CS:FD1C  7821
        cmp dl, [ss:si]                         ; CS:FD1E  363A14
        jnl loc_FD37                            ; CS:FD21  7D14
loc_FD23:
        mov [ss:si], dl                         ; CS:FD23  368814
        pop si                                  ; CS:FD26  5E
        push bp                                 ; CS:FD27  55
        push cx                                 ; CS:FD28  51
        mov cx, [si+6]                          ; CS:FD29  8B4C06
        mov bp, dx                              ; CS:FD2C  8BEA
        push si                                 ; CS:FD2E  56
        call pathfind_open_push                 ; CS:FD2F  E876F9
        pop si                                  ; CS:FD32  5E
        pop cx                                  ; CS:FD33  59
        pop bp                                  ; CS:FD34  5D
        jmp short loc_FD38                      ; CS:FD35  EB01
loc_FD37:
        pop si                                  ; CS:FD37  5E
loc_FD38:
        add si, 8                               ; CS:FD38  83C608
        dec bp                                  ; CS:FD3B  4D
        jns loc_FCD0                            ; CS:FD3C  7992
        ret                                     ; CS:FD3E  C3
loc_FD3F:
        cmp dx, [g_path_best_cost]              ; CS:FD3F  3B16AE02
        ja loc_FD37                             ; CS:FD43  77F2
        pop si                                  ; CS:FD45  5E
        push si                                 ; CS:FD46  56
        mov si, [si+6]                          ; CS:FD47  8B7406
        mov [g_path_verdict], si                ; CS:FD4A  8936AC02
        mov [g_path_best_cost], dx              ; CS:FD4E  8916AE02
        jmp short loc_FD37                      ; CS:FD52  EBE3
loc_FD54:
        mov si, [2C8h]                          ; CS:FD54  8B36C802
        mov cl, [si+0Dh]                        ; CS:FD58  8A4C0D
        mov [3D0h], cl                          ; CS:FD5B  880ED003
        call planeb_entity_cell_di              ; CS:FD5F  E8F2F7
        call loc_F8A6                           ; CS:FD62  E841FB
        add si, 14h                             ; CS:FD65  83C614
        cmp byte ptr [di+100h], 1               ; CS:FD68  80BD000101
        jz loc_FD72                             ; CS:FD6D  7403
        jmp loc_FE12                            ; CS:FD6F  E9A000
loc_FD72:
        mov bp, 0D586h                          ; CS:FD72  BD86D5
        mov dx, [g_path_depth]                  ; CS:FD75  8B16B002
        cmp dl, [ss:si]                         ; CS:FD79  363A14
        jng loc_FD81                            ; CS:FD7C  7E03
        jmp loc_FE12                            ; CS:FD7E  E99100
loc_FD81:
        mov cx, ax                              ; CS:FD81  8BC8
        sub cx, [g_cam_x]                       ; CS:FD83  2B0E0A00
        mov [2C6h], cx                          ; CS:FD87  890EC602
        mov cx, [g_path_first_move]             ; CS:FD8B  8B0EB202
        or dx, dx                               ; CS:FD8F  0BD2
        jnz loc_FD96                            ; CS:FD91  7503
        mov cx, 1                               ; CS:FD93  B90100
loc_FD96:
        mov [ds:bp+0], ax                       ; CS:FD96  3E894600
        add bp, 2                               ; CS:FD9A  83C502
        mov [ds:bp+0], bx                       ; CS:FD9D  3E895E00
        add bp, 2                               ; CS:FDA1  83C502
        mov [ds:bp+0], dx                       ; CS:FDA4  3E895600
        add bp, 2                               ; CS:FDA8  83C502
        mov [ds:bp+0], cx                       ; CS:FDAB  3E894E00
        add bp, 2                               ; CS:FDAF  83C502
        mov [ss:si], dl                         ; CS:FDB2  368814
        inc byte ptr [3CEh]                     ; CS:FDB5  FE06CE03
        inc dx                                  ; CS:FDB9  42
        cmp dl, [3D0h]                          ; CS:FDBA  3A16D003
        jnl loc_FE12                            ; CS:FDBE  7D52
        inc si                                  ; CS:FDC0  46
        add ax, 20h                             ; CS:FDC1  052000
        add word ptr [2C6h], 20h                ; CS:FDC4  8306C60220
        cmp word ptr [2C6h], 160h               ; CS:FDC9  813EC6026001
        jnl loc_FE12                            ; CS:FDCF  7D41
        inc di                                  ; CS:FDD1  47
        cmp byte ptr [di], 1                    ; CS:FDD2  803D01
        jz loc_FE12                             ; CS:FDD5  743B
        cmp byte ptr [di+80h], 1                ; CS:FDD7  80BD800001
        jz loc_FE12                             ; CS:FDDC  7434
        cmp byte ptr [ss:si], 0                 ; CS:FDDE  36803C00
        jz loc_FDEB                             ; CS:FDE2  7407
        js loc_FE13                             ; CS:FDE4  782D
        cmp dl, [ss:si]                         ; CS:FDE6  363A14
        jnl loc_FE12                            ; CS:FDE9  7D27
loc_FDEB:
        cmp byte ptr [di+100h], 1               ; CS:FDEB  80BD000101
        jz loc_FD96                             ; CS:FDF0  74A4
        mov [0D576h], ax                        ; CS:FDF2  A376D5
        mov [0D578h], bx                        ; CS:FDF5  891E78D5
        mov [0D57Ah], dx                        ; CS:FDF9  89167AD5
        push ax                                 ; CS:FDFD  50
        mov ax, [g_path_first_move]             ; CS:FDFE  A1B202
        mov [0D57Ch], ax                        ; CS:FE01  A37CD5
        pop ax                                  ; CS:FE04  58
        cmp word ptr [g_path_depth], 0          ; CS:FE05  833EB00200
        jnz loc_FE12                            ; CS:FE0A  7506
        mov word ptr [0D57Ch], 1                ; CS:FE0C  C7067CD50100
loc_FE12:
        ret                                     ; CS:FE12  C3
loc_FE13:
        mov byte ptr [3CEh], 0                  ; CS:FE13  C606CE0300
        mov cx, [g_path_first_move]             ; CS:FE18  8B0EB202
        cmp word ptr [g_path_depth], 0          ; CS:FE1C  833EB00200
        jnz loc_FE26                            ; CS:FE21  7503
        mov cx, 1                               ; CS:FE23  B90100
loc_FE26:
        cmp dx, [g_path_best_cost]              ; CS:FE26  3B16AE02
        jc loc_FE2D                             ; CS:FE2A  7201
        ret                                     ; CS:FE2C  C3
loc_FE2D:
        mov [g_path_verdict], cx                ; CS:FE2D  890EAC02
        mov [g_path_best_cost], dx              ; CS:FE31  8916AE02
        ret                                     ; CS:FE35  C3
loc_FE36:
        mov si, [2C8h]                          ; CS:FE36  8B36C802
        mov cl, [si+0Dh]                        ; CS:FE3A  8A4C0D
        mov [3D0h], cl                          ; CS:FE3D  880ED003
        call planeb_entity_cell_di              ; CS:FE41  E810F7
        call loc_F8A6                           ; CS:FE44  E85FFA
        add si, 14h                             ; CS:FE47  83C614
        cmp byte ptr [di+100h], 1               ; CS:FE4A  80BD000101
        jz loc_FE54                             ; CS:FE4F  7403
        jmp loc_FEF4                            ; CS:FE51  E9A000
loc_FE54:
        mov dx, [g_path_depth]                  ; CS:FE54  8B16B002
        cmp dl, [ss:si]                         ; CS:FE58  363A14
        jng loc_FE60                            ; CS:FE5B  7E03
        jmp loc_FEF4                            ; CS:FE5D  E99400
loc_FE60:
        mov cx, ax                              ; CS:FE60  8BC8
        sub cx, [g_cam_x]                       ; CS:FE62  2B0E0A00
        mov [2C6h], cx                          ; CS:FE66  890EC602
        mov cx, [g_path_first_move]             ; CS:FE6A  8B0EB202
        or dx, dx                               ; CS:FE6E  0BD2
        jnz loc_FE99                            ; CS:FE70  7527
        sub cx, cx                              ; CS:FE72  2BC9
        jmp short loc_FE99                      ; CS:FE74  EB23
loc_FE76:
        mov [ds:bp+0], ax                       ; CS:FE76  3E894600
        add bp, 2                               ; CS:FE7A  83C502
        mov [ds:bp+0], bx                       ; CS:FE7D  3E895E00
        add bp, 2                               ; CS:FE81  83C502
        mov [ds:bp+0], dx                       ; CS:FE84  3E895600
        add bp, 2                               ; CS:FE88  83C502
        mov [ds:bp+0], cx                       ; CS:FE8B  3E894E00
        add bp, 2                               ; CS:FE8F  83C502
        mov [ss:si], dl                         ; CS:FE92  368814
        inc byte ptr [3CEh]                     ; CS:FE95  FE06CE03
loc_FE99:
        inc dx                                  ; CS:FE99  42
        cmp dl, [3D0h]                          ; CS:FE9A  3A16D003
        jnl loc_FEF4                            ; CS:FE9E  7D54
        dec si                                  ; CS:FEA0  4E
        sub ax, 20h                             ; CS:FEA1  2D2000
        sub word ptr [2C6h], 20h                ; CS:FEA4  832EC60220
        cmp word ptr [2C6h], 0FFC0h             ; CS:FEA9  833EC602C0
        jg loc_FEB3                             ; CS:FEAE  7F03
        jmp loc_FE12                            ; CS:FEB0  E95FFF
loc_FEB3:
        dec di                                  ; CS:FEB3  4F
        cmp byte ptr [di], 1                    ; CS:FEB4  803D01
        jz loc_FEF4                             ; CS:FEB7  743B
        cmp byte ptr [di+80h], 1                ; CS:FEB9  80BD800001
        jz loc_FEF4                             ; CS:FEBE  7434
        cmp byte ptr [ss:si], 0                 ; CS:FEC0  36803C00
        jz loc_FECD                             ; CS:FEC4  7407
        js loc_FEF5                             ; CS:FEC6  782D
        cmp dl, [ss:si]                         ; CS:FEC8  363A14
        jnl loc_FEF4                            ; CS:FECB  7D27
loc_FECD:
        cmp byte ptr [di+100h], 1               ; CS:FECD  80BD000101
        jz loc_FE76                             ; CS:FED2  74A2
        mov [0D57Eh], ax                        ; CS:FED4  A37ED5
        mov [0D580h], bx                        ; CS:FED7  891E80D5
        mov [0D582h], dx                        ; CS:FEDB  891682D5
        push ax                                 ; CS:FEDF  50
        mov ax, [g_path_first_move]             ; CS:FEE0  A1B202
        mov [0D584h], ax                        ; CS:FEE3  A384D5
        pop ax                                  ; CS:FEE6  58
        cmp word ptr [g_path_depth], 0          ; CS:FEE7  833EB00200
        jnz loc_FEF4                            ; CS:FEEC  7506
        mov word ptr [0D584h], 0                ; CS:FEEE  C70684D50000
loc_FEF4:
        ret                                     ; CS:FEF4  C3
loc_FEF5:
        mov byte ptr [3CEh], 0                  ; CS:FEF5  C606CE0300
        mov cx, [g_path_first_move]             ; CS:FEFA  8B0EB202
        cmp word ptr [g_path_depth], 0          ; CS:FEFE  833EB00200
        jnz loc_FF07                            ; CS:FF03  7502
        sub cx, cx                              ; CS:FF05  2BC9
loc_FF07:
        mov ax, [g_path_verdict]                ; CS:FF07  A1AC02
        or ax, ax                               ; CS:FF0A  0BC0
        js loc_FF17                             ; CS:FF0C  7809
        mov bx, [g_path_best_cost]              ; CS:FF0E  8B1EAE02
        cmp dx, bx                              ; CS:FF12  3BD3
        jl loc_FF17                             ; CS:FF14  7C01
        ret                                     ; CS:FF16  C3
loc_FF17:
        mov [g_path_verdict], cx                ; CS:FF17  890EAC02
        mov [g_path_best_cost], dx              ; CS:FF1B  8916AE02
        ret                                     ; CS:FF1F  C3
        cmp word ptr [di+8], 0FFFEh             ; CS:FF20  837D08FE
        jz loc_FF4B                             ; CS:FF24  7425
        cmp word ptr [di+8], 0FFFDh             ; CS:FF26  837D08FD
        jz loc_FF2F                             ; CS:FF2A  7403
        jmp entity_group_clear_drop             ; CS:FF2C  E901F1
loc_FF2F:
        dec word ptr [di+6]                     ; CS:FF2F  FF4D06
        jz loc_FF37                             ; CS:FF32  7403
        jmp 0ED72h                              ; CS:FF34  E93BEE
loc_FF37:
        sub ah, ah                              ; CS:FF37  2AE4
        mov al, [si+1]                          ; CS:FF39  8A4401
        mov [di+8], ax                          ; CS:FF3C  894508
        mov al, 0Ah                             ; CS:FF3F  B00A
        sub al, [si+0Bh]                        ; CS:FF41  2A440B
        cbw                                     ; CS:FF44  98
        mov [di+6], ax                          ; CS:FF45  894506
        jmp 0ED72h                              ; CS:FF48  E927EE
loc_FF4B:
        dec word ptr [di+6]                     ; CS:FF4B  FF4D06
        jz loc_FF53                             ; CS:FF4E  7403
        jmp 0ED72h                              ; CS:FF50  E91FEE
loc_FF53:
        call loc_FF59                           ; CS:FF53  E80300
        jmp 0ED72h                              ; CS:FF56  E919EE
loc_FF59:
        push ax                                 ; CS:FF59  50
        mov ax, 446h                            ; CS:FF5A  B84604
        call snd_play_sfx_thunk                 ; CS:FF5D  E86A23
        pop ax                                  ; CS:FF60  58
        push si                                 ; CS:FF61  56
        push cx                                 ; CS:FF62  51
        push dx                                 ; CS:FF63  52
        call 0B0DAh                             ; CS:FF64  E873B1
        jc loc_FF8F                             ; CS:FF67  7226
        mov ax, [di]                            ; CS:FF69  8B05
        mov [si], ax                            ; CS:FF6B  8904
        add si, 2                               ; CS:FF6D  83C602
        mov ax, [di+2]                          ; CS:FF70  8B4502
        mov [si], ax                            ; CS:FF73  8904
        add si, 2                               ; CS:FF75  83C602
        mov word ptr [si], 7                    ; CS:FF78  C7040700
        add si, 2                               ; CS:FF7C  83C602
        mov word ptr [di+6], 5                  ; CS:FF7F  C745060500
        mov word ptr [1F6h], 1                  ; CS:FF84  C706F6010100
        mov word ptr [di+8], 0FFFDh             ; CS:FF8A  C74508FDFF
loc_FF8F:
        pop dx                                  ; CS:FF8F  5A
        pop cx                                  ; CS:FF90  59
        pop si                                  ; CS:FF91  5E
        ret                                     ; CS:FF92  C3

; -----------------------------------------------------------------------------
; entity_grid_scan_entry  (CS:0xFF93-0xFFC9)  [padded to 0xFFD0 with 3x dw 0]
; Loads creature HP into BP, runs hero_contact_box_test (AC59) and then
; weapon occupancy-grid scan + damage_apply_difficulty (AB56).
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
entity_grid_scan_entry:
        mov word ptr [1E2h], 20h                ; CS:FF93  C706E2012000
        mov word ptr [1E4h], 20h                ; CS:FF99  C706E4012000
        push ax                                 ; CS:FF9F  50
        push bx                                 ; CS:FFA0  53
        push bp                                 ; CS:FFA1  55
        mov bp, [di+8]                          ; CS:FFA2  8B6D08
        add ax, [g_cam_x]                       ; CS:FFA5  03060A00
        add bx, [g_cam_y]                       ; CS:FFA9  031E0C00
        push si                                 ; CS:FFAD  56
        push di                                 ; CS:FFAE  57
        call 0A9E4h                             ; CS:FFAF  E832AA
        pop di                                  ; CS:FFB2  5F
        pop si                                  ; CS:FFB3  5E
        mov [di+8], bp                          ; CS:FFB4  896D08
        or bp, bp                               ; CS:FFB7  0BED
        pop bp                                  ; CS:FFB9  5D
        pop bx                                  ; CS:FFBA  5B
        pop ax                                  ; CS:FFBB  58
        js loc_FFBF                             ; CS:FFBC  7801
        ret                                     ; CS:FFBE  C3
loc_FFBF:
        mov word ptr [di+4], 0FFFFh             ; CS:FFBF  C74504FFFF
        mov word ptr [di+6], 0                  ; CS:FFC4  C745060000
        ret                                     ; CS:FFC9  C3
        dw 0                                    ; CS:FFCA  0000  | data/alignment
        dw 0                                    ; CS:FFCC  0000  | data/alignment
        dw 0                                    ; CS:FFCE  0000  | data/alignment

CODE    ENDS
        END
