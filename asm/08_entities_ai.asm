; =============================================================================
; asm/08_entities_ai.asm
; GODS (DOS) — Damage/Difficulty Scalar, Contact Box Test, Selector Spawners
;              (1/2/4/5/11), Debris/Rock Pools, Popup Spawner, Guardians W1-W4,
;              System A & System B Entity Pipelines, Kill Score & Group Drop
; Target: Borland TASM 2.0 (16-bit 8086 real mode, JUMPS /m)
; Source: game/GAME.EXE via analysis/disasm/cs_full.asm (linear = CS + 0x10000)
; Note:   CS:0xAD05 is a 1-byte 0x00 alignment pad before planeb_sel02_spawner
; =============================================================================
; RANGE: 0xA90B-0xF543

        .8086
        JUMPS
        INCLUDE include/driver_api.inc
        INCLUDE include/constants.inc
        INCLUDE include/structs.inc

CODE    SEGMENT PUBLIC 'CODE'
        ASSUME CS:CODE


damage_grid_init:
        mov word ptr [19Ch], 0FFh               ; CS:A90B  C7069C01FF00
        mov bp, ds                              ; CS:A911  8CDD
        mov es, bp                              ; CS:A913  8EC5
        mov di, 1D8h                            ; CS:A915  BFD801
        sub ax, ax                              ; CS:A918  2BC0
        stosw                                   ; CS:A91A  AB
        mov al, 10h                             ; CS:A91B  B010
        stosw                                   ; CS:A91D  AB
        mov al, 20h                             ; CS:A91E  B020
        stosw                                   ; CS:A920  AB
        mov al, 30h                             ; CS:A921  B030
        stosw                                   ; CS:A923  AB
        mov word ptr [1E0h], 0                  ; CS:A924  C706E0010000
        mov word ptr [g_sfx_loop_timer], 1      ; CS:A92A  C70672010100
loc_A930:
        ret                                     ; CS:A930  C3
        cmp word ptr [g_sfx_loop_timer], 1      ; CS:A931  833E720101
        jnz loc_A930                            ; CS:A936  75F8
        mov di, 1D8h                            ; CS:A938  BFD801
        mov cx, 4                               ; CS:A93B  B90400
loc_A93E:
        mov dx, [di]                            ; CS:A93E  8B15
        mov si, 0AC50h                          ; CS:A940  BE50AC
        add si, dx                              ; CS:A943  03F2
        lodsb                                   ; CS:A945  AC
        cbw                                     ; CS:A946  98
        mov bx, ax                              ; CS:A947  8BD8
        lodsb                                   ; CS:A949  AC
        cbw                                     ; CS:A94A  98
        xchg ax, bx                             ; CS:A94B  93
        add ax, [g_hero_x]                      ; CS:A94C  03067A01
        add bx, [g_hero_y]                      ; CS:A950  031E7C01
        sub ax, [g_cam_x]                       ; CS:A954  2B060A00
        sub bx, [g_cam_y]                       ; CS:A958  2B1E0C00
        call loc_A9AE                           ; CS:A95C  E84F00
        mov dx, cx                              ; CS:A95F  8BD1
        dec dx                                  ; CS:A961  4A
        shl dx, 1                               ; CS:A962  D1E2
        add dx, [1E0h]                          ; CS:A964  0316E001
        and dx, 3                               ; CS:A968  83E203
        add dx, 57h                             ; CS:A96B  83C257
        mov [g_blit_x], ax                      ; CS:A96E  A30400
        mov [g_blit_y], bx                      ; CS:A971  891E0600
        mov [g_blit_sprite_id], dx              ; CS:A975  89160800
        push di                                 ; CS:A979  57
        push cx                                 ; CS:A97A  51
        call gfx_thunk_blit_spr2                ; CS:A97B  E8F08B
        pop cx                                  ; CS:A97E  59
        pop di                                  ; CS:A97F  5F
        add word ptr [di], 2                    ; CS:A980  830502
        and word ptr [di], 3Fh                  ; CS:A983  83253F
        add di, 2                               ; CS:A986  83C702
        loop loc_A93E                           ; CS:A989  E2B3
        cmp byte ptr [g_tick_flip], 0           ; CS:A98B  803E6C0300
        jnz loc_A99B                            ; CS:A990  7509
        inc word ptr [1E0h]                     ; CS:A992  FF06E001
        and word ptr [1E0h], 3                  ; CS:A996  8326E00103
loc_A99B:
        dec word ptr [19Ch]                     ; CS:A99B  FF0E9C01
        js loc_A9A2                             ; CS:A99F  7801
        ret                                     ; CS:A9A1  C3
loc_A9A2:
        mov word ptr [g_sfx_loop_timer], 0      ; CS:A9A2  C70672010000
        mov al, 80h                             ; CS:A9A8  B080
        call snd_stop_sfx_thunk                 ; CS:A9AA  E82979
        ret                                     ; CS:A9AD  C3
loc_A9AE:
        mov si, 16CAh                           ; CS:A9AE  BECA16
        push ax                                 ; CS:A9B1  50
        push bx                                 ; CS:A9B2  53
        sar ax, 1                               ; CS:A9B3  D1F8
        sar ax, 1                               ; CS:A9B5  D1F8
        sar ax, 1                               ; CS:A9B7  D1F8
        add si, ax                              ; CS:A9B9  03F0
        and bx, 0FFF8h                          ; CS:A9BB  83E3F8
        shl bx, 1                               ; CS:A9BE  D1E3
        add si, bx                              ; CS:A9C0  03F3
        shl bx, 1                               ; CS:A9C2  D1E3
        add si, bx                              ; CS:A9C4  03F3
        pop bx                                  ; CS:A9C6  5B
        pop ax                                  ; CS:A9C7  58
        cmp si, 1696h                           ; CS:A9C8  81FE9616
        jl loc_A9E3                             ; CS:A9CC  7C15
        cmp si, 1C42h                           ; CS:A9CE  81FE421C
        jnl loc_A9E3                            ; CS:A9D2  7D0F
        test bx, 8                              ; CS:A9D4  F7C30800
        jnz loc_A9DF                            ; CS:A9D8  7505
        mov byte ptr [si-30h], 0FEh             ; CS:A9DA  C644D0FE
        ret                                     ; CS:A9DE  C3
loc_A9DF:
        mov byte ptr [si+30h], 0FEh             ; CS:A9DF  C64430FE
loc_A9E3:
        ret                                     ; CS:A9E3  C3
loc_A9E4:
        call hero_contact_box_test              ; CS:A9E4  E87202
        cmp bp, 0                               ; CS:A9E7  83FD00
        jns loc_A9EF                            ; CS:A9EA  7903
        jmp loc_ABC0                            ; CS:A9EC  E9D101
loc_A9EF:
        push ax                                 ; CS:A9EF  50
        mov ax, [1E2h]                          ; CS:A9F0  A1E201
        mov [1E6h], ax                          ; CS:A9F3  A3E601
        mov ax, [1E4h]                          ; CS:A9F6  A1E401
        mov [1E8h], ax                          ; CS:A9F9  A3E801
        pop ax                                  ; CS:A9FC  58
        push ax                                 ; CS:A9FD  50
        push bx                                 ; CS:A9FE  53
        push cx                                 ; CS:A9FF  51
        push dx                                 ; CS:AA00  52
        sub ax, [g_cam_x]                       ; CS:AA01  2B060A00
        sub bx, [g_cam_y]                       ; CS:AA05  2B1E0C00
        add ax, 4                               ; CS:AA09  050400
        add bx, 4                               ; CS:AA0C  83C304
        and ax, 0FFF8h                          ; CS:AA0F  25F8FF
        and bx, 0FFF8h                          ; CS:AA12  83E3F8
        cmp bx, 0FFF0h                          ; CS:AA15  83FBF0
        jg loc_AA30                             ; CS:AA18  7F16
        add bx, 10h                             ; CS:AA1A  83C310
        add [1E4h], bx                          ; CS:AA1D  011EE401
        jns loc_AA26                            ; CS:AA21  7903
        jmp loc_AB3B                            ; CS:AA23  E91501
loc_AA26:
        jnz loc_AA2B                            ; CS:AA26  7503
        jmp loc_AB3B                            ; CS:AA28  E91001
loc_AA2B:
        mov bx, 0FFF0h                          ; CS:AA2B  BBF0FF
        jmp short loc_AA4E                      ; CS:AA2E  EB1E
loc_AA30:
        mov cx, [1E4h]                          ; CS:AA30  8B0EE401
        add cx, bx                              ; CS:AA34  03CB
        cmp cx, 0D0h                            ; CS:AA36  81F9D000
        jl loc_AA4E                             ; CS:AA3A  7C12
        sub cx, 0D0h                            ; CS:AA3C  81E9D000
        sub [1E4h], cx                          ; CS:AA40  290EE401
        jns loc_AA49                            ; CS:AA44  7903
        jmp loc_AB3B                            ; CS:AA46  E9F200
loc_AA49:
        jnz loc_AA4E                            ; CS:AA49  7503
        jmp loc_AB3B                            ; CS:AA4B  E9ED00
loc_AA4E:
        cmp ax, 0FFF0h                          ; CS:AA4E  3DF0FF
        jg loc_AA69                             ; CS:AA51  7F16
        add ax, 10h                             ; CS:AA53  051000
        add [1E2h], ax                          ; CS:AA56  0106E201
        jns loc_AA5F                            ; CS:AA5A  7903
        jmp loc_AB3B                            ; CS:AA5C  E9DC00
loc_AA5F:
        jnz loc_AA64                            ; CS:AA5F  7503
        jmp loc_AB3B                            ; CS:AA61  E9D700
loc_AA64:
        mov ax, 0FFF0h                          ; CS:AA64  B8F0FF
        jmp short loc_AA86                      ; CS:AA67  EB1D
loc_AA69:
        mov cx, [1E2h]                          ; CS:AA69  8B0EE201
        add cx, ax                              ; CS:AA6D  03C8
        cmp ax, 150h                            ; CS:AA6F  3D5001
        jl loc_AA86                             ; CS:AA72  7C12
        sub cx, 150h                            ; CS:AA74  81E95001
        sub [1E2h], cx                          ; CS:AA78  290EE201
        jns loc_AA81                            ; CS:AA7C  7903
        jmp loc_AB3B                            ; CS:AA7E  E9BA00
loc_AA81:
        jnz loc_AA86                            ; CS:AA81  7503
        jmp loc_AB3B                            ; CS:AA83  E9B500
loc_AA86:
        cmp byte ptr [343h], 0                  ; CS:AA86  803E430300
        js loc_AAAA                             ; CS:AA8B  781D
        push di                                 ; CS:AA8D  57
        mov di, [1D2h]                          ; CS:AA8E  8B3ED201
        mov dx, ds                              ; CS:AA92  8CDA
        mov es, dx                              ; CS:AA94  8EC2
        stosw                                   ; CS:AA96  AB
        mov ax, bx                              ; CS:AA97  8BC3
        stosw                                   ; CS:AA99  AB
        mov ax, cx                              ; CS:AA9A  8BC1
        stosw                                   ; CS:AA9C  AB
        mov ax, [di-6]                          ; CS:AA9D  8B45FA
        add word ptr [1D2h], 6                  ; CS:AAA0  8306D20106
        inc byte ptr [33Ch]                     ; CS:AAA5  FE063C03
        pop di                                  ; CS:AAA9  5F
loc_AAAA:
        push si                                 ; CS:AAAA  56
        push di                                 ; CS:AAAB  57
        mov si, 16CAh                           ; CS:AAAC  BECA16
        sar ax, 1                               ; CS:AAAF  D1F8
        sar ax, 1                               ; CS:AAB1  D1F8
        sar ax, 1                               ; CS:AAB3  D1F8
        add si, ax                              ; CS:AAB5  03F0
        and bx, 0FFF8h                          ; CS:AAB7  83E3F8
        shl bx, 1                               ; CS:AABA  D1E3
        add si, bx                              ; CS:AABC  03F3
        shl bx, 1                               ; CS:AABE  D1E3
        add si, bx                              ; CS:AAC0  03F3
        mov dx, [1E4h]                          ; CS:AAC2  8B16E401
        sar dx, 1                               ; CS:AAC6  D1FA
        sar dx, 1                               ; CS:AAC8  D1FA
        sar dx, 1                               ; CS:AACA  D1FA
        dec dx                                  ; CS:AACC  4A
        jns loc_AAD1                            ; CS:AACD  7902
        sub dx, dx                              ; CS:AACF  2BD2
loc_AAD1:
        mov ax, dx                              ; CS:AAD1  8BC2
        mov cx, [1E2h]                          ; CS:AAD3  8B0EE201
        sar cx, 1                               ; CS:AAD7  D1F9
        sar cx, 1                               ; CS:AAD9  D1F9
        sar cx, 1                               ; CS:AADB  D1F9
        dec cx                                  ; CS:AADD  49
        js loc_AAE2                             ; CS:AADE  7802
        jnz loc_AAE5                            ; CS:AAE0  7503
loc_AAE2:
        mov cx, 1                               ; CS:AAE2  B90100
loc_AAE5:
        mov di, 0AB33h                          ; CS:AAE5  BF33AB
        mov dx, 30h                             ; CS:AAE8  BA3000
        sub dx, cx                              ; CS:AAEB  2BD1
        shl cx, 1                               ; CS:AAED  D1E1
        sub di, cx                              ; CS:AAEF  2BF9
        shl cx, 1                               ; CS:AAF1  D1E1
        sub di, cx                              ; CS:AAF3  2BF9
loc_AAF5:
        jmp di                                  ; CS:AAF5  FFE7
        cmp byte ptr [si], 0                    ; CS:AAF7  803C00
        jnz loc_AB40                            ; CS:AAFA  7544
        inc si                                  ; CS:AAFC  46
        cmp byte ptr [si], 0                    ; CS:AAFD  803C00
        jnz loc_AB40                            ; CS:AB00  753E
        inc si                                  ; CS:AB02  46
        cmp byte ptr [si], 0                    ; CS:AB03  803C00
        jnz loc_AB40                            ; CS:AB06  7538
        inc si                                  ; CS:AB08  46
        cmp byte ptr [si], 0                    ; CS:AB09  803C00
        jnz loc_AB40                            ; CS:AB0C  7532
        inc si                                  ; CS:AB0E  46
        cmp byte ptr [si], 0                    ; CS:AB0F  803C00
        jnz loc_AB40                            ; CS:AB12  752C
        inc si                                  ; CS:AB14  46
        cmp byte ptr [si], 0                    ; CS:AB15  803C00
        jnz loc_AB40                            ; CS:AB18  7526
        inc si                                  ; CS:AB1A  46
        cmp byte ptr [si], 0                    ; CS:AB1B  803C00
        jnz loc_AB40                            ; CS:AB1E  7520
        inc si                                  ; CS:AB20  46
        cmp byte ptr [si], 0                    ; CS:AB21  803C00
        jnz loc_AB40                            ; CS:AB24  751A
        inc si                                  ; CS:AB26  46
        cmp byte ptr [si], 0                    ; CS:AB27  803C00
        jnz loc_AB40                            ; CS:AB2A  7514
        inc si                                  ; CS:AB2C  46
        cmp byte ptr [si], 0                    ; CS:AB2D  803C00
        jnz loc_AB40                            ; CS:AB30  750E
        inc si                                  ; CS:AB32  46
        add si, dx                              ; CS:AB33  03F2
        dec al                                  ; CS:AB35  FEC8
        jns loc_AAF5                            ; CS:AB37  79BC
        pop di                                  ; CS:AB39  5F
        pop si                                  ; CS:AB3A  5E
loc_AB3B:
        pop dx                                  ; CS:AB3B  5A
        pop cx                                  ; CS:AB3C  59
        pop bx                                  ; CS:AB3D  5B
        pop ax                                  ; CS:AB3E  58
        ret                                     ; CS:AB3F  C3
loc_AB40:
        push bp                                 ; CS:AB40  55
        call proj_decode_damage_tag             ; CS:AB41  E8DCE7
        pop bp                                  ; CS:AB44  5D
        mov bx, [g_weapon_raw_dmg]              ; CS:AB45  8B1EEA01
        or al, al                               ; CS:AB49  0AC0
        jz damage_apply_difficulty              ; CS:AB4B  7409
        sub [g_tele_alt_flag], bp               ; CS:AB4D  292E6801
        jns damage_apply_difficulty             ; CS:AB51  7903
        call loc_C440                           ; CS:AB53  E8EA18

; -----------------------------------------------------------------------------
; damage_apply_difficulty  (CS:0xAB56-0xAC58)
; Applies progression difficulty scalar g_difficulty_scalar (DS:0x0365, 0..4)
; ONLY to weapon-vs-creature grid hits: applied = raw - (raw >> max(0, 3-s)),
; or raw - (3/4 raw) when shift is 0. Asymptotic ratio: 1.00/0.75/0.50/0.25/0.25.
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
damage_apply_difficulty:
        cmp byte ptr [g_difficulty_scalar], 0   ; CS:AB56  803E650300
        jz loc_AB92                             ; CS:AB5B  7435
        push bp                                 ; CS:AB5D  55
        sub bp, bx                              ; CS:AB5E  2BEB
        mov cx, 3                               ; CS:AB60  B90300
        sub cl, [g_difficulty_scalar]           ; CS:AB63  2A0E6503
        jns loc_AB6B                            ; CS:AB67  7902
        sub cx, cx                              ; CS:AB69  2BC9
loc_AB6B:
        push bx                                 ; CS:AB6B  53
        shr bx, cl                              ; CS:AB6C  D3EB
        push si                                 ; CS:AB6E  56
        mov si, sp                              ; CS:AB6F  8BF4
        cmp bx, [ss:si+2]                       ; CS:AB71  363B5C02
        pop si                                  ; CS:AB75  5E
        jnz loc_AB82                            ; CS:AB76  750A
        mov cx, bx                              ; CS:AB78  8BCB
        shr bx, 1                               ; CS:AB7A  D1EB
        sub cx, bx                              ; CS:AB7C  2BCB
        sar cx, 1                               ; CS:AB7E  D1F9
        add bx, cx                              ; CS:AB80  03D9
loc_AB82:
        add sp, 2                               ; CS:AB82  83C402
        pop cx                                  ; CS:AB85  59
        add bp, bx                              ; CS:AB86  03EB
        js loc_AB98                             ; CS:AB88  780E
        jz loc_AB98                             ; CS:AB8A  740C
        sub cx, bp                              ; CS:AB8C  2BCD
        mov bx, cx                              ; CS:AB8E  8BD9
        jmp short loc_ABDA                      ; CS:AB90  EB48
loc_AB92:
        sub bp, bx                              ; CS:AB92  2BEB
        js loc_AB98                             ; CS:AB94  7802
        jnz loc_ABDA                            ; CS:AB96  7542
loc_AB98:
        cmp byte ptr [35Eh], 0                  ; CS:AB98  803E5E0300
        jnz loc_ABAE                            ; CS:AB9D  750F
        push ax                                 ; CS:AB9F  50
        mov ax, 0F22h                           ; CS:ABA0  B8220F
        call snd_play_sfx_thunk                 ; CS:ABA3  E82477
        pop ax                                  ; CS:ABA6  58
loc_ABA7:
        mov bp, 0FFFFh                          ; CS:ABA7  BDFFFF
loc_ABAA:
        pop di                                  ; CS:ABAA  5F
        pop si                                  ; CS:ABAB  5E
        jmp short loc_AB3B                      ; CS:ABAC  EB8D
loc_ABAE:
        push ax                                 ; CS:ABAE  50
        mov ax, 0F22h                           ; CS:ABAF  B8220F
        call snd_play_sfx_thunk                 ; CS:ABB2  E81577
        pop ax                                  ; CS:ABB5  58
        push ax                                 ; CS:ABB6  50
        mov ax, 0E49h                           ; CS:ABB7  B8490E
        call snd_play_sfx_thunk                 ; CS:ABBA  E80D77
        pop ax                                  ; CS:ABBD  58
        jmp short loc_ABA7                      ; CS:ABBE  EBE7
loc_ABC0:
        cmp byte ptr [35Eh], 0                  ; CS:ABC0  803E5E0300
        jnz loc_ABD0                            ; CS:ABC5  7509
        push ax                                 ; CS:ABC7  50
        mov ax, 0F22h                           ; CS:ABC8  B8220F
        call snd_play_sfx_thunk                 ; CS:ABCB  E8FC76
        pop ax                                  ; CS:ABCE  58
loc_ABCF:
        ret                                     ; CS:ABCF  C3
loc_ABD0:
        push ax                                 ; CS:ABD0  50
        mov ax, 0E49h                           ; CS:ABD1  B8490E
        call snd_play_sfx_thunk                 ; CS:ABD4  E8F376
        pop ax                                  ; CS:ABD7  58
        jmp short loc_ABCF                      ; CS:ABD8  EBF5
loc_ABDA:
        mov [g_target_saved_hp], bp             ; CS:ABDA  892EEC01
        or bx, bx                               ; CS:ABDE  0BDB
        jz loc_ABAA                             ; CS:ABE0  74C8
        pop di                                  ; CS:ABE2  5F
        mov si, sp                              ; CS:ABE3  8BF4
        mov ax, [ss:si+8]                       ; CS:ABE5  368B4408
        mov bx, [ss:si+6]                       ; CS:ABE9  368B5C06
        pop si                                  ; CS:ABED  5E
        mov cx, [1E6h]                          ; CS:ABEE  8B0EE601
        sar cx, 1                               ; CS:ABF2  D1F9
        add ax, cx                              ; CS:ABF4  03C1
        and cx, 0FFF0h                          ; CS:ABF6  83E1F0
        jnz loc_ABFE                            ; CS:ABF9  7503
        mov cx, 10h                             ; CS:ABFB  B91000
loc_ABFE:
        dec cx                                  ; CS:ABFE  49
        push ax                                 ; CS:ABFF  50
        call 3836h                              ; CS:AC00  E8338C
        mov dx, ax                              ; CS:AC03  8BD0
        or ax, ax                               ; CS:AC05  0BC0
        pop ax                                  ; CS:AC07  58
        js loc_AC10                             ; CS:AC08  7806
        and dx, cx                              ; CS:AC0A  23D1
        add ax, dx                              ; CS:AC0C  03C2
        jmp short loc_AC14                      ; CS:AC0E  EB04
loc_AC10:
        and dx, cx                              ; CS:AC10  23D1
        sub ax, dx                              ; CS:AC12  2BC2
loc_AC14:
        mov cx, [1E8h]                          ; CS:AC14  8B0EE801
        sar cx, 1                               ; CS:AC18  D1F9
        add bx, cx                              ; CS:AC1A  03D9
        and cx, 0FFF0h                          ; CS:AC1C  83E1F0
        jnz loc_AC24                            ; CS:AC1F  7503
        mov cx, 10h                             ; CS:AC21  B91000
loc_AC24:
        dec cx                                  ; CS:AC24  49
        push ax                                 ; CS:AC25  50
        call 3836h                              ; CS:AC26  E80D8C
        or ax, ax                               ; CS:AC29  0BC0
        mov bp, ax                              ; CS:AC2B  8BE8
        pop ax                                  ; CS:AC2D  58
        js loc_AC36                             ; CS:AC2E  7806
        and bp, cx                              ; CS:AC30  23E9
        add bx, bp                              ; CS:AC32  03DD
        jmp short loc_AC3A                      ; CS:AC34  EB04
loc_AC36:
        and bp, cx                              ; CS:AC36  23E9
        sub bx, bp                              ; CS:AC38  2BDD
loc_AC3A:
        sub ax, 8                               ; CS:AC3A  2D0800
        sub bx, 8                               ; CS:AC3D  83EB08
        sub cx, cx                              ; CS:AC40  2BC9
        mov dx, cx                              ; CS:AC42  8BD1
        sub ax, [g_cam_x]                       ; CS:AC44  2B060A00
        sub bx, [g_cam_y]                       ; CS:AC48  2B1E0C00
        call sub_A633                           ; CS:AC4C  E8E4F9
        pop dx                                  ; CS:AC4F  5A
        pop cx                                  ; CS:AC50  59
        pop bx                                  ; CS:AC51  5B
        pop ax                                  ; CS:AC52  58
        mov bp, [g_target_saved_hp]             ; CS:AC53  8B2EEC01
        ret                                     ; CS:AC57  C3
loc_AC58:
        ret                                     ; CS:AC58  C3

; -----------------------------------------------------------------------------
; hero_contact_box_test  (CS:0xAC59-0xAD04)
; Creature-vs-hero overlap box test (shortens hero top edge while crouching,
; states 18/19). Never applies difficulty scalar.
; Ref: docs/triggers-and-difficulty.md, docs/player-state-machine.md [PROVEN]
; -----------------------------------------------------------------------------
hero_contact_box_test:
        cmp word ptr [g_hero_hp_bar], 0         ; CS:AC59  833E9A0100
        js loc_AC58                             ; CS:AC5E  78F8
        push ax                                 ; CS:AC60  50
        push cx                                 ; CS:AC61  51
        push dx                                 ; CS:AC62  52
        push bx                                 ; CS:AC63  53
        mov bx, [g_hero_x]                      ; CS:AC64  8B1E7A01
        mov cx, bx                              ; CS:AC68  8BCB
        add bx, 0Ah                             ; CS:AC6A  83C30A
        add cx, 16h                             ; CS:AC6D  83C116
        mov dx, [1E2h]                          ; CS:AC70  8B16E201
        sar dx, 1                               ; CS:AC74  D1FA
        add ax, dx                              ; CS:AC76  03C2
        sub bx, dx                              ; CS:AC78  2BDA
        add cx, dx                              ; CS:AC7A  03CA
        cmp ax, bx                              ; CS:AC7C  3BC3
        jl loc_ACB7                             ; CS:AC7E  7C37
        cmp ax, cx                              ; CS:AC80  3BC1
        jg loc_ACB7                             ; CS:AC82  7F33
        pop ax                                  ; CS:AC84  58
        push ax                                 ; CS:AC85  50
        mov bx, [g_hero_y]                      ; CS:AC86  8B1E7C01
        mov cx, bx                              ; CS:AC8A  8BCB
        add cx, 26h                             ; CS:AC8C  83C126
        add bx, 8                               ; CS:AC8F  83C308
        cmp byte ptr [g_hero_state], 12h        ; CS:AC92  803E770312
        jl loc_ACA3                             ; CS:AC97  7C0A
        cmp byte ptr [g_hero_state], 13h        ; CS:AC99  803E770313
        jg loc_ACA3                             ; CS:AC9E  7F03
        add bx, 14h                             ; CS:ACA0  83C314
loc_ACA3:
        mov dx, [1E4h]                          ; CS:ACA3  8B16E401
        sar dx, 1                               ; CS:ACA7  D1FA
        add ax, dx                              ; CS:ACA9  03C2
        sub bx, dx                              ; CS:ACAB  2BDA
        add cx, dx                              ; CS:ACAD  03CA
        cmp ax, bx                              ; CS:ACAF  3BC3
        jl loc_ACB7                             ; CS:ACB1  7C04
        cmp ax, cx                              ; CS:ACB3  3BC1
        jng loc_ACBC                            ; CS:ACB5  7E05
loc_ACB7:
        pop bx                                  ; CS:ACB7  5B
        pop dx                                  ; CS:ACB8  5A
        pop cx                                  ; CS:ACB9  59
        pop ax                                  ; CS:ACBA  58
        ret                                     ; CS:ACBB  C3
loc_ACBC:
        mov dx, bp                              ; CS:ACBC  8BD5
        inc dx                                  ; CS:ACBE  42
        sar dx, 1                               ; CS:ACBF  D1FA
        sar dx, 1                               ; CS:ACC1  D1FA
        sar dx, 1                               ; CS:ACC3  D1FA
        sar dx, 1                               ; CS:ACC5  D1FA
        sar dx, 1                               ; CS:ACC7  D1FA
        add dx, 5                               ; CS:ACC9  83C205
        cmp word ptr [g_sfx_loop_timer], 0      ; CS:ACCC  833E720100
        jnz loc_ACD7                            ; CS:ACD1  7504
        sub [g_hero_hp], dx                     ; CS:ACD3  29169201
loc_ACD7:
        pop bx                                  ; CS:ACD7  5B
        pop dx                                  ; CS:ACD8  5A
        pop cx                                  ; CS:ACD9  59
        pop ax                                  ; CS:ACDA  58
        cmp byte ptr [g_guardian_gate], 0       ; CS:ACDB  803E340000
        jnz loc_ACE5                            ; CS:ACE0  7503
        mov bp, 0FFFFh                          ; CS:ACE2  BDFFFF
loc_ACE5:
        cmp byte ptr [cs:smc_gate_071D], 0C3h   ; CS:ACE5  2E803E1D07C3  | SMC -> smc_gate_071D
        jnz loc_ACF5                            ; CS:ACEB  7508
        push ax                                 ; CS:ACED  50
        mov ax, 7822h                           ; CS:ACEE  B82278
        call snd_play_sfx_thunk                 ; CS:ACF1  E8D675
        pop ax                                  ; CS:ACF4  58
loc_ACF5:
        ret                                     ; CS:ACF5  C3
        mov cx, 320h                            ; CS:ACF6  B92003
        mov di, 1666h                           ; CS:ACF9  BF6616
        mov ax, ds                              ; CS:ACFC  8CD8
        mov es, ax                              ; CS:ACFE  8EC0
        sub ax, ax                              ; CS:AD00  2BC0
        rep stosw                               ; CS:AD02  F3AB
        ret                                     ; CS:AD04  C3
        db 0                                    ; CS:AD05  00  | alignment pad

; -----------------------------------------------------------------------------
; planeb_sel02_spawner  (CS:0xAD06-0xAD87)  [pad byte 0x00 at CS:0xAD05]
; Plane-B selector 2: spawns from PALFILS +0x0718 (g_sel2_spawn_tbl, DS:0x9720)
; into runtime pool g_sel2_runtime_pool (DS:0xAEC0, 10 x 0x20B).
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
planeb_sel02_spawner:
        mov word ptr [si], 0FFFFh               ; CS:AD06  C704FFFF
        mov ax, [si+2]                          ; CS:AD0A  8B4402
        mov si, 9720h                           ; CS:AD0D  BE2097
        shl ax, 1                               ; CS:AD10  D1E0
        shl ax, 1                               ; CS:AD12  D1E0
        shl ax, 1                               ; CS:AD14  D1E0
        shl ax, 1                               ; CS:AD16  D1E0
        add si, ax                              ; CS:AD18  03F0
        mov di, 0AEC0h                          ; CS:AD1A  BFC0AE
        mov cx, 0Ah                             ; CS:AD1D  B90A00
loc_AD20:
        cmp word ptr [di+6], 0                  ; CS:AD20  837D0600
        jz loc_AD2C                             ; CS:AD24  7406
        add di, 20h                             ; CS:AD26  83C720
        loop loc_AD20                           ; CS:AD29  E2F5
        ret                                     ; CS:AD2B  C3
loc_AD2C:
        add di, 6                               ; CS:AD2C  83C706
        push ds                                 ; CS:AD2F  1E
        pop es                                  ; CS:AD30  07
        mov ax, 2                               ; CS:AD31  B80200
        stosw                                   ; CS:AD34  AB
        lodsw                                   ; CS:AD35  AD
        xchg al, ah                             ; CS:AD36  86C4
        stosw                                   ; CS:AD38  AB
        lodsw                                   ; CS:AD39  AD
        xchg al, ah                             ; CS:AD3A  86C4
        stosw                                   ; CS:AD3C  AB
        movsw                                   ; CS:AD3D  A5
        lodsw                                   ; CS:AD3E  AD
        xchg al, ah                             ; CS:AD3F  86C4
        stosw                                   ; CS:AD41  AB
        movsw                                   ; CS:AD42  A5
        lodsw                                   ; CS:AD43  AD
        xchg al, ah                             ; CS:AD44  86C4
        mov bx, ax                              ; CS:AD46  8BD8
        movsw                                   ; CS:AD48  A5
        lodsb                                   ; CS:AD49  AC
        mov si, [1FCh]                          ; CS:AD4A  8B36FC01
        add si, 2                               ; CS:AD4E  83C602
        shl bx, 1                               ; CS:AD51  D1E3
        shl bx, 1                               ; CS:AD53  D1E3
        add si, bx                              ; CS:AD55  03F3
        shl bx, 1                               ; CS:AD57  D1E3
        add si, bx                              ; CS:AD59  03F3
        movsw                                   ; CS:AD5B  A5
        movsw                                   ; CS:AD5C  A5
        movsw                                   ; CS:AD5D  A5
        movsw                                   ; CS:AD5E  A5
        movsw                                   ; CS:AD5F  A5
        stosb                                   ; CS:AD60  AA
        ret                                     ; CS:AD61  C3
        mov si, 0DF80h                          ; CS:AD62  BE80DF
        mov al, [g_world_num]                   ; CS:AD65  A04200
        dec al                                  ; CS:AD68  FEC8
        cbw                                     ; CS:AD6A  98
        shl ax, 1                               ; CS:AD6B  D1E0
        shl ax, 1                               ; CS:AD6D  D1E0
        add si, ax                              ; CS:AD6F  03F0
        lodsw                                   ; CS:AD71  AD
        mov [1FEh], ax                          ; CS:AD72  A3FE01
        lodsw                                   ; CS:AD75  AD
        mov [1FCh], ax                          ; CS:AD76  A3FC01
        ret                                     ; CS:AD79  C3
loc_AD7A:
        add si, 20h                             ; CS:AD7A  83C620
        dec word ptr [1F2h]                     ; CS:AD7D  FF0EF201
        jns loc_ADA2                            ; CS:AD81  791F
        pop ax                                  ; CS:AD83  58
        mov [g_tick_flip], al                   ; CS:AD84  A26C03
        ret                                     ; CS:AD87  C3

; -----------------------------------------------------------------------------
; smc_gate_AD88  (CS:0xAD88-0xB1C1)
; Selector-2 turret walker behind SMC NOP/RET gate. Patched to RET (0xC3) by
; planeb_sel11_guardian (CS:0xC4AA); stays disabled until next level_init_state.
; Ref: docs/guardians.md [PROVEN]
; -----------------------------------------------------------------------------
smc_gate_AD88:
        nop                                     ; CS:AD88  90
        mov al, [g_tick_flip]                   ; CS:AD89  A06C03
        push ax                                 ; CS:AD8C  50
        cmp word ptr [g_invuln_timer], 0        ; CS:AD8D  833EFA0200
        jz loc_AD99                             ; CS:AD92  7405
        mov byte ptr [g_tick_flip], 0           ; CS:AD94  C6066C0300
loc_AD99:
        mov si, 0AEC0h                          ; CS:AD99  BEC0AE
        mov word ptr [1F2h], 9                  ; CS:AD9C  C706F2010900
loc_ADA2:
        test byte ptr [si+6], 2                 ; CS:ADA2  F6440602
        jz loc_AD7A                             ; CS:ADA6  74D2
        test byte ptr [si+6], 1                 ; CS:ADA8  F6440601
        jnz loc_AE17                            ; CS:ADAC  7569
        mov di, [si]                            ; CS:ADAE  8B3C
        xor cx, cx                              ; CS:ADB0  33C9
        mov dx, cx                              ; CS:ADB2  8BD1
loc_ADB4:
        mov ax, [si+8]                          ; CS:ADB4  8B4408
        mov [di], ax                            ; CS:ADB7  8905
        mov ax, [si+0Ah]                        ; CS:ADB9  8B440A
        mov [di+2], ax                          ; CS:ADBC  894502
        mov word ptr [di+4], 0                  ; CS:ADBF  C745040000
        mov [di+6], cx                          ; CS:ADC4  894D06
        or cx, cx                               ; CS:ADC7  0BC9
        jnz loc_ADD6                            ; CS:ADC9  750B
        push si                                 ; CS:ADCB  56
        push di                                 ; CS:ADCC  57
        push cx                                 ; CS:ADCD  51
        push dx                                 ; CS:ADCE  52
        call loc_B095                           ; CS:ADCF  E8C302
        pop dx                                  ; CS:ADD2  5A
        pop cx                                  ; CS:ADD3  59
        pop di                                  ; CS:ADD4  5F
        pop si                                  ; CS:ADD5  5E
loc_ADD6:
        mov al, [si+11h]                        ; CS:ADD6  8A4411
        xor ah, ah                              ; CS:ADD9  32E4
        mov [di+8], ax                          ; CS:ADDB  894508
        mov al, [si+0Ch]                        ; CS:ADDE  8A440C
        cbw                                     ; CS:ADE1  98
        mov [di+0Ah], ax                        ; CS:ADE2  89450A
        mov ax, [si+0Eh]                        ; CS:ADE5  8B440E
        add cx, ax                              ; CS:ADE8  03C8
        mov ax, 10h                             ; CS:ADEA  B81000
        sub al, [si+13h]                        ; CS:ADED  2A4413
        cbw                                     ; CS:ADF0  98
        shl ax, 1                               ; CS:ADF1  D1E0
        shl ax, 1                               ; CS:ADF3  D1E0
        mov [di+0Ch], ax                        ; CS:ADF5  89450C
        add di, 0Eh                             ; CS:ADF8  83C70E
        inc dl                                  ; CS:ADFB  FEC2
        cmp dl, [si+10h]                        ; CS:ADFD  3A5410
        jnz loc_ADB4                            ; CS:AE00  75B2
        mov al, [si+10h]                        ; CS:AE02  8A4410
        cbw                                     ; CS:AE05  98
        mov [si+4], ax                          ; CS:AE06  894404
        mov word ptr [si+6], 3                  ; CS:AE09  C744060300
        jmp loc_AD7A                            ; CS:AE0E  E969FF
loc_AE11:
        inc word ptr [di+6]                     ; CS:AE11  FF4506
        jmp loc_AEBB                            ; CS:AE14  E9A400
loc_AE17:
        xor cx, cx                              ; CS:AE17  33C9
        mov [ss:42Ah], cx                       ; CS:AE19  36890E2A04
        mov [ss:42Ch], cx                       ; CS:AE1E  36890E2C04
        mov word ptr [1F4h], 0                  ; CS:AE23  C706F4010000
        mov di, [si]                            ; CS:AE29  8B3C
loc_AE2B:
        cmp word ptr [di+8], 0                  ; CS:AE2B  837D0800
        jnz loc_AE34                            ; CS:AE2F  7503
        jmp loc_AF20                            ; CS:AE31  E9EC00
loc_AE34:
        jns loc_AE39                            ; CS:AE34  7903
        jmp loc_AFBD                            ; CS:AE36  E98401
loc_AE39:
        cmp word ptr [di+6], 0                  ; CS:AE39  837D0600
        jz loc_AE4B                             ; CS:AE3D  740C
        js loc_AE11                             ; CS:AE3F  78D0
        dec word ptr [di+6]                     ; CS:AE41  FF4D06
        jnz loc_AEBB                            ; CS:AE44  7575
        call loc_B095                           ; CS:AE46  E84C02
        jmp short loc_AEBB                      ; CS:AE49  EB70
loc_AE4B:
        mov ax, [di]                            ; CS:AE4B  8B05
        mov bx, [di+2]                          ; CS:AE4D  8B5D02
        mov [200h], ax                          ; CS:AE50  A30002
        cmp word ptr [g_invuln_timer], 0        ; CS:AE53  833EFA0200
        jnz loc_AE5F                            ; CS:AE58  7505
        mov bp, [si+1Ch]                        ; CS:AE5A  8B6C1C
        call bp                                 ; CS:AE5D  FFD5
loc_AE5F:
        mov bp, [si+16h]                        ; CS:AE5F  8B6C16
        call bp                                 ; CS:AE62  FFD5
        mov [g_blit_sprite_id], cx              ; CS:AE64  890E0800
        mov [di], ax                            ; CS:AE68  8905
        mov [di+2], bx                          ; CS:AE6A  895D02
        sub ax, [g_cam_x]                       ; CS:AE6D  2B060A00
        sub bx, [g_cam_y]                       ; CS:AE71  2B1E0C00
        mov cl, [si+0Dh]                        ; CS:AE75  8A4C0D
        xor ch, ch                              ; CS:AE78  32ED
        shl cx, 1                               ; CS:AE7A  D1E1
        mov bp, 3586h                           ; CS:AE7C  BD8635
        add bp, cx                              ; CS:AE7F  03E9
        mov bp, [bp+0]                          ; CS:AE81  8B6E00
        jmp bp                                  ; CS:AE84  FFE5
loc_AE86:
        mov cx, [si+18h]                        ; CS:AE86  8B4C18
        mov [1E2h], cx                          ; CS:AE89  890EE201
        mov cx, [si+1Ah]                        ; CS:AE8D  8B4C1A
        mov [1E4h], cx                          ; CS:AE90  890EE401
        call loc_B8DE                           ; CS:AE94  E8470A
        cmp word ptr [di+8], 0                  ; CS:AE97  837D0800
        jns loc_AEA0                            ; CS:AE9B  7903
        jmp loc_AF74                            ; CS:AE9D  E9D400
loc_AEA0:
        push si                                 ; CS:AEA0  56
        push di                                 ; CS:AEA1  57
        mov [g_blit_x], ax                      ; CS:AEA2  A30400
        mov [g_blit_y], bx                      ; CS:AEA5  891E0600
        mov cx, [si+14h]                        ; CS:AEA9  8B4C14
        shl cx, 1                               ; CS:AEAC  D1E1
        mov bp, 0DF90h                          ; CS:AEAE  BD90DF
        add bp, cx                              ; CS:AEB1  03E9
        mov bp, [ds:bp+0]                       ; CS:AEB3  3E8B6E00
        call bp                                 ; CS:AEB7  FFD5
        pop di                                  ; CS:AEB9  5F
        pop si                                  ; CS:AEBA  5E
loc_AEBB:
        inc word ptr [ss:42Ch]                  ; CS:AEBB  36FF062C04
        mov dx, [ss:42Ch]                       ; CS:AEC0  368B162C04
        add di, 0Eh                             ; CS:AEC5  83C70E
        cmp dx, [si+4]                          ; CS:AEC8  3B5404
        jnl loc_AED0                            ; CS:AECB  7D03
        jmp loc_AE2B                            ; CS:AECD  E95BFF
loc_AED0:
        mov dx, [ss:42Ah]                       ; CS:AED0  368B162A04
        add dx, [1F4h]                          ; CS:AED5  0316F401
        cmp dx, [si+4]                          ; CS:AED9  3B5404
        mov [ss:42Ch], dx                       ; CS:AEDC  3689162C04
        jnz loc_AF01                            ; CS:AEE1  751E
        mov ax, [202h]                          ; CS:AEE3  A10202
        mov bx, [204h]                          ; CS:AEE6  8B1E0402
        add ax, 8                               ; CS:AEEA  050800
        add bx, 8                               ; CS:AEED  83C308
        mov cl, [si+1Eh]                        ; CS:AEF0  8A4C1E
        xor ch, ch                              ; CS:AEF3  32ED
        cmp cl, 0FFh                            ; CS:AEF5  80F9FF
        jz loc_AEFD                             ; CS:AEF8  7403
        call item_popup_spawn                   ; CS:AEFA  E86210
loc_AEFD:
        mov byte ptr [si+1Eh], 0FFh             ; CS:AEFD  C6441EFF
loc_AF01:
        mov ax, [ss:42Ah]                       ; CS:AF01  36A12A04
        cmp ax, [si+4]                          ; CS:AF05  3B4404
        jl loc_AF0F                             ; CS:AF08  7C05
        mov word ptr [si+6], 0                  ; CS:AF0A  C744060000
loc_AF0F:
        add si, 20h                             ; CS:AF0F  83C620
        dec word ptr [1F2h]                     ; CS:AF12  FF0EF201
        js loc_AF1B                             ; CS:AF16  7803
        jmp loc_ADA2                            ; CS:AF18  E987FE
loc_AF1B:
        pop ax                                  ; CS:AF1B  58
        mov [g_tick_flip], al                   ; CS:AF1C  A26C03
        ret                                     ; CS:AF1F  C3
loc_AF20:
        inc word ptr [ss:42Ah]                  ; CS:AF20  36FF062A04
        jmp short loc_AEBB                      ; CS:AF25  EB94
        cmp ax, 0FF90h                          ; CS:AF27  3D90FF
        jl loc_AF2F                             ; CS:AF2A  7C03
        jmp loc_AE86                            ; CS:AF2C  E957FF
loc_AF2F:
        mov word ptr [di+8], 0                  ; CS:AF2F  C745080000
        mov byte ptr [si+1Eh], 0FFh             ; CS:AF34  C6441EFF
        jmp short loc_AF20                      ; CS:AF38  EBE6
        cmp ax, 190h                            ; CS:AF3A  3D9001
        jg loc_AF42                             ; CS:AF3D  7F03
        jmp loc_AE86                            ; CS:AF3F  E944FF
loc_AF42:
        mov word ptr [di+8], 0                  ; CS:AF42  C745080000
        mov byte ptr [si+1Eh], 0FFh             ; CS:AF47  C6441EFF
        jmp short loc_AF20                      ; CS:AF4B  EBD3
        cmp bx, 0FFB8h                          ; CS:AF4D  83FBB8
        jl loc_AF55                             ; CS:AF50  7C03
        jmp loc_AE86                            ; CS:AF52  E931FF
loc_AF55:
        mov word ptr [di+8], 0                  ; CS:AF55  C745080000
        mov byte ptr [si+1Eh], 0FFh             ; CS:AF5A  C6441EFF
        jmp short loc_AF20                      ; CS:AF5E  EBC0
        cmp bx, 0E8h                            ; CS:AF60  81FBE800
        jg loc_AF69                             ; CS:AF64  7F03
        jmp loc_AE86                            ; CS:AF66  E91DFF
loc_AF69:
        mov word ptr [di+8], 0                  ; CS:AF69  C745080000
        mov byte ptr [si+1Eh], 0FFh             ; CS:AF6E  C6441EFF
        jmp short loc_AF20                      ; CS:AF72  EBAC
loc_AF74:
        mov dl, [si+11h]                        ; CS:AF74  8A5411
        call loc_AF7D                           ; CS:AF77  E80300
        jmp loc_AEA0                            ; CS:AF7A  E923FF
loc_AF7D:
        push ax                                 ; CS:AF7D  50
        push bx                                 ; CS:AF7E  53
        sub dh, dh                              ; CS:AF7F  2AF6
        sar dx, 1                               ; CS:AF81  D1FA
        inc dx                                  ; CS:AF83  42
        mov ax, dx                              ; CS:AF84  8BC2
        cwd                                     ; CS:AF86  99
        mov bx, 0Ah                             ; CS:AF87  BB0A00
        div bx                                  ; CS:AF8A  F7F3
        sub bx, bx                              ; CS:AF8C  2BDB
        cmp ax, 9                               ; CS:AF8E  3D0900
        jng loc_AF98                            ; CS:AF91  7E05
        mov bx, ax                              ; CS:AF93  8BD8
        sub bx, 9                               ; CS:AF95  83EB09
loc_AF98:
        and dl, 0Fh                             ; CS:AF98  80E20F
        shl al, 1                               ; CS:AF9B  D0E0
        shl al, 1                               ; CS:AF9D  D0E0
        shl al, 1                               ; CS:AF9F  D0E0
        shl al, 1                               ; CS:AFA1  D0E0
        or dl, al                               ; CS:AFA3  0AD0
        clc                                     ; CS:AFA5  F8
        call 0C8Bh                              ; CS:AFA6  E8E25C
        or bl, bl                               ; CS:AFA9  0ADB
        jz loc_AFBA                             ; CS:AFAB  740D
        mov dl, bl                              ; CS:AFAD  8AD3
        shl dl, 1                               ; CS:AFAF  D0E2
        shl dl, 1                               ; CS:AFB1  D0E2
        shl dl, 1                               ; CS:AFB3  D0E2
        shl dl, 1                               ; CS:AFB5  D0E2
        call 0C8Bh                              ; CS:AFB7  E8D15C
loc_AFBA:
        pop bx                                  ; CS:AFBA  5B
        pop ax                                  ; CS:AFBB  58
        ret                                     ; CS:AFBC  C3
loc_AFBD:
        inc word ptr [1F4h]                     ; CS:AFBD  FF06F401
        cmp word ptr [di+4], 0                  ; CS:AFC1  837D0400
        jns loc_AFD4                            ; CS:AFC5  790D
        mov cx, [di]                            ; CS:AFC7  8B0D
        mov [202h], cx                          ; CS:AFC9  890E0202
        mov cx, [di+2]                          ; CS:AFCD  8B4D02
        mov [204h], cx                          ; CS:AFD0  890E0402
loc_AFD4:
        inc word ptr [di+4]                     ; CS:AFD4  FF4504
        cmp word ptr [di+4], 7                  ; CS:AFD7  837D0407
        jl loc_AFEF                             ; CS:AFDB  7C12
        mov word ptr [di+8], 0                  ; CS:AFDD  C745080000
        mov word ptr [di+6], 0                  ; CS:AFE2  C745060000
        mov word ptr [di+0Ah], 0                ; CS:AFE7  C7450A0000
        jmp loc_AEBB                            ; CS:AFEC  E9CCFE
loc_AFEF:
        mov ax, [di]                            ; CS:AFEF  8B05
        mov bx, [di+2]                          ; CS:AFF1  8B5D02
        sub ax, [g_cam_x]                       ; CS:AFF4  2B060A00
        sub bx, [g_cam_y]                       ; CS:AFF8  2B1E0C00
        mov cx, [di+4]                          ; CS:AFFC  8B4D04
        add cx, 6Ch                             ; CS:AFFF  83C16C
        mov [g_blit_x], ax                      ; CS:B002  A30400
        mov [g_blit_y], bx                      ; CS:B005  891E0600
        mov [g_blit_sprite_id], cx              ; CS:B009  890E0800
        push di                                 ; CS:B00D  57
        push si                                 ; CS:B00E  56
        call gfx_thunk_blit_spr1                ; CS:B00F  E85785
        pop si                                  ; CS:B012  5E
        pop di                                  ; CS:B013  5F
        jmp loc_AEBB                            ; CS:B014  E9A4FE
loc_B017:
        push cx                                 ; CS:B017  51
        mov ax, [di]                            ; CS:B018  8B05
        mov bx, [di+2]                          ; CS:B01A  8B5D02
        add ax, 10h                             ; CS:B01D  051000
        mov cl, [si+13h]                        ; CS:B020  8A4C13
        xor ch, ch                              ; CS:B023  32ED
        sar cx, 1                               ; CS:B025  D1F9
        add cx, 2                               ; CS:B027  83C102
        mov [g_barrier_step_budget], cx         ; CS:B02A  890EF001
        push si                                 ; CS:B02E  56
        push di                                 ; CS:B02F  57
        mov bp, 1                               ; CS:B030  BD0100
        call loc_DBC6                           ; CS:B033  E8902B
        pop di                                  ; CS:B036  5F
        pop si                                  ; CS:B037  5E
        pop cx                                  ; CS:B038  59
        pop bx                                  ; CS:B039  5B
        pop ax                                  ; CS:B03A  58
        ret                                     ; CS:B03B  C3
        cmp byte ptr [si+13h], 0                ; CS:B03C  807C1300
        jz loc_B082                             ; CS:B040  7440
        dec word ptr [di+0Ch]                   ; CS:B042  FF4D0C
        jnz loc_B082                            ; CS:B045  753B
        push ax                                 ; CS:B047  50
        push bx                                 ; CS:B048  53
        mov cl, 10h                             ; CS:B049  B110
        sub cl, [si+13h]                        ; CS:B04B  2A4C13
        xor ch, ch                              ; CS:B04E  32ED
        shl cx, 1                               ; CS:B050  D1E1
        shl cx, 1                               ; CS:B052  D1E1
        mov [di+0Ch], cx                        ; CS:B054  894D0C
        cmp byte ptr [si+12h], 0                ; CS:B057  807C1200
        jnz loc_B017                            ; CS:B05B  75BA
        mov cl, [si+13h]                        ; CS:B05D  8A4C13
        xor ch, ch                              ; CS:B060  32ED
        sar cx, 1                               ; CS:B062  D1F9
        sar cx, 1                               ; CS:B064  D1F9
        add cx, 4                               ; CS:B066  83C104
        cmp word ptr [di+0Ah], 0                ; CS:B069  837D0A00
        jnz loc_B083                            ; CS:B06D  7514
        neg cx                                  ; CS:B06F  F7D9
        mov [206h], cx                          ; CS:B071  890E0602
        mov ax, [di]                            ; CS:B075  8B05
        mov bx, [di+2]                          ; CS:B077  8B5D02
        sub ax, 8                               ; CS:B07A  2D0800
        call 1FE7h                              ; CS:B07D  E8676F
        pop bx                                  ; CS:B080  5B
        pop ax                                  ; CS:B081  58
loc_B082:
        ret                                     ; CS:B082  C3
loc_B083:
        mov [206h], cx                          ; CS:B083  890E0602
        mov ax, [di]                            ; CS:B087  8B05
        mov bx, [di+2]                          ; CS:B089  8B5D02
        add ax, 20h                             ; CS:B08C  052000
        call 2039h                              ; CS:B08F  E8A76F
        pop bx                                  ; CS:B092  5B
        pop ax                                  ; CS:B093  58
        ret                                     ; CS:B094  C3
loc_B095:
        push ax                                 ; CS:B095  50
        mov ax, 446h                            ; CS:B096  B84604
        call snd_play_sfx_thunk                 ; CS:B099  E82E72
        pop ax                                  ; CS:B09C  58
        push si                                 ; CS:B09D  56
        call loc_B0DA                           ; CS:B09E  E83900
        jc loc_B0C1                             ; CS:B0A1  721E
        mov ax, [di]                            ; CS:B0A3  8B05
        mov [si], ax                            ; CS:B0A5  8904
        add si, 2                               ; CS:B0A7  83C602
        mov ax, [di+2]                          ; CS:B0AA  8B4502
        mov [si], ax                            ; CS:B0AD  8904
        add si, 2                               ; CS:B0AF  83C602
        mov word ptr [si], 7                    ; CS:B0B2  C7040700
        mov word ptr [di+6], 0FFFBh             ; CS:B0B6  C74506FBFF
        mov word ptr [1F6h], 1                  ; CS:B0BB  C706F6010100
loc_B0C1:
        pop si                                  ; CS:B0C1  5E
        ret                                     ; CS:B0C2  C3
        mov word ptr [1F6h], 0                  ; CS:B0C3  C706F6010000
        push ds                                 ; CS:B0C9  1E
        pop es                                  ; CS:B0CA  07
        mov di, 0AC90h                          ; CS:B0CB  BF90AC
        mov ax, 0FFFFh                          ; CS:B0CE  B8FFFF
        mov cx, 0Ah                             ; CS:B0D1  B90A00
loc_B0D4:
        stosw                                   ; CS:B0D4  AB
        stosw                                   ; CS:B0D5  AB
        stosw                                   ; CS:B0D6  AB
        loop loc_B0D4                           ; CS:B0D7  E2FB
        ret                                     ; CS:B0D9  C3
loc_B0DA:
        mov si, 0AC90h                          ; CS:B0DA  BE90AC
        mov cx, 0Ah                             ; CS:B0DD  B90A00
loc_B0E0:
        cmp word ptr [si+4], 0                  ; CS:B0E0  837C0400
        js loc_B0ED                             ; CS:B0E4  7807
        add si, 6                               ; CS:B0E6  83C606
        loop loc_B0E0                           ; CS:B0E9  E2F5
        stc                                     ; CS:B0EB  F9
        ret                                     ; CS:B0EC  C3
loc_B0ED:
        clc                                     ; CS:B0ED  F8
        ret                                     ; CS:B0EE  C3
        cmp word ptr [1F6h], 0                  ; CS:B0EF  833EF60100
        jz loc_B0ED                             ; CS:B0F4  74F7
        mov si, 0AC90h                          ; CS:B0F6  BE90AC
        mov cx, 0Ah                             ; CS:B0F9  B90A00
        sub bp, bp                              ; CS:B0FC  2BED
loc_B0FE:
        lodsw                                   ; CS:B0FE  AD
        mov dx, ax                              ; CS:B0FF  8BD0
        lodsw                                   ; CS:B101  AD
        mov bx, ax                              ; CS:B102  8BD8
        lodsw                                   ; CS:B104  AD
        xchg ax, dx                             ; CS:B105  92
        cmp dx, 0                               ; CS:B106  83FA00
        js loc_B136                             ; CS:B109  782B
        inc bp                                  ; CS:B10B  45
        sub ax, [g_cam_x]                       ; CS:B10C  2B060A00
        sub bx, [g_cam_y]                       ; CS:B110  2B1E0C00
        add dx, 64h                             ; CS:B114  83C264
        push si                                 ; CS:B117  56
        push cx                                 ; CS:B118  51
        push bp                                 ; CS:B119  55
        mov [g_blit_x], ax                      ; CS:B11A  A30400
        mov [g_blit_y], bx                      ; CS:B11D  891E0600
        mov [g_blit_sprite_id], dx              ; CS:B121  89160800
        call gfx_thunk_blit_spr1                ; CS:B125  E84184
        pop bp                                  ; CS:B128  5D
        pop cx                                  ; CS:B129  59
        pop si                                  ; CS:B12A  5E
        dec word ptr [si-2]                     ; CS:B12B  FF4CFE
        jns loc_B136                            ; CS:B12E  7906
        mov word ptr [si-2], 0FFFFh             ; CS:B130  C744FEFFFF
        dec bp                                  ; CS:B135  4D
loc_B136:
        loop loc_B0FE                           ; CS:B136  E2C6
        or bp, bp                               ; CS:B138  0BED
        jz loc_B13D                             ; CS:B13A  7401
        ret                                     ; CS:B13C  C3
loc_B13D:
        mov word ptr [1F6h], 0                  ; CS:B13D  C706F6010000
        ret                                     ; CS:B143  C3
        mov cx, [di+4]                          ; CS:B144  8B4D04
        add cx, 209h                            ; CS:B147  81C10902
        cmp byte ptr [g_tick_flip], 0           ; CS:B14B  803E6C0300
        jz loc_B168                             ; CS:B150  7416
        cmp byte ptr [di+4], 0                  ; CS:B152  807D0400
        jz loc_B168                             ; CS:B156  7410
        inc byte ptr [di+4]                     ; CS:B158  FE4504
        cmp byte ptr [di+4], 3                  ; CS:B15B  807D0403
        jl loc_B168                             ; CS:B15F  7C07
        jz loc_B169                             ; CS:B161  7406
        mov word ptr [di+4], 0                  ; CS:B163  C745040000
loc_B168:
        ret                                     ; CS:B168  C3
loc_B169:
        push si                                 ; CS:B169  56
        push cx                                 ; CS:B16A  51
        mov si, 0ACCCh                          ; CS:B16B  BECCAC
        mov cx, 0Ah                             ; CS:B16E  B90A00
loc_B171:
        cmp word ptr [si], 0                    ; CS:B171  833C00
        js loc_B17E                             ; CS:B174  7808
        add si, 8                               ; CS:B176  83C608
        loop loc_B171                           ; CS:B179  E2F6
        pop cx                                  ; CS:B17B  59
        pop si                                  ; CS:B17C  5E
        ret                                     ; CS:B17D  C3
loc_B17E:
        push ax                                 ; CS:B17E  50
        push bx                                 ; CS:B17F  53
        mov ax, [di]                            ; CS:B180  8B05
        mov bx, [di+2]                          ; CS:B182  8B5D02
        sub ax, [g_cam_x]                       ; CS:B185  2B060A00
        sub bx, [g_cam_y]                       ; CS:B189  2B1E0C00
        call loc_B2AE                           ; CS:B18D  E81E01
        jns loc_B19A                            ; CS:B190  7908
        push ax                                 ; CS:B192  50
        mov ax, 335h                            ; CS:B193  B83503
        call snd_play_sfx_thunk                 ; CS:B196  E83171
        pop ax                                  ; CS:B199  58
loc_B19A:
        add ax, [g_cam_x]                       ; CS:B19A  03060A00
        add bx, [g_cam_y]                       ; CS:B19E  031E0C00
        add ax, 0Ah                             ; CS:B1A2  050A00
        add bx, 12h                             ; CS:B1A5  83C312
        mov [si], ax                            ; CS:B1A8  8904
        mov [si+2], bx                          ; CS:B1AA  895C02
        mov word ptr [si+4], 1                  ; CS:B1AD  C744040100
        mov word ptr [si+6], 37h                ; CS:B1B2  C744063700
        mov word ptr [1F8h], 1                  ; CS:B1B7  C706F8010100
        pop bx                                  ; CS:B1BD  5B
        pop ax                                  ; CS:B1BE  58
        pop cx                                  ; CS:B1BF  59
        pop si                                  ; CS:B1C0  5E
loc_B1C1:
        ret                                     ; CS:B1C1  C3

; -----------------------------------------------------------------------------
; rock_pool_walker / rock_pool_clear / frag_pool_clear_disable  (CS:0xB1C2..)
; Hazard/debris pools fed by selector 2; smc_gate_B3CE & smc_gate_B4E7 walk
; fragment pools.
; Ref: docs/destructible-and-hazards.md [PROVEN]
; -----------------------------------------------------------------------------
rock_pool_walker:
        cmp word ptr [1F8h], 0                  ; CS:B1C2  833EF80100
        jz loc_B1C1                             ; CS:B1C7  74F8
        mov word ptr [ss:42Eh], 0               ; CS:B1C9  36C7062E040000
        mov bp, 0Ah                             ; CS:B1D0  BD0A00
        mov si, 0ACCCh                          ; CS:B1D3  BECCAC
loc_B1D6:
        lodsw                                   ; CS:B1D6  AD
        mov dx, ax                              ; CS:B1D7  8BD0
        lodsw                                   ; CS:B1D9  AD
        mov bx, ax                              ; CS:B1DA  8BD8
        lodsw                                   ; CS:B1DC  AD
        mov cx, ax                              ; CS:B1DD  8BC8
        lodsw                                   ; CS:B1DF  AD
        xchg ax, dx                             ; CS:B1E0  92
        or ax, ax                               ; CS:B1E1  0BC0
        js loc_B255                             ; CS:B1E3  7870
        add bx, 2                               ; CS:B1E5  83C302
        mov [si-6], bx                          ; CS:B1E8  895CFA
        call loc_B27F                           ; CS:B1EB  E89100
        cmp byte ptr [di], 1                    ; CS:B1EE  803D01
        jnz loc_B1F9                            ; CS:B1F1  7506
        sub bx, 2                               ; CS:B1F3  83EB02
        mov [si-6], bx                          ; CS:B1F6  895CFA
loc_B1F9:
        push bp                                 ; CS:B1F9  55
        mov bp, cx                              ; CS:B1FA  8BE9
        mov di, 0DF44h                          ; CS:B1FC  BF44DF
        add bp, bp                              ; CS:B1FF  03ED
        add di, bp                              ; CS:B201  03FD
        mov bp, [di]                            ; CS:B203  8B2D
        cmp byte ptr [g_tick_flip], 0           ; CS:B205  803E6C0300
        jz loc_B213                             ; CS:B20A  7407
        inc cx                                  ; CS:B20C  41
        and cx, 3                               ; CS:B20D  83E103
        mov [si-4], cx                          ; CS:B210  894CFC
loc_B213:
        mov cx, bp                              ; CS:B213  8BCD
        pop bp                                  ; CS:B215  5D
        push si                                 ; CS:B216  56
        push bp                                 ; CS:B217  55
        push dx                                 ; CS:B218  52
        sub ax, [g_cam_x]                       ; CS:B219  2B060A00
        sub bx, [g_cam_y]                       ; CS:B21D  2B1E0C00
        mov [g_blit_x], ax                      ; CS:B221  A30400
        mov [g_blit_y], bx                      ; CS:B224  891E0600
        add bx, 2                               ; CS:B228  83C302
        sub ax, 6                               ; CS:B22B  2D0600
        push bp                                 ; CS:B22E  55
        lea bp, [si-8]                          ; CS:B22F  8D6CF8
        mov [g_blit_sprite_id], cx              ; CS:B232  890E0800
        call loc_DB4E                           ; CS:B236  E81529
        pop bp                                  ; CS:B239  5D
        call gfx_thunk_blit_spr2                ; CS:B23A  E83183
        pop dx                                  ; CS:B23D  5A
        pop bp                                  ; CS:B23E  5D
        pop si                                  ; CS:B23F  5E
        mov word ptr [ss:42Eh], 1               ; CS:B240  36C7062E040100
        dec dx                                  ; CS:B247  4A
        mov [si-2], dx                          ; CS:B248  8954FE
        cmp dx, 0                               ; CS:B24B  83FA00
        jns loc_B255                            ; CS:B24E  7905
        mov word ptr [si-8], 0FFFFh             ; CS:B250  C744F8FFFF
loc_B255:
        dec bp                                  ; CS:B255  4D
        jz loc_B25B                             ; CS:B256  7403
        jmp loc_B1D6                            ; CS:B258  E97BFF
loc_B25B:
        mov ax, [ss:42Eh]                       ; CS:B25B  36A12E04
        mov [1F8h], ax                          ; CS:B25F  A3F801
        ret                                     ; CS:B262  C3

rock_pool_clear:
        mov di, 0ACCCh                          ; CS:B263  BFCCAC
        push ds                                 ; CS:B266  1E
        pop es                                  ; CS:B267  07
        mov cx, 0Ah                             ; CS:B268  B90A00
        mov ax, 0FFFFh                          ; CS:B26B  B8FFFF
        xor bx, bx                              ; CS:B26E  33DB
loc_B270:
        stosw                                   ; CS:B270  AB
        stosw                                   ; CS:B271  AB
        xchg ax, bx                             ; CS:B272  93
        stosw                                   ; CS:B273  AB
        stosw                                   ; CS:B274  AB
        xchg ax, bx                             ; CS:B275  93
        loop loc_B270                           ; CS:B276  E2F8
        mov word ptr [1F8h], 0                  ; CS:B278  C706F8010000
        ret                                     ; CS:B27E  C3
loc_B27F:
        push ax                                 ; CS:B27F  50
        push bx                                 ; CS:B280  53
        add bx, 8                               ; CS:B281  83C308
        and ax, 0FFE0h                          ; CS:B284  25E0FF
        and bx, 0FFF0h                          ; CS:B287  83E3F0
        call 37B3h                              ; CS:B28A  E82685
        pop bx                                  ; CS:B28D  5B
        pop ax                                  ; CS:B28E  58
        ret                                     ; CS:B28F  C3
        cmp byte ptr [si+13h], 0                ; CS:B290  807C1300
        jz loc_B2AD                             ; CS:B294  7417
        dec word ptr [di+0Ch]                   ; CS:B296  FF4D0C
        jnz loc_B2AD                            ; CS:B299  7512
        mov word ptr [di+4], 1                  ; CS:B29B  C745040100
        mov dx, 10h                             ; CS:B2A0  BA1000
        sub dl, [si+13h]                        ; CS:B2A3  2A5413
        shl dx, 1                               ; CS:B2A6  D1E2
        shl dx, 1                               ; CS:B2A8  D1E2
        mov [di+0Ch], dx                        ; CS:B2AA  89550C
loc_B2AD:
        ret                                     ; CS:B2AD  C3
loc_B2AE:
        cmp ax, 0FFE8h                          ; CS:B2AE  3DE8FF
        jng loc_B2C4                            ; CS:B2B1  7E11
        cmp ax, 160h                            ; CS:B2B3  3D6001
        jnl loc_B2C4                            ; CS:B2B6  7D0C
        cmp bx, 0FFE8h                          ; CS:B2B8  83FBE8
        jng loc_B2C4                            ; CS:B2BB  7E07
        cmp bx, 0C0h                            ; CS:B2BD  81FBC000
        jns loc_B2C4                            ; CS:B2C1  7901
        ret                                     ; CS:B2C3  C3
loc_B2C4:
        cmp ax, ax                              ; CS:B2C4  3BC0
        ret                                     ; CS:B2C6  C3
        push si                                 ; CS:B2C7  56
        mov cx, [di+4]                          ; CS:B2C8  8B4D04
        mov si, 0DF4Ch                          ; CS:B2CB  BE4CDF
        shl cx, 1                               ; CS:B2CE  D1E1
        add si, cx                              ; CS:B2D0  03F1
        mov cx, [si]                            ; CS:B2D2  8B0C
        pop si                                  ; CS:B2D4  5E
        cmp byte ptr [g_tick_flip], 0           ; CS:B2D5  803E6C0300
        jz loc_B2F2                             ; CS:B2DA  7416
        cmp word ptr [di+4], 0                  ; CS:B2DC  837D0400
        jz loc_B2F2                             ; CS:B2E0  7410
        inc word ptr [di+4]                     ; CS:B2E2  FF4504
        cmp word ptr [di+4], 3                  ; CS:B2E5  837D0403
        jl loc_B2F2                             ; CS:B2E9  7C07
        jz loc_B311                             ; CS:B2EB  7424
        mov word ptr [di+4], 0                  ; CS:B2ED  C745040000
loc_B2F2:
        ret                                     ; CS:B2F2  C3
        cmp byte ptr [si+13h], 0                ; CS:B2F3  807C1300
        jz loc_B310                             ; CS:B2F7  7417
        dec word ptr [di+0Ch]                   ; CS:B2F9  FF4D0C
        jnz loc_B310                            ; CS:B2FC  7512
        mov word ptr [di+4], 1                  ; CS:B2FE  C745040100
        mov cx, 10h                             ; CS:B303  B91000
        sub cl, [si+13h]                        ; CS:B306  2A4C13
        shl cx, 1                               ; CS:B309  D1E1
        shl cx, 1                               ; CS:B30B  D1E1
        mov [di+0Ch], cx                        ; CS:B30D  894D0C
loc_B310:
        ret                                     ; CS:B310  C3
loc_B311:
        push si                                 ; CS:B311  56
        push ax                                 ; CS:B312  50
        push bx                                 ; CS:B313  53
        push cx                                 ; CS:B314  51
        push dx                                 ; CS:B315  52
        push bp                                 ; CS:B316  55
        mov si, 0AD1Ch                          ; CS:B317  BE1CAD
        mov cx, 0Ch                             ; CS:B31A  B90C00
        mov dx, 2                               ; CS:B31D  BA0200
        mov bp, 0DF54h                          ; CS:B320  BD54DF
        mov ax, [di]                            ; CS:B323  8B05
        mov bx, [di+2]                          ; CS:B325  8B5D02
        sub ax, [g_cam_x]                       ; CS:B328  2B060A00
        sub bx, [g_cam_y]                       ; CS:B32C  2B1E0C00
        call loc_B2AE                           ; CS:B330  E87BFF
        jns loc_B335                            ; CS:B333  7900
loc_B335:
        add ax, [g_cam_x]                       ; CS:B335  03060A00
        add bx, [g_cam_y]                       ; CS:B339  031E0C00
loc_B33D:
        cmp word ptr [si+4], 0                  ; CS:B33D  837C0400
        js loc_B34F                             ; CS:B341  780C
        add si, 0Ah                             ; CS:B343  83C60A
loc_B346:
        loop loc_B33D                           ; CS:B346  E2F5
        pop bp                                  ; CS:B348  5D
        pop dx                                  ; CS:B349  5A
        pop cx                                  ; CS:B34A  59
        pop bx                                  ; CS:B34B  5B
        pop ax                                  ; CS:B34C  58
        pop si                                  ; CS:B34D  5E
        ret                                     ; CS:B34E  C3
loc_B34F:
        push cx                                 ; CS:B34F  51
        push bx                                 ; CS:B350  53
        push ax                                 ; CS:B351  50
        mov cl, 90h                             ; CS:B352  B190
        mov [cs:smc_gate_B3CE], cl              ; CS:B354  2E880ECEB3  | SMC -> smc_gate_B3CE
        mov [cs:smc_gate_B4E7], cl              ; CS:B359  2E880EE7B4  | SMC -> smc_gate_B4E7
        add ax, 3                               ; CS:B35E  050300
        add bx, 0Bh                             ; CS:B361  83C30B
        mov [si], ax                            ; CS:B364  8904
        mov [si+2], bx                          ; CS:B366  895C02
        mov word ptr [si+4], 0                  ; CS:B369  C744040000
        mov ax, [ds:bp+0]                       ; CS:B36E  3E8B4600
        mov [si+6], ax                          ; CS:B372  894406
        mov ax, [ds:bp+2]                       ; CS:B375  3E8B4602
        mov [si+8], ax                          ; CS:B379  894408
        add si, 0Ah                             ; CS:B37C  83C60A
        add bp, 4                               ; CS:B37F  83C504
        pop ax                                  ; CS:B382  58
        pop bx                                  ; CS:B383  5B
        pop cx                                  ; CS:B384  59
        dec dx                                  ; CS:B385  4A
        jnz loc_B346                            ; CS:B386  75BE
        pop bp                                  ; CS:B388  5D
        pop dx                                  ; CS:B389  5A
        pop cx                                  ; CS:B38A  59
        pop bx                                  ; CS:B38B  5B
        pop ax                                  ; CS:B38C  58
        pop si                                  ; CS:B38D  5E
        ret                                     ; CS:B38E  C3
loc_B38F:
        mov dx, 0B4BFh                          ; CS:B38F  BABFB4
        push dx                                 ; CS:B392  52
        push si                                 ; CS:B393  56
        push ax                                 ; CS:B394  50
        push bx                                 ; CS:B395  53
        push cx                                 ; CS:B396  51
        push dx                                 ; CS:B397  52
        push bp                                 ; CS:B398  55
        mov dx, 3                               ; CS:B399  BA0300
        mov bp, 0DF5Ch                          ; CS:B39C  BD5CDF
        mov ax, [si]                            ; CS:B39F  8B04
        mov bx, [si+2]                          ; CS:B3A1  8B5C02
        add ax, 2                               ; CS:B3A4  050200
        add bx, 2                               ; CS:B3A7  83C302
        mov si, 0AD94h                          ; CS:B3AA  BE94AD
        mov cx, 1Eh                             ; CS:B3AD  B91E00
        jmp short loc_B33D                      ; CS:B3B0  EB8B

frag_pool_clear_disable:
        mov si, 0AD1Ch                          ; CS:B3B2  BE1CAD
        mov cx, 2Ah                             ; CS:B3B5  B92A00
        mov ax, 0FFFFh                          ; CS:B3B8  B8FFFF
loc_B3BB:
        mov [si+4], ax                          ; CS:B3BB  894404
        add si, 0Ah                             ; CS:B3BE  83C60A
        loop loc_B3BB                           ; CS:B3C1  E2F8
        mov al, 0C3h                            ; CS:B3C3  B0C3
        mov [cs:smc_gate_B3CE], al              ; CS:B3C5  2EA2CEB3  | SMC -> smc_gate_B3CE
        mov [cs:smc_gate_B4E7], al              ; CS:B3C9  2EA2E7B4  | SMC -> smc_gate_B4E7
        ret                                     ; CS:B3CD  C3

smc_gate_B3CE:
        ret                                     ; CS:B3CE  C3
        mov word ptr [1FAh], 0                  ; CS:B3CF  C706FA010000
        mov si, 0AD1Ch                          ; CS:B3D5  BE1CAD
        mov bp, 0Ch                             ; CS:B3D8  BD0C00
loc_B3DB:
        cmp word ptr [si+4], 0                  ; CS:B3DB  837C0400
        jns loc_B3E4                            ; CS:B3DF  7903
        jmp loc_B4A8                            ; CS:B3E1  E9C400
loc_B3E4:
        inc word ptr [1FAh]                     ; CS:B3E4  FF06FA01
        mov ax, [si]                            ; CS:B3E8  8B04
        mov bx, [si+2]                          ; CS:B3EA  8B5C02
        mov cx, [si+4]                          ; CS:B3ED  8B4C04
        add ax, [si+6]                          ; CS:B3F0  034406
        add bx, [si+8]                          ; CS:B3F3  035C08
        mov [si], ax                            ; CS:B3F6  8904
        mov [si+2], bx                          ; CS:B3F8  895C02
        sub ax, [g_cam_x]                       ; CS:B3FB  2B060A00
        cmp ax, 0FFF0h                          ; CS:B3FF  3DF0FF
        jg loc_B407                             ; CS:B402  7F03
        jmp loc_B4BF                            ; CS:B404  E9B800
loc_B407:
        sub bx, [g_cam_y]                       ; CS:B407  2B1E0C00
        cmp bx, 0FFF0h                          ; CS:B40B  83FBF0
        jg loc_B413                             ; CS:B40E  7F03
        jmp loc_B4BF                            ; CS:B410  E9AC00
loc_B413:
        cmp ax, 160h                            ; CS:B413  3D6001
        jl loc_B41B                             ; CS:B416  7C03
        jmp loc_B4BF                            ; CS:B418  E9A400
loc_B41B:
        cmp bx, 0C0h                            ; CS:B41B  81FBC000
        jl loc_B424                             ; CS:B41F  7C03
        jmp loc_B4BF                            ; CS:B421  E99B00
loc_B424:
        add cx, 213h                            ; CS:B424  81C11302
        push si                                 ; CS:B428  56
        push bp                                 ; CS:B429  55
        mov [g_blit_x], ax                      ; CS:B42A  A30400
        mov [g_blit_y], bx                      ; CS:B42D  891E0600
        mov [g_blit_sprite_id], cx              ; CS:B431  890E0800
        call gfx_thunk_blit_spr2                ; CS:B435  E83681
        pop bp                                  ; CS:B438  5D
        pop si                                  ; CS:B439  5E
        cmp byte ptr [g_tick_toggle], 0         ; CS:B43A  803E6D0300
        jnz loc_B45B                            ; CS:B43F  751A
        inc word ptr [si+4]                     ; CS:B441  FF4404
        and word ptr [si+4], 3                  ; CS:B444  83640403
        inc word ptr [si+8]                     ; CS:B448  FF4408
        cmp word ptr [si+6], 0                  ; CS:B44B  837C0600
        jz loc_B45B                             ; CS:B44F  740A
        jns loc_B458                            ; CS:B451  7905
        inc word ptr [si+6]                     ; CS:B453  FF4406
        jmp short loc_B45B                      ; CS:B456  EB03
loc_B458:
        dec word ptr [si+6]                     ; CS:B458  FF4C06
loc_B45B:
        mov di, 5004h                           ; CS:B45B  BF0450
        mov ax, [si]                            ; CS:B45E  8B04
        add ax, 8                               ; CS:B460  050800
        sar ax, 1                               ; CS:B463  D1F8
        sar ax, 1                               ; CS:B465  D1F8
        sar ax, 1                               ; CS:B467  D1F8
        sar ax, 1                               ; CS:B469  D1F8
        sar ax, 1                               ; CS:B46B  D1F8
        add di, ax                              ; CS:B46D  03F8
        mov ax, [si+2]                          ; CS:B46F  8B4402
        add ax, 4                               ; CS:B472  050400
        and ax, 0FFF0h                          ; CS:B475  25F0FF
        shl ax, 1                               ; CS:B478  D1E0
        shl ax, 1                               ; CS:B47A  D1E0
        shl ax, 1                               ; CS:B47C  D1E0
        add di, ax                              ; CS:B47E  03F8
        cmp byte ptr [di+80h], 1                ; CS:B480  80BD800001
        jnz loc_B48A                            ; CS:B485  7503
        jmp loc_B38F                            ; CS:B487  E905FF
loc_B48A:
        mov word ptr [1E2h], 5                  ; CS:B48A  C706E2010500
        mov word ptr [1E4h], 5                  ; CS:B490  C706E4010500
        push bp                                 ; CS:B496  55
        push si                                 ; CS:B497  56
        mov ax, [si]                            ; CS:B498  8B04
        mov bx, [si+2]                          ; CS:B49A  8B5C02
        sub bp, bp                              ; CS:B49D  2BED
        call hero_contact_box_test              ; CS:B49F  E8B7F7
        or bp, bp                               ; CS:B4A2  0BED
        pop si                                  ; CS:B4A4  5E
        pop bp                                  ; CS:B4A5  5D
        js loc_B4C6                             ; CS:B4A6  781E
loc_B4A8:
        add si, 0Ah                             ; CS:B4A8  83C60A
        dec bp                                  ; CS:B4AB  4D
        jz loc_B4B1                             ; CS:B4AC  7403
        jmp loc_B3DB                            ; CS:B4AE  E92AFF
loc_B4B1:
        cmp word ptr [1FAh], 0                  ; CS:B4B1  833EFA0100
        jnz loc_B4BE                            ; CS:B4B6  7506
        mov al, 0C3h                            ; CS:B4B8  B0C3
        mov [cs:smc_gate_B3CE], al              ; CS:B4BA  2EA2CEB3  | SMC -> smc_gate_B3CE
loc_B4BE:
        ret                                     ; CS:B4BE  C3
loc_B4BF:
        mov word ptr [si+4], 0FFFFh             ; CS:B4BF  C74404FFFF
        jmp short loc_B4A8                      ; CS:B4C4  EBE2
loc_B4C6:
        mov word ptr [si+4], 0FFFFh             ; CS:B4C6  C74404FFFF
        mov ax, [si]                            ; CS:B4CB  8B04
        mov bx, [si+2]                          ; CS:B4CD  8B5C02
        sub ax, [g_cam_x]                       ; CS:B4D0  2B060A00
        sub bx, [g_cam_y]                       ; CS:B4D4  2B1E0C00
        mov cx, [si+6]                          ; CS:B4D8  8B4C06
        mov dx, [si+8]                          ; CS:B4DB  8B5408
        push si                                 ; CS:B4DE  56
        push bp                                 ; CS:B4DF  55
        call sub_A633                           ; CS:B4E0  E850F1
        pop bp                                  ; CS:B4E3  5D
        pop si                                  ; CS:B4E4  5E
        jmp short loc_B4A8                      ; CS:B4E5  EBC1

smc_gate_B4E7:
        ret                                     ; CS:B4E7  C3
        mov word ptr [1FAh], 0                  ; CS:B4E8  C706FA010000
        mov si, 0AD94h                          ; CS:B4EE  BE94AD
        mov bp, 1Eh                             ; CS:B4F1  BD1E00
loc_B4F4:
        cmp word ptr [si+4], 0                  ; CS:B4F4  837C0400
        jns loc_B4FD                            ; CS:B4F8  7903
        jmp loc_B5AB                            ; CS:B4FA  E9AE00
loc_B4FD:
        inc word ptr [1FAh]                     ; CS:B4FD  FF06FA01
        mov ax, [si]                            ; CS:B501  8B04
        mov bx, [si+2]                          ; CS:B503  8B5C02
        mov cx, [si+4]                          ; CS:B506  8B4C04
        add ax, [si+6]                          ; CS:B509  034406
        add bx, [si+8]                          ; CS:B50C  035C08
        mov [si], ax                            ; CS:B50F  8904
        mov [si+2], bx                          ; CS:B511  895C02
        sub ax, [g_cam_x]                       ; CS:B514  2B060A00
        cmp ax, 0FFF0h                          ; CS:B518  3DF0FF
        jg loc_B520                             ; CS:B51B  7F03
        jmp loc_B5C2                            ; CS:B51D  E9A200
loc_B520:
        sub bx, [g_cam_y]                       ; CS:B520  2B1E0C00
        cmp bx, 0FFF0h                          ; CS:B524  83FBF0
        jg loc_B52C                             ; CS:B527  7F03
        jmp loc_B5C2                            ; CS:B529  E99600
loc_B52C:
        cmp ax, 160h                            ; CS:B52C  3D6001
        jl loc_B534                             ; CS:B52F  7C03
        jmp loc_B5C2                            ; CS:B531  E98E00
loc_B534:
        cmp bx, 0C0h                            ; CS:B534  81FBC000
        jl loc_B53D                             ; CS:B538  7C03
        jmp loc_B5C2                            ; CS:B53A  E98500
loc_B53D:
        add cx, 217h                            ; CS:B53D  81C11702
        push si                                 ; CS:B541  56
        push bp                                 ; CS:B542  55
        mov [g_blit_x], ax                      ; CS:B543  A30400
        mov [g_blit_y], bx                      ; CS:B546  891E0600
        mov [g_blit_sprite_id], cx              ; CS:B54A  890E0800
        call gfx_thunk_blit_spr2                ; CS:B54E  E81D80
        pop bp                                  ; CS:B551  5D
        pop si                                  ; CS:B552  5E
        cmp byte ptr [g_tick_toggle], 0         ; CS:B553  803E6D0300
        jnz loc_B564                            ; CS:B558  750A
        inc word ptr [si+4]                     ; CS:B55A  FF4404
        and word ptr [si+4], 3                  ; CS:B55D  83640403
        inc word ptr [si+8]                     ; CS:B561  FF4408
loc_B564:
        mov di, 5004h                           ; CS:B564  BF0450
        mov ax, [si]                            ; CS:B567  8B04
        add ax, 5                               ; CS:B569  050500
        sar ax, 1                               ; CS:B56C  D1F8
        sar ax, 1                               ; CS:B56E  D1F8
        sar ax, 1                               ; CS:B570  D1F8
        sar ax, 1                               ; CS:B572  D1F8
        sar ax, 1                               ; CS:B574  D1F8
        add di, ax                              ; CS:B576  03F8
        mov ax, [si+2]                          ; CS:B578  8B4402
        sub ax, 2                               ; CS:B57B  2D0200
        and ax, 0FFF0h                          ; CS:B57E  25F0FF
        shl ax, 1                               ; CS:B581  D1E0
        shl ax, 1                               ; CS:B583  D1E0
        shl ax, 1                               ; CS:B585  D1E0
        add di, ax                              ; CS:B587  03F8
        cmp byte ptr [di], 1                    ; CS:B589  803D01
        jz loc_B5C2                             ; CS:B58C  7434
        mov ax, [si]                            ; CS:B58E  8B04
        mov bx, [si+2]                          ; CS:B590  8B5C02
        sub ax, [g_cam_x]                       ; CS:B593  2B060A00
        sub bx, [g_cam_y]                       ; CS:B597  2B1E0C00
        add ax, 2                               ; CS:B59B  050200
        add bx, 2                               ; CS:B59E  83C302
        push si                                 ; CS:B5A1  56
        push bp                                 ; CS:B5A2  55
        lea bp, [si+4]                          ; CS:B5A3  8D6C04
        call loc_DB4E                           ; CS:B5A6  E8A525
        pop bp                                  ; CS:B5A9  5D
        pop si                                  ; CS:B5AA  5E
loc_B5AB:
        add si, 0Ah                             ; CS:B5AB  83C60A
        dec bp                                  ; CS:B5AE  4D
        jz loc_B5B4                             ; CS:B5AF  7403
        jmp loc_B4F4                            ; CS:B5B1  E940FF
loc_B5B4:
        cmp word ptr [1FAh], 0                  ; CS:B5B4  833EFA0100
        jnz loc_B5C1                            ; CS:B5B9  7506
        mov al, 0C3h                            ; CS:B5BB  B0C3
        mov [cs:smc_gate_B4E7], al              ; CS:B5BD  2EA2E7B4  | SMC -> smc_gate_B4E7
loc_B5C1:
        ret                                     ; CS:B5C1  C3
loc_B5C2:
        mov word ptr [si+4], 0FFFFh             ; CS:B5C2  C74404FFFF
        mov ax, [si]                            ; CS:B5C7  8B04
        sub ax, 2                               ; CS:B5C9  2D0200
        mov bx, [si+2]                          ; CS:B5CC  8B5C02
        sub bx, 2                               ; CS:B5CF  83EB02
        sub ax, [g_cam_x]                       ; CS:B5D2  2B060A00
        sub bx, [g_cam_y]                       ; CS:B5D6  2B1E0C00
        mov cx, [si+6]                          ; CS:B5DA  8B4C06
        mov dx, [si+8]                          ; CS:B5DD  8B5408
        push si                                 ; CS:B5E0  56
        push bp                                 ; CS:B5E1  55
        call sub_A633                           ; CS:B5E2  E84EF0
        pop bp                                  ; CS:B5E5  5D
        pop si                                  ; CS:B5E6  5E
        jmp short loc_B5AB                      ; CS:B5E7  EBC2
        mov cx, [di+4]                          ; CS:B5E9  8B4D04
        add cx, 223h                            ; CS:B5EC  81C12302
        cmp byte ptr [si+0Ch], 0                ; CS:B5F0  807C0C00
        jnz loc_B5F9                            ; CS:B5F4  7503
        add cx, 4                               ; CS:B5F6  83C104
loc_B5F9:
        cmp word ptr [di+4], 0                  ; CS:B5F9  837D0400
        jz loc_B60D                             ; CS:B5FD  740E
        cmp byte ptr [g_tick_toggle], 0         ; CS:B5FF  803E6D0300
        jnz loc_B60D                            ; CS:B604  7507
        inc byte ptr [di+4]                     ; CS:B606  FE4504
        and byte ptr [di+4], 3                  ; CS:B609  80650403
loc_B60D:
        ret                                     ; CS:B60D  C3
        mov cx, [di+4]                          ; CS:B60E  8B4D04
        mov bp, 1A2h                            ; CS:B611  BDA201
        shl cx, 1                               ; CS:B614  D1E1
        add bp, cx                              ; CS:B616  03E9
        mov cx, [ds:bp+0]                       ; CS:B618  3E8B4E00
        cmp byte ptr [si+0Ch], 0                ; CS:B61C  807C0C00
        jnz loc_B625                            ; CS:B620  7503
        add cx, 3                               ; CS:B622  83C103
loc_B625:
        cmp word ptr [di+4], 0                  ; CS:B625  837D0400
        jnz loc_B637                            ; CS:B629  750C
        cmp byte ptr [si+13h], 0                ; CS:B62B  807C1300
        jz loc_B63E                             ; CS:B62F  740D
        cmp word ptr [di+0Ch], 1                ; CS:B631  837D0C01
        jnz loc_B63E                            ; CS:B635  7507
loc_B637:
        inc byte ptr [di+4]                     ; CS:B637  FE4504
        and byte ptr [di+4], 3                  ; CS:B63A  80650403
loc_B63E:
        ret                                     ; CS:B63E  C3
loc_B63F:
        mov ax, [di]                            ; CS:B63F  8B05
        mov bx, [di+2]                          ; CS:B641  8B5D02
        add ax, 16h                             ; CS:B644  051600
        cmp word ptr [di+0Ah], 0                ; CS:B647  837D0A00
        jz loc_B650                             ; CS:B64B  7403
        sub ax, 1Ch                             ; CS:B64D  2D1C00
loc_B650:
        add bx, 0Dh                             ; CS:B650  83C30D
        push cx                                 ; CS:B653  51
        mov cl, [si+13h]                        ; CS:B654  8A4C13
        xor ch, ch                              ; CS:B657  32ED
        sar cx, 1                               ; CS:B659  D1F9
        add cx, 2                               ; CS:B65B  83C102
        mov [g_barrier_step_budget], cx         ; CS:B65E  890EF001
        push si                                 ; CS:B662  56
        push di                                 ; CS:B663  57
        mov bp, 1                               ; CS:B664  BD0100
        call loc_DBC6                           ; CS:B667  E85C25
        pop di                                  ; CS:B66A  5F
        pop si                                  ; CS:B66B  5E
        pop cx                                  ; CS:B66C  59
        pop bx                                  ; CS:B66D  5B
        pop ax                                  ; CS:B66E  58
        ret                                     ; CS:B66F  C3
        cmp byte ptr [si+13h], 0                ; CS:B670  807C1300
        jz loc_B6CD                             ; CS:B674  7457
        dec word ptr [di+0Ch]                   ; CS:B676  FF4D0C
        jnz loc_B6CD                            ; CS:B679  7552
        cmp byte ptr [g_world_num], 4           ; CS:B67B  803E420004
        jnz loc_B685                            ; CS:B680  7503
        inc byte ptr [di+4]                     ; CS:B682  FE4504
loc_B685:
        push ax                                 ; CS:B685  50
        push bx                                 ; CS:B686  53
        mov cl, 10h                             ; CS:B687  B110
        sub cl, [si+13h]                        ; CS:B689  2A4C13
        xor ch, ch                              ; CS:B68C  32ED
        shl cx, 1                               ; CS:B68E  D1E1
        shl cx, 1                               ; CS:B690  D1E1
        mov [di+0Ch], cx                        ; CS:B692  894D0C
        cmp byte ptr [si+12h], 0                ; CS:B695  807C1200
        jnz loc_B63F                            ; CS:B699  75A4
        mov cl, [si+13h]                        ; CS:B69B  8A4C13
        xor ch, ch                              ; CS:B69E  32ED
        sar cx, 1                               ; CS:B6A0  D1F9
        sar cx, 1                               ; CS:B6A2  D1F9
        add cx, 4                               ; CS:B6A4  83C104
        cmp word ptr [di+0Ah], 0                ; CS:B6A7  837D0A00
        jnz loc_B6CE                            ; CS:B6AB  7521
        neg cx                                  ; CS:B6AD  F7D9
        mov [206h], cx                          ; CS:B6AF  890E0602
        mov ax, [di]                            ; CS:B6B3  8B05
        mov bx, [di+2]                          ; CS:B6B5  8B5D02
        add bx, 0Ch                             ; CS:B6B8  83C30C
        add ax, 0Ah                             ; CS:B6BB  050A00
        cmp byte ptr [g_world_num], 4           ; CS:B6BE  803E420004
        jnz loc_B6C8                            ; CS:B6C3  7503
        sub bx, 4                               ; CS:B6C5  83EB04
loc_B6C8:
        call 1FE7h                              ; CS:B6C8  E81C69
        pop bx                                  ; CS:B6CB  5B
        pop ax                                  ; CS:B6CC  58
loc_B6CD:
        ret                                     ; CS:B6CD  C3
loc_B6CE:
        mov [206h], cx                          ; CS:B6CE  890E0602
        mov ax, [di]                            ; CS:B6D2  8B05
        mov bx, [di+2]                          ; CS:B6D4  8B5D02
        cmp byte ptr [g_world_num], 4           ; CS:B6D7  803E420004
        jnz loc_B6E4                            ; CS:B6DC  7506
        add ax, 4                               ; CS:B6DE  050400
        sub bx, 4                               ; CS:B6E1  83EB04
loc_B6E4:
        add ax, 0Eh                             ; CS:B6E4  050E00
        add bx, 0Ch                             ; CS:B6E7  83C30C
        call 2039h                              ; CS:B6EA  E84C69
        pop bx                                  ; CS:B6ED  5B
        pop ax                                  ; CS:B6EE  58
        ret                                     ; CS:B6EF  C3
        mov bp, 1D4h                            ; CS:B6F0  BDD401
        jmp short loc_B725                      ; CS:B6F3  EB30
        mov bp, 1C2h                            ; CS:B6F5  BDC201
        jmp short loc_B725                      ; CS:B6F8  EB2B
        mov bp, 1D4h                            ; CS:B6FA  BDD401
        jmp short loc_B725                      ; CS:B6FD  EB26
        mov bp, 1E6h                            ; CS:B6FF  BDE601
        jmp short loc_B725                      ; CS:B702  EB21
        mov bp, 1C2h                            ; CS:B704  BDC201
        jmp short loc_B725                      ; CS:B707  EB1C
        mov bp, 1C2h                            ; CS:B709  BDC201
        jmp short loc_B725                      ; CS:B70C  EB17
        mov bp, 1CEh                            ; CS:B70E  BDCE01
        jmp short loc_B725                      ; CS:B711  EB12
        mov bp, 1C2h                            ; CS:B713  BDC201
        jmp short loc_B725                      ; CS:B716  EB0D
        mov bp, 1CEh                            ; CS:B718  BDCE01
        jmp short loc_B725                      ; CS:B71B  EB08
        mov bp, 1D4h                            ; CS:B71D  BDD401
        jmp short loc_B725                      ; CS:B720  EB03
        mov bp, 1F2h                            ; CS:B722  BDF201
loc_B725:
        push si                                 ; CS:B725  56
        mov cx, [di+4]                          ; CS:B726  8B4D04
        cmp cx, 7                               ; CS:B729  83F907
        jng loc_B736                            ; CS:B72C  7E08
        dec byte ptr [di+4]                     ; CS:B72E  FE4D04
        mov cx, 8                               ; CS:B731  B90800
        jmp short loc_B796                      ; CS:B734  EB60
loc_B736:
        cmp byte ptr [g_tick_flip], 0           ; CS:B736  803E6C0300
        jz loc_B796                             ; CS:B73B  7459
        inc cx                                  ; CS:B73D  41
        and cx, 7                               ; CS:B73E  83E107
        mov [di+4], cx                          ; CS:B741  894D04
        cmp word ptr [di+0Ah], 0                ; CS:B744  837D0A00
        jnz loc_B773                            ; CS:B748  7529
        sub ax, 4                               ; CS:B74A  2D0400
        mov dx, ax                              ; CS:B74D  8BD0
        and dx, 1Fh                             ; CS:B74F  83E21F
        jnz loc_B796                            ; CS:B752  7542
        call loc_B8D0                           ; CS:B754  E87901
        cmp byte ptr [si-1], 1                  ; CS:B757  807CFF01
        jz loc_B76D                             ; CS:B75B  7410
        cmp byte ptr [si+7Fh], 1                ; CS:B75D  807C7F01
        jz loc_B76D                             ; CS:B761  740A
        cmp byte ptr [si+0FFh], 1               ; CS:B763  80BCFF0001
        jnz loc_B76D                            ; CS:B768  7503
        jmp loc_B7ED                            ; CS:B76A  E98000
loc_B76D:
        xor word ptr [di+0Ah], 1                ; CS:B76D  83750A01
        jmp short loc_B796                      ; CS:B771  EB23
loc_B773:
        add ax, 4                               ; CS:B773  050400
        mov dx, ax                              ; CS:B776  8BD0
        and dx, 1Fh                             ; CS:B778  83E21F
        jnz loc_B796                            ; CS:B77B  7519
        call loc_B8D0                           ; CS:B77D  E85001
        cmp byte ptr [si+1], 1                  ; CS:B780  807C0101
        jz loc_B76D                             ; CS:B784  74E7
        cmp byte ptr [si+81h], 1                ; CS:B786  80BC810001
        jz loc_B76D                             ; CS:B78B  74E0
        cmp byte ptr [si+101h], 1               ; CS:B78D  80BC010101
        jnz loc_B76D                            ; CS:B792  75D9
        jmp short loc_B7A7                      ; CS:B794  EB11
loc_B796:
        pop si                                  ; CS:B796  5E
        mov dx, [di+0Ah]                        ; CS:B797  8B550A
        add cx, dx                              ; CS:B79A  03CA
        shl dx, 1                               ; CS:B79C  D1E2
        shl dx, 1                               ; CS:B79E  D1E2
        shl dx, 1                               ; CS:B7A0  D1E2
        add cx, dx                              ; CS:B7A2  03CA
        add cx, bp                              ; CS:B7A4  03CD
        ret                                     ; CS:B7A6  C3
loc_B7A7:
        pop si                                  ; CS:B7A7  5E
        push si                                 ; CS:B7A8  56
        cmp byte ptr [si+12h], 0                ; CS:B7A9  807C1200
        jz loc_B796                             ; CS:B7AD  74E7
        push di                                 ; CS:B7AF  57
        push ax                                 ; CS:B7B0  50
        push bx                                 ; CS:B7B1  53
        mov ax, [g_hero_x]                      ; CS:B7B2  A17A01
        mov bx, [g_hero_y]                      ; CS:B7B5  8B1E7C01
        and ax, 0FFE0h                          ; CS:B7B9  25E0FF
        and bx, 0FFF0h                          ; CS:B7BC  83E3F0
        add bx, 10h                             ; CS:B7BF  83C310
        call 37B3h                              ; CS:B7C2  E8EE7F
        pop bx                                  ; CS:B7C5  5B
        pop ax                                  ; CS:B7C6  58
        dec si                                  ; CS:B7C7  4E
        cmp di, si                              ; CS:B7C8  3BFE
        pop di                                  ; CS:B7CA  5F
        jz loc_B7E7                             ; CS:B7CB  741A
loc_B7CD:
        dec si                                  ; CS:B7CD  4E
        cmp di, si                              ; CS:B7CE  3BFE
        jz loc_B7E7                             ; CS:B7D0  7415
        cmp byte ptr [si], 1                    ; CS:B7D2  803C01
        jz loc_B796                             ; CS:B7D5  74BF
        cmp byte ptr [si+80h], 1                ; CS:B7D7  80BC800001
        jz loc_B796                             ; CS:B7DC  74B8
        cmp byte ptr [si+100h], 1               ; CS:B7DE  80BC000101
        jz loc_B7CD                             ; CS:B7E3  74E8
        jmp short loc_B796                      ; CS:B7E5  EBAF
loc_B7E7:
        xor word ptr [di+0Ah], 1                ; CS:B7E7  83750A01
        jmp short loc_B796                      ; CS:B7EB  EBA9
loc_B7ED:
        pop si                                  ; CS:B7ED  5E
        push si                                 ; CS:B7EE  56
        cmp byte ptr [si+12h], 0                ; CS:B7EF  807C1200
        jz loc_B796                             ; CS:B7F3  74A1
        push di                                 ; CS:B7F5  57
        push ax                                 ; CS:B7F6  50
        push bx                                 ; CS:B7F7  53
        mov ax, [g_hero_x]                      ; CS:B7F8  A17A01
        mov bx, [g_hero_y]                      ; CS:B7FB  8B1E7C01
        and ax, 0FFE0h                          ; CS:B7FF  25E0FF
        and bx, 0FFF0h                          ; CS:B802  83E3F0
        add bx, 10h                             ; CS:B805  83C310
        call 37B3h                              ; CS:B808  E8A87F
        pop bx                                  ; CS:B80B  5B
        pop ax                                  ; CS:B80C  58
        dec si                                  ; CS:B80D  4E
        cmp di, si                              ; CS:B80E  3BFE
        pop di                                  ; CS:B810  5F
        jz loc_B7E7                             ; CS:B811  74D4
loc_B813:
        inc si                                  ; CS:B813  46
        cmp di, si                              ; CS:B814  3BFE
        jz loc_B7E7                             ; CS:B816  74CF
        cmp byte ptr [si], 1                    ; CS:B818  803C01
        jnz loc_B820                            ; CS:B81B  7503
        jmp loc_B796                            ; CS:B81D  E976FF
loc_B820:
        cmp byte ptr [si+80h], 1                ; CS:B820  80BC800001
        jnz loc_B82A                            ; CS:B825  7503
        jmp loc_B796                            ; CS:B827  E96CFF
loc_B82A:
        cmp byte ptr [si+100h], 1               ; CS:B82A  80BC000101
        jz loc_B834                             ; CS:B82F  7403
        jmp loc_B796                            ; CS:B831  E962FF
loc_B834:
        jmp short loc_B813                      ; CS:B834  EBDD
        xor word ptr [di+0Ah], 1                ; CS:B836  83750A01
        jmp loc_B796                            ; CS:B83A  E959FF
        mov cx, [di+4]                          ; CS:B83D  8B4D04
        cmp word ptr [g_invuln_timer], 0        ; CS:B840  833EFA0200
        jz loc_B84C                             ; CS:B845  7405
        add cx, 1E6h                            ; CS:B847  81C1E601
        ret                                     ; CS:B84B  C3
loc_B84C:
        push si                                 ; CS:B84C  56
        cmp word ptr [di+0Ah], 0                ; CS:B84D  837D0A00
        jnz loc_B893                            ; CS:B851  7540
        dec cx                                  ; CS:B853  49
        jns loc_B88A                            ; CS:B854  7934
        mov dx, ax                              ; CS:B856  8BD0
        and dx, 1Fh                             ; CS:B858  83E21F
        jz loc_B865                             ; CS:B85B  7408
        mov cx, 9                               ; CS:B85D  B90900
        sub ax, 10h                             ; CS:B860  2D1000
        jmp short loc_B88A                      ; CS:B863  EB25
loc_B865:
        call loc_B8D0                           ; CS:B865  E86800
        cmp byte ptr [si-1], 1                  ; CS:B868  807CFF01
        jz loc_B87B                             ; CS:B86C  740D
        cmp byte ptr [si+7Fh], 1                ; CS:B86E  807C7F01
        jz loc_B87B                             ; CS:B872  7407
        cmp byte ptr [si+0FFh], 1               ; CS:B874  80BCFF0001
        jz loc_B884                             ; CS:B879  7409
loc_B87B:
        xor word ptr [di+0Ah], 1                ; CS:B87B  83750A01
        mov cx, 1                               ; CS:B87F  B90100
        jmp short loc_B88A                      ; CS:B882  EB06
loc_B884:
        mov cx, 9                               ; CS:B884  B90900
        sub ax, 10h                             ; CS:B887  2D1000
loc_B88A:
        pop si                                  ; CS:B88A  5E
        mov [di+4], cx                          ; CS:B88B  894D04
        add cx, 1E6h                            ; CS:B88E  81C1E601
        ret                                     ; CS:B892  C3
loc_B893:
        inc cx                                  ; CS:B893  41
        cmp cx, 0Ah                             ; CS:B894  83F90A
        jl loc_B8C7                             ; CS:B897  7C2E
        mov dx, ax                              ; CS:B899  8BD0
        and dx, 1Fh                             ; CS:B89B  83E21F
        jz loc_B8A7                             ; CS:B89E  7407
        sub cx, cx                              ; CS:B8A0  2BC9
        add ax, 10h                             ; CS:B8A2  051000
        jmp short loc_B8C7                      ; CS:B8A5  EB20
loc_B8A7:
        call loc_B8D0                           ; CS:B8A7  E82600
        cmp byte ptr [si+1], 1                  ; CS:B8AA  807C0101
        jz loc_B8BE                             ; CS:B8AE  740E
        cmp byte ptr [si+81h], 1                ; CS:B8B0  80BC810001
        jz loc_B8BE                             ; CS:B8B5  7407
        cmp byte ptr [si+101h], 1               ; CS:B8B7  80BC010101
        jz loc_B8C2                             ; CS:B8BC  7404
loc_B8BE:
        xor word ptr [di+0Ah], 1                ; CS:B8BE  83750A01
loc_B8C2:
        sub cx, cx                              ; CS:B8C2  2BC9
        add ax, 10h                             ; CS:B8C4  051000
loc_B8C7:
        pop si                                  ; CS:B8C7  5E
        mov [di+4], cx                          ; CS:B8C8  894D04
        add cx, 1E6h                            ; CS:B8CB  81C1E601
        ret                                     ; CS:B8CF  C3
loc_B8D0:
        push ax                                 ; CS:B8D0  50
        push bx                                 ; CS:B8D1  53
        and ax, 0FFE0h                          ; CS:B8D2  25E0FF
        and bx, 0FFF0h                          ; CS:B8D5  83E3F0
        call 37CBh                              ; CS:B8D8  E8F07E
        pop bx                                  ; CS:B8DB  5B
        pop ax                                  ; CS:B8DC  58
        ret                                     ; CS:B8DD  C3
loc_B8DE:
        push ax                                 ; CS:B8DE  50
        push bx                                 ; CS:B8DF  53
        push bp                                 ; CS:B8E0  55
        add ax, [g_cam_x]                       ; CS:B8E1  03060A00
        add bx, [g_cam_y]                       ; CS:B8E5  031E0C00
        mov bp, [di+8]                          ; CS:B8E9  8B6D08
        push di                                 ; CS:B8EC  57
        push si                                 ; CS:B8ED  56
        call loc_A9E4                           ; CS:B8EE  E8F3F0
        pop si                                  ; CS:B8F1  5E
        pop di                                  ; CS:B8F2  5F
        mov [di+8], bp                          ; CS:B8F3  896D08
        cmp bp, 0                               ; CS:B8F6  83FD00
        js loc_B8FF                             ; CS:B8F9  7804
        pop bp                                  ; CS:B8FB  5D
        pop bx                                  ; CS:B8FC  5B
        pop ax                                  ; CS:B8FD  58
        ret                                     ; CS:B8FE  C3
loc_B8FF:
        pop bp                                  ; CS:B8FF  5D
        pop bx                                  ; CS:B900  5B
        pop ax                                  ; CS:B901  58
        mov word ptr [di+4], 0FFFFh             ; CS:B902  C74504FFFF
        ret                                     ; CS:B907  C3

; -----------------------------------------------------------------------------
; planeb_sel01_spawner  (CS:0xB908-0xBF5E)
; Plane-B selector 1: spawns from PALFILS +0x0000 (g_sel1_spawn_tbl, DS:0x9008)
; into runtime pool g_sel1_runtime_pool (DS:0xB6B8, 5 x 0x1CB).
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
planeb_sel01_spawner:
        mov word ptr [si], 0FFFFh               ; CS:B908  C704FFFF
        mov ax, [si+2]                          ; CS:B90C  8B4402
        mov di, 0B6B8h                          ; CS:B90F  BFB8B6
        mov si, 9008h                           ; CS:B912  BE0890
        mov cx, 5                               ; CS:B915  B90500
loc_B918:
        cmp word ptr [di+4], 0                  ; CS:B918  837D0400
        jz loc_B924                             ; CS:B91C  7406
        add di, 1Ch                             ; CS:B91E  83C71C
        loop loc_B918                           ; CS:B921  E2F5
        ret                                     ; CS:B923  C3
loc_B924:
        add di, 4                               ; CS:B924  83C704
        mov word ptr [di], 2                    ; CS:B927  C7050200
        add di, 2                               ; CS:B92B  83C702
        shl ax, 1                               ; CS:B92E  D1E0
        shl ax, 1                               ; CS:B930  D1E0
        shl ax, 1                               ; CS:B932  D1E0
        add si, ax                              ; CS:B934  03F0
        push ds                                 ; CS:B936  1E
        pop es                                  ; CS:B937  07
        movsw                                   ; CS:B938  A5
        lodsw                                   ; CS:B939  AD
        xchg al, ah                             ; CS:B93A  86C4
        stosw                                   ; CS:B93C  AB
        movsb                                   ; CS:B93D  A4
        lodsb                                   ; CS:B93E  AC
        mov bl, al                              ; CS:B93F  8AD8
        mov al, [si]                            ; CS:B941  8A04
        shr al, 1                               ; CS:B943  D0E8
        shr al, 1                               ; CS:B945  D0E8
        shr al, 1                               ; CS:B947  D0E8
        shr al, 1                               ; CS:B949  D0E8
        stosb                                   ; CS:B94B  AA
        lodsb                                   ; CS:B94C  AC
        and al, 0Fh                             ; CS:B94D  240F
        stosb                                   ; CS:B94F  AA
        mov al, bl                              ; CS:B950  8AC3
        cbw                                     ; CS:B952  98
        mov bp, [1FEh]                          ; CS:B953  8B2EFE01
        add bp, 2                               ; CS:B957  83C502
        shl ax, 1                               ; CS:B95A  D1E0
        shl ax, 1                               ; CS:B95C  D1E0
        add bp, ax                              ; CS:B95E  03E8
        shl ax, 1                               ; CS:B960  D1E0
        add bp, ax                              ; CS:B962  03E8
        mov ax, [ds:bp+0]                       ; CS:B964  3E8B4600
        add bp, 2                               ; CS:B968  83C502
        stosb                                   ; CS:B96B  AA
        push si                                 ; CS:B96C  56
        mov si, bp                              ; CS:B96D  8BF5
        mov cx, 4                               ; CS:B96F  B90400
        rep movsw                               ; CS:B972  F3A5
        pop si                                  ; CS:B974  5E
        movsb                                   ; CS:B975  A4
        ret                                     ; CS:B976  C3
loc_B977:
        pop di                                  ; CS:B977  5F
        pop si                                  ; CS:B978  5E
        add si, 1Ch                             ; CS:B979  83C61C
        add di, 0C8h                            ; CS:B97C  81C7C800
        dec byte ptr [3A9h]                     ; CS:B980  FE0EA903
        jnz loc_B992                            ; CS:B984  750C
        ret                                     ; CS:B986  C3
        mov si, 0B6B8h                          ; CS:B987  BEB8B6
        mov di, 0B744h                          ; CS:B98A  BF44B7
        mov byte ptr [3A9h], 5                  ; CS:B98D  C606A90305
loc_B992:
        push si                                 ; CS:B992  56
        push di                                 ; CS:B993  57
        test byte ptr [si+4], 2                 ; CS:B994  F6440402
        jz loc_B977                             ; CS:B998  74DD
        test byte ptr [si+4], 1                 ; CS:B99A  F6440401
        jz loc_B9A3                             ; CS:B99E  7403
        jmp loc_BA41                            ; CS:B9A0  E99E00
loc_B9A3:
        xor cx, cx                              ; CS:B9A3  33C9
        mov dx, cx                              ; CS:B9A5  8BD1
loc_B9A7:
        mov byte ptr [si+18h], 0                ; CS:B9A7  C6441800
        inc byte ptr [si+4]                     ; CS:B9AB  FE4404
        mov al, [si+7]                          ; CS:B9AE  8A4407
        cbw                                     ; CS:B9B1  98
        shl ax, 1                               ; CS:B9B2  D1E0
        shl ax, 1                               ; CS:B9B4  D1E0
        shl ax, 1                               ; CS:B9B6  D1E0
        mov bp, 500h                            ; CS:B9B8  BD0005
        add bp, ax                              ; CS:B9BB  03E8
        mov ax, [bp+6]                          ; CS:B9BD  8B4606
        mov bp, [bp+0]                          ; CS:B9C0  8B6E00
        add ax, bp                              ; CS:B9C3  03C5
        mov [si+2], ax                          ; CS:B9C5  894402
        mov ax, [bp+0]                          ; CS:B9C8  8B4600
        cmp ax, 4523h                           ; CS:B9CB  3D2345
        jnz loc_B9EA                            ; CS:B9CE  751A
        add bp, 2                               ; CS:B9D0  83C502
        mov ax, [bp+0]                          ; CS:B9D3  8B4600
        xchg al, ah                             ; CS:B9D6  86C4
        mov [di], ax                            ; CS:B9D8  8905
        mov ax, [bp+2]                          ; CS:B9DA  8B4602
        xchg al, ah                             ; CS:B9DD  86C4
        mov [di+2], ax                          ; CS:B9DF  894502
        add bp, 4                               ; CS:B9E2  83C504
        mov [di+8], bp                          ; CS:B9E5  896D08
        jmp short loc_BA04                      ; CS:B9E8  EB1A
loc_B9EA:
        xchg al, ah                             ; CS:B9EA  86C4
        add ax, [g_cam_x]                       ; CS:B9EC  03060A00
        mov [di], ax                            ; CS:B9F0  8905
        mov ax, [bp+2]                          ; CS:B9F2  8B4602
        xchg al, ah                             ; CS:B9F5  86C4
        add ax, [g_cam_y]                       ; CS:B9F7  03060C00
        mov [di+2], ax                          ; CS:B9FB  894502
        add bp, 4                               ; CS:B9FE  83C504
        mov [di+8], bp                          ; CS:BA01  896D08
loc_BA04:
        mov word ptr [di+4], 0                  ; CS:BA04  C745040000
        mov [di+6], cx                          ; CS:BA09  894D06
        mov word ptr [di+0Eh], 0                ; CS:BA0C  C7450E0000
        mov al, 10h                             ; CS:BA11  B010
        sub al, [si+0Ch]                        ; CS:BA13  2A440C
        cbw                                     ; CS:BA16  98
        shl ax, 1                               ; CS:BA17  D1E0
        mov [di+12h], ax                        ; CS:BA19  894512
        xor ah, ah                              ; CS:BA1C  32E4
        mov al, [si+0Ah]                        ; CS:BA1E  8A440A
        mov [di+0Ch], ax                        ; CS:BA21  89450C
        add cx, [si+8]                          ; CS:BA24  034C08
        add di, 14h                             ; CS:BA27  83C714
        inc dl                                  ; CS:BA2A  FEC2
        cmp dl, [si+6]                          ; CS:BA2C  3A5406
        jz loc_BA34                             ; CS:BA2F  7403
        jmp loc_B9A7                            ; CS:BA31  E973FF
loc_BA34:
        mov al, [si+6]                          ; CS:BA34  8A4406
        cbw                                     ; CS:BA37  98
        mov [si], ax                            ; CS:BA38  8904
        mov byte ptr [si+4], 3                  ; CS:BA3A  C6440403
        jmp loc_B977                            ; CS:BA3E  E936FF
loc_BA41:
        xor cx, cx                              ; CS:BA41  33C9
        mov dx, cx                              ; CS:BA43  8BD1
        mov byte ptr [si+1Ah], 0                ; CS:BA45  C6441A00
        mov byte ptr [si+1Bh], 0                ; CS:BA49  C6441B00
        mov al, [si+0Ch]                        ; CS:BA4D  8A440C
        cbw                                     ; CS:BA50  98
        mov [230h], ax                          ; CS:BA51  A33002
        mov al, [si+0Bh]                        ; CS:BA54  8A440B
        cbw                                     ; CS:BA57  98
        mov [232h], ax                          ; CS:BA58  A33202
loc_BA5B:
        cmp word ptr [di+0Ch], 0                ; CS:BA5B  837D0C00
        jnz loc_BA64                            ; CS:BA5F  7503
        jmp loc_BBBE                            ; CS:BA61  E95A01
loc_BA64:
        jns loc_BA69                            ; CS:BA64  7903
        jmp loc_BBD6                            ; CS:BA66  E96D01
loc_BA69:
        cmp word ptr [di+6], 0                  ; CS:BA69  837D0600
        jz loc_BA75                             ; CS:BA6D  7406
        dec word ptr [di+6]                     ; CS:BA6F  FF4D06
        jmp loc_BB6A                            ; CS:BA72  E9F500
loc_BA75:
        mov ax, [di]                            ; CS:BA75  8B05
        mov bx, [di+2]                          ; CS:BA77  8B5D02
        cmp word ptr [g_invuln_timer], 0        ; CS:BA7A  833EFA0200
        jnz loc_BAF7                            ; CS:BA7F  7576
        mov bp, [di+8]                          ; CS:BA81  8B6D08
        push dx                                 ; CS:BA84  52
        push cx                                 ; CS:BA85  51
        mov dl, [bp+0]                          ; CS:BA86  8A5600
        inc bp                                  ; CS:BA89  45
        cmp bp, [si+2]                          ; CS:BA8A  3B6C02
        jl loc_BAC4                             ; CS:BA8D  7C35
        mov cx, [di]                            ; CS:BA8F  8B0D
        sub cx, [g_cam_x]                       ; CS:BA91  2B0E0A00
        cmp cx, 0FFDCh                          ; CS:BA95  83F9DC
        jng loc_BAB5                            ; CS:BA98  7E1B
        cmp cx, 144h                            ; CS:BA9A  81F94401
        jnl loc_BAB5                            ; CS:BA9E  7D15
        mov cx, [di+2]                          ; CS:BAA0  8B4D02
        sub cx, [g_cam_y]                       ; CS:BAA3  2B0E0C00
        cmp cx, 0FFD8h                          ; CS:BAA7  83F9D8
        jng loc_BAB5                            ; CS:BAAA  7E09
        cmp cx, 0C4h                            ; CS:BAAC  81F9C400
        jnl loc_BAB5                            ; CS:BAB0  7D03
        dec bp                                  ; CS:BAB2  4D
        jmp short loc_BAC4                      ; CS:BAB3  EB0F
loc_BAB5:
        pop cx                                  ; CS:BAB5  59
        mov word ptr [di+0Ch], 0                ; CS:BAB6  C7450C0000
        mov word ptr [si+16h], 0FFFFh           ; CS:BABB  C74416FFFF
        pop dx                                  ; CS:BAC0  5A
        jmp loc_BBBE                            ; CS:BAC1  E9FA00
loc_BAC4:
        mov [200h], ax                          ; CS:BAC4  A30002
        mov [di+8], bp                          ; CS:BAC7  896D08
        push ax                                 ; CS:BACA  50
        mov al, dl                              ; CS:BACB  8AC2
        and al, 0Fh                             ; CS:BACD  240F
        shl al, 1                               ; CS:BACF  D0E0
        shl al, 1                               ; CS:BAD1  D0E0
        shl al, 1                               ; CS:BAD3  D0E0
        shl al, 1                               ; CS:BAD5  D0E0
        cbw                                     ; CS:BAD7  98
        sar ax, 1                               ; CS:BAD8  D1F8
        sar ax, 1                               ; CS:BADA  D1F8
        sar ax, 1                               ; CS:BADC  D1F8
        sar ax, 1                               ; CS:BADE  D1F8
        add bx, ax                              ; CS:BAE0  03D8
        and dl, 0F0h                            ; CS:BAE2  80E2F0
        mov al, dl                              ; CS:BAE5  8AC2
        cbw                                     ; CS:BAE7  98
        sar ax, 1                               ; CS:BAE8  D1F8
        sar ax, 1                               ; CS:BAEA  D1F8
        sar ax, 1                               ; CS:BAEC  D1F8
        sar ax, 1                               ; CS:BAEE  D1F8
        mov dx, ax                              ; CS:BAF0  8BD0
        pop ax                                  ; CS:BAF2  58
        add ax, dx                              ; CS:BAF3  03C2
        pop cx                                  ; CS:BAF5  59
        pop dx                                  ; CS:BAF6  5A
loc_BAF7:
        mov [di], ax                            ; CS:BAF7  8905
        mov [di+2], bx                          ; CS:BAF9  895D02
        sub ax, [g_cam_x]                       ; CS:BAFC  2B060A00
        sub bx, [g_cam_y]                       ; CS:BB00  2B1E0C00
        cmp byte ptr [343h], 0                  ; CS:BB04  803E430300
        js loc_BB2B                             ; CS:BB09  7820
        mov bp, [1D2h]                          ; CS:BB0B  8B2ED201
        mov [ds:bp+0], ax                       ; CS:BB0F  3E894600
        mov [ds:bp+2], bx                       ; CS:BB13  3E895E02
        mov ax, [di+0Ch]                        ; CS:BB17  8B450C
        mov [ds:bp+4], ax                       ; CS:BB1A  3E894604
        mov ax, [ds:bp+0]                       ; CS:BB1E  3E8B4600
        inc byte ptr [33Ch]                     ; CS:BB22  FE063C03
        add word ptr [1D2h], 6                  ; CS:BB26  8306D20106
loc_BB2B:
        mov bp, [si+0Eh]                        ; CS:BB2B  8B6C0E
        call bp                                 ; CS:BB2E  FFD5
        mov bp, [si+14h]                        ; CS:BB30  8B6C14
        call bp                                 ; CS:BB33  FFD5
        les bp, word ptr [si+10h]               ; CS:BB35  C46C10
        mov [1E2h], bp                          ; CS:BB38  892EE201
        mov word ptr [1E4h], es                 ; CS:BB3C  8C06E401
        call loc_BCCF                           ; CS:BB40  E88C01
        cmp word ptr [di+0Ch], 0                ; CS:BB43  837D0C00
        js loc_BBC1                             ; CS:BB47  7878
loc_BB49:
        push si                                 ; CS:BB49  56
        push di                                 ; CS:BB4A  57
        push cx                                 ; CS:BB4B  51
        push dx                                 ; CS:BB4C  52
        mov [g_blit_x], ax                      ; CS:BB4D  A30400
        mov [g_blit_y], bx                      ; CS:BB50  891E0600
        mov dl, [si+0Dh]                        ; CS:BB54  8A540D
        xor dh, dh                              ; CS:BB57  32F6
        shl dx, 1                               ; CS:BB59  D1E2
        mov bp, 0DF90h                          ; CS:BB5B  BD90DF
        add bp, dx                              ; CS:BB5E  03EA
        mov bp, [ds:bp+0]                       ; CS:BB60  3E8B6E00
        call bp                                 ; CS:BB64  FFD5
        pop dx                                  ; CS:BB66  5A
        pop cx                                  ; CS:BB67  59
        pop di                                  ; CS:BB68  5F
        pop si                                  ; CS:BB69  5E
loc_BB6A:
        inc dx                                  ; CS:BB6A  42
        add di, 14h                             ; CS:BB6B  83C714
        cmp dx, [si]                            ; CS:BB6E  3B14
        jnl loc_BB75                            ; CS:BB70  7D03
        jmp loc_BA5B                            ; CS:BB72  E9E6FE
loc_BB75:
        mov dx, [si]                            ; CS:BB75  8B14
        sub dl, [si+1Ah]                        ; CS:BB77  2A541A
        sub dl, [si+1Bh]                        ; CS:BB7A  2A541B
        cmp dl, cl                              ; CS:BB7D  3AD1
        jnz loc_BBB2                            ; CS:BB7F  7531
        cmp word ptr [si+18h], 0                ; CS:BB81  837C1800
        jnz loc_BBB2                            ; CS:BB85  752B
        mov ax, [202h]                          ; CS:BB87  A10202
        mov bx, [204h]                          ; CS:BB8A  8B1E0402
        add ax, [g_cam_x]                       ; CS:BB8E  03060A00
        add bx, [g_cam_y]                       ; CS:BB92  031E0C00
        add ax, 8                               ; CS:BB96  050800
        add bx, 8                               ; CS:BB99  83C308
        push cx                                 ; CS:BB9C  51
        mov cl, [si+16h]                        ; CS:BB9D  8A4C16
        xor ch, ch                              ; CS:BBA0  32ED
        cmp cl, 0FFh                            ; CS:BBA2  80F9FF
        jz loc_BBAC                             ; CS:BBA5  7405
        push si                                 ; CS:BBA7  56
        call item_popup_spawn                   ; CS:BBA8  E8B403
        pop si                                  ; CS:BBAB  5E
loc_BBAC:
        pop cx                                  ; CS:BBAC  59
        mov word ptr [si+18h], 1                ; CS:BBAD  C744180100
loc_BBB2:
        cmp cx, [si]                            ; CS:BBB2  3B0C
        jl loc_BBBB                             ; CS:BBB4  7C05
        mov word ptr [si+4], 0                  ; CS:BBB6  C744040000
loc_BBBB:
        jmp loc_B977                            ; CS:BBBB  E9B9FD
loc_BBBE:
        inc cx                                  ; CS:BBBE  41
        jmp short loc_BB6A                      ; CS:BBBF  EBA9
loc_BBC1:
        mov [202h], ax                          ; CS:BBC1  A30202
        mov [204h], bx                          ; CS:BBC4  891E0402
        inc byte ptr [si+1Ah]                   ; CS:BBC8  FE441A
        push dx                                 ; CS:BBCB  52
        mov dl, [si+0Ah]                        ; CS:BBCC  8A540A
        call loc_AF7D                           ; CS:BBCF  E8ABF3
        pop dx                                  ; CS:BBD2  5A
        jmp loc_BB49                            ; CS:BBD3  E973FF
loc_BBD6:
        inc byte ptr [si+1Bh]                   ; CS:BBD6  FE441B
        inc word ptr [di+0Eh]                   ; CS:BBD9  FF450E
        cmp byte ptr [di+0Eh], 11h              ; CS:BBDC  807D0E11
        jl loc_BBE9                             ; CS:BBE0  7C07
        mov word ptr [di+0Ch], 0                ; CS:BBE2  C7450C0000
        jmp short loc_BB6A                      ; CS:BBE7  EB81
loc_BBE9:
        mov ax, [di]                            ; CS:BBE9  8B05
        mov bx, [di+2]                          ; CS:BBEB  8B5D02
        push dx                                 ; CS:BBEE  52
        mov dx, [di+10h]                        ; CS:BBEF  8B5510
        push ax                                 ; CS:BBF2  50
        mov al, dl                              ; CS:BBF3  8AC2
        and al, 0Fh                             ; CS:BBF5  240F
        shl al, 1                               ; CS:BBF7  D0E0
        shl al, 1                               ; CS:BBF9  D0E0
        shl al, 1                               ; CS:BBFB  D0E0
        shl al, 1                               ; CS:BBFD  D0E0
        cbw                                     ; CS:BBFF  98
        sar ax, 1                               ; CS:BC00  D1F8
        sar ax, 1                               ; CS:BC02  D1F8
        sar ax, 1                               ; CS:BC04  D1F8
        sar ax, 1                               ; CS:BC06  D1F8
        add bx, ax                              ; CS:BC08  03D8
        and dl, 0F0h                            ; CS:BC0A  80E2F0
        mov al, dl                              ; CS:BC0D  8AC2
        cbw                                     ; CS:BC0F  98
        sar ax, 1                               ; CS:BC10  D1F8
        sar ax, 1                               ; CS:BC12  D1F8
        sar ax, 1                               ; CS:BC14  D1F8
        sar ax, 1                               ; CS:BC16  D1F8
        mov dx, ax                              ; CS:BC18  8BD0
        pop ax                                  ; CS:BC1A  58
        add ax, dx                              ; CS:BC1B  03C2
        pop dx                                  ; CS:BC1D  5A
        mov [di], ax                            ; CS:BC1E  8905
        mov [di+2], bx                          ; CS:BC20  895D02
        sub ax, [g_cam_x]                       ; CS:BC23  2B060A00
        sub bx, [g_cam_y]                       ; CS:BC27  2B1E0C00
        mov bp, [di+0Eh]                        ; CS:BC2B  8B6D0E
        add bp, 5Bh                             ; CS:BC2E  83C55B
        mov [g_blit_x], ax                      ; CS:BC31  A30400
        mov [g_blit_y], bx                      ; CS:BC34  891E0600
        mov [g_blit_sprite_id], bp              ; CS:BC38  892E0800
        push si                                 ; CS:BC3C  56
        push di                                 ; CS:BC3D  57
        push cx                                 ; CS:BC3E  51
        push dx                                 ; CS:BC3F  52
        call gfx_thunk_blit_spr1                ; CS:BC40  E82679
        pop dx                                  ; CS:BC43  5A
        pop cx                                  ; CS:BC44  59
        pop di                                  ; CS:BC45  5F
        pop si                                  ; CS:BC46  5E
        jmp loc_BB6A                            ; CS:BC47  E920FF
loc_BC4A:
        ret                                     ; CS:BC4A  C3
        cmp word ptr [230h], 0                  ; CS:BC4B  833E300200
        jz loc_BC4A                             ; CS:BC50  74F8
        dec word ptr [di+12h]                   ; CS:BC52  FF4D12
        jnz loc_BC4A                            ; CS:BC55  75F3
        push si                                 ; CS:BC57  56
        push di                                 ; CS:BC58  57
        push ax                                 ; CS:BC59  50
        push bx                                 ; CS:BC5A  53
        push cx                                 ; CS:BC5B  51
        push dx                                 ; CS:BC5C  52
        cmp word ptr [232h], 0                  ; CS:BC5D  833E320200
        jz loc_BC92                             ; CS:BC62  742E
        mov ax, 10h                             ; CS:BC64  B81000
        sub ax, [230h]                          ; CS:BC67  2B063002
        add al, al                              ; CS:BC6B  02C0
        mov [di+12h], ax                        ; CS:BC6D  894512
        mov ax, [di]                            ; CS:BC70  8B05
        mov bx, [di+2]                          ; CS:BC72  8B5D02
        add ax, 10h                             ; CS:BC75  051000
        add bx, 10h                             ; CS:BC78  83C310
        mov dx, [230h]                          ; CS:BC7B  8B163002
        sar dl, 1                               ; CS:BC7F  D0FA
        add dl, 4                               ; CS:BC81  80C204
        mov [g_barrier_step_budget], dx         ; CS:BC84  8916F001
        call loc_DBC6                           ; CS:BC88  E83B1F
loc_BC8B:
        pop dx                                  ; CS:BC8B  5A
        pop cx                                  ; CS:BC8C  59
        pop bx                                  ; CS:BC8D  5B
        pop ax                                  ; CS:BC8E  58
        pop di                                  ; CS:BC8F  5F
        pop si                                  ; CS:BC90  5E
        ret                                     ; CS:BC91  C3
loc_BC92:
        mov ax, 10h                             ; CS:BC92  B81000
        sub ax, [230h]                          ; CS:BC95  2B063002
        add ax, ax                              ; CS:BC99  03C0
        mov [di+12h], ax                        ; CS:BC9B  894512
        mov ax, [di]                            ; CS:BC9E  8B05
        mov bx, [di+2]                          ; CS:BCA0  8B5D02
        add bx, 0Ch                             ; CS:BCA3  83C30C
        mov dx, [230h]                          ; CS:BCA6  8B163002
        sar dl, 1                               ; CS:BCAA  D0FA
        add dl, 4                               ; CS:BCAC  80C204
        cmp ax, [200h]                          ; CS:BCAF  3B060002
        jnl loc_BCC3                            ; CS:BCB3  7D0E
        add ax, 8                               ; CS:BCB5  050800
        neg dx                                  ; CS:BCB8  F7DA
        mov [206h], dx                          ; CS:BCBA  89160602
        call 1FE7h                              ; CS:BCBE  E82663
        jmp short loc_BC8B                      ; CS:BCC1  EBC8
loc_BCC3:
        add ax, 18h                             ; CS:BCC3  051800
        mov [206h], dx                          ; CS:BCC6  89160602
        call 2039h                              ; CS:BCCA  E86C63
        jmp short loc_BC8B                      ; CS:BCCD  EBBC
loc_BCCF:
        push ax                                 ; CS:BCCF  50
        push bx                                 ; CS:BCD0  53
        push cx                                 ; CS:BCD1  51
        push si                                 ; CS:BCD2  56
        push di                                 ; CS:BCD3  57
        add ax, [g_cam_x]                       ; CS:BCD4  03060A00
        add bx, [g_cam_y]                       ; CS:BCD8  031E0C00
        mov bp, [di+0Ch]                        ; CS:BCDC  8B6D0C
        mov byte ptr [35Eh], 0FFh               ; CS:BCDF  C6065E03FF
        call loc_A9E4                           ; CS:BCE4  E8FDEC
        mov byte ptr [35Eh], 0                  ; CS:BCE7  C6065E0300
        mov [di+0Ch], bp                        ; CS:BCEC  896D0C
        or bp, bp                               ; CS:BCEF  0BED
        js loc_BCF9                             ; CS:BCF1  7806
        pop di                                  ; CS:BCF3  5F
loc_BCF4:
        pop si                                  ; CS:BCF4  5E
        pop cx                                  ; CS:BCF5  59
        pop bx                                  ; CS:BCF6  5B
        pop ax                                  ; CS:BCF7  58
        ret                                     ; CS:BCF8  C3
loc_BCF9:
        pop di                                  ; CS:BCF9  5F
        mov word ptr [di+0Eh], 0FFFFh           ; CS:BCFA  C7450EFFFF
        mov bp, [di+8]                          ; CS:BCFF  8B6D08
        mov al, [bp-1]                          ; CS:BD02  8A46FF
        cbw                                     ; CS:BD05  98
        mov [di+10h], ax                        ; CS:BD06  894510
        jmp short loc_BCF4                      ; CS:BD09  EBE9
        cmp word ptr [230h], 0                  ; CS:BD0B  833E300200
        jz loc_BD37                             ; CS:BD10  7425
        dec word ptr [di+12h]                   ; CS:BD12  FF4D12
        jns loc_BD37                            ; CS:BD15  7920
        cmp word ptr [di+0Eh], 3                ; CS:BD17  837D0E03
        jnz loc_BD37                            ; CS:BD1B  751A
        cmp byte ptr [g_tick_toggle], 0         ; CS:BD1D  803E6D0300
        jnz loc_BD37                            ; CS:BD22  7513
        push dx                                 ; CS:BD24  52
        mov dx, 10h                             ; CS:BD25  BA1000
        sub dx, [230h]                          ; CS:BD28  2B163002
        shl dx, 1                               ; CS:BD2C  D1E2
        shl dx, 1                               ; CS:BD2E  D1E2
        mov [di+12h], dx                        ; CS:BD30  895512
        inc word ptr [di+0Eh]                   ; CS:BD33  FF450E
        pop dx                                  ; CS:BD36  5A
loc_BD37:
        ret                                     ; CS:BD37  C3
        cmp byte ptr [g_tick_toggle], 0         ; CS:BD38  803E6D0300
        jnz loc_BD65                            ; CS:BD3D  7526
        cmp word ptr [di+0Eh], 3                ; CS:BD3F  837D0E03
        jng loc_BD5E                            ; CS:BD43  7E19
        inc word ptr [di+0Eh]                   ; CS:BD45  FF450E
        cmp word ptr [di+0Eh], 9                ; CS:BD48  837D0E09
        jnz loc_BD51                            ; CS:BD4C  7503
        call 8B0Eh                              ; CS:BD4E  E8BDCD
loc_BD51:
        cmp word ptr [di+0Eh], 0Ch              ; CS:BD51  837D0E0C
        jl loc_BD65                             ; CS:BD55  7C0E
        mov word ptr [di+0Eh], 0                ; CS:BD57  C7450E0000
        jmp short loc_BD65                      ; CS:BD5C  EB07
loc_BD5E:
        inc word ptr [di+0Eh]                   ; CS:BD5E  FF450E
        and word ptr [di+0Eh], 3                ; CS:BD61  83650E03
loc_BD65:
        mov bp, [di+0Eh]                        ; CS:BD65  8B6D0E
        add bp, 213h                            ; CS:BD68  81C51302
        mov [g_blit_sprite_id], bp              ; CS:BD6C  892E0800
        ret                                     ; CS:BD70  C3
        cmp word ptr [230h], 0                  ; CS:BD71  833E300200
        jz loc_BD9E                             ; CS:BD76  7426
        dec word ptr [di+12h]                   ; CS:BD78  FF4D12
        jns loc_BD9E                            ; CS:BD7B  7921
        mov bp, [di+0Eh]                        ; CS:BD7D  8B6D0E
        and bp, 7                               ; CS:BD80  83E507
        cmp bp, 3                               ; CS:BD83  83FD03
        jnz loc_BD9E                            ; CS:BD86  7516
        cmp byte ptr [g_tick_flip], 0           ; CS:BD88  803E6C0300
        jz loc_BD9E                             ; CS:BD8D  740F
        mov bp, 10h                             ; CS:BD8F  BD1000
        sub bp, [230h]                          ; CS:BD92  2B2E3002
        shl bp, 1                               ; CS:BD96  D1E5
        mov [di+12h], bp                        ; CS:BD98  896D12
        inc word ptr [di+0Eh]                   ; CS:BD9B  FF450E
loc_BD9E:
        ret                                     ; CS:BD9E  C3
loc_BD9F:
        push ax                                 ; CS:BD9F  50
        push bx                                 ; CS:BDA0  53
        push cx                                 ; CS:BDA1  51
        push dx                                 ; CS:BDA2  52
        push si                                 ; CS:BDA3  56
        push di                                 ; CS:BDA4  57
        mov ax, [di]                            ; CS:BDA5  8B05
        mov bx, [di+2]                          ; CS:BDA7  8B5D02
        add bx, 9                               ; CS:BDAA  83C309
        mov cx, [230h]                          ; CS:BDAD  8B0E3002
        sar cx, 1                               ; CS:BDB1  D1F9
        add cx, 4                               ; CS:BDB3  83C104
        test byte ptr [di+0Eh], 8               ; CS:BDB6  F6450E08
        jnz loc_BDCF                            ; CS:BDBA  7513
        sub ax, 0Ch                             ; CS:BDBC  2D0C00
        neg cx                                  ; CS:BDBF  F7D9
        mov [206h], cx                          ; CS:BDC1  890E0602
        call 1FE7h                              ; CS:BDC5  E81F62
loc_BDC8:
        pop di                                  ; CS:BDC8  5F
        pop si                                  ; CS:BDC9  5E
        pop dx                                  ; CS:BDCA  5A
        pop cx                                  ; CS:BDCB  59
        pop bx                                  ; CS:BDCC  5B
        pop ax                                  ; CS:BDCD  58
        ret                                     ; CS:BDCE  C3
loc_BDCF:
        add ax, 1Bh                             ; CS:BDCF  051B00
        mov [206h], cx                          ; CS:BDD2  890E0602
        call 2039h                              ; CS:BDD6  E86062
        jmp short loc_BDC8                      ; CS:BDD9  EBED
        mov bp, [di+0Eh]                        ; CS:BDDB  8B6D0E
        test bp, 4                              ; CS:BDDE  F7C50400
        jz loc_BE1E                             ; CS:BDE2  743A
        and bp, 7                               ; CS:BDE4  83E507
        cmp byte ptr [g_tick_flip], 0           ; CS:BDE7  803E6C0300
        jz loc_BE02                             ; CS:BDEC  7414
        inc bp                                  ; CS:BDEE  45
        cmp bp, 6                               ; CS:BDEF  83FD06
        jnz loc_BDF7                            ; CS:BDF2  7503
        call loc_BD9F                           ; CS:BDF4  E8A8FF
loc_BDF7:
        cmp bp, 8                               ; CS:BDF7  83FD08
        jl loc_BE02                             ; CS:BDFA  7C06
        and word ptr [di+0Eh], 8                ; CS:BDFC  83650E08
        jmp short loc_BE23                      ; CS:BE00  EB21
loc_BE02:
        and word ptr [di+0Eh], 8                ; CS:BE02  83650E08
        or [di+0Eh], bp                         ; CS:BE06  096D0E
        sub bp, 4                               ; CS:BE09  83ED04
        test byte ptr [di+0Eh], 8               ; CS:BE0C  F6450E08
        jz loc_BE15                             ; CS:BE10  7403
        add bp, 4                               ; CS:BE12  83C504
loc_BE15:
        add bp, 200h                            ; CS:BE15  81C50002
        mov [g_blit_sprite_id], bp              ; CS:BE19  892E0800
        ret                                     ; CS:BE1D  C3
loc_BE1E:
        push cx                                 ; CS:BE1E  51
        call loc_BE99                           ; CS:BE1F  E87700
        pop cx                                  ; CS:BE22  59
loc_BE23:
        mov bp, [di+0Eh]                        ; CS:BE23  8B6D0E
        push dx                                 ; CS:BE26  52
        mov dx, bp                              ; CS:BE27  8BD5
        and bp, 3                               ; CS:BE29  83E503
        and dx, 8                               ; CS:BE2C  83E208
        shr dx, 1                               ; CS:BE2F  D1EA
        add bp, dx                              ; CS:BE31  03EA
        add bp, 1F8h                            ; CS:BE33  81C5F801
        pop dx                                  ; CS:BE37  5A
        mov [g_blit_sprite_id], bp              ; CS:BE38  892E0800
        ret                                     ; CS:BE3C  C3
loc_BE3D:
        push cx                                 ; CS:BE3D  51
        call loc_BE99                           ; CS:BE3E  E85800
        pop cx                                  ; CS:BE41  59
        mov bp, [di+0Eh]                        ; CS:BE42  8B6D0E
        push bp                                 ; CS:BE45  55
        and bp, 7                               ; CS:BE46  83E507
        add bp, cx                              ; CS:BE49  03E9
        pop cx                                  ; CS:BE4B  59
        and cx, 8                               ; CS:BE4C  83E108
        jz loc_BE54                             ; CS:BE4F  7403
        add bp, 4                               ; CS:BE51  83C504
loc_BE54:
        mov [g_blit_sprite_id], bp              ; CS:BE54  892E0800
        pop cx                                  ; CS:BE58  59
        ret                                     ; CS:BE59  C3
        push cx                                 ; CS:BE5A  51
        mov cx, 20Bh                            ; CS:BE5B  B90B02
        jmp short loc_BE3D                      ; CS:BE5E  EBDD
        push cx                                 ; CS:BE60  51
        mov cx, 1F8h                            ; CS:BE61  B9F801
        jmp short loc_BE3D                      ; CS:BE64  EBD7
        mov cx, 200h                            ; CS:BE66  B90002
        jmp short loc_BE3D                      ; CS:BE69  EBD2
        push si                                 ; CS:BE6B  56
        mov si, 0DF68h                          ; CS:BE6C  BE68DF
        jmp short loc_BE78                      ; CS:BE6F  EB07
        push si                                 ; CS:BE71  56
        mov si, 0DF70h                          ; CS:BE72  BE70DF
        jmp short loc_BE78                      ; CS:BE75  EB01
        nop                                     ; CS:BE77  90
loc_BE78:
        push cx                                 ; CS:BE78  51
        call loc_BE99                           ; CS:BE79  E81D00
        mov bp, [di+0Eh]                        ; CS:BE7C  8B6D0E
        mov cx, bp                              ; CS:BE7F  8BCD
        and cx, 3                               ; CS:BE81  83E103
        shl cx, 1                               ; CS:BE84  D1E1
        add si, cx                              ; CS:BE86  03F1
        mov cx, [si]                            ; CS:BE88  8B0C
        and bp, 8                               ; CS:BE8A  83E508
        jz loc_BE92                             ; CS:BE8D  7403
        add cx, 3                               ; CS:BE8F  83C103
loc_BE92:
        mov [g_blit_sprite_id], cx              ; CS:BE92  890E0800
        pop cx                                  ; CS:BE96  59
        pop si                                  ; CS:BE97  5E
        ret                                     ; CS:BE98  C3
loc_BE99:
        cmp byte ptr [g_tick_flip], 0           ; CS:BE99  803E6C0300
        jz loc_BED2                             ; CS:BE9E  7432
        mov bp, [di+0Eh]                        ; CS:BEA0  8B6D0E
        mov cx, bp                              ; CS:BEA3  8BCD
        and bp, 8                               ; CS:BEA5  83E508
        inc cx                                  ; CS:BEA8  41
        and cx, 3                               ; CS:BEA9  83E103
        or cx, bp                               ; CS:BEAC  0BCD
        mov [di+0Eh], cx                        ; CS:BEAE  894D0E
        mov cx, [di]                            ; CS:BEB1  8B0D
        cmp cx, [200h]                          ; CS:BEB3  3B0E0002
        jz loc_BED2                             ; CS:BEB7  7419
        jg loc_BEC7                             ; CS:BEB9  7F0C
        inc cx                                  ; CS:BEBB  41
        cmp cx, [200h]                          ; CS:BEBC  3B0E0002
        jg loc_BED2                             ; CS:BEC0  7F10
        and byte ptr [di+0Eh], 0F7h             ; CS:BEC2  80650EF7
        ret                                     ; CS:BEC6  C3
loc_BEC7:
        dec cx                                  ; CS:BEC7  49
        cmp cx, [200h]                          ; CS:BEC8  3B0E0002
        jng loc_BED2                            ; CS:BECC  7E04
        or byte ptr [di+0Eh], 8                 ; CS:BECE  804D0E08
loc_BED2:
        ret                                     ; CS:BED2  C3
        cmp byte ptr [g_tick_flip], 0           ; CS:BED3  803E6C0300
        jz loc_BEE8                             ; CS:BED8  740E
        inc word ptr [di+0Eh]                   ; CS:BEDA  FF450E
        cmp byte ptr [di+0Eh], 6                ; CS:BEDD  807D0E06
        jl loc_BEE8                             ; CS:BEE1  7C05
        mov word ptr [di+0Eh], 0                ; CS:BEE3  C7450E0000
loc_BEE8:
        mov bp, [di+0Eh]                        ; CS:BEE8  8B6D0E
        add bp, 204h                            ; CS:BEEB  81C50402
        mov [g_blit_sprite_id], bp              ; CS:BEEF  892E0800
        ret                                     ; CS:BEF3  C3
        cmp byte ptr [g_tick_flip], 0           ; CS:BEF4  803E6C0300
        jz loc_BF09                             ; CS:BEF9  740E
        inc word ptr [di+0Eh]                   ; CS:BEFB  FF450E
        cmp byte ptr [di+0Eh], 6                ; CS:BEFE  807D0E06
        jl loc_BF09                             ; CS:BF02  7C05
        mov word ptr [di+0Eh], 0                ; CS:BF04  C7450E0000
loc_BF09:
        mov bp, [di+0Eh]                        ; CS:BF09  8B6D0E
        add bp, 1E6h                            ; CS:BF0C  81C5E601
        mov [g_blit_sprite_id], bp              ; CS:BF10  892E0800
        ret                                     ; CS:BF14  C3
        cmp byte ptr [g_tick_flip], 0           ; CS:BF15  803E6C0300
        jz loc_BF2A                             ; CS:BF1A  740E
        inc word ptr [di+0Eh]                   ; CS:BF1C  FF450E
        cmp byte ptr [di+0Eh], 8                ; CS:BF1F  807D0E08
        jl loc_BF2A                             ; CS:BF23  7C05
        mov word ptr [di+0Eh], 0                ; CS:BF25  C7450E0000
loc_BF2A:
        mov bp, [di+0Eh]                        ; CS:BF2A  8B6D0E
        add bp, 1F0h                            ; CS:BF2D  81C5F001
        mov [g_blit_sprite_id], bp              ; CS:BF31  892E0800
        ret                                     ; CS:BF35  C3
        cmp byte ptr [g_tick_flip], 0           ; CS:BF36  803E6C0300
        jz loc_BF4B                             ; CS:BF3B  740E
        inc word ptr [di+0Eh]                   ; CS:BF3D  FF450E
        cmp byte ptr [di+0Eh], 7                ; CS:BF40  807D0E07
        jl loc_BF4B                             ; CS:BF44  7C05
        mov word ptr [di+0Eh], 0                ; CS:BF46  C7450E0000
loc_BF4B:
        mov bp, [di+0Eh]                        ; CS:BF4B  8B6D0E
        add bp, 20Ch                            ; CS:BF4E  81C50C02
        mov [g_blit_sprite_id], bp              ; CS:BF52  892E0800
        ret                                     ; CS:BF56  C3
        ret                                     ; CS:BF57  C3
        ret                                     ; CS:BF58  C3
loc_BF59:
        and bx, 0FFF0h                          ; CS:BF59  83E3F0
        jmp loc_C041                            ; CS:BF5C  E9E200

; -----------------------------------------------------------------------------
; item_popup_spawn  (CS:0xBF5F-0xC49B)
; Single-slot floating item-icon popup spawner (id 0x3D respawns a spike).
; Ref: docs/destructible-and-hazards.md, docs/player-state-machine.md [PROVEN]
; -----------------------------------------------------------------------------
item_popup_spawn:
        cmp cx, 3Dh                             ; CS:BF5F  83F93D
        jz loc_BF59                             ; CS:BF62  74F5
        cmp word ptr [1A0h], 0                  ; CS:BF64  833EA00100
        js loc_BF6E                             ; CS:BF69  7803
        jmp loc_C041                            ; CS:BF6B  E9D300
loc_BF6E:
        mov [226h], ax                          ; CS:BF6E  A32602
        mov [228h], bx                          ; CS:BF71  891E2802
        mov word ptr [22Ah], 0FFFAh             ; CS:BF75  C7062A02FAFF
        mov [1A0h], cx                          ; CS:BF7B  890EA001
loc_BF7F:
        ret                                     ; CS:BF7F  C3
        cmp word ptr [1A0h], 0                  ; CS:BF80  833EA00100
        js loc_BF7F                             ; CS:BF85  78F8
        mov ax, [226h]                          ; CS:BF87  A12602
        mov bx, [228h]                          ; CS:BF8A  8B1E2802
        add bx, [22Ah]                          ; CS:BF8E  031E2A02
        mov cx, [1A0h]                          ; CS:BF92  8B0EA001
        cmp cx, 0Bh                             ; CS:BF96  83F90B
        jl loc_C004                             ; CS:BF99  7C69
        sub cx, 0Bh                             ; CS:BF9B  83E90B
        mov si, 2A4Eh                           ; CS:BF9E  BE4E2A
        shl cx, 1                               ; CS:BFA1  D1E1
        add si, cx                              ; CS:BFA3  03F1
        shl cx, 1                               ; CS:BFA5  D1E1
        shl cx, 1                               ; CS:BFA7  D1E1
        add si, cx                              ; CS:BFA9  03F1
        mov cx, [si]                            ; CS:BFAB  8B0C
        mov [228h], bx                          ; CS:BFAD  891E2802
        sub ax, [g_cam_x]                       ; CS:BFB1  2B060A00
        sub bx, [g_cam_y]                       ; CS:BFB5  2B1E0C00
        cmp cx, 117h                            ; CS:BFB9  81F91701
        jz loc_BFF1                             ; CS:BFBD  7432
        cmp cx, 118h                            ; CS:BFBF  81F91801
        jz loc_BFF1                             ; CS:BFC3  742C
        mov [g_blit_x], ax                      ; CS:BFC5  A30400
        mov [g_blit_y], bx                      ; CS:BFC8  891E0600
        mov [g_blit_sprite_id], cx              ; CS:BFCC  890E0800
        call gfx_thunk_blit_spr2                ; CS:BFD0  E89B75
loc_BFD3:
        inc word ptr [22Ah]                     ; CS:BFD3  FF062A02
        cmp word ptr [22Ah], 5                  ; CS:BFD7  833E2A0205
        jl loc_BF7F                             ; CS:BFDC  7CA1
        mov ax, [226h]                          ; CS:BFDE  A12602
        mov bx, [228h]                          ; CS:BFE1  8B1E2802
        mov cx, [1A0h]                          ; CS:BFE5  8B0EA001
        mov word ptr [1A0h], 0FFFFh             ; CS:BFE9  C706A001FFFF
        jmp short loc_C041                      ; CS:BFEF  EB50
loc_BFF1:
        sub bx, 8                               ; CS:BFF1  83EB08
        mov [g_blit_x], ax                      ; CS:BFF4  A30400
        mov [g_blit_y], bx                      ; CS:BFF7  891E0600
        mov [g_blit_sprite_id], cx              ; CS:BFFB  890E0800
        call gfx_thunk_blit_spr1                ; CS:BFFF  E86775
        jmp short loc_BFD3                      ; CS:C002  EBCF
loc_C004:
        add cx, 12Eh                            ; CS:C004  81C12E01
        mov [228h], bx                          ; CS:C008  891E2802
        sub ax, [g_cam_x]                       ; CS:C00C  2B060A00
        sub bx, [g_cam_y]                       ; CS:C010  2B1E0C00
        mov [g_blit_x], ax                      ; CS:C014  A30400
        mov [g_blit_y], bx                      ; CS:C017  891E0600
        mov [g_blit_sprite_id], cx              ; CS:C01B  890E0800
        call gfx_thunk_blit_spr2                ; CS:C01F  E84C75
        inc word ptr [22Ah]                     ; CS:C022  FF062A02
        cmp word ptr [22Ah], 4                  ; CS:C026  833E2A0204
        jnl loc_C030                            ; CS:C02B  7D03
        jmp loc_BF7F                            ; CS:C02D  E94FFF
loc_C030:
        mov ax, [226h]                          ; CS:C030  A12602
        mov bx, [228h]                          ; CS:C033  8B1E2802
        mov cx, [1A0h]                          ; CS:C037  8B0EA001
        mov word ptr [1A0h], 0FFFFh             ; CS:C03B  C706A001FFFF
loc_C041:
        push cx                                 ; CS:C041  51
        call obj_alloc_slot                     ; CS:C042  E89278
        pop cx                                  ; CS:C045  59
        jns loc_C04B                            ; CS:C046  7903
        jmp loc_BF7F                            ; CS:C048  E934FF
loc_C04B:
        mov [ds:bp+0], ax                       ; CS:C04B  3E894600
        add bp, 2                               ; CS:C04F  83C502
        mov [ds:bp+0], bx                       ; CS:C052  3E895E00
        add bp, 2                               ; CS:C056  83C502
        cmp cx, 0Bh                             ; CS:C059  83F90B
        jl loc_C075                             ; CS:C05C  7C17
        sub cx, 0Bh                             ; CS:C05E  83E90B
        mov [ds:bp+0], cx                       ; CS:C061  3E894E00
        mov word ptr [ds:bp+2], 1               ; CS:C065  3EC746020100
        mov bp, 438h                            ; CS:C06B  BD3804
        add bp, dx                              ; CS:C06E  03EA
        mov byte ptr [bp+0], 0FFh               ; CS:C070  C64600FF
        ret                                     ; CS:C074  C3
loc_C075:
        add cx, 0C0h                            ; CS:C075  81C1C000
        mov [ds:bp+0], cx                       ; CS:C079  3E894E00
        mov word ptr [ds:bp+2], 1               ; CS:C07D  3EC746020100
        mov bp, 438h                            ; CS:C083  BD3804
        add bp, dx                              ; CS:C086  03EA
        mov byte ptr [bp+0], 0FFh               ; CS:C088  C64600FF
        ret                                     ; CS:C08C  C3
loc_C08D:
        ret                                     ; CS:C08D  C3
        cmp word ptr [g_tele_alt_flag], 0       ; CS:C08E  833E680100
        js loc_C08D                             ; CS:C093  78F8
        push word ptr [304h]                    ; CS:C095  FF360403
        cmp byte ptr [33Dh], 0                  ; CS:C099  803E3D0300
        jns loc_C0A3                            ; CS:C09E  7903
        jmp loc_C163                            ; CS:C0A0  E9C000
loc_C0A3:
        call hunter_select_target               ; CS:C0A3  E890DD
        or dx, dx                               ; CS:C0A6  0BD2
        jns loc_C0B1                            ; CS:C0A8  7907
        mov bx, [g_hero_y]                      ; CS:C0AA  8B1E7C01
        sub bx, 24h                             ; CS:C0AE  83EB24
loc_C0B1:
        mov ax, [g_hero_x]                      ; CS:C0B1  A17A01
loc_C0B4:
        mov cx, [300h]                          ; CS:C0B4  8B0E0003
        mov [306h], cx                          ; CS:C0B8  890E0603
        call loc_C17D                           ; CS:C0BC  E8BE00
        mov ax, [g_tele_alt_x]                  ; CS:C0BF  A16A01
        mov bx, [g_tele_alt_y]                  ; CS:C0C2  8B1E6C01
        sub ax, [g_cam_x]                       ; CS:C0C6  2B060A00
        sub bx, [g_cam_y]                       ; CS:C0CA  2B1E0C00
        mov cx, 185h                            ; CS:C0CE  B98501
        mov si, 0D7AEh                          ; CS:C0D1  BEAED7
        add si, [302h]                          ; CS:C0D4  03360203
        add cx, [si]                            ; CS:C0D8  030C
        mov dx, [g_hero_x]                      ; CS:C0DA  8B167A01
        sub dx, [g_cam_x]                       ; CS:C0DE  2B160A00
        sub dx, 8                               ; CS:C0E2  83EA08
        cmp ax, dx                              ; CS:C0E5  3BC2
        jl loc_C113                             ; CS:C0E7  7C2A
        add dx, 10h                             ; CS:C0E9  83C210
        cmp ax, dx                              ; CS:C0EC  3BC2
        jg loc_C113                             ; CS:C0EE  7F23
        mov si, 0D7CAh                          ; CS:C0F0  BECAD7
        mov dl, [g_hero_state]                  ; CS:C0F3  8A167703
        sub dh, dh                              ; CS:C0F7  2AF6
        add si, dx                              ; CS:C0F9  03F2
        cmp byte ptr [si], 0                    ; CS:C0FB  803C00
        jnz loc_C10A                            ; CS:C0FE  750A
        mov dx, [306h]                          ; CS:C100  8B160603
        mov [300h], dx                          ; CS:C104  89160003
        jmp short loc_C113                      ; CS:C108  EB09
loc_C10A:
        mov dl, [si]                            ; CS:C10A  8A14
        xchg ax, dx                             ; CS:C10C  92
        cbw                                     ; CS:C10D  98
        xchg ax, dx                             ; CS:C10E  92
        mov [300h], dx                          ; CS:C10F  89160003
loc_C113:
        cmp word ptr [300h], 0                  ; CS:C113  833E000300
        js loc_C11D                             ; CS:C118  7803
        add cx, 4                               ; CS:C11A  83C104
loc_C11D:
        mov [308h], ax                          ; CS:C11D  A30803
        mov [30Ah], bx                          ; CS:C120  891E0A03
        mov [30Ch], cx                          ; CS:C124  890E0C03
        cmp byte ptr [g_tick_flip], 0           ; CS:C128  803E6C0300
        jz loc_C141                             ; CS:C12D  7412
        add word ptr [302h], 2                  ; CS:C12F  8306020302
        cmp word ptr [302h], 0Ch                ; CS:C134  833E02030C
        jl loc_C141                             ; CS:C139  7C06
        mov word ptr [302h], 0                  ; CS:C13B  C70602030000
loc_C141:
        call loc_C2B6                           ; CS:C141  E87201
        pop word ptr [304h]                     ; CS:C144  8F060403
        ret                                     ; CS:C148  C3
        mov ax, [30Ch]                          ; CS:C149  A10C03
        or ax, ax                               ; CS:C14C  0BC0
        js loc_C162                             ; CS:C14E  7812
        mov [g_blit_sprite_id], ax              ; CS:C150  A30800
        mov ax, [308h]                          ; CS:C153  A10803
        mov [g_blit_x], ax                      ; CS:C156  A30400
        mov ax, [30Ah]                          ; CS:C159  A10A03
        mov [g_blit_y], ax                      ; CS:C15C  A30600
        call gfx_thunk_blit_spr1                ; CS:C15F  E80774
loc_C162:
        ret                                     ; CS:C162  C3
loc_C163:
        call hunter_select_target               ; CS:C163  E8D0DC
        or dx, dx                               ; CS:C166  0BD2
        js loc_C16D                             ; CS:C168  7803
        jmp loc_C0B4                            ; CS:C16A  E947FF
loc_C16D:
        mov bx, [g_hero_y]                      ; CS:C16D  8B1E7C01
        sub bx, 24h                             ; CS:C171  83EB24
        mov word ptr [304h], 0                  ; CS:C174  C70604030000
        jmp loc_C0B1                            ; CS:C17A  E934FF
loc_C17D:
        mov cx, [g_tele_alt_x]                  ; CS:C17D  8B0E6A01
        mov dx, [g_tele_alt_y]                  ; CS:C181  8B166C01
        cmp cx, ax                              ; CS:C185  3BC8
        jl loc_C1E7                             ; CS:C187  7C5E
        jg loc_C1BE                             ; CS:C189  7F33
        call 3836h                              ; CS:C18B  E8A876
        test al, 1                              ; CS:C18E  A801
        jz loc_C1BE                             ; CS:C190  742C
        jmp short loc_C1E7                      ; CS:C192  EB53
loc_C194:
        cmp dx, bx                              ; CS:C194  3BD3
        jnl loc_C19B                            ; CS:C196  7D03
        jmp loc_C269                            ; CS:C198  E9CE00
loc_C19B:
        jng loc_C1A0                            ; CS:C19B  7E03
        jmp loc_C245                            ; CS:C19D  E9A500
loc_C1A0:
        call 3836h                              ; CS:C1A0  E89376
        test al, 1                              ; CS:C1A3  A801
        jnz loc_C1AA                            ; CS:C1A5  7503
        jmp loc_C245                            ; CS:C1A7  E99B00
loc_C1AA:
        jmp loc_C269                            ; CS:C1AA  E9BC00
loc_C1AD:
        add cx, [2FCh]                          ; CS:C1AD  030EFC02
        add dx, [2FEh]                          ; CS:C1B1  0316FE02
        mov [g_tele_alt_x], cx                  ; CS:C1B5  890E6A01
        mov [g_tele_alt_y], dx                  ; CS:C1B9  89166C01
        ret                                     ; CS:C1BD  C3
loc_C1BE:
        push ax                                 ; CS:C1BE  50
        push bx                                 ; CS:C1BF  53
        mov bx, [2FCh]                          ; CS:C1C0  8B1EFC02
        mov ax, [304h]                          ; CS:C1C4  A10403
        shl ax, 1                               ; CS:C1C7  D1E0
        add ax, 3                               ; CS:C1C9  050300
        neg ax                                  ; CS:C1CC  F7D8
        cmp bx, ax                              ; CS:C1CE  3BD8
        jz loc_C1D9                             ; CS:C1D0  7407
        dec bx                                  ; CS:C1D2  4B
        cmp bx, ax                              ; CS:C1D3  3BD8
        jnl loc_C1D9                            ; CS:C1D5  7D02
        mov bx, ax                              ; CS:C1D7  8BD8
loc_C1D9:
        mov [2FCh], bx                          ; CS:C1D9  891EFC02
        mov word ptr [300h], 0FFFFh             ; CS:C1DD  C7060003FFFF
        pop bx                                  ; CS:C1E3  5B
        pop ax                                  ; CS:C1E4  58
        jmp short loc_C194                      ; CS:C1E5  EBAD
loc_C1E7:
        push ax                                 ; CS:C1E7  50
        push bx                                 ; CS:C1E8  53
        mov bx, [2FCh]                          ; CS:C1E9  8B1EFC02
        mov ax, [304h]                          ; CS:C1ED  A10403
        shl ax, 1                               ; CS:C1F0  D1E0
        add ax, 3                               ; CS:C1F2  050300
        cmp bx, ax                              ; CS:C1F5  3BD8
        jz loc_C200                             ; CS:C1F7  7407
        inc bx                                  ; CS:C1F9  43
        cmp bx, ax                              ; CS:C1FA  3BD8
        jng loc_C200                            ; CS:C1FC  7E02
        mov bx, ax                              ; CS:C1FE  8BD8
loc_C200:
        mov [2FCh], bx                          ; CS:C200  891EFC02
        mov word ptr [300h], 1                  ; CS:C204  C70600030100
        pop bx                                  ; CS:C20A  5B
        pop ax                                  ; CS:C20B  58
        jmp short loc_C194                      ; CS:C20C  EB86
        push ax                                 ; CS:C20E  50
        push bx                                 ; CS:C20F  53
        mov ax, [304h]                          ; CS:C210  A10403
        shl ax, 1                               ; CS:C213  D1E0
        add ax, 3                               ; CS:C215  050300
        mov bx, [2FCh]                          ; CS:C218  8B1EFC02
        or bx, bx                               ; CS:C21C  0BDB
        jz loc_C23C                             ; CS:C21E  741C
        jns loc_C230                            ; CS:C220  790E
        mov word ptr [300h], 1                  ; CS:C222  C70600030100
        add bx, ax                              ; CS:C228  03D8
        js loc_C23C                             ; CS:C22A  7810
        sub bx, bx                              ; CS:C22C  2BDB
        jmp short loc_C23C                      ; CS:C22E  EB0C
loc_C230:
        mov word ptr [300h], 0FFFFh             ; CS:C230  C7060003FFFF
        sub bx, ax                              ; CS:C236  2BD8
        jns loc_C23C                            ; CS:C238  7902
        sub bx, bx                              ; CS:C23A  2BDB
loc_C23C:
        mov [2FCh], bx                          ; CS:C23C  891EFC02
        pop bx                                  ; CS:C240  5B
        pop ax                                  ; CS:C241  58
        jmp loc_C194                            ; CS:C242  E94FFF
loc_C245:
        push ax                                 ; CS:C245  50
        push bx                                 ; CS:C246  53
        mov bx, [2FEh]                          ; CS:C247  8B1EFE02
        mov ax, [304h]                          ; CS:C24B  A10403
        shl ax, 1                               ; CS:C24E  D1E0
        add ax, 2                               ; CS:C250  050200
        neg ax                                  ; CS:C253  F7D8
        cmp bx, ax                              ; CS:C255  3BD8
        jz loc_C260                             ; CS:C257  7407
        dec bx                                  ; CS:C259  4B
        cmp bx, ax                              ; CS:C25A  3BD8
        jnl loc_C260                            ; CS:C25C  7D02
        mov bx, ax                              ; CS:C25E  8BD8
loc_C260:
        mov [2FEh], bx                          ; CS:C260  891EFE02
        pop bx                                  ; CS:C264  5B
        pop ax                                  ; CS:C265  58
        jmp loc_C1AD                            ; CS:C266  E944FF
loc_C269:
        push ax                                 ; CS:C269  50
        push bx                                 ; CS:C26A  53
        mov bx, [2FEh]                          ; CS:C26B  8B1EFE02
        mov ax, [304h]                          ; CS:C26F  A10403
        shl ax, 1                               ; CS:C272  D1E0
        add ax, 2                               ; CS:C274  050200
        cmp bx, ax                              ; CS:C277  3BD8
        jz loc_C282                             ; CS:C279  7407
        inc bx                                  ; CS:C27B  43
        cmp bx, ax                              ; CS:C27C  3BD8
        jng loc_C282                            ; CS:C27E  7E02
        mov bx, ax                              ; CS:C280  8BD8
loc_C282:
        mov [2FEh], bx                          ; CS:C282  891EFE02
        pop bx                                  ; CS:C286  5B
        pop ax                                  ; CS:C287  58
        jmp loc_C1AD                            ; CS:C288  E922FF
        push ax                                 ; CS:C28B  50
        push bx                                 ; CS:C28C  53
        mov ax, [304h]                          ; CS:C28D  A10403
        shl ax, 1                               ; CS:C290  D1E0
        add ax, 2                               ; CS:C292  050200
        mov bx, [2FEh]                          ; CS:C295  8B1EFE02
        or bx, bx                               ; CS:C299  0BDB
        jz loc_C2AD                             ; CS:C29B  7410
        jns loc_C2A7                            ; CS:C29D  7908
        add bx, ax                              ; CS:C29F  03D8
        js loc_C2AD                             ; CS:C2A1  780A
        sub bx, bx                              ; CS:C2A3  2BDB
        jmp short loc_C2AD                      ; CS:C2A5  EB06
loc_C2A7:
        sub bx, ax                              ; CS:C2A7  2BD8
        jns loc_C2AD                            ; CS:C2A9  7902
        sub bx, bx                              ; CS:C2AB  2BDB
loc_C2AD:
        mov [2FEh], bx                          ; CS:C2AD  891EFE02
        pop bx                                  ; CS:C2B1  5B
        pop ax                                  ; CS:C2B2  58
        jmp loc_C1AD                            ; CS:C2B3  E9F7FE
loc_C2B6:
        mov ax, [g_tele_alt_x]                  ; CS:C2B6  A16A01
        mov bx, [g_tele_alt_y]                  ; CS:C2B9  8B1E6C01
        sub ax, [g_cam_x]                       ; CS:C2BD  2B060A00
        sub bx, [g_cam_y]                       ; CS:C2C1  2B1E0C00
        mov di, 16CAh                           ; CS:C2C5  BFCA16
        sar ax, 1                               ; CS:C2C8  D1F8
        sar ax, 1                               ; CS:C2CA  D1F8
        sar ax, 1                               ; CS:C2CC  D1F8
        add di, ax                              ; CS:C2CE  03F8
        and bx, 0FFF8h                          ; CS:C2D0  83E3F8
        shl bx, 1                               ; CS:C2D3  D1E3
        add di, bx                              ; CS:C2D5  03FB
        shl bx, 1                               ; CS:C2D7  D1E3
        add di, bx                              ; CS:C2D9  03FB
        cmp di, 1696h                           ; CS:C2DB  81FF9616
        jl loc_C2F5                             ; CS:C2DF  7C14
        cmp di, 1C42h                           ; CS:C2E1  81FF421C
        jnl loc_C2F5                            ; CS:C2E5  7D0E
        mov al, 0FFh                            ; CS:C2E7  B0FF
        mov [di+31h], al                        ; CS:C2E9  884531
        mov [di+32h], al                        ; CS:C2EC  884532
        mov [di+61h], al                        ; CS:C2EF  884561
        mov [di+62h], al                        ; CS:C2F2  884562
loc_C2F5:
        ret                                     ; CS:C2F5  C3
        cmp word ptr [g_tele_alt_flag], 0       ; CS:C2F6  833E680100
        js loc_C308                             ; CS:C2FB  780B
        add word ptr [g_tele_alt_flag], 3E8h    ; CS:C2FD  81066801E803
        inc word ptr [210h]                     ; CS:C303  FF061002
        ret                                     ; CS:C307  C3
loc_C308:
        mov ax, [g_hero_x]                      ; CS:C308  A17A01
        mov bx, [g_hero_y]                      ; CS:C30B  8B1E7C01
        sub bx, 0A0h                            ; CS:C30F  81EBA000
        mov [g_tele_alt_x], ax                  ; CS:C313  A36A01
        mov [g_tele_alt_y], bx                  ; CS:C316  891E6C01
        sub ax, [g_cam_x]                       ; CS:C31A  2B060A00
        sub bx, [g_cam_y]                       ; CS:C31E  2B1E0C00
        mov [308h], ax                          ; CS:C322  A30803
        mov [30Ah], bx                          ; CS:C325  891E0A03
        mov word ptr [30Ch], 185h               ; CS:C329  C7060C038501
        mov word ptr [2FCh], 0                  ; CS:C32F  C706FC020000
        mov word ptr [2FEh], 0                  ; CS:C335  C706FE020000
        mov word ptr [300h], 1                  ; CS:C33B  C70600030100
        mov word ptr [302h], 0                  ; CS:C341  C70602030000
        mov word ptr [g_tele_alt_flag], 3E8h    ; CS:C347  C7066801E803
        mov word ptr [210h], 4                  ; CS:C34D  C70610020400
        mov word ptr [304h], 0                  ; CS:C353  C70604030000
        mov byte ptr [343h], 0                  ; CS:C359  C606430300
        cmp word ptr [g_tele_alt_flag], 0       ; CS:C35E  833E680100
        jns loc_C368                            ; CS:C363  7903
        jmp loc_C43F                            ; CS:C365  E9D700
loc_C368:
        mov si, 0E2B6h                          ; CS:C368  BEB6E2
        mov di, si                              ; CS:C36B  8BFE
        mov bp, di                              ; CS:C36D  8BEF
        sub ax, ax                              ; CS:C36F  2BC0
        cmp word ptr [0DD10h], 0                ; CS:C371  833E10DD00
        js loc_C379                             ; CS:C376  7801
        inc ax                                  ; CS:C378  40
loc_C379:
        cmp word ptr [0DDA2h], 0                ; CS:C379  833EA2DD00
        js loc_C381                             ; CS:C37E  7801
        inc ax                                  ; CS:C380  40
loc_C381:
        cmp word ptr [0DE34h], 0                ; CS:C381  833E34DE00
        js loc_C389                             ; CS:C386  7801
        inc ax                                  ; CS:C388  40
loc_C389:
        mov byte ptr [33Dh], 0FFh               ; CS:C389  C6063D03FF
        cmp ax, 2                               ; CS:C38E  3D0200
        jnl loc_C396                            ; CS:C391  7D03
        jmp loc_C43F                            ; CS:C393  E9A900
loc_C396:
        mov cl, 4                               ; CS:C396  B104
        mov ax, [0DD10h]                        ; CS:C398  A110DD
        or ax, ax                               ; CS:C39B  0BC0
        js loc_C3AC                             ; CS:C39D  780D
        shl ax, cl                              ; CS:C39F  D3E0
        add si, ax                              ; CS:C3A1  03F0
        shl ax, 1                               ; CS:C3A3  D1E0
        shl ax, 1                               ; CS:C3A5  D1E0
        add si, ax                              ; CS:C3A7  03F0
        mov ax, [si+6]                          ; CS:C3A9  8B4406
loc_C3AC:
        mov bx, [0DDA2h]                        ; CS:C3AC  8B1EA2DD
        or bx, bx                               ; CS:C3B0  0BDB
        js loc_C3C1                             ; CS:C3B2  780D
        shl bx, cl                              ; CS:C3B4  D3E3
        add di, bx                              ; CS:C3B6  03FB
        shl bx, 1                               ; CS:C3B8  D1E3
        shl bx, 1                               ; CS:C3BA  D1E3
        add di, bx                              ; CS:C3BC  03FB
        mov bx, [di+6]                          ; CS:C3BE  8B5D06
loc_C3C1:
        mov dx, [0DE34h]                        ; CS:C3C1  8B1634DE
        or dx, dx                               ; CS:C3C5  0BD2
        js loc_C3D7                             ; CS:C3C7  780E
        shl dx, cl                              ; CS:C3C9  D3E2
        add bp, dx                              ; CS:C3CB  03EA
        shl dx, 1                               ; CS:C3CD  D1E2
        shl dx, 1                               ; CS:C3CF  D1E2
        add bp, dx                              ; CS:C3D1  03EA
        mov dx, [ds:bp+6]                       ; CS:C3D3  3E8B5606
loc_C3D7:
        cmp word ptr [0DD10h], 2                ; CS:C3D7  833E10DD02
        jz loc_C3E1                             ; CS:C3DC  7403
        mov ax, 0FFFFh                          ; CS:C3DE  B8FFFF
loc_C3E1:
        cmp word ptr [0DDA2h], 2                ; CS:C3E1  833EA2DD02
        jz loc_C3EB                             ; CS:C3E6  7403
        mov bx, 0FFFFh                          ; CS:C3E8  BBFFFF
loc_C3EB:
        cmp word ptr [0DE34h], 2                ; CS:C3EB  833E34DE02
        jz loc_C3F5                             ; CS:C3F0  7403
        mov dx, 0FFFFh                          ; CS:C3F2  BAFFFF
loc_C3F5:
        or ax, ax                               ; CS:C3F5  0BC0
        js loc_C40D                             ; CS:C3F7  7814
        or bx, bx                               ; CS:C3F9  0BDB
        js loc_C401                             ; CS:C3FB  7804
        cmp ax, bx                              ; CS:C3FD  3BC3
        jg loc_C40D                             ; CS:C3FF  7F0C
loc_C401:
        or dx, dx                               ; CS:C401  0BD2
        js loc_C409                             ; CS:C403  7804
        cmp ax, dx                              ; CS:C405  3BC2
        jg loc_C40D                             ; CS:C407  7F04
loc_C409:
        sub cx, cx                              ; CS:C409  2BC9
        jmp short loc_C421                      ; CS:C40B  EB14
loc_C40D:
        or bx, bx                               ; CS:C40D  0BDB
        js loc_C41E                             ; CS:C40F  780D
        or dx, dx                               ; CS:C411  0BD2
        js loc_C419                             ; CS:C413  7804
        cmp dx, bx                              ; CS:C415  3BD3
        jl loc_C41E                             ; CS:C417  7C05
loc_C419:
        mov cx, 1                               ; CS:C419  B90100
        jmp short loc_C421                      ; CS:C41C  EB03
loc_C41E:
        mov cx, 2                               ; CS:C41E  B90200
loc_C421:
        push cx                                 ; CS:C421  51
        sub cl, cl                              ; CS:C422  2AC9
        rcl dl, 1                               ; CS:C424  D0D2
        rcl cl, 1                               ; CS:C426  D0D1
        rcl bl, 1                               ; CS:C428  D0D3
        rcl cl, 1                               ; CS:C42A  D0D1
        rcl al, 1                               ; CS:C42C  D0D0
        rcl cl, 1                               ; CS:C42E  D0D1
        mov al, cl                              ; CS:C430  8AC1
        pop cx                                  ; CS:C432  59
        mov bl, 1                               ; CS:C433  B301
        shl bl, cl                              ; CS:C435  D2E3
        test bl, al                             ; CS:C437  84C3
        jnz loc_C43F                            ; CS:C439  7504
        mov [33Dh], cl                          ; CS:C43B  880E3D03
loc_C43F:
        ret                                     ; CS:C43F  C3
loc_C440:
        cmp word ptr [g_tele_alt_flag], 0       ; CS:C440  833E680100
        jns loc_C470                            ; CS:C445  7929
        push ax                                 ; CS:C447  50
        push bx                                 ; CS:C448  53
        push cx                                 ; CS:C449  51
        push dx                                 ; CS:C44A  52
        push bp                                 ; CS:C44B  55
        push si                                 ; CS:C44C  56
        push di                                 ; CS:C44D  57
        push es                                 ; CS:C44E  06
        push ds                                 ; CS:C44F  1E
        mov ax, [g_tele_alt_x]                  ; CS:C450  A16A01
        mov bx, [g_tele_alt_y]                  ; CS:C453  8B1E6C01
        add ax, 4                               ; CS:C457  050400
        add bx, 4                               ; CS:C45A  83C304
        cmp byte ptr [g_new_game_flag], 0       ; CS:C45D  803E910300
        jnz loc_C467                            ; CS:C462  7503
        call starburst_potion_launch            ; CS:C464  E8FADF
loc_C467:
        pop ds                                  ; CS:C467  1F
        pop es                                  ; CS:C468  07
        pop di                                  ; CS:C469  5F
        pop si                                  ; CS:C46A  5E
        pop bp                                  ; CS:C46B  5D
        pop dx                                  ; CS:C46C  5A
        pop cx                                  ; CS:C46D  59
        pop bx                                  ; CS:C46E  5B
        pop ax                                  ; CS:C46F  58
loc_C470:
        mov word ptr [g_tele_alt_flag], 0FFFFh  ; CS:C470  C7066801FFFF
        mov byte ptr [33Dh], 0FFh               ; CS:C476  C6063D03FF
        mov word ptr [30Ch], 0FFFFh             ; CS:C47B  C7060C03FFFF
        mov ax, 8                               ; CS:C481  B80800
        cmp ax, [0DD10h]                        ; CS:C484  3B0610DD
        jz loc_C49B                             ; CS:C488  7411
        cmp ax, [0DDA2h]                        ; CS:C48A  3B06A2DD
        jz loc_C49B                             ; CS:C48E  740B
        cmp ax, [0DE34h]                        ; CS:C490  3B0634DE
        jz loc_C49B                             ; CS:C494  7405
        mov byte ptr [343h], 0FFh               ; CS:C496  C6064303FF
loc_C49B:
        ret                                     ; CS:C49B  C3

; -----------------------------------------------------------------------------
; planeb_sel11_guardian  (CS:0xC49C-0xC5E9)
; Sets g_guardian_gate = 1, patches smc_gate_AD88 -> RET, frees 15-slot pool
; (DS:0xD030), and jumps via SS:0x537A[world-1] to guardian_w{1..4}_init.
; Ref: docs/guardians.md [PROVEN]
; -----------------------------------------------------------------------------
planeb_sel11_guardian:
        mov word ptr [si], 0FFFFh               ; CS:C49C  C704FFFF
        mov byte ptr [g_cutscene_flag], 0FFh    ; CS:C4A0  C6067503FF
        mov byte ptr [g_guardian_gate], 1       ; CS:C4A5  C606340001
        mov byte ptr [cs:smc_gate_AD88], 0C3h   ; CS:C4AA  2EC60688ADC3  | SMC -> smc_gate_AD88
        call guardian_pool_free                 ; CS:C4B0  E85200
        mov al, [g_world_num]                   ; CS:C4B3  A04200
        dec al                                  ; CS:C4B6  FEC8
        cbw                                     ; CS:C4B8  98
        shl ax, 1                               ; CS:C4B9  D1E0
        mov si, 537Ah                           ; CS:C4BB  BE7A53
        add si, ax                              ; CS:C4BE  03F0
        mov si, [ss:si]                         ; CS:C4C0  368B34
        jmp si                                  ; CS:C4C3  FFE6
        ret                                     ; CS:C4C5  C3

guardian_w1_init:
        mov ax, 0D866h                          ; CS:C4C6  B866D8
        mov [g_loop_state_word], ax             ; CS:C4C9  A38402
        mov byte ptr [g_guardian_setup_flag], 1 ; CS:C4CC  C6065C0301
        mov ax, 0C4E9h                          ; CS:C4D1  B8E9C4
        mov [g_guardian_respawn_ptr], ax        ; CS:C4D4  A38802
        mov byte ptr [cs:smc_gate_DA62], 90h    ; CS:C4D7  2EC60662DA90  | SMC -> smc_gate_DA62
        mov word ptr [g_guardian_hp], 5DCh      ; CS:C4DD  C7068A02DC05
        mov ax, 0C4C5h                          ; CS:C4E3  B8C5C4
        mov [g_guardian_hook_ptr], ax           ; CS:C4E6  A38602
        mov word ptr [g_guardian_x], 0F20h      ; CS:C4E9  C7068C02200F
        mov word ptr [g_guardian_y], 230h       ; CS:C4EF  C7068E023002
        mov word ptr [g_guardian_frame], 0      ; CS:C4F5  C70690020000
        mov ax, 53C2h                           ; CS:C4FB  B8C253
        mov [g_guardian_script_ptr], ax         ; CS:C4FE  A39202
        call guardian_pool_free                 ; CS:C501  E80100
        ret                                     ; CS:C504  C3

guardian_pool_free:
        mov si, 0D030h                          ; CS:C505  BE30D0
        mov cx, 0Fh                             ; CS:C508  B90F00
loc_C50B:
        mov word ptr [si+6], 0FFFFh             ; CS:C50B  C74406FFFF
        add si, 0Ah                             ; CS:C510  83C60A
        loop loc_C50B                           ; CS:C513  E2F6
        ret                                     ; CS:C515  C3

guardian_w3_init:
        mov word ptr [g_loop_state_word], 0D53Bh ; CS:C516  C70684023BD5
        mov word ptr [g_guardian_respawn_ptr], 0C533h ; CS:C51C  C706880233C5
        mov byte ptr [g_guardian_setup_flag], 1 ; CS:C522  C6065C0301
        mov word ptr [g_guardian_hp], 8CAh      ; CS:C527  C7068A02CA08
        mov word ptr [g_guardian_hook_ptr], 0C4C5h ; CS:C52D  C7068602C5C4
        mov word ptr [g_guardian_x], 2C0h       ; CS:C533  C7068C02C002
        mov word ptr [g_guardian_y], 70h        ; CS:C539  C7068E027000
        mov word ptr [g_guardian_frame], 0      ; CS:C53F  C70690020000
        mov word ptr [g_guardian_script_ptr], 5468h ; CS:C545  C70692026854
        ret                                     ; CS:C54B  C3

guardian_w2_init:
        mov word ptr [g_loop_state_word], 0CD7Bh ; CS:C54C  C70684027BCD
        mov word ptr [g_guardian_respawn_ptr], 0C57Bh ; CS:C552  C70688027BC5
        mov byte ptr [g_guardian_setup_flag], 1 ; CS:C558  C6065C0301
        mov word ptr [2D4h], 7D0h               ; CS:C55D  C706D402D007
        mov word ptr [2D6h], 960h               ; CS:C563  C706D6026009
        mov word ptr [g_guardian_hp], 1130h     ; CS:C569  C7068A023011
        mov byte ptr [cs:smc_gate_D211], 90h    ; CS:C56F  2EC60611D290  | SMC -> smc_gate_D211
        mov word ptr [g_guardian_hook_ptr], 0C4C5h ; CS:C575  C7068602C5C4
        mov byte ptr [34Ch], 1                  ; CS:C57B  C6064C0301
        mov word ptr [g_guardian_x], 280h       ; CS:C580  C7068C028002
        mov word ptr [g_guardian_y], 370h       ; CS:C586  C7068E027003
        mov word ptr [2D8h], 0FFE4h             ; CS:C58C  C706D802E4FF
        mov word ptr [2DAh], 0FFE2h             ; CS:C592  C706DA02E2FF
        mov word ptr [2DCh], 0                  ; CS:C598  C706DC020000
        mov word ptr [2DEh], 0FFFFh             ; CS:C59E  C706DE02FFFF
        mov word ptr [2E0h], 100h               ; CS:C5A4  C706E0020001
        mov word ptr [2E4h], 150h               ; CS:C5AA  C706E4025001
        mov word ptr [2E2h], 130h               ; CS:C5B0  C706E2023001
        mov word ptr [2E6h], 18h                ; CS:C5B6  C706E6021800
        mov word ptr [2E8h], 18h                ; CS:C5BC  C706E8021800
        mov word ptr [2EAh], 18h                ; CS:C5C2  C706EA021800
        mov word ptr [2CEh], 280h               ; CS:C5C8  C706CE028002
        mov word ptr [2D0h], 370h               ; CS:C5CE  C706D0027003
        mov word ptr [2CAh], 0                  ; CS:C5D4  C706CA020000
        mov word ptr [2CCh], 0                  ; CS:C5DA  C706CC020000
        call guardian_pool_free                 ; CS:C5E0  E822FF
        mov word ptr [0D092h], 0                ; CS:C5E3  C70692D00000
        ret                                     ; CS:C5E9  C3

guardian_w4_init:
        mov word ptr [250h], 180h               ; CS:C5EA  C70650028001
        mov word ptr [g_loop_state_word], 0C978h ; CS:C5F0  C706840278C9
        mov word ptr [g_guardian_respawn_ptr], 0C624h ; CS:C5F6  C706880224C6
        mov byte ptr [g_guardian_setup_flag], 1 ; CS:C5FC  C6065C0301
        mov word ptr [g_guardian_hp], 1770h     ; CS:C601  C7068A027017
        mov word ptr [g_guardian_hook_ptr], 0CBC7h ; CS:C607  C7068602C7CB
        mov byte ptr [cs:smc_gate_CBC7], 90h    ; CS:C60D  2EC606C7CB90  | SMC -> smc_gate_CBC7
        mov byte ptr [cs:smc_gate_CC67], 0C3h   ; CS:C613  2EC60667CCC3  | SMC -> smc_gate_CC67
        sub al, al                              ; CS:C619  2AC0
        mov [3D8h], al                          ; CS:C61B  A2D803
        mov [362h], al                          ; CS:C61E  A26203
        mov [3D9h], al                          ; CS:C621  A2D903
        mov word ptr [0D034h], 0FFFFh           ; CS:C624  C70634D0FFFF
        mov word ptr [2E0h], 78h                ; CS:C62A  C706E0027800
        mov word ptr [30Eh], 2EEh               ; CS:C630  C7060E03EE02
        mov word ptr [310h], 4F20h              ; CS:C636  C7061003204F
        call loc_C94B                           ; CS:C63C  E80C03
        mov si, 0CF40h                          ; CS:C63F  BE40CF
        mov cx, 8                               ; CS:C642  B90800
        mov dx, 0AAh                            ; CS:C645  BAAA00
        call loc_C918                           ; CS:C648  E8CD02
        ret                                     ; CS:C64B  C3
loc_C64C:
        sub ax, ax                              ; CS:C64C  2BC0
        mov [g_rng_state_a], ax                 ; CS:C64E  A31E01
        mov [g_rng_state_b], ax                 ; CS:C651  A32001
        ret                                     ; CS:C654  C3
loc_C655:
        mov si, 0CF40h                          ; CS:C655  BE40CF
        mov cx, 8                               ; CS:C658  B90800
        mov byte ptr [3DAh], 0                  ; CS:C65B  C606DA0300
loc_C660:
        cmp word ptr [si+0Ah], 0FFFFh           ; CS:C660  837C0AFF
        jnz loc_C669                            ; CS:C664  7503
        jmp loc_C7B8                            ; CS:C666  E94F01
loc_C669:
        cmp word ptr [si+4], 0                  ; CS:C669  837C0400
        js loc_C672                             ; CS:C66D  7803
        jmp loc_C814                            ; CS:C66F  E9A201
loc_C672:
        cmp byte ptr [3DBh], 0                  ; CS:C672  803EDB0300
        jz loc_C67C                             ; CS:C677  7403
        jmp loc_C78D                            ; CS:C679  E91101
loc_C67C:
        cmp word ptr [30Eh], 0                  ; CS:C67C  833E0E0300
        jnz loc_C686                            ; CS:C681  7503
        jmp loc_C78D                            ; CS:C683  E90701
loc_C686:
        call loc_C828                           ; CS:C686  E89F01
        cmp cx, 7                               ; CS:C689  83F907
        jnz loc_C691                            ; CS:C68C  7503
        jmp loc_C870                            ; CS:C68E  E9DF01
loc_C691:
        mov word ptr [1E2h], 18h                ; CS:C691  C706E2011800
        mov word ptr [1E4h], 18h                ; CS:C697  C706E4011800
        mov bp, [30Eh]                          ; CS:C69D  8B2E0E03
        or bp, bp                               ; CS:C6A1  0BED
        jns loc_C6A8                            ; CS:C6A3  7903
        jmp loc_C78D                            ; CS:C6A5  E9E500
loc_C6A8:
        call loc_A9E4                           ; CS:C6A8  E839E3
        mov [30Eh], bp                          ; CS:C6AB  892E0E03
        or bp, bp                               ; CS:C6AF  0BED
        jns loc_C6B8                            ; CS:C6B1  7905
        mov byte ptr [3DBh], 1                  ; CS:C6B3  C606DB0301
loc_C6B8:
        mov [2F2h], ax                          ; CS:C6B8  A3F202
        mov [2F4h], bx                          ; CS:C6BB  891EF402
        sub ax, [g_cam_x]                       ; CS:C6BF  2B060A00
        sub bx, [g_cam_y]                       ; CS:C6C3  2B1E0C00
        push si                                 ; CS:C6C7  56
        push cx                                 ; CS:C6C8  51
        mov word ptr [g_blit_sprite_id], 1F2h   ; CS:C6C9  C7060800F201
        mov [g_blit_x], ax                      ; CS:C6CF  A30400
        mov [g_blit_y], bx                      ; CS:C6D2  891E0600
        cmp ax, 81h                             ; CS:C6D6  3D8100
        jg loc_C6E0                             ; CS:C6D9  7F05
        cmp bx, 41h                             ; CS:C6DB  83FB41
        jnl loc_C6E3                            ; CS:C6DE  7D03
loc_C6E0:
        call gfx_thunk_blit_spr2                ; CS:C6E0  E88B6E
loc_C6E3:
        pop cx                                  ; CS:C6E3  59
        pop si                                  ; CS:C6E4  5E
loc_C6E5:
        add si, 0Eh                             ; CS:C6E5  83C60E
        loop loc_C6EC                           ; CS:C6E8  E202
        jmp short loc_C6EF                      ; CS:C6EA  EB03
loc_C6EC:
        jmp loc_C660                            ; CS:C6EC  E971FF
loc_C6EF:
        cmp byte ptr [3DAh], 0F8h               ; CS:C6EF  803EDA03F8
        jnz loc_C6F9                            ; CS:C6F4  7503
        jmp loc_C776                            ; CS:C6F6  E97D00
loc_C6F9:
        cmp byte ptr [3DAh], 8                  ; CS:C6F9  803EDA0308
        jnz loc_C704                            ; CS:C6FE  7504
        call loc_C8F5                           ; CS:C700  E8F201
        ret                                     ; CS:C703  C3
loc_C704:
        cmp byte ptr [g_guardian_gate], 2       ; CS:C704  803E340002
        jz loc_C757                             ; CS:C709  744C
        cmp word ptr [2F0h], 0B0h               ; CS:C70B  813EF002B000
        jg loc_C757                             ; CS:C711  7F44
        mov word ptr [g_blit_sprite_id], 1D4h   ; CS:C713  C7060800D401
        mov bx, [250h]                          ; CS:C719  8B1E5002
        add bx, 3                               ; CS:C71D  83C303
        sub bx, [g_cam_y]                       ; CS:C720  2B1E0C00
        mov ax, 0BA0h                           ; CS:C724  B8A00B
        sub ax, [g_cam_x]                       ; CS:C727  2B060A00
        mov [g_blit_x], ax                      ; CS:C72B  A30400
        mov [g_blit_y], bx                      ; CS:C72E  891E0600
        call gfx_thunk_blit_spr1                ; CS:C732  E8346E
        mov word ptr [g_blit_sprite_id], 1D5h   ; CS:C735  C7060800D501
        mov bx, [250h]                          ; CS:C73B  8B1E5002
        add bx, 8                               ; CS:C73F  83C308
        sub bx, [g_cam_y]                       ; CS:C742  2B1E0C00
        mov ax, 0BC0h                           ; CS:C746  B8C00B
        sub ax, [g_cam_x]                       ; CS:C749  2B060A00
        mov [g_blit_x], ax                      ; CS:C74D  A30400
        mov [g_blit_y], bx                      ; CS:C750  891E0600
        call gfx_thunk_blit_spr1                ; CS:C754  E8126E
loc_C757:
        ret                                     ; CS:C757  C3
loc_C758:
        mov word ptr [g_guardian_x], 0BA0h      ; CS:C758  C7068C02A00B
        mov ax, [250h]                          ; CS:C75E  A15002
        mov [g_guardian_y], ax                  ; CS:C761  A38E02
        call guardian_w1_death                  ; CS:C764  E8BC11
        mov byte ptr [g_guardian_gate], 0       ; CS:C767  C606340000
        mov byte ptr [cs:smc_gate_CC67], 90h    ; CS:C76C  2EC60667CC90  | SMC -> smc_gate_CC67
        call loc_C64C                           ; CS:C772  E8D7FE
        ret                                     ; CS:C775  C3
loc_C776:
        sub word ptr [g_guardian_hp], 3E8h      ; CS:C776  812E8A02E803
        js loc_C758                             ; CS:C77C  78DA
        mov byte ptr [3DBh], 0                  ; CS:C77E  C606DB0300
        mov word ptr [30Eh], 3E8h               ; CS:C783  C7060E03E803
        call loc_C8F5                           ; CS:C789  E86901
        ret                                     ; CS:C78C  C3
loc_C78D:
        call 3836h                              ; CS:C78D  E8A670
        and ax, 0Fh                             ; CS:C790  250F00
        sub ax, 8                               ; CS:C793  2D0800
        mov [si+4], ax                          ; CS:C796  894404
        call 3836h                              ; CS:C799  E89A70
        and ax, 0Fh                             ; CS:C79C  250F00
        sub ax, 8                               ; CS:C79F  2D0800
        mov [si+6], ax                          ; CS:C7A2  894406
        mov word ptr [si+8], 0                  ; CS:C7A5  C744080000
        mov word ptr [si+0Ah], 0FFFFh           ; CS:C7AA  C7440AFFFF
        jmp short loc_C7B8                      ; CS:C7AF  EB07
loc_C7B1:
        dec byte ptr [3DAh]                     ; CS:C7B1  FE0EDA03
        jmp loc_C6E5                            ; CS:C7B5  E92DFF
loc_C7B8:
        cmp word ptr [si+8], 0                  ; CS:C7B8  837C0800
        js loc_C7B1                             ; CS:C7BC  78F3
        mov ax, [si]                            ; CS:C7BE  8B04
        mov bx, [si+2]                          ; CS:C7C0  8B5C02
        add ax, [si+4]                          ; CS:C7C3  034404
        add bx, [si+6]                          ; CS:C7C6  035C06
        mov [si], ax                            ; CS:C7C9  8904
        mov [si+2], bx                          ; CS:C7CB  895C02
        push cx                                 ; CS:C7CE  51
        mov cx, [si+8]                          ; CS:C7CF  8B4C08
        add cx, 5Bh                             ; CS:C7D2  83C15B
        sub ax, 8                               ; CS:C7D5  2D0800
        sub bx, 8                               ; CS:C7D8  83EB08
        push si                                 ; CS:C7DB  56
        sub ax, [g_cam_x]                       ; CS:C7DC  2B060A00
        sub bx, [g_cam_y]                       ; CS:C7E0  2B1E0C00
        mov [g_blit_x], ax                      ; CS:C7E4  A30400
        mov [g_blit_y], bx                      ; CS:C7E7  891E0600
        mov [g_blit_sprite_id], cx              ; CS:C7EB  890E0800
        call gfx_thunk_blit_spr1                ; CS:C7EF  E8776D
        pop si                                  ; CS:C7F2  5E
        pop cx                                  ; CS:C7F3  59
        inc word ptr [si+8]                     ; CS:C7F4  FF4408
        cmp word ptr [si+8], 11h                ; CS:C7F7  837C0811
        jnl loc_C800                            ; CS:C7FB  7D03
        jmp loc_C6E5                            ; CS:C7FD  E9E5FE
loc_C800:
        mov word ptr [si+8], 0FFFFh             ; CS:C800  C74408FFFF
        jmp loc_C6E5                            ; CS:C805  E9DDFE
        mov byte ptr [g_guardian_gate], 0       ; CS:C808  C606340000
        mov byte ptr [cs:smc_gate_CC67], 90h    ; CS:C80D  2EC60667CC90  | SMC -> smc_gate_CC67
        ret                                     ; CS:C813  C3
loc_C814:
        cmp byte ptr [g_guardian_gate], 2       ; CS:C814  803E340002
        jz loc_C821                             ; CS:C819  7406
        dec word ptr [si+4]                     ; CS:C81B  FF4C04
        jmp loc_C6E5                            ; CS:C81E  E9C4FE
loc_C821:
        dec byte ptr [3DAh]                     ; CS:C821  FE0EDA03
        jmp loc_C6E5                            ; CS:C825  E9BDFE
loc_C828:
        call loc_C838                           ; CS:C828  E80D00
        call loc_C838                           ; CS:C82B  E80A00
        ret                                     ; CS:C82E  C3
loc_C82F:
        pop di                                  ; CS:C82F  5F
        pop di                                  ; CS:C830  5F
        inc byte ptr [3DAh]                     ; CS:C831  FE06DA03
        jmp loc_C6E5                            ; CS:C835  E9ADFE
loc_C838:
        mov bp, [si+6]                          ; CS:C838  8B6C06
        cmp bp, [si+0Ah]                        ; CS:C83B  3B6C0A
        jz loc_C82F                             ; CS:C83E  74EF
        mov ax, [si]                            ; CS:C840  8B04
        mov bx, [si+2]                          ; CS:C842  8B5C02
        mov dl, [bp+0]                          ; CS:C845  8A5600
        inc bp                                  ; CS:C848  45
        mov [si+6], bp                          ; CS:C849  896C06
        mov dh, dl                              ; CS:C84C  8AF2
        and dl, 0Fh                             ; CS:C84E  80E20F
        push cx                                 ; CS:C851  51
        push ax                                 ; CS:C852  50
        mov cl, 4                               ; CS:C853  B104
        mov al, dl                              ; CS:C855  8AC2
        shl al, cl                              ; CS:C857  D2E0
        cbw                                     ; CS:C859  98
        sar ax, cl                              ; CS:C85A  D3F8
        add bx, ax                              ; CS:C85C  03D8
        and dh, 0F0h                            ; CS:C85E  80E6F0
        mov al, dh                              ; CS:C861  8AC6
        cbw                                     ; CS:C863  98
        sar ax, cl                              ; CS:C864  D3F8
        pop cx                                  ; CS:C866  59
        add ax, cx                              ; CS:C867  03C1
        pop cx                                  ; CS:C869  59
        mov [si], ax                            ; CS:C86A  8904
        mov [si+2], bx                          ; CS:C86C  895C02
        ret                                     ; CS:C86F  C3
loc_C870:
        push ax                                 ; CS:C870  50
        push bx                                 ; CS:C871  53
        push cx                                 ; CS:C872  51
        push si                                 ; CS:C873  56
        push word ptr [ss:ss_param_40a]         ; CS:C874  36FF360A04
        call loc_C8E4                           ; CS:C879  E86800
        mov bp, dx                              ; CS:C87C  8BEA
        and cx, 0F8h                            ; CS:C87E  81E1F800
        jz loc_C88E                             ; CS:C882  740A
        add bp, 11h                             ; CS:C884  83C511
        test cx, 10h                            ; CS:C887  F7C11000
        jz loc_C88E                             ; CS:C88B  7401
        inc bp                                  ; CS:C88D  45
loc_C88E:
        shl dx, 1                               ; CS:C88E  D1E2
        shl dx, 1                               ; CS:C890  D1E2
        shl dx, 1                               ; CS:C892  D1E2
        mov si, 5382h                           ; CS:C894  BE8253
        add si, dx                              ; CS:C897  03F2
        mov ax, [2F2h]                          ; CS:C899  A1F202
        mov bx, [2F4h]                          ; CS:C89C  8B1EF402
        add ax, [ss:si]                         ; CS:C8A0  360304
        add bx, [ss:si+2]                       ; CS:C8A3  36035C02
        add si, 4                               ; CS:C8A7  83C604
        push ax                                 ; CS:C8AA  50
        push bx                                 ; CS:C8AB  53
        push bp                                 ; CS:C8AC  55
        push si                                 ; CS:C8AD  56
        add bp, 1E2h                            ; CS:C8AE  81C5E201
        sub ax, [g_cam_x]                       ; CS:C8B2  2B060A00
        sub bx, [g_cam_y]                       ; CS:C8B6  2B1E0C00
        cmp ax, 81h                             ; CS:C8BA  3D8100
        jnl loc_C8C6                            ; CS:C8BD  7D07
        mov word ptr [ss:ss_param_40a], 41h     ; CS:C8BF  36C7060A044100
loc_C8C6:
        mov [g_blit_x], ax                      ; CS:C8C6  A30400
        mov [g_blit_y], bx                      ; CS:C8C9  891E0600
        mov [g_blit_sprite_id], bp              ; CS:C8CD  892E0800
        call gfx_thunk_blit_spr1                ; CS:C8D1  E8956C
        pop si                                  ; CS:C8D4  5E
        pop bp                                  ; CS:C8D5  5D
        pop bx                                  ; CS:C8D6  5B
        pop ax                                  ; CS:C8D7  58
        pop word ptr [ss:ss_param_40a]          ; CS:C8D8  368F060A04
        pop si                                  ; CS:C8DD  5E
        pop cx                                  ; CS:C8DE  59
        pop bx                                  ; CS:C8DF  5B
        pop ax                                  ; CS:C8E0  58
        jmp loc_C691                            ; CS:C8E1  E9ADFD
loc_C8E4:
        mov si, [310h]                          ; CS:C8E4  8B361003
        mov dl, [ss:si]                         ; CS:C8E8  368A14
        mov cx, dx                              ; CS:C8EB  8BCA
        and dx, 7                               ; CS:C8ED  83E207
        inc word ptr [310h]                     ; CS:C8F0  FF061003
        ret                                     ; CS:C8F4  C3
loc_C8F5:
        cmp word ptr [g_guardian_hp], 0         ; CS:C8F5  833E8A0200
        js loc_C94A                             ; CS:C8FA  784E
        mov byte ptr [3DDh], 6                  ; CS:C8FC  C606DD0306
        mov byte ptr [3DEh], 6                  ; CS:C901  C606DE0306
        mov word ptr [310h], 4F20h              ; CS:C906  C7061003204F
        call loc_C94B                           ; CS:C90C  E83C00
        mov si, 0CF40h                          ; CS:C90F  BE40CF
        mov cx, 8                               ; CS:C912  B90800
        mov dx, 46h                             ; CS:C915  BA4600
loc_C918:
        mov ax, [bp+0]                          ; CS:C918  8B4600
        xchg al, ah                             ; CS:C91B  86C4
        mov [si], ax                            ; CS:C91D  8904
        mov ax, [bp+2]                          ; CS:C91F  8B4602
        xchg al, ah                             ; CS:C922  86C4
        mov [si+2], ax                          ; CS:C924  894402
        add si, 4                               ; CS:C927  83C604
        mov [si], dx                            ; CS:C92A  8914
        add si, 2                               ; CS:C92C  83C602
        add bp, 8                               ; CS:C92F  83C508
        mov [si], bp                            ; CS:C932  892C
        sub bp, 8                               ; CS:C934  83ED08
        add si, 4                               ; CS:C937  83C604
        mov [si], bx                            ; CS:C93A  891C
        add si, 4                               ; CS:C93C  83C604
        add dx, 2                               ; CS:C93F  83C202
        loop loc_C918                           ; CS:C942  E2D4
        mov word ptr [2E6h], 3                  ; CS:C944  C706E6020300
loc_C94A:
        ret                                     ; CS:C94A  C3
loc_C94B:
        call loc_C966                           ; CS:C94B  E81800
        dec ax                                  ; CS:C94E  48
        shl ax, 1                               ; CS:C94F  D1E0
        shl ax, 1                               ; CS:C951  D1E0
        shl ax, 1                               ; CS:C953  D1E0
        mov bp, 500h                            ; CS:C955  BD0005
        add bp, ax                              ; CS:C958  03E8
        mov bx, [bp+6]                          ; CS:C95A  8B5E06
        mov bp, [bp+0]                          ; CS:C95D  8B6E00
        add bx, bp                              ; CS:C960  03DD
        add bp, 2                               ; CS:C962  83C502
        ret                                     ; CS:C965  C3
loc_C966:
        mov si, 500h                            ; CS:C966  BE0005
        sub ax, ax                              ; CS:C969  2BC0
loc_C96B:
        cmp word ptr [ss:si], 0                 ; CS:C96B  36833C00
        js loc_C977                             ; CS:C96F  7806
        inc ax                                  ; CS:C971  40
        add si, 8                               ; CS:C972  83C608
        jmp short loc_C96B                      ; CS:C975  EBF4
loc_C977:
        ret                                     ; CS:C977  C3
        cmp byte ptr [3D9h], 0                  ; CS:C978  803ED90300
        mov byte ptr [3D9h], 1                  ; CS:C97D  C606D90301
        jnz loc_C98C                            ; CS:C982  7508
        push ax                                 ; CS:C984  50
        mov ax, 5C5h                            ; CS:C985  B8C505
        call snd_play_sfx_thunk                 ; CS:C988  E83F59
        pop ax                                  ; CS:C98B  58
loc_C98C:
        cmp word ptr [g_guardian_hp], 0         ; CS:C98C  833E8A0200
        jns loc_C996                            ; CS:C991  7903
        jmp loc_C655                            ; CS:C993  E9BFFC
loc_C996:
        dec word ptr [2E0h]                     ; CS:C996  FF0EE002
        jns loc_C99F                            ; CS:C99A  7903
        call loc_CB44                           ; CS:C99C  E8A501
loc_C99F:
        call loc_C9D7                           ; CS:C99F  E83500
        call loc_C655                           ; CS:C9A2  E8B0FC
        mov word ptr [1E2h], 40h                ; CS:C9A5  C706E2014000
        mov word ptr [1E4h], 60h                ; CS:C9AB  C706E4016000
        mov bp, [g_guardian_hp]                 ; CS:C9B1  8B2E8A02
        mov ax, 0B90h                           ; CS:C9B5  B8900B
        mov bx, [250h]                          ; CS:C9B8  8B1E5002
        push bp                                 ; CS:C9BC  55
        call loc_A9E4                           ; CS:C9BD  E824E0
        pop dx                                  ; CS:C9C0  5A
        ret                                     ; CS:C9C1  C3
        mov word ptr [g_guardian_x], 0BA0h      ; CS:C9C2  C7068C02A00B
        mov ax, [250h]                          ; CS:C9C8  A15002
        mov [g_guardian_y], ax                  ; CS:C9CB  A38E02
        call guardian_w1_death                  ; CS:C9CE  E8520F
        mov byte ptr [g_guardian_gate], 2       ; CS:C9D1  C606340002
        ret                                     ; CS:C9D6  C3
loc_C9D7:
        mov cx, [0D034h]                        ; CS:C9D7  8B0E34D0
        or cx, cx                               ; CS:C9DB  0BC9
        jns loc_C9E2                            ; CS:C9DD  7903
        jmp loc_CB43                            ; CS:C9DF  E96101
loc_C9E2:
        mov ax, [g_guardian_pool_15]            ; CS:C9E2  A130D0
        mov bx, [0D032h]                        ; CS:C9E5  8B1E32D0
        add word ptr [g_guardian_pool_15], 6    ; CS:C9E9  830630D006
        inc word ptr [0D034h]                   ; CS:C9EE  FF0634D0
        cmp word ptr [0D034h], 5                ; CS:C9F2  833E34D005
        jnz loc_C9FF                            ; CS:C9F7  7506
        mov word ptr [0D034h], 0                ; CS:C9F9  C70634D00000
loc_C9FF:
        cmp word ptr [0D034h], 7                ; CS:C9FF  833E34D007
        jnz loc_CA0D                            ; CS:CA04  7507
        mov word ptr [0D034h], 0FFFFh           ; CS:CA06  C70634D0FFFF
        ret                                     ; CS:CA0C  C3
loc_CA0D:
        mov dx, [250h]                          ; CS:CA0D  8B165002
        add dx, 49h                             ; CS:CA11  83C249
        inc word ptr [0D032h]                   ; CS:CA14  FF0632D0
        cmp dx, [0D032h]                        ; CS:CA18  3B1632D0
        jnl loc_CA22                            ; CS:CA1C  7D04
        mov [0D032h], dx                        ; CS:CA1E  891632D0
loc_CA22:
        push ax                                 ; CS:CA22  50
        push bx                                 ; CS:CA23  53
        sub ax, [g_cam_x]                       ; CS:CA24  2B060A00
        sub bx, [g_cam_y]                       ; CS:CA28  2B1E0C00
        add cx, 1DBh                            ; CS:CA2C  81C1DB01
        mov [g_blit_x], ax                      ; CS:CA30  A30400
        mov [g_blit_y], bx                      ; CS:CA33  891E0600
        mov [g_blit_sprite_id], cx              ; CS:CA37  890E0800
        call gfx_thunk_blit_spr1                ; CS:CA3B  E82B6B
        pop bx                                  ; CS:CA3E  5B
        pop ax                                  ; CS:CA3F  58
        push ax                                 ; CS:CA40  50
        push bx                                 ; CS:CA41  53
        cmp ax, 0BBCh                           ; CS:CA42  3DBC0B
        jg loc_CA98                             ; CS:CA45  7F51
        mov ax, 0BB0h                           ; CS:CA47  B8B00B
        mov bx, [250h]                          ; CS:CA4A  8B1E5002
        add bx, 38h                             ; CS:CA4E  83C338
        mov cx, 1D1h                            ; CS:CA51  B9D101
        sub ax, [g_cam_x]                       ; CS:CA54  2B060A00
        sub bx, [g_cam_y]                       ; CS:CA58  2B1E0C00
        mov [g_blit_x], ax                      ; CS:CA5C  A30400
        mov [g_blit_y], bx                      ; CS:CA5F  891E0600
        mov [g_blit_sprite_id], cx              ; CS:CA63  890E0800
        call gfx_thunk_blit_spr1                ; CS:CA67  E8FF6A
        add word ptr [g_blit_x], 20h            ; CS:CA6A  8306040020
        inc word ptr [g_blit_sprite_id]         ; CS:CA6F  FF060800
        call gfx_thunk_blit_spr2                ; CS:CA73  E8F86A
        mov ax, 0BB0h                           ; CS:CA76  B8B00B
        mov bx, [250h]                          ; CS:CA79  8B1E5002
        add bx, 4Bh                             ; CS:CA7D  83C34B
        mov word ptr [g_blit_sprite_id], 1D3h   ; CS:CA80  C7060800D301
        sub ax, [g_cam_x]                       ; CS:CA86  2B060A00
        sub bx, [g_cam_y]                       ; CS:CA8A  2B1E0C00
        mov [g_blit_x], ax                      ; CS:CA8E  A30400
        mov [g_blit_y], bx                      ; CS:CA91  891E0600
        call gfx_thunk_blit_spr1                ; CS:CA95  E8D16A
loc_CA98:
        pop bx                                  ; CS:CA98  5B
        pop ax                                  ; CS:CA99  58
        mov cx, [0D036h]                        ; CS:CA9A  8B0E36D0
        or cx, cx                               ; CS:CA9E  0BC9
        jns loc_CAA5                            ; CS:CAA0  7903
        jmp loc_CB43                            ; CS:CAA2  E99E00
loc_CAA5:
        mov word ptr [1E2h], 18h                ; CS:CAA5  C706E2011800
        mov word ptr [1E4h], 18h                ; CS:CAAB  C706E4011800
        push word ptr [g_guardian_gate]         ; CS:CAB1  FF363400
        mov byte ptr [g_guardian_gate], 0       ; CS:CAB5  C606340000
        call loc_A9E4                           ; CS:CABA  E827DF
        pop word ptr [g_guardian_gate]          ; CS:CABD  8F063400
        sub ax, [g_cam_x]                       ; CS:CAC1  2B060A00
        cmp ax, 110h                            ; CS:CAC5  3D1001
        jnl loc_CAD2                            ; CS:CAC8  7D08
        mov [0D036h], bp                        ; CS:CACA  892E36D0
        or bp, bp                               ; CS:CACE  0BED
        jns loc_CB43                            ; CS:CAD0  7971
loc_CAD2:
        mov word ptr [0D034h], 5                ; CS:CAD2  C70634D00500
        mov word ptr [0D036h], 0FFFFh           ; CS:CAD8  C70636D0FFFF
        push ax                                 ; CS:CADE  50
        push bx                                 ; CS:CADF  53
        push cx                                 ; CS:CAE0  51
        push dx                                 ; CS:CAE1  52
        push bp                                 ; CS:CAE2  55
        push si                                 ; CS:CAE3  56
        push di                                 ; CS:CAE4  57
        push es                                 ; CS:CAE5  06
        push ds                                 ; CS:CAE6  1E
        push word ptr [g_hero_x]                ; CS:CAE7  FF367A01
        push word ptr [g_hero_y]                ; CS:CAEB  FF367C01
        mov bx, 49h                             ; CS:CAEF  BB4900
        add bx, [g_cam_y]                       ; CS:CAF2  031E0C00
        mov [g_hero_y], bx                      ; CS:CAF6  891E7C01
        mov ax, 140h                            ; CS:CAFA  B84001
        add ax, [g_cam_x]                       ; CS:CAFD  03060A00
        mov [g_hero_x], ax                      ; CS:CB01  A37A01
        mov ax, 45h                             ; CS:CB04  B84500
        add ax, [g_cam_x]                       ; CS:CB07  03060A00
        mov bx, 54h                             ; CS:CB0B  BB5400
        add bx, [g_cam_y]                       ; CS:CB0E  031E0C00
        mov word ptr [g_barrier_step_budget], 6 ; CS:CB12  C706F0010600
        call loc_DBC6                           ; CS:CB18  E8AB10
        mov ax, 62h                             ; CS:CB1B  B86200
        add ax, [g_cam_x]                       ; CS:CB1E  03060A00
        mov bx, 53h                             ; CS:CB22  BB5300
        add bx, [g_cam_y]                       ; CS:CB25  031E0C00
        mov word ptr [g_barrier_step_budget], 6 ; CS:CB29  C706F0010600
        call loc_DBC6                           ; CS:CB2F  E89410
        pop word ptr [g_hero_y]                 ; CS:CB32  8F067C01
        pop word ptr [g_hero_x]                 ; CS:CB36  8F067A01
        pop ds                                  ; CS:CB3A  1F
        pop es                                  ; CS:CB3B  07
        pop di                                  ; CS:CB3C  5F
        pop si                                  ; CS:CB3D  5E
        pop bp                                  ; CS:CB3E  5D
        pop dx                                  ; CS:CB3F  5A
        pop cx                                  ; CS:CB40  59
        pop bx                                  ; CS:CB41  5B
        pop ax                                  ; CS:CB42  58
loc_CB43:
        ret                                     ; CS:CB43  C3
loc_CB44:
        mov ax, [2E0h]                          ; CS:CB44  A1E002
        neg ax                                  ; CS:CB47  F7D8
        add ax, 4                               ; CS:CB49  050400
        sar ax, 1                               ; CS:CB4C  D1F8
        sar ax, 1                               ; CS:CB4E  D1F8
        cmp ax, 1                               ; CS:CB50  3D0100
        jnz loc_CB55                            ; CS:CB53  7500
loc_CB55:
        cmp ax, 3                               ; CS:CB55  3D0300
        jz loc_CB9E                             ; CS:CB58  7444
        jl loc_CB6D                             ; CS:CB5A  7C11
        cmp ax, 4                               ; CS:CB5C  3D0400
        jnz loc_CB66                            ; CS:CB5F  7505
        mov ax, 1                               ; CS:CB61  B80100
        jmp short loc_CB6D                      ; CS:CB64  EB07
loc_CB66:
        mov word ptr [2E0h], 28h                ; CS:CB66  C706E0022800
        ret                                     ; CS:CB6C  C3
loc_CB6D:
        and ax, 2                               ; CS:CB6D  250200
        add ax, 1CCh                            ; CS:CB70  05CC01
        mov cx, ax                              ; CS:CB73  8BC8
        mov ax, 40h                             ; CS:CB75  B84000
        mov bx, [250h]                          ; CS:CB78  8B1E5002
        add bx, 3Ah                             ; CS:CB7C  83C33A
        sub bx, [g_cam_y]                       ; CS:CB7F  2B1E0C00
        mov [g_blit_x], ax                      ; CS:CB83  A30400
        mov [g_blit_y], bx                      ; CS:CB86  891E0600
        mov [g_blit_sprite_id], cx              ; CS:CB8A  890E0800
        call gfx_thunk_blit_spr1                ; CS:CB8E  E8D869
        add word ptr [g_blit_x], 20h            ; CS:CB91  8306040020
        inc word ptr [g_blit_sprite_id]         ; CS:CB96  FF060800
        call gfx_thunk_blit_spr1                ; CS:CB9A  E8CC69
        ret                                     ; CS:CB9D  C3
loc_CB9E:
        dec ax                                  ; CS:CB9E  48
        call loc_CB6D                           ; CS:CB9F  E8CBFF
        cmp word ptr [0D034h], 0                ; CS:CBA2  833E34D000
        jns loc_CBC6                            ; CS:CBA7  791D
        mov ax, 0BAAh                           ; CS:CBA9  B8AA0B
        mov bx, [250h]                          ; CS:CBAC  8B1E5002
        add bx, 3Ah                             ; CS:CBB0  83C33A
        mov [g_guardian_pool_15], ax            ; CS:CBB3  A330D0
        mov [0D032h], bx                        ; CS:CBB6  891E32D0
        mov word ptr [0D034h], 0                ; CS:CBBA  C70634D00000
        mov word ptr [0D036h], 28h              ; CS:CBC0  C70636D02800
loc_CBC6:
        ret                                     ; CS:CBC6  C3

smc_gate_CBC7:
        ret                                     ; CS:CBC7  C3
        mov ax, [250h]                          ; CS:CBC8  A15002
        mov [2F0h], ax                          ; CS:CBCB  A3F002
        mov word ptr [g_cam_target_x], 0B60h    ; CS:CBCE  C706EC02600B
        mov word ptr [g_cam_target_y], 78h      ; CS:CBD4  C706EE027800
        cmp byte ptr [g_cam_mode], 0            ; CS:CBDA  803E320000
        jnz loc_CBE6                            ; CS:CBDF  7505
        mov byte ptr [g_cam_mode], 1            ; CS:CBE1  C606320001
loc_CBE6:
        call loc_CC1D                           ; CS:CBE6  E83400
        call loc_CCEA                           ; CS:CBE9  E8FE00
        call loc_CD30                           ; CS:CBEC  E84101
        sub word ptr [250h], 2                  ; CS:CBEF  832E500202
        cmp word ptr [250h], 0B0h               ; CS:CBF4  813E5002B000
        jnl loc_CC15                            ; CS:CBFA  7D19
        mov al, 0C5h                            ; CS:CBFC  B0C5
        call snd_stop_sfx_thunk                 ; CS:CBFE  E8D556
        mov word ptr [250h], 0B0h               ; CS:CC01  C7065002B000
        mov byte ptr [g_cam_mode], 3            ; CS:CC07  C606320003
        call loc_CC16                           ; CS:CC0C  E80700
        mov byte ptr [cs:smc_gate_CBC7], 0C3h   ; CS:CC0F  2EC606C7CBC3  | SMC -> smc_gate_CBC7
loc_CC15:
        ret                                     ; CS:CC15  C3
loc_CC16:
        mov bp, 529Ah                           ; CS:CC16  BD9A52  | slot GFX_BACKDROP_SAVE_RESTORE
        call dword ptr [bp+0]                   ; CS:CC19  FF5E00
        ret                                     ; CS:CC1C  C3
loc_CC1D:
        mov byte ptr [g_shop_pi1_load_flag], 0  ; CS:CC1D  C606B30300
        mov ax, 0A986h                          ; CS:CC22  B886A9
        mov es, ax                              ; CS:CC25  8EC0
        mov bp, 529Eh                           ; CS:CC27  BD9E52  | slot GFX_RECT_SAVE
        call dword ptr [bp+0]                   ; CS:CC2A  FF5E00
        ret                                     ; CS:CC2D  C3
loc_CC2E:
        mov al, [3D8h]                          ; CS:CC2E  A0D803
        cmp al, 6                               ; CS:CC31  3C06
        jnl loc_CC66                            ; CS:CC33  7D31
        cbw                                     ; CS:CC35  98
        mov si, 0EF4Ch                          ; CS:CC36  BE4CEF
        add si, ax                              ; CS:CC39  03F0
        add si, ax                              ; CS:CC3B  03F0
        shl ax, 1                               ; CS:CC3D  D1E0
        shl ax, 1                               ; CS:CC3F  D1E0
        shl ax, 1                               ; CS:CC41  D1E0
        shl ax, 1                               ; CS:CC43  D1E0
        shl ax, 1                               ; CS:CC45  D1E0
        shl ax, 1                               ; CS:CC47  D1E0
        add ax, 0C8h                            ; CS:CC49  05C800
        cmp ax, [g_rng_state_a]                 ; CS:CC4C  3B061E01
        jg loc_CC66                             ; CS:CC50  7F14
        mov ax, [si]                            ; CS:CC52  8B04
        mov [g_msg_submit_ptr], ax              ; CS:CC54  A31202
        mov byte ptr [g_msg_priority_barrier], 0 ; CS:CC57  C606940300
        mov dx, 7FFFh                           ; CS:CC5C  BAFF7F
        call msg_submit                         ; CS:CC5F  E8EC76
        inc byte ptr [3D8h]                     ; CS:CC62  FE06D803
loc_CC66:
        ret                                     ; CS:CC66  C3

smc_gate_CC67:
        ret                                     ; CS:CC67  C3
        cmp word ptr [g_rng_state_a], 96h       ; CS:CC68  813E1E019600
        jl loc_CC88                             ; CS:CC6E  7C18
        cmp byte ptr [362h], 0                  ; CS:CC70  803E620300
        jnz loc_CC97                            ; CS:CC75  7520
        call loc_CC2E                           ; CS:CC77  E8B4FF
        cmp byte ptr [3D8h], 6                  ; CS:CC7A  803ED80306
        jnz loc_CC97                            ; CS:CC7F  7516
        mov byte ptr [362h], 1                  ; CS:CC81  C606620301
        jmp short loc_CC97                      ; CS:CC86  EB0F
loc_CC88:
        cmp word ptr [g_rng_state_a], 95h       ; CS:CC88  813E1E019500
        jl loc_CCDB                             ; CS:CC8E  7C4B
        mov byte ptr [g_exit_pending], 1        ; CS:CC90  C6066A0301
        jmp short loc_CCDB                      ; CS:CC95  EB44
loc_CC97:
        cmp byte ptr [3D8h], 6                  ; CS:CC97  803ED80306
        jg loc_CCCD                             ; CS:CC9C  7F2F
        jnz loc_CCDB                            ; CS:CC9E  753B
        cmp byte ptr [g_msg_active], 0          ; CS:CCA0  803E930300
        jnz loc_CCDB                            ; CS:CCA5  7534
        mov byte ptr [3D8h], 7                  ; CS:CCA7  C606D80307
        mov ax, [g_lives]                       ; CS:CCAC  A12402
        mov [250h], ax                          ; CS:CCAF  A35002
        add word ptr [250h], 0Ah                ; CS:CCB2  830650020A
        mov ax, 0B8Ah                           ; CS:CCB7  B88A0B
        mov bx, 70h                             ; CS:CCBA  BB7000
        mov cx, 35h                             ; CS:CCBD  B93500
        mov dx, 9                               ; CS:CCC0  BA0900
        mov bp, 17h                             ; CS:CCC3  BD1700
        call 1764h                              ; CS:CCC6  E89B4A
        call loc_CCDB                           ; CS:CCC9  E80F00
        ret                                     ; CS:CCCC  C3
loc_CCCD:
        mov ax, [g_lives]                       ; CS:CCCD  A12402
        cmp ax, [250h]                          ; CS:CCD0  3B065002
        jl loc_CCDB                             ; CS:CCD4  7C05
        mov byte ptr [34Ah], 1                  ; CS:CCD6  C6064A0301
loc_CCDB:
        mov ax, [g_vram_page_seg]               ; CS:CCDB  A10000
        mov es, ax                              ; CS:CCDE  8EC0
        mov ax, 0A986h                          ; CS:CCE0  B886A9
        mov bp, 52A2h                           ; CS:CCE3  BDA252  | slot GFX_RECT_RESTORE
        call dword ptr [bp+0]                   ; CS:CCE6  FF5E00
        ret                                     ; CS:CCE9  C3
loc_CCEA:
        mov ax, 0B86h                           ; CS:CCEA  B8860B
        mov bx, [250h]                          ; CS:CCED  8B1E5002
        add bx, 67h                             ; CS:CCF1  83C367
        mov cx, 1D0h                            ; CS:CCF4  B9D001
        sub ax, [g_cam_x]                       ; CS:CCF7  2B060A00
        sub bx, [g_cam_y]                       ; CS:CCFB  2B1E0C00
        mov [g_blit_x], ax                      ; CS:CCFF  A30400
        mov [g_blit_y], bx                      ; CS:CD02  891E0600
        mov [g_blit_sprite_id], cx              ; CS:CD06  890E0800
        call gfx_thunk_blit_spr1                ; CS:CD0A  E85C68
        mov ax, 0B8Dh                           ; CS:CD0D  B88D0B
        mov bx, [250h]                          ; CS:CD10  8B1E5002
        add bx, 4Bh                             ; CS:CD14  83C34B
        mov word ptr [g_blit_sprite_id], 1D0h   ; CS:CD17  C7060800D001
        sub ax, [g_cam_x]                       ; CS:CD1D  2B060A00
        sub bx, [g_cam_y]                       ; CS:CD21  2B1E0C00
        mov [g_blit_x], ax                      ; CS:CD25  A30400
        mov [g_blit_y], bx                      ; CS:CD28  891E0600
        call gfx_thunk_blit_spr1                ; CS:CD2C  E83A68
        ret                                     ; CS:CD2F  C3
loc_CD30:
        mov word ptr [g_blit_sprite_id], 1C2h   ; CS:CD30  C7060800C201
        mov ax, 0B90h                           ; CS:CD36  B8900B
        mov bx, [250h]                          ; CS:CD39  8B1E5002
        sub ax, [g_cam_x]                       ; CS:CD3D  2B060A00
        sub bx, [g_cam_y]                       ; CS:CD41  2B1E0C00
        mov si, 5024h                           ; CS:CD45  BE2450
        mov cx, 0Ah                             ; CS:CD48  B90A00
loc_CD4B:
        push ax                                 ; CS:CD4B  50
        push bx                                 ; CS:CD4C  53
        push cx                                 ; CS:CD4D  51
        add ax, [ss:si]                         ; CS:CD4E  360304
        add bx, [ss:si+2]                       ; CS:CD51  36035C02
        mov cx, [ss:si+4]                       ; CS:CD55  368B4C04
        add si, 6                               ; CS:CD59  83C606
        mov di, 5020h                           ; CS:CD5C  BF2050
        shl cx, 1                               ; CS:CD5F  D1E1
        add di, cx                              ; CS:CD61  03F9
        mov di, [ss:di]                         ; CS:CD63  368B3D
        push si                                 ; CS:CD66  56
        mov [g_blit_x], ax                      ; CS:CD67  A30400
        mov [g_blit_y], bx                      ; CS:CD6A  891E0600
        call di                                 ; CS:CD6E  FFD7
        pop si                                  ; CS:CD70  5E
        pop cx                                  ; CS:CD71  59
        pop bx                                  ; CS:CD72  5B
        pop ax                                  ; CS:CD73  58
        inc word ptr [g_blit_sprite_id]         ; CS:CD74  FF060800
        loop loc_CD4B                           ; CS:CD78  E2D1
        ret                                     ; CS:CD7A  C3
        mov word ptr [g_cam_target_x], 0A0h     ; CS:CD7B  C706EC02A000
        mov word ptr [g_cam_target_y], 354h     ; CS:CD81  C706EE025403
        cmp byte ptr [g_cam_mode], 0            ; CS:CD87  803E320000
        jnz loc_CD93                            ; CS:CD8C  7505
        mov byte ptr [g_cam_mode], 1            ; CS:CD8E  C606320001
loc_CD93:
        call loc_CE87                           ; CS:CD93  E8F100
        call loc_CF52                           ; CS:CD96  E8B901
        call loc_CD9D                           ; CS:CD99  E80100
        ret                                     ; CS:CD9C  C3
loc_CD9D:
        mov bp, 4840h                           ; CS:CD9D  BD4048
        mov cx, 6                               ; CS:CDA0  B90600
loc_CDA3:
        mov ax, [bp+0]                          ; CS:CDA3  8B4600
        add bp, 2                               ; CS:CDA6  83C502
        mov bx, [bp+0]                          ; CS:CDA9  8B5E00
        add bp, 2                               ; CS:CDAC  83C502
        mov dx, [bp+0]                          ; CS:CDAF  8B5600
        add bp, 2                               ; CS:CDB2  83C502
        mov [1E2h], dx                          ; CS:CDB5  8916E201
        mov dx, [bp+0]                          ; CS:CDB9  8B5600
        add bp, 2                               ; CS:CDBC  83C502
        mov [1E4h], dx                          ; CS:CDBF  8916E401
        add ax, [g_cam_x]                       ; CS:CDC3  03060A00
        add bx, [g_cam_y]                       ; CS:CDC7  031E0C00
        push bp                                 ; CS:CDCB  55
        push cx                                 ; CS:CDCC  51
        mov bp, [2D6h]                          ; CS:CDCD  8B2ED602
        call loc_A9E4                           ; CS:CDD1  E810DC
        mov [2D6h], bp                          ; CS:CDD4  892ED602
        pop cx                                  ; CS:CDD8  59
        pop bp                                  ; CS:CDD9  5D
        loop loc_CDA3                           ; CS:CDDA  E2C7
        cmp word ptr [2D4h], 0                  ; CS:CDDC  833ED40200
        js loc_CE4D                             ; CS:CDE1  786A
        mov ax, [bp+0]                          ; CS:CDE3  8B4600
        add bp, 2                               ; CS:CDE6  83C502
        mov bx, [bp+0]                          ; CS:CDE9  8B5E00
        add bp, 2                               ; CS:CDEC  83C502
        mov dx, [bp+0]                          ; CS:CDEF  8B5600
        add bp, 2                               ; CS:CDF2  83C502
        mov [1E2h], dx                          ; CS:CDF5  8916E201
        mov dx, [bp+0]                          ; CS:CDF9  8B5600
        add bp, 2                               ; CS:CDFC  83C502
        mov [1E4h], dx                          ; CS:CDFF  8916E401
        add ax, [g_cam_x]                       ; CS:CE03  03060A00
        add bx, [g_cam_y]                       ; CS:CE07  031E0C00
        mov bp, [2D4h]                          ; CS:CE0B  8B2ED402
        call loc_A9E4                           ; CS:CE0F  E8D2DB
        mov [2D4h], bp                          ; CS:CE12  892ED402
        mov bp, 4890h                           ; CS:CE16  BD9048
        mov cx, 0Ah                             ; CS:CE19  B90A00
loc_CE1C:
        mov ax, [bp+0]                          ; CS:CE1C  8B4600
        add bp, 2                               ; CS:CE1F  83C502
        mov bx, [bp+0]                          ; CS:CE22  8B5E00
        add bp, 2                               ; CS:CE25  83C502
        mov word ptr [1E2h], 8                  ; CS:CE28  C706E2010800
        mov word ptr [1E4h], 8                  ; CS:CE2E  C706E4010800
        add ax, [g_cam_x]                       ; CS:CE34  03060A00
        add bx, [g_cam_y]                       ; CS:CE38  031E0C00
        push bp                                 ; CS:CE3C  55
        push cx                                 ; CS:CE3D  51
        mov bp, [2D4h]                          ; CS:CE3E  8B2ED402
        call loc_A9E4                           ; CS:CE42  E89FDB
        mov [2D4h], bp                          ; CS:CE45  892ED402
        pop cx                                  ; CS:CE49  59
        pop bp                                  ; CS:CE4A  5D
        loop loc_CE1C                           ; CS:CE4B  E2CF
loc_CE4D:
        mov ax, [2D4h]                          ; CS:CE4D  A1D402
        mov bx, ax                              ; CS:CE50  8BD8
        or ax, ax                               ; CS:CE52  0BC0
        jns loc_CE58                            ; CS:CE54  7902
        sub ax, ax                              ; CS:CE56  2BC0
loc_CE58:
        add ax, [2D6h]                          ; CS:CE58  0306D602
        mov [g_guardian_hp], ax                 ; CS:CE5C  A38A02
        or ax, ax                               ; CS:CE5F  0BC0
        js loc_CE78                             ; CS:CE61  7815
        or bx, bx                               ; CS:CE63  0BDB
        js loc_CE77                             ; CS:CE65  7810
        cmp bx, [2D6h]                          ; CS:CE67  3B1ED602
        jl loc_CE77                             ; CS:CE6B  7C0A
        sar bx, 1                               ; CS:CE6D  D1FB
        sub [2D4h], bx                          ; CS:CE6F  291ED402
        add [2D6h], bx                          ; CS:CE73  011ED602
loc_CE77:
        ret                                     ; CS:CE77  C3
loc_CE78:
        mov ax, 160h                            ; CS:CE78  B86001
        mov bx, 380h                            ; CS:CE7B  BB8003
        mov cx, 1Fh                             ; CS:CE7E  B91F00
        call item_popup_spawn                   ; CS:CE81  E8DBF0
        jmp guardian_w1_death                   ; CS:CE84  E99C0A
loc_CE87:
        cmp word ptr [2DEh], 0                  ; CS:CE87  833EDE0200
        jns loc_CE91                            ; CS:CE8C  7903
        jmp loc_CF1B                            ; CS:CE8E  E98A00
loc_CE91:
        cmp byte ptr [g_cam_mode], 2            ; CS:CE91  803E320002
        jg loc_CE9B                             ; CS:CE96  7F03
        jmp loc_CF51                            ; CS:CE98  E9B600
loc_CE9B:
        mov cx, [g_hero_x]                      ; CS:CE9B  8B0E7A01
        mov dx, [g_hero_y]                      ; CS:CE9F  8B167C01
        cmp byte ptr [398h], 0                  ; CS:CEA3  803E980300
        jz loc_CEDE                             ; CS:CEA8  7434
        mov bl, [398h]                          ; CS:CEAA  8A1E9803
        cmp bl, 14h                             ; CS:CEAE  80FB14
        jng loc_CEB5                            ; CS:CEB1  7E02
        mov bl, 14h                             ; CS:CEB3  B314
loc_CEB5:
        mov si, 0B5DCh                          ; CS:CEB5  BEDCB5
        sub bh, bh                              ; CS:CEB8  2AFF
loc_CEBA:
        lodsw                                   ; CS:CEBA  AD
        mov cx, ax                              ; CS:CEBB  8BC8
        lodsw                                   ; CS:CEBD  AD
        mov dx, ax                              ; CS:CEBE  8BD0
        lodsw                                   ; CS:CEC0  AD
        mov bp, ax                              ; CS:CEC1  8BE8
        add cx, [g_cam_x]                       ; CS:CEC3  030E0A00
        add dx, [g_cam_y]                       ; CS:CEC7  03160C00
        sub dx, 30h                             ; CS:CECB  83EA30
        cmp bp, 6Dh                             ; CS:CECE  83FD6D
        jz loc_CEDE                             ; CS:CED1  740B
        dec bx                                  ; CS:CED3  4B
        jnz loc_CEBA                            ; CS:CED4  75E4
        mov cx, [g_hero_x]                      ; CS:CED6  8B0E7A01
        mov dx, [g_hero_y]                      ; CS:CEDA  8B167C01
loc_CEDE:
        mov bx, cx                              ; CS:CEDE  8BD9
        add cx, 70h                             ; CS:CEE0  83C170
        sub dx, 3Ch                             ; CS:CEE3  83EA3C
        sub bx, 80h                             ; CS:CEE6  81EB8000
        js loc_CEF6                             ; CS:CEEA  780A
        sar bx, 1                               ; CS:CEEC  D1FB
        sar bx, 1                               ; CS:CEEE  D1FB
        add dx, bx                              ; CS:CEF0  03D3
        sar bx, 1                               ; CS:CEF2  D1FB
        sub cx, bx                              ; CS:CEF4  2BCB
loc_CEF6:
        call 3836h                              ; CS:CEF6  E83D69
        and ax, 1Fh                             ; CS:CEF9  251F00
        sub ax, 10h                             ; CS:CEFC  2D1000
        add cx, ax                              ; CS:CEFF  03C8
        call 3836h                              ; CS:CF01  E83269
        and ax, 1Fh                             ; CS:CF04  251F00
        sub ax, 10h                             ; CS:CF07  2D1000
        add dx, ax                              ; CS:CF0A  03D0
        mov [2CEh], cx                          ; CS:CF0C  890ECE02
        mov [2D0h], dx                          ; CS:CF10  8916D002
        cmp word ptr [2DEh], 0                  ; CS:CF14  833EDE0200
        jns loc_CF51                            ; CS:CF19  7936
loc_CF1B:
        mov cx, [2CEh]                          ; CS:CF1B  8B0ECE02
        mov dx, [2D0h]                          ; CS:CF1F  8B16D002
        mov ax, [g_guardian_x]                  ; CS:CF23  A18C02
        mov bx, [g_guardian_y]                  ; CS:CF26  8B1E8E02
        cmp cx, ax                              ; CS:CF2A  3BC8
        jnz loc_CF35                            ; CS:CF2C  7507
        cmp dx, bx                              ; CS:CF2E  3BD3
        jnz loc_CF35                            ; CS:CF30  7503
        jmp loc_CE91                            ; CS:CF32  E95CFF
loc_CF35:
        sub ax, cx                              ; CS:CF35  2BC1
        sub bx, dx                              ; CS:CF37  2BDA
        sar ax, 1                               ; CS:CF39  D1F8
        sar ax, 1                               ; CS:CF3B  D1F8
        sar bx, 1                               ; CS:CF3D  D1FB
        sar bx, 1                               ; CS:CF3F  D1FB
        cmp ax, 0Ch                             ; CS:CF41  3D0C00
        jng loc_CF49                            ; CS:CF44  7E03
        mov ax, 0Ch                             ; CS:CF46  B80C00
loc_CF49:
        sub [g_guardian_x], ax                  ; CS:CF49  29068C02
        sub [g_guardian_y], bx                  ; CS:CF4D  291E8E02
loc_CF51:
        ret                                     ; CS:CF51  C3
loc_CF52:
        mov bp, 4840h                           ; CS:CF52  BD4048
        mov cx, [g_guardian_x]                  ; CS:CF55  8B0E8C02
        mov dx, [g_guardian_y]                  ; CS:CF59  8B168E02
        sub cx, [g_cam_x]                       ; CS:CF5D  2B0E0A00
        sub dx, [g_cam_y]                       ; CS:CF61  2B160C00
        add cx, [2D8h]                          ; CS:CF65  030ED802
        add dx, [2DAh]                          ; CS:CF69  0316DA02
        mov bx, [2DCh]                          ; CS:CF6D  8B1EDC02
        mov si, 5742h                           ; CS:CF71  BE4257
        cmp byte ptr [g_tick_toggle], 0         ; CS:CF74  803E6D0300
        jnz loc_CFA0                            ; CS:CF79  7525
        add bx, 3                               ; CS:CF7B  83C303
        cmp byte ptr [ss:bx+si+2], 0            ; CS:CF7E  3680780200
        jns loc_CF87                            ; CS:CF83  7902
        sub bx, bx                              ; CS:CF85  2BDB
loc_CF87:
        mov [2DCh], bx                          ; CS:CF87  891EDC02
        mov al, [ss:bx+si]                      ; CS:CF8B  368A00
        cbw                                     ; CS:CF8E  98
        add cx, ax                              ; CS:CF8F  03C8
        add [2D8h], ax                          ; CS:CF91  0106D802
        mov al, [ss:bx+si+1]                    ; CS:CF95  368A4001
        cbw                                     ; CS:CF99  98
        add dx, ax                              ; CS:CF9A  03D0
        add [2DAh], ax                          ; CS:CF9C  0106DA02
loc_CFA0:
        mov al, [ss:bx+si+2]                    ; CS:CFA0  368A4002
        cbw                                     ; CS:CFA4  98
        xchg ax, cx                             ; CS:CFA5  91
        mov bx, dx                              ; CS:CFA6  8BDA
        cmp cx, 2                               ; CS:CFA8  83F902
        jnz loc_CFBA                            ; CS:CFAB  750D
        push ax                                 ; CS:CFAD  50
        push bx                                 ; CS:CFAE  53
        push cx                                 ; CS:CFAF  51
        push bp                                 ; CS:CFB0  55
        call loc_D1BA                           ; CS:CFB1  E80602
        pop bp                                  ; CS:CFB4  5D
        pop cx                                  ; CS:CFB5  59
        pop bx                                  ; CS:CFB6  5B
        pop ax                                  ; CS:CFB7  58
        jmp short loc_CFC0                      ; CS:CFB8  EB06
loc_CFBA:
        mov word ptr [2DEh], 0FFFFh             ; CS:CFBA  C706DE02FFFF
loc_CFC0:
        add cx, 1C9h                            ; CS:CFC0  81C1C901
        push ax                                 ; CS:CFC4  50
        push bx                                 ; CS:CFC5  53
        push cx                                 ; CS:CFC6  51
        mov [bp+0], ax                          ; CS:CFC7  894600
        add bp, 2                               ; CS:CFCA  83C502
        mov [bp+0], bx                          ; CS:CFCD  895E00
        add bp, 2                               ; CS:CFD0  83C502
        mov word ptr [bp+0], 20h                ; CS:CFD3  C746002000
        add bp, 2                               ; CS:CFD8  83C502
        mov word ptr [bp+0], 20h                ; CS:CFDB  C746002000
        add bp, 2                               ; CS:CFE0  83C502
        mov si, [g_guardian_x]                  ; CS:CFE3  8B368C02
        mov di, [g_guardian_y]                  ; CS:CFE7  8B3E8E02
        sub si, [g_cam_x]                       ; CS:CFEB  2B360A00
        sub di, [g_cam_y]                       ; CS:CFEF  2B3E0C00
        mov ax, si                              ; CS:CFF3  8BC6
        mov bx, di                              ; CS:CFF5  8BDF
        add ax, 1Eh                             ; CS:CFF7  051E00
        add bx, 5                               ; CS:CFFA  83C305
        add ax, [2D8h]                          ; CS:CFFD  0306D802
        add bx, [2DAh]                          ; CS:D001  031EDA02
        mov cx, ax                              ; CS:D005  8BC8
        and cx, 0Fh                             ; CS:D007  83E10F
        add cx, 8                               ; CS:D00A  83C108
        push bx                                 ; CS:D00D  53
        push ax                                 ; CS:D00E  50
        mov ax, si                              ; CS:D00F  8BC6
        mov bx, di                              ; CS:D011  8BDF
        add ax, 10h                             ; CS:D013  051000
        sub bx, 0Bh                             ; CS:D016  83EB0B
        mov cx, 1C4h                            ; CS:D019  B9C401
        mov [bp+0], ax                          ; CS:D01C  894600
        add bp, 2                               ; CS:D01F  83C502
        mov [bp+0], bx                          ; CS:D022  895E00
        add bp, 2                               ; CS:D025  83C502
        mov word ptr [bp+0], 10h                ; CS:D028  C746001000
        add bp, 2                               ; CS:D02D  83C502
        mov word ptr [bp+0], 10h                ; CS:D030  C746001000
        add bp, 2                               ; CS:D035  83C502
        push bp                                 ; CS:D038  55
        push ax                                 ; CS:D039  50
        push bx                                 ; CS:D03A  53
        mov [g_blit_x], ax                      ; CS:D03B  A30400
        mov [g_blit_y], bx                      ; CS:D03E  891E0600
        mov [g_blit_sprite_id], cx              ; CS:D042  890E0800
        call gfx_thunk_blit_spr2                ; CS:D046  E82565
        pop bx                                  ; CS:D049  5B
        pop ax                                  ; CS:D04A  58
        pop bp                                  ; CS:D04B  5D
        mov cx, ax                              ; CS:D04C  8BC8
        mov dx, bx                              ; CS:D04E  8BD3
        push bp                                 ; CS:D050  55
        mov bp, sp                              ; CS:D051  8BEC
        add bp, 2                               ; CS:D053  83C502
        sub cx, [bp+0]                          ; CS:D056  2B4E00
        sub dx, [bp+2]                          ; CS:D059  2B5602
        pop bp                                  ; CS:D05C  5D
        sar cx, 1                               ; CS:D05D  D1F9
        sar dx, 1                               ; CS:D05F  D1FA
        sub ax, cx                              ; CS:D061  2BC1
        sub bx, dx                              ; CS:D063  2BDA
        inc ax                                  ; CS:D065  40
        mov cx, 1C4h                            ; CS:D066  B9C401
        mov [bp+0], ax                          ; CS:D069  894600
        add bp, 2                               ; CS:D06C  83C502
        mov [bp+0], bx                          ; CS:D06F  895E00
        add bp, 2                               ; CS:D072  83C502
        mov word ptr [bp+0], 10h                ; CS:D075  C746001000
        add bp, 2                               ; CS:D07A  83C502
        mov word ptr [bp+0], 10h                ; CS:D07D  C746001000
        add bp, 2                               ; CS:D082  83C502
        push bp                                 ; CS:D085  55
        mov [g_blit_x], ax                      ; CS:D086  A30400
        mov [g_blit_y], bx                      ; CS:D089  891E0600
        mov [g_blit_sprite_id], cx              ; CS:D08D  890E0800
        call gfx_thunk_blit_spr2                ; CS:D091  E8DA64
        pop bp                                  ; CS:D094  5D
        pop ax                                  ; CS:D095  58
        pop bx                                  ; CS:D096  5B
        mov cx, 1C4h                            ; CS:D097  B9C401
        mov [bp+0], ax                          ; CS:D09A  894600
        add bp, 2                               ; CS:D09D  83C502
        mov [bp+0], bx                          ; CS:D0A0  895E00
        add bp, 2                               ; CS:D0A3  83C502
        mov word ptr [bp+0], 10h                ; CS:D0A6  C746001000
        add bp, 2                               ; CS:D0AB  83C502
        mov word ptr [bp+0], 10h                ; CS:D0AE  C746001000
        add bp, 2                               ; CS:D0B3  83C502
        push bp                                 ; CS:D0B6  55
        mov [g_blit_x], ax                      ; CS:D0B7  A30400
        mov [g_blit_y], bx                      ; CS:D0BA  891E0600
        mov [g_blit_sprite_id], cx              ; CS:D0BE  890E0800
        call gfx_thunk_blit_spr2                ; CS:D0C2  E8A964
        pop bp                                  ; CS:D0C5  5D
        pop cx                                  ; CS:D0C6  59
        pop bx                                  ; CS:D0C7  5B
        pop ax                                  ; CS:D0C8  58
        push bp                                 ; CS:D0C9  55
        mov [g_blit_x], ax                      ; CS:D0CA  A30400
        mov [g_blit_y], bx                      ; CS:D0CD  891E0600
        mov [g_blit_sprite_id], cx              ; CS:D0D1  890E0800
        call gfx_thunk_blit_spr1                ; CS:D0D5  E89164
        pop bp                                  ; CS:D0D8  5D
        mov ax, [g_guardian_x]                  ; CS:D0D9  A18C02
        mov bx, [g_guardian_y]                  ; CS:D0DC  8B1E8E02
        sub ax, [g_cam_x]                       ; CS:D0E0  2B060A00
        sub bx, [g_cam_y]                       ; CS:D0E4  2B1E0C00
        add ax, 24h                             ; CS:D0E8  052400
        sub bx, 1Ah                             ; CS:D0EB  83EB1A
        cmp byte ptr [g_tick_toggle], 0         ; CS:D0EE  803E6D0300
        jnz loc_D10F                            ; CS:D0F3  751A
        inc word ptr [2F0h]                     ; CS:D0F5  FF06F002
        and word ptr [2F0h], 3                  ; CS:D0F9  8326F00203
        jnz loc_D10F                            ; CS:D0FE  750F
        cmp byte ptr [85h], 2                   ; CS:D100  803E850002
        jz loc_D10F                             ; CS:D105  7408
        push ax                                 ; CS:D107  50
        mov ax, 0B26h                           ; CS:D108  B8260B
        call snd_play_sfx_thunk                 ; CS:D10B  E8BC51
        pop ax                                  ; CS:D10E  58
loc_D10F:
        mov cx, 1C2h                            ; CS:D10F  B9C201
        mov si, 57D0h                           ; CS:D112  BED057
        mov dx, [2F0h]                          ; CS:D115  8B16F002
        shl dx, 1                               ; CS:D119  D1E2
        shl dx, 1                               ; CS:D11B  D1E2
        add si, dx                              ; CS:D11D  03F2
        add cx, [ss:si]                         ; CS:D11F  36030C
        add bx, [ss:si+2]                       ; CS:D122  36035C02
        mov [bp+0], ax                          ; CS:D126  894600
        add bp, 2                               ; CS:D129  83C502
        mov [bp+0], bx                          ; CS:D12C  895E00
        add bp, 2                               ; CS:D12F  83C502
        mov word ptr [bp+0], 10h                ; CS:D132  C746001000
        add bp, 2                               ; CS:D137  83C502
        mov word ptr [bp+0], 10h                ; CS:D13A  C746001000
        add bp, 2                               ; CS:D13F  83C502
        push bp                                 ; CS:D142  55
        mov [g_blit_x], ax                      ; CS:D143  A30400
        mov [g_blit_y], bx                      ; CS:D146  891E0600
        mov [g_blit_sprite_id], cx              ; CS:D14A  890E0800
        call gfx_thunk_blit_spr1                ; CS:D14E  E81864
        pop bp                                  ; CS:D151  5D
        mov ax, [g_guardian_x]                  ; CS:D152  A18C02
        mov bx, [g_guardian_y]                  ; CS:D155  8B1E8E02
        add ax, 3Ch                             ; CS:D159  053C00
        add bx, 1Fh                             ; CS:D15C  83C31F
        mov [g_bezier_p0x], ax                  ; CS:D15F  A30601
        mov [g_bezier_p0y], bx                  ; CS:D162  891E0801
        push bp                                 ; CS:D166  55
        call loc_D3A3                           ; CS:D167  E83902
        call loc_D49C                           ; CS:D16A  E82F03
        pop bp                                  ; CS:D16D  5D
        call loc_D2DE                           ; CS:D16E  E86D01
        mov ax, [g_guardian_x]                  ; CS:D171  A18C02
        mov bx, [g_guardian_y]                  ; CS:D174  8B1E8E02
        sub ax, [g_cam_x]                       ; CS:D178  2B060A00
        sub bx, [g_cam_y]                       ; CS:D17C  2B1E0C00
        mov [bp+0], ax                          ; CS:D180  894600
        add bp, 2                               ; CS:D183  83C502
        mov [bp+0], bx                          ; CS:D186  895E00
        add bp, 2                               ; CS:D189  83C502
        mov word ptr [bp+0], 40h                ; CS:D18C  C746004000
        add bp, 2                               ; CS:D191  83C502
        mov word ptr [bp+0], 40h                ; CS:D194  C746004000
        add bp, 2                               ; CS:D199  83C502
        mov cx, 1C2h                            ; CS:D19C  B9C201
        mov [g_blit_x], ax                      ; CS:D19F  A30400
        mov [g_blit_y], bx                      ; CS:D1A2  891E0600
        mov [g_blit_sprite_id], cx              ; CS:D1A6  890E0800
        call gfx_thunk_blit_spr1                ; CS:D1AA  E8BC63
        add word ptr [g_blit_x], 20h            ; CS:D1AD  8306040020
        inc word ptr [g_blit_sprite_id]         ; CS:D1B2  FF060800
        call gfx_thunk_blit_spr1                ; CS:D1B6  E8B063
        ret                                     ; CS:D1B9  C3
loc_D1BA:
        cmp word ptr [2DEh], 7                  ; CS:D1BA  833EDE0207
        jz loc_D1E1                             ; CS:D1BF  7420
        cmp word ptr [2DEh], 0                  ; CS:D1C1  833EDE0200
        jnz loc_D1D0                            ; CS:D1C6  7508
        push ax                                 ; CS:D1C8  50
        mov ax, 3C29h                           ; CS:D1C9  B8293C
        call snd_play_sfx_thunk                 ; CS:D1CC  E8FB50
        pop ax                                  ; CS:D1CF  58
loc_D1D0:
        mov si, 0D030h                          ; CS:D1D0  BE30D0
        mov cx, 8                               ; CS:D1D3  B90800
loc_D1D6:
        cmp word ptr [si+6], 0                  ; CS:D1D6  837C0600
        js loc_D1E2                             ; CS:D1DA  7806
        add si, 0Ah                             ; CS:D1DC  83C60A
        loop loc_D1D6                           ; CS:D1DF  E2F5
loc_D1E1:
        ret                                     ; CS:D1E1  C3
loc_D1E2:
        mov ax, [g_guardian_x]                  ; CS:D1E2  A18C02
        mov bx, [g_guardian_y]                  ; CS:D1E5  8B1E8E02
        add ax, [2D8h]                          ; CS:D1E9  0306D802
        add bx, [2DAh]                          ; CS:D1ED  031EDA02
        add ax, 6                               ; CS:D1F1  050600
        add bx, 10h                             ; CS:D1F4  83C310
        mov [si], ax                            ; CS:D1F7  8904
        add si, 2                               ; CS:D1F9  83C602
        mov [si], bx                            ; CS:D1FC  891C
        add si, 2                               ; CS:D1FE  83C602
        mov word ptr [si], 7                    ; CS:D201  C7040700
        add si, 2                               ; CS:D205  83C602
        mov word ptr [si], 0                    ; CS:D208  C7040000
        inc word ptr [2DEh]                     ; CS:D20C  FF06DE02
        ret                                     ; CS:D210  C3

smc_gate_D211:
        ret                                     ; CS:D211  C3
        mov si, 0D030h                          ; CS:D212  BE30D0
        mov bp, 7                               ; CS:D215  BD0700
        push word ptr [0D092h]                  ; CS:D218  FF3692D0
loc_D21C:
        cmp word ptr [si+6], 0                  ; CS:D21C  837C0600
        jns loc_D225                            ; CS:D220  7903
        jmp loc_D2AE                            ; CS:D222  E98900
loc_D225:
        sub word ptr [si], 7                    ; CS:D225  832C07
        add word ptr [si+2], 5                  ; CS:D228  83440205
        mov ax, [si]                            ; CS:D22C  8B04
        mov bx, [si+2]                          ; CS:D22E  8B5C02
        mov cx, [si+4]                          ; CS:D231  8B4C04
        sub ax, [g_cam_x]                       ; CS:D234  2B060A00
        sub bx, [g_cam_y]                       ; CS:D238  2B1E0C00
        cmp bx, 0B0h                            ; CS:D23C  81FBB000
        jl loc_D267                             ; CS:D240  7C25
        mov cx, 0FFFAh                          ; CS:D242  B9FAFF
        mov di, ax                              ; CS:D245  8BF8
        call 3836h                              ; CS:D247  E8EC65
        and ax, 3                               ; CS:D24A  250300
        sub cx, ax                              ; CS:D24D  2BC8
        call 3836h                              ; CS:D24F  E8E465
        and ax, 3                               ; CS:D252  250300
        mov dx, ax                              ; CS:D255  8BD0
        mov ax, di                              ; CS:D257  8BC7
        push si                                 ; CS:D259  56
        push bp                                 ; CS:D25A  55
        call sub_A633                           ; CS:D25B  E8D5D3
        pop bp                                  ; CS:D25E  5D
        pop si                                  ; CS:D25F  5E
        mov word ptr [si+6], 0FFFFh             ; CS:D260  C74406FFFF
        jmp short loc_D2AE                      ; CS:D265  EB47
loc_D267:
        mov dx, cx                              ; CS:D267  8BD1
        shl dx, 1                               ; CS:D269  D1E2
        add cx, dx                              ; CS:D26B  03CA
        add cx, [0D092h]                        ; CS:D26D  030E92D0
        add cx, 1CCh                            ; CS:D271  81C1CC01
        push bp                                 ; CS:D275  55
        push si                                 ; CS:D276  56
        push ax                                 ; CS:D277  50
        push bx                                 ; CS:D278  53
        mov [g_blit_x], ax                      ; CS:D279  A30400
        mov [g_blit_y], bx                      ; CS:D27C  891E0600
        mov [g_blit_sprite_id], cx              ; CS:D280  890E0800
        call gfx_thunk_blit_spr2                ; CS:D284  E8E762
        pop bx                                  ; CS:D287  5B
        pop ax                                  ; CS:D288  58
        pop si                                  ; CS:D289  5E
        push si                                 ; CS:D28A  56
        push ax                                 ; CS:D28B  50
        push bx                                 ; CS:D28C  53
        lea bp, [si+6]                          ; CS:D28D  8D6C06
        add ax, 4                               ; CS:D290  050400
        add bx, 4                               ; CS:D293  83C304
        call loc_DB4E                           ; CS:D296  E8B508
        pop bx                                  ; CS:D299  5B
        pop ax                                  ; CS:D29A  58
        pop si                                  ; CS:D29B  5E
        pop bp                                  ; CS:D29C  5D
        cmp byte ptr [g_tick_toggle], 0         ; CS:D29D  803E6D0300
        jnz loc_D2AE                            ; CS:D2A2  750A
        dec word ptr [si+4]                     ; CS:D2A4  FF4C04
        jns loc_D2AE                            ; CS:D2A7  7905
        mov word ptr [si+4], 0                  ; CS:D2A9  C744040000
loc_D2AE:
        add si, 0Ah                             ; CS:D2AE  83C60A
        inc word ptr [0D092h]                   ; CS:D2B1  FF0692D0
        cmp word ptr [0D092h], 3                ; CS:D2B5  833E92D003
        jl loc_D2C2                             ; CS:D2BA  7C06
        mov word ptr [0D092h], 0                ; CS:D2BC  C70692D00000
loc_D2C2:
        dec bp                                  ; CS:D2C2  4D
        js loc_D2C8                             ; CS:D2C3  7803
        jmp loc_D21C                            ; CS:D2C5  E954FF
loc_D2C8:
        pop word ptr [0D092h]                   ; CS:D2C8  8F0692D0
        inc word ptr [0D092h]                   ; CS:D2CC  FF0692D0
        cmp word ptr [0D092h], 3                ; CS:D2D0  833E92D003
        jl loc_D2DD                             ; CS:D2D5  7C06
        mov word ptr [0D092h], 0                ; CS:D2D7  C70692D00000
loc_D2DD:
        ret                                     ; CS:D2DD  C3
loc_D2DE:
        cmp word ptr [2D4h], 0FFFEh             ; CS:D2DE  833ED402FE
        jng loc_D2DD                            ; CS:D2E3  7EF8
        mov ax, [2E0h]                          ; CS:D2E5  A1E002
        sub ax, 100h                            ; CS:D2E8  2D0001
        jns loc_D2EF                            ; CS:D2EB  7902
        sub ax, ax                              ; CS:D2ED  2BC0
loc_D2EF:
        mov bx, 18h                             ; CS:D2EF  BB1800
        cwd                                     ; CS:D2F2  99
        div bx                                  ; CS:D2F3  F7F3
        mov si, 0DC78h                          ; CS:D2F5  BE78DC
        cmp word ptr [2E6h], 0                  ; CS:D2F8  833EE60200
        jns loc_D302                            ; CS:D2FD  7903
        add si, 14h                             ; CS:D2FF  83C614
loc_D302:
        mov bx, ax                              ; CS:D302  8BD8
        mov al, [bx+si]                         ; CS:D304  8A00
        cbw                                     ; CS:D306  98
        cmp ax, 1                               ; CS:D307  3D0100
        jnz loc_D35F                            ; CS:D30A  7553
        cmp byte ptr [g_tick_flip], 0           ; CS:D30C  803E6C0300
        jz loc_D35F                             ; CS:D311  744C
        push ax                                 ; CS:D313  50
        push bx                                 ; CS:D314  53
        push si                                 ; CS:D315  56
        push bp                                 ; CS:D316  55
        push word ptr [g_hero_x]                ; CS:D317  FF367A01
        push word ptr [g_hero_y]                ; CS:D31B  FF367C01
        call 3836h                              ; CS:D31F  E81465
        and ax, 7                               ; CS:D322  250700
        sub ax, 3                               ; CS:D325  2D0300
        sub [g_hero_y], ax                      ; CS:D328  29067C01
        call 3836h                              ; CS:D32C  E80765
        and ax, 0Fh                             ; CS:D32F  250F00
        sub ax, 8                               ; CS:D332  2D0800
        add [g_hero_x], ax                      ; CS:D335  01067A01
        mov ax, [g_bezier_out_x]                ; CS:D339  A11601
        mov bx, [g_bezier_out_y]                ; CS:D33C  8B1E1801
        add ax, [si]                            ; CS:D340  0304
        add si, 2                               ; CS:D342  83C602
        add bx, [si]                            ; CS:D345  031C
        add si, 2                               ; CS:D347  83C602
        mov word ptr [g_barrier_step_budget], 6 ; CS:D34A  C706F0010600
        call loc_DBC6                           ; CS:D350  E87308
        pop word ptr [g_hero_y]                 ; CS:D353  8F067C01
        pop word ptr [g_hero_x]                 ; CS:D357  8F067A01
        pop bp                                  ; CS:D35B  5D
        pop si                                  ; CS:D35C  5E
        pop bx                                  ; CS:D35D  5B
        pop ax                                  ; CS:D35E  58
loc_D35F:
        mov cx, ax                              ; CS:D35F  8BC8
        shl ax, 1                               ; CS:D361  D1E0
        shl ax, 1                               ; CS:D363  D1E0
        mov si, 0DCA0h                          ; CS:D365  BEA0DC
        add si, ax                              ; CS:D368  03F0
        mov ax, [g_bezier_out_x]                ; CS:D36A  A11601
        mov bx, [g_bezier_out_y]                ; CS:D36D  8B1E1801
        add ax, [si]                            ; CS:D371  0304
        add bx, [si+2]                          ; CS:D373  035C02
        sub ax, [g_cam_x]                       ; CS:D376  2B060A00
        sub bx, [g_cam_y]                       ; CS:D37A  2B1E0C00
        add cx, 1E4h                            ; CS:D37E  81C1E401
        mov [bp+0], ax                          ; CS:D382  894600
        mov [bp+2], bx                          ; CS:D385  895E02
        mov word ptr [bp+0Ch], 10h              ; CS:D388  C7460C1000
        mov word ptr [bp+0Eh], 10h              ; CS:D38D  C7460E1000
        push bp                                 ; CS:D392  55
        mov [g_blit_x], ax                      ; CS:D393  A30400
        mov [g_blit_y], bx                      ; CS:D396  891E0600
        mov [g_blit_sprite_id], cx              ; CS:D39A  890E0800
        call gfx_thunk_blit_spr2                ; CS:D39E  E8CD61
        pop bp                                  ; CS:D3A1  5D
        ret                                     ; CS:D3A2  C3
loc_D3A3:
        mov di, 40B0h                           ; CS:D3A3  BFB040
        mov bx, [2E0h]                          ; CS:D3A6  8B1EE002
        mov ax, [ss:bx+di]                      ; CS:D3AA  368B01
        xchg al, ah                             ; CS:D3AD  86C4
        add bx, 100h                            ; CS:D3AF  81C30001
        mov dx, [ss:bx+di]                      ; CS:D3B3  368B11
        xchg dl, dh                             ; CS:D3B6  86D6
        neg dx                                  ; CS:D3B8  F7DA
        mov cl, 0Ah                             ; CS:D3BA  B10A
        sar ax, cl                              ; CS:D3BC  D3F8
        sar dx, cl                              ; CS:D3BE  D3FA
        mov cx, ax                              ; CS:D3C0  8BC8
        sar ax, 1                               ; CS:D3C2  D1F8
        add cx, ax                              ; CS:D3C4  03C8
        mov ax, dx                              ; CS:D3C6  8BC2
        sar ax, 1                               ; CS:D3C8  D1F8
        add dx, ax                              ; CS:D3CA  03D0
        add cx, [g_bezier_p0x]                  ; CS:D3CC  030E0601
        add dx, [g_bezier_p0y]                  ; CS:D3D0  03160801
        mov [g_bezier_p3x], cx                  ; CS:D3D4  890E1201
        mov [g_bezier_p3y], dx                  ; CS:D3D8  89161401
        mov bx, [2E2h]                          ; CS:D3DC  8B1EE202
        mov ax, [ss:bx+di]                      ; CS:D3E0  368B01
        xchg al, ah                             ; CS:D3E3  86C4
        add bx, 100h                            ; CS:D3E5  81C30001
        mov dx, [ss:bx+di]                      ; CS:D3E9  368B11
        xchg dl, dh                             ; CS:D3EC  86D6
        neg dx                                  ; CS:D3EE  F7DA
        mov cl, 0Bh                             ; CS:D3F0  B10B
        sar ax, cl                              ; CS:D3F2  D3F8
        sar dx, cl                              ; CS:D3F4  D3FA
        mov cx, ax                              ; CS:D3F6  8BC8
        add cx, [g_bezier_p0x]                  ; CS:D3F8  030E0601
        add dx, [g_bezier_p0y]                  ; CS:D3FC  03160801
        mov [g_bezier_p1x], cx                  ; CS:D400  890E0A01
        mov [g_bezier_p1y], dx                  ; CS:D404  89160C01
        mov bx, [2E4h]                          ; CS:D408  8B1EE402
        mov ax, [ss:bx+di]                      ; CS:D40C  368B01
        xchg al, ah                             ; CS:D40F  86C4
        add bx, 100h                            ; CS:D411  81C30001
        mov dx, [ss:bx+di]                      ; CS:D415  368B11
        xchg dl, dh                             ; CS:D418  86D6
        neg dx                                  ; CS:D41A  F7DA
        mov cl, 0Ah                             ; CS:D41C  B10A
        sar ax, cl                              ; CS:D41E  D3F8
        sar dx, cl                              ; CS:D420  D3FA
        mov cx, ax                              ; CS:D422  8BC8
        add cx, [g_bezier_p0x]                  ; CS:D424  030E0601
        add dx, [g_bezier_p0y]                  ; CS:D428  03160801
        mov [g_bezier_p2x], cx                  ; CS:D42C  890E0E01
        mov [g_bezier_p2y], dx                  ; CS:D430  89161001
        mov ax, [2E0h]                          ; CS:D434  A1E002
        add ax, [2E6h]                          ; CS:D437  0306E602
        cmp ax, 100h                            ; CS:D43B  3D0001
        jg loc_D444                             ; CS:D43E  7F04
        neg word ptr [2E6h]                     ; CS:D440  F71EE602
loc_D444:
        cmp ax, 258h                            ; CS:D444  3D5802
        jl loc_D44D                             ; CS:D447  7C04
        neg word ptr [2E6h]                     ; CS:D449  F71EE602
loc_D44D:
        mov [2E0h], ax                          ; CS:D44D  A3E002
        mov ax, [2E2h]                          ; CS:D450  A1E202
        add ax, [2E8h]                          ; CS:D453  0306E802
        cmp ax, 100h                            ; CS:D457  3D0001
        jg loc_D460                             ; CS:D45A  7F04
        neg word ptr [2E8h]                     ; CS:D45C  F71EE802
loc_D460:
        cmp ax, 258h                            ; CS:D460  3D5802
        jl loc_D469                             ; CS:D463  7C04
        neg word ptr [2E8h]                     ; CS:D465  F71EE802
loc_D469:
        mov [2E2h], ax                          ; CS:D469  A3E202
        mov ax, [2E4h]                          ; CS:D46C  A1E402
        add ax, [2EAh]                          ; CS:D46F  0306EA02
        cmp ax, 100h                            ; CS:D473  3D0001
        jg loc_D47C                             ; CS:D476  7F04
        neg word ptr [2EAh]                     ; CS:D478  F71EEA02
loc_D47C:
        cmp ax, 258h                            ; CS:D47C  3D5802
        jl loc_D485                             ; CS:D47F  7C04
        neg word ptr [2EAh]                     ; CS:D481  F71EEA02
loc_D485:
        mov [2E4h], ax                          ; CS:D485  A3E402
        ret                                     ; CS:D488  C3
        mov di, 48E0h                           ; CS:D489  BFE048
        mov cx, 320h                            ; CS:D48C  B92003
        push ss                                 ; CS:D48F  16
        pop es                                  ; CS:D490  07
loc_D491:
        mov ax, [es:di]                         ; CS:D491  268B05
        xchg al, ah                             ; CS:D494  86C4
        shr ax, 1                               ; CS:D496  D1E8
        stosw                                   ; CS:D498  AB
        loop loc_D491                           ; CS:D499  E2F6
        ret                                     ; CS:D49B  C3
loc_D49C:
        cmp word ptr [2D4h], 0FFFFh             ; CS:D49C  833ED402FF
        jl loc_D508                             ; CS:D4A1  7C65
        sub di, di                              ; CS:D4A3  2BFF
        mov bp, 4890h                           ; CS:D4A5  BD9048
loc_D4A8:
        mov ax, [g_bezier_out_x]                ; CS:D4A8  A11601
        mov [2F2h], ax                          ; CS:D4AB  A3F202
        mov ax, [g_bezier_out_y]                ; CS:D4AE  A11801
        mov [2F4h], ax                          ; CS:D4B1  A3F402
        call loc_D530                           ; CS:D4B4  E87900
        mov ax, [g_bezier_out_x]                ; CS:D4B7  A11601
        mov bx, [g_bezier_out_y]                ; CS:D4BA  8B1E1801
        sub ax, [g_cam_x]                       ; CS:D4BE  2B060A00
        sub bx, [g_cam_y]                       ; CS:D4C2  2B1E0C00
        mov cx, 1C5h                            ; CS:D4C6  B9C501
        cmp word ptr [2D4h], 0                  ; CS:D4C9  833ED40200
        js loc_D509                             ; CS:D4CE  7839
        mov [bp+0], ax                          ; CS:D4D0  894600
        add bp, 2                               ; CS:D4D3  83C502
        mov [bp+0], bx                          ; CS:D4D6  895E00
        add bp, 2                               ; CS:D4D9  83C502
loc_D4DC:
        push si                                 ; CS:D4DC  56
        push di                                 ; CS:D4DD  57
        push bp                                 ; CS:D4DE  55
        mov [g_blit_x], ax                      ; CS:D4DF  A30400
        mov [g_blit_y], bx                      ; CS:D4E2  891E0600
        mov [g_blit_sprite_id], cx              ; CS:D4E6  890E0800
        call gfx_thunk_blit_spr2                ; CS:D4EA  E88160
        pop bp                                  ; CS:D4ED  5D
        pop di                                  ; CS:D4EE  5F
        pop si                                  ; CS:D4EF  5E
        sub ax, ax                              ; CS:D4F0  2BC0
        add di, 14h                             ; CS:D4F2  83C714
        cmp di, 0C8h                            ; CS:D4F5  81FFC800
        jl loc_D4A8                             ; CS:D4F9  7CAD
        cmp word ptr [2D4h], 0                  ; CS:D4FB  833ED40200
        jns loc_D508                            ; CS:D500  7906
        mov word ptr [2D4h], 0FFFEh             ; CS:D502  C706D402FEFF
loc_D508:
        ret                                     ; CS:D508  C3
loc_D509:
        mov [g_blit_sprite_id], cx              ; CS:D509  890E0800
        mov cx, ax                              ; CS:D50D  8BC8
        mov dx, bx                              ; CS:D50F  8BD3
        sub cx, [bp+0]                          ; CS:D511  2B4E00
        add bp, 2                               ; CS:D514  83C502
        sub dx, [bp+0]                          ; CS:D517  2B5600
        add bp, 2                               ; CS:D51A  83C502
        sub ax, 2                               ; CS:D51D  2D0200
        sub ax, 2                               ; CS:D520  2D0200
        push si                                 ; CS:D523  56
        push bp                                 ; CS:D524  55
        call sub_A633                           ; CS:D525  E80BD1
        pop bp                                  ; CS:D528  5D
        pop si                                  ; CS:D529  5E
        mov cx, [g_blit_sprite_id]              ; CS:D52A  8B0E0800
        jmp short loc_D4DC                      ; CS:D52E  EBAC
loc_D530:
        mov si, 48E0h                           ; CS:D530  BEE048
        push bp                                 ; CS:D533  55
        CALL_GFX GFX_LOGIC_BEZIER               ; CS:D534  36FF1EE652  | SS:52E6h
        pop bp                                  ; CS:D539  5D
        ret                                     ; CS:D53A  C3
        call loc_D778                           ; CS:D53B  E83A02
        push ax                                 ; CS:D53E  50
        push bx                                 ; CS:D53F  53
        push cx                                 ; CS:D540  51
        call loc_D609                           ; CS:D541  E8C500
        pop cx                                  ; CS:D544  59
        pop bx                                  ; CS:D545  5B
        pop ax                                  ; CS:D546  58
        push ax                                 ; CS:D547  50
        push bx                                 ; CS:D548  53
        push cx                                 ; CS:D549  51
        call loc_D6DE                           ; CS:D54A  E89101
        pop cx                                  ; CS:D54D  59
        pop bx                                  ; CS:D54E  5B
        pop ax                                  ; CS:D54F  58
        call loc_D83F                           ; CS:D550  E8EC02
        call loc_D5C0                           ; CS:D553  E86A00
        ret                                     ; CS:D556  C3

smc_gate_D557:
        ret                                     ; CS:D557  C3
        mov ax, [g_guardian_x]                  ; CS:D558  A18C02
        mov bx, [g_guardian_y]                  ; CS:D55B  8B1E8E02
        mov cx, [g_guardian_frame]              ; CS:D55F  8B0E9002
        mov dx, 29h                             ; CS:D563  BA2900
        cmp cx, 20h                             ; CS:D566  83F920
        jl loc_D56E                             ; CS:D569  7C03
        mov dx, 2Bh                             ; CS:D56B  BA2B00
loc_D56E:
        mov cx, dx                              ; CS:D56E  8BCA
        add bx, [2CCh]                          ; CS:D570  031ECC02
        cmp bx, 70h                             ; CS:D574  83FB70
        jl loc_D584                             ; CS:D577  7C0B
        mov bx, 70h                             ; CS:D579  BB7000
        mov word ptr [2CCh], 0                  ; CS:D57C  C706CC020000
        jmp short loc_D595                      ; CS:D582  EB11
loc_D584:
        inc word ptr [2CCh]                     ; CS:D584  FF06CC02
        cmp word ptr [2CCh], 10h                ; CS:D588  833ECC0210
        jl loc_D595                             ; CS:D58D  7C06
        mov word ptr [2CCh], 10h                ; CS:D58F  C706CC021000
loc_D595:
        mov [g_guardian_y], bx                  ; CS:D595  891E8E02
        add cx, 1C2h                            ; CS:D599  81C1C201
        sub ax, [g_cam_x]                       ; CS:D59D  2B060A00
        sub bx, [g_cam_y]                       ; CS:D5A1  2B1E0C00
        mov [g_blit_x], ax                      ; CS:D5A5  A30400
        mov [g_blit_y], bx                      ; CS:D5A8  891E0600
        mov [g_blit_sprite_id], cx              ; CS:D5AC  890E0800
        call gfx_thunk_blit_spr1                ; CS:D5B0  E8B65F
        inc word ptr [g_blit_sprite_id]         ; CS:D5B3  FF060800
        add word ptr [g_blit_x], 20h            ; CS:D5B7  8306040020
        call gfx_thunk_blit_spr1                ; CS:D5BC  E8AA5F
        ret                                     ; CS:D5BF  C3
loc_D5C0:
        mov ax, [g_guardian_x]                  ; CS:D5C0  A18C02
        add ax, 0Ch                             ; CS:D5C3  050C00
        mov bx, [g_guardian_y]                  ; CS:D5C6  8B1E8E02
        mov word ptr [1E2h], 28h                ; CS:D5CA  C706E2012800
        mov word ptr [1E4h], 58h                ; CS:D5D0  C706E4015800
        mov bp, [g_guardian_hp]                 ; CS:D5D6  8B2E8A02
        call loc_A9E4                           ; CS:D5DA  E807D4
        mov [g_guardian_hp], bp                 ; CS:D5DD  892E8A02
        or bp, bp                               ; CS:D5E1  0BED
        jns loc_D5FB                            ; CS:D5E3  7916
        call guardian_w1_death                  ; CS:D5E5  E83B03
        mov byte ptr [cs:smc_gate_D557], 90h    ; CS:D5E8  2EC60657D590  | SMC -> smc_gate_D557
        mov word ptr [2CCh], 0                  ; CS:D5EE  C706CC020000
        call loc_D5FC                           ; CS:D5F4  E80500
        inc byte ptr [g_difficulty_scalar]      ; CS:D5F7  FE066503
loc_D5FB:
        ret                                     ; CS:D5FB  C3
loc_D5FC:
        mov ax, 220h                            ; CS:D5FC  B82002
        mov bx, 80h                             ; CS:D5FF  BB8000
        mov cx, 1Fh                             ; CS:D602  B91F00
        call item_popup_spawn                   ; CS:D605  E857E9
        ret                                     ; CS:D608  C3
loc_D609:
        mov cx, 0Fh                             ; CS:D609  B90F00
        mov si, 0D030h                          ; CS:D60C  BE30D0
loc_D60F:
        cmp word ptr [si+6], 0                  ; CS:D60F  837C0600
        jns loc_D618                            ; CS:D613  7903
        jmp loc_D6A1                            ; CS:D615  E98900
loc_D618:
        mov ax, [si]                            ; CS:D618  8B04
        mov bx, [si+2]                          ; CS:D61A  8B5C02
        add ax, [si+4]                          ; CS:D61D  034404
        add bx, [si+8]                          ; CS:D620  035C08
        mov bp, [si+6]                          ; CS:D623  8B6C06
        mov [si], ax                            ; CS:D626  8904
        mov [si+2], bx                          ; CS:D628  895C02
        inc word ptr [si+8]                     ; CS:D62B  FF4408
        cmp byte ptr [g_tick_flip], 0           ; CS:D62E  803E6C0300
        jnz loc_D63C                            ; CS:D633  7507
        inc word ptr [si+6]                     ; CS:D635  FF4406
        and word ptr [si+6], 3                  ; CS:D638  83640603
loc_D63C:
        sub ax, [g_cam_x]                       ; CS:D63C  2B060A00
        sub bx, [g_cam_y]                       ; CS:D640  2B1E0C00
        cmp bx, 0C0h                            ; CS:D644  81FBC000
        jl loc_D651                             ; CS:D648  7C07
        mov word ptr [si+6], 0FFFFh             ; CS:D64A  C74406FFFF
        jmp short loc_D6A1                      ; CS:D64F  EB50
loc_D651:
        push si                                 ; CS:D651  56
        push cx                                 ; CS:D652  51
        add bp, 1D7h                            ; CS:D653  81C5D701
        mov [g_blit_x], ax                      ; CS:D657  A30400
        mov [g_blit_y], bx                      ; CS:D65A  891E0600
        mov [g_blit_sprite_id], bp              ; CS:D65E  892E0800
        call gfx_thunk_blit_spr1                ; CS:D662  E8045F
        pop cx                                  ; CS:D665  59
        pop si                                  ; CS:D666  5E
        lea bp, [si+6]                          ; CS:D667  8D6C06
        mov ax, [g_blit_x]                      ; CS:D66A  A10400
        mov bx, [g_blit_y]                      ; CS:D66D  8B1E0600
        add ax, 0Ch                             ; CS:D671  050C00
        add bx, 0Ch                             ; CS:D674  83C30C
        push si                                 ; CS:D677  56
        push cx                                 ; CS:D678  51
        call loc_DB4E                           ; CS:D679  E8D204
        pop cx                                  ; CS:D67C  59
        pop si                                  ; CS:D67D  5E
        cmp word ptr [si+6], 0                  ; CS:D67E  837C0600
        jns loc_D6A1                            ; CS:D682  791D
        sub word ptr [g_hero_hp], 2             ; CS:D684  832E920102
        push si                                 ; CS:D689  56
        push cx                                 ; CS:D68A  51
        mov ax, [g_blit_x]                      ; CS:D68B  A10400
        mov bx, [g_blit_y]                      ; CS:D68E  8B1E0600
        call loc_D6AC                           ; CS:D692  E81700
        mov ax, [g_blit_x]                      ; CS:D695  A10400
        mov bx, [g_blit_y]                      ; CS:D698  8B1E0600
        call loc_D6AC                           ; CS:D69C  E80D00
        pop cx                                  ; CS:D69F  59
        pop si                                  ; CS:D6A0  5E
loc_D6A1:
        add si, 0Ah                             ; CS:D6A1  83C60A
        loop loc_D6A8                           ; CS:D6A4  E202
        jmp short loc_D6AB                      ; CS:D6A6  EB03
loc_D6A8:
        jmp loc_D60F                            ; CS:D6A8  E964FF
loc_D6AB:
        ret                                     ; CS:D6AB  C3
loc_D6AC:
        push ax                                 ; CS:D6AC  50
        call 3836h                              ; CS:D6AD  E88661
        and ax, 0Fh                             ; CS:D6B0  250F00
        sub ax, 8                               ; CS:D6B3  2D0800
        add bx, ax                              ; CS:D6B6  03D8
        call 3836h                              ; CS:D6B8  E87B61
        and ax, 7                               ; CS:D6BB  250700
        sub ax, 4                               ; CS:D6BE  2D0400
        mov cx, ax                              ; CS:D6C1  8BC8
        call 3836h                              ; CS:D6C3  E87061
        and ax, 7                               ; CS:D6C6  250700
        sub ax, 4                               ; CS:D6C9  2D0400
        mov dx, ax                              ; CS:D6CC  8BD0
        call 3836h                              ; CS:D6CE  E86561
        and ax, 0Fh                             ; CS:D6D1  250F00
        sub ax, 8                               ; CS:D6D4  2D0800
        pop bp                                  ; CS:D6D7  5D
        add ax, bp                              ; CS:D6D8  03C5
        call sub_A633                           ; CS:D6DA  E856CF
        ret                                     ; CS:D6DD  C3
loc_D6DE:
        cmp word ptr [2CEh], 0                  ; CS:D6DE  833ECE0200
        jz loc_D6EF                             ; CS:D6E3  740A
        cmp cx, 1Dh                             ; CS:D6E5  83F91D
        jz loc_D6F0                             ; CS:D6E8  7406
        cmp cx, 27h                             ; CS:D6EA  83F927
        jz loc_D736                             ; CS:D6ED  7447
loc_D6EF:
        ret                                     ; CS:D6EF  C3
loc_D6F0:
        call loc_D765                           ; CS:D6F0  E87200
        or bp, bp                               ; CS:D6F3  0BED
        js loc_D6EF                             ; CS:D6F5  78F8
        mov ax, [g_guardian_x]                  ; CS:D6F7  A18C02
        mov bx, [g_guardian_y]                  ; CS:D6FA  8B1E8E02
        add ax, 3                               ; CS:D6FE  050300
        add bx, 13h                             ; CS:D701  83C313
        mov [di], ax                            ; CS:D704  8905
        mov [di+2], bx                          ; CS:D706  895D02
        mov word ptr [di+4], 0FFF8h             ; CS:D709  C74504F8FF
        mov word ptr [di+6], 2                  ; CS:D70E  C745060200
        call 3836h                              ; CS:D713  E82061
        and ax, 2                               ; CS:D716  250200
        dec ax                                  ; CS:D719  48
        mov [di+8], ax                          ; CS:D71A  894508
loc_D71D:
        cmp byte ptr [85h], 2                   ; CS:D71D  803E850002
        jz loc_D72D                             ; CS:D722  7409
        push ax                                 ; CS:D724  50
        mov ax, 0B26h                           ; CS:D725  B8260B
        call snd_play_sfx_thunk                 ; CS:D728  E89F4B
        pop ax                                  ; CS:D72B  58
        ret                                     ; CS:D72C  C3
loc_D72D:
        push ax                                 ; CS:D72D  50
        mov ax, 6429h                           ; CS:D72E  B82964
        call snd_play_sfx_thunk                 ; CS:D731  E8964B
        pop ax                                  ; CS:D734  58
        ret                                     ; CS:D735  C3
loc_D736:
        call loc_D765                           ; CS:D736  E82C00
        or bp, bp                               ; CS:D739  0BED
        js loc_D6EF                             ; CS:D73B  78B2
        mov ax, [g_guardian_x]                  ; CS:D73D  A18C02
        mov bx, [g_guardian_y]                  ; CS:D740  8B1E8E02
        add ax, 1Dh                             ; CS:D744  051D00
        add bx, 13h                             ; CS:D747  83C313
        mov [di], ax                            ; CS:D74A  8905
        mov [di+2], bx                          ; CS:D74C  895D02
        mov word ptr [di+4], 8                  ; CS:D74F  C745040800
        mov word ptr [di+6], 2                  ; CS:D754  C745060200
        call 3836h                              ; CS:D759  E8DA60
        and ax, 2                               ; CS:D75C  250200
        dec ax                                  ; CS:D75F  48
        mov [di+8], ax                          ; CS:D760  894508
        jmp short loc_D71D                      ; CS:D763  EBB8
loc_D765:
        mov di, 0D030h                          ; CS:D765  BF30D0
        mov bp, 0Fh                             ; CS:D768  BD0F00
loc_D76B:
        cmp word ptr [di+6], 0                  ; CS:D76B  837D0600
        js loc_D777                             ; CS:D76F  7806
        add di, 0Ah                             ; CS:D771  83C70A
        dec bp                                  ; CS:D774  4D
        jns loc_D76B                            ; CS:D775  79F4
loc_D777:
        ret                                     ; CS:D777  C3
loc_D778:
        cmp word ptr [g_guardian_hp], 0         ; CS:D778  833E8A0200
        jns loc_D782                            ; CS:D77D  7903
        jmp loc_D922                            ; CS:D77F  E9A001
loc_D782:
        mov ax, [g_guardian_x]                  ; CS:D782  A18C02
        mov bx, [g_guardian_y]                  ; CS:D785  8B1E8E02
        mov cx, [g_guardian_frame]              ; CS:D789  8B0E9002
        mov word ptr [2CEh], 1                  ; CS:D78D  C706CE020100
        cmp cx, 1Dh                             ; CS:D793  83F91D
        jz loc_D79D                             ; CS:D796  7405
        cmp cx, 27h                             ; CS:D798  83F927
        jnz loc_D7A3                            ; CS:D79B  7506
loc_D79D:
        mov word ptr [2CEh], 0                  ; CS:D79D  C706CE020000
loc_D7A3:
        mov bp, [g_guardian_script_ptr]         ; CS:D7A3  8B2E9202
loc_D7A7:
        mov cl, [bp+0]                          ; CS:D7A7  8A4E00
        mov dl, [bp+1]                          ; CS:D7AA  8A5601
        mov dh, [bp+2]                          ; CS:D7AD  8A7602
        add bp, 3                               ; CS:D7B0  83C503
        push ax                                 ; CS:D7B3  50
        mov al, cl                              ; CS:D7B4  8AC1
        cbw                                     ; CS:D7B6  98
        mov cx, ax                              ; CS:D7B7  8BC8
        pop ax                                  ; CS:D7B9  58
        cmp [g_guardian_frame], cx              ; CS:D7BA  390E9002
        jz loc_D7D7                             ; CS:D7BE  7417
        cmp cx, 0                               ; CS:D7C0  83F900
        jz loc_D7CF                             ; CS:D7C3  740A
        cmp cx, 19h                             ; CS:D7C5  83F919
        jz loc_D7CF                             ; CS:D7C8  7405
        cmp cx, 8                               ; CS:D7CA  83F908
        jnz loc_D7D7                            ; CS:D7CD  7508
loc_D7CF:
        push ax                                 ; CS:D7CF  50
        mov ax, 2839h                           ; CS:D7D0  B83928
        call snd_play_sfx_thunk                 ; CS:D7D3  E8F44A
        pop ax                                  ; CS:D7D6  58
loc_D7D7:
        cmp cl, 0FFh                            ; CS:D7D7  80F9FF
        jg loc_D806                             ; CS:D7DA  7F2A
        cmp cl, 0FDh                            ; CS:D7DC  80F9FD
        jnz loc_D7FB                            ; CS:D7DF  751A
        mov word ptr [2D2h], 8                  ; CS:D7E1  C706D2020800
        sub word ptr [270h], 8                  ; CS:D7E7  832E700208
        sub word ptr [g_hero_y], 10h            ; CS:D7EC  832E7C0110
        push ax                                 ; CS:D7F1  50
        mov ax, 4B39h                           ; CS:D7F2  B8394B
        call snd_play_sfx_thunk                 ; CS:D7F5  E8D24A
        pop ax                                  ; CS:D7F8  58
        jmp short loc_D7A7                      ; CS:D7F9  EBAC
loc_D7FB:
        cmp ax, [g_hero_x]                      ; CS:D7FB  3B067A01
        jg loc_D7A7                             ; CS:D7FF  7FA6
        sub bp, 5Dh                             ; CS:D801  83ED5D
        jmp short loc_D7A7                      ; CS:D804  EBA1
loc_D806:
        sub ch, ch                              ; CS:D806  2AED
        push ax                                 ; CS:D808  50
        mov al, dh                              ; CS:D809  8AC6
        cbw                                     ; CS:D80B  98
        add bx, ax                              ; CS:D80C  03D8
        mov [g_guardian_y], bx                  ; CS:D80E  891E8E02
        mov al, dl                              ; CS:D812  8AC2
        cbw                                     ; CS:D814  98
        mov dx, ax                              ; CS:D815  8BD0
        pop ax                                  ; CS:D817  58
        add ax, dx                              ; CS:D818  03C2
        cmp ax, 60h                             ; CS:D81A  3D6000
        jg loc_D822                             ; CS:D81D  7F03
        mov ax, 60h                             ; CS:D81F  B86000
loc_D822:
        cmp ax, 2C0h                            ; CS:D822  3DC002
        jng loc_D82A                            ; CS:D825  7E03
        mov ax, 2C0h                            ; CS:D827  B8C002
loc_D82A:
        mov [g_guardian_x], ax                  ; CS:D82A  A38C02
        cmp byte ptr [bp+0], 0FFh               ; CS:D82D  807E00FF
        jnz loc_D836                            ; CS:D831  7503
        mov bp, 5468h                           ; CS:D833  BD6854
loc_D836:
        mov [g_guardian_frame], cx              ; CS:D836  890E9002
        mov [g_guardian_script_ptr], bp         ; CS:D83A  892E9202
        ret                                     ; CS:D83E  C3
loc_D83F:
        sub ax, [g_cam_x]                       ; CS:D83F  2B060A00
        sub bx, [g_cam_y]                       ; CS:D843  2B1E0C00
        add cx, 1C2h                            ; CS:D847  81C1C201
        mov [g_blit_x], ax                      ; CS:D84B  A30400
        mov [g_blit_y], bx                      ; CS:D84E  891E0600
        mov [g_blit_sprite_id], cx              ; CS:D852  890E0800
        call gfx_thunk_blit_spr1                ; CS:D856  E8105D
        inc word ptr [g_blit_sprite_id]         ; CS:D859  FF060800
        add word ptr [g_blit_x], 20h            ; CS:D85D  8306040020
        call gfx_thunk_blit_spr1                ; CS:D862  E8045D
        ret                                     ; CS:D865  C3

; -----------------------------------------------------------------------------
; guardian_w1_driver / guardian_w1_death  (CS:0xD866-0xD9C9)
; World-1 guardian driver (script SS:0x53C2, 1500 HP, spit mover at smc_gate_DA62)
; and death sequence (7 bursts, 10-item treasure burst, clears g_guardian_gate).
; Ref: docs/guardians.md [PROVEN]
; -----------------------------------------------------------------------------
guardian_w1_driver:
        cmp word ptr [g_guardian_hp], 0         ; CS:D866  833E8A0200
        jns loc_D870                            ; CS:D86B  7903
        jmp loc_D922                            ; CS:D86D  E9B200
loc_D870:
        mov bp, [g_guardian_x]                  ; CS:D870  8B2E8C02
        mov ax, bp                              ; CS:D874  8BC5
        mov bx, [g_guardian_y]                  ; CS:D876  8B1E8E02
        mov cx, [g_guardian_frame]              ; CS:D87A  8B0E9002
        cmp byte ptr [g_tick_flip], 0           ; CS:D87E  803E6C0300
        jnz loc_D8AD                            ; CS:D883  7528
        mov si, [g_guardian_script_ptr]         ; CS:D885  8B369202
        mov cl, [ss:si]                         ; CS:D889  368A0C
        inc si                                  ; CS:D88C  46
        mov dl, [ss:si]                         ; CS:D88D  368A14
        inc si                                  ; CS:D890  46
        mov al, dl                              ; CS:D891  8AC2
        cbw                                     ; CS:D893  98
        add ax, bp                              ; CS:D894  03C5
        mov [g_guardian_x], ax                  ; CS:D896  A38C02
        cmp byte ptr [ss:si], 0                 ; CS:D899  36803C00
        jns loc_D8A2                            ; CS:D89D  7903
        mov si, 53C2h                           ; CS:D89F  BEC253
loc_D8A2:
        mov [g_guardian_script_ptr], si         ; CS:D8A2  89369202
        cmp cx, 10h                             ; CS:D8A6  83F910
        jnz loc_D8AD                            ; CS:D8A9  7502
        jmp short loc_D8B5                      ; CS:D8AB  EB08
loc_D8AD:
        cmp cx, 10h                             ; CS:D8AD  83F910
        jnz loc_D8B5                            ; CS:D8B0  7503
        call loc_D9F8                           ; CS:D8B2  E84301
loc_D8B5:
        cmp cx, 3                               ; CS:D8B5  83F903
        jz loc_D8C4                             ; CS:D8B8  740A
        cmp cx, 0Ah                             ; CS:D8BA  83F90A
        jz loc_D8C4                             ; CS:D8BD  7405
        cmp cx, 9                               ; CS:D8BF  83F909
        jnz loc_D8CC                            ; CS:D8C2  7508
loc_D8C4:
        push ax                                 ; CS:D8C4  50
        mov ax, 1E39h                           ; CS:D8C5  B8391E
        call snd_play_sfx_thunk                 ; CS:D8C8  E8FF49
        pop ax                                  ; CS:D8CB  58
loc_D8CC:
        cmp cx, 0Eh                             ; CS:D8CC  83F90E
        jnz loc_D8D1                            ; CS:D8CF  7500
loc_D8D1:
        mov [g_guardian_frame], cx              ; CS:D8D1  890E9002
        shl cx, 1                               ; CS:D8D5  D1E1
        add cx, 1C2h                            ; CS:D8D7  81C1C201
        mov [g_blit_sprite_id], cx              ; CS:D8DB  890E0800
        sub ax, [g_cam_x]                       ; CS:D8DF  2B060A00
        sub bx, [g_cam_y]                       ; CS:D8E3  2B1E0C00
        mov [g_blit_x], ax                      ; CS:D8E7  A30400
        mov [g_blit_y], bx                      ; CS:D8EA  891E0600
        call gfx_thunk_blit_spr1                ; CS:D8EE  E8785C
        add word ptr [g_blit_x], 20h            ; CS:D8F1  8306040020
        inc word ptr [g_blit_sprite_id]         ; CS:D8F6  FF060800
        call gfx_thunk_blit_spr1                ; CS:D8FA  E86C5C
        mov ax, [g_guardian_x]                  ; CS:D8FD  A18C02
        add ax, 10h                             ; CS:D900  051000
        mov bx, [g_guardian_y]                  ; CS:D903  8B1E8E02
        mov word ptr [1E2h], 30h                ; CS:D907  C706E2013000
        mov word ptr [1E4h], 60h                ; CS:D90D  C706E4016000
        mov bp, [g_guardian_hp]                 ; CS:D913  8B2E8A02
        call loc_A9E4                           ; CS:D917  E8CAD0
        mov [g_guardian_hp], bp                 ; CS:D91A  892E8A02
        or bp, bp                               ; CS:D91E  0BED
        js guardian_w1_death                    ; CS:D920  7801
loc_D922:
        ret                                     ; CS:D922  C3

guardian_w1_death:
        mov cx, 7                               ; CS:D923  B90700
        mov byte ptr [34Dh], 0                  ; CS:D926  C6064D0300
loc_D92B:
        call 3836h                              ; CS:D92B  E8085F
        and ax, 3Fh                             ; CS:D92E  253F00
        add ax, 10h                             ; CS:D931  051000
        mov bx, ax                              ; CS:D934  8BD8
        call 3836h                              ; CS:D936  E8FD5E
        and ax, 3Fh                             ; CS:D939  253F00
        add ax, [g_guardian_x]                  ; CS:D93C  03068C02
        add bx, [g_guardian_y]                  ; CS:D940  031E8E02
        push cx                                 ; CS:D944  51
        call starburst_potion_launch            ; CS:D945  E819CB
        pop cx                                  ; CS:D948  59
        loop loc_D92B                           ; CS:D949  E2E0
        mov byte ptr [374h], 0FCh               ; CS:D94B  C6067403FC
        mov byte ptr [g_guardian_gate], 0       ; CS:D950  C606340000
        mov bx, [g_guardian_x]                  ; CS:D955  8B1E8C02
        add bx, 18h                             ; CS:D959  83C318
        mov dx, [g_guardian_y]                  ; CS:D95C  8B168E02
        add dx, 28h                             ; CS:D960  83C228
        mov cx, 0Ah                             ; CS:D963  B90A00
        mov di, 0B654h                          ; CS:D966  BF54B6
        mov si, 0D90Eh                          ; CS:D969  BE0ED9
        push ds                                 ; CS:D96C  1E
        pop es                                  ; CS:D96D  07
        call loc_D992                           ; CS:D96E  E82100
        mov al, [g_world_num]                   ; CS:D971  A04200
        add al, al                              ; CS:D974  02C0
        shl al, 1                               ; CS:D976  D0E0
        mov [3BEh], al                          ; CS:D978  A2BE03
        shl ax, 1                               ; CS:D97B  D1E0
        shl ax, 1                               ; CS:D97D  D1E0
        add [3BEh], al                          ; CS:D97F  0006BE03
        mov byte ptr [cs:smc_gate_D9CA], 90h    ; CS:D983  2EC606CAD990  | SMC -> smc_gate_D9CA
        push ax                                 ; CS:D989  50
        mov ax, 6422h                           ; CS:D98A  B82264
        call snd_play_sfx_thunk                 ; CS:D98D  E83A49
        pop ax                                  ; CS:D990  58
        ret                                     ; CS:D991  C3
loc_D992:
        mov [di], bx                            ; CS:D992  891D
        add di, 2                               ; CS:D994  83C702
        mov [di], dx                            ; CS:D997  8915
        add di, 2                               ; CS:D999  83C702
        call 3836h                              ; CS:D99C  E8975E
        mov bp, ax                              ; CS:D99F  8BE8
        and bp, 7                               ; CS:D9A1  83E507
        inc bp                                  ; CS:D9A4  45
        test ax, 80h                            ; CS:D9A5  A98000
        jz loc_D9AC                             ; CS:D9A8  7402
        neg bp                                  ; CS:D9AA  F7DD
loc_D9AC:
        mov [di], bp                            ; CS:D9AC  892D
        add di, 2                               ; CS:D9AE  83C702
        call 3836h                              ; CS:D9B1  E8825E
        and ax, 7                               ; CS:D9B4  250700
        add ax, 3                               ; CS:D9B7  050300
        neg ax                                  ; CS:D9BA  F7D8
        mov [di], ax                            ; CS:D9BC  8905
        add di, 2                               ; CS:D9BE  83C702
        movsw                                   ; CS:D9C1  A5
        loop loc_D992                           ; CS:D9C2  E2CE
        mov byte ptr [397h], 1                  ; CS:D9C4  C606970301
        ret                                     ; CS:D9C9  C3

smc_gate_D9CA:
        ret                                     ; CS:D9CA  C3
        mov dx, 5                               ; CS:D9CB  BA0500
        clc                                     ; CS:D9CE  F8
        call 0C8Bh                              ; CS:D9CF  E8B932
        dec byte ptr [3BEh]                     ; CS:D9D2  FE0EBE03
        jnz loc_D9F7                            ; CS:D9D6  751F
        mov byte ptr [cs:smc_gate_D9CA], 0C3h   ; CS:D9D8  2EC606CAD9C3  | SMC -> smc_gate_D9CA
        CALL_SND SND_FADE_OUT                   ; CS:D9DE  36FF1E1253  | SS:5312h
        mov al, [g_world_num]                   ; CS:D9E3  A04200
        dec al                                  ; CS:D9E6  FEC8
        CALL_SND SND_SELECT_MUSIC_CTX           ; CS:D9E8  36FF1E2653  | SS:5326h
        mov al, 80h                             ; CS:D9ED  B080
        call 370h                               ; CS:D9EF  E87E29
        CALL_SND SND_MUSIC_ON                   ; CS:D9F2  36FF1E0E53  | SS:530Eh
loc_D9F7:
        ret                                     ; CS:D9F7  C3
loc_D9F8:
        push ax                                 ; CS:D9F8  50
        mov ax, 4B41h                           ; CS:D9F9  B8414B
        call snd_play_sfx_thunk                 ; CS:D9FC  E8CB48
        pop ax                                  ; CS:D9FF  58
        mov di, 0D030h                          ; CS:DA00  BF30D0
        push cx                                 ; CS:DA03  51
        mov cx, 0Fh                             ; CS:DA04  B90F00
loc_DA07:
        cmp word ptr [di+6], 0                  ; CS:DA07  837D0600
        js loc_DA14                             ; CS:DA0B  7807
        add di, 0Ah                             ; CS:DA0D  83C70A
        loop loc_DA07                           ; CS:DA10  E2F5
        pop cx                                  ; CS:DA12  59
        ret                                     ; CS:DA13  C3
loc_DA14:
        mov cx, [g_guardian_x]                  ; CS:DA14  8B0E8C02
        mov [di], cx                            ; CS:DA18  890D
        mov cx, [g_guardian_y]                  ; CS:DA1A  8B0E8E02
        add cx, 16h                             ; CS:DA1E  83C116
        mov [di+2], cx                          ; CS:DA21  894D02
        mov word ptr [di+4], 8                  ; CS:DA24  C745040800
        mov word ptr [di+6], 0                  ; CS:DA29  C745060000
        mov word ptr [di+8], 0FFFAh             ; CS:DA2E  C74508FAFF
        pop cx                                  ; CS:DA33  59
        ret                                     ; CS:DA34  C3
loc_DA35:
        mov di, 0D030h                          ; CS:DA35  BF30D0
        push cx                                 ; CS:DA38  51
        mov cx, 0Fh                             ; CS:DA39  B90F00
loc_DA3C:
        cmp word ptr [di+6], 0                  ; CS:DA3C  837D0600
        js loc_DA4A                             ; CS:DA40  7808
        add di, 0Ah                             ; CS:DA42  83C70A
        loop loc_DA3C                           ; CS:DA45  E2F5
        pop cx                                  ; CS:DA47  59
        stc                                     ; CS:DA48  F9
        ret                                     ; CS:DA49  C3
loc_DA4A:
        mov [di], ax                            ; CS:DA4A  8905
        mov [di+2], bx                          ; CS:DA4C  895D02
        mov bp, [si+4]                          ; CS:DA4F  8B6C04
        mov [di+4], bp                          ; CS:DA52  896D04
        mov word ptr [di+8], 0FFFAh             ; CS:DA55  C74508FAFF
        mov word ptr [di+6], 0                  ; CS:DA5A  C745060000
        pop cx                                  ; CS:DA5F  59
        clc                                     ; CS:DA60  F8
        ret                                     ; CS:DA61  C3

smc_gate_DA62:
        ret                                     ; CS:DA62  C3
        mov si, 0D030h                          ; CS:DA63  BE30D0
        mov cx, 0Fh                             ; CS:DA66  B90F00
loc_DA69:
        push cx                                 ; CS:DA69  51
        cmp word ptr [si+6], 0                  ; CS:DA6A  837C0600
        jns loc_DA73                            ; CS:DA6E  7903
        jmp loc_DB3B                            ; CS:DA70  E9C800
loc_DA73:
        mov ax, [si]                            ; CS:DA73  8B04
        mov bx, [si+2]                          ; CS:DA75  8B5C02
        add ax, [si+8]                          ; CS:DA78  034408
        add bx, [si+4]                          ; CS:DA7B  035C04
        inc word ptr [si+4]                     ; CS:DA7E  FF4404
        cmp word ptr [si+4], 0                  ; CS:DA81  837C0400
        js loc_DAF1                             ; CS:DA85  786A
        mov bp, 5004h                           ; CS:DA87  BD0450
        mov dx, ax                              ; CS:DA8A  8BD0
        sar dx, 1                               ; CS:DA8C  D1FA
        sar dx, 1                               ; CS:DA8E  D1FA
        sar dx, 1                               ; CS:DA90  D1FA
        sar dx, 1                               ; CS:DA92  D1FA
        sar dx, 1                               ; CS:DA94  D1FA
        add bp, dx                              ; CS:DA96  03EA
        mov dx, bx                              ; CS:DA98  8BD3
        and dx, 0FFF0h                          ; CS:DA9A  83E2F0
        shl dx, 1                               ; CS:DA9D  D1E2
        shl dx, 1                               ; CS:DA9F  D1E2
        shl dx, 1                               ; CS:DAA1  D1E2
        add bp, dx                              ; CS:DAA3  03EA
        cmp byte ptr [ds:bp+0], 1               ; CS:DAA5  3E807E0001
        jnz loc_DAC8                            ; CS:DAAA  751C
        push ax                                 ; CS:DAAC  50
        push bx                                 ; CS:DAAD  53
        push cx                                 ; CS:DAAE  51
        push si                                 ; CS:DAAF  56
        sub ax, [g_cam_x]                       ; CS:DAB0  2B060A00
        sub bx, [g_cam_y]                       ; CS:DAB4  2B1E0C00
        mov cx, [si+4]                          ; CS:DAB8  8B4C04
        mov dx, [si+8]                          ; CS:DABB  8B5408
        call sub_A633                           ; CS:DABE  E872CB
        pop si                                  ; CS:DAC1  5E
        pop cx                                  ; CS:DAC2  59
        pop bx                                  ; CS:DAC3  5B
        pop ax                                  ; CS:DAC4  58
        jmp loc_DB47                            ; CS:DAC5  E97F00
loc_DAC8:
        cmp byte ptr [ds:bp+80h], 1             ; CS:DAC8  3E80BE800001
        jnz loc_DAF1                            ; CS:DACE  7521
        mov word ptr [si+4], 0FFF5h             ; CS:DAD0  C74404F5FF
        call loc_DA35                           ; CS:DAD5  E85DFF
        jc loc_DAF1                             ; CS:DAD8  7217
        mov bp, [si+8]                          ; CS:DADA  8B6C08
        mov [di+8], bp                          ; CS:DADD  896D08
        mov dx, ax                              ; CS:DAE0  8BD0
        call 3836h                              ; CS:DAE2  E8515D
        xchg ax, dx                             ; CS:DAE5  92
        dec word ptr [di+8]                     ; CS:DAE6  FF4D08
        test dl, 1                              ; CS:DAE9  F6C201
        jz loc_DAF1                             ; CS:DAEC  7403
        inc word ptr [di+8]                     ; CS:DAEE  FF4508
loc_DAF1:
        mov [si], ax                            ; CS:DAF1  8904
        mov [si+2], bx                          ; CS:DAF3  895C02
        cmp byte ptr [g_tick_flip], 0           ; CS:DAF6  803E6C0300
        jnz loc_DB04                            ; CS:DAFB  7507
        inc word ptr [si+6]                     ; CS:DAFD  FF4406
        and word ptr [si+6], 3                  ; CS:DB00  83640603
loc_DB04:
        mov cx, [si+6]                          ; CS:DB04  8B4C06
        add cx, 15Bh                            ; CS:DB07  81C15B01
        sub ax, [g_cam_x]                       ; CS:DB0B  2B060A00
        cmp ax, 0FFF0h                          ; CS:DB0F  3DF0FF
        jng loc_DB47                            ; CS:DB12  7E33
        cmp ax, 168h                            ; CS:DB14  3D6801
        jg loc_DB47                             ; CS:DB17  7F2E
        sub bx, [g_cam_y]                       ; CS:DB19  2B1E0C00
        push si                                 ; CS:DB1D  56
        push cx                                 ; CS:DB1E  51
        mov [g_blit_x], ax                      ; CS:DB1F  A30400
        mov [g_blit_y], bx                      ; CS:DB22  891E0600
        mov [g_blit_sprite_id], cx              ; CS:DB26  890E0800
        lea bp, [si+6]                          ; CS:DB2A  8D6C06
        add ax, 4                               ; CS:DB2D  050400
        add bx, 4                               ; CS:DB30  83C304
        call loc_DB4E                           ; CS:DB33  E81800
        call gfx_thunk_blit_spr2                ; CS:DB36  E8355A
        pop cx                                  ; CS:DB39  59
        pop si                                  ; CS:DB3A  5E
loc_DB3B:
        pop cx                                  ; CS:DB3B  59
        add si, 0Ah                             ; CS:DB3C  83C60A
        loop loc_DB43                           ; CS:DB3F  E202
        jmp short loc_DB46                      ; CS:DB41  EB03
loc_DB43:
        jmp loc_DA69                            ; CS:DB43  E923FF
loc_DB46:
        ret                                     ; CS:DB46  C3
loc_DB47:
        mov word ptr [si+6], 0FFFFh             ; CS:DB47  C74406FFFF
        jmp short loc_DB3B                      ; CS:DB4C  EBED
loc_DB4E:
        push bp                                 ; CS:DB4E  55
        mov cx, ax                              ; CS:DB4F  8BC8
        add cx, 4                               ; CS:DB51  83C104
        mov dx, bx                              ; CS:DB54  8BD3
        add dx, 4                               ; CS:DB56  83C204
        add cx, [g_cam_x]                       ; CS:DB59  030E0A00
        add cx, 2                               ; CS:DB5D  83C102
        add dx, [g_cam_y]                       ; CS:DB60  03160C00
        mov bp, [g_hero_y]                      ; CS:DB64  8B2E7C01
        cmp byte ptr [g_hero_state], 12h        ; CS:DB68  803E770312
        jl loc_DB79                             ; CS:DB6D  7C0A
        cmp byte ptr [g_hero_state], 13h        ; CS:DB6F  803E770313
        jg loc_DB79                             ; CS:DB74  7F03
        add bp, 18h                             ; CS:DB76  83C518
loc_DB79:
        cmp dx, bp                              ; CS:DB79  3BD5
        jl loc_DBC4                             ; CS:DB7B  7C47
        cmp cx, [g_hero_x]                      ; CS:DB7D  3B0E7A01
        jl loc_DBC4                             ; CS:DB81  7C41
        mov bp, [g_hero_x]                      ; CS:DB83  8B2E7A01
        add bp, 20h                             ; CS:DB87  83C520
        cmp cx, bp                              ; CS:DB8A  3BCD
        jg loc_DBC4                             ; CS:DB8C  7F36
        mov bp, [g_hero_y]                      ; CS:DB8E  8B2E7C01
        add bp, 30h                             ; CS:DB92  83C530
        cmp dx, bp                              ; CS:DB95  3BD5
        jg loc_DBC4                             ; CS:DB97  7F2B
        cmp word ptr [g_sfx_loop_timer], 0      ; CS:DB99  833E720100
        jnz loc_DBC4                            ; CS:DB9E  7524
        sub word ptr [g_hero_hp], 2             ; CS:DBA0  832E920102
        pop bp                                  ; CS:DBA5  5D
        mov word ptr [ds:bp+0], 0FFFFh          ; CS:DBA6  3EC74600FFFF
        push ax                                 ; CS:DBAC  50
        push bx                                 ; CS:DBAD  53
        sub cx, cx                              ; CS:DBAE  2BC9
        mov dx, cx                              ; CS:DBB0  8BD1
        sub ax, 2                               ; CS:DBB2  2D0200
        sub bx, 2                               ; CS:DBB5  83EB02
        push si                                 ; CS:DBB8  56
        push di                                 ; CS:DBB9  57
        push bp                                 ; CS:DBBA  55
        call sub_A633                           ; CS:DBBB  E875CA
        pop bp                                  ; CS:DBBE  5D
        pop di                                  ; CS:DBBF  5F
        pop si                                  ; CS:DBC0  5E
        pop bx                                  ; CS:DBC1  5B
        pop ax                                  ; CS:DBC2  58
        ret                                     ; CS:DBC3  C3
loc_DBC4:
        pop bp                                  ; CS:DBC4  5D
        ret                                     ; CS:DBC5  C3
loc_DBC6:
        mov cx, [g_hero_x]                      ; CS:DBC6  8B0E7A01
        add cx, 8                               ; CS:DBCA  83C108
        mov dx, [g_hero_y]                      ; CS:DBCD  8B167C01
        add dx, 6                               ; CS:DBD1  83C206
loc_DBD4:
        mov bp, 13h                             ; CS:DBD4  BD1300
        push si                                 ; CS:DBD7  56
        mov si, 0D2BEh                          ; CS:DBD8  BEBED2
loc_DBDB:
        cmp word ptr [si], 0FFFFh               ; CS:DBDB  833CFF
        jz loc_DBE8                             ; CS:DBDE  7408
        add si, 16h                             ; CS:DBE0  83C616
        dec bp                                  ; CS:DBE3  4D
        jns loc_DBDB                            ; CS:DBE4  79F5
        pop si                                  ; CS:DBE6  5E
        ret                                     ; CS:DBE7  C3
loc_DBE8:
        mov bp, [g_barrier_step_budget]         ; CS:DBE8  8B2EF001
        mov [si+12h], bp                        ; CS:DBEC  896C12
        mov di, si                              ; CS:DBEF  8BFE
        call loc_DCE1                           ; CS:DBF1  E8ED00
        mov byte ptr [3C1h], 1                  ; CS:DBF4  C606C10301
        pop si                                  ; CS:DBF9  5E
        ret                                     ; CS:DBFA  C3
        mov si, 0D2BEh                          ; CS:DBFB  BEBED2
        mov cx, 14h                             ; CS:DBFE  B91400
        mov ax, 0FFFFh                          ; CS:DC01  B8FFFF
loc_DC04:
        mov [si], ax                            ; CS:DC04  8904
        mov [si+2], ax                          ; CS:DC06  894402
        add si, 16h                             ; CS:DC09  83C616
        loop loc_DC04                           ; CS:DC0C  E2F6
        mov byte ptr [3C1h], 0                  ; CS:DC0E  C606C10300
        ret                                     ; CS:DC13  C3
loc_DC14:
        ret                                     ; CS:DC14  C3
loc_DC15:
        push di                                 ; CS:DC15  57
        push cx                                 ; CS:DC16  51
        mov word ptr [di], 0FFFFh               ; CS:DC17  C705FFFF
        sub ax, 3                               ; CS:DC1B  2D0300
        sub bx, 3                               ; CS:DC1E  83EB03
        mov cx, 0                               ; CS:DC21  B90000
        mov dx, 0                               ; CS:DC24  BA0000
        sub ax, [g_cam_x]                       ; CS:DC27  2B060A00
        sub bx, [g_cam_y]                       ; CS:DC2B  2B1E0C00
        call sub_A633                           ; CS:DC2F  E801CA
        pop cx                                  ; CS:DC32  59
        pop di                                  ; CS:DC33  5F
        jmp loc_DCD0                            ; CS:DC34  E99900
        cmp byte ptr [3C1h], 0                  ; CS:DC37  803EC10300
        jz loc_DC14                             ; CS:DC3C  74D6
        mov byte ptr [3C1h], 0                  ; CS:DC3E  C606C10300
        mov di, 0D2BEh                          ; CS:DC43  BFBED2
        mov cx, 14h                             ; CS:DC46  B91400
loc_DC49:
        cmp word ptr [di], 0FFFFh               ; CS:DC49  833DFF
        jnz loc_DC51                            ; CS:DC4C  7503
        jmp loc_DCD0                            ; CS:DC4E  E97F00
loc_DC51:
        mov byte ptr [3C1h], 1                  ; CS:DC51  C606C10301
        push di                                 ; CS:DC56  57
        push cx                                 ; CS:DC57  51
        mov cx, [di+12h]                        ; CS:DC58  8B4D12
        mov [g_barrier_step_budget], cx         ; CS:DC5B  890EF001
        call bresenham_resume                   ; CS:DC5F  E8A99D
        pop cx                                  ; CS:DC62  59
        pop di                                  ; CS:DC63  5F
        mov bp, ax                              ; CS:DC64  8BE8
        mov dx, bx                              ; CS:DC66  8BD3
        add ax, 3                               ; CS:DC68  050300
        add dx, 3                               ; CS:DC6B  83C203
        and ax, 0FFE0h                          ; CS:DC6E  25E0FF
        and dx, 0FFF0h                          ; CS:DC71  83E2F0
        shl dx, 1                               ; CS:DC74  D1E2
        shl dx, 1                               ; CS:DC76  D1E2
        shl dx, 1                               ; CS:DC78  D1E2
        sar ax, 1                               ; CS:DC7A  D1F8
        sar ax, 1                               ; CS:DC7C  D1F8
        sar ax, 1                               ; CS:DC7E  D1F8
        sar ax, 1                               ; CS:DC80  D1F8
        sar ax, 1                               ; CS:DC82  D1F8
        add dx, ax                              ; CS:DC84  03D0
        mov ax, bp                              ; CS:DC86  8BC5
        mov si, 5004h                           ; CS:DC88  BE0450
        add si, dx                              ; CS:DC8B  03F2
        cmp byte ptr [si], 1                    ; CS:DC8D  803C01
        jz loc_DC15                             ; CS:DC90  7483
        sub ax, [g_cam_x]                       ; CS:DC92  2B060A00
        sub bx, [g_cam_y]                       ; CS:DC96  2B1E0C00
        or ax, ax                               ; CS:DC9A  0BC0
        js loc_DCDB                             ; CS:DC9C  783D
        or bx, bx                               ; CS:DC9E  0BDB
        js loc_DCDB                             ; CS:DCA0  7839
        cmp ax, 13Ch                            ; CS:DCA2  3D3C01
        jnl loc_DCDB                            ; CS:DCA5  7D34
        cmp bx, 0BCh                            ; CS:DCA7  81FBBC00
        jnl loc_DCDB                            ; CS:DCAB  7D2E
        mov dl, [g_tick_flip]                   ; CS:DCAD  8A166C03
        and dl, 1                               ; CS:DCB1  80E201
        sub dh, dh                              ; CS:DCB4  2AF6
        add dx, 4Bh                             ; CS:DCB6  83C24B
        mov [g_blit_x], ax                      ; CS:DCB9  A30400
        mov [g_blit_y], bx                      ; CS:DCBC  891E0600
        mov [g_blit_sprite_id], dx              ; CS:DCC0  89160800
        push di                                 ; CS:DCC4  57
        push cx                                 ; CS:DCC5  51
        mov bp, di                              ; CS:DCC6  8BEF
        call loc_DB4E                           ; CS:DCC8  E883FE
        call gfx_thunk_blit_spr2                ; CS:DCCB  E8A058
        pop cx                                  ; CS:DCCE  59
        pop di                                  ; CS:DCCF  5F
loc_DCD0:
        add di, 16h                             ; CS:DCD0  83C716
        loop loc_DCD7                           ; CS:DCD3  E202
        jmp short loc_DCDA                      ; CS:DCD5  EB03
loc_DCD7:
        jmp loc_DC49                            ; CS:DCD7  E96FFF
loc_DCDA:
        ret                                     ; CS:DCDA  C3
loc_DCDB:
        mov word ptr [di], 0FFFFh               ; CS:DCDB  C705FFFF
        jmp short loc_DCD0                      ; CS:DCDF  EBEF
loc_DCE1:
        mov es, di                              ; CS:DCE1  8EC7
        cmp ax, cx                              ; CS:DCE3  3BC1
        jng loc_DCEA                            ; CS:DCE5  7E03
        jmp loc_DD78                            ; CS:DCE7  E98E00
loc_DCEA:
        sub cx, ax                              ; CS:DCEA  2BC8
        mov bp, 1                               ; CS:DCEC  BD0100
        sub dx, bx                              ; CS:DCEF  2BD3
        jns loc_DCF8                            ; CS:DCF1  7905
        neg dx                                  ; CS:DCF3  F7DA
        mov bp, 0FFFFh                          ; CS:DCF5  BDFFFF
loc_DCF8:
        cmp cx, dx                              ; CS:DCF8  3BCA
        jc loc_DD3B                             ; CS:DCFA  723F
        mov [g_barrier_rem_dist], cx            ; CS:DCFC  890EEE01
        mov si, cx                              ; CS:DD00  8BF1
        shr cx, 1                               ; CS:DD02  D1E9
loc_DD04:
        sub cx, dx                              ; CS:DD04  2BCA
        jns loc_DD0C                            ; CS:DD06  7904
        add cx, si                              ; CS:DD08  03CE
        add bx, bp                              ; CS:DD0A  03DD
loc_DD0C:
        inc ax                                  ; CS:DD0C  40
        dec word ptr [g_barrier_step_budget]    ; CS:DD0D  FF0EF001
        jz loc_DD15                             ; CS:DD11  7402
        jmp short loc_DD04                      ; CS:DD13  EBEF
loc_DD15:
        dec word ptr [g_barrier_rem_dist]       ; CS:DD15  FF0EEE01
        mov di, es                              ; CS:DD19  8CC7
        push ds                                 ; CS:DD1B  1E
        pop es                                  ; CS:DD1C  07
        mov word ptr [di], 0DD04h               ; CS:DD1D  C70504DD
        add di, 2                               ; CS:DD21  83C702
        stosw                                   ; CS:DD24  AB
        push ax                                 ; CS:DD25  50
        mov ax, bx                              ; CS:DD26  8BC3
        stosw                                   ; CS:DD28  AB
        mov ax, bp                              ; CS:DD29  8BC5
        stosw                                   ; CS:DD2B  AB
        mov ax, si                              ; CS:DD2C  8BC6
        stosw                                   ; CS:DD2E  AB
        mov ax, dx                              ; CS:DD2F  8BC2
        stosw                                   ; CS:DD31  AB
        mov ax, cx                              ; CS:DD32  8BC1
        stosw                                   ; CS:DD34  AB
        mov ax, [g_barrier_rem_dist]            ; CS:DD35  A1EE01
        stosw                                   ; CS:DD38  AB
        pop ax                                  ; CS:DD39  58
        ret                                     ; CS:DD3A  C3
loc_DD3B:
        mov [g_barrier_rem_dist], dx            ; CS:DD3B  8916EE01
        mov si, dx                              ; CS:DD3F  8BF2
        shr dx, 1                               ; CS:DD41  D1EA
loc_DD43:
        add bx, bp                              ; CS:DD43  03DD
        sub dx, cx                              ; CS:DD45  2BD1
        jns loc_DD4C                            ; CS:DD47  7903
        add dx, si                              ; CS:DD49  03D6
        inc ax                                  ; CS:DD4B  40
loc_DD4C:
        dec word ptr [g_barrier_step_budget]    ; CS:DD4C  FF0EF001
        jnz loc_DD43                            ; CS:DD50  75F1
        dec word ptr [g_barrier_rem_dist]       ; CS:DD52  FF0EEE01
        mov di, es                              ; CS:DD56  8CC7
        push ds                                 ; CS:DD58  1E
        pop es                                  ; CS:DD59  07
        mov word ptr [di], 0DD43h               ; CS:DD5A  C70543DD
        add di, 2                               ; CS:DD5E  83C702
        stosw                                   ; CS:DD61  AB
        push ax                                 ; CS:DD62  50
        mov ax, bx                              ; CS:DD63  8BC3
        stosw                                   ; CS:DD65  AB
        mov ax, bp                              ; CS:DD66  8BC5
        stosw                                   ; CS:DD68  AB
        mov ax, si                              ; CS:DD69  8BC6
        stosw                                   ; CS:DD6B  AB
        mov ax, dx                              ; CS:DD6C  8BC2
        stosw                                   ; CS:DD6E  AB
        mov ax, cx                              ; CS:DD6F  8BC1
        stosw                                   ; CS:DD71  AB
        mov ax, [g_barrier_rem_dist]            ; CS:DD72  A1EE01
        stosw                                   ; CS:DD75  AB
        pop ax                                  ; CS:DD76  58
        ret                                     ; CS:DD77  C3
loc_DD78:
        push ax                                 ; CS:DD78  50
        sub ax, cx                              ; CS:DD79  2BC1
        xchg ax, cx                             ; CS:DD7B  91
        mov bp, 1                               ; CS:DD7C  BD0100
        sub dx, bx                              ; CS:DD7F  2BD3
        jns loc_DD88                            ; CS:DD81  7905
        neg dx                                  ; CS:DD83  F7DA
        mov bp, 0FFFFh                          ; CS:DD85  BDFFFF
loc_DD88:
        cmp cx, dx                              ; CS:DD88  3BCA
        jc loc_DDCA                             ; CS:DD8A  723E
        mov [g_barrier_rem_dist], cx            ; CS:DD8C  890EEE01
        mov si, cx                              ; CS:DD90  8BF1
        shr cx, 1                               ; CS:DD92  D1E9
        pop ax                                  ; CS:DD94  58
loc_DD95:
        sub cx, dx                              ; CS:DD95  2BCA
        jns loc_DD9D                            ; CS:DD97  7904
        add cx, si                              ; CS:DD99  03CE
        add bx, bp                              ; CS:DD9B  03DD
loc_DD9D:
        dec ax                                  ; CS:DD9D  48
        dec word ptr [g_barrier_step_budget]    ; CS:DD9E  FF0EF001
        jnz loc_DD95                            ; CS:DDA2  75F1
        dec word ptr [g_barrier_rem_dist]       ; CS:DDA4  FF0EEE01
        mov di, es                              ; CS:DDA8  8CC7
        push ds                                 ; CS:DDAA  1E
        pop es                                  ; CS:DDAB  07
        mov word ptr [di], 0DD95h               ; CS:DDAC  C70595DD
        add di, 2                               ; CS:DDB0  83C702
        stosw                                   ; CS:DDB3  AB
        push ax                                 ; CS:DDB4  50
        mov ax, bx                              ; CS:DDB5  8BC3
        stosw                                   ; CS:DDB7  AB
        mov ax, bp                              ; CS:DDB8  8BC5
        stosw                                   ; CS:DDBA  AB
        mov ax, si                              ; CS:DDBB  8BC6
        stosw                                   ; CS:DDBD  AB
        mov ax, dx                              ; CS:DDBE  8BC2
        stosw                                   ; CS:DDC0  AB
        mov ax, cx                              ; CS:DDC1  8BC1
        stosw                                   ; CS:DDC3  AB
        mov ax, [g_barrier_rem_dist]            ; CS:DDC4  A1EE01
        stosw                                   ; CS:DDC7  AB
        pop ax                                  ; CS:DDC8  58
        ret                                     ; CS:DDC9  C3
loc_DDCA:
        mov [g_barrier_rem_dist], dx            ; CS:DDCA  8916EE01
        mov si, dx                              ; CS:DDCE  8BF2
        shr dx, 1                               ; CS:DDD0  D1EA
        pop ax                                  ; CS:DDD2  58
loc_DDD3:
        add bx, bp                              ; CS:DDD3  03DD
        sub dx, cx                              ; CS:DDD5  2BD1
        jns loc_DDDC                            ; CS:DDD7  7903
        add dx, si                              ; CS:DDD9  03D6
        dec ax                                  ; CS:DDDB  48
loc_DDDC:
        dec word ptr [g_barrier_step_budget]    ; CS:DDDC  FF0EF001
        jnz loc_DDD3                            ; CS:DDE0  75F1
        dec word ptr [g_barrier_rem_dist]       ; CS:DDE2  FF0EEE01
        mov di, es                              ; CS:DDE6  8CC7
        push ds                                 ; CS:DDE8  1E
        pop es                                  ; CS:DDE9  07
        mov word ptr [di], 0DDD3h               ; CS:DDEA  C705D3DD
        add di, 2                               ; CS:DDEE  83C702
        stosw                                   ; CS:DDF1  AB
        push ax                                 ; CS:DDF2  50
        mov ax, bx                              ; CS:DDF3  8BC3
        stosw                                   ; CS:DDF5  AB
        mov ax, bp                              ; CS:DDF6  8BC5
        stosw                                   ; CS:DDF8  AB
        mov ax, si                              ; CS:DDF9  8BC6
        stosw                                   ; CS:DDFB  AB
        mov ax, dx                              ; CS:DDFC  8BC2
        stosw                                   ; CS:DDFE  AB
        mov ax, cx                              ; CS:DDFF  8BC1
        stosw                                   ; CS:DE01  AB
        mov ax, [g_barrier_rem_dist]            ; CS:DE02  A1EE01
        stosw                                   ; CS:DE05  AB
        pop ax                                  ; CS:DE06  58
        ret                                     ; CS:DE07  C3

; -----------------------------------------------------------------------------
; planeb_sel04_sysB_spawn / planeb_sel05_sysA_spawn  (CS:0xDE08-0xDE6E)
; Activates System-B group (SS:0x36B4) or System-A group (SS:0x3768) from
; PALFILS +0x11A4 / +0x0D58 descriptors.
; Ref: docs/triggers-and-difficulty.md, docs/entity-systems-spawning.md [PROVEN]
; -----------------------------------------------------------------------------
planeb_sel04_sysB_spawn:
        mov word ptr [si], 0FFFFh               ; CS:DE08  C704FFFF
        mov ax, [si+2]                          ; CS:DE0C  8B4402
        mov si, 0A1ACh                          ; CS:DE0F  BEACA1
        mov bx, 16h                             ; CS:DE12  BB1600
        mul bx                                  ; CS:DE15  F7E3
        add si, ax                              ; CS:DE17  03F0
        mov bp, 36B4h                           ; CS:DE19  BDB436
        mov cx, 0Ah                             ; CS:DE1C  B90A00
loc_DE1F:
        cmp word ptr [bp+0], 0                  ; CS:DE1F  837E0000
        jz loc_DE2B                             ; CS:DE23  7406
        add bp, 12h                             ; CS:DE25  83C512
        loop loc_DE1F                           ; CS:DE28  E2F5
        ret                                     ; CS:DE2A  C3
loc_DE2B:
        mov word ptr [bp+0], 2                  ; CS:DE2B  C746000200
        mov [bp+2], si                          ; CS:DE30  897602
        ret                                     ; CS:DE33  C3
        mov di, 36B4h                           ; CS:DE34  BFB436
        push ss                                 ; CS:DE37  16
        pop es                                  ; CS:DE38  07
        mov cx, 0B4h                            ; CS:DE39  B9B400
        xor al, al                              ; CS:DE3C  32C0
loc_DE3E:
        stosb                                   ; CS:DE3E  AA
        loop loc_DE3E                           ; CS:DE3F  E2FD
        ret                                     ; CS:DE41  C3

planeb_sel05_sysA_spawn:
        mov word ptr [si], 0FFFFh               ; CS:DE42  C704FFFF
        mov ax, [si+2]                          ; CS:DE46  8B4402
        mov si, 9D60h                           ; CS:DE49  BE609D
        mov bx, 16h                             ; CS:DE4C  BB1600
        mul bx                                  ; CS:DE4F  F7E3
        add si, ax                              ; CS:DE51  03F0
        mov bp, 3768h                           ; CS:DE53  BD6837
        mov cx, 0Ah                             ; CS:DE56  B90A00
loc_DE59:
        cmp word ptr [bp+0], 0                  ; CS:DE59  837E0000
        jz loc_DE66                             ; CS:DE5D  7407
        add bp, 0E4h                            ; CS:DE5F  81C5E400
        loop loc_DE59                           ; CS:DE63  E2F4
        ret                                     ; CS:DE65  C3
loc_DE66:
        mov word ptr [bp+0], 2                  ; CS:DE66  C746000200
        mov [bp+2], si                          ; CS:DE6B  897602
        ret                                     ; CS:DE6E  C3

sub_DE6F:
        mov di, 3768h                           ; CS:DE6F  BF6837
        push ss                                 ; CS:DE72  16
        pop es                                  ; CS:DE73  07
        mov cx, 8E8h                            ; CS:DE74  B9E808
        xor al, al                              ; CS:DE77  32C0
loc_DE79:
        stosb                                   ; CS:DE79  AA
        loop loc_DE79                           ; CS:DE7A  E2FD
        ret                                     ; CS:DE7C  C3
loc_DE7D:
        mov si, [bp+2]                          ; CS:DE7D  8B7602
        mov cl, [si]                            ; CS:DE80  8A0C
        sub ch, ch                              ; CS:DE82  2AED
        or cl, cl                               ; CS:DE84  0AC9
        jnz loc_DE8B                            ; CS:DE86  7503
        jmp loc_DF62                            ; CS:DE88  E9D700
loc_DE8B:
        sub dx, dx                              ; CS:DE8B  2BD2
loc_DE8D:
        mov ax, [si+12h]                        ; CS:DE8D  8B4412
        xchg al, ah                             ; CS:DE90  86C4
        mov bx, ax                              ; CS:DE92  8BD8
        mov al, ah                              ; CS:DE94  8AC4
        sub ah, ah                              ; CS:DE96  2AE4
        sub bh, bh                              ; CS:DE98  2AFF
        shl ax, 1                               ; CS:DE9A  D1E0
        shl ax, 1                               ; CS:DE9C  D1E0
        shl ax, 1                               ; CS:DE9E  D1E0
        shl ax, 1                               ; CS:DEA0  D1E0
        shl ax, 1                               ; CS:DEA2  D1E0
        shl bx, 1                               ; CS:DEA4  D1E3
        shl bx, 1                               ; CS:DEA6  D1E3
        shl bx, 1                               ; CS:DEA8  D1E3
        shl bx, 1                               ; CS:DEAA  D1E3
        and ax, 0FFE0h                          ; CS:DEAC  25E0FF
        and bx, 0FFF0h                          ; CS:DEAF  83E3F0
        mov [di], ax                            ; CS:DEB2  8905
        mov [di+2], bx                          ; CS:DEB4  895D02
        mov [di+1Ch], ax                        ; CS:DEB7  89451C
        mov [di+1Eh], bx                        ; CS:DEBA  895D1E
        push cx                                 ; CS:DEBD  51
        push dx                                 ; CS:DEBE  52
        call loc_EC12                           ; CS:DEBF  E8500D
        pop dx                                  ; CS:DEC2  5A
        pop cx                                  ; CS:DEC3  59
        mov [di+1Ah], al                        ; CS:DEC4  88451A
        mov word ptr [di+4], 0                  ; CS:DEC7  C745040000
        mov byte ptr [di+26h], 2                ; CS:DECC  C6452602
        mov byte ptr [di+27h], 0                ; CS:DED0  C6452700
        mov word ptr [di+8], 0FFFEh             ; CS:DED4  C74508FEFF
        mov [di+6], dx                          ; CS:DED9  895506
        or dx, dx                               ; CS:DEDC  0BD2
        jnz loc_DEE3                            ; CS:DEDE  7503
        call 0FF59h                             ; CS:DEE0  E87620
loc_DEE3:
        CALL_GFX GFX_LOGIC_INIT_ENTITY          ; CS:DEE3  36FF1EEA52  | SS:52EAh
        loop loc_DE8D                           ; CS:DEE8  E2A3
        dec word ptr [bp+0]                     ; CS:DEEA  FF4E00
        mov byte ptr [bp+10h], 0                ; CS:DEED  C6461000
        mov byte ptr [bp+11h], 0FFh             ; CS:DEF1  C64611FF
        mov ax, [si+4]                          ; CS:DEF5  8B4404
        xchg al, ah                             ; CS:DEF8  86C4
        test ax, 100h                           ; CS:DEFA  A90001
        jz loc_DF21                             ; CS:DEFD  7422
        mov cl, [si]                            ; CS:DEFF  8A0C
        sub ch, ch                              ; CS:DF01  2AED
        call 3836h                              ; CS:DF03  E83059
        push ax                                 ; CS:DF06  50
        mov ax, 0FFFFh                          ; CS:DF07  B8FFFF
        sub dx, dx                              ; CS:DF0A  2BD2
        div cx                                  ; CS:DF0C  F7F1
        mov cx, ax                              ; CS:DF0E  8BC8
        sub dx, dx                              ; CS:DF10  2BD2
        mov bx, ax                              ; CS:DF12  8BD8
        pop ax                                  ; CS:DF14  58
loc_DF15:
        cmp ax, cx                              ; CS:DF15  3BC1
        jc loc_DF1E                             ; CS:DF17  7205
        add cx, bx                              ; CS:DF19  03CB
        inc dx                                  ; CS:DF1B  42
        jmp short loc_DF15                      ; CS:DF1C  EBF7
loc_DF1E:
        mov [bp+11h], dl                        ; CS:DF1E  885611
loc_DF21:
        mov byte ptr [bp+12h], 0                ; CS:DF21  C6461200
        mov word ptr [bp+14h], 0                ; CS:DF25  C746140000
        mov byte ptr [bp+0E2h], 0               ; CS:DF2A  C686E20000
        mov al, [si+0Eh]                        ; CS:DF2F  8A440E
        sub ah, ah                              ; CS:DF32  2AE4
        mov [bp+6], ax                          ; CS:DF34  894606
        jmp short loc_DF62                      ; CS:DF37  EB29

; -----------------------------------------------------------------------------
; smc_gate_DF39  (CS:0xDF39-0xE246)
; System-A per-frame entity pipeline behind SMC NOP/RET gate.
; Ref: docs/entity-systems-spawning.md [PROVEN]
; -----------------------------------------------------------------------------
smc_gate_DF39:
        nop                                     ; CS:DF39  90
        mov byte ptr [g_sys_selector], 0        ; CS:DF3A  C606C20300
        mov bp, 3768h                           ; CS:DF3F  BD6837
        mov di, 0E96h                           ; CS:DF42  BF960E
        mov word ptr [208h], 0B5DCh             ; CS:DF45  C7060802DCB5
        mov byte ptr [ss:435h], 9               ; CS:DF4B  36C606350409
loc_DF51:
        mov [294h], di                          ; CS:DF51  893E9402
        mov ax, [bp+0]                          ; CS:DF55  8B4600
        or ax, ax                               ; CS:DF58  0BC0
        jz loc_DF62                             ; CS:DF5A  7406
        dec ax                                  ; CS:DF5C  48
        jz loc_DF7C                             ; CS:DF5D  741D
        jmp loc_DE7D                            ; CS:DF5F  E91BFF
loc_DF62:
        mov di, [294h]                          ; CS:DF62  8B3E9402
        add bp, 0E4h                            ; CS:DF66  81C5E400
        add di, 190h                            ; CS:DF6A  81C79001
        dec byte ptr [ss:435h]                  ; CS:DF6E  36FE0E3504
        jns loc_DF51                            ; CS:DF73  79DC
        ret                                     ; CS:DF75  C3
loc_DF76:
        inc byte ptr [3C3h]                     ; CS:DF76  FE06C303
        jmp short loc_DFA2                      ; CS:DF7A  EB26
loc_DF7C:
        mov si, [bp+2]                          ; CS:DF7C  8B7602
        mov cl, [si]                            ; CS:DF7F  8A0C
        xor ch, ch                              ; CS:DF81  32ED
        mov byte ptr [3C3h], 0                  ; CS:DF83  C606C30300
        mov word ptr [1F4h], 0                  ; CS:DF88  C706F4010000
        mov byte ptr [3C4h], 0                  ; CS:DF8E  C606C40300
loc_DF93:
        push cx                                 ; CS:DF93  51
        cmp word ptr [di+8], 0                  ; CS:DF94  837D0800
        jns loc_DF9D                            ; CS:DF98  7903
        jmp loc_E2EC                            ; CS:DF9A  E94F03
loc_DF9D:
        jz loc_DF76                             ; CS:DF9D  74D7
        call loc_E001                           ; CS:DF9F  E85F00
loc_DFA2:
        pop cx                                  ; CS:DFA2  59
        inc byte ptr [3C4h]                     ; CS:DFA3  FE06C403
        add di, 28h                             ; CS:DFA7  83C728
        loop loc_DF93                           ; CS:DFAA  E2E7
        mov cl, [si]                            ; CS:DFAC  8A0C
        sub cl, [3C3h]                          ; CS:DFAE  2A0EC303
        sub cl, [1F4h]                          ; CS:DFB2  2A0EF401
        mov [bp+13h], cl                        ; CS:DFB6  884E13
        call loc_EB37                           ; CS:DFB9  E87B0B
        mov cl, [3C3h]                          ; CS:DFBC  8A0EC303
        add cl, [1F4h]                          ; CS:DFC0  020EF401
        cmp cl, [si]                            ; CS:DFC4  3A0C
        jnz loc_DFF1                            ; CS:DFC6  7529
        mov ax, [202h]                          ; CS:DFC8  A10202
        mov bx, [204h]                          ; CS:DFCB  8B1E0402
        add ax, 8                               ; CS:DFCF  050800
        add bx, 8                               ; CS:DFD2  83C308
        cmp byte ptr [bp+10h], 0                ; CS:DFD5  807E1000
        jnz loc_DFF1                            ; CS:DFD9  7516
        mov cx, [si+10h]                        ; CS:DFDB  8B4C10
        xchg cl, ch                             ; CS:DFDE  86CD
        or cx, cx                               ; CS:DFE0  0BC9
        js loc_DFED                             ; CS:DFE2  7809
        push si                                 ; CS:DFE4  56
        push di                                 ; CS:DFE5  57
        push bp                                 ; CS:DFE6  55
        call item_popup_spawn                   ; CS:DFE7  E875DF
        pop bp                                  ; CS:DFEA  5D
        pop di                                  ; CS:DFEB  5F
        pop si                                  ; CS:DFEC  5E
loc_DFED:
        mov byte ptr [bp+10h], 1                ; CS:DFED  C6461001
loc_DFF1:
        mov cl, [3C3h]                          ; CS:DFF1  8A0EC303
        cmp cl, [si]                            ; CS:DFF5  3A0C
        jl loc_DFFE                             ; CS:DFF7  7C05
        mov word ptr [bp+0], 0                  ; CS:DFF9  C746000000
loc_DFFE:
        jmp loc_DF62                            ; CS:DFFE  E961FF
loc_E001:
        mov ax, [di]                            ; CS:E001  8B05
        mov [296h], ax                          ; CS:E003  A39602
        dec word ptr [di+16h]                   ; CS:E006  FF4D16
        cmp word ptr [di+16h], 1                ; CS:E009  837D1601
        jnl loc_E014                            ; CS:E00D  7D05
        mov word ptr [di+16h], 1                ; CS:E00F  C745160100
loc_E014:
        call loc_E6E4                           ; CS:E014  E8CD06
        mov dx, [di+12h]                        ; CS:E017  8B5512
        mov [298h], dx                          ; CS:E01A  89169802
        mov dx, [di+14h]                        ; CS:E01E  8B5514
        mov [29Ah], dx                          ; CS:E021  89169A02
        call loc_E336                           ; CS:E025  E80E03
        call loc_E487                           ; CS:E028  E85C04
        call loc_E44D                           ; CS:E02B  E81F04
        call loc_E42B                           ; CS:E02E  E8FA03
        call entity_shared_step_E659            ; CS:E031  E82506
        mov ax, [di]                            ; CS:E034  8B05
        mov bx, [di+2]                          ; CS:E036  8B5D02
        cmp byte ptr [di+19h], 1                ; CS:E039  807D1901
        jnz loc_E06E                            ; CS:E03D  752F
        inc word ptr [bp+16h]                   ; CS:E03F  FF4616
        cmp word ptr [bp+16h], 64h              ; CS:E042  837E1664
        jl loc_E04D                             ; CS:E046  7C05
        mov word ptr [bp+16h], 64h              ; CS:E048  C746166400
loc_E04D:
        mov cx, [bp+0E0h]                       ; CS:E04D  8B8EE000
        add bp, cx                              ; CS:E051  03E9
        mov [bp+18h], ax                        ; CS:E053  894618
        mov [bp+1Ah], bx                        ; CS:E056  895E1A
        sub bp, cx                              ; CS:E059  2BE9
        add word ptr [bp+0E0h], 4               ; CS:E05B  8386E00004
        cmp word ptr [bp+0E0h], 190h            ; CS:E060  81BEE0009001
        jl loc_E06E                             ; CS:E066  7C06
        mov word ptr [bp+0E0h], 0               ; CS:E068  C786E0000000
loc_E06E:
        mov cx, [296h]                          ; CS:E06E  8B0E9602
        sub cx, ax                              ; CS:E072  2BC8
        jz loc_E08C                             ; CS:E074  7416
        js loc_E083                             ; CS:E076  780B
        cmp cx, 2                               ; CS:E078  83F902
        jl loc_E08C                             ; CS:E07B  7C0F
        mov byte ptr [di+27h], 1                ; CS:E07D  C6452701
        jmp short loc_E08C                      ; CS:E081  EB09
loc_E083:
        cmp cx, 0FFFEh                          ; CS:E083  83F9FE
        jg loc_E08C                             ; CS:E086  7F04
        mov byte ptr [di+27h], 0                ; CS:E088  C6452700
loc_E08C:
        sub ax, [g_cam_x]                       ; CS:E08C  2B060A00
        sub bx, [g_cam_y]                       ; CS:E090  2B1E0C00
        call loc_E199                           ; CS:E094  E80201
        mov [g_blit_x], ax                      ; CS:E097  A30400
        mov [g_blit_y], bx                      ; CS:E09A  891E0600
        mov [g_blit_sprite_id], cx              ; CS:E09E  890E0800
        push si                                 ; CS:E0A2  56
        push di                                 ; CS:E0A3  57
        push bp                                 ; CS:E0A4  55
        mov byte ptr [35Eh], 1                  ; CS:E0A5  C6065E0301
        call 0FF93h                             ; CS:E0AA  E8E61E
        mov byte ptr [35Eh], 0                  ; CS:E0AD  C6065E0300
        cmp word ptr [di+8], 0                  ; CS:E0B2  837D0800
        jns loc_E0BB                            ; CS:E0B6  7903
        jmp loc_E241                            ; CS:E0B8  E98601
loc_E0BB:
        call gfx_thunk_blit_spr1                ; CS:E0BB  E8AB54
        pop bp                                  ; CS:E0BE  5D
        pop di                                  ; CS:E0BF  5F
        pop si                                  ; CS:E0C0  5E
        cmp word ptr [di+10h], 0                ; CS:E0C1  837D1000
        jns loc_E0C8                            ; CS:E0C5  7901
        ret                                     ; CS:E0C7  C3
loc_E0C8:
        mov ax, [di]                            ; CS:E0C8  8B05
        mov bx, [di+2]                          ; CS:E0CA  8B5D02
        mov cx, [di+20h]                        ; CS:E0CD  8B4D20
        mov dx, [di+22h]                        ; CS:E0D0  8B5522
        add ax, 8                               ; CS:E0D3  050800
        add bx, 18h                             ; CS:E0D6  83C318
        sub ax, cx                              ; CS:E0D9  2BC1
        sub bx, dx                              ; CS:E0DB  2BDA
        sar ax, 1                               ; CS:E0DD  D1F8
        sar bx, 1                               ; CS:E0DF  D1FB
        add cx, ax                              ; CS:E0E1  03C8
        add dx, bx                              ; CS:E0E3  03D3
        mov [di+20h], cx                        ; CS:E0E5  894D20
        mov [di+22h], dx                        ; CS:E0E8  895522
        mov ax, cx                              ; CS:E0EB  8BC1
        mov bx, dx                              ; CS:E0ED  8BDA
        sub ax, [g_cam_x]                       ; CS:E0EF  2B060A00
        sub bx, [g_cam_y]                       ; CS:E0F3  2B1E0C00
        mov cx, [di+10h]                        ; CS:E0F7  8B4D10
        cmp cx, 0C0h                            ; CS:E0FA  81F9C000
        jnl loc_E14A                            ; CS:E0FE  7D4A
        add cx, 0AAh                            ; CS:E100  81C1AA00
        mov [g_blit_x], ax                      ; CS:E104  A30400
        mov [g_blit_y], bx                      ; CS:E107  891E0600
        mov [g_blit_sprite_id], cx              ; CS:E10B  890E0800
        push si                                 ; CS:E10F  56
        push di                                 ; CS:E110  57
        push bp                                 ; CS:E111  55
        call gfx_thunk_blit_spr2                ; CS:E112  E85954
        pop bp                                  ; CS:E115  5D
        pop di                                  ; CS:E116  5F
        pop si                                  ; CS:E117  5E
        mov ax, [si+4]                          ; CS:E118  8B4404
        xchg al, ah                             ; CS:E11B  86C4
        and ax, 3                               ; CS:E11D  250300
        jz loc_E12F                             ; CS:E120  740D
        cmp ax, 2                               ; CS:E122  3D0200
        jz loc_E149                             ; CS:E125  7422
        call 3836h                              ; CS:E127  E80C57
        and ax, 7Fh                             ; CS:E12A  257F00
        jnz loc_E149                            ; CS:E12D  751A
loc_E12F:
        mov cx, [di+10h]                        ; CS:E12F  8B4D10
        add cx, 0Bh                             ; CS:E132  83C10B
        mov ax, [di+20h]                        ; CS:E135  8B4520
        mov bx, [di+22h]                        ; CS:E138  8B5D22
        push si                                 ; CS:E13B  56
        push di                                 ; CS:E13C  57
        push bp                                 ; CS:E13D  55
        call loc_C041                           ; CS:E13E  E800DF
        pop bp                                  ; CS:E141  5D
        pop di                                  ; CS:E142  5F
        pop si                                  ; CS:E143  5E
        mov word ptr [di+10h], 0FFFFh           ; CS:E144  C74510FFFF
loc_E149:
        ret                                     ; CS:E149  C3
loc_E14A:
        sub cx, 0C0h                            ; CS:E14A  81E9C000
        add cx, 12Eh                            ; CS:E14E  81C12E01
        push si                                 ; CS:E152  56
        push di                                 ; CS:E153  57
        push bp                                 ; CS:E154  55
        mov [g_blit_x], ax                      ; CS:E155  A30400
        mov [g_blit_y], bx                      ; CS:E158  891E0600
        mov [g_blit_sprite_id], cx              ; CS:E15C  890E0800
        call gfx_thunk_blit_spr2                ; CS:E160  E80B54
        pop bp                                  ; CS:E163  5D
        pop di                                  ; CS:E164  5F
        pop si                                  ; CS:E165  5E
        mov ax, [si+4]                          ; CS:E166  8B4404
        xchg al, ah                             ; CS:E169  86C4
        and ax, 0Ch                             ; CS:E16B  250C00
        jz loc_E17D                             ; CS:E16E  740D
        cmp ax, 8                               ; CS:E170  3D0800
        jz loc_E149                             ; CS:E173  74D4
        call 3836h                              ; CS:E175  E8BE56
        and ax, 7Fh                             ; CS:E178  257F00
        jnz loc_E149                            ; CS:E17B  75CC
loc_E17D:
        mov cx, [di+10h]                        ; CS:E17D  8B4D10
        sub cx, 0C0h                            ; CS:E180  81E9C000
        mov ax, [di+20h]                        ; CS:E184  8B4520
        mov bx, [di+22h]                        ; CS:E187  8B5D22
        push si                                 ; CS:E18A  56
        push di                                 ; CS:E18B  57
        push bp                                 ; CS:E18C  55
        call loc_C041                           ; CS:E18D  E8B1DE
        pop bp                                  ; CS:E190  5D
        pop di                                  ; CS:E191  5F
        pop si                                  ; CS:E192  5E
        mov word ptr [di+10h], 0FFFFh           ; CS:E193  C74510FFFF
        ret                                     ; CS:E198  C3
loc_E199:
        mov cl, [si+7]                          ; CS:E199  8A4C07
        xor ch, ch                              ; CS:E19C  32ED
        push si                                 ; CS:E19E  56
        mov si, [1FEh]                          ; CS:E19F  8B36FE01
        shl cx, 1                               ; CS:E1A3  D1E1
        shl cx, 1                               ; CS:E1A5  D1E1
        add si, cx                              ; CS:E1A7  03F1
        shl cx, 1                               ; CS:E1A9  D1E1
        add si, cx                              ; CS:E1AB  03F1
        mov cx, [si]                            ; CS:E1AD  8B0C
        pop si                                  ; CS:E1AF  5E
        cmp cx, 1F0h                            ; CS:E1B0  81F9F001
        jz loc_E200                             ; CS:E1B4  744A
        cmp cx, 1E6h                            ; CS:E1B6  81F9E601
        jz loc_E21D                             ; CS:E1BA  7461
        dec byte ptr [di+26h]                   ; CS:E1BC  FE4D26
        jns loc_E1D5                            ; CS:E1BF  7914
        inc word ptr [di+4]                     ; CS:E1C1  FF4504
        and word ptr [di+4], 3                  ; CS:E1C4  83650403
        mov dx, 0Ah                             ; CS:E1C8  BA0A00
        sub dx, [di+16h]                        ; CS:E1CB  2B5516
        sar dx, 1                               ; CS:E1CE  D1FA
        sar dx, 1                               ; CS:E1D0  D1FA
        mov [di+26h], dl                        ; CS:E1D2  885526
loc_E1D5:
        mov dx, [di+4]                          ; CS:E1D5  8B5504
        cmp byte ptr [g_world_num], 2           ; CS:E1D8  803E420002
        jnl loc_E1F4                            ; CS:E1DD  7D15
        push si                                 ; CS:E1DF  56
        mov si, 0DF78h                          ; CS:E1E0  BE78DF
        shl dx, 1                               ; CS:E1E3  D1E2
        add si, dx                              ; CS:E1E5  03F2
        add cx, [si]                            ; CS:E1E7  030C
        pop si                                  ; CS:E1E9  5E
        cmp byte ptr [di+27h], 0                ; CS:E1EA  807D2700
        jnz loc_E1F3                            ; CS:E1EE  7503
        add cx, 3                               ; CS:E1F0  83C103
loc_E1F3:
        ret                                     ; CS:E1F3  C3
loc_E1F4:
        add cx, dx                              ; CS:E1F4  03CA
        cmp byte ptr [di+27h], 0                ; CS:E1F6  807D2700
        jnz loc_E1F3                            ; CS:E1FA  75F7
        add cx, 4                               ; CS:E1FC  83C104
        ret                                     ; CS:E1FF  C3
loc_E200:
        dec byte ptr [di+26h]                   ; CS:E200  FE4D26
        jns loc_E219                            ; CS:E203  7914
        inc word ptr [di+4]                     ; CS:E205  FF4504
        and word ptr [di+4], 7                  ; CS:E208  83650407
        mov dx, 0Ah                             ; CS:E20C  BA0A00
        sub dx, [di+16h]                        ; CS:E20F  2B5516
        sar dx, 1                               ; CS:E212  D1FA
        sar dx, 1                               ; CS:E214  D1FA
        mov [di+26h], dl                        ; CS:E216  885526
loc_E219:
        add cx, [di+4]                          ; CS:E219  034D04
        ret                                     ; CS:E21C  C3
loc_E21D:
        dec byte ptr [di+26h]                   ; CS:E21D  FE4D26
        jns loc_E23D                            ; CS:E220  791B
        inc word ptr [di+4]                     ; CS:E222  FF4504
        cmp word ptr [di+4], 6                  ; CS:E225  837D0406
        jl loc_E230                             ; CS:E229  7C05
        mov word ptr [di+4], 0                  ; CS:E22B  C745040000
loc_E230:
        mov dx, 0Ah                             ; CS:E230  BA0A00
        sub dx, [di+16h]                        ; CS:E233  2B5516
        sar dx, 1                               ; CS:E236  D1FA
        sar dx, 1                               ; CS:E238  D1FA
        mov [di+26h], dl                        ; CS:E23A  885526
loc_E23D:
        add cx, [di+4]                          ; CS:E23D  034D04
        ret                                     ; CS:E240  C3
loc_E241:
        call entity_add_kill_score              ; CS:E241  E8A30D
        jmp loc_E0BB                            ; CS:E244  E974FE

sysA_death_fade:
        inc word ptr [1F4h]                     ; CS:E247  FF06F401
        cmp word ptr [di+4], 0                  ; CS:E24B  837D0400
        jns loc_E2AC                            ; CS:E24F  795B
        mov ax, [di]                            ; CS:E251  8B05
        mov [202h], ax                          ; CS:E253  A30202
        mov ax, [di+2]                          ; CS:E256  8B4502
        mov [204h], ax                          ; CS:E259  A30402
        cmp word ptr [di+10h], 0                ; CS:E25C  837D1000
        js loc_E283                             ; CS:E260  7821
        mov cx, [di+10h]                        ; CS:E262  8B4D10
        cmp cx, 0C0h                            ; CS:E265  81F9C000
        jnl loc_E270                            ; CS:E269  7D05
        add cx, 0Bh                             ; CS:E26B  83C10B
        jmp short loc_E274                      ; CS:E26E  EB04
loc_E270:
        sub cx, 0C0h                            ; CS:E270  81E9C000
loc_E274:
        mov ax, [di+20h]                        ; CS:E274  8B4520
        mov bx, [di+22h]                        ; CS:E277  8B5D22
        push si                                 ; CS:E27A  56
        push di                                 ; CS:E27B  57
        push bp                                 ; CS:E27C  55
        call item_popup_spawn                   ; CS:E27D  E8DFDC
        pop bp                                  ; CS:E280  5D
        pop di                                  ; CS:E281  5F
        pop si                                  ; CS:E282  5E
loc_E283:
        cmp byte ptr [di+19h], 0                ; CS:E283  807D1900
        jz loc_E2AC                             ; CS:E287  7423
        mov al, [di+19h]                        ; CS:E289  8A4519
        cbw                                     ; CS:E28C  98
        cmp ax, 1                               ; CS:E28D  3D0100
        jnz loc_E297                            ; CS:E290  7505
        call loc_EBB9                           ; CS:E292  E82409
        jmp short loc_E2AC                      ; CS:E295  EB15
loc_E297:
        dec byte ptr [bp+12h]                   ; CS:E297  FE4E12
        mov bx, [bp+14h]                        ; CS:E29A  8B5E14
        mov cx, ax                              ; CS:E29D  8BC8
        mov ax, 0FFFEh                          ; CS:E29F  B8FEFF
        rol ax, cl                              ; CS:E2A2  D3C0
        and bx, ax                              ; CS:E2A4  23D8
        mov [bp+14h], bx                        ; CS:E2A6  895E14
        call loc_EBE5                           ; CS:E2A9  E83909
loc_E2AC:
        inc word ptr [di+4]                     ; CS:E2AC  FF4504
        cmp word ptr [di+4], 11h                ; CS:E2AF  837D0411
        jl loc_E2C2                             ; CS:E2B3  7C0D
        mov word ptr [di+8], 0                  ; CS:E2B5  C745080000
        mov word ptr [di+6], 0                  ; CS:E2BA  C745060000
        jmp loc_DFA2                            ; CS:E2BF  E9E0FC
loc_E2C2:
        mov ax, [di]                            ; CS:E2C2  8B05
        mov bx, [di+2]                          ; CS:E2C4  8B5D02
        sub ax, [g_cam_x]                       ; CS:E2C7  2B060A00
        sub bx, [g_cam_y]                       ; CS:E2CB  2B1E0C00
        mov cx, [di+4]                          ; CS:E2CF  8B4D04
        add cx, 5Bh                             ; CS:E2D2  83C15B
        mov [g_blit_x], ax                      ; CS:E2D5  A30400
        mov [g_blit_y], bx                      ; CS:E2D8  891E0600
        mov [g_blit_sprite_id], cx              ; CS:E2DC  890E0800
        push si                                 ; CS:E2E0  56
        push di                                 ; CS:E2E1  57
        push bp                                 ; CS:E2E2  55
        call gfx_thunk_blit_spr1                ; CS:E2E3  E88352
        pop bp                                  ; CS:E2E6  5D
        pop di                                  ; CS:E2E7  5F
        pop si                                  ; CS:E2E8  5E
        jmp loc_DFA2                            ; CS:E2E9  E9B6FC
loc_E2EC:
        cmp word ptr [di+8], 0FFFEh             ; CS:E2EC  837D08FE
        jz loc_E31A                             ; CS:E2F0  7428
        cmp word ptr [di+8], 0FFFDh             ; CS:E2F2  837D08FD
        jz loc_E2FB                             ; CS:E2F6  7403
        jmp sysA_death_fade                     ; CS:E2F8  E94CFF
loc_E2FB:
        dec word ptr [di+6]                     ; CS:E2FB  FF4D06
        jz loc_E303                             ; CS:E2FE  7403
        jmp loc_DFA2                            ; CS:E300  E99FFC
loc_E303:
        mov al, [si+1]                          ; CS:E303  8A4401
        xor ah, ah                              ; CS:E306  32E4
        mov cl, [ss:435h]                       ; CS:E308  368A0E3504
        cmp cl, [bp+11h]                        ; CS:E30D  3A4E11
        jnz loc_E314                            ; CS:E310  7502
        shl ax, 1                               ; CS:E312  D1E0
loc_E314:
        mov [di+8], ax                          ; CS:E314  894508
        jmp loc_DFA2                            ; CS:E317  E988FC
loc_E31A:
        dec word ptr [di+6]                     ; CS:E31A  FF4D06
        jz loc_E322                             ; CS:E31D  7403
        jmp loc_DFA2                            ; CS:E31F  E980FC
loc_E322:
        call 0FF59h                             ; CS:E322  E8341C
        jmp loc_DFA2                            ; CS:E325  E97AFC
        mov dx, [di]                            ; CS:E328  8B15
        mov [29Ch], dx                          ; CS:E32A  89169C02
        mov dx, [di+2]                          ; CS:E32E  8B5502
        mov [29Eh], dx                          ; CS:E331  89169E02
        ret                                     ; CS:E335  C3
loc_E336:
        mov cx, [di+1Ch]                        ; CS:E336  8B4D1C
        mov dx, [di+1Eh]                        ; CS:E339  8B551E
        mov ax, [di]                            ; CS:E33C  8B05
        mov bx, [di+2]                          ; CS:E33E  8B5D02
        push ax                                 ; CS:E341  50
        push bx                                 ; CS:E342  53
        push cx                                 ; CS:E343  51
        push dx                                 ; CS:E344  52
        push bp                                 ; CS:E345  55
        mov bp, 10h                             ; CS:E346  BD1000
        add ax, bp                              ; CS:E349  03C5
        add bx, bp                              ; CS:E34B  03DD
        add cx, bp                              ; CS:E34D  03CD
        add dx, bp                              ; CS:E34F  03D5
        mov bp, 0FFE0h                          ; CS:E351  BDE0FF
        and ax, bp                              ; CS:E354  23C5
        and bx, bp                              ; CS:E356  23DD
        and cx, bp                              ; CS:E358  23CD
        and dx, bp                              ; CS:E35A  23D5
        pop bp                                  ; CS:E35C  5D
        cmp cx, ax                              ; CS:E35D  3BC8
        jnz loc_E365                            ; CS:E35F  7504
        cmp dx, bx                              ; CS:E361  3BD3
        jz loc_E3B5                             ; CS:E363  7450
loc_E365:
        pop dx                                  ; CS:E365  5A
        pop cx                                  ; CS:E366  59
        pop bx                                  ; CS:E367  5B
        pop ax                                  ; CS:E368  58
        sub cx, ax                              ; CS:E369  2BC8
        sub dx, bx                              ; CS:E36B  2BD3
        sar cx, 1                               ; CS:E36D  D1F9
        sar cx, 1                               ; CS:E36F  D1F9
        sar cx, 1                               ; CS:E371  D1F9
        sar dx, 1                               ; CS:E373  D1FA
        sar dx, 1                               ; CS:E375  D1FA
        sar dx, 1                               ; CS:E377  D1FA
        mov ax, [di+16h]                        ; CS:E379  8B4516
        mov bl, [si+0Ch]                        ; CS:E37C  8A5C0C
        xor bh, bh                              ; CS:E37F  32FF
        cmp ax, bx                              ; CS:E381  3BC3
        jng loc_E386                            ; CS:E383  7E01
        xchg ax, bx                             ; CS:E385  93
loc_E386:
        mov bx, ax                              ; CS:E386  8BD8
        neg bx                                  ; CS:E388  F7DB
        or cx, cx                               ; CS:E38A  0BC9
        js loc_E396                             ; CS:E38C  7808
        cmp cx, ax                              ; CS:E38E  3BC8
        jng loc_E39C                            ; CS:E390  7E0A
        mov cx, ax                              ; CS:E392  8BC8
        jmp short loc_E39C                      ; CS:E394  EB06
loc_E396:
        cmp cx, bx                              ; CS:E396  3BCB
        jnl loc_E39C                            ; CS:E398  7D02
        mov cx, bx                              ; CS:E39A  8BCB
loc_E39C:
        or dx, dx                               ; CS:E39C  0BD2
        js loc_E3A8                             ; CS:E39E  7808
        cmp dx, ax                              ; CS:E3A0  3BD0
        jng loc_E3AE                            ; CS:E3A2  7E0A
        mov dx, ax                              ; CS:E3A4  8BD0
        jmp short loc_E3AE                      ; CS:E3A6  EB06
loc_E3A8:
        cmp dx, bx                              ; CS:E3A8  3BD3
        jnl loc_E3AE                            ; CS:E3AA  7D02
        mov dx, bx                              ; CS:E3AC  8BD3
loc_E3AE:
        add [di+12h], cx                        ; CS:E3AE  014D12
        add [di+14h], dx                        ; CS:E3B1  015514
        ret                                     ; CS:E3B4  C3
loc_E3B5:
        mov ax, [di+16h]                        ; CS:E3B5  8B4516
        mov bl, [si+0Ch]                        ; CS:E3B8  8A5C0C
        xor bh, bh                              ; CS:E3BB  32FF
        cmp ax, bx                              ; CS:E3BD  3BC3
        jng loc_E3C2                            ; CS:E3BF  7E01
        xchg ax, bx                             ; CS:E3C1  93
loc_E3C2:
        mov cx, [di+12h]                        ; CS:E3C2  8B4D12
        or cx, cx                               ; CS:E3C5  0BC9
        js loc_E3D1                             ; CS:E3C7  7808
        sub cx, ax                              ; CS:E3C9  2BC8
        jns loc_E3D7                            ; CS:E3CB  790A
        sub cx, cx                              ; CS:E3CD  2BC9
        jmp short loc_E3D7                      ; CS:E3CF  EB06
loc_E3D1:
        add cx, ax                              ; CS:E3D1  03C8
        js loc_E3D7                             ; CS:E3D3  7802
        xor cx, cx                              ; CS:E3D5  33C9
loc_E3D7:
        mov dx, [di+14h]                        ; CS:E3D7  8B5514
        or dx, dx                               ; CS:E3DA  0BD2
        js loc_E3E6                             ; CS:E3DC  7808
        sub dx, ax                              ; CS:E3DE  2BD0
        jns loc_E3EC                            ; CS:E3E0  790A
        xor dx, dx                              ; CS:E3E2  33D2
        jmp short loc_E3EC                      ; CS:E3E4  EB06
loc_E3E6:
        add dx, ax                              ; CS:E3E6  03D0
        js loc_E3EC                             ; CS:E3E8  7802
        xor dx, dx                              ; CS:E3EA  33D2
loc_E3EC:
        mov [di+12h], cx                        ; CS:E3EC  894D12
        mov [di+14h], dx                        ; CS:E3EF  895514
        mov byte ptr [di+1Bh], 1                ; CS:E3F2  C6451B01
        pop dx                                  ; CS:E3F6  5A
        pop cx                                  ; CS:E3F7  59
        pop bx                                  ; CS:E3F8  5B
        pop ax                                  ; CS:E3F9  58
        cmp byte ptr [di+19h], 0                ; CS:E3FA  807D1900
        jz loc_E42A                             ; CS:E3FE  742A
        cmp byte ptr [di+19h], 1                ; CS:E400  807D1901
        jz loc_E42A                             ; CS:E404  7424
        push bp                                 ; CS:E406  55
        mov bp, 4                               ; CS:E407  BD0400
        add ax, bp                              ; CS:E40A  03C5
        add bx, bp                              ; CS:E40C  03DD
        add cx, bp                              ; CS:E40E  03CD
        add dx, bp                              ; CS:E410  03D5
        mov bp, 0FFF8h                          ; CS:E412  BDF8FF
        and ax, bp                              ; CS:E415  23C5
        and bx, bp                              ; CS:E417  23DD
        and cx, bp                              ; CS:E419  23CD
        and dx, bp                              ; CS:E41B  23D5
        pop bp                                  ; CS:E41D  5D
        cmp cx, ax                              ; CS:E41E  3BC8
        jnz loc_E42A                            ; CS:E420  7508
        cmp dx, bx                              ; CS:E422  3BD3
        jnz loc_E42A                            ; CS:E424  7504
        mov byte ptr [di+25h], 1                ; CS:E426  C6452501
loc_E42A:
        ret                                     ; CS:E42A  C3
loc_E42B:
        cmp word ptr [g_invuln_timer], 0        ; CS:E42B  833EFA0200
        jz loc_E433                             ; CS:E430  7401
        ret                                     ; CS:E432  C3
loc_E433:
        cmp byte ptr [di+25h], 0                ; CS:E433  807D2500
        jz loc_E447                             ; CS:E437  740E
        push ax                                 ; CS:E439  50
        mov ax, [di+1Ch]                        ; CS:E43A  8B451C
        mov [di], ax                            ; CS:E43D  8905
        mov ax, [di+1Eh]                        ; CS:E43F  8B451E
        mov [di+2], ax                          ; CS:E442  894502
        pop ax                                  ; CS:E445  58
        ret                                     ; CS:E446  C3
loc_E447:
        add [di], cx                            ; CS:E447  010D
        add [di+2], dx                          ; CS:E449  015502
        ret                                     ; CS:E44C  C3
loc_E44D:
        mov al, [si+0Bh]                        ; CS:E44D  8A440B
        cbw                                     ; CS:E450  98
        mov bx, ax                              ; CS:E451  8BD8
        neg bx                                  ; CS:E453  F7DB
        mov cx, [di+12h]                        ; CS:E455  8B4D12
        or cx, cx                               ; CS:E458  0BC9
        js loc_E464                             ; CS:E45A  7808
        cmp cx, ax                              ; CS:E45C  3BC8
        jng loc_E46A                            ; CS:E45E  7E0A
        mov cx, ax                              ; CS:E460  8BC8
        jmp short loc_E46A                      ; CS:E462  EB06
loc_E464:
        cmp cx, bx                              ; CS:E464  3BCB
        jnl loc_E46A                            ; CS:E466  7D02
        mov cx, bx                              ; CS:E468  8BCB
loc_E46A:
        mov dx, [di+14h]                        ; CS:E46A  8B5514
        or dx, dx                               ; CS:E46D  0BD2
        js loc_E479                             ; CS:E46F  7808
        cmp dx, ax                              ; CS:E471  3BD0
        jng loc_E47F                            ; CS:E473  7E0A
        mov dx, ax                              ; CS:E475  8BD0
        jmp short loc_E47F                      ; CS:E477  EB06
loc_E479:
        cmp dx, bx                              ; CS:E479  3BD3
        jnl loc_E47F                            ; CS:E47B  7D02
        mov dx, bx                              ; CS:E47D  8BD3
loc_E47F:
        mov [di+12h], cx                        ; CS:E47F  894D12
        mov [di+14h], dx                        ; CS:E482  895514
        ret                                     ; CS:E485  C3
loc_E486:
        ret                                     ; CS:E486  C3
loc_E487:
        cmp byte ptr [si+0Fh], 0                ; CS:E487  807C0F00
        jz loc_E486                             ; CS:E48B  74F9
        call loc_E4E2                           ; CS:E48D  E85200
        mov ax, cx                              ; CS:E490  8BC1
        or ax, dx                               ; CS:E492  0BC2
        jz loc_E486                             ; CS:E494  74F0
        mov word ptr [di+16h], 0Ah              ; CS:E496  C745160A00
        mov byte ptr [di+25h], 0                ; CS:E49B  C6452500
        shl cx, 1                               ; CS:E49F  D1E1
        shl dx, 1                               ; CS:E4A1  D1E2
        mov al, [si+0Ch]                        ; CS:E4A3  8A440C
        cbw                                     ; CS:E4A6  98
        mov bx, ax                              ; CS:E4A7  8BD8
        neg bx                                  ; CS:E4A9  F7DB
        or cx, cx                               ; CS:E4AB  0BC9
        jz loc_E4BF                             ; CS:E4AD  7410
        js loc_E4B9                             ; CS:E4AF  7808
        cmp cx, ax                              ; CS:E4B1  3BC8
        jng loc_E4BF                            ; CS:E4B3  7E0A
        mov cx, ax                              ; CS:E4B5  8BC8
        jmp short loc_E4BF                      ; CS:E4B7  EB06
loc_E4B9:
        cmp cx, bx                              ; CS:E4B9  3BCB
        jnl loc_E4BF                            ; CS:E4BB  7D02
        mov cx, bx                              ; CS:E4BD  8BCB
loc_E4BF:
        or dx, dx                               ; CS:E4BF  0BD2
        jz loc_E4D3                             ; CS:E4C1  7410
        js loc_E4CD                             ; CS:E4C3  7808
        cmp dx, ax                              ; CS:E4C5  3BD0
        jng loc_E4D3                            ; CS:E4C7  7E0A
        mov dx, ax                              ; CS:E4C9  8BD0
        jmp short loc_E4D3                      ; CS:E4CB  EB06
loc_E4CD:
        cmp dx, bx                              ; CS:E4CD  3BD3
        jnl loc_E4D3                            ; CS:E4CF  7D02
        mov dx, bx                              ; CS:E4D1  8BD3
loc_E4D3:
        add cx, [298h]                          ; CS:E4D3  030E9802
        add dx, [29Ah]                          ; CS:E4D7  03169A02
        mov [di+12h], cx                        ; CS:E4DB  894D12
        mov [di+14h], dx                        ; CS:E4DE  895514
        ret                                     ; CS:E4E1  C3
loc_E4E2:
        mov [2A0h], si                          ; CS:E4E2  8936A002
        mov [2A4h], bp                          ; CS:E4E6  892EA402
        mov [2A2h], di                          ; CS:E4EA  893EA202
        mov word ptr [2A6h], 0DA08h             ; CS:E4EE  C706A60208DA
        mov word ptr [2A8h], 0DA68h             ; CS:E4F4  C706A80268DA
        mov cl, 2Fh                             ; CS:E4FA  B12F
        mov ch, 0Fh                             ; CS:E4FC  B50F
        sub ch, [si+0Fh]                        ; CS:E4FE  2A6C0F
        inc ch                                  ; CS:E501  FEC5
        and ch, 0Fh                             ; CS:E503  80E50F
        mov si, [2A2h]                          ; CS:E506  8B36A202
        mov ax, [si]                            ; CS:E50A  8B04
        mov bx, [si+2]                          ; CS:E50C  8B5C02
        mov si, 16CAh                           ; CS:E50F  BECA16
        sub ax, [g_cam_x]                       ; CS:E512  2B060A00
        sub bx, [g_cam_y]                       ; CS:E516  2B1E0C00
        cmp ax, 140h                            ; CS:E51A  3D4001
        jnl loc_E585                            ; CS:E51D  7D66
        cmp ax, 0FFE0h                          ; CS:E51F  3DE0FF
        jng loc_E585                            ; CS:E522  7E61
        cmp bx, 0FFF0h                          ; CS:E524  83FBF0
        jng loc_E585                            ; CS:E527  7E5C
        cmp bx, 0C0h                            ; CS:E529  81FBC000
        jnl loc_E585                            ; CS:E52D  7D56
        test ax, 4                              ; CS:E52F  A90400
        jz loc_E535                             ; CS:E532  7401
        inc si                                  ; CS:E534  46
loc_E535:
        sar ax, 1                               ; CS:E535  D1F8
        sar ax, 1                               ; CS:E537  D1F8
        sar ax, 1                               ; CS:E539  D1F8
        add si, ax                              ; CS:E53B  03F0
        and bx, 0FFF8h                          ; CS:E53D  83E3F8
        shl bx, 1                               ; CS:E540  D1E3
        add si, bx                              ; CS:E542  03F3
        shl bx, 1                               ; CS:E544  D1E3
        add si, bx                              ; CS:E546  03F3
        xor dx, dx                              ; CS:E548  33D2
        mov bp, dx                              ; CS:E54A  8BEA
        mov al, ch                              ; CS:E54C  8AC5
        cbw                                     ; CS:E54E  98
        shl ax, 1                               ; CS:E54F  D1E0
        shl ax, 1                               ; CS:E551  D1E0
        mov di, ax                              ; CS:E553  8BF8
        xor ax, ax                              ; CS:E555  33C0
        push si                                 ; CS:E557  56
        mov si, [2A2h]                          ; CS:E558  8B36A202
        cmp word ptr [si+0Ah], 0                ; CS:E55C  837C0A00
        jz loc_E58E                             ; CS:E560  742C
        cmp byte ptr [si+24h], 0                ; CS:E562  807C2400
        pop si                                  ; CS:E566  5E
        jz loc_E58F                             ; CS:E567  7426
loc_E569:
        push si                                 ; CS:E569  56
        mov si, [2A6h]                          ; CS:E56A  8B36A602
        mov bx, [si]                            ; CS:E56E  8B1C
        add word ptr [2A6h], 2                  ; CS:E570  8306A60202
        pop si                                  ; CS:E575  5E
        cmp byte ptr [bx+si], 0                 ; CS:E576  803800
        jnz loc_E5D1                            ; CS:E579  7556
loc_E57B:
        add [2A8h], ax                          ; CS:E57B  0106A802
        sub cl, ch                              ; CS:E57F  2ACD
        jns loc_E569                            ; CS:E581  79E6
        jmp short loc_E5AA                      ; CS:E583  EB25
loc_E585:
        xor ax, ax                              ; CS:E585  33C0
        mov cx, ax                              ; CS:E587  8BC8
        mov dx, ax                              ; CS:E589  8BD0
        jmp short loc_E5AC                      ; CS:E58B  EB1F
        ret                                     ; CS:E58D  C3
loc_E58E:
        pop si                                  ; CS:E58E  5E
loc_E58F:
        push si                                 ; CS:E58F  56
        mov si, [2A6h]                          ; CS:E590  8B36A602
        mov bx, [si]                            ; CS:E594  8B1C
        add word ptr [2A6h], 2                  ; CS:E596  8306A60202
        pop si                                  ; CS:E59B  5E
        mov bl, [bx+si]                         ; CS:E59C  8A18
        or bl, bl                               ; CS:E59E  0ADB
        jnz loc_E5B9                            ; CS:E5A0  7517
loc_E5A2:
        add [2A8h], ax                          ; CS:E5A2  0106A802
        sub cl, ch                              ; CS:E5A6  2ACD
        jns loc_E58F                            ; CS:E5A8  79E5
loc_E5AA:
        mov cx, bp                              ; CS:E5AA  8BCD
loc_E5AC:
        mov di, [2A2h]                          ; CS:E5AC  8B3EA202
        mov si, [2A0h]                          ; CS:E5B0  8B36A002
        mov bp, [2A4h]                          ; CS:E5B4  8B2EA402
        ret                                     ; CS:E5B8  C3
loc_E5B9:
        cmp bl, 0FDh                            ; CS:E5B9  80FBFD
        jz loc_E5A2                             ; CS:E5BC  74E4
        test ax, 2                              ; CS:E5BE  A90200
        jnz loc_E5A2                            ; CS:E5C1  75DF
        inc ax                                  ; CS:E5C3  40
        push si                                 ; CS:E5C4  56
        mov si, [2A8h]                          ; CS:E5C5  8B36A802
        add bp, [si]                            ; CS:E5C9  032C
        add dx, [si+2]                          ; CS:E5CB  035402
        pop si                                  ; CS:E5CE  5E
        jmp short loc_E5A2                      ; CS:E5CF  EBD1
loc_E5D1:
        test ax, 2                              ; CS:E5D1  A90200
        jnz loc_E57B                            ; CS:E5D4  75A5
        inc ax                                  ; CS:E5D6  40
        push si                                 ; CS:E5D7  56
        mov si, [2A8h]                          ; CS:E5D8  8B36A802
        add bp, [si]                            ; CS:E5DC  032C
        add dx, [si+2]                          ; CS:E5DE  035402
        pop si                                  ; CS:E5E1  5E
        jmp short loc_E57B                      ; CS:E5E2  EB97
loc_E5E4:
        cmp cx, 1                               ; CS:E5E4  83F901
        jz loc_E60F                             ; CS:E5E7  7426
        and bx, 0F0h                            ; CS:E5E9  81E3F000
        shr bx, 1                               ; CS:E5ED  D1EB
        shr bx, 1                               ; CS:E5EF  D1EB
        shr bx, 1                               ; CS:E5F1  D1EB
        shr bx, 1                               ; CS:E5F3  D1EB
        mov [g_barrier_step_budget], bx         ; CS:E5F5  891EF001
        mov ax, [di]                            ; CS:E5F9  8B05
        mov bx, [di+2]                          ; CS:E5FB  8B5D02
        add ax, 10h                             ; CS:E5FE  051000
        push si                                 ; CS:E601  56
        push di                                 ; CS:E602  57
        push bp                                 ; CS:E603  55
        call loc_DBC6                           ; CS:E604  E8BFF5
        pop bp                                  ; CS:E607  5D
        pop di                                  ; CS:E608  5F
        pop si                                  ; CS:E609  5E
        pop dx                                  ; CS:E60A  5A
        pop cx                                  ; CS:E60B  59
        pop bx                                  ; CS:E60C  5B
        pop ax                                  ; CS:E60D  58
        ret                                     ; CS:E60E  C3
loc_E60F:
        push bp                                 ; CS:E60F  55
        and bx, 0F0h                            ; CS:E610  81E3F000
        shr bx, 1                               ; CS:E614  D1EB
        shr bx, 1                               ; CS:E616  D1EB
        shr bx, 1                               ; CS:E618  D1EB
        shr bx, 1                               ; CS:E61A  D1EB
        mov [g_barrier_step_budget], bx         ; CS:E61C  891EF001
        mov cx, [g_hero_x]                      ; CS:E620  8B0E7A01
        add cx, 8                               ; CS:E624  83C108
        mov dx, [g_hero_y]                      ; CS:E627  8B167C01
        add dx, 6                               ; CS:E62B  83C206
        call 3836h                              ; CS:E62E  E80552
        and ax, 3Fh                             ; CS:E631  253F00
        sub ax, 1Fh                             ; CS:E634  2D1F00
        add cx, ax                              ; CS:E637  03C8
        call 3836h                              ; CS:E639  E8FA51
        and ax, 3Fh                             ; CS:E63C  253F00
        sub ax, 1Fh                             ; CS:E63F  2D1F00
        add dx, ax                              ; CS:E642  03D0
        mov ax, [di]                            ; CS:E644  8B05
        mov bx, [di+2]                          ; CS:E646  8B5D02
        add ax, 10h                             ; CS:E649  051000
        push si                                 ; CS:E64C  56
        push di                                 ; CS:E64D  57
        call loc_DBD4                           ; CS:E64E  E883F5
        pop di                                  ; CS:E651  5F
        pop si                                  ; CS:E652  5E
        pop bp                                  ; CS:E653  5D
        pop dx                                  ; CS:E654  5A
        pop cx                                  ; CS:E655  59
        pop bx                                  ; CS:E656  5B
        pop ax                                  ; CS:E657  58
        ret                                     ; CS:E658  C3

; -----------------------------------------------------------------------------
; entity_shared_step_E659  (CS:0xE659-0xED14)
; Shared helper called by both System A (g_sys_selector=0) and System B (0xFF);
; reads [DI+0x0A] movement mode only under System B.
; Ref: docs/entity-systems-spawning.md [STATIC]
; -----------------------------------------------------------------------------
entity_shared_step_E659:
        push ax                                 ; CS:E659  50
        push bx                                 ; CS:E65A  53
        push cx                                 ; CS:E65B  51
        push dx                                 ; CS:E65C  52
        mov al, [si+6]                          ; CS:E65D  8A4406
        or al, al                               ; CS:E660  0AC0
        jz loc_E6BE                             ; CS:E662  745A
        mov bl, al                              ; CS:E664  8AD8
        and ax, 0Fh                             ; CS:E666  250F00
        jz loc_E6BE                             ; CS:E669  7453
        dec word ptr [di+0Eh]                   ; CS:E66B  FF4D0E
        jnz loc_E6BE                            ; CS:E66E  754E
        mov cl, 10h                             ; CS:E670  B110
        sub cl, al                              ; CS:E672  2AC8
        xor ch, ch                              ; CS:E674  32ED
        shl cx, 1                               ; CS:E676  D1E1
        shl cx, 1                               ; CS:E678  D1E1
        mov [di+0Eh], cx                        ; CS:E67A  894D0E
        mov cx, [si+4]                          ; CS:E67D  8B4C04
        xchg cl, ch                             ; CS:E680  86CD
        shr cx, 1                               ; CS:E682  D1E9
        shr cx, 1                               ; CS:E684  D1E9
        shr cx, 1                               ; CS:E686  D1E9
        shr cx, 1                               ; CS:E688  D1E9
        and cx, 3                               ; CS:E68A  83E103
        jz loc_E692                             ; CS:E68D  7403
        jmp loc_E5E4                            ; CS:E68F  E952FF
loc_E692:
        and bx, 0F0h                            ; CS:E692  81E3F000
        shr bx, 1                               ; CS:E696  D1EB
        shr bx, 1                               ; CS:E698  D1EB
        shr bx, 1                               ; CS:E69A  D1EB
        shr bx, 1                               ; CS:E69C  D1EB
        cmp byte ptr [g_sys_selector], 0        ; CS:E69E  803EC20300
        js loc_E6D4                             ; CS:E6A3  782F
        cmp word ptr [di+12h], 0                ; CS:E6A5  837D1200
        jz loc_E6BE                             ; CS:E6A9  7413
        jns loc_E6C3                            ; CS:E6AB  7916
loc_E6AD:
        neg bx                                  ; CS:E6AD  F7DB
        mov [206h], bx                          ; CS:E6AF  891E0602
        mov ax, [di]                            ; CS:E6B3  8B05
        mov bx, [di+2]                          ; CS:E6B5  8B5D02
        sub ax, 8                               ; CS:E6B8  2D0800
        call 1FE7h                              ; CS:E6BB  E82939
loc_E6BE:
        pop dx                                  ; CS:E6BE  5A
        pop cx                                  ; CS:E6BF  59
        pop bx                                  ; CS:E6C0  5B
        pop ax                                  ; CS:E6C1  58
        ret                                     ; CS:E6C2  C3
loc_E6C3:
        mov [206h], bx                          ; CS:E6C3  891E0602
        mov ax, [di]                            ; CS:E6C7  8B05
        mov bx, [di+2]                          ; CS:E6C9  8B5D02
        add ax, 20h                             ; CS:E6CC  052000
        call 2039h                              ; CS:E6CF  E86739
        jmp short loc_E6BE                      ; CS:E6D2  EBEA
loc_E6D4:
        mov cx, [di+0Ah]                        ; CS:E6D4  8B4D0A
        mov ax, [0D95Ah]                        ; CS:E6D7  A15AD9
        shr ax, cl                              ; CS:E6DA  D3E8
        test ax, 1                              ; CS:E6DC  A90100
        jnz loc_E6AD                            ; CS:E6DF  75CC
        jmp short loc_E6C3                      ; CS:E6E1  EBE0
        ret                                     ; CS:E6E3  C3
loc_E6E4:
        cmp byte ptr [di+24h], 0                ; CS:E6E4  807D2400
        js loc_E6F1                             ; CS:E6E8  7807
        mov cl, [di+24h]                        ; CS:E6EA  8A4D24
        mov dl, cl                              ; CS:E6ED  8AD1
        jmp short loc_E76B                      ; CS:E6EF  EB7A
loc_E6F1:
        cmp byte ptr [bp+12h], 0                ; CS:E6F1  807E1200
        jz loc_E748                             ; CS:E6F5  7451
        mov cl, [3C4h]                          ; CS:E6F7  8A0EC403
        mov ax, 1                               ; CS:E6FB  B80100
        shl ax, cl                              ; CS:E6FE  D3E0
        mov cx, [bp+14h]                        ; CS:E700  8B4E14
        test ax, cx                             ; CS:E703  85C8
        jnz loc_E748                            ; CS:E705  7541
        mov cl, [si+0Ah]                        ; CS:E707  8A4C0A
        call 3836h                              ; CS:E70A  E82951
        and ax, 7Fh                             ; CS:E70D  257F00
        cmp ax, cx                              ; CS:E710  3BC1
        jnl loc_E748                            ; CS:E712  7D34
        mov al, [bp+12h]                        ; CS:E714  8A4612
        cbw                                     ; CS:E717  98
        shl ax, 1                               ; CS:E718  D1E0
        mov bx, ax                              ; CS:E71A  8BD8
        shl ax, 1                               ; CS:E71C  D1E0
        shl ax, 1                               ; CS:E71E  D1E0
        add bx, ax                              ; CS:E720  03D8
        cmp bx, [bp+16h]                        ; CS:E722  3B5E16
        jg loc_E748                             ; CS:E725  7F21
        inc byte ptr [bp+12h]                   ; CS:E727  FE4612
        mov al, [bp+12h]                        ; CS:E72A  8A4612
        mov [di+19h], al                        ; CS:E72D  884519
        mov cl, [3C4h]                          ; CS:E730  8A0EC403
        mov bx, [bp+14h]                        ; CS:E734  8B5E14
        mov ax, 1                               ; CS:E737  B80100
        shl ax, cl                              ; CS:E73A  D3E0
        or bx, ax                               ; CS:E73C  0BD8
        mov [bp+14h], bx                        ; CS:E73E  895E14
        mov byte ptr [di+24h], 4                ; CS:E741  C6452404
        jmp loc_E7DB                            ; CS:E745  E99300
loc_E748:
        mov cl, [si+8]                          ; CS:E748  8A4C08
        mov dx, cx                              ; CS:E74B  8BD1
        and cx, 0Fh                             ; CS:E74D  83E10F
        and dx, 0F0h                            ; CS:E750  81E2F000
        shr dx, 1                               ; CS:E754  D1EA
        shr dx, 1                               ; CS:E756  D1EA
        shr dx, 1                               ; CS:E758  D1EA
        shr dx, 1                               ; CS:E75A  D1EA
        mov bl, [si+9]                          ; CS:E75C  8A5C09
        call 3836h                              ; CS:E75F  E8D450
        and ax, 7Fh                             ; CS:E762  257F00
        cmp bl, al                              ; CS:E765  3AD8
        jnl loc_E76B                            ; CS:E767  7D02
loc_E769:
        xchg cx, dx                             ; CS:E769  87CA
loc_E76B:
        push si                                 ; CS:E76B  56
        mov si, 0D95Ch                          ; CS:E76C  BE5CD9
        mov al, cl                              ; CS:E76F  8AC1
        shl al, 1                               ; CS:E771  D0E0
        cbw                                     ; CS:E773  98
        add si, ax                              ; CS:E774  03F0
        mov ax, [si]                            ; CS:E776  8B04
        pop si                                  ; CS:E778  5E
        jmp ax                                  ; CS:E779  FFE0
        push cx                                 ; CS:E77B  51
        push dx                                 ; CS:E77C  52
        cmp word ptr [di+24h], 0                ; CS:E77D  837D2400
        jz loc_E7C4                             ; CS:E781  7441
        mov cl, [si+0Ah]                        ; CS:E783  8A4C0A
        or cl, cl                               ; CS:E786  0AC9
        jz loc_E7C4                             ; CS:E788  743A
        cmp byte ptr [di+19h], 1                ; CS:E78A  807D1901
        jnz loc_E7B6                            ; CS:E78E  7526
        mov al, [bp+12h]                        ; CS:E790  8A4612
        mov bl, [bp+13h]                        ; CS:E793  8A5E13
        cbw                                     ; CS:E796  98
        shl ax, 1                               ; CS:E797  D1E0
        shl ax, 1                               ; CS:E799  D1E0
        shl ax, 1                               ; CS:E79B  D1E0
        shl ax, 1                               ; CS:E79D  D1E0
        shl ax, 1                               ; CS:E79F  D1E0
        shl ax, 1                               ; CS:E7A1  D1E0
        shl ax, 1                               ; CS:E7A3  D1E0
        xor bh, bh                              ; CS:E7A5  32FF
        cwd                                     ; CS:E7A7  99
        div bx                                  ; CS:E7A8  F7F3
        sub ch, ch                              ; CS:E7AA  2AED
        cmp ax, cx                              ; CS:E7AC  3BC1
        pop dx                                  ; CS:E7AE  5A
        pop cx                                  ; CS:E7AF  59
        jl loc_E769                             ; CS:E7B0  7CB7
        push cx                                 ; CS:E7B2  51
        push dx                                 ; CS:E7B3  52
        jmp short loc_E7C4                      ; CS:E7B4  EB0E
loc_E7B6:
        call 3836h                              ; CS:E7B6  E87D50
        and ax, 7Fh                             ; CS:E7B9  257F00
        cmp ax, cx                              ; CS:E7BC  3BC1
        jg loc_E7C4                             ; CS:E7BE  7F04
        pop dx                                  ; CS:E7C0  5A
        pop cx                                  ; CS:E7C1  59
        jmp short loc_E769                      ; CS:E7C2  EBA5
loc_E7C4:
        pop dx                                  ; CS:E7C4  5A
        pop cx                                  ; CS:E7C5  59
        mov byte ptr [di+24h], 0                ; CS:E7C6  C6452400
        mov ax, [g_hero_x]                      ; CS:E7CA  A17A01
        mov bx, [g_hero_y]                      ; CS:E7CD  8B1E7C01
        add bx, 8                               ; CS:E7D1  83C308
        mov [di+1Ch], ax                        ; CS:E7D4  89451C
        mov [di+1Eh], bx                        ; CS:E7D7  895D1E
        ret                                     ; CS:E7DA  C3
loc_E7DB:
        cmp word ptr [di+16h], 2                ; CS:E7DB  837D1602
        jnl loc_E7E6                            ; CS:E7DF  7D05
        mov word ptr [di+16h], 2                ; CS:E7E1  C745160200
loc_E7E6:
        mov al, [di+19h]                        ; CS:E7E6  8A4519
        cbw                                     ; CS:E7E9  98
        dec ax                                  ; CS:E7EA  48
        shl ax, 1                               ; CS:E7EB  D1E0
        shl ax, 1                               ; CS:E7ED  D1E0
        shl ax, 1                               ; CS:E7EF  D1E0
        shl ax, 1                               ; CS:E7F1  D1E0
        mov bx, ax                              ; CS:E7F3  8BD8
        sub bx, 8                               ; CS:E7F5  83EB08
        push bp                                 ; CS:E7F8  55
        mov ax, [bp+0E0h]                       ; CS:E7F9  8B86E000
        sub ax, bx                              ; CS:E7FD  2BC3
        jns loc_E804                            ; CS:E7FF  7903
        add ax, 190h                            ; CS:E801  059001
loc_E804:
        add bp, ax                              ; CS:E804  03E8
        mov ax, [bp+18h]                        ; CS:E806  8B4618
        mov bp, [bp+1Ah]                        ; CS:E809  8B6E1A
        mov bx, [si+4]                          ; CS:E80C  8B5C04
        xchg bl, bh                             ; CS:E80F  86DF
        xchg bx, bp                             ; CS:E811  87DD
        and bp, 0C0h                            ; CS:E813  81E5C000
        jnz loc_E821                            ; CS:E817  7508
        pop bp                                  ; CS:E819  5D
        mov [di+1Ch], ax                        ; CS:E81A  89451C
        mov [di+1Eh], bx                        ; CS:E81D  895D1E
        ret                                     ; CS:E820  C3
loc_E821:
        cmp bp, 80h                             ; CS:E821  81FD8000
        pop bp                                  ; CS:E825  5D
        jz loc_E828                             ; CS:E826  7400
loc_E828:
        mov si, 40B0h                           ; CS:E828  BEB040
        mov al, [bp+12h]                        ; CS:E82B  8A4612
        cbw                                     ; CS:E82E  98
        sub ax, 2                               ; CS:E82F  2D0200
        mov bx, 0D96Eh                          ; CS:E832  BB6ED9
        shl ax, 1                               ; CS:E835  D1E0
        add bx, ax                              ; CS:E837  03D8
        shl ax, 1                               ; CS:E839  D1E0
        shl ax, 1                               ; CS:E83B  D1E0
        add bx, ax                              ; CS:E83D  03D8
        mov al, [di+19h]                        ; CS:E83F  8A4519
        cbw                                     ; CS:E842  98
        sub ax, 2                               ; CS:E843  2D0200
        add bx, ax                              ; CS:E846  03D8
        mov al, [bx]                            ; CS:E848  8A07
        add al, [bp+0E2h]                       ; CS:E84A  0286E200
        jns loc_E852                            ; CS:E84E  7902
        sub al, 80h                             ; CS:E850  2C80
loc_E852:
        cbw                                     ; CS:E852  98
        shl ax, 1                               ; CS:E853  D1E0
        shl ax, 1                               ; CS:E855  D1E0
        shl ax, 1                               ; CS:E857  D1E0
        add si, ax                              ; CS:E859  03F0
        mov ax, [si]                            ; CS:E85B  8B04
        mov bx, [si+100h]                       ; CS:E85D  8B9C0001
        mov cl, 0Ah                             ; CS:E861  B10A
        sar ax, cl                              ; CS:E863  D3F8
        sar bx, cl                              ; CS:E865  D3FB
        mov cx, [bp+0E0h]                       ; CS:E867  8B8EE000
        sub cx, 4                               ; CS:E86B  83E904
        jns loc_E874                            ; CS:E86E  7904
        add cx, 190h                            ; CS:E870  81C19001
loc_E874:
        push bp                                 ; CS:E874  55
        add bp, cx                              ; CS:E875  03E9
        push ax                                 ; CS:E877  50
        push bx                                 ; CS:E878  53
        add ax, [bp+18h]                        ; CS:E879  034618
        add bx, [bp+1Ah]                        ; CS:E87C  035E1A
        mov [di+1Ch], ax                        ; CS:E87F  89451C
        mov [di+1Eh], bx                        ; CS:E882  895D1E
        pop bx                                  ; CS:E885  5B
        pop ax                                  ; CS:E886  58
        pop bp                                  ; CS:E887  5D
        mov si, [bp+2]                          ; CS:E888  8B7602
        ret                                     ; CS:E88B  C3
        cmp word ptr [di+10h], 0                ; CS:E88C  837D1000
        js loc_E89C                             ; CS:E890  780A
loc_E892:
        cmp dl, cl                              ; CS:E892  3AD1
        jnz loc_E899                            ; CS:E894  7503
        jmp loc_E9DA                            ; CS:E896  E94101
loc_E899:
        jmp loc_E769                            ; CS:E899  E9CDFE
loc_E89C:
        cmp byte ptr [398h], 0                  ; CS:E89C  803E980300
        jz loc_E892                             ; CS:E8A1  74EF
        mov si, [208h]                          ; CS:E8A3  8B360802
        mov ax, [si]                            ; CS:E8A7  8B04
        mov bx, [si+2]                          ; CS:E8A9  8B5C02
        add ax, [g_cam_x]                       ; CS:E8AC  03060A00
        add bx, [g_cam_y]                       ; CS:E8B0  031E0C00
        sub ax, 8                               ; CS:E8B4  2D0800
        sub bx, 8                               ; CS:E8B7  83EB08
        mov dx, [si+4]                          ; CS:E8BA  8B5404
        mov si, [bp+2]                          ; CS:E8BD  8B7602
        mov cx, [si+4]                          ; CS:E8C0  8B4C04
        xchg cl, ch                             ; CS:E8C3  86CD
        cmp dx, 0C0h                            ; CS:E8C5  81FAC000
        jl loc_E8CF                             ; CS:E8C9  7C04
        shr cx, 1                               ; CS:E8CB  D1E9
        shr cx, 1                               ; CS:E8CD  D1E9
loc_E8CF:
        and cx, 3                               ; CS:E8CF  83E103
        jnz loc_E8F1                            ; CS:E8D2  751D
        push bp                                 ; CS:E8D4  55
        push bx                                 ; CS:E8D5  53
        mov bx, ax                              ; CS:E8D6  8BD8
        call 3836h                              ; CS:E8D8  E85B4F
        and ax, 0Fh                             ; CS:E8DB  250F00
        sub ax, 8                               ; CS:E8DE  2D0800
        add bx, ax                              ; CS:E8E1  03D8
        call 3836h                              ; CS:E8E3  E8504F
        and ax, 0Fh                             ; CS:E8E6  250F00
        sub ax, 8                               ; CS:E8E9  2D0800
        xchg ax, bx                             ; CS:E8EC  93
        pop bp                                  ; CS:E8ED  5D
        add bx, bp                              ; CS:E8EE  03DD
        pop bp                                  ; CS:E8F0  5D
loc_E8F1:
        mov [di+1Ch], ax                        ; CS:E8F1  89451C
        mov [di+1Eh], bx                        ; CS:E8F4  895D1E
        mov byte ptr [di+1Bh], 0                ; CS:E8F7  C6451B00
        call loc_E90E                           ; CS:E8FB  E81000
        ret                                     ; CS:E8FE  C3
        mov byte ptr [di+1Bh], 0                ; CS:E8FF  C6451B00
        mov word ptr [di+10h], 0FFFFh           ; CS:E903  C74510FFFF
        mov byte ptr [di+24h], 0FFh             ; CS:E908  C64524FF
        ret                                     ; CS:E90C  C3
loc_E90D:
        ret                                     ; CS:E90D  C3
loc_E90E:
        cmp byte ptr [398h], 0                  ; CS:E90E  803E980300
        jz loc_E90D                             ; CS:E913  74F8
        cmp word ptr [di+10h], 0                ; CS:E915  837D1000
        jns loc_E90D                            ; CS:E919  79F2
        mov ax, [di]                            ; CS:E91B  8B05
        mov bx, [di+2]                          ; CS:E91D  8B5D02
        sub ax, 8                               ; CS:E920  2D0800
        sub bx, 8                               ; CS:E923  83EB08
        push bp                                 ; CS:E926  55
        push di                                 ; CS:E927  57
        mov di, 0B5DCh                          ; CS:E928  BFDCB5
        mov cl, [398h]                          ; CS:E92B  8A0E9803
        cmp cl, 14h                             ; CS:E92F  80F914
        jng loc_E936                            ; CS:E932  7E02
        mov cl, 14h                             ; CS:E934  B114
loc_E936:
        dec cl                                  ; CS:E936  FEC9
        sub ch, ch                              ; CS:E938  2AED
        mov bp, cx                              ; CS:E93A  8BE9
loc_E93C:
        mov dx, [di+4]                          ; CS:E93C  8B5504
        mov cx, [si+4]                          ; CS:E93F  8B4C04
        xchg cl, ch                             ; CS:E942  86CD
        cmp dx, 0C0h                            ; CS:E944  81FAC000
        jl loc_E94E                             ; CS:E948  7C04
        shr cx, 1                               ; CS:E94A  D1E9
        shr cx, 1                               ; CS:E94C  D1E9
loc_E94E:
        and cx, 3                               ; CS:E94E  83E103
        jz loc_E996                             ; CS:E951  7443
        mov cx, [di]                            ; CS:E953  8B0D
        mov dx, [di+2]                          ; CS:E955  8B5502
        add cx, 8                               ; CS:E958  83C108
        add dx, 8                               ; CS:E95B  83C208
        add cx, [g_cam_x]                       ; CS:E95E  030E0A00
        add dx, [g_cam_y]                       ; CS:E962  03160C00
        cmp ax, cx                              ; CS:E966  3BC1
        jg loc_E996                             ; CS:E968  7F2C
        cmp bx, dx                              ; CS:E96A  3BDA
        jg loc_E996                             ; CS:E96C  7F28
        sub cx, 30h                             ; CS:E96E  83E930
        sub dx, 30h                             ; CS:E971  83EA30
        cmp ax, cx                              ; CS:E974  3BC1
        jl loc_E996                             ; CS:E976  7C1E
        cmp bx, dx                              ; CS:E978  3BDA
        jl loc_E996                             ; CS:E97A  7C1A
        mov dx, bx                              ; CS:E97C  8BD3
        mov cx, [di]                            ; CS:E97E  8B0D
        mov dx, [di+2]                          ; CS:E980  8B5502
        add cx, [g_cam_x]                       ; CS:E983  030E0A00
        add dx, [g_cam_y]                       ; CS:E987  03160C00
        mov bp, [di+4]                          ; CS:E98B  8B6D04
        pop di                                  ; CS:E98E  5F
        push si                                 ; CS:E98F  56
        call loc_E99F                           ; CS:E990  E80C00
        pop si                                  ; CS:E993  5E
        pop bp                                  ; CS:E994  5D
        ret                                     ; CS:E995  C3
loc_E996:
        add di, 6                               ; CS:E996  83C706
        dec bp                                  ; CS:E999  4D
        jns loc_E93C                            ; CS:E99A  79A0
        pop di                                  ; CS:E99C  5F
        pop bp                                  ; CS:E99D  5D
        ret                                     ; CS:E99E  C3
loc_E99F:
        mov si, 8954h                           ; CS:E99F  BE5489
        mov ax, 0C7h                            ; CS:E9A2  B8C700
loc_E9A5:
        sub si, 8                               ; CS:E9A5  83EE08
        cmp word ptr [si+6], 0                  ; CS:E9A8  837C0600
        jz loc_E9B4                             ; CS:E9AC  7406
        cmp word ptr [si+4], 0                  ; CS:E9AE  837C0400
        jns loc_E9B8                            ; CS:E9B2  7904
loc_E9B4:
        dec ax                                  ; CS:E9B4  48
        jns loc_E9A5                            ; CS:E9B5  79EE
        ret                                     ; CS:E9B7  C3
loc_E9B8:
        cmp bp, [si+4]                          ; CS:E9B8  3B6C04
        jnz loc_E9B4                            ; CS:E9BB  75F7
        cmp cx, [si]                            ; CS:E9BD  3B0C
        jnz loc_E9B4                            ; CS:E9BF  75F3
        cmp dx, [si+2]                          ; CS:E9C1  3B5402
        jnz loc_E9B4                            ; CS:E9C4  75EE
        mov [di+20h], cx                        ; CS:E9C6  894D20
        mov [di+22h], dx                        ; CS:E9C9  895522
        mov [di+10h], bp                        ; CS:E9CC  896D10
        mov word ptr [si+4], 0FFFFh             ; CS:E9CF  C74404FFFF
        mov word ptr [si+6], 0                  ; CS:E9D4  C744060000
        ret                                     ; CS:E9D9  C3
loc_E9DA:
        mov byte ptr [di+24h], 0FFh             ; CS:E9DA  C64524FF
        mov bl, [si+0Dh]                        ; CS:E9DE  8A5C0D
        call 3836h                              ; CS:E9E1  E8524E
        and al, 7Fh                             ; CS:E9E4  247F
        cmp al, bl                              ; CS:E9E6  3AC3
        jg loc_EA09                             ; CS:E9E8  7F1F
        mov si, 3C5h                            ; CS:E9EA  BEC503
        push bp                                 ; CS:E9ED  55
        mov bx, 1                               ; CS:E9EE  BB0100
        mov dx, bx                              ; CS:E9F1  8BD3
        sub ax, ax                              ; CS:E9F3  2BC0
        mov bp, 5                               ; CS:E9F5  BD0500
loc_E9F8:
        mov cl, [bx+si]                         ; CS:E9F8  8A08
        cmp cl, al                              ; CS:E9FA  3AC8
        jng loc_EA02                            ; CS:E9FC  7E04
        mov al, cl                              ; CS:E9FE  8AC1
        mov dx, bx                              ; CS:EA00  8BD3
loc_EA02:
        inc bx                                  ; CS:EA02  43
        dec bp                                  ; CS:EA03  4D
        jns loc_E9F8                            ; CS:EA04  79F2
        pop bp                                  ; CS:EA06  5D
        jmp short loc_EA13                      ; CS:EA07  EB0A
loc_EA09:
        call 3836h                              ; CS:EA09  E82A4E
        and ax, 7                               ; CS:EA0C  250700
        jz loc_EA09                             ; CS:EA0F  74F8
        mov dx, ax                              ; CS:EA11  8BD0
loc_EA13:
        call loc_EC12                           ; CS:EA13  E8FC01
        cmp dl, al                              ; CS:EA16  3AD0
        jz loc_EA7C                             ; CS:EA18  7462
        call loc_EAF7                           ; CS:EA1A  E8DA00
        call loc_EB1A                           ; CS:EA1D  E8FA00
        or cl, cl                               ; CS:EA20  0AC9
        js loc_EA39                             ; CS:EA22  7815
        or ch, ch                               ; CS:EA24  0AED
        js loc_EA2E                             ; CS:EA26  7806
        cmp ch, cl                              ; CS:EA28  3AE9
        jz loc_EA46                             ; CS:EA2A  741A
        jg loc_EA39                             ; CS:EA2C  7F0B
loc_EA2E:
        inc al                                  ; CS:EA2E  FEC0
        cmp al, 7                               ; CS:EA30  3C07
        jl loc_EA7C                             ; CS:EA32  7C48
        mov ax, 1                               ; CS:EA34  B80100
        jmp short loc_EA7C                      ; CS:EA37  EB43
loc_EA39:
        or ch, ch                               ; CS:EA39  0AED
        js loc_EA7C                             ; CS:EA3B  783F
        dec al                                  ; CS:EA3D  FEC8
        jnz loc_EA7C                            ; CS:EA3F  753B
        mov ax, 6                               ; CS:EA41  B80600
        jmp short loc_EA7C                      ; CS:EA44  EB36
loc_EA46:
        mov bl, al                              ; CS:EA46  8AD8
        mov bh, bl                              ; CS:EA48  8AFB
        inc bh                                  ; CS:EA4A  FEC7
        cmp bh, 7                               ; CS:EA4C  80FF07
        jl loc_EA53                             ; CS:EA4F  7C02
        mov bh, 1                               ; CS:EA51  B701
loc_EA53:
        dec bl                                  ; CS:EA53  FECB
        jnz loc_EA59                            ; CS:EA55  7502
        mov bl, 6                               ; CS:EA57  B306
loc_EA59:
        push cx                                 ; CS:EA59  51
        push bx                                 ; CS:EA5A  53
        sub bh, bh                              ; CS:EA5B  2AFF
        mov cl, [bx+si]                         ; CS:EA5D  8A08
        pop bx                                  ; CS:EA5F  5B
        push bx                                 ; CS:EA60  53
        mov bl, bh                              ; CS:EA61  8ADF
        sub bh, bh                              ; CS:EA63  2AFF
        cmp cl, [bx+si]                         ; CS:EA65  3A08
        pop bx                                  ; CS:EA67  5B
        pop cx                                  ; CS:EA68  59
        jg loc_EA39                             ; CS:EA69  7FCE
        jl loc_EA2E                             ; CS:EA6B  7CC1
        push ax                                 ; CS:EA6D  50
        call 3836h                              ; CS:EA6E  E8C54D
        mov bx, ax                              ; CS:EA71  8BD8
        pop ax                                  ; CS:EA73  58
        test bx, 1                              ; CS:EA74  F7C30100
        jz loc_EA39                             ; CS:EA78  74BF
        jmp short loc_EA2E                      ; CS:EA7A  EBB2
loc_EA7C:
        cmp al, [di+1Ah]                        ; CS:EA7C  3A451A
        jnz loc_EA87                            ; CS:EA7F  7506
        cmp byte ptr [di+1Bh], 0                ; CS:EA81  807D1B00
        jz loc_EAF3                             ; CS:EA85  746C
loc_EA87:
        mov [di+1Ah], al                        ; CS:EA87  88451A
        mov si, 0D9D0h                          ; CS:EA8A  BED0D9
        cbw                                     ; CS:EA8D  98
        dec ax                                  ; CS:EA8E  48
        shl ax, 1                               ; CS:EA8F  D1E0
        shl ax, 1                               ; CS:EA91  D1E0
        shl ax, 1                               ; CS:EA93  D1E0
        add si, ax                              ; CS:EA95  03F0
        push di                                 ; CS:EA97  57
        push bp                                 ; CS:EA98  55
        lodsw                                   ; CS:EA99  AD
        mov bx, ax                              ; CS:EA9A  8BD8
        lodsw                                   ; CS:EA9C  AD
        mov cx, ax                              ; CS:EA9D  8BC8
        lodsw                                   ; CS:EA9F  AD
        mov bp, ax                              ; CS:EAA0  8BE8
        lodsw                                   ; CS:EAA2  AD
        mov di, ax                              ; CS:EAA3  8BF8
        sub bp, bx                              ; CS:EAA5  2BEB
        sub di, cx                              ; CS:EAA7  2BF9
        call 3836h                              ; CS:EAA9  E88A4D
        and ax, 7Fh                             ; CS:EAAC  257F00
        imul bp                                 ; CS:EAAF  F7ED
        sar ax, 1                               ; CS:EAB1  D1F8
        sar ax, 1                               ; CS:EAB3  D1F8
        sar ax, 1                               ; CS:EAB5  D1F8
        sar ax, 1                               ; CS:EAB7  D1F8
        sar ax, 1                               ; CS:EAB9  D1F8
        sar ax, 1                               ; CS:EABB  D1F8
        sar ax, 1                               ; CS:EABD  D1F8
        add bx, ax                              ; CS:EABF  03D8
        call 3836h                              ; CS:EAC1  E8724D
        and ax, 7Fh                             ; CS:EAC4  257F00
        imul di                                 ; CS:EAC7  F7EF
        sar ax, 1                               ; CS:EAC9  D1F8
        sar ax, 1                               ; CS:EACB  D1F8
        sar ax, 1                               ; CS:EACD  D1F8
        sar ax, 1                               ; CS:EACF  D1F8
        sar ax, 1                               ; CS:EAD1  D1F8
        sar ax, 1                               ; CS:EAD3  D1F8
        sar ax, 1                               ; CS:EAD5  D1F8
        add cx, ax                              ; CS:EAD7  03C8
        sub bx, 10h                             ; CS:EAD9  83EB10
        sub cx, 10h                             ; CS:EADC  83E910
        add bx, [g_cam_x]                       ; CS:EADF  031E0A00
        add cx, [g_cam_y]                       ; CS:EAE3  030E0C00
        pop bp                                  ; CS:EAE7  5D
        pop di                                  ; CS:EAE8  5F
        mov [di+1Ch], bx                        ; CS:EAE9  895D1C
        mov [di+1Eh], cx                        ; CS:EAEC  894D1E
        mov byte ptr [di+1Bh], 0                ; CS:EAEF  C6451B00
loc_EAF3:
        mov si, [bp+2]                          ; CS:EAF3  8B7602
        ret                                     ; CS:EAF6  C3
loc_EAF7:
        mov si, 3C5h                            ; CS:EAF7  BEC503
        sub cl, cl                              ; CS:EAFA  2AC9
        mov bl, al                              ; CS:EAFC  8AD8
        sub bh, bh                              ; CS:EAFE  2AFF
loc_EB00:
        inc cl                                  ; CS:EB00  FEC1
        inc bx                                  ; CS:EB02  43
        cmp bx, 7                               ; CS:EB03  83FB07
        jl loc_EB0B                             ; CS:EB06  7C03
        mov bx, 1                               ; CS:EB08  BB0100
loc_EB0B:
        cmp dl, bl                              ; CS:EB0B  3AD3
        jz loc_EB16                             ; CS:EB0D  7407
        cmp byte ptr [bx+si], 0                 ; CS:EB0F  803800
        jz loc_EB17                             ; CS:EB12  7403
        jmp short loc_EB00                      ; CS:EB14  EBEA
loc_EB16:
        ret                                     ; CS:EB16  C3
loc_EB17:
        mov cl, 0FFh                            ; CS:EB17  B1FF
        ret                                     ; CS:EB19  C3
loc_EB1A:
        sub ch, ch                              ; CS:EB1A  2AED
        mov bl, al                              ; CS:EB1C  8AD8
        sub bh, bh                              ; CS:EB1E  2AFF
loc_EB20:
        inc ch                                  ; CS:EB20  FEC5
        dec bx                                  ; CS:EB22  4B
        jnz loc_EB28                            ; CS:EB23  7503
        mov bx, 6                               ; CS:EB25  BB0600
loc_EB28:
        cmp dx, bx                              ; CS:EB28  3BD3
        jz loc_EB16                             ; CS:EB2A  74EA
        cmp byte ptr [bx+si], 0                 ; CS:EB2C  803800
        jz loc_EB33                             ; CS:EB2F  7402
        jmp short loc_EB20                      ; CS:EB31  EBED
loc_EB33:
        mov ch, 0FFh                            ; CS:EB33  B5FF
        ret                                     ; CS:EB35  C3
        ret                                     ; CS:EB36  C3
loc_EB37:
        cmp byte ptr [bp+12h], 0                ; CS:EB37  807E1200
        jz loc_EB47                             ; CS:EB3B  740A
        inc byte ptr [bp+0E2h]                  ; CS:EB3D  FE86E200
        and byte ptr [bp+0E2h], 7Fh             ; CS:EB41  80A6E2007F
        ret                                     ; CS:EB46  C3
loc_EB47:
        mov bl, [si+0Ah]                        ; CS:EB47  8A5C0A
        call 3836h                              ; CS:EB4A  E8E94C
        and ax, 7Fh                             ; CS:EB4D  257F00
        cmp al, bl                              ; CS:EB50  3AC3
        jl loc_EB55                             ; CS:EB52  7C01
        ret                                     ; CS:EB54  C3
loc_EB55:
        mov cl, [bp+11h]                        ; CS:EB55  8A4E11
        or cl, cl                               ; CS:EB58  0AC9
        jns loc_EB81                            ; CS:EB5A  7925
        mov dl, [si]                            ; CS:EB5C  8A14
        sub dh, dh                              ; CS:EB5E  2AF6
        call 3836h                              ; CS:EB60  E8D34C
        push ax                                 ; CS:EB63  50
        push cx                                 ; CS:EB64  51
        mov cx, dx                              ; CS:EB65  8BCA
        mov ax, 0FFFFh                          ; CS:EB67  B8FFFF
        sub dx, dx                              ; CS:EB6A  2BD2
        div cx                                  ; CS:EB6C  F7F1
        mov bx, ax                              ; CS:EB6E  8BD8
        mov si, ax                              ; CS:EB70  8BF0
        pop cx                                  ; CS:EB72  59
        sub dx, dx                              ; CS:EB73  2BD2
        pop ax                                  ; CS:EB75  58
loc_EB76:
        cmp ax, bx                              ; CS:EB76  3BC3
        jc loc_EB7F                             ; CS:EB78  7205
        add bx, si                              ; CS:EB7A  03DE
        inc dx                                  ; CS:EB7C  42
        jmp short loc_EB76                      ; CS:EB7D  EBF7
loc_EB7F:
        mov cl, dl                              ; CS:EB7F  8ACA
loc_EB81:
        mov si, [294h]                          ; CS:EB81  8B369402
        mov al, cl                              ; CS:EB85  8AC1
        cbw                                     ; CS:EB87  98
        mov bl, 28h                             ; CS:EB88  B328
        mul bl                                  ; CS:EB8A  F6E3
        add si, ax                              ; CS:EB8C  03F0
        cmp word ptr [si+8], 0                  ; CS:EB8E  837C0800
        jz loc_EBB5                             ; CS:EB92  7421
        js loc_EBB5                             ; CS:EB94  781F
        mov byte ptr [si+19h], 1                ; CS:EB96  C6441901
        mov byte ptr [bp+12h], 1                ; CS:EB9A  C6461201
        sub ax, ax                              ; CS:EB9E  2BC0
        mov bx, 1                               ; CS:EBA0  BB0100
        shl bx, cl                              ; CS:EBA3  D3E3
        or ax, bx                               ; CS:EBA5  0BC3
        mov [bp+14h], ax                        ; CS:EBA7  894614
        mov word ptr [bp+16h], 0                ; CS:EBAA  C746160000
        mov word ptr [bp+0E0h], 0               ; CS:EBAF  C786E0000000
loc_EBB5:
        mov si, [bp+2]                          ; CS:EBB5  8B7602
        ret                                     ; CS:EBB8  C3
loc_EBB9:
        mov byte ptr [bp+12h], 0                ; CS:EBB9  C6461200
        mov word ptr [bp+14h], 0                ; CS:EBBD  C746140000
        mov al, [si]                            ; CS:EBC2  8A04
        mov si, [294h]                          ; CS:EBC4  8B369402
        cbw                                     ; CS:EBC8  98
        mov cx, ax                              ; CS:EBC9  8BC8
loc_EBCB:
        mov byte ptr [si+19h], 0                ; CS:EBCB  C6441900
        mov byte ptr [si+25h], 0                ; CS:EBCF  C6442500
        mov word ptr [si+0Ah], 1                ; CS:EBD3  C7440A0100
        mov byte ptr [si+24h], 0FFh             ; CS:EBD8  C64424FF
        add si, 28h                             ; CS:EBDC  83C628
        loop loc_EBCB                           ; CS:EBDF  E2EA
        mov si, [bp+2]                          ; CS:EBE1  8B7602
        ret                                     ; CS:EBE4  C3
loc_EBE5:
        cmp byte ptr [bp+12h], 1                ; CS:EBE5  807E1201
        jng loc_EC11                            ; CS:EBE9  7E26
        mov al, [di+19h]                        ; CS:EBEB  8A4519
        mov cl, [si]                            ; CS:EBEE  8A0C
        sub ch, ch                              ; CS:EBF0  2AED
        mov si, [294h]                          ; CS:EBF2  8B369402
        mov bx, [bp+14h]                        ; CS:EBF6  8B5E14
loc_EBF9:
        rcr bx, 1                               ; CS:EBF9  D1DB
        jnc loc_EC09                            ; CS:EBFB  730C
        cmp al, [si+19h]                        ; CS:EBFD  3A4419
        jnl loc_EC09                            ; CS:EC00  7D07
        dec byte ptr [si+19h]                   ; CS:EC02  FE4C19
        mov byte ptr [si+25h], 0                ; CS:EC05  C6442500
loc_EC09:
        add si, 28h                             ; CS:EC09  83C628
        loop loc_EBF9                           ; CS:EC0C  E2EB
        mov si, [bp+2]                          ; CS:EC0E  8B7602
loc_EC11:
        ret                                     ; CS:EC11  C3
loc_EC12:
        push si                                 ; CS:EC12  56
        push bp                                 ; CS:EC13  55
        push bx                                 ; CS:EC14  53
        push cx                                 ; CS:EC15  51
        push dx                                 ; CS:EC16  52
        mov ax, [di]                            ; CS:EC17  8B05
        mov bx, [di+2]                          ; CS:EC19  8B5D02
        sub ax, [g_cam_x]                       ; CS:EC1C  2B060A00
        sub bx, [g_cam_y]                       ; CS:EC20  2B1E0C00
        mov si, 0D9D0h                          ; CS:EC24  BED0D9
        mov cx, ax                              ; CS:EC27  8BC8
        mov dx, bx                              ; CS:EC29  8BD3
        add cx, 20h                             ; CS:EC2B  83C120
        add dx, 20h                             ; CS:EC2E  83C220
        mov bp, 6                               ; CS:EC31  BD0600
loc_EC34:
        cmp cx, [si]                            ; CS:EC34  3B0C
        jl loc_EC52                             ; CS:EC36  7C1A
        cmp dx, [si+2]                          ; CS:EC38  3B5402
        jl loc_EC52                             ; CS:EC3B  7C15
        cmp ax, [si+4]                          ; CS:EC3D  3B4404
        jg loc_EC52                             ; CS:EC40  7F10
        cmp bx, [si+6]                          ; CS:EC42  3B5C06
        jg loc_EC52                             ; CS:EC45  7F0B
        mov ax, 7                               ; CS:EC47  B80700
        sub ax, bp                              ; CS:EC4A  2BC5
        pop dx                                  ; CS:EC4C  5A
        pop cx                                  ; CS:EC4D  59
        pop bx                                  ; CS:EC4E  5B
        pop bp                                  ; CS:EC4F  5D
        pop si                                  ; CS:EC50  5E
        ret                                     ; CS:EC51  C3
loc_EC52:
        add si, 8                               ; CS:EC52  83C608
        dec bp                                  ; CS:EC55  4D
        jns loc_EC34                            ; CS:EC56  79DC
        sub ax, ax                              ; CS:EC58  2BC0
        pop dx                                  ; CS:EC5A  5A
        pop cx                                  ; CS:EC5B  59
        pop bx                                  ; CS:EC5C  5B
        pop bp                                  ; CS:EC5D  5D
        pop si                                  ; CS:EC5E  5E
        ret                                     ; CS:EC5F  C3
loc_EC60:
        mov si, [bp+2]                          ; CS:EC60  8B7602
        mov cl, [si]                            ; CS:EC63  8A0C
        sub ch, ch                              ; CS:EC65  2AED
        or cx, cx                               ; CS:EC67  0BC9
        jnz loc_EC6E                            ; CS:EC69  7503
        jmp loc_ED38                            ; CS:EC6B  E9CA00
loc_EC6E:
        sub dx, dx                              ; CS:EC6E  2BD2
loc_EC70:
        mov ax, [si+12h]                        ; CS:EC70  8B4412
        xchg al, ah                             ; CS:EC73  86C4
        mov bx, ax                              ; CS:EC75  8BD8
        mov al, ah                              ; CS:EC77  8AC4
        sub ah, ah                              ; CS:EC79  2AE4
        sub bh, bh                              ; CS:EC7B  2AFF
        shl ax, 1                               ; CS:EC7D  D1E0
        shl ax, 1                               ; CS:EC7F  D1E0
        shl ax, 1                               ; CS:EC81  D1E0
        shl ax, 1                               ; CS:EC83  D1E0
        shl ax, 1                               ; CS:EC85  D1E0
        shl bx, 1                               ; CS:EC87  D1E3
        shl bx, 1                               ; CS:EC89  D1E3
        shl bx, 1                               ; CS:EC8B  D1E3
        shl bx, 1                               ; CS:EC8D  D1E3
        and ax, 0FFE0h                          ; CS:EC8F  25E0FF
        and bx, 0FFF0h                          ; CS:EC92  83E3F0
        mov [di], ax                            ; CS:EC95  8905
        mov [di+2], bx                          ; CS:EC97  895D02
        mov word ptr [di+4], 0                  ; CS:EC9A  C745040000
        mov word ptr [di+8], 0FFFEh             ; CS:EC9F  C74508FEFF
        mov [di+6], dx                          ; CS:ECA4  895506
        or dx, dx                               ; CS:ECA7  0BD2
        jnz loc_ECAE                            ; CS:ECA9  7503
        call 0FF59h                             ; CS:ECAB  E8AB12
loc_ECAE:
        mov al, [si+6]                          ; CS:ECAE  8A4406
        and ax, 0Fh                             ; CS:ECB1  250F00
        jz loc_ECC5                             ; CS:ECB4  740F
        mov bx, 10h                             ; CS:ECB6  BB1000
        sub bl, al                              ; CS:ECB9  2AD8
        mov al, bl                              ; CS:ECBB  8AC3
        cbw                                     ; CS:ECBD  98
        shl ax, 1                               ; CS:ECBE  D1E0
        shl ax, 1                               ; CS:ECC0  D1E0
        mov [di+0Eh], ax                        ; CS:ECC2  89450E
loc_ECC5:
        push cx                                 ; CS:ECC5  51
        push di                                 ; CS:ECC6  57
        sub cx, cx                              ; CS:ECC7  2BC9
        call loc_F0D9                           ; CS:ECC9  E80D04
        cmp byte ptr [di+100h], 1               ; CS:ECCC  80BD000101
        jz loc_ECD6                             ; CS:ECD1  7403
        mov cx, 2                               ; CS:ECD3  B90200
loc_ECD6:
        mov ax, [si+4]                          ; CS:ECD6  8B4404
        xchg al, ah                             ; CS:ECD9  86C4
        mov bx, 9                               ; CS:ECDB  BB0900
        xchg bx, cx                             ; CS:ECDE  87D9
        shr ax, cl                              ; CS:ECE0  D3E8
        and ax, 1                               ; CS:ECE2  250100
        add ax, bx                              ; CS:ECE5  03C3
        pop di                                  ; CS:ECE7  5F
        mov [di+0Ah], ax                        ; CS:ECE8  89450A
        pop cx                                  ; CS:ECEB  59
        mov word ptr [di+12h], 2                ; CS:ECEC  C745120200
        mov word ptr [di+0Ch], 0FFFFh           ; CS:ECF1  C7450CFFFF
        mov word ptr [di+10h], 0FFFFh           ; CS:ECF6  C74510FFFF
        mov al, [si+14h]                        ; CS:ECFB  8A4414
        sub ah, ah                              ; CS:ECFE  2AE4
        add dx, ax                              ; CS:ED00  03D0
        add di, 18h                             ; CS:ED02  83C718
        loop loc_ED09                           ; CS:ED05  E202
        jmp short loc_ED0C                      ; CS:ED07  EB03
loc_ED09:
        jmp loc_EC70                            ; CS:ED09  E964FF
loc_ED0C:
        dec word ptr [bp+0]                     ; CS:ED0C  FF4E00
        mov byte ptr [bp+10h], 0                ; CS:ED0F  C6461000
        jmp short loc_ED38                      ; CS:ED13  EB23

; -----------------------------------------------------------------------------
; smc_gate_ED15  (CS:0xED15-0xEFE6)
; System-B per-frame entity pipeline behind SMC NOP/RET gate.
; Ref: docs/entity-systems-spawning.md [PROVEN]
; -----------------------------------------------------------------------------
smc_gate_ED15:
        nop                                     ; CS:ED15  90
        mov byte ptr [g_sys_selector], 0FFh     ; CS:ED16  C606C203FF
        mov bp, 36B4h                           ; CS:ED1B  BDB436
        mov di, 536h                            ; CS:ED1E  BF3605
        mov byte ptr [ss:435h], 9               ; CS:ED21  36C606350409
loc_ED27:
        mov [294h], di                          ; CS:ED27  893E9402
        mov ax, [bp+0]                          ; CS:ED2B  8B4600
        or ax, ax                               ; CS:ED2E  0BC0
        jz loc_ED38                             ; CS:ED30  7406
        dec ax                                  ; CS:ED32  48
        jz loc_ED51                             ; CS:ED33  741C
        jmp loc_EC60                            ; CS:ED35  E928FF
loc_ED38:
        mov di, [294h]                          ; CS:ED38  8B3E9402
        add bp, 12h                             ; CS:ED3C  83C512
        add di, 0F0h                            ; CS:ED3F  81C7F000
        dec byte ptr [ss:435h]                  ; CS:ED43  36FE0E3504
        jns loc_ED27                            ; CS:ED48  79DD
        ret                                     ; CS:ED4A  C3
loc_ED4B:
        inc byte ptr [3C3h]                     ; CS:ED4B  FE06C303
        jmp short loc_ED72                      ; CS:ED4F  EB21
loc_ED51:
        mov si, [bp+2]                          ; CS:ED51  8B7602
        mov cl, [si]                            ; CS:ED54  8A0C
        xor ch, ch                              ; CS:ED56  32ED
        mov byte ptr [3C3h], 0                  ; CS:ED58  C606C30300
        mov word ptr [1F4h], 0                  ; CS:ED5D  C706F4010000
loc_ED63:
        push cx                                 ; CS:ED63  51
        cmp word ptr [di+8], 0                  ; CS:ED64  837D0800
        jns loc_ED6D                            ; CS:ED68  7903
        jmp 0FF20h                              ; CS:ED6A  E9B311
loc_ED6D:
        jz loc_ED4B                             ; CS:ED6D  74DC
        call loc_EDB8                           ; CS:ED6F  E84600
loc_ED72:
        pop cx                                  ; CS:ED72  59
        add di, 18h                             ; CS:ED73  83C718
        loop loc_ED63                           ; CS:ED76  E2EB
        mov cl, [3C3h]                          ; CS:ED78  8A0EC303
        add cl, [1F4h]                          ; CS:ED7C  020EF401
        cmp cl, [si]                            ; CS:ED80  3A0C
        jnz loc_EDAA                            ; CS:ED82  7526
        mov ax, [202h]                          ; CS:ED84  A10202
        mov bx, [204h]                          ; CS:ED87  8B1E0402
        add ax, 8                               ; CS:ED8B  050800
        cmp byte ptr [bp+10h], 0                ; CS:ED8E  807E1000
        jnz loc_EDAA                            ; CS:ED92  7516
        mov cx, [si+10h]                        ; CS:ED94  8B4C10
        xchg cl, ch                             ; CS:ED97  86CD
        or cx, cx                               ; CS:ED99  0BC9
        js loc_EDA6                             ; CS:ED9B  7809
        push si                                 ; CS:ED9D  56
        push di                                 ; CS:ED9E  57
        push bp                                 ; CS:ED9F  55
        call item_popup_spawn                   ; CS:EDA0  E8BCD1
        pop bp                                  ; CS:EDA3  5D
        pop di                                  ; CS:EDA4  5F
        pop si                                  ; CS:EDA5  5E
loc_EDA6:
        mov byte ptr [bp+10h], 1                ; CS:EDA6  C6461001
loc_EDAA:
        mov al, [3C3h]                          ; CS:EDAA  A0C303
        cmp al, [si]                            ; CS:EDAD  3A04
        jl loc_EDB6                             ; CS:EDAF  7C05
        mov word ptr [bp+0], 0                  ; CS:EDB1  C746000000
loc_EDB6:
        jmp short loc_ED38                      ; CS:EDB6  EB80
loc_EDB8:
        cmp word ptr [g_invuln_timer], 0        ; CS:EDB8  833EFA0200
        jnz loc_EE0D                            ; CS:EDBD  754E
        push si                                 ; CS:EDBF  56
        call entity_shared_step_E659            ; CS:EDC0  E896F8
        mov si, 0DBE0h                          ; CS:EDC3  BEE0DB
        mov ax, [di+0Ah]                        ; CS:EDC6  8B450A
        shl ax, 1                               ; CS:EDC9  D1E0
        shl ax, 1                               ; CS:EDCB  D1E0
        add si, ax                              ; CS:EDCD  03F0
        mov ax, [si]                            ; CS:EDCF  8B04
        pop si                                  ; CS:EDD1  5E
        push si                                 ; CS:EDD2  56
        call ax                                 ; CS:EDD3  FFD0
loc_EDD5:
        mov [g_blit_sprite_id], cx              ; CS:EDD5  890E0800
        pop si                                  ; CS:EDD9  5E
        call loc_EF01                           ; CS:EDDA  E82401
        mov ax, [di]                            ; CS:EDDD  8B05
        mov bx, [di+2]                          ; CS:EDDF  8B5D02
        sub ax, [g_cam_x]                       ; CS:EDE2  2B060A00
        sub bx, [g_cam_y]                       ; CS:EDE6  2B1E0C00
        mov [g_blit_x], ax                      ; CS:EDEA  A30400
        mov [g_blit_y], bx                      ; CS:EDED  891E0600
        push si                                 ; CS:EDF1  56
        push di                                 ; CS:EDF2  57
        push bp                                 ; CS:EDF3  55
        call 0FF93h                             ; CS:EDF4  E89C11
        cmp word ptr [di+8], 0                  ; CS:EDF7  837D0800
        jns loc_EE00                            ; CS:EDFB  7903
        jmp loc_F02A                            ; CS:EDFD  E92A02
loc_EE00:
        call gfx_thunk_blit_spr1                ; CS:EE00  E86647
        pop bp                                  ; CS:EE03  5D
        pop di                                  ; CS:EE04  5F
        pop si                                  ; CS:EE05  5E
        cmp word ptr [di+10h], 0                ; CS:EE06  837D1000
        jns loc_EE13                            ; CS:EE0A  7907
        ret                                     ; CS:EE0C  C3
loc_EE0D:
        push si                                 ; CS:EE0D  56
        call loc_F0AE                           ; CS:EE0E  E89D02
        jmp short loc_EDD5                      ; CS:EE11  EBC2
loc_EE13:
        mov ax, [di]                            ; CS:EE13  8B05
        mov bx, [di+2]                          ; CS:EE15  8B5D02
        call loc_EEBA                           ; CS:EE18  E89F00
        mov [di+14h], ax                        ; CS:EE1B  894514
        mov [di+16h], bx                        ; CS:EE1E  895D16
        sub ax, [g_cam_x]                       ; CS:EE21  2B060A00
        sub bx, [g_cam_y]                       ; CS:EE25  2B1E0C00
        mov cx, [di+10h]                        ; CS:EE29  8B4D10
        cmp cx, 0C0h                            ; CS:EE2C  81F9C000
        jnl loc_EE7E                            ; CS:EE30  7D4C
        add cx, 0AAh                            ; CS:EE32  81C1AA00
        push si                                 ; CS:EE36  56
        push di                                 ; CS:EE37  57
        push bp                                 ; CS:EE38  55
        mov [g_blit_x], ax                      ; CS:EE39  A30400
        mov [g_blit_y], bx                      ; CS:EE3C  891E0600
        mov [g_blit_sprite_id], cx              ; CS:EE40  890E0800
        call gfx_thunk_blit_spr2                ; CS:EE44  E82747
        pop bp                                  ; CS:EE47  5D
        pop di                                  ; CS:EE48  5F
        pop si                                  ; CS:EE49  5E
        mov ax, [si+4]                          ; CS:EE4A  8B4404
        xchg al, ah                             ; CS:EE4D  86C4
        and ax, 3                               ; CS:EE4F  250300
        jz loc_EE61                             ; CS:EE52  740D
        cmp ax, 2                               ; CS:EE54  3D0200
        jz loc_EE7D                             ; CS:EE57  7424
        call 3836h                              ; CS:EE59  E8DA49
        and ax, 7Fh                             ; CS:EE5C  257F00
        jnz loc_EE7D                            ; CS:EE5F  751C
loc_EE61:
        mov cx, [di+10h]                        ; CS:EE61  8B4D10
        add cx, 0Bh                             ; CS:EE64  83C10B
loc_EE67:
        mov ax, [di]                            ; CS:EE67  8B05
        add ax, 8                               ; CS:EE69  050800
        mov bx, [di+2]                          ; CS:EE6C  8B5D02
        push si                                 ; CS:EE6F  56
        push di                                 ; CS:EE70  57
        push bp                                 ; CS:EE71  55
        call loc_C041                           ; CS:EE72  E8CCD1
        pop bp                                  ; CS:EE75  5D
        pop di                                  ; CS:EE76  5F
        pop si                                  ; CS:EE77  5E
        mov word ptr [di+10h], 0FFFFh           ; CS:EE78  C74510FFFF
loc_EE7D:
        ret                                     ; CS:EE7D  C3
loc_EE7E:
        sub cx, 0C0h                            ; CS:EE7E  81E9C000
        add cx, 12Eh                            ; CS:EE82  81C12E01
        push si                                 ; CS:EE86  56
        push di                                 ; CS:EE87  57
        push bp                                 ; CS:EE88  55
        mov [g_blit_x], ax                      ; CS:EE89  A30400
        mov [g_blit_y], bx                      ; CS:EE8C  891E0600
        mov [g_blit_sprite_id], cx              ; CS:EE90  890E0800
        call gfx_thunk_blit_spr2                ; CS:EE94  E8D746
        pop bp                                  ; CS:EE97  5D
        pop di                                  ; CS:EE98  5F
        pop si                                  ; CS:EE99  5E
        mov ax, [si+4]                          ; CS:EE9A  8B4404
        xchg al, ah                             ; CS:EE9D  86C4
        and ax, 0Ch                             ; CS:EE9F  250C00
        jz loc_EEB1                             ; CS:EEA2  740D
        cmp ax, 8                               ; CS:EEA4  3D0800
        jz loc_EE7D                             ; CS:EEA7  74D4
        call 3836h                              ; CS:EEA9  E88A49
        and ax, 7Fh                             ; CS:EEAC  257F00
        jnz loc_EE7D                            ; CS:EEAF  75CC
loc_EEB1:
        mov cx, [di+10h]                        ; CS:EEB1  8B4D10
        sub cx, 0C0h                            ; CS:EEB4  81E9C000
        jmp short loc_EE67                      ; CS:EEB8  EBAD
loc_EEBA:
        mov dl, [si+7]                          ; CS:EEBA  8A5407
        sub dh, dh                              ; CS:EEBD  2AF6
        mov si, [1FCh]                          ; CS:EEBF  8B36FC01
        shl dx, 1                               ; CS:EEC3  D1E2
        shl dx, 1                               ; CS:EEC5  D1E2
        add si, dx                              ; CS:EEC7  03F2
        shl dx, 1                               ; CS:EEC9  D1E2
        add si, dx                              ; CS:EECB  03F2
        mov cx, [g_blit_sprite_id]              ; CS:EECD  8B0E0800
        sub cx, [si]                            ; CS:EED1  2B0C
        shl cx, 1                               ; CS:EED3  D1E1
        mov si, 0DC00h                          ; CS:EED5  BE00DC
        add si, cx                              ; CS:EED8  03F1
        mov dl, [g_world_num]                   ; CS:EEDA  8A164200
        sub dl, 2                               ; CS:EEDE  80EA02
        sub dh, dh                              ; CS:EEE1  2AF6
        shl dx, 1                               ; CS:EEE3  D1E2
        shl dx, 1                               ; CS:EEE5  D1E2
        shl dx, 1                               ; CS:EEE7  D1E2
        add si, dx                              ; CS:EEE9  03F2
        shl dx, 1                               ; CS:EEEB  D1E2
        shl dx, 1                               ; CS:EEED  D1E2
        add si, dx                              ; CS:EEEF  03F2
        mov dx, ax                              ; CS:EEF1  8BD0
        lodsb                                   ; CS:EEF3  AC
        cbw                                     ; CS:EEF4  98
        add dx, ax                              ; CS:EEF5  03D0
        lodsb                                   ; CS:EEF7  AC
        cbw                                     ; CS:EEF8  98
        add bx, ax                              ; CS:EEF9  03D8
        mov ax, dx                              ; CS:EEFB  8BC2
        mov si, [bp+2]                          ; CS:EEFD  8B7602
        ret                                     ; CS:EF00  C3
loc_EF01:
        cmp byte ptr [3CDh], 2                  ; CS:EF01  803ECD0302
        jz loc_EF09                             ; CS:EF06  7401
loc_EF08:
        ret                                     ; CS:EF08  C3
loc_EF09:
        cmp byte ptr [398h], 0                  ; CS:EF09  803E980300
        jz loc_EF08                             ; CS:EF0E  74F8
        cmp word ptr [di+10h], 0                ; CS:EF10  837D1000
        jns loc_EF08                            ; CS:EF14  79F2
        mov dl, [398h]                          ; CS:EF16  8A169803
        cmp dl, 14h                             ; CS:EF1A  80FA14
        jng loc_EF21                            ; CS:EF1D  7E02
        mov dl, 14h                             ; CS:EF1F  B214
loc_EF21:
        dec dl                                  ; CS:EF21  FECA
        mov [ss:436h], dl                       ; CS:EF23  3688163604
        mov ax, [di]                            ; CS:EF28  8B05
        mov bx, [di+2]                          ; CS:EF2A  8B5D02
        sub ax, 8                               ; CS:EF2D  2D0800
        sub bx, 8                               ; CS:EF30  83EB08
        push bp                                 ; CS:EF33  55
        mov bp, si                              ; CS:EF34  8BEE
        mov si, 0B5DCh                          ; CS:EF36  BEDCB5
loc_EF39:
        mov dx, [ds:bp+4]                       ; CS:EF39  3E8B5604
        xchg dl, dh                             ; CS:EF3D  86D6
        sub cl, cl                              ; CS:EF3F  2AC9
        cmp word ptr [si+4], 0C0h               ; CS:EF41  817C04C000
        jl loc_EF4A                             ; CS:EF46  7C02
        mov cl, 2                               ; CS:EF48  B102
loc_EF4A:
        shr dx, cl                              ; CS:EF4A  D3EA
        and dx, 3                               ; CS:EF4C  83E203
        jz loc_EF92                             ; CS:EF4F  7441
        cmp word ptr [si+4], 45h                ; CS:EF51  837C0445
        jz loc_EF92                             ; CS:EF55  743B
        mov cx, [si]                            ; CS:EF57  8B0C
        mov dx, [si+2]                          ; CS:EF59  8B5402
        add cx, 8                               ; CS:EF5C  83C108
        add dx, 8                               ; CS:EF5F  83C208
        add cx, [g_cam_x]                       ; CS:EF62  030E0A00
        add dx, [g_cam_y]                       ; CS:EF66  03160C00
        cmp ax, cx                              ; CS:EF6A  3BC1
        jg loc_EF92                             ; CS:EF6C  7F24
        cmp bx, dx                              ; CS:EF6E  3BDA
        jg loc_EF92                             ; CS:EF70  7F20
        sub cx, 30h                             ; CS:EF72  83E930
        sub dx, 30h                             ; CS:EF75  83EA30
        cmp ax, cx                              ; CS:EF78  3BC1
        jl loc_EF92                             ; CS:EF7A  7C16
        cmp bx, dx                              ; CS:EF7C  3BDA
        jl loc_EF92                             ; CS:EF7E  7C12
        mov cx, [si]                            ; CS:EF80  8B0C
        mov dx, [si+2]                          ; CS:EF82  8B5402
        add cx, [g_cam_x]                       ; CS:EF85  030E0A00
        add dx, [g_cam_y]                       ; CS:EF89  03160C00
        mov bp, [si+4]                          ; CS:EF8D  8B6C04
        jmp short loc_EFA1                      ; CS:EF90  EB0F
loc_EF92:
        add si, 6                               ; CS:EF92  83C606
        dec byte ptr [ss:436h]                  ; CS:EF95  36FE0E3604
        jns loc_EF39                            ; CS:EF9A  799D
        pop bp                                  ; CS:EF9C  5D
        mov si, [bp+2]                          ; CS:EF9D  8B7602
        ret                                     ; CS:EFA0  C3
loc_EFA1:
        push di                                 ; CS:EFA1  57
        mov si, 8954h                           ; CS:EFA2  BE5489
        mov di, 0C7h                            ; CS:EFA5  BFC700
loc_EFA8:
        sub si, 8                               ; CS:EFA8  83EE08
        cmp word ptr [si+6], 0                  ; CS:EFAB  837C0600
        jz loc_EFB7                             ; CS:EFAF  7406
        cmp word ptr [si+4], 0                  ; CS:EFB1  837C0400
        jns loc_EFC0                            ; CS:EFB5  7909
loc_EFB7:
        dec di                                  ; CS:EFB7  4F
        jns loc_EFA8                            ; CS:EFB8  79EE
        pop di                                  ; CS:EFBA  5F
        pop bp                                  ; CS:EFBB  5D
        mov si, [bp+2]                          ; CS:EFBC  8B7602
        ret                                     ; CS:EFBF  C3
loc_EFC0:
        cmp bp, [si+4]                          ; CS:EFC0  3B6C04
        jnz loc_EFB7                            ; CS:EFC3  75F2
        cmp cx, [si]                            ; CS:EFC5  3B0C
        jnz loc_EFB7                            ; CS:EFC7  75EE
        cmp dx, [si+2]                          ; CS:EFC9  3B5402
        jnz loc_EFB7                            ; CS:EFCC  75E9
        pop di                                  ; CS:EFCE  5F
        mov [di+14h], cx                        ; CS:EFCF  894D14
        mov [di+16h], dx                        ; CS:EFD2  895516
        mov [di+10h], bp                        ; CS:EFD5  896D10
        mov word ptr [si+4], 0FFFFh             ; CS:EFD8  C74404FFFF
        mov word ptr [si+6], 0                  ; CS:EFDD  C744060000
        pop bp                                  ; CS:EFE2  5D
        mov si, [bp+2]                          ; CS:EFE3  8B7602
        ret                                     ; CS:EFE6  C3

; -----------------------------------------------------------------------------
; entity_add_kill_score / entity_group_clear_drop  (CS:0xEFE7-0xF543)
; Adds BCD kill score and spawns group-clear reward popups via item_popup_spawn.
; Ref: docs/entity-systems-spawning.md [PROVEN]/[STATIC]
; -----------------------------------------------------------------------------
entity_add_kill_score:
        push ax                                 ; CS:EFE7  50
        push bx                                 ; CS:EFE8  53
        push dx                                 ; CS:EFE9  52
        mov al, [si+1]                          ; CS:EFEA  8A4401
        sub ah, ah                              ; CS:EFED  2AE4
        shr al, 1                               ; CS:EFEF  D0E8
        inc al                                  ; CS:EFF1  FEC0
        mov bl, 0Ah                             ; CS:EFF3  B30A
        div bl                                  ; CS:EFF5  F6F3
        mov bl, ah                              ; CS:EFF7  8ADC
        sub ah, ah                              ; CS:EFF9  2AE4
        cmp al, 9                               ; CS:EFFB  3C09
        jng loc_F004                            ; CS:EFFD  7E05
        mov ah, al                              ; CS:EFFF  8AE0
        sub ah, 9                               ; CS:F001  80EC09
loc_F004:
        shl al, 1                               ; CS:F004  D0E0
        shl al, 1                               ; CS:F006  D0E0
        shl al, 1                               ; CS:F008  D0E0
        shl al, 1                               ; CS:F00A  D0E0
        mov dl, al                              ; CS:F00C  8AD0
        or dl, bl                               ; CS:F00E  0AD3
        clc                                     ; CS:F010  F8
        call 0C8Bh                              ; CS:F011  E8771C
        or ah, ah                               ; CS:F014  0AE4
        jz loc_F026                             ; CS:F016  740E
        mov dl, ah                              ; CS:F018  8AD4
        shl dl, 1                               ; CS:F01A  D0E2
        shl dl, 1                               ; CS:F01C  D0E2
        shl dl, 1                               ; CS:F01E  D0E2
        shl dl, 1                               ; CS:F020  D0E2
        clc                                     ; CS:F022  F8
        call 0C8Bh                              ; CS:F023  E8651C
loc_F026:
        pop dx                                  ; CS:F026  5A
        pop bx                                  ; CS:F027  5B
        pop ax                                  ; CS:F028  58
        ret                                     ; CS:F029  C3
loc_F02A:
        call entity_add_kill_score              ; CS:F02A  E8BAFF
        jmp loc_EE00                            ; CS:F02D  E9D0FD

entity_group_clear_drop:
        inc word ptr [1F4h]                     ; CS:F030  FF06F401
        cmp word ptr [di+4], 0                  ; CS:F034  837D0400
        jns loc_F06E                            ; CS:F038  7934
        mov ax, [di]                            ; CS:F03A  8B05
        mov [202h], ax                          ; CS:F03C  A30202
        mov ax, [di+2]                          ; CS:F03F  8B4502
        mov [204h], ax                          ; CS:F042  A30402
        cmp word ptr [di+10h], 0                ; CS:F045  837D1000
        js loc_F06E                             ; CS:F049  7823
        mov cx, [di+10h]                        ; CS:F04B  8B4D10
        cmp cx, 0C0h                            ; CS:F04E  81F9C000
        jnl loc_F059                            ; CS:F052  7D05
        add cx, 0Bh                             ; CS:F054  83C10B
        jmp short loc_F05D                      ; CS:F057  EB04
loc_F059:
        sub cx, 0C0h                            ; CS:F059  81E9C000
loc_F05D:
        mov ax, [di]                            ; CS:F05D  8B05
        mov bx, [di+2]                          ; CS:F05F  8B5D02
        add ax, 8                               ; CS:F062  050800
        push si                                 ; CS:F065  56
        push di                                 ; CS:F066  57
        push bp                                 ; CS:F067  55
        call item_popup_spawn                   ; CS:F068  E8F4CE
        pop bp                                  ; CS:F06B  5D
        pop di                                  ; CS:F06C  5F
        pop si                                  ; CS:F06D  5E
loc_F06E:
        inc word ptr [di+4]                     ; CS:F06E  FF4504
        cmp word ptr [di+4], 7                  ; CS:F071  837D0407
        jl loc_F084                             ; CS:F075  7C0D
        mov word ptr [di+8], 0                  ; CS:F077  C745080000
        mov word ptr [di+6], 0                  ; CS:F07C  C745060000
        jmp loc_ED72                            ; CS:F081  E9EEFC
loc_F084:
        mov ax, [di]                            ; CS:F084  8B05
        mov bx, [di+2]                          ; CS:F086  8B5D02
        sub ax, [g_cam_x]                       ; CS:F089  2B060A00
        sub bx, [g_cam_y]                       ; CS:F08D  2B1E0C00
        mov cx, [di+4]                          ; CS:F091  8B4D04
        add cx, 6Ch                             ; CS:F094  83C16C
        mov [g_blit_x], ax                      ; CS:F097  A30400
        mov [g_blit_y], bx                      ; CS:F09A  891E0600
        mov [g_blit_sprite_id], cx              ; CS:F09E  890E0800
        push si                                 ; CS:F0A2  56
        push di                                 ; CS:F0A3  57
        push bp                                 ; CS:F0A4  55
        call gfx_thunk_blit_spr1                ; CS:F0A5  E8C144
        pop bp                                  ; CS:F0A8  5D
        pop di                                  ; CS:F0A9  5F
        pop si                                  ; CS:F0AA  5E
        jmp loc_ED72                            ; CS:F0AB  E9C4FC
loc_F0AE:
        mov si, 0DBE0h                          ; CS:F0AE  BEE0DB
        mov ax, [di+0Ah]                        ; CS:F0B1  8B450A
        shl ax, 1                               ; CS:F0B4  D1E0
        shl ax, 1                               ; CS:F0B6  D1E0
        add si, ax                              ; CS:F0B8  03F0
        mov cx, [si+2]                          ; CS:F0BA  8B4C02
        add cx, [di+4]                          ; CS:F0BD  034D04
        mov si, [bp+2]                          ; CS:F0C0  8B7602
        mov al, [si+7]                          ; CS:F0C3  8A4407
        sub ah, ah                              ; CS:F0C6  2AE4
        mov si, [1FCh]                          ; CS:F0C8  8B36FC01
        shl ax, 1                               ; CS:F0CC  D1E0
        shl ax, 1                               ; CS:F0CE  D1E0
        add si, ax                              ; CS:F0D0  03F0
        shl ax, 1                               ; CS:F0D2  D1E0
        add si, ax                              ; CS:F0D4  03F0
        add cx, [si]                            ; CS:F0D6  030C
        ret                                     ; CS:F0D8  C3
loc_F0D9:
        mov ax, [di]                            ; CS:F0D9  8B05
        mov bx, [di+2]                          ; CS:F0DB  8B5D02
        mov di, 5004h                           ; CS:F0DE  BF0450
        and ax, 0FFE0h                          ; CS:F0E1  25E0FF
        and bx, 0FFF0h                          ; CS:F0E4  83E3F0
        sar ax, 1                               ; CS:F0E7  D1F8
        sar ax, 1                               ; CS:F0E9  D1F8
        sar ax, 1                               ; CS:F0EB  D1F8
        sar ax, 1                               ; CS:F0ED  D1F8
        sar ax, 1                               ; CS:F0EF  D1F8
        shl bx, 1                               ; CS:F0F1  D1E3
        shl bx, 1                               ; CS:F0F3  D1E3
        shl bx, 1                               ; CS:F0F5  D1E3
        add di, ax                              ; CS:F0F7  03F8
        add di, bx                              ; CS:F0F9  03FB
        ret                                     ; CS:F0FB  C3
loc_F0FC:
        mov ax, [di]                            ; CS:F0FC  8B05
        mov bx, [di+2]                          ; CS:F0FE  8B5D02
        mov bp, 5004h                           ; CS:F101  BD0450
        and ax, 0FFE0h                          ; CS:F104  25E0FF
        and bx, 0FFF0h                          ; CS:F107  83E3F0
        sar ax, 1                               ; CS:F10A  D1F8
        sar ax, 1                               ; CS:F10C  D1F8
        sar ax, 1                               ; CS:F10E  D1F8
        sar ax, 1                               ; CS:F110  D1F8
        sar ax, 1                               ; CS:F112  D1F8
        shl bx, 1                               ; CS:F114  D1E3
        shl bx, 1                               ; CS:F116  D1E3
        shl bx, 1                               ; CS:F118  D1E3
        add bp, ax                              ; CS:F11A  03E8
        add bp, bx                              ; CS:F11C  03EB
        ret                                     ; CS:F11E  C3
        mov ax, [di]                            ; CS:F11F  8B05
        and ax, 1Ch                             ; CS:F121  251C00
        jz loc_F129                             ; CS:F124  7403
        jmp loc_F1BE                            ; CS:F126  E99500
loc_F129:
        mov ax, [di]                            ; CS:F129  8B05
        mov bx, [di+2]                          ; CS:F12B  8B5D02
        push di                                 ; CS:F12E  57
        call 0F554h                             ; CS:F12F  E82204
        mov [2AAh], di                          ; CS:F132  893EAA02
        cmp byte ptr [di+100h], 1               ; CS:F136  80BD000101
        pop di                                  ; CS:F13B  5F
        jnz loc_F157                            ; CS:F13C  7519
        push si                                 ; CS:F13E  56
        push di                                 ; CS:F13F  57
        push bp                                 ; CS:F140  55
        call 0F586h                             ; CS:F141  E84204
        pop bp                                  ; CS:F144  5D
        pop di                                  ; CS:F145  5F
        pop si                                  ; CS:F146  5E
        cmp word ptr [2ACh], 0                  ; CS:F147  833EAC0200
        js loc_F16E                             ; CS:F14C  7820
        jz loc_F1BE                             ; CS:F14E  746E
        call loc_F2AC                           ; CS:F150  E85901
        call loc_F0AE                           ; CS:F153  E858FF
        ret                                     ; CS:F156  C3
loc_F157:
        mov ax, 1                               ; CS:F157  B80100
        mov word ptr [di+0Ah], 2                ; CS:F15A  C7450A0200
        mov [di+12h], ax                        ; CS:F15F  894512
        add [di+2], ax                          ; CS:F162  014502
        mov word ptr [di+4], 0                  ; CS:F165  C745040000
        call loc_F0AE                           ; CS:F16A  E841FF
        ret                                     ; CS:F16D  C3
loc_F16E:
        mov ax, [di]                            ; CS:F16E  8B05
        mov bx, [di+2]                          ; CS:F170  8B5D02
        push di                                 ; CS:F173  57
        call 0F554h                             ; CS:F174  E8DD03
        cmp byte ptr [di-1], 1                  ; CS:F177  807DFF01
        jz loc_F18D                             ; CS:F17B  7410
        cmp byte ptr [di+7Fh], 1                ; CS:F17D  807D7F01
        jz loc_F18D                             ; CS:F181  740A
        cmp byte ptr [di+0FFh], 1               ; CS:F183  80BDFF0001
        jnz loc_F18D                            ; CS:F188  7503
        pop di                                  ; CS:F18A  5F
        jmp short loc_F1BE                      ; CS:F18B  EB31
loc_F18D:
        cmp byte ptr [di+1], 1                  ; CS:F18D  807D0101
        jz loc_F1A9                             ; CS:F191  7416
        cmp byte ptr [di+81h], 1                ; CS:F193  80BD810001
        jz loc_F1A9                             ; CS:F198  740F
        cmp byte ptr [di+101h], 1               ; CS:F19A  80BD010101
        jnz loc_F1A9                            ; CS:F19F  7508
        pop di                                  ; CS:F1A1  5F
        mov word ptr [di+0Ah], 1                ; CS:F1A2  C7450A0100
        jmp short loc_F1E1                      ; CS:F1A7  EB38
loc_F1A9:
        pop di                                  ; CS:F1A9  5F
        mov word ptr [di+0Ah], 0                ; CS:F1AA  C7450A0000
        mov word ptr [di+12h], 0                ; CS:F1AF  C745120000
        dec word ptr [di+6]                     ; CS:F1B4  FF4D06
        jns loc_F1E1                            ; CS:F1B7  7928
        add word ptr [di], 4                    ; CS:F1B9  830504
        jmp short loc_F1CD                      ; CS:F1BC  EB0F
loc_F1BE:
        mov word ptr [di+0Ah], 0                ; CS:F1BE  C7450A0000
        mov word ptr [di+12h], 0                ; CS:F1C3  C745120000
        dec word ptr [di+6]                     ; CS:F1C8  FF4D06
        jns loc_F1E1                            ; CS:F1CB  7914
loc_F1CD:
        mov ax, 0Ah                             ; CS:F1CD  B80A00
        sub al, [si+0Bh]                        ; CS:F1D0  2A440B
        cbw                                     ; CS:F1D3  98
        mov [di+6], ax                          ; CS:F1D4  894506
        inc word ptr [di+4]                     ; CS:F1D7  FF4504
        and word ptr [di+4], 7                  ; CS:F1DA  83650407
        sub word ptr [di], 4                    ; CS:F1DE  832D04
loc_F1E1:
        call loc_F0AE                           ; CS:F1E1  E8CAFE
        ret                                     ; CS:F1E4  C3
        mov ax, [di]                            ; CS:F1E5  8B05
        and ax, 1Ch                             ; CS:F1E7  251C00
        jz loc_F1EF                             ; CS:F1EA  7403
        jmp loc_F285                            ; CS:F1EC  E99600
loc_F1EF:
        mov ax, [di]                            ; CS:F1EF  8B05
        mov bx, [di+2]                          ; CS:F1F1  8B5D02
        push di                                 ; CS:F1F4  57
        call 0F554h                             ; CS:F1F5  E85C03
        cmp byte ptr [di+100h], 1               ; CS:F1F8  80BD000101
        pop di                                  ; CS:F1FD  5F
        jnz loc_F21E                            ; CS:F1FE  751E
        push si                                 ; CS:F200  56
        push di                                 ; CS:F201  57
        push bp                                 ; CS:F202  55
        call 0F586h                             ; CS:F203  E88003
        pop bp                                  ; CS:F206  5D
        pop di                                  ; CS:F207  5F
        pop si                                  ; CS:F208  5E
        cmp word ptr [2ACh], 0                  ; CS:F209  833EAC0200
        js loc_F235                             ; CS:F20E  7825
        cmp word ptr [2ACh], 1                  ; CS:F210  833EAC0201
        jz loc_F285                             ; CS:F215  746E
        call loc_F2AC                           ; CS:F217  E89200
        call loc_F0AE                           ; CS:F21A  E891FE
        ret                                     ; CS:F21D  C3
loc_F21E:
        mov ax, 1                               ; CS:F21E  B80100
        mov word ptr [di+0Ah], 3                ; CS:F221  C7450A0300
        mov [di+12h], ax                        ; CS:F226  894512
        add [di+2], ax                          ; CS:F229  014502
        mov word ptr [di+4], 0                  ; CS:F22C  C745040000
        call loc_F0AE                           ; CS:F231  E87AFE
        ret                                     ; CS:F234  C3
loc_F235:
        mov ax, [di]                            ; CS:F235  8B05
        mov bx, [di+2]                          ; CS:F237  8B5D02
        push di                                 ; CS:F23A  57
        call 0F554h                             ; CS:F23B  E81603
        cmp byte ptr [di+1], 1                  ; CS:F23E  807D0101
        jz loc_F255                             ; CS:F242  7411
        cmp byte ptr [di+81h], 1                ; CS:F244  80BD810001
        jz loc_F255                             ; CS:F249  740A
        cmp byte ptr [di+101h], 1               ; CS:F24B  80BD010101
        jnz loc_F255                            ; CS:F250  7503
        pop di                                  ; CS:F252  5F
        jmp short loc_F285                      ; CS:F253  EB30
loc_F255:
        cmp byte ptr [di-1], 1                  ; CS:F255  807DFF01
        jz loc_F270                             ; CS:F259  7415
        cmp byte ptr [di+7Fh], 1                ; CS:F25B  807D7F01
        jz loc_F270                             ; CS:F25F  740F
        cmp byte ptr [di+0FFh], 1               ; CS:F261  80BDFF0001
        jnz loc_F270                            ; CS:F266  7508
        pop di                                  ; CS:F268  5F
        mov word ptr [di+0Ah], 0                ; CS:F269  C7450A0000
        jmp short loc_F2A8                      ; CS:F26E  EB38
loc_F270:
        pop di                                  ; CS:F270  5F
        mov word ptr [di+0Ah], 1                ; CS:F271  C7450A0100
        mov word ptr [di+12h], 0                ; CS:F276  C745120000
        dec word ptr [di+6]                     ; CS:F27B  FF4D06
        jns loc_F2A8                            ; CS:F27E  7928
        sub word ptr [di], 4                    ; CS:F280  832D04
        jmp short loc_F294                      ; CS:F283  EB0F
loc_F285:
        mov word ptr [di+0Ah], 1                ; CS:F285  C7450A0100
        mov word ptr [di+12h], 0                ; CS:F28A  C745120000
        dec word ptr [di+6]                     ; CS:F28F  FF4D06
        jns loc_F2A8                            ; CS:F292  7914
loc_F294:
        mov ax, 0Ah                             ; CS:F294  B80A00
        sub al, [si+0Bh]                        ; CS:F297  2A440B
        cbw                                     ; CS:F29A  98
        mov [di+6], ax                          ; CS:F29B  894506
        inc word ptr [di+4]                     ; CS:F29E  FF4504
        and word ptr [di+4], 7                  ; CS:F2A1  83650407
        add word ptr [di], 4                    ; CS:F2A5  830504
loc_F2A8:
        call loc_F0AE                           ; CS:F2A8  E803FE
        ret                                     ; CS:F2AB  C3
loc_F2AC:
        mov ax, [2ACh]                          ; CS:F2AC  A1AC02
        cmp ax, 1                               ; CS:F2AF  3D0100
        jg loc_F2B8                             ; CS:F2B2  7F04
        mov [di+0Ah], ax                        ; CS:F2B4  89450A
        ret                                     ; CS:F2B7  C3
loc_F2B8:
        sub ax, 2                               ; CS:F2B8  2D0200
        mov bx, ax                              ; CS:F2BB  8BD8
        and bx, 1                               ; CS:F2BD  83E301
        add bx, 4                               ; CS:F2C0  83C304
        mov [di+0Ah], bx                        ; CS:F2C3  895D0A
        and ax, 0FFFEh                          ; CS:F2C6  25FEFF
        mov bx, 7                               ; CS:F2C9  BB0700
        or ax, ax                               ; CS:F2CC  0BC0
        jz loc_F2DB                             ; CS:F2CE  740B
        mov bx, 9                               ; CS:F2D0  BB0900
        sub ax, 2                               ; CS:F2D3  2D0200
        jz loc_F2DB                             ; CS:F2D6  7403
        mov bx, 0Dh                             ; CS:F2D8  BB0D00
loc_F2DB:
        mov [di+12h], bx                        ; CS:F2DB  895D12
        mov word ptr [di+4], 0                  ; CS:F2DE  C745040000
        ret                                     ; CS:F2E3  C3
        mov word ptr [di+0Ah], 4                ; CS:F2E4  C7450A0400
        mov ax, 5                               ; CS:F2E9  B80500
        sub dx, 1                               ; CS:F2EC  83EA01
        shl dx, 1                               ; CS:F2EF  D1E2
        add ax, dx                              ; CS:F2F1  03C2
        mov [di+12h], ax                        ; CS:F2F3  894512
        mov word ptr [di+4], 0                  ; CS:F2F6  C745040000
        ret                                     ; CS:F2FB  C3
        mov word ptr [di+0Ah], 5                ; CS:F2FC  C7450A0500
        mov ax, 5                               ; CS:F301  B80500
        dec dx                                  ; CS:F304  4A
        shl dx, 1                               ; CS:F305  D1E2
        add ax, dx                              ; CS:F307  03C2
        mov [di+12h], ax                        ; CS:F309  894512
        mov word ptr [di+4], 0                  ; CS:F30C  C745040000
        ret                                     ; CS:F311  C3
loc_F312:
        call loc_F0AE                           ; CS:F312  E899FD
        ret                                     ; CS:F315  C3
        dec word ptr [di+6]                     ; CS:F316  FF4D06
        jns loc_F312                            ; CS:F319  79F7
        sub ah, ah                              ; CS:F31B  2AE4
        mov al, [si+0Bh]                        ; CS:F31D  8A440B
        sar ax, 1                               ; CS:F320  D1F8
        sar ax, 1                               ; CS:F322  D1F8
        mov bx, 2                               ; CS:F324  BB0200
        sub bx, ax                              ; CS:F327  2BD8
        mov [di+6], bx                          ; CS:F329  895D06
        push bp                                 ; CS:F32C  55
        call loc_F0FC                           ; CS:F32D  E8CCFD
        mov ax, [di]                            ; CS:F330  8B05
        and ax, 1Fh                             ; CS:F332  251F00
        jnz loc_F345                            ; CS:F335  750E
        cmp byte ptr [ds:bp-1], 1               ; CS:F337  3E807EFF01
        jz loc_F348                             ; CS:F33C  740A
        cmp byte ptr [ds:bp+7Fh], 1             ; CS:F33E  3E807E7F01
        jz loc_F348                             ; CS:F343  7403
loc_F345:
        sub word ptr [di], 4                    ; CS:F345  832D04
loc_F348:
        cmp word ptr [di+12h], 0                ; CS:F348  837D1200
        jg loc_F363                             ; CS:F34C  7F15
        call loc_F3AE                           ; CS:F34E  E85D00
        or bl, bl                               ; CS:F351  0ADB
        jz loc_F363                             ; CS:F353  740E
        pop bp                                  ; CS:F355  5D
        mov word ptr [di+0Ah], 0                ; CS:F356  C7450A0000
        and word ptr [di+2], 0FFF0h             ; CS:F35B  836502F0
        call loc_F0AE                           ; CS:F35F  E84CFD
        ret                                     ; CS:F362  C3
loc_F363:
        pop bp                                  ; CS:F363  5D
        push si                                 ; CS:F364  56
        mov si, 0DCDEh                          ; CS:F365  BEDEDC
        mov ax, [di+12h]                        ; CS:F368  8B4512
        shl ax, 1                               ; CS:F36B  D1E0
        add si, ax                              ; CS:F36D  03F0
        mov ax, [si]                            ; CS:F36F  8B04
        pop si                                  ; CS:F371  5E
        push bp                                 ; CS:F372  55
        add [di+2], ax                          ; CS:F373  014502
        call loc_F0FC                           ; CS:F376  E883FD
        call loc_F3CD                           ; CS:F379  E85100
        pop bp                                  ; CS:F37C  5D
        or bl, bl                               ; CS:F37D  0ADB
        jz loc_F397                             ; CS:F37F  7416
        and word ptr [di+2], 0FFF0h             ; CS:F381  836502F0
        add word ptr [di+2], 10h                ; CS:F385  83450210
        mov word ptr [di+0Ah], 2                ; CS:F389  C7450A0200
        mov word ptr [di+12h], 2                ; CS:F38E  C745120200
        call loc_F0AE                           ; CS:F393  E818FD
        ret                                     ; CS:F396  C3
loc_F397:
        dec word ptr [di+12h]                   ; CS:F397  FF4D12
        cmp word ptr [di+12h], 0FFFBh           ; CS:F39A  837D12FB
        jnl loc_F3AA                            ; CS:F39E  7D0A
        mov word ptr [di+0Ah], 2                ; CS:F3A0  C7450A0200
        mov word ptr [di+12h], 8                ; CS:F3A5  C745120800
loc_F3AA:
        call loc_F0AE                           ; CS:F3AA  E801FD
        ret                                     ; CS:F3AD  C3
loc_F3AE:
        sub bl, bl                              ; CS:F3AE  2ADB
        cmp byte ptr [ds:bp+100h], 1            ; CS:F3B0  3E80BE000101
        jz loc_F3CA                             ; CS:F3B6  7412
        mov ax, [di]                            ; CS:F3B8  8B05
        and ax, 1Fh                             ; CS:F3BA  251F00
        cmp ax, 8                               ; CS:F3BD  3D0800
        jl loc_F3CC                             ; CS:F3C0  7C0A
        cmp byte ptr [ds:bp+101h], 1            ; CS:F3C2  3E80BE010101
        jnz loc_F3CC                            ; CS:F3C8  7502
loc_F3CA:
        inc bl                                  ; CS:F3CA  FEC3
loc_F3CC:
        ret                                     ; CS:F3CC  C3
loc_F3CD:
        sub bl, bl                              ; CS:F3CD  2ADB
        cmp byte ptr [ds:bp+0], 1               ; CS:F3CF  3E807E0001
        jz loc_F3E7                             ; CS:F3D4  7411
        mov ax, [di]                            ; CS:F3D6  8B05
        and ax, 1Fh                             ; CS:F3D8  251F00
        cmp ax, 8                               ; CS:F3DB  3D0800
        jl loc_F3E9                             ; CS:F3DE  7C09
        cmp byte ptr [ds:bp+1], 1               ; CS:F3E0  3E807E0101
        jnz loc_F3E9                            ; CS:F3E5  7502
loc_F3E7:
        inc bl                                  ; CS:F3E7  FEC3
loc_F3E9:
        ret                                     ; CS:F3E9  C3
loc_F3EA:
        call loc_F0AE                           ; CS:F3EA  E8C1FC
        ret                                     ; CS:F3ED  C3
        dec word ptr [di+6]                     ; CS:F3EE  FF4D06
        jns loc_F3EA                            ; CS:F3F1  79F7
        sub ah, ah                              ; CS:F3F3  2AE4
        mov al, [si+0Bh]                        ; CS:F3F5  8A440B
        sar ax, 1                               ; CS:F3F8  D1F8
        sar ax, 1                               ; CS:F3FA  D1F8
        mov bx, 2                               ; CS:F3FC  BB0200
        sub bx, ax                              ; CS:F3FF  2BD8
        mov [di+6], bx                          ; CS:F401  895D06
        push bp                                 ; CS:F404  55
        call loc_F0FC                           ; CS:F405  E8F4FC
        mov ax, [di]                            ; CS:F408  8B05
        and ax, 1Fh                             ; CS:F40A  251F00
        jnz loc_F41E                            ; CS:F40D  750F
        cmp byte ptr [ds:bp+1], 1               ; CS:F40F  3E807E0101
        jz loc_F421                             ; CS:F414  740B
        cmp byte ptr [ds:bp+81h], 1             ; CS:F416  3E80BE810001
        jz loc_F421                             ; CS:F41C  7403
loc_F41E:
        add word ptr [di], 4                    ; CS:F41E  830504
loc_F421:
        cmp word ptr [di+12h], 0                ; CS:F421  837D1200
        jg loc_F43C                             ; CS:F425  7F15
        call loc_F3AE                           ; CS:F427  E884FF
        or bl, bl                               ; CS:F42A  0ADB
        jz loc_F43C                             ; CS:F42C  740E
        pop bp                                  ; CS:F42E  5D
        and word ptr [di+2], 0FFF0h             ; CS:F42F  836502F0
        mov word ptr [di+0Ah], 1                ; CS:F433  C7450A0100
        call loc_F0AE                           ; CS:F438  E873FC
        ret                                     ; CS:F43B  C3
loc_F43C:
        pop bp                                  ; CS:F43C  5D
        push si                                 ; CS:F43D  56
        mov si, 0DCDEh                          ; CS:F43E  BEDEDC
        mov ax, [di+12h]                        ; CS:F441  8B4512
        shl ax, 1                               ; CS:F444  D1E0
        add si, ax                              ; CS:F446  03F0
        mov ax, [si]                            ; CS:F448  8B04
        pop si                                  ; CS:F44A  5E
        add [di+2], ax                          ; CS:F44B  014502
        push bp                                 ; CS:F44E  55
        call loc_F0FC                           ; CS:F44F  E8AAFC
        call loc_F3CD                           ; CS:F452  E878FF
        pop bp                                  ; CS:F455  5D
        or bl, bl                               ; CS:F456  0ADB
        jz loc_F470                             ; CS:F458  7416
        and word ptr [di+2], 0FFF0h             ; CS:F45A  836502F0
        add word ptr [di+2], 10h                ; CS:F45E  83450210
        mov word ptr [di+0Ah], 3                ; CS:F462  C7450A0300
        mov word ptr [di+12h], 2                ; CS:F467  C745120200
        call loc_F0AE                           ; CS:F46C  E83FFC
        ret                                     ; CS:F46F  C3
loc_F470:
        dec word ptr [di+12h]                   ; CS:F470  FF4D12
        cmp word ptr [di+12h], 0FFFBh           ; CS:F473  837D12FB
        jnl loc_F483                            ; CS:F477  7D0A
        mov word ptr [di+0Ah], 3                ; CS:F479  C7450A0300
        mov word ptr [di+12h], 8                ; CS:F47E  C745120800
loc_F483:
        call loc_F0AE                           ; CS:F483  E828FC
        ret                                     ; CS:F486  C3
        mov word ptr [di+4], 0                  ; CS:F487  C745040000
        call loc_F0AE                           ; CS:F48C  E81FFC
        mov ax, [di+12h]                        ; CS:F48F  8B4512
        cmp ax, 10h                             ; CS:F492  3D1000
        jz loc_F49A                             ; CS:F495  7403
        inc word ptr [di+12h]                   ; CS:F497  FF4512
loc_F49A:
        add [di+2], ax                          ; CS:F49A  014502
        push bp                                 ; CS:F49D  55
        call loc_F0FC                           ; CS:F49E  E85BFC
        cmp byte ptr [ds:bp+100h], 1            ; CS:F4A1  3E80BE000101
        jz loc_F4BB                             ; CS:F4A7  7412
        mov ax, [di]                            ; CS:F4A9  8B05
        and ax, 1Fh                             ; CS:F4AB  251F00
        cmp ax, 8                               ; CS:F4AE  3D0800
        jl loc_F4DC                             ; CS:F4B1  7C29
        cmp byte ptr [ds:bp+101h], 1            ; CS:F4B3  3E80BE010101
        jnz loc_F4DC                            ; CS:F4B9  7521
loc_F4BB:
        and word ptr [di+2], 0FFF0h             ; CS:F4BB  836502F0
        mov word ptr [di+0Ah], 0                ; CS:F4BF  C7450A0000
        mov ax, [di]                            ; CS:F4C4  8B05
        and ax, 1Fh                             ; CS:F4C6  251F00
        jnz loc_F4DC                            ; CS:F4C9  7511
        call loc_F0FC                           ; CS:F4CB  E82EFC
        cmp byte ptr [ds:bp-1], 1               ; CS:F4CE  3E807EFF01
        jz loc_F4DE                             ; CS:F4D3  7409
        cmp byte ptr [ds:bp+7Fh], 1             ; CS:F4D5  3E807E7F01
        jz loc_F4DE                             ; CS:F4DA  7402
loc_F4DC:
        pop bp                                  ; CS:F4DC  5D
        ret                                     ; CS:F4DD  C3
loc_F4DE:
        pop bp                                  ; CS:F4DE  5D
        mov word ptr [di+0Ah], 1                ; CS:F4DF  C7450A0100
        ret                                     ; CS:F4E4  C3
        mov word ptr [di+4], 0                  ; CS:F4E5  C745040000
        call loc_F0AE                           ; CS:F4EA  E8C1FB
        mov ax, [di+12h]                        ; CS:F4ED  8B4512
        cmp ax, 10h                             ; CS:F4F0  3D1000
        jz loc_F4F8                             ; CS:F4F3  7403
        inc word ptr [di+12h]                   ; CS:F4F5  FF4512
loc_F4F8:
        add [di+2], ax                          ; CS:F4F8  014502
        push bp                                 ; CS:F4FB  55
        call loc_F0FC                           ; CS:F4FC  E8FDFB
        cmp byte ptr [ds:bp+100h], 1            ; CS:F4FF  3E80BE000101
        jz loc_F519                             ; CS:F505  7412
        mov ax, [di]                            ; CS:F507  8B05
        and ax, 1Fh                             ; CS:F509  251F00
        cmp ax, 8                               ; CS:F50C  3D0800
        jl loc_F53B                             ; CS:F50F  7C2A
        cmp byte ptr [ds:bp+101h], 1            ; CS:F511  3E80BE010101
        jnz loc_F53B                            ; CS:F517  7522
loc_F519:
        and word ptr [di+2], 0FFF0h             ; CS:F519  836502F0
        mov word ptr [di+0Ah], 1                ; CS:F51D  C7450A0100
        mov ax, [di]                            ; CS:F522  8B05
        and ax, 1Fh                             ; CS:F524  251F00
        jnz loc_F53B                            ; CS:F527  7512
        call loc_F0FC                           ; CS:F529  E8D0FB
        cmp byte ptr [ds:bp+1], 1               ; CS:F52C  3E807E0101
        jz loc_F53D                             ; CS:F531  740A
        cmp byte ptr [ds:bp+81h], 1             ; CS:F533  3E80BE810001
        jz loc_F53D                             ; CS:F539  7402
loc_F53B:
        pop bp                                  ; CS:F53B  5D
        ret                                     ; CS:F53C  C3
loc_F53D:
        pop bp                                  ; CS:F53D  5D
        mov word ptr [di+0Ah], 0                ; CS:F53E  C7450A0000
        ret                                     ; CS:F543  C3

CODE    ENDS
        END
