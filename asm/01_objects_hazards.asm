; =============================================================================
; asm/01_objects_hazards.asm
; GODS (DOS) — Levers, Object Walkers, Category-5 Scenery, Retracting Spikes,
;              Inventory Panel, Camera Init, Post-Load Atlas & Obj Desc Init
; Target: Borland TASM 2.0 (16-bit 8086 real mode, JUMPS /m)
; Source: game/GAME.EXE via analysis/disasm/cs_full.asm (linear = CS + 0x10000)
; =============================================================================
; RANGE: 0x1045-0x224D

        .8086
        JUMPS
        INCLUDE include/driver_api.inc
        INCLUDE include/constants.inc
        INCLUDE include/structs.inc

CODE    SEGMENT PUBLIC 'CODE'
        ASSUME CS:CODE


; -----------------------------------------------------------------------------
; obj_lever_interact  (CS:0x1045-0x10DC)
; Debounced idle+FIRE lever/switch toggle (called only from PS_IDLE 0x49F2).
; Walks 200 runtime objects (DS:0x8314), filters category 3, matches exact
; {x,y} in lever table (DS:0xA5F8), checks asymmetric proximity box (10DD).
; Special sprites {0x120,0x122,0x124,0xE8} arm delayed anim; others XOR bit 0.
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
obj_lever_interact:
        cmp byte ptr [g_lever_fire_latch], 0    ; CS:1045  803E460300
        jz loc_104F                             ; CS:104A  7403
        jmp loc_10DC                            ; CS:104C  E98D00
loc_104F:
        cmp byte ptr [361h], 0                  ; CS:104F  803E610300
        jz loc_1059                             ; CS:1054  7403
        jmp loc_10DC                            ; CS:1056  E98300
loc_1059:
        cmp byte ptr [g_lever_anim_phase], 0    ; CS:1059  803EA20300
        jns loc_10DC                            ; CS:105E  797C
        mov byte ptr [g_lever_fire_latch], 1    ; CS:1060  C606460301
        mov si, 8314h                           ; CS:1065  BE1483
        mov cx, 0C8h                            ; CS:1068  B9C800
loc_106B:
        cmp word ptr [si+6], 0                  ; CS:106B  837C0600
        jz loc_10D7                             ; CS:106F  7466
        cmp word ptr [si+4], 0                  ; CS:1071  837C0400
        js loc_10D7                             ; CS:1075  7860
        mov ax, [si+4]                          ; CS:1077  8B4404
        mov di, 2A4Eh                           ; CS:107A  BF4E2A
        shl ax, 1                               ; CS:107D  D1E0
        add di, ax                              ; CS:107F  03F8
        shl ax, 1                               ; CS:1081  D1E0
        shl ax, 1                               ; CS:1083  D1E0
        add di, ax                              ; CS:1085  03F8
        cmp byte ptr [di+4], 3                  ; CS:1087  807D0403
        jnz loc_10D7                            ; CS:108B  754A
        mov ax, [si]                            ; CS:108D  8B04
        mov bx, [si+2]                          ; CS:108F  8B5C02
        mov bp, si                              ; CS:1092  8BEE
        call lever_tbl_lookup                   ; CS:1094  E8C400
        xchg si, bp                             ; CS:1097  87F5
        or dx, dx                               ; CS:1099  0BD2
        js loc_10D7                             ; CS:109B  783A
        call obj_lever_prox_check               ; CS:109D  E83D00
        jc loc_10D7                             ; CS:10A0  7235
        cmp word ptr [di], 120h                 ; CS:10A2  813D2001
        jz loc_10BA                             ; CS:10A6  7412
        cmp word ptr [di], 122h                 ; CS:10A8  813D2201
        jz loc_10BA                             ; CS:10AC  740C
        cmp word ptr [di], 124h                 ; CS:10AE  813D2401
        jz loc_10BA                             ; CS:10B2  7406
        cmp word ptr [di], 0E8h                 ; CS:10B4  813DE800
        jnz loc_10C5                            ; CS:10B8  750B
loc_10BA:
        mov [g_lever_anim_obj_ptr], bp          ; CS:10BA  892E0E02
        mov byte ptr [g_lever_anim_phase], 0    ; CS:10BE  C606A20300
        jmp short loc_10CE                      ; CS:10C3  EB09
loc_10C5:
        xor byte ptr [si+4], 1                  ; CS:10C5  80740401
        xor byte ptr [ds:bp+4], 1               ; CS:10C9  3E80760401
loc_10CE:
        push ax                                 ; CS:10CE  50
        mov ax, 62Bh                            ; CS:10CF  B82B06
        call snd_play_sfx_thunk                 ; CS:10D2  E8F511
        pop ax                                  ; CS:10D5  58
        ret                                     ; CS:10D6  C3
loc_10D7:
        add si, 8                               ; CS:10D7  83C608
        loop loc_106B                           ; CS:10DA  E28F
loc_10DC:
        ret                                     ; CS:10DC  C3

; -----------------------------------------------------------------------------
; obj_lever_prox_check  (CS:0x10DD-0x1109)
; Asymmetric hero-vs-lever proximity box:
;   heroX in [objX - 20, objX + 4], heroY in [objY - 32, objY + 16].
; Carry clear = accept, carry set = reject.
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
obj_lever_prox_check:
        mov ax, [si]                            ; CS:10DD  8B04
        mov bx, [g_hero_x]                      ; CS:10DF  8B1E7A01
        add ax, 4                               ; CS:10E3  050400
        cmp bx, ax                              ; CS:10E6  3BD8
        jg loc_1108                             ; CS:10E8  7F1E
        add bx, 18h                             ; CS:10EA  83C318
        cmp bx, ax                              ; CS:10ED  3BD8
        jl loc_1108                             ; CS:10EF  7C17
        mov ax, [si+2]                          ; CS:10F1  8B4402
        mov bx, [g_hero_y]                      ; CS:10F4  8B1E7C01
        add ax, 10h                             ; CS:10F8  051000
        cmp bx, ax                              ; CS:10FB  3BD8
        jg loc_1108                             ; CS:10FD  7F09
        add bx, 30h                             ; CS:10FF  83C330
        cmp bx, ax                              ; CS:1102  3BD8
        jl loc_1108                             ; CS:1104  7C02
        clc                                     ; CS:1106  F8
        ret                                     ; CS:1107  C3
loc_1108:
        stc                                     ; CS:1108  F9
        ret                                     ; CS:1109  C3

obj_walk_110A:
        mov si, 7964h                           ; CS:110A  BE6479
        mov cx, 0C8h                            ; CS:110D  B9C800
        mov bp, 2A4Eh                           ; CS:1110  BD4E2A
loc_1113:
        mov ax, [si+4]                          ; CS:1113  8B4404
        or ax, ax                               ; CS:1116  0BC0
        js loc_1150                             ; CS:1118  7836
        cmp ax, 0C0h                            ; CS:111A  3DC000
        jnl loc_1150                            ; CS:111D  7D31
        mov di, bp                              ; CS:111F  8BFD
        shl ax, 1                               ; CS:1121  D1E0
        add di, ax                              ; CS:1123  03F8
        shl ax, 1                               ; CS:1125  D1E0
        shl ax, 1                               ; CS:1127  D1E0
        add di, ax                              ; CS:1129  03F8
        cmp word ptr [di+4], 3                  ; CS:112B  837D0403
        jnz loc_1150                            ; CS:112F  751F
        mov ax, [si]                            ; CS:1131  8B04
        mov bx, [si+2]                          ; CS:1133  8B5C02
        mov dx, [si+4]                          ; CS:1136  8B5404
        push si                                 ; CS:1139  56
        push dx                                 ; CS:113A  52
        call lever_tbl_lookup                   ; CS:113B  E81D00
        or dx, dx                               ; CS:113E  0BD2
        jns loc_114B                            ; CS:1140  7909
        pop dx                                  ; CS:1142  5A
        pop si                                  ; CS:1143  5E
        mov word ptr [si+4], 0FFFFh             ; CS:1144  C74404FFFF
        jmp short loc_1150                      ; CS:1149  EB05
loc_114B:
        pop dx                                  ; CS:114B  5A
        mov [si+4], dx                          ; CS:114C  895404
        pop si                                  ; CS:114F  5E
loc_1150:
        add si, 6                               ; CS:1150  83C606
        loop loc_1113                           ; CS:1153  E2BE
        mov byte ptr [g_lever_anim_phase], 0FFh ; CS:1155  C606A203FF
        ret                                     ; CS:115A  C3

; -----------------------------------------------------------------------------
; lever_tbl_lookup  (CS:0x115B-0x1170)
; Linear scan of 64-entry lever table (DS:0xA5F8, stride 6) for exact {x,y}.
; Returns DX >= 0 on match, DX = -1 if not found.
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
lever_tbl_lookup:
        mov si, 0A5F8h                          ; CS:115B  BEF8A5
        mov dx, 3Fh                             ; CS:115E  BA3F00
loc_1161:
        cmp ax, [si]                            ; CS:1161  3B04
        jnz loc_116A                            ; CS:1163  7505
        cmp bx, [si+2]                          ; CS:1165  3B5C02
        jz loc_1170                             ; CS:1168  7406
loc_116A:
        add si, 6                               ; CS:116A  83C606
        dec dx                                  ; CS:116D  4A
        jns loc_1161                            ; CS:116E  79F1
loc_1170:
        ret                                     ; CS:1170  C3
loc_1171:
        mov byte ptr [379h], 0                  ; CS:1171  C606790300
loc_1176:
        mov ax, [g_cam_y]                       ; CS:1176  A10C00
        sub ax, [g_saved_cam_y]                 ; CS:1179  2B066401
        jns loc_1181                            ; CS:117D  7902
        neg ax                                  ; CS:117F  F7D8
loc_1181:
        test ax, 20h                            ; CS:1181  A92000
        jnz obj_walk_1196                       ; CS:1184  7510
        ret                                     ; CS:1186  C3
        mov ax, [g_cam_x]                       ; CS:1187  A10A00
        and ax, 1Fh                             ; CS:118A  251F00
        jnz loc_1171                            ; CS:118D  75E2
        cmp byte ptr [379h], 0                  ; CS:118F  803E790300
        jnz loc_1176                            ; CS:1194  75E0

obj_walk_1196:
        mov byte ptr [379h], 1                  ; CS:1196  C606790301
        mov ax, [g_cam_y]                       ; CS:119B  A10C00
        mov [g_saved_cam_y], ax                 ; CS:119E  A36401
        mov ax, [g_cam_x]                       ; CS:11A1  A10A00
        mov bx, [g_cam_y]                       ; CS:11A4  8B1E0C00
        and ax, 0FFE0h                          ; CS:11A8  25E0FF
        and bx, 0FFF0h                          ; CS:11AB  83E3F0
        mov cx, ax                              ; CS:11AE  8BC8
        mov dx, bx                              ; CS:11B0  8BD3
        sub ax, 40h                             ; CS:11B2  2D4000
        sub bx, 30h                             ; CS:11B5  83EB30
        add cx, 180h                            ; CS:11B8  81C18001
        add dx, 0F0h                            ; CS:11BC  81C2F000
        mov [ss:418h], ax                       ; CS:11C0  36A31804
        mov [ss:41Ah], bx                       ; CS:11C4  36891E1A04
        mov [ss:41Ch], cx                       ; CS:11C9  36890E1C04
        mov [ss:41Eh], dx                       ; CS:11CE  3689161E04
        mov si, 8314h                           ; CS:11D3  BE1483
        mov bp, 438h                            ; CS:11D6  BD3804
        mov cx, 0C8h                            ; CS:11D9  B9C800
loc_11DC:
        cmp word ptr [si+4], 0                  ; CS:11DC  837C0400
        js loc_1215                             ; CS:11E0  7833
        mov ax, [si]                            ; CS:11E2  8B04
        mov bx, [si+2]                          ; CS:11E4  8B5C02
        cmp ax, [ss:418h]                       ; CS:11E7  363B061804
        jl loc_1215                             ; CS:11EC  7C27
        cmp ax, [ss:41Ch]                       ; CS:11EE  363B061C04
        jg loc_1215                             ; CS:11F3  7F20
        cmp bx, [ss:41Ah]                       ; CS:11F5  363B1E1A04
        jl loc_1215                             ; CS:11FA  7C19
        cmp bx, [ss:41Eh]                       ; CS:11FC  363B1E1E04
        jg loc_1215                             ; CS:1201  7F12
        test byte ptr [si+6], 1                 ; CS:1203  F6440601
        pushf                                   ; CS:1207  9C
        or byte ptr [si+6], 1                   ; CS:1208  804C0601
        popf                                    ; CS:120C  9D
        jnz loc_121A                            ; CS:120D  750B
        mov byte ptr [bp+0], 0FFh               ; CS:120F  C64600FF
        jmp short loc_121A                      ; CS:1213  EB05
loc_1215:
        mov word ptr [si+6], 0                  ; CS:1215  C744060000
loc_121A:
        add si, 8                               ; CS:121A  83C608
        inc bp                                  ; CS:121D  45
        loop loc_11DC                           ; CS:121E  E2BC
        ret                                     ; CS:1220  C3
        mov di, 0B578h                          ; CS:1221  BF78B5
        mov cx, 0Ah                             ; CS:1224  B90A00
        mov ax, 0FFFFh                          ; CS:1227  B8FFFF
        push ds                                 ; CS:122A  1E
        pop es                                  ; CS:122B  07
loc_122C:
        stosw                                   ; CS:122C  AB
        stosw                                   ; CS:122D  AB
        add di, 6                               ; CS:122E  83C706
        loop loc_122C                           ; CS:1231  E2F9
        mov byte ptr [396h], 0                  ; CS:1233  C606960300
        ret                                     ; CS:1238  C3
loc_1239:
        push cx                                 ; CS:1239  51
        push si                                 ; CS:123A  56
        mov si, 0B578h                          ; CS:123B  BE78B5
        cmp byte ptr [396h], 0                  ; CS:123E  803E960300
        jz loc_1255                             ; CS:1243  7410
        mov cx, 0Ah                             ; CS:1245  B90A00
loc_1248:
        cmp word ptr [si], 0                    ; CS:1248  833C00
        js loc_1255                             ; CS:124B  7808
        add si, 0Ah                             ; CS:124D  83C60A
        loop loc_1248                           ; CS:1250  E2F6
        pop si                                  ; CS:1252  5E
        pop cx                                  ; CS:1253  59
        ret                                     ; CS:1254  C3
loc_1255:
        add ax, [g_cam_x]                       ; CS:1255  03060A00
        add bx, [g_cam_y]                       ; CS:1259  031E0C00
        mov [si], ax                            ; CS:125D  8904
        add si, 2                               ; CS:125F  83C602
        mov [si], bx                            ; CS:1262  891C
        add si, 2                               ; CS:1264  83C602
        mov [si], cx                            ; CS:1267  890C
        add si, 2                               ; CS:1269  83C602
        mov word ptr [si], 6                    ; CS:126C  C7040600
        add si, 2                               ; CS:1270  83C602
        mov word ptr [si], 0FFF4h               ; CS:1273  C704F4FF
        mov byte ptr [396h], 1                  ; CS:1277  C606960301
        pop si                                  ; CS:127C  5E
        pop cx                                  ; CS:127D  59
        ret                                     ; CS:127E  C3
loc_127F:
        ret                                     ; CS:127F  C3
        cmp byte ptr [396h], 0                  ; CS:1280  803E960300
        jz loc_127F                             ; CS:1285  74F8
        mov cx, 0Ah                             ; CS:1287  B90A00
        mov si, 0B578h                          ; CS:128A  BE78B5
        mov byte ptr [396h], 0                  ; CS:128D  C606960300
loc_1292:
        cmp word ptr [si], 0                    ; CS:1292  833C00
        js loc_12C9                             ; CS:1295  7832
        inc byte ptr [396h]                     ; CS:1297  FE069603
        mov ax, [si]                            ; CS:129B  8B04
        mov bx, [si+2]                          ; CS:129D  8B5C02
        sub ax, [g_cam_x]                       ; CS:12A0  2B060A00
        sub bx, [g_cam_y]                       ; CS:12A4  2B1E0C00
        push cx                                 ; CS:12A8  51
        mov cx, [si+6]                          ; CS:12A9  8B4C06
        add cx, 50h                             ; CS:12AC  83C150
        push si                                 ; CS:12AF  56
        mov [g_blit_x], ax                      ; CS:12B0  A30400
        mov [g_blit_y], bx                      ; CS:12B3  891E0600
        mov [g_blit_sprite_id], cx              ; CS:12B7  890E0800
        call gfx_thunk_blit_spr2                ; CS:12BB  E8B022
        pop si                                  ; CS:12BE  5E
        pop cx                                  ; CS:12BF  59
        dec word ptr [si+6]                     ; CS:12C0  FF4C06
        jns loc_12C9                            ; CS:12C3  7904
        mov word ptr [si], 0FFFFh               ; CS:12C5  C704FFFF
loc_12C9:
        add si, 0Ah                             ; CS:12C9  83C60A
        loop loc_1292                           ; CS:12CC  E2C4
        ret                                     ; CS:12CE  C3
loc_12CF:
        mov cx, [si+4]                          ; CS:12CF  8B4C04
        sub cx, 0Ch                             ; CS:12D2  83E90C
        sar cx, 1                               ; CS:12D5  D1F9
        shl cx, 1                               ; CS:12D7  D1E1
        shl cx, 1                               ; CS:12D9  D1E1
        shl cx, 1                               ; CS:12DB  D1E1
        shl cx, 1                               ; CS:12DD  D1E1
        lodsw                                   ; CS:12DF  AD
        mov bx, ax                              ; CS:12E0  8BD8
        lodsw                                   ; CS:12E2  AD
        mov dx, ax                              ; CS:12E3  8BD0
        mov si, 0D8E6h                          ; CS:12E5  BEE6D8
        add si, cx                              ; CS:12E8  03F1
loc_12EA:
        mov cx, 0Ah                             ; CS:12EA  B90A00
        mov di, 0B654h                          ; CS:12ED  BF54B6
        push bp                                 ; CS:12F0  55
        push ds                                 ; CS:12F1  1E
        pop es                                  ; CS:12F2  07
loc_12F3:
        mov [di], bx                            ; CS:12F3  891D
        add di, 2                               ; CS:12F5  83C702
        mov [di], dx                            ; CS:12F8  8915
        add di, 2                               ; CS:12FA  83C702
        call 3836h                              ; CS:12FD  E83625
        mov bp, ax                              ; CS:1300  8BE8
        and bp, 7                               ; CS:1302  83E507
        inc bp                                  ; CS:1305  45
        test ax, 80h                            ; CS:1306  A98000
        jz loc_130D                             ; CS:1309  7402
        neg bp                                  ; CS:130B  F7DD
loc_130D:
        mov [di], bp                            ; CS:130D  892D
        add di, 2                               ; CS:130F  83C702
        call 3836h                              ; CS:1312  E82125
        and ax, 7                               ; CS:1315  250700
        add ax, 3                               ; CS:1318  050300
        neg ax                                  ; CS:131B  F7D8
        mov [di], ax                            ; CS:131D  8905
        add di, 2                               ; CS:131F  83C702
        movsw                                   ; CS:1322  A5
        loop loc_12F3                           ; CS:1323  E2CE
        pop bp                                  ; CS:1325  5D
        mov byte ptr [397h], 1                  ; CS:1326  C606970301
        ret                                     ; CS:132B  C3
loc_132C:
        ret                                     ; CS:132C  C3
        cmp byte ptr [397h], 0                  ; CS:132D  803E970300
        jz loc_132C                             ; CS:1332  74F8
        mov si, 0B654h                          ; CS:1334  BE54B6
        mov cx, 0Ah                             ; CS:1337  B90A00
        mov byte ptr [397h], 0                  ; CS:133A  C606970300
loc_133F:
        push cx                                 ; CS:133F  51
        cmp word ptr [si+8], 0                  ; CS:1340  837C0800
        js loc_13B0                             ; CS:1344  786A
        mov ax, [si]                            ; CS:1346  8B04
        mov bx, [si+2]                          ; CS:1348  8B5C02
        add ax, [si+4]                          ; CS:134B  034404
        add bx, [si+6]                          ; CS:134E  035C06
        mov [si], ax                            ; CS:1351  8904
        mov [si+2], bx                          ; CS:1353  895C02
        mov cx, [si+8]                          ; CS:1356  8B4C08
        add cx, 0AAh                            ; CS:1359  81C1AA00
        push si                                 ; CS:135D  56
        sub ax, [g_cam_x]                       ; CS:135E  2B060A00
        sub bx, [g_cam_y]                       ; CS:1362  2B1E0C00
        mov [g_blit_x], ax                      ; CS:1366  A30400
        mov [g_blit_y], bx                      ; CS:1369  891E0600
        mov [g_blit_sprite_id], cx              ; CS:136D  890E0800
        call gfx_thunk_blit_spr2                ; CS:1371  E8FA21
        pop si                                  ; CS:1374  5E
        inc word ptr [si+6]                     ; CS:1375  FF4406
        cmp word ptr [si+6], 4                  ; CS:1378  837C0604
        jl loc_1383                             ; CS:137C  7C05
        mov word ptr [si+6], 4                  ; CS:137E  C744060400
loc_1383:
        cmp word ptr [si+4], 0                  ; CS:1383  837C0400
        jns loc_1395                            ; CS:1387  790C
        inc word ptr [si+4]                     ; CS:1389  FF4404
        js loc_139F                             ; CS:138C  7811
        mov word ptr [si+4], 0                  ; CS:138E  C744040000
        jmp short loc_139F                      ; CS:1393  EB0A
loc_1395:
        dec word ptr [si+4]                     ; CS:1395  FF4C04
        jnl loc_139F                            ; CS:1398  7D05
        mov word ptr [si+4], 0                  ; CS:139A  C744040000
loc_139F:
        cmp word ptr [si+6], 4                  ; CS:139F  837C0604
        jnz loc_13AB                            ; CS:13A3  7506
        cmp word ptr [si+4], 0                  ; CS:13A5  837C0400
        jz loc_13B7                             ; CS:13A9  740C
loc_13AB:
        mov byte ptr [397h], 1                  ; CS:13AB  C606970301
loc_13B0:
        pop cx                                  ; CS:13B0  59
        add si, 0Ah                             ; CS:13B1  83C60A
        loop loc_133F                           ; CS:13B4  E289
        ret                                     ; CS:13B6  C3
loc_13B7:
        call obj_alloc_slot                     ; CS:13B7  E81D25
        js loc_13B0                             ; CS:13BA  78F4
        mov ax, [si]                            ; CS:13BC  8B04
        mov [ds:bp+0], ax                       ; CS:13BE  3E894600
        mov ax, [si+2]                          ; CS:13C2  8B4402
        mov [ds:bp+2], ax                       ; CS:13C5  3E894602
        mov ax, [si+8]                          ; CS:13C9  8B4408
        mov [ds:bp+4], ax                       ; CS:13CC  3E894604
        mov word ptr [ds:bp+6], 1               ; CS:13D0  3EC746060100
        mov word ptr [si+8], 0FFFFh             ; CS:13D6  C74408FFFF
        mov bp, 438h                            ; CS:13DB  BD3804
        add bp, dx                              ; CS:13DE  03EA
        mov byte ptr [bp+0], 0FFh               ; CS:13E0  C64600FF
        jmp short loc_13B0                      ; CS:13E4  EBCA
loc_13E6:
        push ax                                 ; CS:13E6  50
        push bx                                 ; CS:13E7  53
        mov al, [ss:si]                         ; CS:13E8  368A04
        add al, 4                               ; CS:13EB  0404
        mov ah, 5                               ; CS:13ED  B405
        call snd_play_sfx_thunk                 ; CS:13EF  E8D80E
        pop bx                                  ; CS:13F2  5B
        pop ax                                  ; CS:13F3  58
        pop si                                  ; CS:13F4  5E
        jmp short loc_1416                      ; CS:13F5  EB1F
loc_13F7:
        mov dl, [bp+0]                          ; CS:13F7  8A5600
        cmp dl, 18h                             ; CS:13FA  80FA18
        jz loc_142D                             ; CS:13FD  742E
        mov di, 0DF2Ch                          ; CS:13FF  BF2CDF
        xor dh, dh                              ; CS:1402  32F6
        add di, dx                              ; CS:1404  03FA
        mov al, [di]                            ; CS:1406  8A05
        cbw                                     ; CS:1408  98
        push si                                 ; CS:1409  56
        mov si, 5450h                           ; CS:140A  BE5054
        add si, dx                              ; CS:140D  03F2
        cmp byte ptr [ss:si], 0                 ; CS:140F  36803C00
        jnz loc_13E6                            ; CS:1413  75D1
        pop si                                  ; CS:1415  5E
loc_1416:
        add [si+2], ax                          ; CS:1416  014402
        inc dl                                  ; CS:1419  FEC2
        cmp dl, 18h                             ; CS:141B  80FA18
        jl loc_1422                             ; CS:141E  7C02
        mov dl, 18h                             ; CS:1420  B218
loc_1422:
        mov [bp+0], dl                          ; CS:1422  885600
        mov ax, [si]                            ; CS:1425  8B04
        mov bx, [si+2]                          ; CS:1427  8B5C02
        jmp loc_15F1                            ; CS:142A  E9C401
loc_142D:
        mov ax, [si]                            ; CS:142D  8B04
        jmp obj_category_dispatch               ; CS:142F  E90201

destructible_update:
        mov byte ptr [398h], 0                  ; CS:1432  C606980300
        mov byte ptr [399h], 0                  ; CS:1437  C606990300
        mov byte ptr [g_onscreen_obj_cnt], 0    ; CS:143C  C6069A0300
        mov word ptr [208h], 0B5DCh             ; CS:1441  C7060802DCB5
        inc byte ptr [39Bh]                     ; CS:1447  FE069B03
        and byte ptr [39Bh], 1Fh                ; CS:144B  80269B031F
        cmp byte ptr [g_tick_flip], 0           ; CS:1450  803E6C0300
        jz loc_146B                             ; CS:1455  7414
        inc byte ptr [39Ch]                     ; CS:1457  FE069C03
        and byte ptr [39Ch], 3                  ; CS:145B  80269C0303
        inc byte ptr [39Dh]                     ; CS:1460  FE069D03
        and byte ptr [39Dh], 3                  ; CS:1464  80269D0303
        jmp short loc_147B                      ; CS:1469  EB10
loc_146B:
        inc byte ptr [39Eh]                     ; CS:146B  FE069E03
        cmp byte ptr [39Eh], 5                  ; CS:146F  803E9E0305
        jl loc_147B                             ; CS:1474  7C05
        mov byte ptr [39Eh], 0                  ; CS:1476  C6069E0300
loc_147B:
        inc byte ptr [39Fh]                     ; CS:147B  FE069F03
        cmp byte ptr [39Fh], 6                  ; CS:147F  803E9F0306
        jl loc_148B                             ; CS:1484  7C05
        mov byte ptr [39Fh], 0                  ; CS:1486  C6069F0300
loc_148B:
        inc byte ptr [3A0h]                     ; CS:148B  FE06A003
        and byte ptr [3A0h], 7                  ; CS:148F  8026A00307
        mov word ptr [ss:430h], 0C7h            ; CS:1494  36C7063004C700
        mov bp, 438h                            ; CS:149B  BD3804
        mov si, 8314h                           ; CS:149E  BE1483
loc_14A1:
        cmp byte ptr [si+6], 0                  ; CS:14A1  807C0600
        jz loc_14AD                             ; CS:14A5  7406
        cmp word ptr [si+4], 0                  ; CS:14A7  837C0400
        jns loc_1511                            ; CS:14AB  7964
loc_14AD:
        add si, 8                               ; CS:14AD  83C608
        inc bp                                  ; CS:14B0  45
        dec word ptr [ss:430h]                  ; CS:14B1  36FF0E3004
        jns loc_14A1                            ; CS:14B6  79E9
        cmp byte ptr [399h], 0                  ; CS:14B8  803E990300
        jz loc_14C4                             ; CS:14BD  7405
        mov byte ptr [398h], 1                  ; CS:14BF  C606980301
loc_14C4:
        cmp byte ptr [g_onscreen_obj_cnt], 0    ; CS:14C4  803E9A0300
        jz loc_14F0                             ; CS:14C9  7425
        cmp byte ptr [3DFh], 0                  ; CS:14CB  803EDF0300
        jz loc_14D3                             ; CS:14D0  7401
        ret                                     ; CS:14D2  C3
loc_14D3:
        cmp byte ptr [cs:smc_gate_071D], 0C3h   ; CS:14D3  2E803E1D07C3  | SMC -> smc_gate_071D
        jnz loc_14F0                            ; CS:14D9  7515
        cmp byte ptr [g_flag_3ab], 0            ; CS:14DB  803EAB0300
        jnz loc_14F0                            ; CS:14E0  750E
        push ax                                 ; CS:14E2  50
        mov ax, 197h                            ; CS:14E3  B89701
        call snd_play_sfx_thunk                 ; CS:14E6  E8E10D
        pop ax                                  ; CS:14E9  58
        mov byte ptr [3DFh], 1                  ; CS:14EA  C606DF0301
        ret                                     ; CS:14EF  C3
loc_14F0:
        cmp byte ptr [3DFh], 0                  ; CS:14F0  803EDF0300
        jnz loc_14F8                            ; CS:14F5  7501
        ret                                     ; CS:14F7  C3
loc_14F8:
        cmp byte ptr [85h], 2                   ; CS:14F8  803E850002
        jnz loc_1506                            ; CS:14FD  7507
        cmp byte ptr [g_barrier_hit_flag], 0    ; CS:14FF  803E950300
        jnz loc_150B                            ; CS:1504  7505
loc_1506:
        mov al, 97h                             ; CS:1506  B097
        call snd_stop_sfx_thunk                 ; CS:1508  E8CB0D
loc_150B:
        mov byte ptr [3DFh], 0                  ; CS:150B  C606DF0300
        ret                                     ; CS:1510  C3
loc_1511:
        push si                                 ; CS:1511  56
        push bp                                 ; CS:1512  55
        mov [20Ah], si                          ; CS:1513  89360A02
        mov ax, [si]                            ; CS:1517  8B04
        mov bx, [si+2]                          ; CS:1519  8B5C02
        mov cx, [si+4]                          ; CS:151C  8B4C04
        mov dl, [bp+0]                          ; CS:151F  8A5600
        mov [3A1h], dl                          ; CS:1522  8816A103
        mov [ss:432h], bx                       ; CS:1526  36891E3204
        cmp byte ptr [bp+0], 0                  ; CS:152B  807E0000
        js obj_category_dispatch                ; CS:152F  7803
        jmp loc_13F7                            ; CS:1531  E9C3FE

; -----------------------------------------------------------------------------
; obj_category_dispatch / obj_cat5_scenery_dispatch  (CS:0x1534-0x1AD5)
; Per-object category dispatch called inline in destructible_update (0x1432).
; Category 4 -> spike_draw_body (0x1B5B). Category 5 -> sprite-id jump table
; at g_cat5_scenery_tbl (DS:0xDFB0, 13 entries + default, purely visual).
; Ref: docs/destructible-and-hazards.md [PROVEN]/[STATIC]
; -----------------------------------------------------------------------------
obj_category_dispatch:
        add bx, 10h                             ; CS:1534  83C310
        and ax, 0FFE0h                          ; CS:1537  25E0FF
        and bx, 0FFF0h                          ; CS:153A  83E3F0
        sar ax, 1                               ; CS:153D  D1F8
        sar ax, 1                               ; CS:153F  D1F8
        sar ax, 1                               ; CS:1541  D1F8
        sar ax, 1                               ; CS:1543  D1F8
        sar ax, 1                               ; CS:1545  D1F8
        shl bx, 1                               ; CS:1547  D1E3
        shl bx, 1                               ; CS:1549  D1E3
        shl bx, 1                               ; CS:154B  D1E3
        add ax, bx                              ; CS:154D  03C3
        mov di, 5004h                           ; CS:154F  BF0450
        add di, ax                              ; CS:1552  03F8
        cmp byte ptr [di], 1                    ; CS:1554  803D01
        jnz loc_1561                            ; CS:1557  7508
        cmp byte ptr [di-80h], 1                ; CS:1559  807D8001
        jnz loc_15AA                            ; CS:155D  754B
        jmp short loc_1587                      ; CS:155F  EB26
loc_1561:
        sub di, ax                              ; CS:1561  2BF8
        mov ax, [si]                            ; CS:1563  8B04
        add ax, 0Fh                             ; CS:1565  050F00
        and ax, 0FFE0h                          ; CS:1568  25E0FF
        sar ax, 1                               ; CS:156B  D1F8
        sar ax, 1                               ; CS:156D  D1F8
        sar ax, 1                               ; CS:156F  D1F8
        sar ax, 1                               ; CS:1571  D1F8
        sar ax, 1                               ; CS:1573  D1F8
        add ax, bx                              ; CS:1575  03C3
        add di, ax                              ; CS:1577  03F8
        cmp byte ptr [di], 1                    ; CS:1579  803D01
        jnz loc_1587                            ; CS:157C  7509
        sub di, 80h                             ; CS:157E  81EF8000
        cmp byte ptr [di], 1                    ; CS:1582  803D01
        jnz loc_15CB                            ; CS:1585  7544
loc_1587:
        add word ptr [si+2], 4                  ; CS:1587  83440204
        mov byte ptr [bp+0], 0FFh               ; CS:158B  C64600FF
        and word ptr [si+2], 0FFFCh             ; CS:158F  836402FC
        mov ax, [si]                            ; CS:1593  8B04
        mov bx, [si+2]                          ; CS:1595  8B5C02
        cmp bx, 400h                            ; CS:1598  81FB0004
        jl loc_15F1                             ; CS:159C  7C53
        mov word ptr [si+4], 0FFFFh             ; CS:159E  C74404FFFF
        mov word ptr [si+6], 0                  ; CS:15A3  C744060000
        jmp short loc_15F1                      ; CS:15A8  EB47
loc_15AA:
        sub di, ax                              ; CS:15AA  2BF8
        mov ax, [si]                            ; CS:15AC  8B04
        add ax, 0Fh                             ; CS:15AE  050F00
        and ax, 0FFE0h                          ; CS:15B1  25E0FF
        sar ax, 1                               ; CS:15B4  D1F8
        sar ax, 1                               ; CS:15B6  D1F8
        sar ax, 1                               ; CS:15B8  D1F8
        sar ax, 1                               ; CS:15BA  D1F8
        sar ax, 1                               ; CS:15BC  D1F8
        add ax, bx                              ; CS:15BE  03C3
        add di, ax                              ; CS:15C0  03F8
        sub di, 80h                             ; CS:15C2  81EF8000
        cmp byte ptr [di], 1                    ; CS:15C6  803D01
        jz loc_1587                             ; CS:15C9  74BC
loc_15CB:
        mov bl, [si+2]                          ; CS:15CB  8A5C02
        and bl, 0Ch                             ; CS:15CE  80E30C
        cmp bl, 0                               ; CS:15D1  80FB00
        jg loc_1587                             ; CS:15D4  7FB1
        and word ptr [si+2], 0FFFCh             ; CS:15D6  836402FC
        cmp byte ptr [bp+0], 18h                ; CS:15DA  807E0018
        jz loc_15EC                             ; CS:15DE  740C
        mov byte ptr [bp+0], 0                  ; CS:15E0  C6460000
        push ax                                 ; CS:15E4  50
        mov ax, 504h                            ; CS:15E5  B80405
        call snd_play_sfx_thunk                 ; CS:15E8  E8DF0C
        pop ax                                  ; CS:15EB  58
loc_15EC:
        mov ax, [si]                            ; CS:15EC  8B04
        mov bx, [si+2]                          ; CS:15EE  8B5C02
loc_15F1:
        sub ax, [g_cam_x]                       ; CS:15F1  2B060A00
        cmp cx, 0C0h                            ; CS:15F5  81F9C000
        jl loc_15FE                             ; CS:15F9  7C03
        jmp loc_1DA0                            ; CS:15FB  E9A207
loc_15FE:
        mov dx, cx                              ; CS:15FE  8BD1
        mov di, 2A4Eh                           ; CS:1600  BF4E2A
        shl cx, 1                               ; CS:1603  D1E1
        add di, cx                              ; CS:1605  03F9
        shl cx, 1                               ; CS:1607  D1E1
        shl cx, 1                               ; CS:1609  D1E1
        add di, cx                              ; CS:160B  03F9
        cmp byte ptr [di+4], 3                  ; CS:160D  807D0403
        jl loc_162E                             ; CS:1611  7C1B
        mov cx, [ss:432h]                       ; CS:1613  368B0E3204
        mov [si+2], cx                          ; CS:1618  894C02
        mov bx, cx                              ; CS:161B  8BD9
        cmp byte ptr [di+4], 4                  ; CS:161D  807D0404
        jnz loc_1626                            ; CS:1621  7503
        jmp spike_draw_body                     ; CS:1623  E93505
loc_1626:
        jng loc_162B                            ; CS:1626  7E03
        jmp obj_cat5_scenery_dispatch           ; CS:1628  E98F03
loc_162B:
        jmp lever_anim_step                     ; CS:162B  E9D306
loc_162E:
        sub bx, [g_cam_y]                       ; CS:162E  2B1E0C00
        inc byte ptr [398h]                     ; CS:1632  FE069803
        cmp byte ptr [398h], 14h                ; CS:1636  803E980314
        jg loc_1669                             ; CS:163B  7F2C
        cmp dx, 2Dh                             ; CS:163D  83FA2D
        jnz loc_1652                            ; CS:1640  7510
        mov word ptr [208h], 0B5DCh             ; CS:1642  C7060802DCB5
        mov byte ptr [398h], 14h                ; CS:1648  C606980314
        mov byte ptr [399h], 1                  ; CS:164D  C606990301
loc_1652:
        push di                                 ; CS:1652  57
        push ds                                 ; CS:1653  1E
        pop es                                  ; CS:1654  07
        mov di, [208h]                          ; CS:1655  8B3E0802
        stosw                                   ; CS:1659  AB
        mov cx, ax                              ; CS:165A  8BC8
        mov ax, bx                              ; CS:165C  8BC3
        stosw                                   ; CS:165E  AB
        mov ax, dx                              ; CS:165F  8BC2
        stosw                                   ; CS:1661  AB
        mov ax, cx                              ; CS:1662  8BC1
        mov [208h], di                          ; CS:1664  893E0802
        pop di                                  ; CS:1668  5F
loc_1669:
        mov cx, [di]                            ; CS:1669  8B0D
        cmp cx, 0FDh                            ; CS:166B  81F9FD00
        jz loc_1699                             ; CS:166F  7428
        cmp cx, 0E0h                            ; CS:1671  81F9E000
        jz loc_16E5                             ; CS:1675  746E
        cmp cx, 117h                            ; CS:1677  81F91701
        jz loc_16AC                             ; CS:167B  742F
        cmp cx, 118h                            ; CS:167D  81F91801
        jz loc_16D1                             ; CS:1681  744E
loc_1683:
        mov [g_blit_x], ax                      ; CS:1683  A30400
        mov [g_blit_y], bx                      ; CS:1686  891E0600
        mov [g_blit_sprite_id], cx              ; CS:168A  890E0800
        call loc_177D                           ; CS:168E  E8EC00
        call gfx_thunk_blit_spr2                ; CS:1691  E8DA1E
        pop bp                                  ; CS:1694  5D
        pop si                                  ; CS:1695  5E
        jmp loc_14AD                            ; CS:1696  E914FE
loc_1699:
        mov cl, [39Eh]                          ; CS:1699  8A0E9E03
        sub ch, ch                              ; CS:169D  2AED
        shl cx, 1                               ; CS:169F  D1E1
        push si                                 ; CS:16A1  56
        mov si, 0DFA6h                          ; CS:16A2  BEA6DF
        add si, cx                              ; CS:16A5  03F1
        mov cx, [si]                            ; CS:16A7  8B0C
        pop si                                  ; CS:16A9  5E
        jmp short loc_1683                      ; CS:16AA  EBD7
loc_16AC:
        mov cl, [39Dh]                          ; CS:16AC  8A0E9D03
        sub ch, ch                              ; CS:16B0  2AED
        shl cx, 1                               ; CS:16B2  D1E1
        mov si, 0DF9Eh                          ; CS:16B4  BE9EDF
        add si, cx                              ; CS:16B7  03F1
        mov cx, [si]                            ; CS:16B9  8B0C
loc_16BB:
        sub bx, 8                               ; CS:16BB  83EB08
        mov [g_blit_x], ax                      ; CS:16BE  A30400
        mov [g_blit_y], bx                      ; CS:16C1  891E0600
        mov [g_blit_sprite_id], cx              ; CS:16C5  890E0800
        call gfx_thunk_blit_spr1                ; CS:16C9  E89D1E
        pop bp                                  ; CS:16CC  5D
        pop si                                  ; CS:16CD  5E
        jmp loc_14AD                            ; CS:16CE  E9DCFD
loc_16D1:
        call loc_16F9                           ; CS:16D1  E82500
        mov cl, [39Dh]                          ; CS:16D4  8A0E9D03
        sub ch, ch                              ; CS:16D8  2AED
        shl cx, 1                               ; CS:16DA  D1E1
        mov si, 0DF96h                          ; CS:16DC  BE96DF
        add si, cx                              ; CS:16DF  03F1
        mov cx, [si]                            ; CS:16E1  8B0C
        jmp short loc_16BB                      ; CS:16E3  EBD6
loc_16E5:
        cmp byte ptr [3A0h], 0                  ; CS:16E5  803EA00300
        jz loc_1683                             ; CS:16EA  7497
        mov cl, [3A0h]                          ; CS:16EC  8A0EA003
        xor ch, ch                              ; CS:16F0  32ED
        add cx, 193h                            ; CS:16F2  81C19301
        dec cx                                  ; CS:16F6  49
        jmp short loc_1683                      ; CS:16F7  EB8A
loc_16F9:
        push si                                 ; CS:16F9  56
        push di                                 ; CS:16FA  57
        push bp                                 ; CS:16FB  55
        push dx                                 ; CS:16FC  52
        push cx                                 ; CS:16FD  51
        push bx                                 ; CS:16FE  53
        push ax                                 ; CS:16FF  50
        cmp byte ptr [360h], 0                  ; CS:1700  803E600300
        jnz loc_175C                            ; CS:1705  7555
        add bx, 8                               ; CS:1707  83C308
        add ax, 8                               ; CS:170A  050800
        call loc_177D                           ; CS:170D  E86D00
        jnc loc_175C                            ; CS:1710  734A
        mov byte ptr [360h], 1                  ; CS:1712  C606600301
        mov ax, 0D40h                           ; CS:1717  B8400D
        mov bx, 320h                            ; CS:171A  BB2003
        mov cx, 15h                             ; CS:171D  B91500
        mov dx, 9                               ; CS:1720  BA0900
        mov bp, 10h                             ; CS:1723  BD1000
        call loc_1764                           ; CS:1726  E83B00
        add ax, 8                               ; CS:1729  050800
        add bx, 12h                             ; CS:172C  83C312
        mov cx, 10h                             ; CS:172F  B91000
        mov dx, 8                               ; CS:1732  BA0800
        call loc_1764                           ; CS:1735  E82C00
        add bx, 12h                             ; CS:1738  83C312
        mov cx, 12h                             ; CS:173B  B91200
        mov dx, 8                               ; CS:173E  BA0800
        call loc_1764                           ; CS:1741  E82000
        pop bx                                  ; CS:1744  5B
        pop dx                                  ; CS:1745  5A
        push dx                                 ; CS:1746  52
        push bx                                 ; CS:1747  53
        add bx, [g_cam_x]                       ; CS:1748  031E0A00
        add dx, [g_cam_y]                       ; CS:174C  03160C00
        add bx, 8                               ; CS:1750  83C308
        add dx, 8                               ; CS:1753  83C208
        mov si, 0D90Eh                          ; CS:1756  BE0ED9
        call loc_12EA                           ; CS:1759  E88EFB
loc_175C:
        pop ax                                  ; CS:175C  58
        pop bx                                  ; CS:175D  5B
        pop cx                                  ; CS:175E  59
        pop dx                                  ; CS:175F  5A
        pop bp                                  ; CS:1760  5D
        pop di                                  ; CS:1761  5F
        pop si                                  ; CS:1762  5E
        ret                                     ; CS:1763  C3
loc_1764:
        push ax                                 ; CS:1764  50
        push dx                                 ; CS:1765  52
loc_1766:
        push ax                                 ; CS:1766  50
        push bx                                 ; CS:1767  53
        push cx                                 ; CS:1768  51
        push dx                                 ; CS:1769  52
        push bp                                 ; CS:176A  55
        call 0C041h                             ; CS:176B  E8D3A8
        pop bp                                  ; CS:176E  5D
        pop dx                                  ; CS:176F  5A
        pop cx                                  ; CS:1770  59
        pop bx                                  ; CS:1771  5B
        pop ax                                  ; CS:1772  58
        add ax, bp                              ; CS:1773  03C5
        dec dx                                  ; CS:1775  4A
        jns loc_1766                            ; CS:1776  79EE
        pop dx                                  ; CS:1778  5A
        pop ax                                  ; CS:1779  58
        ret                                     ; CS:177A  C3
loc_177B:
        clc                                     ; CS:177B  F8
        ret                                     ; CS:177C  C3
loc_177D:
        cmp word ptr [g_hero_hp_bar], 0         ; CS:177D  833E9A0100
        js loc_177B                             ; CS:1782  78F7
        push cx                                 ; CS:1784  51
        push bx                                 ; CS:1785  53
        push ax                                 ; CS:1786  50
        mov cx, [g_hero_x]                      ; CS:1787  8B0E7A01
        mov dx, [g_hero_y]                      ; CS:178B  8B167C01
        sub cx, [g_cam_x]                       ; CS:178F  2B0E0A00
        sub dx, [g_cam_y]                       ; CS:1793  2B160C00
        mov di, cx                              ; CS:1797  8BF9
        add ax, 8                               ; CS:1799  050800
        add bx, 8                               ; CS:179C  83C308
        sub cx, 4                               ; CS:179F  83E904
        add di, 24h                             ; CS:17A2  83C724
        cmp ax, cx                              ; CS:17A5  3BC1
        jl loc_17BD                             ; CS:17A7  7C14
        cmp ax, di                              ; CS:17A9  3BC7
        jg loc_17BD                             ; CS:17AB  7F10
        mov di, dx                              ; CS:17AD  8BFA
        sub dx, 4                               ; CS:17AF  83EA04
        add di, 34h                             ; CS:17B2  83C734
        cmp bx, dx                              ; CS:17B5  3BDA
        jl loc_17BD                             ; CS:17B7  7C04
        cmp bx, di                              ; CS:17B9  3BDF
        jng loc_17C7                            ; CS:17BB  7E0A
loc_17BD:
        pop ax                                  ; CS:17BD  58
        pop bx                                  ; CS:17BE  5B
        pop cx                                  ; CS:17BF  59
        clc                                     ; CS:17C0  F8
        ret                                     ; CS:17C1  C3
loc_17C2:
        pop ax                                  ; CS:17C2  58
        pop bx                                  ; CS:17C3  5B
        pop cx                                  ; CS:17C4  59
        stc                                     ; CS:17C5  F9
        ret                                     ; CS:17C6  C3
loc_17C7:
        mov cx, [si+4]                          ; CS:17C7  8B4C04
        cmp cx, 0C0h                            ; CS:17CA  81F9C000
        jl loc_17D3                             ; CS:17CE  7C03
        jmp loc_1924                            ; CS:17D0  E95101
loc_17D3:
        mov [20Ch], cx                          ; CS:17D3  890E0C02
        mov di, 2A4Eh                           ; CS:17D7  BF4E2A
        mov dx, cx                              ; CS:17DA  8BD1
        shl dx, 1                               ; CS:17DC  D1E2
        add di, dx                              ; CS:17DE  03FA
        shl dx, 1                               ; CS:17E0  D1E2
        shl dx, 1                               ; CS:17E2  D1E2
        add di, dx                              ; CS:17E4  03FA
        cmp byte ptr [di+4], 1                  ; CS:17E6  807D0401
        jg loc_17C2                             ; CS:17EA  7FD6
        jz loc_184E                             ; CS:17EC  7460
        push ax                                 ; CS:17EE  50
        mov ax, 638h                            ; CS:17EF  B83806
        call snd_play_sfx_thunk                 ; CS:17F2  E8D50A
        pop ax                                  ; CS:17F5  58
        mov word ptr [si+4], 0FFFFh             ; CS:17F6  C74404FFFF
        mov word ptr [si+6], 0                  ; CS:17FB  C744060000
        push cx                                 ; CS:1800  51
        mov ax, cx                              ; CS:1801  8BC1
        push si                                 ; CS:1803  56
        mov si, 0EF78h                          ; CS:1804  BE78EF
        sub bx, bx                              ; CS:1807  2BDB
        mov dx, bx                              ; CS:1809  8BD3
        or cx, cx                               ; CS:180B  0BC9
        jz loc_1818                             ; CS:180D  7409
loc_180F:
        cmp bl, [si]                            ; CS:180F  3A1C
        jnz loc_1815                            ; CS:1811  7502
        inc dl                                  ; CS:1813  FEC2
loc_1815:
        inc si                                  ; CS:1815  46
        loop loc_180F                           ; CS:1816  E2F7
loc_1818:
        shl dx, 1                               ; CS:1818  D1E2
        push ax                                 ; CS:181A  50
        mov ax, 638h                            ; CS:181B  B83806
        call snd_play_sfx_thunk                 ; CS:181E  E8A90A
        pop ax                                  ; CS:1821  58
        mov si, 0D8B8h                          ; CS:1822  BEB8D8
        add si, dx                              ; CS:1825  03F2
        mov si, [si]                            ; CS:1827  8B34
        call si                                 ; CS:1829  FFD6
        pop si                                  ; CS:182B  5E
        pop cx                                  ; CS:182C  59
        or dx, dx                               ; CS:182D  0BD2
        jz loc_183C                             ; CS:182F  740B
        dec dx                                  ; CS:1831  4A
        jz loc_1839                             ; CS:1832  7405
        mov byte ptr [g_msg_priority_barrier], 0 ; CS:1834  C606940300
loc_1839:
        call msg_format_item_name               ; CS:1839  E8CD2D
loc_183C:
        pop ax                                  ; CS:183C  58
        pop bx                                  ; CS:183D  5B
        push bx                                 ; CS:183E  53
        push ax                                 ; CS:183F  50
        mov cx, [20Ch]                          ; CS:1840  8B0E0C02
        add cx, 0AAh                            ; CS:1844  81C1AA00
        call loc_1239                           ; CS:1848  E8EEF9
        jmp loc_17BD                            ; CS:184B  E96FFF
loc_184E:
        cmp cx, 0Ch                             ; CS:184E  83F90C
        jl loc_1891                             ; CS:1851  7C3E
        cmp cx, 12h                             ; CS:1853  83F912
        jnl loc_1891                            ; CS:1856  7D39
        test cl, 1                              ; CS:1858  F6C101
        jz loc_1860                             ; CS:185B  7403
        jmp loc_1919                            ; CS:185D  E9B900
loc_1860:
        mov dx, cx                              ; CS:1860  8BD1
        sub dx, 0Ch                             ; CS:1862  83EA0C
        sar dx, 1                               ; CS:1865  D1FA
        add dx, 15h                             ; CS:1867  83C215
        mov ax, di                              ; CS:186A  8BC7
        mov di, 17Eh                            ; CS:186C  BF7E01
        cmp dx, [di]                            ; CS:186F  3B15
        jz loc_18D6                             ; CS:1871  7463
        add di, 2                               ; CS:1873  83C702
        cmp dx, [di]                            ; CS:1876  3B15
        jz loc_18D6                             ; CS:1878  745C
        add di, 2                               ; CS:187A  83C702
        cmp dx, [di]                            ; CS:187D  3B15
        jz loc_18D6                             ; CS:187F  7455
        add di, 2                               ; CS:1881  83C702
        cmp dx, [di]                            ; CS:1884  3B15
        jz loc_18D6                             ; CS:1886  744E
        add di, 2                               ; CS:1888  83C702
        mov [si+4], cx                          ; CS:188B  894C04
        jmp loc_17BD                            ; CS:188E  E92CFF
loc_1891:
        push ax                                 ; CS:1891  50
        mov ax, 638h                            ; CS:1892  B83806
        call snd_play_sfx_thunk                 ; CS:1895  E8320A
        pop ax                                  ; CS:1898  58
        mov word ptr [si+4], 0FFFFh             ; CS:1899  C74404FFFF
        mov word ptr [si+6], 0                  ; CS:189E  C744060000
        push di                                 ; CS:18A3  57
        call msg_format_item_name               ; CS:18A4  E8622D
        pop di                                  ; CS:18A7  5F
        mov ax, [di+6]                          ; CS:18A8  8B4506
        xchg al, ah                             ; CS:18AB  86C4
        clc                                     ; CS:18AD  F8
        adc [g_money_lo], ax                    ; CS:18AE  11069401
        adc word ptr [g_money_hi], 0            ; CS:18B2  8316960100
        sar ax, 1                               ; CS:18B7  D1F8
        sar ax, 1                               ; CS:18B9  D1F8
        sar ax, 1                               ; CS:18BB  D1F8
        mov dx, ax                              ; CS:18BD  8BD0
        push si                                 ; CS:18BF  56
        call loc_1950                           ; CS:18C0  E88D00
        pop si                                  ; CS:18C3  5E
        pop ax                                  ; CS:18C4  58
        pop bx                                  ; CS:18C5  5B
        push bx                                 ; CS:18C6  53
        push ax                                 ; CS:18C7  50
        mov cx, [20Ch]                          ; CS:18C8  8B0E0C02
        add cx, 0AAh                            ; CS:18CC  81C1AA00
        call loc_1239                           ; CS:18D0  E866F9
        jmp loc_17BD                            ; CS:18D3  E9E7FE
loc_18D6:
        push ax                                 ; CS:18D6  50
        mov ax, 52Dh                            ; CS:18D7  B82D05
        call snd_play_sfx_thunk                 ; CS:18DA  E8ED09
        pop ax                                  ; CS:18DD  58
        mov word ptr [di], 0FFFFh               ; CS:18DE  C705FFFF
        or cx, 1                                ; CS:18E2  83C901
        mov [si+4], cx                          ; CS:18E5  894C04
        mov word ptr [si+6], 1                  ; CS:18E8  C744060100
        push ax                                 ; CS:18ED  50
        push si                                 ; CS:18EE  56
        call msg_format_item_name               ; CS:18EF  E8172D
        pop si                                  ; CS:18F2  5E
        pop di                                  ; CS:18F3  5F
        mov ax, [di+6]                          ; CS:18F4  8B4506
        xchg al, ah                             ; CS:18F7  86C4
        clc                                     ; CS:18F9  F8
        adc [g_money_lo], ax                    ; CS:18FA  11069401
        adc word ptr [g_money_hi], 0            ; CS:18FE  8316960100
        sar ax, 1                               ; CS:1903  D1F8
        sar ax, 1                               ; CS:1905  D1F8
        sar ax, 1                               ; CS:1907  D1F8
        mov dx, ax                              ; CS:1909  8BD0
        push si                                 ; CS:190B  56
        call loc_1950                           ; CS:190C  E84100
        pop si                                  ; CS:190F  5E
        call loc_12CF                           ; CS:1910  E8BCF9
        call inv_panel_mark_dirty               ; CS:1913  E87809
        jmp loc_17BD                            ; CS:1916  E9A4FE
loc_1919:
        mov [si+4], cx                          ; CS:1919  894C04
        mov word ptr [si+6], 1                  ; CS:191C  C744060100
        jmp loc_17BD                            ; CS:1921  E999FE
loc_1924:
        mov word ptr [si+4], 0FFFFh             ; CS:1924  C74404FFFF
        mov word ptr [si+6], 0                  ; CS:1929  C744060000
        sub cx, 0C0h                            ; CS:192E  81E9C000
        mov [20Ch], cx                          ; CS:1932  890E0C02
        push si                                 ; CS:1936  56
        mov bx, cx                              ; CS:1937  8BD9
        call 94A7h                              ; CS:1939  E86B7B
        pop si                                  ; CS:193C  5E
        push ax                                 ; CS:193D  50
        mov ax, 638h                            ; CS:193E  B83806
        call snd_play_sfx_thunk                 ; CS:1941  E88609
        pop ax                                  ; CS:1944  58
        pop ax                                  ; CS:1945  58
        pop bx                                  ; CS:1946  5B
        push bx                                 ; CS:1947  53
        push ax                                 ; CS:1948  50
        call loc_1239                           ; CS:1949  E8EDF8
        jmp loc_17BD                            ; CS:194C  E96EFE
        ret                                     ; CS:194F  C3
loc_1950:
        mov si, 3B5h                            ; CS:1950  BEB503
        mov ax, dx                              ; CS:1953  8BC2
        mov bx, 0Ah                             ; CS:1955  BB0A00
        mov cl, 4                               ; CS:1958  B104
        cwd                                     ; CS:195A  99
        div bx                                  ; CS:195B  F7F3
        mov ch, dl                              ; CS:195D  8AEA
        cwd                                     ; CS:195F  99
        div bx                                  ; CS:1960  F7F3
        shl dl, cl                              ; CS:1962  D2E2
        or ch, dl                               ; CS:1964  0AEA
        push cx                                 ; CS:1966  51
        cwd                                     ; CS:1967  99
        div bx                                  ; CS:1968  F7F3
        mov ch, dl                              ; CS:196A  8AEA
        cwd                                     ; CS:196C  99
        div bx                                  ; CS:196D  F7F3
        shl dl, cl                              ; CS:196F  D2E2
        or ch, dl                               ; CS:1971  0AEA
        push cx                                 ; CS:1973  51
        cwd                                     ; CS:1974  99
        div bx                                  ; CS:1975  F7F3
        mov ch, dl                              ; CS:1977  8AEA
        cwd                                     ; CS:1979  99
        div bx                                  ; CS:197A  F7F3
        shl dl, cl                              ; CS:197C  D2E2
        or ch, dl                               ; CS:197E  0AEA
        push cx                                 ; CS:1980  51
        cwd                                     ; CS:1981  99
        div bx                                  ; CS:1982  F7F3
        mov ch, dl                              ; CS:1984  8AEA
        cwd                                     ; CS:1986  99
        div bx                                  ; CS:1987  F7F3
        shl dl, cl                              ; CS:1989  D2E2
        or ch, dl                               ; CS:198B  0AEA
        mov dx, cx                              ; CS:198D  8BD1
        pop cx                                  ; CS:198F  59
        pop bx                                  ; CS:1990  5B
        pop ax                                  ; CS:1991  58
        clc                                     ; CS:1992  F8
        lodsb                                   ; CS:1993  AC
        add al, ah                              ; CS:1994  02C4
        daa                                     ; CS:1996  27
        mov [si-1], al                          ; CS:1997  8844FF
        lodsb                                   ; CS:199A  AC
        adc al, bh                              ; CS:199B  12C7
        daa                                     ; CS:199D  27
        mov [si-1], al                          ; CS:199E  8844FF
        lodsb                                   ; CS:19A1  AC
        adc al, ch                              ; CS:19A2  12C5
        daa                                     ; CS:19A4  27
        mov [si-1], al                          ; CS:19A5  8844FF
        lodsb                                   ; CS:19A8  AC
        adc al, dh                              ; CS:19A9  12C6
        daa                                     ; CS:19AB  27
        mov [si-1], al                          ; CS:19AC  8844FF
        mov byte ptr [70h], 0FFh                ; CS:19AF  C6067000FF
        mov byte ptr [71h], 0FFh                ; CS:19B4  C6067100FF
        ret                                     ; CS:19B9  C3

obj_cat5_scenery_dispatch:
        mov si, 0DFB0h                          ; CS:19BA  BEB0DF
        mov dx, [di]                            ; CS:19BD  8B15
        mov cx, 0Dh                             ; CS:19BF  B90D00
loc_19C2:
        cmp dx, [si]                            ; CS:19C2  3B14
        jz loc_19CE                             ; CS:19C4  7408
        add si, 4                               ; CS:19C6  83C604
        loop loc_19C2                           ; CS:19C9  E2F7
        sub si, 2                               ; CS:19CB  83EE02
loc_19CE:
        mov si, [si+2]                          ; CS:19CE  8B7402
        mov cx, dx                              ; CS:19D1  8BCA
        jmp si                                  ; CS:19D3  FFE6
        sub bx, [g_cam_y]                       ; CS:19D5  2B1E0C00
loc_19D9:
        mov [g_blit_x], ax                      ; CS:19D9  A30400
        mov [g_blit_y], bx                      ; CS:19DC  891E0600
        mov [g_blit_sprite_id], cx              ; CS:19E0  890E0800
        call gfx_thunk_blit_spr2                ; CS:19E4  E8871B
        pop bp                                  ; CS:19E7  5D
        pop si                                  ; CS:19E8  5E
        jmp loc_14AD                            ; CS:19E9  E9C1FA
        sub bx, [g_cam_y]                       ; CS:19EC  2B1E0C00
        mov [g_blit_x], ax                      ; CS:19F0  A30400
        mov [g_blit_y], bx                      ; CS:19F3  891E0600
        mov [g_blit_sprite_id], cx              ; CS:19F7  890E0800
        call gfx_thunk_blit_spr1                ; CS:19FB  E86B1B
        mov ax, [g_blit_sprite_id]              ; CS:19FE  A10800
        mov word ptr [g_blit_sprite_id], 1C0h   ; CS:1A01  C7060800C001
        cmp ax, 11Bh                            ; CS:1A07  3D1B01
        jz loc_1A12                             ; CS:1A0A  7406
        mov word ptr [g_blit_sprite_id], 1C1h   ; CS:1A0C  C7060800C101
loc_1A12:
        add word ptr [g_blit_x], 20h            ; CS:1A12  8306040020
        call gfx_thunk_blit_spr2                ; CS:1A17  E8541B
        pop bp                                  ; CS:1A1A  5D
        pop si                                  ; CS:1A1B  5E
        jmp loc_14AD                            ; CS:1A1C  E98EFA
        sub bx, [g_cam_y]                       ; CS:1A1F  2B1E0C00
        mov [g_blit_x], ax                      ; CS:1A23  A30400
        mov [g_blit_y], bx                      ; CS:1A26  891E0600
        mov [g_blit_sprite_id], cx              ; CS:1A2A  890E0800
        call gfx_thunk_blit_spr1                ; CS:1A2E  E8381B
        pop bp                                  ; CS:1A31  5D
        pop si                                  ; CS:1A32  5E
        jmp loc_14AD                            ; CS:1A33  E977FA
        sub bx, [g_cam_y]                       ; CS:1A36  2B1E0C00
        mov cx, ax                              ; CS:1A3A  8BC8
        sar cx, 1                               ; CS:1A3C  D1F9
        sar cx, 1                               ; CS:1A3E  D1F9
        sar cx, 1                               ; CS:1A40  D1F9
        sar cx, 1                               ; CS:1A42  D1F9
        sar cx, 1                               ; CS:1A44  D1F9
        add cl, [39Dh]                          ; CS:1A46  020E9D03
        and cx, 3                               ; CS:1A4A  83E103
        mov si, 0DFF6h                          ; CS:1A4D  BEF6DF
        shl cx, 1                               ; CS:1A50  D1E1
        add si, cx                              ; CS:1A52  03F1
        mov cx, [si]                            ; CS:1A54  8B0C
        jmp short loc_19D9                      ; CS:1A56  EB81
        sub bx, [g_cam_y]                       ; CS:1A58  2B1E0C00
        mov [g_blit_x], ax                      ; CS:1A5C  A30400
        mov [g_blit_y], bx                      ; CS:1A5F  891E0600
        mov [g_blit_sprite_id], cx              ; CS:1A63  890E0800
        push ax                                 ; CS:1A67  50
        call gfx_thunk_blit_spr2                ; CS:1A68  E8031B
        pop cx                                  ; CS:1A6B  59
        sar cx, 1                               ; CS:1A6C  D1F9
        sar cx, 1                               ; CS:1A6E  D1F9
        sar cx, 1                               ; CS:1A70  D1F9
        sar cx, 1                               ; CS:1A72  D1F9
        sar cx, 1                               ; CS:1A74  D1F9
        add cl, [39Dh]                          ; CS:1A76  020E9D03
        and cx, 3                               ; CS:1A7A  83E103
        mov si, 0DFE6h                          ; CS:1A7D  BEE6DF
        shl cx, 1                               ; CS:1A80  D1E1
        add si, cx                              ; CS:1A82  03F1
        mov cx, [si]                            ; CS:1A84  8B0C
        sub word ptr [g_blit_y], 10h            ; CS:1A86  832E060010
        mov [g_blit_sprite_id], cx              ; CS:1A8B  890E0800
        call gfx_thunk_blit_spr2                ; CS:1A8F  E8DC1A
        pop bp                                  ; CS:1A92  5D
        pop si                                  ; CS:1A93  5E
        jmp loc_14AD                            ; CS:1A94  E916FA
        sub bx, [g_cam_y]                       ; CS:1A97  2B1E0C00
        mov [g_blit_x], ax                      ; CS:1A9B  A30400
        mov [g_blit_y], bx                      ; CS:1A9E  891E0600
        mov [g_blit_sprite_id], cx              ; CS:1AA2  890E0800
        push ax                                 ; CS:1AA6  50
        call gfx_thunk_blit_spr2                ; CS:1AA7  E8C41A
        pop cx                                  ; CS:1AAA  59
        sar cx, 1                               ; CS:1AAB  D1F9
        sar cx, 1                               ; CS:1AAD  D1F9
        sar cx, 1                               ; CS:1AAF  D1F9
        sar cx, 1                               ; CS:1AB1  D1F9
        sar cx, 1                               ; CS:1AB3  D1F9
        add cl, [39Dh]                          ; CS:1AB5  020E9D03
        and cl, 3                               ; CS:1AB9  80E103
        mov si, 0DFEEh                          ; CS:1ABC  BEEEDF
        shl cx, 1                               ; CS:1ABF  D1E1
        add si, cx                              ; CS:1AC1  03F1
        mov cx, [si]                            ; CS:1AC3  8B0C
        sub word ptr [g_blit_y], 10h            ; CS:1AC5  832E060010
        mov [g_blit_sprite_id], cx              ; CS:1ACA  890E0800
        call gfx_thunk_blit_spr2                ; CS:1ACE  E89D1A
        pop bp                                  ; CS:1AD1  5D
        pop si                                  ; CS:1AD2  5E
        jmp loc_14AD                            ; CS:1AD3  E9D7F9

; -----------------------------------------------------------------------------
; obj_onscreen_tally  (CS:0x1AD6-0x1AF5)
; Tests (AX, BX) against screen bounds to bump g_onscreen_obj_cnt (DS:0x039A).
; Does NOT touch CX (sprite id survives into spike base-crop draw).
; Ref: docs/destructible-and-hazards.md [PROVEN]
; -----------------------------------------------------------------------------
obj_onscreen_tally:
        push bx                                 ; CS:1AD6  53
        sub bx, [g_cam_y]                       ; CS:1AD7  2B1E0C00
        cmp ax, 140h                            ; CS:1ADB  3D4001
        jg loc_1AF4                             ; CS:1ADE  7F14
        cmp ax, 0FFF0h                          ; CS:1AE0  3DF0FF
        jl loc_1AF4                             ; CS:1AE3  7C0F
        cmp bx, 0FFE0h                          ; CS:1AE5  83FBE0
        jng loc_1AF4                            ; CS:1AE8  7E0A
        cmp bx, 0C0h                            ; CS:1AEA  81FBC000
        jnl loc_1AF4                            ; CS:1AEE  7D04
        inc byte ptr [g_onscreen_obj_cnt]       ; CS:1AF0  FE069A03
loc_1AF4:
        pop bx                                  ; CS:1AF4  5B
        ret                                     ; CS:1AF5  C3
loc_1AF6:
        call obj_onscreen_tally                 ; CS:1AF6  E8DDFF
        mov cl, [39Fh]                          ; CS:1AF9  8A0E9F03
        sub ch, ch                              ; CS:1AFD  2AED
        mov si, 0E012h                          ; CS:1AFF  BE12E0
        shl cx, 1                               ; CS:1B02  D1E1
        add si, cx                              ; CS:1B04  03F1
        mov cx, [si]                            ; CS:1B06  8B0C
        mov [g_blit_x], ax                      ; CS:1B08  A30400
        push bx                                 ; CS:1B0B  53
        add ax, 10h                             ; CS:1B0C  051000
        add bx, 10h                             ; CS:1B0F  83C310
        mov dx, [g_hero_x]                      ; CS:1B12  8B167A01
        sub dx, [g_cam_x]                       ; CS:1B16  2B160A00
        sub dx, 4                               ; CS:1B1A  83EA04
        cmp ax, dx                              ; CS:1B1D  3BC2
        jl loc_1B46                             ; CS:1B1F  7C25
        add dx, 28h                             ; CS:1B21  83C228
        cmp ax, dx                              ; CS:1B24  3BC2
        jg loc_1B46                             ; CS:1B26  7F1E
        mov dx, [g_hero_y]                      ; CS:1B28  8B167C01
        sub dx, 8                               ; CS:1B2C  83EA08
        cmp bx, dx                              ; CS:1B2F  3BDA
        jl loc_1B46                             ; CS:1B31  7C13
        add dx, 40h                             ; CS:1B33  83C240
        cmp bx, dx                              ; CS:1B36  3BDA
        jg loc_1B46                             ; CS:1B38  7F0C
        cmp word ptr [g_sfx_loop_timer], 0      ; CS:1B3A  833E720100
        jnz loc_1B46                            ; CS:1B3F  7505
        sub word ptr [g_hero_hp], 2             ; CS:1B41  832E920102
loc_1B46:
        pop bx                                  ; CS:1B46  5B
        sub bx, [g_cam_y]                       ; CS:1B47  2B1E0C00
        mov [g_blit_y], bx                      ; CS:1B4B  891E0600
        mov [g_blit_sprite_id], cx              ; CS:1B4F  890E0800
        call gfx_thunk_blit_spr1                ; CS:1B53  E8131A
        pop bp                                  ; CS:1B56  5D
        pop si                                  ; CS:1B57  5E
        jmp loc_14AD                            ; CS:1B58  E952F9

; -----------------------------------------------------------------------------
; spike_draw_body  (CS:0x1B5B-0x1D00)
; Draws retracting spike hazard (POBJECTS types 50/117/130) with dynamic
; sprite-descriptor base cropping (height/offset adjusted inline).
; Ref: docs/destructible-and-hazards.md [PROVEN]
; -----------------------------------------------------------------------------
spike_draw_body:
        mov cx, [di]                            ; CS:1B5B  8B0D
        cmp cx, 11Fh                            ; CS:1B5D  81F91F01
        jz loc_1B72                             ; CS:1B61  740F
        cmp cx, 12Ch                            ; CS:1B63  81F92C01
        jz loc_1AF6                             ; CS:1B67  748D
        cmp cx, 0DCh                            ; CS:1B69  81F9DC00
        jz loc_1B72                             ; CS:1B6D  7403
        jmp loc_1C77                            ; CS:1B6F  E90501
loc_1B72:
        call obj_onscreen_tally                 ; CS:1B72  E861FF
        push cx                                 ; CS:1B75  51
        mov dx, cx                              ; CS:1B76  8BD1
        shl dx, 1                               ; CS:1B78  D1E2
        shl dx, 1                               ; CS:1B7A  D1E2
        shl dx, 1                               ; CS:1B7C  D1E2
        mov si, 1E00h                           ; CS:1B7E  BE001E
        add si, dx                              ; CS:1B81  03F2
        mov dl, [39Bh]                          ; CS:1B83  8A169B03
        xor dh, dh                              ; CS:1B87  32F6
        test dl, 10h                            ; CS:1B89  F6C210
        jz loc_1B9C                             ; CS:1B8C  740E
        and dl, 0EFh                            ; CS:1B8E  80E2EF
        push ax                                 ; CS:1B91  50
        mov ax, 0Fh                             ; CS:1B92  B80F00
        sub ax, dx                              ; CS:1B95  2BC2
        mov dx, ax                              ; CS:1B97  8BD0
        pop ax                                  ; CS:1B99  58
        jmp short loc_1B9F                      ; CS:1B9A  EB03
loc_1B9C:
        and dl, 0EFh                            ; CS:1B9C  80E2EF
loc_1B9F:
        mov [ss:si+2], dx                       ; CS:1B9F  36895402
        add bx, 1Fh                             ; CS:1BA3  83C31F
        sub bx, dx                              ; CS:1BA6  2BDA
        sub bx, 10h                             ; CS:1BA8  83EB10
        push bp                                 ; CS:1BAB  55
        mov bp, [g_hero_x]                      ; CS:1BAC  8B2E7A01
        sub bp, [g_cam_x]                       ; CS:1BB0  2B2E0A00
        add ax, 8                               ; CS:1BB4  050800
        cmp ax, bp                              ; CS:1BB7  3BC5
        jl loc_1BDD                             ; CS:1BB9  7C22
        add bp, 20h                             ; CS:1BBB  83C520
        cmp ax, bp                              ; CS:1BBE  3BC5
        jg loc_1BDD                             ; CS:1BC0  7F1B
        mov bp, [g_hero_y]                      ; CS:1BC2  8B2E7C01
        cmp bx, bp                              ; CS:1BC6  3BDD
        jl loc_1BDD                             ; CS:1BC8  7C13
        add bp, 28h                             ; CS:1BCA  83C528
        cmp bx, bp                              ; CS:1BCD  3BDD
        jg loc_1BDD                             ; CS:1BCF  7F0C
        cmp word ptr [g_sfx_loop_timer], 0      ; CS:1BD1  833E720100
        jnz loc_1BDD                            ; CS:1BD6  7505
        sub word ptr [g_hero_hp], 2             ; CS:1BD8  832E920102
loc_1BDD:
        pop bp                                  ; CS:1BDD  5D
        sub ax, 8                               ; CS:1BDE  2D0800
        add bx, 10h                             ; CS:1BE1  83C310
        add word ptr [ss:si+4], 20h             ; CS:1BE4  3683440420
        sub bx, [g_cam_y]                       ; CS:1BE9  2B1E0C00
        mov cx, [di]                            ; CS:1BED  8B0D
        push si                                 ; CS:1BEF  56
        mov byte ptr [ss:411h], 40h             ; CS:1BF0  36C606110440
        mov [g_blit_x], ax                      ; CS:1BF6  A30400
        mov [g_blit_y], bx                      ; CS:1BF9  891E0600
        mov [g_blit_sprite_id], cx              ; CS:1BFD  890E0800
        call gfx_thunk_blit_spr2                ; CS:1C01  E86A19
        mov byte ptr [ss:411h], 0               ; CS:1C04  36C606110400
        pop si                                  ; CS:1C0A  5E
        sub word ptr [ss:si+4], 20h             ; CS:1C0B  36836C0420
        sub word ptr [g_blit_y], 10h            ; CS:1C10  832E060010
        mov byte ptr [ss:si+2], 10h             ; CS:1C15  36C6440210
        pop cx                                  ; CS:1C1A  59
        cmp cx, 11Fh                            ; CS:1C1B  81F91F01
        jz loc_1C4C                             ; CS:1C1F  742B
        xor ch, ch                              ; CS:1C21  32ED
        mov cl, [39Ch]                          ; CS:1C23  8A0E9C03
        or cl, cl                               ; CS:1C27  0AC9
        jnz loc_1C31                            ; CS:1C29  7506
        mov byte ptr [ss:411h], 40h             ; CS:1C2B  36C606110440
loc_1C31:
        mov di, 0DFFEh                          ; CS:1C31  BFFEDF
        shl cx, 1                               ; CS:1C34  D1E1
        add di, cx                              ; CS:1C36  03F9
        mov cx, [di]                            ; CS:1C38  8B0D
        mov [g_blit_sprite_id], cx              ; CS:1C3A  890E0800
        call gfx_thunk_blit_spr2                ; CS:1C3E  E82D19
        mov byte ptr [ss:411h], 0               ; CS:1C41  36C606110400
        pop bp                                  ; CS:1C47  5D
        pop si                                  ; CS:1C48  5E
        jmp loc_14AD                            ; CS:1C49  E961F8
loc_1C4C:
        sub ch, ch                              ; CS:1C4C  2AED
        mov cl, [39Fh]                          ; CS:1C4E  8A0E9F03
        or cl, cl                               ; CS:1C52  0AC9
        jnz loc_1C5C                            ; CS:1C54  7506
        mov byte ptr [ss:411h], 40h             ; CS:1C56  36C606110440
loc_1C5C:
        mov di, 0E006h                          ; CS:1C5C  BF06E0
        shl cx, 1                               ; CS:1C5F  D1E1
        add di, cx                              ; CS:1C61  03F9
        mov cx, [di]                            ; CS:1C63  8B0D
        mov [g_blit_sprite_id], cx              ; CS:1C65  890E0800
        call gfx_thunk_blit_spr2                ; CS:1C69  E80219
        mov byte ptr [ss:411h], 0               ; CS:1C6C  36C606110400
        pop bp                                  ; CS:1C72  5D
        pop si                                  ; CS:1C73  5E
        jmp loc_14AD                            ; CS:1C74  E936F8
loc_1C77:
        cmp cx, 10Ah                            ; CS:1C77  81F90A01
        jnz loc_1CC6                            ; CS:1C7B  7549
        call 7F0Dh                              ; CS:1C7D  E88D62
        jc loc_1CE0                             ; CS:1C80  725E
        pop bp                                  ; CS:1C82  5D
        pop si                                  ; CS:1C83  5E
        mov word ptr [si+4], 0FFFFh             ; CS:1C84  C74404FFFF
        mov word ptr [si+6], 0                  ; CS:1C89  C744060000
        jmp loc_14AD                            ; CS:1C8E  E91CF8
loc_1C91:
        call 8611h                              ; CS:1C91  E87D69
        jz loc_1CE0                             ; CS:1C94  744A
        pop bp                                  ; CS:1C96  5D
        pop si                                  ; CS:1C97  5E
        mov word ptr [si+4], 0FFFFh             ; CS:1C98  C74404FFFF
        mov word ptr [si+6], 0                  ; CS:1C9D  C744060000
        jmp loc_14AD                            ; CS:1CA2  E908F8
        push ax                                 ; CS:1CA5  50
        push bx                                 ; CS:1CA6  53
        push cx                                 ; CS:1CA7  51
        push si                                 ; CS:1CA8  56
        push bp                                 ; CS:1CA9  55
        sub bx, [g_cam_y]                       ; CS:1CAA  2B1E0C00
        mov [g_blit_x], ax                      ; CS:1CAE  A30400
        mov [g_blit_y], bx                      ; CS:1CB1  891E0600
        mov [g_blit_sprite_id], cx              ; CS:1CB5  890E0800
        call gfx_thunk_blit_spr2                ; CS:1CB9  E8B218
        pop bp                                  ; CS:1CBC  5D
        pop si                                  ; CS:1CBD  5E
        pop cx                                  ; CS:1CBE  59
        pop bx                                  ; CS:1CBF  5B
        pop ax                                  ; CS:1CC0  58
        pop bp                                  ; CS:1CC1  5D
        pop si                                  ; CS:1CC2  5E
        jmp loc_14AD                            ; CS:1CC3  E9E7F7
loc_1CC6:
        cmp cx, 11Dh                            ; CS:1CC6  81F91D01
        jz loc_1C91                             ; CS:1CCA  74C5
        call 8306h                              ; CS:1CCC  E83766
        jc loc_1CE0                             ; CS:1CCF  720F
        pop bp                                  ; CS:1CD1  5D
        pop si                                  ; CS:1CD2  5E
        mov word ptr [si+4], 0FFFFh             ; CS:1CD3  C74404FFFF
        mov word ptr [si+6], 0                  ; CS:1CD8  C744060000
        jmp loc_14AD                            ; CS:1CDD  E9CDF7
loc_1CE0:
        push ax                                 ; CS:1CE0  50
        push bx                                 ; CS:1CE1  53
        push cx                                 ; CS:1CE2  51
        push si                                 ; CS:1CE3  56
        push bp                                 ; CS:1CE4  55
        sub bx, [g_cam_y]                       ; CS:1CE5  2B1E0C00
        mov [g_blit_x], ax                      ; CS:1CE9  A30400
        mov [g_blit_y], bx                      ; CS:1CEC  891E0600
        mov [g_blit_sprite_id], cx              ; CS:1CF0  890E0800
        call gfx_thunk_blit_spr1                ; CS:1CF4  E87218
        pop bp                                  ; CS:1CF7  5D
        pop si                                  ; CS:1CF8  5E
        pop cx                                  ; CS:1CF9  59
        pop bx                                  ; CS:1CFA  5B
        pop ax                                  ; CS:1CFB  58
        pop bp                                  ; CS:1CFC  5D
        pop si                                  ; CS:1CFD  5E
        jmp loc_14AD                            ; CS:1CFE  E9ACF7

; -----------------------------------------------------------------------------
; lever_anim_step  (CS:0x1D01-0x1E05)
; Advances 5-phase animated lever toggle (DS:0xE01E) for special sprites;
; flips both runtime object and lever-table state at phase 3.
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
lever_anim_step:
        push si                                 ; CS:1D01  56
        push di                                 ; CS:1D02  57
        push bp                                 ; CS:1D03  55
        push ax                                 ; CS:1D04  50
        push bx                                 ; CS:1D05  53
        push cx                                 ; CS:1D06  51
        push dx                                 ; CS:1D07  52
        sub bx, [g_cam_y]                       ; CS:1D08  2B1E0C00
        mov cx, [di]                            ; CS:1D0C  8B0D
        cmp byte ptr [g_lever_anim_phase], 0    ; CS:1D0E  803EA20300
        js loc_1D86                             ; CS:1D13  7871
        cmp cx, 0E8h                            ; CS:1D15  81F9E800
        jz loc_1D2D                             ; CS:1D19  7412
        cmp cx, 120h                            ; CS:1D1B  81F92001
        jz loc_1D2D                             ; CS:1D1F  740C
        cmp cx, 122h                            ; CS:1D21  81F92201
        jz loc_1D2D                             ; CS:1D25  7406
        cmp cx, 124h                            ; CS:1D27  81F92401
        jnz loc_1D86                            ; CS:1D2B  7559
loc_1D2D:
        mov si, [g_lever_anim_obj_ptr]          ; CS:1D2D  8B360E02
        mov cx, [si]                            ; CS:1D31  8B0C
        mov dx, [si+2]                          ; CS:1D33  8B5402
        sub cx, [g_cam_x]                       ; CS:1D36  2B0E0A00
        sub dx, [g_cam_y]                       ; CS:1D3A  2B160C00
        cmp cx, ax                              ; CS:1D3E  3BC8
        jnz loc_1D86                            ; CS:1D40  7544
        cmp dx, bx                              ; CS:1D42  3BD3
        jnz loc_1D86                            ; CS:1D44  7540
        mov si, 0E01Eh                          ; CS:1D46  BE1EE0
        mov dl, [g_world_num]                   ; CS:1D49  8A164200
        dec dl                                  ; CS:1D4D  FECA
        sub dh, dh                              ; CS:1D4F  2AF6
        shl dx, 1                               ; CS:1D51  D1E2
        add si, dx                              ; CS:1D53  03F2
        shl dx, 1                               ; CS:1D55  D1E2
        shl dx, 1                               ; CS:1D57  D1E2
        add si, dx                              ; CS:1D59  03F2
        mov dl, [g_lever_anim_phase]            ; CS:1D5B  8A16A203
        sub dh, dh                              ; CS:1D5F  2AF6
        shl dx, 1                               ; CS:1D61  D1E2
        add si, dx                              ; CS:1D63  03F2
        mov cx, [si]                            ; CS:1D65  8B0C
        inc byte ptr [g_lever_anim_phase]       ; CS:1D67  FE06A203
        cmp byte ptr [g_lever_anim_phase], 3    ; CS:1D6B  803EA20303
        jnz loc_1D7A                            ; CS:1D70  7508
        mov si, [g_lever_anim_obj_ptr]          ; CS:1D72  8B360E02
        xor word ptr [si+4], 1                  ; CS:1D76  83740401
loc_1D7A:
        cmp byte ptr [g_lever_anim_phase], 5    ; CS:1D7A  803EA20305
        jnz loc_1D86                            ; CS:1D7F  7505
        mov byte ptr [g_lever_anim_phase], 0FFh ; CS:1D81  C606A203FF
loc_1D86:
        mov [g_blit_x], ax                      ; CS:1D86  A30400
        mov [g_blit_y], bx                      ; CS:1D89  891E0600
        mov [g_blit_sprite_id], cx              ; CS:1D8D  890E0800
        call gfx_thunk_blit_spr2                ; CS:1D91  E8DA17
        pop dx                                  ; CS:1D94  5A
        pop cx                                  ; CS:1D95  59
        pop bx                                  ; CS:1D96  5B
        pop ax                                  ; CS:1D97  58
        pop bp                                  ; CS:1D98  5D
        pop di                                  ; CS:1D99  5F
        pop si                                  ; CS:1D9A  5E
        pop bp                                  ; CS:1D9B  5D
        pop si                                  ; CS:1D9C  5E
        jmp loc_14AD                            ; CS:1D9D  E90DF7
loc_1DA0:
        sub bx, [g_cam_y]                       ; CS:1DA0  2B1E0C00
        inc byte ptr [398h]                     ; CS:1DA4  FE069803
        cmp byte ptr [398h], 14h                ; CS:1DA8  803E980314
        jg loc_1DC6                             ; CS:1DAD  7F17
        push di                                 ; CS:1DAF  57
        push ds                                 ; CS:1DB0  1E
        pop es                                  ; CS:1DB1  07
        mov di, [208h]                          ; CS:1DB2  8B3E0802
        stosw                                   ; CS:1DB6  AB
        mov dx, ax                              ; CS:1DB7  8BD0
        mov ax, bx                              ; CS:1DB9  8BC3
        stosw                                   ; CS:1DBB  AB
        mov ax, cx                              ; CS:1DBC  8BC1
        stosw                                   ; CS:1DBE  AB
        mov ax, dx                              ; CS:1DBF  8BC2
        mov [208h], di                          ; CS:1DC1  893E0802
        pop di                                  ; CS:1DC5  5F
loc_1DC6:
        sub cx, 0C0h                            ; CS:1DC6  81E9C000
        add cx, 12Eh                            ; CS:1DCA  81C12E01
        jmp loc_1683                            ; CS:1DCE  E9B2F8
        call inv_panel_mark_dirty               ; CS:1DD1  E8BA04
        cmp byte ptr [350h], 0                  ; CS:1DD4  803E500300
        jns loc_1DED                            ; CS:1DD9  7912
        mov byte ptr [350h], 0                  ; CS:1DDB  C606500300
        mov byte ptr [352h], 1                  ; CS:1DE0  C606520301
        push cx                                 ; CS:1DE5  51
        pop cx                                  ; CS:1DE6  59
        mov byte ptr [3A7h], 0                  ; CS:1DE7  C606A70300
loc_1DEC:
        ret                                     ; CS:1DEC  C3
loc_1DED:
        cmp byte ptr [350h], 0Ch                ; CS:1DED  803E50030C
        jz loc_1DEC                             ; CS:1DF2  74F8
        cmp byte ptr [352h], 0                  ; CS:1DF4  803E520300
        jns loc_1DEC                            ; CS:1DF9  79F1
        mov byte ptr [352h], 1                  ; CS:1DFB  C606520301
        mov byte ptr [3A7h], 0                  ; CS:1E00  C606A70300
        ret                                     ; CS:1E05  C3

; -----------------------------------------------------------------------------
; inv_panel_retract  (CS:0x1E06-0x1F59)
; Retracts the 4-slot inventory panel for every player state except crouch
; (PS_CROUCH_R=18 / PS_CROUCH_L=19).
; Ref: docs/player-state-machine.md [PROVEN]
; -----------------------------------------------------------------------------
inv_panel_retract:
        mov byte ptr [352h], 0FFh               ; CS:1E06  C6065203FF
        dec byte ptr [350h]                     ; CS:1E0B  FE0E5003
        jns loc_1E16                            ; CS:1E0F  7905
        mov byte ptr [350h], 0                  ; CS:1E11  C606500300
loc_1E16:
        call inv_panel_mark_dirty               ; CS:1E16  E87504
        ret                                     ; CS:1E19  C3
        cmp byte ptr [350h], 0                  ; CS:1E1A  803E500300
        js loc_1E2F                             ; CS:1E1F  780E
        cmp byte ptr [350h], 0Ch                ; CS:1E21  803E50030C
        jz loc_1E2F                             ; CS:1E26  7407
        mov al, [352h]                          ; CS:1E28  A05203
        add [350h], al                          ; CS:1E2B  00065003
loc_1E2F:
        mov al, [g_fine_scroll_phase]           ; CS:1E2F  A03300
        and al, 4                               ; CS:1E32  2404
        jz loc_1E4B                             ; CS:1E34  7415
        mov bx, 0AD4Ch                          ; CS:1E36  BB4CAD
        cmp byte ptr [3BBh], 0                  ; CS:1E39  803EBB0300
        jz loc_1E4A                             ; CS:1E3E  740A
        mov byte ptr [3BBh], 0                  ; CS:1E40  C606BB0300
        mov bp, 3BBh                            ; CS:1E45  BDBB03
        jmp short loc_1E5D                      ; CS:1E48  EB13
loc_1E4A:
        ret                                     ; CS:1E4A  C3
loc_1E4B:
        mov bx, 0ACDEh                          ; CS:1E4B  BBDEAC
        cmp byte ptr [3BCh], 0                  ; CS:1E4E  803EBC0300
        jz loc_1E4A                             ; CS:1E53  74F5
        mov byte ptr [3BCh], 0                  ; CS:1E55  C606BC0300
        mov bp, 3BCh                            ; CS:1E5A  BDBC03
loc_1E5D:
        sub ah, ah                              ; CS:1E5D  2AE4
        add ax, 60h                             ; CS:1E5F  056000
        mov [g_blit_x], ax                      ; CS:1E62  A30400
        mov word ptr [g_blit_y], 3              ; CS:1E65  C70606000300
        mov ax, [g_vram_page_seg]               ; CS:1E6B  A10000
        push ax                                 ; CS:1E6E  50
        mov al, [g_fine_scroll_phase]           ; CS:1E6F  A03300
        push ax                                 ; CS:1E72  50
        mov byte ptr [g_fine_scroll_phase], 0   ; CS:1E73  C606330000
        mov [g_vram_page_seg], bx               ; CS:1E78  891E0000
        mov bx, 74h                             ; CS:1E7C  BB7400
        mov cx, 4                               ; CS:1E7F  B90400
        sub dl, dl                              ; CS:1E82  2AD2
loc_1E84:
        mov [g_blit_sprite_id], bx              ; CS:1E84  891E0800
        cmp dl, [g_inv_sel_shown]               ; CS:1E88  3A166603
        jnz loc_1EA5                            ; CS:1E8C  7517
        cmp byte ptr [350h], 1                  ; CS:1E8E  803E500301
        jl loc_1EA5                             ; CS:1E93  7C10
        cmp byte ptr [352h], 0                  ; CS:1E95  803E520300
        js loc_1EA5                             ; CS:1E9A  7809
        dec word ptr [g_blit_sprite_id]         ; CS:1E9C  FF0E0800
        mov byte ptr [ds:bp+0], 1               ; CS:1EA0  3EC6460001
loc_1EA5:
        push bx                                 ; CS:1EA5  53
        push cx                                 ; CS:1EA6  51
        push dx                                 ; CS:1EA7  52
        push bp                                 ; CS:1EA8  55
        call gfx_thunk_blit_spr1                ; CS:1EA9  E8BD16
        pop bp                                  ; CS:1EAC  5D
        pop dx                                  ; CS:1EAD  5A
        pop cx                                  ; CS:1EAE  59
        pop bx                                  ; CS:1EAF  5B
        add word ptr [g_blit_x], 20h            ; CS:1EB0  8306040020
        inc dl                                  ; CS:1EB5  FEC2
        loop loc_1E84                           ; CS:1EB7  E2CB
        sub word ptr [g_blit_x], 78h            ; CS:1EB9  832E040078
        mov si, 17Eh                            ; CS:1EBE  BE7E01
        mov cx, 4                               ; CS:1EC1  B90400
loc_1EC4:
        lodsw                                   ; CS:1EC4  AD
        mov word ptr [g_blit_y], 4              ; CS:1EC5  C70606000400
        push si                                 ; CS:1ECB  56
        push cx                                 ; CS:1ECC  51
        call loc_1EE3                           ; CS:1ECD  E81300
        pop cx                                  ; CS:1ED0  59
        pop si                                  ; CS:1ED1  5E
        add word ptr [g_blit_x], 20h            ; CS:1ED2  8306040020
        loop loc_1EC4                           ; CS:1ED7  E2EB
        pop ax                                  ; CS:1ED9  58
        mov [g_fine_scroll_phase], al           ; CS:1EDA  A23300
        pop ax                                  ; CS:1EDD  58
        mov [g_vram_page_seg], ax               ; CS:1EDE  A30000
        ret                                     ; CS:1EE1  C3
loc_1EE2:
        ret                                     ; CS:1EE2  C3
loc_1EE3:
        mov di, 2A4Eh                           ; CS:1EE3  BF4E2A
        shl ax, 1                               ; CS:1EE6  D1E0
        js loc_1EE2                             ; CS:1EE8  78F8
        add di, ax                              ; CS:1EEA  03F8
        shl ax, 1                               ; CS:1EEC  D1E0
        shl ax, 1                               ; CS:1EEE  D1E0
        add di, ax                              ; CS:1EF0  03F8
        mov dx, [di]                            ; CS:1EF2  8B15
        add di, 2                               ; CS:1EF4  83C702
        cmp dx, 117h                            ; CS:1EF7  81FA1701
        jl loc_1F0D                             ; CS:1EFB  7C10
        cmp dx, 118h                            ; CS:1EFD  81FA1801
        jg loc_1F0D                             ; CS:1F01  7F0A
        jnz loc_1F0A                            ; CS:1F03  7505
        mov dx, 0B7h                            ; CS:1F05  BAB700
        jmp short loc_1F0D                      ; CS:1F08  EB03
loc_1F0A:
        mov dx, 0CCh                            ; CS:1F0A  BACC00
loc_1F0D:
        mov [g_blit_sprite_id], dx              ; CS:1F0D  89160800
        shl dx, 1                               ; CS:1F11  D1E2
        shl dx, 1                               ; CS:1F13  D1E2
        shl dx, 1                               ; CS:1F15  D1E2
        mov di, 1E02h                           ; CS:1F17  BF021E
        add di, dx                              ; CS:1F1A  03FA
        mov ax, 10h                             ; CS:1F1C  B81000
        sub ax, [ss:di]                         ; CS:1F1F  362B05
        sar ax, 1                               ; CS:1F22  D1F8
        add [g_blit_y], ax                      ; CS:1F24  01060600
        call gfx_thunk_blit_spr2                ; CS:1F28  E84316
        ret                                     ; CS:1F2B  C3
        cmp byte ptr [350h], 0Ch                ; CS:1F2C  803E50030C
        jz loc_1F3B                             ; CS:1F31  7408
        mov al, [352h]                          ; CS:1F33  A05203
        add [350h], al                          ; CS:1F36  00065003
        ret                                     ; CS:1F3A  C3
loc_1F3B:
        cmp byte ptr [352h], 0                  ; CS:1F3B  803E520300
        jz loc_1F47                             ; CS:1F40  7405
        dec byte ptr [350h]                     ; CS:1F42  FE0E5003
        ret                                     ; CS:1F46  C3
loc_1F47:
        cmp byte ptr [3A7h], 0                  ; CS:1F47  803EA70300
        jz loc_1F58                             ; CS:1F4C  740A
        mov byte ptr [352h], 0FFh               ; CS:1F4E  C6065203FF
        mov byte ptr [3A7h], 0                  ; CS:1F53  C606A70300
loc_1F58:
        ret                                     ; CS:1F58  C3
loc_1F59:
        ret                                     ; CS:1F59  C3

; -----------------------------------------------------------------------------
; inv_panel_draw  (CS:0x1F5A-0x1FD7)
; Copies g_inv_sel_pending (DS:0x0367) -> g_inv_sel_shown (DS:0x0366) and
; redraws the 4-slot inventory panel.
; Ref: docs/player-state-machine.md [PROVEN]
; -----------------------------------------------------------------------------
inv_panel_draw:
        mov al, [g_inv_sel_pending]             ; CS:1F5A  A06703
        xor ah, ah                              ; CS:1F5D  32E4
        cmp al, [g_inv_sel_shown]               ; CS:1F5F  3A066603
        jz loc_1F59                             ; CS:1F63  74F4
        mov [g_inv_sel_shown], al               ; CS:1F65  A26603
        mov byte ptr [3BBh], 0FFh               ; CS:1F68  C606BB03FF
        mov byte ptr [3BCh], 0FFh               ; CS:1F6D  C606BC03FF
        ret                                     ; CS:1F72  C3
        cmp byte ptr [33Bh], 0                  ; CS:1F73  803E3B0300
        jnz loc_1F7B                            ; CS:1F78  7501
        ret                                     ; CS:1F7A  C3
loc_1F7B:
        mov si, 8B4Ch                           ; CS:1F7B  BE4C8B
        mov cx, 14h                             ; CS:1F7E  B91400
loc_1F81:
        cmp word ptr [si], 0                    ; CS:1F81  833C00
        jns loc_1F8C                            ; CS:1F84  7906
loc_1F86:
        add si, 0Ch                             ; CS:1F86  83C60C
        loop loc_1F81                           ; CS:1F89  E2F6
        ret                                     ; CS:1F8B  C3
loc_1F8C:
        lea di, [si+2]                          ; CS:1F8C  8D7C02
        mov ax, [di]                            ; CS:1F8F  8B05
        add di, 2                               ; CS:1F91  83C702
        mov bx, [di]                            ; CS:1F94  8B1D
        add di, 2                               ; CS:1F96  83C702
        add ax, [di]                            ; CS:1F99  0305
        add di, 2                               ; CS:1F9B  83C702
        add bx, [di]                            ; CS:1F9E  031D
        add di, 2                               ; CS:1FA0  83C702
        mov [si+2], ax                          ; CS:1FA3  894402
        mov [si+4], bx                          ; CS:1FA6  895C04
        sub ax, [g_cam_x]                       ; CS:1FA9  2B060A00
        sub bx, [g_cam_y]                       ; CS:1FAD  2B1E0C00
        mov dx, [di]                            ; CS:1FB1  8B15
        push si                                 ; CS:1FB3  56
        push cx                                 ; CS:1FB4  51
        mov [g_blit_x], ax                      ; CS:1FB5  A30400
        mov [g_blit_y], bx                      ; CS:1FB8  891E0600
        mov [g_blit_sprite_id], dx              ; CS:1FBC  89160800
        call gfx_thunk_blit_spr2                ; CS:1FC0  E8AB15
        pop cx                                  ; CS:1FC3  59
        pop si                                  ; CS:1FC4  5E
        inc word ptr [si+0Ah]                   ; CS:1FC5  FF440A
        cmp word ptr [si+0Ah], 45h              ; CS:1FC8  837C0A45
        jl loc_1F86                             ; CS:1FCC  7CB8
        mov word ptr [si], 0FFFFh               ; CS:1FCE  C704FFFF
        dec byte ptr [33Bh]                     ; CS:1FD2  FE0E3B03
        jmp short loc_1F86                      ; CS:1FD6  EBAE

sub_1FD8:
        mov di, 8954h                           ; CS:1FD8  BF5489
        push ds                                 ; CS:1FDB  1E
        pop es                                  ; CS:1FDC  07
        mov cx, 50h                             ; CS:1FDD  B95000
        mov ax, 0FFFFh                          ; CS:1FE0  B8FFFF
loc_1FE3:
        stosw                                   ; CS:1FE3  AB
        loop loc_1FE3                           ; CS:1FE4  E2FD
        ret                                     ; CS:1FE6  C3
        push si                                 ; CS:1FE7  56
        push ax                                 ; CS:1FE8  50
        push bx                                 ; CS:1FE9  53
        push cx                                 ; CS:1FEA  51
        push ax                                 ; CS:1FEB  50
        push bx                                 ; CS:1FEC  53
        sub ax, [g_cam_x]                       ; CS:1FED  2B060A00
        sub bx, [g_cam_y]                       ; CS:1FF1  2B1E0C00
        cmp bx, 0C0h                            ; CS:1FF5  81FBC000
        jnl loc_2022                            ; CS:1FF9  7D27
        cmp bx, 0FFFCh                          ; CS:1FFB  83FBFC
        jl loc_2022                             ; CS:1FFE  7C22
        cmp ax, 8                               ; CS:2000  3D0800
        jl loc_2022                             ; CS:2003  7C1D
        cmp ax, 148h                            ; CS:2005  3D4801
        jg loc_2022                             ; CS:2008  7F18
loc_200A:
        pop bx                                  ; CS:200A  5B
        pop ax                                  ; CS:200B  58
        mov si, 8954h                           ; CS:200C  BE5489
        mov cx, 14h                             ; CS:200F  B91400
loc_2012:
        cmp word ptr [si+6], 0                  ; CS:2012  837C0600
        js loc_2026                             ; CS:2016  780E
        add si, 8                               ; CS:2018  83C608
        loop loc_2012                           ; CS:201B  E2F5
loc_201D:
        pop cx                                  ; CS:201D  59
        pop bx                                  ; CS:201E  5B
        pop ax                                  ; CS:201F  58
        pop si                                  ; CS:2020  5E
        ret                                     ; CS:2021  C3
loc_2022:
        pop bx                                  ; CS:2022  5B
        pop ax                                  ; CS:2023  58
        jmp short loc_201D                      ; CS:2024  EBF7
loc_2026:
        mov [si], ax                            ; CS:2026  8904
        mov [si+2], bx                          ; CS:2028  895C02
        mov cx, [206h]                          ; CS:202B  8B0E0602
        mov [si+4], cx                          ; CS:202F  894C04
        mov word ptr [si+6], 0                  ; CS:2032  C744060000
        jmp short loc_201D                      ; CS:2037  EBE4
        push si                                 ; CS:2039  56
        push ax                                 ; CS:203A  50
        push bx                                 ; CS:203B  53
        push cx                                 ; CS:203C  51
        push ax                                 ; CS:203D  50
        push bx                                 ; CS:203E  53
        sub ax, [g_cam_x]                       ; CS:203F  2B060A00
        sub bx, [g_cam_y]                       ; CS:2043  2B1E0C00
        cmp bx, 0C0h                            ; CS:2047  81FBC000
        jnl loc_2022                            ; CS:204B  7DD5
        cmp bx, 0FFFCh                          ; CS:204D  83FBFC
        jl loc_2022                             ; CS:2050  7CD0
        cmp ax, 138h                            ; CS:2052  3D3801
        jg loc_2022                             ; CS:2055  7FCB
        cmp ax, 0FFF8h                          ; CS:2057  3DF8FF
        jl loc_2022                             ; CS:205A  7CC6
        jmp short loc_200A                      ; CS:205C  EBAC
        mov si, 8954h                           ; CS:205E  BE5489
        mov cx, 14h                             ; CS:2061  B91400
loc_2064:
        push cx                                 ; CS:2064  51
        cmp word ptr [si+6], 0                  ; CS:2065  837C0600
        jns loc_20A8                            ; CS:2069  793D
loc_206B:
        pop cx                                  ; CS:206B  59
        add si, 8                               ; CS:206C  83C608
        loop loc_2064                           ; CS:206F  E2F3
        ret                                     ; CS:2071  C3
loc_2072:
        inc word ptr [si+6]                     ; CS:2072  FF4406
        cmp word ptr [si+6], 3                  ; CS:2075  837C0603
        jz loc_20A1                             ; CS:2079  7426
        cmp word ptr [si+6], 6                  ; CS:207B  837C0606
        jz loc_20A1                             ; CS:207F  7420
        push si                                 ; CS:2081  56
        sub ax, [g_cam_x]                       ; CS:2082  2B060A00
        sub bx, [g_cam_y]                       ; CS:2086  2B1E0C00
        mov cx, 45h                             ; CS:208A  B94500
        add cx, [si+6]                          ; CS:208D  034C06
        mov [g_blit_x], ax                      ; CS:2090  A30400
        mov [g_blit_y], bx                      ; CS:2093  891E0600
        mov [g_blit_sprite_id], cx              ; CS:2097  890E0800
        call gfx_thunk_blit_spr2                ; CS:209B  E8D014
        pop si                                  ; CS:209E  5E
        jmp short loc_206B                      ; CS:209F  EBCA
loc_20A1:
        mov word ptr [si+6], 0FFFFh             ; CS:20A1  C74406FFFF
        jmp short loc_206B                      ; CS:20A6  EBC3
loc_20A8:
        mov ax, [si]                            ; CS:20A8  8B04
        mov bx, [si+2]                          ; CS:20AA  8B5C02
        mov cx, [si+4]                          ; CS:20AD  8B4C04
        add ax, cx                              ; CS:20B0  03C1
        or cx, cx                               ; CS:20B2  0BC9
        js loc_20E8                             ; CS:20B4  7832
        jz loc_2072                             ; CS:20B6  74BA
        mov [si], ax                            ; CS:20B8  8904
        sub ax, [g_cam_x]                       ; CS:20BA  2B060A00
        sub bx, [g_cam_y]                       ; CS:20BE  2B1E0C00
        cmp ax, 140h                            ; CS:20C2  3D4001
        jl loc_20CE                             ; CS:20C5  7C07
        mov word ptr [si+6], 0FFFFh             ; CS:20C7  C74406FFFF
        jmp short loc_206B                      ; CS:20CC  EB9D
loc_20CE:
        push si                                 ; CS:20CE  56
        call loc_211A                           ; CS:20CF  E84800
        mov word ptr [g_blit_sprite_id], 48h    ; CS:20D2  C70608004800
        mov [g_blit_x], ax                      ; CS:20D8  A30400
        mov [g_blit_y], bx                      ; CS:20DB  891E0600
        call 4501h                              ; CS:20DF  E81F24
        call gfx_thunk_blit_spr2                ; CS:20E2  E88914
        pop si                                  ; CS:20E5  5E
        jmp short loc_206B                      ; CS:20E6  EB83
loc_20E8:
        mov [si], ax                            ; CS:20E8  8904
        sub ax, [g_cam_x]                       ; CS:20EA  2B060A00
        sub bx, [g_cam_y]                       ; CS:20EE  2B1E0C00
        cmp ax, 0FFF0h                          ; CS:20F2  3DF0FF
        jg loc_20FF                             ; CS:20F5  7F08
        mov word ptr [si+6], 0FFFFh             ; CS:20F7  C74406FFFF
        jmp loc_206B                            ; CS:20FC  E96CFF
loc_20FF:
        push si                                 ; CS:20FF  56
        call loc_211A                           ; CS:2100  E81700
        mov word ptr [g_blit_sprite_id], 45h    ; CS:2103  C70608004500
        mov [g_blit_x], ax                      ; CS:2109  A30400
        mov [g_blit_y], bx                      ; CS:210C  891E0600
        call 4501h                              ; CS:2110  E8EE23
        call gfx_thunk_blit_spr2                ; CS:2113  E85814
        pop si                                  ; CS:2116  5E
        jmp loc_206B                            ; CS:2117  E951FF
loc_211A:
        push ax                                 ; CS:211A  50
        push bx                                 ; CS:211B  53
        mov di, 5004h                           ; CS:211C  BF0450
        mov ax, [si]                            ; CS:211F  8B04
        mov bx, [si+2]                          ; CS:2121  8B5C02
        add bx, 2                               ; CS:2124  83C302
        and ax, 0FFE0h                          ; CS:2127  25E0FF
        and bx, 0FFF0h                          ; CS:212A  83E3F0
        sar ax, 1                               ; CS:212D  D1F8
        sar ax, 1                               ; CS:212F  D1F8
        sar ax, 1                               ; CS:2131  D1F8
        sar ax, 1                               ; CS:2133  D1F8
        sar ax, 1                               ; CS:2135  D1F8
        shl bx, 1                               ; CS:2137  D1E3
        shl bx, 1                               ; CS:2139  D1E3
        shl bx, 1                               ; CS:213B  D1E3
        add di, ax                              ; CS:213D  03F8
        add di, bx                              ; CS:213F  03FB
        pop bx                                  ; CS:2141  5B
        pop ax                                  ; CS:2142  58
        cmp byte ptr [di], 1                    ; CS:2143  803D01
        jz loc_2158                             ; CS:2146  7410
        mov dx, [si]                            ; CS:2148  8B14
        and dx, 1Fh                             ; CS:214A  83E21F
        cmp dl, 18h                             ; CS:214D  80FA18
        jng loc_2188                            ; CS:2150  7E36
        cmp byte ptr [di+1], 1                  ; CS:2152  807D0101
        jnz loc_2188                            ; CS:2156  7530
loc_2158:
        cmp word ptr [si+4], 0                  ; CS:2158  837C0400
        js loc_2165                             ; CS:215C  7807
        mov word ptr [si+6], 4                  ; CS:215E  C744060400
        jmp short loc_216A                      ; CS:2163  EB05
loc_2165:
        mov word ptr [si+6], 1                  ; CS:2165  C744060100
loc_216A:
        mov word ptr [si+4], 0                  ; CS:216A  C744040000
        mov cx, 45h                             ; CS:216F  B94500
        add cx, [si+6]                          ; CS:2172  034C06
        mov [g_blit_x], ax                      ; CS:2175  A30400
        mov [g_blit_y], bx                      ; CS:2178  891E0600
        mov [g_blit_sprite_id], cx              ; CS:217C  890E0800
        call gfx_thunk_blit_spr2                ; CS:2180  E8EB13
        pop si                                  ; CS:2183  5E
        pop si                                  ; CS:2184  5E
        jmp loc_206B                            ; CS:2185  E9E3FE
loc_2188:
        ret                                     ; CS:2188  C3

; -----------------------------------------------------------------------------
; camera_init_from_spawn  (CS:0x2189-0x21C1)
; Sets camera = clamp(spawn - (0x90, 0x48), [0..0xEC0] x [0..0x360]).
; Applies extra -0x20 Y offset when world-3 nudge latch (DS:0x03D5) is set.
; Ref: docs/camera-and-world-nav.md [PROVEN]
; -----------------------------------------------------------------------------
camera_init_from_spawn:
        sub ax, 90h                             ; CS:2189  2D9000
        sub bx, 48h                             ; CS:218C  83EB48
        cmp ax, 0                               ; CS:218F  3D0000
        jns loc_2196                            ; CS:2192  7902
        xor ax, ax                              ; CS:2194  33C0
loc_2196:
        cmp bx, 0                               ; CS:2196  83FB00
        jns loc_219D                            ; CS:2199  7902
        xor bx, bx                              ; CS:219B  33DB
loc_219D:
        cmp ax, 0EC0h                           ; CS:219D  3DC00E
        jl loc_21A5                             ; CS:21A0  7C03
        mov ax, 0EC0h                           ; CS:21A2  B8C00E
loc_21A5:
        cmp bx, 360h                            ; CS:21A5  81FB6003
        jl loc_21AE                             ; CS:21A9  7C03
        mov bx, 360h                            ; CS:21AB  BB6003
loc_21AE:
        mov [g_cam_x], ax                       ; CS:21AE  A30A00
        mov [g_cam_y], bx                       ; CS:21B1  891E0C00
        cmp byte ptr [g_w3_cam_nudge_latch], 0  ; CS:21B5  803ED50300
        jz loc_21C1                             ; CS:21BA  7405
        sub word ptr [g_cam_y], 20h             ; CS:21BC  832E0C0020
loc_21C1:
        ret                                     ; CS:21C1  C3

level_post_load_21C2:
        cmp byte ptr [g_sprite_overlay_latch], 0 ; CS:21C2  803E8A0300
        jz loc_2202                             ; CS:21C7  7439
        mov dx, 298Ah                           ; CS:21C9  BA8A29
        add dx, 0Ah                             ; CS:21CC  83C20A
        mov byte ptr [ss:ss_atlas_mode_flag], 0FFh ; CS:21CF  36C6061404FF
        mov ax, [g_atlas_desc_ptr]              ; CS:21D5  A13401
        push ax                                 ; CS:21D8  50
        mov ax, [g_atlas_arg1]                  ; CS:21D9  A13201
        push ax                                 ; CS:21DC  50
        mov ax, [g_atlas_arg0]                  ; CS:21DD  A13001
        push ax                                 ; CS:21E0  50
        mov ax, 43Eh                            ; CS:21E1  B83E04
        push ax                                 ; CS:21E4  50
        push dx                                 ; CS:21E5  52
        mov bp, sp                              ; CS:21E6  8BEC
        call gfx_load_atlas_thunk               ; CS:21E8  E85701
        add sp, 0Ah                             ; CS:21EB  83C40A
        mov word ptr [g_level_pal_buf], 0       ; CS:21EE  C7063E040000
        mov word ptr [g_level_pal_slot1], 247h  ; CS:21F4  C70640044702
        mov byte ptr [g_sprite_overlay_latch], 0 ; CS:21FA  C6068A0300
        call load_smallfnt_atlas                ; CS:21FF  E81100
loc_2202:
        call 2C5Bh                              ; CS:2202  E8560A
        cmp byte ptr [g_panel_is_stat3], 0      ; CS:2205  803EE00300
        jz loc_2212                             ; CS:220A  7406
        call 2A01h                              ; CS:220C  E8F207
        call 9020h                              ; CS:220F  E80E6E
loc_2212:
        ret                                     ; CS:2212  C3

load_smallfnt_atlas:
        call 2C4Bh                              ; CS:2213  E8350A
        mov ax, [68h]                           ; CS:2216  A16800
        push ax                                 ; CS:2219  50
        mov ax, [66h]                           ; CS:221A  A16600
        push ax                                 ; CS:221D  50
        mov ax, [64h]                           ; CS:221E  A16400
        push ax                                 ; CS:2221  50
        mov ax, 172Eh                           ; CS:2222  B82E17
        push ax                                 ; CS:2225  50
        mov dx, 0EA75h                          ; CS:2226  BA75EA
        push dx                                 ; CS:2229  52
        mov bp, sp                              ; CS:222A  8BEC
        call gfx_load_atlas_thunk               ; CS:222C  E81301
        add sp, 0Ah                             ; CS:222F  83C40A
        ret                                     ; CS:2232  C3

sub_2233:
        ret                                     ; CS:2233  C3

sub_2234:
        mov si, 0EF78h                          ; CS:2234  BE78EF
        mov di, 2A4Eh                           ; CS:2237  BF4E2A
        mov cx, 84h                             ; CS:223A  B98400
        mov bx, 0AAh                            ; CS:223D  BBAA00
loc_2240:
        mov [di], bx                            ; CS:2240  891D
        lodsb                                   ; CS:2242  AC
        cbw                                     ; CS:2243  98
        mov [di+4], ax                          ; CS:2244  894504
        add di, 0Ah                             ; CS:2247  83C70A
        inc bx                                  ; CS:224A  43
        loop loc_2240                           ; CS:224B  E2F3
        ret                                     ; CS:224D  C3

CODE    ENDS
        END
