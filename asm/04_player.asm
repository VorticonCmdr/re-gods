; =============================================================================
; asm/04_player.asm
; GODS (DOS) — Message-Line Mailbox, Fall/Air Helpers, 29-State Player SM,
;              Scripted Camera Pan, Camera Follow, Plane-B Event Probe & Draw
; Target: Borland TASM 2.0 (16-bit 8086 real mode, JUMPS /m)
; Source: game/GAME.EXE via analysis/disasm/cs_full.asm (linear = CS + 0x10000)
; Note:   CS:0x48AF is a 1-byte 0x00 alignment pad before player_fall_accel (0x48B0)
; =============================================================================
; RANGE: 0x434E-0x6068

        .8086
        JUMPS
        INCLUDE include/driver_api.inc
        INCLUDE include/constants.inc
        INCLUDE include/structs.inc

CODE    SEGMENT PUBLIC 'CODE'
        ASSUME CS:CODE


; -----------------------------------------------------------------------------
; msg_submit  (CS:0x434E-0x43B5)
; Single-slot 8-bit priority mailbox arbitrates DL vs g_msg_priority_barrier
; (DS:0x0394). Performs asymmetric prefix duplicate test against active string.
; Ref: docs/message-line.md [PROVEN]
; -----------------------------------------------------------------------------
msg_submit:
        cmp dl, [g_msg_priority_barrier]        ; CS:434E  3A169403
        jc loc_4370                             ; CS:4352  721C
        cmp byte ptr [g_msg_active], 0          ; CS:4354  803E930300
        jz loc_4373                             ; CS:4359  7418
        mov si, [g_msg_submit_ptr]              ; CS:435B  8B361202
        mov di, [g_msg_active_ptr]              ; CS:435F  8B3E6002
loc_4363:
        lodsb                                   ; CS:4363  AC
        or al, al                               ; CS:4364  0AC0
        jz loc_4370                             ; CS:4366  7408
        inc di                                  ; CS:4368  47
        cmp al, [di-1]                          ; CS:4369  3A45FF
        jnz loc_4373                            ; CS:436C  7505
        jmp short loc_4363                      ; CS:436E  EBF3
loc_4370:
        sub ax, ax                              ; CS:4370  2BC0
        ret                                     ; CS:4372  C3
loc_4373:
        mov byte ptr [g_panel_dirty_p0], 0FFh   ; CS:4373  C606B903FF
        mov byte ptr [g_panel_dirty_p1], 0FFh   ; CS:4378  C606BA03FF
        push dx                                 ; CS:437D  52
        call gfx_erase_msg_strip                ; CS:437E  E88102
        pop dx                                  ; CS:4381  5A
        mov [g_msg_priority_barrier], dl        ; CS:4382  88169403
        mov ax, [g_msg_submit_ptr]              ; CS:4386  A11202
        mov [g_msg_active_ptr], ax              ; CS:4389  A36002
        mov word ptr [g_msg_page2_pending], 0   ; CS:438C  C70662020000
        mov byte ptr [g_msg_active], 1          ; CS:4392  C606930301
        mov ax, [g_blit_x]                      ; CS:4397  A10400
        push ax                                 ; CS:439A  50
        mov ax, [g_blit_y]                      ; CS:439B  A10600
        push ax                                 ; CS:439E  50
        mov ax, [g_blit_sprite_id]              ; CS:439F  A10800
        push ax                                 ; CS:43A2  50
        call msg_layout_paginate                ; CS:43A3  E81000
        pop ax                                  ; CS:43A6  58
        mov [g_blit_sprite_id], ax              ; CS:43A7  A30800
        pop ax                                  ; CS:43AA  58
        mov [g_blit_y], ax                      ; CS:43AB  A30600
        pop ax                                  ; CS:43AE  58
        mov [g_blit_x], ax                      ; CS:43AF  A30400
        mov ax, 1                               ; CS:43B2  B80100
        ret                                     ; CS:43B5  C3

; -----------------------------------------------------------------------------
; msg_layout_paginate  (CS:0x43B6-0x4484)
; Copies string into DS:0xD716, paginates at 28 chars (word-wrap backward from
; index 27, never breaks before ASCII digit '0'..'9'), 30-tick page countdown.
; Ref: docs/message-line.md [PROVEN]
; -----------------------------------------------------------------------------
msg_layout_paginate:
        mov si, [g_msg_active_ptr]              ; CS:43B6  8B366002
        mov di, 0D716h                          ; CS:43BA  BF16D7
        push ds                                 ; CS:43BD  1E
        pop es                                  ; CS:43BE  07
        sub cx, cx                              ; CS:43BF  2BC9
loc_43C1:
        movsb                                   ; CS:43C1  A4
        cmp byte ptr [si-1], 0                  ; CS:43C2  807CFF00
        jz loc_43CB                             ; CS:43C6  7403
        inc cx                                  ; CS:43C8  41
        jmp short loc_43C1                      ; CS:43C9  EBF6
loc_43CB:
        mov word ptr [g_msg_page2_pending], 0FFFFh ; CS:43CB  C7066202FFFF
        mov [g_msg_total_len], cx               ; CS:43D1  890E7602
        mov dx, 1Ch                             ; CS:43D5  BA1C00
        sub dx, cx                              ; CS:43D8  2BD1
        sar dx, 1                               ; CS:43DA  D1FA
        mov word ptr [g_msg_page1_len], 0       ; CS:43DC  C70680020000
        mov word ptr [g_msg_page_timer], 1Eh    ; CS:43E2  C70664021E00
        or dx, dx                               ; CS:43E8  0BD2
        jns loc_4430                            ; CS:43EA  7944
        sub dx, dx                              ; CS:43EC  2BD2
        mov word ptr [g_msg_page2_pending], 140h ; CS:43EE  C70662024001
        mov cx, 1Dh                             ; CS:43F4  B91D00
        mov si, 0D716h                          ; CS:43F7  BE16D7
        add si, 1Ch                             ; CS:43FA  83C61C
        mov bx, 1Dh                             ; CS:43FD  BB1D00
loc_4400:
        inc dx                                  ; CS:4400  42
        dec si                                  ; CS:4401  4E
        dec bx                                  ; CS:4402  4B
        dec cx                                  ; CS:4403  49
        cmp byte ptr [si], 20h                  ; CS:4404  803C20
        jnz loc_4400                            ; CS:4407  75F7
        cmp byte ptr [si+1], 30h                ; CS:4409  807C0130
        jl loc_4415                             ; CS:440D  7C06
        cmp byte ptr [si+1], 39h                ; CS:440F  807C0139
        jng loc_4400                            ; CS:4413  7EEB
loc_4415:
        push si                                 ; CS:4415  56
        inc si                                  ; CS:4416  46
        call loc_44A8                           ; CS:4417  E88E00
        pop si                                  ; CS:441A  5E
        jc loc_4420                             ; CS:441B  7203
        mov byte ptr [si], 26h                  ; CS:441D  C60426
loc_4420:
        cmp byte ptr [si-1], 11h                ; CS:4420  807CFF11
        jnz loc_442A                            ; CS:4424  7504
        mov byte ptr [si-1], 20h                ; CS:4426  C644FF20
loc_442A:
        sar dx, 1                               ; CS:442A  D1FA
        mov [g_msg_page1_len], bx               ; CS:442C  891E8002
loc_4430:
        mov [278h], dx                          ; CS:4430  89167802
        sub bx, bx                              ; CS:4434  2BDB
        mov [27Ah], bx                          ; CS:4436  891E7A02
        call loc_443E                           ; CS:443A  E80100
        ret                                     ; CS:443D  C3
loc_443E:
        mov si, 0D716h                          ; CS:443E  BE16D7
        add si, bx                              ; CS:4441  03F3
        mov word ptr [g_blit_x], 18h            ; CS:4443  C70604001800
        mov al, [g_fine_scroll_phase]           ; CS:4449  A03300
        push ax                                 ; CS:444C  50
        mov byte ptr [g_fine_scroll_phase], 0   ; CS:444D  C606330000
        and ax, 4                               ; CS:4452  250400
        add [g_blit_x], ax                      ; CS:4455  01060400
        mov word ptr [g_blit_y], 1Dh            ; CS:4459  C70606001D00
        mov bx, [g_vram_page_seg]               ; CS:445F  8B1E0000
        push bx                                 ; CS:4463  53
        mov bx, 0ACDEh                          ; CS:4464  BBDEAC
        or al, al                               ; CS:4467  0AC0
        jz loc_4475                             ; CS:4469  740A
        mov bx, 0AD4Ch                          ; CS:446B  BB4CAD
        mov byte ptr [g_panel_dirty_p0], 0      ; CS:446E  C606B90300
        jmp short loc_447A                      ; CS:4473  EB05
loc_4475:
        mov byte ptr [g_panel_dirty_p1], 0      ; CS:4475  C606BA0300
loc_447A:
        or cx, cx                               ; CS:447A  0BC9
        jz loc_448A                             ; CS:447C  740C
        push si                                 ; CS:447E  56
        call loc_44A8                           ; CS:447F  E82600
        pop si                                  ; CS:4482  5E
        jc loc_449F                             ; CS:4483  721A

; -----------------------------------------------------------------------------
; msg_draw_page  (CS:0x4485-0x4601)
; Zeroes g_msg_priority_barrier (DS:0x0394) and renders current page glyphs.
; Ref: docs/message-line.md [PROVEN]
; -----------------------------------------------------------------------------
msg_draw_page:
        mov byte ptr [g_msg_priority_barrier], 0 ; CS:4485  C606940300
loc_448A:
        mov [g_vram_page_seg], bx               ; CS:448A  891E0000
        shl dx, 1                               ; CS:448E  D1E2
        mov ax, dx                              ; CS:4490  8BC2
        shl dx, 1                               ; CS:4492  D1E2
        shl dx, 1                               ; CS:4494  D1E2
        add dx, ax                              ; CS:4496  03D0
        add [g_blit_x], dx                      ; CS:4498  01160400
        call loc_44C3                           ; CS:449C  E82400
loc_449F:
        pop ax                                  ; CS:449F  58
        mov [g_vram_page_seg], ax               ; CS:44A0  A30000
        pop ax                                  ; CS:44A3  58
        mov [g_fine_scroll_phase], al           ; CS:44A4  A23300
        ret                                     ; CS:44A7  C3
loc_44A8:
        lodsb                                   ; CS:44A8  AC
        or al, al                               ; CS:44A9  0AC0
        jz loc_44BF                             ; CS:44AB  7412
        cmp al, 61h                             ; CS:44AD  3C61
        jl loc_44B5                             ; CS:44AF  7C04
        cmp al, 7Ah                             ; CS:44B1  3C7A
        jng loc_44C1                            ; CS:44B3  7E0C
loc_44B5:
        cmp al, 30h                             ; CS:44B5  3C30
        jl loc_44BD                             ; CS:44B7  7C04
        cmp al, 39h                             ; CS:44B9  3C39
        jng loc_44C1                            ; CS:44BB  7E04
loc_44BD:
        jmp short loc_44A8                      ; CS:44BD  EBE9
loc_44BF:
        stc                                     ; CS:44BF  F9
        ret                                     ; CS:44C0  C3
loc_44C1:
        clc                                     ; CS:44C1  F8
        ret                                     ; CS:44C2  C3
loc_44C3:
        or cx, cx                               ; CS:44C3  0BC9
        jz loc_44FB                             ; CS:44C5  7434
        cmp byte ptr [g_sprite_overlay_latch], 0 ; CS:44C7  803E8A0300
        jz loc_44E3                             ; CS:44CC  7415
        cmp byte ptr [g_flag_3ab], 0            ; CS:44CE  803EAB0300
        jnz loc_44E3                            ; CS:44D3  750E
        cmp byte ptr [g_world_num], 4           ; CS:44D5  803E420004
        jnz loc_44FB                            ; CS:44DA  751F
        cmp byte ptr [g_sprite_overlay_latch], 2 ; CS:44DC  803E8A0302
        jnz loc_44FB                            ; CS:44E1  7518
loc_44E3:
        lodsb                                   ; CS:44E3  AC
        sub ah, ah                              ; CS:44E4  2AE4
        add ax, [27Eh]                          ; CS:44E6  03067E02
        mov [g_blit_sprite_id], ax              ; CS:44EA  A30800
        push si                                 ; CS:44ED  56
        push cx                                 ; CS:44EE  51
        call gfx_thunk_blit_spr2                ; CS:44EF  E87CF0
        pop cx                                  ; CS:44F2  59
        pop si                                  ; CS:44F3  5E
        add word ptr [g_blit_x], 0Ah            ; CS:44F4  830604000A
        loop loc_44E3                           ; CS:44F9  E2E8
loc_44FB:
        mov byte ptr [g_msg_active], 1          ; CS:44FB  C606930301
        ret                                     ; CS:4500  C3
        push cx                                 ; CS:4501  51
        push ax                                 ; CS:4502  50
        push bx                                 ; CS:4503  53
        add ax, 0Ah                             ; CS:4504  050A00
        add bx, 4                               ; CS:4507  83C304
        add ax, [g_cam_x]                       ; CS:450A  03060A00
        add bx, [g_cam_y]                       ; CS:450E  031E0C00
        mov cx, [g_hero_y]                      ; CS:4512  8B0E7C01
        cmp byte ptr [g_hero_state], 12h        ; CS:4516  803E770312
        jl loc_4527                             ; CS:451B  7C0A
        cmp byte ptr [g_hero_state], 13h        ; CS:451D  803E770313
        jg loc_4527                             ; CS:4522  7F03
        add cx, 18h                             ; CS:4524  83C118
loc_4527:
        cmp bx, cx                              ; CS:4527  3BD9
        jl loc_4565                             ; CS:4529  7C3A
        cmp ax, [g_hero_x]                      ; CS:452B  3B067A01
        jl loc_4565                             ; CS:452F  7C34
        mov cx, [g_hero_x]                      ; CS:4531  8B0E7A01
        add cx, 20h                             ; CS:4535  83C120
        cmp ax, cx                              ; CS:4538  3BC1
        jg loc_4565                             ; CS:453A  7F29
        mov cx, [g_hero_y]                      ; CS:453C  8B0E7C01
        add cx, 30h                             ; CS:4540  83C130
        cmp bx, cx                              ; CS:4543  3BD9
        jg loc_4565                             ; CS:4545  7F1E
        cmp word ptr [g_sfx_loop_timer], 0      ; CS:4547  833E720100
        jnz loc_4565                            ; CS:454C  7517
        sub word ptr [g_hero_hp], 2             ; CS:454E  832E920102
        mov word ptr [si+6], 0FFFFh             ; CS:4553  C74406FFFF
        pop bx                                  ; CS:4558  5B
        pop ax                                  ; CS:4559  58
        push ax                                 ; CS:455A  50
        push bx                                 ; CS:455B  53
        push dx                                 ; CS:455C  52
        sub cx, cx                              ; CS:455D  2BC9
        mov dx, cx                              ; CS:455F  8BD1
        call sub_A633                           ; CS:4561  E8CF60
        pop dx                                  ; CS:4564  5A
loc_4565:
        pop bx                                  ; CS:4565  5B
        pop ax                                  ; CS:4566  58
        pop cx                                  ; CS:4567  59
        ret                                     ; CS:4568  C3
        cmp byte ptr [g_msg_active], 0          ; CS:4569  803E930300
        jnz loc_4573                            ; CS:456E  7503
        jmp loc_45F3                            ; CS:4570  E98000
loc_4573:
        dec word ptr [g_msg_page_timer]         ; CS:4573  FF0E6402
        jns loc_45BA                            ; CS:4577  7941
        cmp word ptr [g_msg_page2_pending], 0   ; CS:4579  833E620200
        js loc_45F4                             ; CS:457E  7874
        mov word ptr [g_msg_page2_pending], 0FFFFh ; CS:4580  C7066202FFFF
        mov word ptr [g_msg_page_timer], 3Ch    ; CS:4586  C70664023C00
        mov byte ptr [g_panel_dirty_p0], 0FFh   ; CS:458C  C606B903FF
        mov byte ptr [g_panel_dirty_p1], 0FFh   ; CS:4591  C606BA03FF
        mov ax, 1Ch                             ; CS:4596  B81C00
        add ax, [g_msg_page1_len]               ; CS:4599  03068002
        sub ax, [g_msg_total_len]               ; CS:459D  2B067602
        sar ax, 1                               ; CS:45A1  D1F8
        mov [278h], ax                          ; CS:45A3  A37802
        mov ax, [g_msg_page1_len]               ; CS:45A6  A18002
        mov word ptr [g_msg_page1_len], 0       ; CS:45A9  C70680020000
        add [27Ah], ax                          ; CS:45AF  01067A02
        sub [g_msg_total_len], ax               ; CS:45B3  29067602
        call gfx_erase_msg_strip                ; CS:45B7  E84800
loc_45BA:
        mov al, [g_fine_scroll_phase]           ; CS:45BA  A03300
        and al, 4                               ; CS:45BD  2404
        jz loc_45C9                             ; CS:45BF  7408
        cmp byte ptr [g_panel_dirty_p0], 0      ; CS:45C1  803EB90300
        jnz loc_45D1                            ; CS:45C6  7509
        ret                                     ; CS:45C8  C3
loc_45C9:
        cmp byte ptr [g_panel_dirty_p1], 0      ; CS:45C9  803EBA0300
        jnz loc_45D1                            ; CS:45CE  7501
        ret                                     ; CS:45D0  C3
loc_45D1:
        mov cx, [g_msg_total_len]               ; CS:45D1  8B0E7602
        mov dx, [278h]                          ; CS:45D5  8B167802
        mov bx, [27Ah]                          ; CS:45D9  8B1E7A02
        cmp word ptr [g_msg_page1_len], 0       ; CS:45DD  833E800200
        jz loc_45E8                             ; CS:45E2  7404
        mov cx, [g_msg_page1_len]               ; CS:45E4  8B0E8002
loc_45E8:
        cmp cx, 1Ch                             ; CS:45E8  83F91C
        jl loc_45F0                             ; CS:45EB  7C03
        mov cx, 1Ch                             ; CS:45ED  B91C00
loc_45F0:
        call loc_443E                           ; CS:45F0  E84BFE
loc_45F3:
        ret                                     ; CS:45F3  C3
loc_45F4:
        call gfx_erase_msg_strip                ; CS:45F4  E80B00
        mov byte ptr [g_msg_active], 0          ; CS:45F7  C606930300
        mov byte ptr [g_msg_priority_barrier], 0 ; CS:45FC  C606940300
        ret                                     ; CS:4601  C3

gfx_erase_msg_strip:
        mov bp, 52AEh                           ; CS:4602  BDAE52  | slot GFX_BUILD_SCROLL_PANEL_TAIL
        call dword ptr [bp+0]                   ; CS:4605  FF5E00
        ret                                     ; CS:4608  C3

msg_format_item_name:
        push dx                                 ; CS:4609  52
        push si                                 ; CS:460A  56
        push cx                                 ; CS:460B  51
        mov ax, cx                              ; CS:460C  8BC1
        mov si, 0EF78h                          ; CS:460E  BE78EF
        mov bx, ax                              ; CS:4611  8BD8
        cmp byte ptr [bx+si], 2                 ; CS:4613  803802
        jz loc_4651                             ; CS:4616  7439
        cmp cx, 53h                             ; CS:4618  83F953
        jz loc_4651                             ; CS:461B  7434
        cmp byte ptr [g_flag_3ab], 0            ; CS:461D  803EAB0300
        jnz loc_462E                            ; CS:4622  750A
        cmp byte ptr [g_world_num], 1           ; CS:4624  803E420001
        jz loc_462E                             ; CS:4629  7403
        jmp loc_4733                            ; CS:462B  E90501
loc_462E:
        mov dx, ax                              ; CS:462E  8BD0
        sar ax, 1                               ; CS:4630  D1F8
        sar ax, 1                               ; CS:4632  D1F8
        sar ax, 1                               ; CS:4634  D1F8
        push cx                                 ; CS:4636  51
        and cx, 7                               ; CS:4637  83E107
        mov si, 8CEAh                           ; CS:463A  BEEA8C
        add si, ax                              ; CS:463D  03F0
        mov al, [si]                            ; CS:463F  8A04
        mov ah, 1                               ; CS:4641  B401
        shl ah, cl                              ; CS:4643  D2E4
        test [si], ah                           ; CS:4645  8424
        pushf                                   ; CS:4647  9C
        or [si], ah                             ; CS:4648  0824
        popf                                    ; CS:464A  9D
        pop cx                                  ; CS:464B  59
        jz loc_4651                             ; CS:464C  7403
        jmp loc_4733                            ; CS:464E  E9E200
loc_4651:
        call loc_4737                           ; CS:4651  E8E300
        push ds                                 ; CS:4654  1E
        pop es                                  ; CS:4655  07
        mov si, 2A4Eh                           ; CS:4656  BE4E2A
        mov ax, cx                              ; CS:4659  8BC1
        or ax, ax                               ; CS:465B  0BC0
        jns loc_4662                            ; CS:465D  7903
        jmp loc_4733                            ; CS:465F  E9D100
loc_4662:
        push di                                 ; CS:4662  57
        shl ax, 1                               ; CS:4663  D1E0
        add si, ax                              ; CS:4665  03F0
        shl ax, 1                               ; CS:4667  D1E0
        shl ax, 1                               ; CS:4669  D1E0
        add si, ax                              ; CS:466B  03F0
        mov al, 11h                             ; CS:466D  B011
        stosb                                   ; CS:466F  AA
        mov al, 20h                             ; CS:4670  B020
        stosb                                   ; CS:4672  AA
        mov bp, 1FC6h                           ; CS:4673  BDC61F
        add bp, [si+8]                          ; CS:4676  036C08
        cmp bp, 1FC6h                           ; CS:4679  81FDC61F
        jnl loc_4682                            ; CS:467D  7D03
        jmp loc_4733                            ; CS:467F  E9B100
loc_4682:
        xchg si, bp                             ; CS:4682  87F5
        call loc_481D                           ; CS:4684  E89601
        xchg si, bp                             ; CS:4687  87F5
        mov al, 20h                             ; CS:4689  B020
        stosb                                   ; CS:468B  AA
        mov al, 11h                             ; CS:468C  B011
        stosb                                   ; CS:468E  AA
        mov al, 20h                             ; CS:468F  B020
        stosb                                   ; CS:4691  AA
        mov bp, 1FC6h                           ; CS:4692  BDC61F
        add bp, [si+8]                          ; CS:4695  036C08
        cmp byte ptr [ds:bp+0], 0               ; CS:4698  3E807E0000
        jz loc_46A7                             ; CS:469D  7408
loc_469F:
        inc bp                                  ; CS:469F  45
        cmp byte ptr [ds:bp-1], 0               ; CS:46A0  3E807EFF00
        jnz loc_469F                            ; CS:46A5  75F8
loc_46A7:
        sub dx, dx                              ; CS:46A7  2BD2
        xchg si, bp                             ; CS:46A9  87F5
        call loc_481D                           ; CS:46AB  E86F01
        xchg si, bp                             ; CS:46AE  87F5
        or dx, dx                               ; CS:46B0  0BD2
        jz loc_46BD                             ; CS:46B2  7409
        mov al, 20h                             ; CS:46B4  B020
        stosb                                   ; CS:46B6  AA
        mov al, 11h                             ; CS:46B7  B011
        stosb                                   ; CS:46B9  AA
        mov al, 20h                             ; CS:46BA  B020
        stosb                                   ; CS:46BC  AA
loc_46BD:
        cmp word ptr [si+6], 0                  ; CS:46BD  837C0600
        jz loc_4707                             ; CS:46C1  7444
        mov bp, 0ECF3h                          ; CS:46C3  BDF3EC
        xchg si, bp                             ; CS:46C6  87F5
        call loc_481D                           ; CS:46C8  E85201
        xchg si, bp                             ; CS:46CB  87F5
        mov al, 20h                             ; CS:46CD  B020
        stosb                                   ; CS:46CF  AA
        mov ax, [si+6]                          ; CS:46D0  8B4406
        xchg al, ah                             ; CS:46D3  86C4
        cwd                                     ; CS:46D5  99
        mov bx, 0Ah                             ; CS:46D6  BB0A00
        idiv bx                                 ; CS:46D9  F7FB
        push dx                                 ; CS:46DB  52
        cwd                                     ; CS:46DC  99
        idiv bx                                 ; CS:46DD  F7FB
        push dx                                 ; CS:46DF  52
        cwd                                     ; CS:46E0  99
        idiv bx                                 ; CS:46E1  F7FB
        push dx                                 ; CS:46E3  52
        cwd                                     ; CS:46E4  99
        idiv bx                                 ; CS:46E5  F7FB
        push dx                                 ; CS:46E7  52
        cwd                                     ; CS:46E8  99
        idiv bx                                 ; CS:46E9  F7FB
        add dl, 30h                             ; CS:46EB  80C230
        mov al, dl                              ; CS:46EE  8AC2
        stosb                                   ; CS:46F0  AA
        pop ax                                  ; CS:46F1  58
        add al, 30h                             ; CS:46F2  0430
        stosb                                   ; CS:46F4  AA
        pop ax                                  ; CS:46F5  58
        add al, 30h                             ; CS:46F6  0430
        stosb                                   ; CS:46F8  AA
        pop ax                                  ; CS:46F9  58
        add al, 30h                             ; CS:46FA  0430
        stosb                                   ; CS:46FC  AA
        pop ax                                  ; CS:46FD  58
        add al, 30h                             ; CS:46FE  0430
        stosb                                   ; CS:4700  AA
        mov al, 20h                             ; CS:4701  B020
        stosb                                   ; CS:4703  AA
        mov al, 11h                             ; CS:4704  B011
        stosb                                   ; CS:4706  AA
loc_4707:
        mov al, 20h                             ; CS:4707  B020
        stosb                                   ; CS:4709  AA
        sub al, al                              ; CS:470A  2AC0
        stosb                                   ; CS:470C  AA
        pop ax                                  ; CS:470D  58
        mov [g_msg_submit_ptr], ax              ; CS:470E  A31202
        mov dx, 19h                             ; CS:4711  BA1900
        call msg_submit                         ; CS:4714  E837FC
        or ax, ax                               ; CS:4717  0BC0
        jnz loc_4733                            ; CS:4719  7518
        pop cx                                  ; CS:471B  59
        push cx                                 ; CS:471C  51
        mov dx, cx                              ; CS:471D  8BD1
        sar dx, 1                               ; CS:471F  D1FA
        sar dx, 1                               ; CS:4721  D1FA
        sar dx, 1                               ; CS:4723  D1FA
        and cl, 7                               ; CS:4725  80E107
        mov si, 8CEAh                           ; CS:4728  BEEA8C
        add si, dx                              ; CS:472B  03F2
        mov ch, 0FEh                            ; CS:472D  B5FE
        rol ch, cl                              ; CS:472F  D2C5
        and [si], ch                            ; CS:4731  202C
loc_4733:
        pop cx                                  ; CS:4733  59
        pop si                                  ; CS:4734  5E
        pop dx                                  ; CS:4735  5A
        ret                                     ; CS:4736  C3
loc_4737:
        mov di, 0D1B6h                          ; CS:4737  BFB6D1
        cmp di, [g_msg_active_ptr]              ; CS:473A  3B3E6002
        jz loc_4747                             ; CS:473E  7407
        cmp di, [11Ch]                          ; CS:4740  3B3E1C01
        jz loc_4747                             ; CS:4744  7401
        ret                                     ; CS:4746  C3
loc_4747:
        add di, 58h                             ; CS:4747  83C758
        ret                                     ; CS:474A  C3
        ret                                     ; CS:474B  C3
        mov bp, di                              ; CS:474C  8BEF
        call loc_4737                           ; CS:474E  E8E6FF
        push ds                                 ; CS:4751  1E
        pop es                                  ; CS:4752  07
        push di                                 ; CS:4753  57
        mov al, 11h                             ; CS:4754  B011
        stosb                                   ; CS:4756  AA
        mov al, 20h                             ; CS:4757  B020
        stosb                                   ; CS:4759  AA
        lea si, [bp+20h]                        ; CS:475A  8D7620
        call loc_481D                           ; CS:475D  E8BD00
        mov al, 20h                             ; CS:4760  B020
        stosb                                   ; CS:4762  AA
        mov al, 11h                             ; CS:4763  B011
        stosb                                   ; CS:4765  AA
        mov al, 20h                             ; CS:4766  B020
        stosb                                   ; CS:4768  AA
        lea si, [bp+30h]                        ; CS:4769  8D7630
        sub dx, dx                              ; CS:476C  2BD2
        call loc_481D                           ; CS:476E  E8AC00
        or dx, dx                               ; CS:4771  0BD2
        jz loc_477E                             ; CS:4773  7409
        mov al, 20h                             ; CS:4775  B020
        stosb                                   ; CS:4777  AA
        mov al, 11h                             ; CS:4778  B011
        stosb                                   ; CS:477A  AA
        mov al, 20h                             ; CS:477B  B020
        stosb                                   ; CS:477D  AA
loc_477E:
        mov si, 0ECEDh                          ; CS:477E  BEEDEC
        call loc_481D                           ; CS:4781  E89900
        mov al, 20h                             ; CS:4784  B020
        stosb                                   ; CS:4786  AA
        mov ax, [ds:bp+6]                       ; CS:4787  3E8B4606
        cwd                                     ; CS:478B  99
        mov bx, 0Ah                             ; CS:478C  BB0A00
        idiv bx                                 ; CS:478F  F7FB
        mov [248h], dl                          ; CS:4791  88164802
        cwd                                     ; CS:4795  99
        idiv bx                                 ; CS:4796  F7FB
        mov [24Ah], dl                          ; CS:4798  88164A02
        cwd                                     ; CS:479C  99
        idiv bx                                 ; CS:479D  F7FB
        or dl, dl                               ; CS:479F  0AD2
        jz loc_47AA                             ; CS:47A1  7407
        mov al, dl                              ; CS:47A3  8AC2
        add al, 30h                             ; CS:47A5  0430
        stosb                                   ; CS:47A7  AA
        jmp short loc_47B1                      ; CS:47A8  EB07
loc_47AA:
        mov al, [24Ah]                          ; CS:47AA  A04A02
        or al, al                               ; CS:47AD  0AC0
        jz loc_47B7                             ; CS:47AF  7406
loc_47B1:
        mov al, [24Ah]                          ; CS:47B1  A04A02
        add al, 30h                             ; CS:47B4  0430
        stosb                                   ; CS:47B6  AA
loc_47B7:
        mov al, [248h]                          ; CS:47B7  A04802
        add al, 30h                             ; CS:47BA  0430
        stosb                                   ; CS:47BC  AA
        mov al, 20h                             ; CS:47BD  B020
        stosb                                   ; CS:47BF  AA
        mov al, 11h                             ; CS:47C0  B011
        stosb                                   ; CS:47C2  AA
        mov al, 20h                             ; CS:47C3  B020
        stosb                                   ; CS:47C5  AA
        mov si, 0ECF3h                          ; CS:47C6  BEF3EC
        call loc_481D                           ; CS:47C9  E85100
        mov al, 20h                             ; CS:47CC  B020
        stosb                                   ; CS:47CE  AA
        mov ax, [ds:bp+4Ah]                     ; CS:47CF  3E8B464A
        xchg al, ah                             ; CS:47D3  86C4
        cwd                                     ; CS:47D5  99
        mov bx, 0Ah                             ; CS:47D6  BB0A00
        idiv bx                                 ; CS:47D9  F7FB
        push dx                                 ; CS:47DB  52
        cwd                                     ; CS:47DC  99
        idiv bx                                 ; CS:47DD  F7FB
        push dx                                 ; CS:47DF  52
        cwd                                     ; CS:47E0  99
        idiv bx                                 ; CS:47E1  F7FB
        push dx                                 ; CS:47E3  52
        cwd                                     ; CS:47E4  99
        idiv bx                                 ; CS:47E5  F7FB
        push dx                                 ; CS:47E7  52
        cwd                                     ; CS:47E8  99
        idiv bx                                 ; CS:47E9  F7FB
        add dl, 30h                             ; CS:47EB  80C230
        mov al, dl                              ; CS:47EE  8AC2
        stosb                                   ; CS:47F0  AA
        pop ax                                  ; CS:47F1  58
        add al, 30h                             ; CS:47F2  0430
        stosb                                   ; CS:47F4  AA
        pop ax                                  ; CS:47F5  58
        add al, 30h                             ; CS:47F6  0430
        stosb                                   ; CS:47F8  AA
        pop ax                                  ; CS:47F9  58
        add al, 30h                             ; CS:47FA  0430
        stosb                                   ; CS:47FC  AA
        pop ax                                  ; CS:47FD  58
        add al, 30h                             ; CS:47FE  0430
        stosb                                   ; CS:4800  AA
        mov al, 20h                             ; CS:4801  B020
        stosb                                   ; CS:4803  AA
        mov al, 11h                             ; CS:4804  B011
        stosb                                   ; CS:4806  AA
        sub al, al                              ; CS:4807  2AC0
        stosb                                   ; CS:4809  AA
        pop ax                                  ; CS:480A  58
        mov [g_msg_submit_ptr], ax              ; CS:480B  A31202
        push si                                 ; CS:480E  56
        push di                                 ; CS:480F  57
        push bp                                 ; CS:4810  55
        mov dx, 1Eh                             ; CS:4811  BA1E00
        call msg_submit                         ; CS:4814  E837FB
        pop bp                                  ; CS:4817  5D
        pop di                                  ; CS:4818  5F
        pop si                                  ; CS:4819  5E
        mov di, bp                              ; CS:481A  8BFD
        ret                                     ; CS:481C  C3
loc_481D:
        lodsb                                   ; CS:481D  AC
        or al, al                               ; CS:481E  0AC0
        jz loc_4827                             ; CS:4820  7405
        inc dl                                  ; CS:4822  FEC2
        stosb                                   ; CS:4824  AA
        jmp short loc_481D                      ; CS:4825  EBF6
loc_4827:
        ret                                     ; CS:4827  C3

; -----------------------------------------------------------------------------
; sublevel_b_transition  (CS:0x4828-0x484D)
; Bit-11 slot in SS:0x35AA exit table (unused by shipped records). Sets
; g_sublevel = 1 and jumps into level_load_all_sub_b (CS:0x2A4A).
; Ref: docs/camera-and-world-nav.md [PROVEN]
; -----------------------------------------------------------------------------
sublevel_b_transition:
        mov ax, [g_rng_state_a]                 ; CS:4828  A11E01
        push ax                                 ; CS:482B  50
        mov ax, [g_rng_state_b]                 ; CS:482C  A12001
        push ax                                 ; CS:482F  50
        call sub_921B                           ; CS:4830  E8E849
        call gfx_thunk_frame_sync               ; CS:4833  E872ED
        call io_dos_exit_sub                    ; CS:4836  E8E5BF
        mov byte ptr [g_sublevel_b_flag], 1     ; CS:4839  C6068B0301
        mov byte ptr [g_sublevel], 1            ; CS:483E  C606430001
        call gfx_thunk_pal_blank                ; CS:4843  E847ED
        mov byte ptr [g_flag_3ab], 1            ; CS:4846  C606AB0301
        jmp level_load_all_sub_b                ; CS:484B  E9FCE1

guardian_init_484E:
        mov byte ptr [g_flag_3ab], 0            ; CS:484E  C606AB0300
        mov byte ptr [g_flag_3ac], 0            ; CS:4853  C606AC0300
        call sub_2234                           ; CS:4858  E8D9D9
        call sub_8FEF                           ; CS:485B  E89147
        call event_tbl_unpack                   ; CS:485E  E81FF0
        call obj_walk_110A                      ; CS:4861  E8A6C8
        call sub_90E6                           ; CS:4864  E87F48
        call obj_walk_1196                      ; CS:4867  E82CC9
        mov al, [cs:smc_gate_063A]              ; CS:486A  2EA03A06  | SMC -> smc_gate_063A
        push ax                                 ; CS:486E  50
        mov byte ptr [cs:smc_gate_063A], 0C3h   ; CS:486F  2EC6063A06C3  | SMC -> smc_gate_063A
        call guardian_tick_sub                  ; CS:4875  E85FBD
        dec byte ptr [g_guardian_phase]         ; CS:4878  FE0E5D03
        pop ax                                  ; CS:487C  58
        mov [cs:smc_gate_063A], al              ; CS:487D  2EA23A06  | SMC -> smc_gate_063A
        mov byte ptr [34Bh], 0FFh               ; CS:4881  C6064B03FF
        call gfx_erase_msg_strip                ; CS:4886  E879FD
        mov byte ptr [g_sublevel_b_flag], 0     ; CS:4889  C6068B0300
        pop ax                                  ; CS:488E  58
        mov [g_rng_state_b], ax                 ; CS:488F  A32001
        pop ax                                  ; CS:4892  58
        mov [g_rng_state_a], ax                 ; CS:4893  A31E01
        mov word ptr [g_level_pal_slot1], 247h  ; CS:4896  C70640044702
        ret                                     ; CS:489C  C3

sub_489D:
        mov byte ptr [389h], 46h                ; CS:489D  C606890346
        call gfx_thunk_copy_vis                 ; CS:48A2  E8FDEC
        call sub_646F                           ; CS:48A5  E8C71B
        call gfx_thunk_frame_sync               ; CS:48A8  E8FDEC
        call gfx_thunk_copy_vis                 ; CS:48AB  E8F4EC
        ret                                     ; CS:48AE  C3
        db 0                                    ; CS:48AF  00  | alignment pad

; -----------------------------------------------------------------------------
; player_fall_accel  (CS:0x48B0-0x48D3)  [preceded by 0x00 pad at CS:0x48AF]
; Accumulates fall damage (g_fall_damage_acc += g_fall_vel >> 2) and ramps
; g_fall_vel up to HERO_MAX_FALL_VEL (10) on every other tick (g_tick_toggle).
; Ref: docs/player-state-machine.md [PROVEN]
; -----------------------------------------------------------------------------
player_fall_accel:
        mov ax, [g_fall_vel]                    ; CS:48B0  A1B201
        shr ax, 1                               ; CS:48B3  D1E8
        shr ax, 1                               ; CS:48B5  D1E8
        add [g_fall_damage_acc], ax             ; CS:48B7  01067601
        cmp byte ptr [g_tick_toggle], 0         ; CS:48BB  803E6D0300
        jnz loc_48D3                            ; CS:48C0  7511
        inc word ptr [g_fall_vel]               ; CS:48C2  FF06B201
        cmp word ptr [g_fall_vel], 0Ah          ; CS:48C6  833EB2010A
        jng loc_48D3                            ; CS:48CB  7E06
        mov word ptr [g_fall_vel], 0Ah          ; CS:48CD  C706B2010A00
loc_48D3:
        ret                                     ; CS:48D3  C3

; -----------------------------------------------------------------------------
; player_air_control  (CS:0x48D4-0x4969)
; Horizontal air steering (+/-4 px/tick), capped at HERO_AIR_CTRL_CAP (3 steps)
; per jump/fall via g_air_ctrl_steps (DS:0x0345).
; Ref: docs/player-state-machine.md [PROVEN]
; -----------------------------------------------------------------------------
player_air_control:
        test byte ptr [g_input_bits], 4         ; CS:48D4  F606820304
        jz loc_491A                             ; CS:48D9  743F
        cmp byte ptr [g_air_ctrl_steps], 3      ; CS:48DB  803E450303
        jnl loc_491A                            ; CS:48E0  7D38
        mov byte ptr [g_hero_state], 0Bh        ; CS:48E2  C60677030B
        mov ax, [g_hero_x]                      ; CS:48E7  A17A01
        and ax, 1Fh                             ; CS:48EA  251F00
        jnz loc_4911                            ; CS:48ED  7522
        cmp byte ptr [si-1], 1                  ; CS:48EF  807CFF01
        jz loc_491A                             ; CS:48F3  7425
        cmp byte ptr [si+7Fh], 1                ; CS:48F5  807C7F01
        jz loc_491A                             ; CS:48F9  741F
        cmp byte ptr [si+0FFh], 1               ; CS:48FB  80BCFF0001
        jz loc_491A                             ; CS:4900  7418
        mov ax, [g_hero_y]                      ; CS:4902  A17C01
        and ax, 0Fh                             ; CS:4905  250F00
        jz loc_4911                             ; CS:4908  7407
        cmp byte ptr [si+17Fh], 1               ; CS:490A  80BC7F0101
        jz loc_491A                             ; CS:490F  7409
loc_4911:
        sub word ptr [g_hero_x], 4              ; CS:4911  832E7A0104
        inc byte ptr [g_air_ctrl_steps]         ; CS:4916  FE064503
loc_491A:
        test byte ptr [g_input_bits], 8         ; CS:491A  F606820308
        jz loc_4969                             ; CS:491F  7448
        cmp byte ptr [g_air_ctrl_steps], 3      ; CS:4921  803E450303
        jnl loc_4969                            ; CS:4926  7D41
        mov byte ptr [g_hero_state], 0Ch        ; CS:4928  C60677030C
        mov ax, [g_hero_x]                      ; CS:492D  A17A01
        and ax, 1Ch                             ; CS:4930  251C00
        cmp ax, 1Ch                             ; CS:4933  3D1C00
        jz loc_493D                             ; CS:4936  7405
        cmp ax, 8                               ; CS:4938  3D0800
        jnl loc_4960                            ; CS:493B  7D23
loc_493D:
        cmp byte ptr [si+1], 1                  ; CS:493D  807C0101
        jz loc_4969                             ; CS:4941  7426
        cmp byte ptr [si+81h], 1                ; CS:4943  80BC810001
        jz loc_4969                             ; CS:4948  741F
        cmp byte ptr [si+101h], 1               ; CS:494A  80BC010101
        jz loc_4969                             ; CS:494F  7418
        mov ax, [g_hero_y]                      ; CS:4951  A17C01
        and ax, 0Fh                             ; CS:4954  250F00
        jz loc_4960                             ; CS:4957  7407
        cmp byte ptr [si+181h], 1               ; CS:4959  80BC810101
        jz loc_4969                             ; CS:495E  7409
loc_4960:
        add word ptr [g_hero_x], 4              ; CS:4960  83067A0104
        inc byte ptr [g_air_ctrl_steps]         ; CS:4965  FE064503
loc_4969:
        ret                                     ; CS:4969  C3

; -----------------------------------------------------------------------------
; player_planeb_cursor  (CS:0x496A-0x4992)
; Computes unrounded plane-B tile pointer:
;   SI = PLANEB_BASE + (g_hero_x >> 5) + ((g_hero_y & 0xFFF0) << 3)
; Ref: docs/player-state-machine.md [PROVEN]
; -----------------------------------------------------------------------------
player_planeb_cursor:
        mov ax, [g_hero_x]                      ; CS:496A  A17A01
        mov bx, [g_hero_y]                      ; CS:496D  8B1E7C01
        and ax, 0FFE0h                          ; CS:4971  25E0FF
        and bx, 0FFF0h                          ; CS:4974  83E3F0
        mov si, 3004h                           ; CS:4977  BE0430
        add si, 2000h                           ; CS:497A  81C60020
        sar ax, 1                               ; CS:497E  D1F8
        sar ax, 1                               ; CS:4980  D1F8
        sar ax, 1                               ; CS:4982  D1F8
        sar ax, 1                               ; CS:4984  D1F8
        sar ax, 1                               ; CS:4986  D1F8
        shl bx, 1                               ; CS:4988  D1E3
        shl bx, 1                               ; CS:498A  D1E3
        shl bx, 1                               ; CS:498C  D1E3
        add si, ax                              ; CS:498E  03F0
        add si, bx                              ; CS:4990  03F3
        ret                                     ; CS:4992  C3

; -----------------------------------------------------------------------------
; player_state_machine  (CS:0x4993-0x49C9)
; Per-tick entry: restores CL = g_hero_anim_phase (DS:0x036B), retracts
; inventory panel except in states 18/19 (crouch), checks SMC gate smc_gate_071D
; (must be NOP=0x90) and g_player_gate (<0), then tail-jumps through 29-entry
; table g_player_state_table (DS:0xD818, {u16 anim_base, u16 handler}).
; Ref: docs/player-state-machine.md [PROVEN]
; -----------------------------------------------------------------------------
player_state_machine:
        mov cl, [g_hero_anim_phase]             ; CS:4993  8A0E6B03
        mov si, 0D818h                          ; CS:4997  BE18D8
        mov al, [g_hero_state]                  ; CS:499A  A07703
        sub ah, ah                              ; CS:499D  2AE4
        cmp al, 12h                             ; CS:499F  3C12
        jz loc_49AA                             ; CS:49A1  7407
        cmp al, 13h                             ; CS:49A3  3C13
        jz loc_49AA                             ; CS:49A5  7403
        call inv_panel_retract                  ; CS:49A7  E85CD4
loc_49AA:
        cmp byte ptr [cs:smc_gate_071D], 90h    ; CS:49AA  2E803E1D0790  | SMC -> smc_gate_071D
        jnz loc_49B5                            ; CS:49B0  7503
        jmp player_sm_epilogue                  ; CS:49B2  E9E614
loc_49B5:
        cmp byte ptr [g_player_gate], 0         ; CS:49B5  803E630300
        js loc_49BF                             ; CS:49BA  7803
        jmp player_sm_epilogue                  ; CS:49BC  E9DC14
loc_49BF:
        shl ax, 1                               ; CS:49BF  D1E0
        shl ax, 1                               ; CS:49C1  D1E0
        add si, ax                              ; CS:49C3  03F0
        mov ax, [si+2]                          ; CS:49C5  8B4402
        jmp ax                                  ; CS:49C8  FFE0

pstate_26_idle:
        sub cl, cl                              ; CS:49CA  2AC9
        test byte ptr [g_input_bits], 8         ; CS:49CC  F606820308
        jz loc_49DB                             ; CS:49D1  7408
        mov byte ptr [g_hero_state], 1Ch        ; CS:49D3  C60677031C
        jmp player_sm_epilogue                  ; CS:49D8  E9C014
loc_49DB:
        test byte ptr [g_input_bits], 4         ; CS:49DB  F606820304
        jz loc_49EA                             ; CS:49E0  7408
        mov byte ptr [g_hero_state], 1Bh        ; CS:49E2  C60677031B
        jmp player_sm_epilogue                  ; CS:49E7  E9B114
loc_49EA:
        test byte ptr [g_input_bits], 80h       ; CS:49EA  F606820380
        jz loc_49F9                             ; CS:49EF  7408
        push cx                                 ; CS:49F1  51
        call obj_lever_interact                 ; CS:49F2  E850C6
        pop cx                                  ; CS:49F5  59
        jmp player_sm_epilogue                  ; CS:49F6  E9A214
loc_49F9:
        mov byte ptr [346h], 0                  ; CS:49F9  C606460300
        test byte ptr [g_input_bits], 1         ; CS:49FE  F606820301
        jnz loc_4A08                            ; CS:4A03  7503
        jmp pstate_15_ladder_drop_chk           ; CS:4A05  E9C20C
loc_4A08:
        call loc_4A6D                           ; CS:4A08  E86200
        cmp byte ptr [g_tele_pending], 0        ; CS:4A0B  803E700300
        jz loc_4A15                             ; CS:4A10  7403
        jmp player_sm_epilogue                  ; CS:4A12  E98614
loc_4A15:
        call player_planeb_cursor               ; CS:4A15  E852FF
        mov ax, [g_hero_x]                      ; CS:4A18  A17A01
        and ax, 1Fh                             ; CS:4A1B  251F00
        cmp ax, 10h                             ; CS:4A1E  3D1000
        jl loc_4A5E                             ; CS:4A21  7C3B
        cmp byte ptr [si+1], 2                  ; CS:4A23  807C0102
        jz loc_4A2C                             ; CS:4A27  7403
        jmp player_sm_epilogue                  ; CS:4A29  E96F14
loc_4A2C:
        cmp byte ptr [si+81h], 2                ; CS:4A2C  80BC810002
        jz loc_4A36                             ; CS:4A31  7403
        jmp player_sm_epilogue                  ; CS:4A33  E96514
loc_4A36:
        add word ptr [g_hero_x], 20h            ; CS:4A36  83067A0120
loc_4A3B:
        and word ptr [g_hero_x], 0FFE0h         ; CS:4A3B  83267A01E0
        mov byte ptr [g_hero_state], 0Eh        ; CS:4A40  C60677030E
        mov cl, 1Ah                             ; CS:4A45  B11A
        mov byte ptr [347h], 0                  ; CS:4A47  C606470300
        mov byte ptr [348h], 0                  ; CS:4A4C  C606480300
        mov byte ptr [353h], 0                  ; CS:4A51  C606530300
        mov byte ptr [378h], 0                  ; CS:4A56  C606780300
        jmp player_sm_epilogue                  ; CS:4A5B  E93D14
loc_4A5E:
        cmp byte ptr [si], 2                    ; CS:4A5E  803C02
        jz loc_4A3B                             ; CS:4A61  74D8
        cmp byte ptr [si+80h], 2                ; CS:4A63  80BC800002
        jz loc_4A3B                             ; CS:4A68  74D1
        jmp player_sm_epilogue                  ; CS:4A6A  E92E14
loc_4A6D:
        mov si, 8F68h                           ; CS:4A6D  BE688F
        push cx                                 ; CS:4A70  51
        mov cx, 14h                             ; CS:4A71  B91400
loc_4A74:
        cmp word ptr [si+4], 0                  ; CS:4A74  837C0400
        js loc_4AC5                             ; CS:4A78  784B
        jz loc_4AC5                             ; CS:4A7A  7449
        mov ax, [si]                            ; CS:4A7C  8B04
        mov bx, [g_hero_x]                      ; CS:4A7E  8B1E7A01
        sub bx, 10h                             ; CS:4A82  83EB10
        cmp ax, bx                              ; CS:4A85  3BC3
        jl loc_4AC5                             ; CS:4A87  7C3C
        add bx, 20h                             ; CS:4A89  83C320
        cmp ax, bx                              ; CS:4A8C  3BC3
        jg loc_4AC5                             ; CS:4A8E  7F35
        mov ax, [si+2]                          ; CS:4A90  8B4402
        mov bx, [g_hero_y]                      ; CS:4A93  8B1E7C01
        sub bx, 8                               ; CS:4A97  83EB08
        cmp ax, bx                              ; CS:4A9A  3BC3
        jl loc_4AC5                             ; CS:4A9C  7C27
        add bx, 10h                             ; CS:4A9E  83C310
        cmp ax, bx                              ; CS:4AA1  3BC3
        jg loc_4AC5                             ; CS:4AA3  7F20
        mov byte ptr [g_tele_pending], 1        ; CS:4AA5  C606700301
        mov ax, [si+4]                          ; CS:4AAA  8B4404
        mov [g_tele_kind], al                   ; CS:4AAD  A2A803
        mov cx, [si+6]                          ; CS:4AB0  8B4C06
        mov [g_tele_arg], cx                    ; CS:4AB3  890E2E02
        cmp al, 1                               ; CS:4AB7  3C01
        jnz loc_4AC3                            ; CS:4AB9  7508
        push ax                                 ; CS:4ABB  50
        mov ax, 193Ah                           ; CS:4ABC  B83A19
        call snd_play_sfx_thunk                 ; CS:4ABF  E808D8
        pop ax                                  ; CS:4AC2  58
loc_4AC3:
        pop cx                                  ; CS:4AC3  59
        ret                                     ; CS:4AC4  C3
loc_4AC5:
        add si, 8                               ; CS:4AC5  83C608
        loop loc_4A74                           ; CS:4AC8  E2AA
        pop cx                                  ; CS:4ACA  59
        ret                                     ; CS:4ACB  C3

pstate_27_stub_walk_l:
        mov cl, 2                               ; CS:4ACC  B102
        mov byte ptr [g_hero_state], 0          ; CS:4ACE  C606770300
        jmp player_sm_epilogue                  ; CS:4AD3  E9C513

pstate_28_stub_walk_r:
        mov cl, 2                               ; CS:4AD6  B102
        mov byte ptr [g_hero_state], 1          ; CS:4AD8  C606770301
        jmp player_sm_epilogue                  ; CS:4ADD  E9BB13

pstate_18_crouch_r:
        test byte ptr [g_input_bits], 2         ; CS:4AE0  F606820302
        jnz loc_4B11                            ; CS:4AE5  752A
        mov si, 17Eh                            ; CS:4AE7  BE7E01
        mov bl, [g_inv_sel_shown]               ; CS:4AEA  8A1E6603
        shl bl, 1                               ; CS:4AEE  D0E3
        sub bh, bh                              ; CS:4AF0  2AFF
        add si, bx                              ; CS:4AF2  03F3
        cmp word ptr [si], 0                    ; CS:4AF4  833C00
        js loc_4B00                             ; CS:4AF7  7807
        push cx                                 ; CS:4AF9  51
        push si                                 ; CS:4AFA  56
        call crouch_drop_item                   ; CS:4AFB  E8A316
        pop si                                  ; CS:4AFE  5E
        pop cx                                  ; CS:4AFF  59
loc_4B00:
        dec cl                                  ; CS:4B00  FEC9
        js loc_4B07                             ; CS:4B02  7803
        jmp player_sm_epilogue                  ; CS:4B04  E99413
loc_4B07:
        mov cl, 2                               ; CS:4B07  B102
        mov byte ptr [g_hero_state], 1          ; CS:4B09  C606770301
        jmp player_sm_epilogue                  ; CS:4B0E  E98A13
loc_4B11:
        mov cl, 1                               ; CS:4B11  B101
        cmp byte ptr [g_crouch_scanned], 0      ; CS:4B13  803E540300
        jnz loc_4B1D                            ; CS:4B18  7503
        jmp crouch_key_scan                     ; CS:4B1A  E94C15
loc_4B1D:
        cmp byte ptr [g_crouch_no_key], 0       ; CS:4B1D  803E550300
        jnz loc_4B27                            ; CS:4B22  7503
        jmp crouch_fire_tap                     ; CS:4B24  E90D16
loc_4B27:
        test byte ptr [g_input_bits], 80h       ; CS:4B27  F606820380
        jz loc_4B31                             ; CS:4B2C  7403
        jmp crouch_fire_arm                     ; CS:4B2E  E9FE15
loc_4B31:
        mov si, 17Eh                            ; CS:4B31  BE7E01
        mov bl, [g_inv_sel_shown]               ; CS:4B34  8A1E6603
        shl bl, 1                               ; CS:4B38  D0E3
        sub bh, bh                              ; CS:4B3A  2AFF
        add si, bx                              ; CS:4B3C  03F3
        cmp word ptr [si], 0                    ; CS:4B3E  833C00
        js loc_4B48                             ; CS:4B41  7805
        push cx                                 ; CS:4B43  51
        call crouch_drop_item                   ; CS:4B44  E85A16
        pop cx                                  ; CS:4B47  59
loc_4B48:
        cmp byte ptr [g_crouch_scanned], 0      ; CS:4B48  803E540300
        jnz loc_4B52                            ; CS:4B4D  7503
        jmp crouch_key_scan                     ; CS:4B4F  E91715
loc_4B52:
        jmp player_sm_epilogue                  ; CS:4B52  E94613

pstate_19_crouch_l:
        test byte ptr [g_input_bits], 2         ; CS:4B55  F606820302
        jnz loc_4B86                            ; CS:4B5A  752A
        mov si, 17Eh                            ; CS:4B5C  BE7E01
        mov bl, [g_inv_sel_shown]               ; CS:4B5F  8A1E6603
        shl bl, 1                               ; CS:4B63  D0E3
        sub bh, bh                              ; CS:4B65  2AFF
        add si, bx                              ; CS:4B67  03F3
        cmp word ptr [si], 0                    ; CS:4B69  833C00
        js loc_4B75                             ; CS:4B6C  7807
        push cx                                 ; CS:4B6E  51
        push si                                 ; CS:4B6F  56
        call crouch_drop_item                   ; CS:4B70  E82E16
        pop si                                  ; CS:4B73  5E
        pop cx                                  ; CS:4B74  59
loc_4B75:
        dec cl                                  ; CS:4B75  FEC9
        js loc_4B7C                             ; CS:4B77  7803
        jmp player_sm_epilogue                  ; CS:4B79  E91F13
loc_4B7C:
        mov cl, 2                               ; CS:4B7C  B102
        mov byte ptr [g_hero_state], 0          ; CS:4B7E  C606770300
        jmp player_sm_epilogue                  ; CS:4B83  E91513
loc_4B86:
        mov cl, 1                               ; CS:4B86  B101
        cmp byte ptr [g_crouch_scanned], 0      ; CS:4B88  803E540300
        jnz loc_4B92                            ; CS:4B8D  7503
        jmp crouch_key_scan                     ; CS:4B8F  E9D714
loc_4B92:
        cmp byte ptr [g_crouch_no_key], 0       ; CS:4B92  803E550300
        jnz loc_4B9C                            ; CS:4B97  7503
        jmp crouch_fire_tap                     ; CS:4B99  E99815
loc_4B9C:
        test byte ptr [g_input_bits], 80h       ; CS:4B9C  F606820380
        jz loc_4BA6                             ; CS:4BA1  7403
        jmp crouch_fire_arm                     ; CS:4BA3  E98915
loc_4BA6:
        mov si, 17Eh                            ; CS:4BA6  BE7E01
        mov bl, [g_inv_sel_shown]               ; CS:4BA9  8A1E6603
        shl bl, 1                               ; CS:4BAD  D0E3
        sub bh, bh                              ; CS:4BAF  2AFF
        add si, bx                              ; CS:4BB1  03F3
        cmp word ptr [si], 0                    ; CS:4BB3  833C00
        js loc_4BBD                             ; CS:4BB6  7805
        push cx                                 ; CS:4BB8  51
        call crouch_drop_item                   ; CS:4BB9  E8E515
        pop cx                                  ; CS:4BBC  59
loc_4BBD:
        cmp byte ptr [g_crouch_scanned], 0      ; CS:4BBD  803E540300
        jnz loc_4BC7                            ; CS:4BC2  7503
        jmp crouch_key_scan                     ; CS:4BC4  E9A214
loc_4BC7:
        jmp player_sm_epilogue                  ; CS:4BC7  E9D112

pstate_11_fall_l:
        add word ptr [g_hero_y], 4              ; CS:4BCA  83067C0104
        call player_fall_accel                  ; CS:4BCF  E8DEFC
        mov ax, [g_fall_vel]                    ; CS:4BD2  A1B201
        add [g_hero_y], ax                      ; CS:4BD5  01067C01
        inc word ptr [g_fall_damage_acc]        ; CS:4BD9  FF067601
        call loc_4CCB                           ; CS:4BDD  E8EB00
        call player_planeb_cursor               ; CS:4BE0  E887FD
        call player_air_control                 ; CS:4BE3  E8EEFC
        call player_planeb_cursor               ; CS:4BE6  E881FD
        xor cl, cl                              ; CS:4BE9  32C9
        cmp byte ptr [si+180h], 1               ; CS:4BEB  80BC800101
        jz loc_4C28                             ; CS:4BF0  7436
        mov ax, [g_hero_x]                      ; CS:4BF2  A17A01
        and ax, 1Ch                             ; CS:4BF5  251C00
        cmp ax, 8                               ; CS:4BF8  3D0800
        jl loc_4C04                             ; CS:4BFB  7C07
        cmp byte ptr [si+181h], 1               ; CS:4BFD  80BC810101
        jz loc_4C28                             ; CS:4C02  7424
loc_4C04:
        test byte ptr [g_input_bits], 80h       ; CS:4C04  F606820380
        jnz loc_4C0E                            ; CS:4C09  7503
        jmp player_sm_epilogue                  ; CS:4C0B  E98D12
loc_4C0E:
        call player_fire_weapon_r               ; CS:4C0E  E8B949
        cmp ax, 0                               ; CS:4C11  3D0000
        jz loc_4C19                             ; CS:4C14  7403
        jmp player_sm_epilogue                  ; CS:4C16  E98212
loc_4C19:
        mov byte ptr [g_hero_state], 17h        ; CS:4C19  C606770317
        mov cl, 1                               ; CS:4C1E  B101
        mov byte ptr [356h], 1                  ; CS:4C20  C606560301
        jmp player_sm_epilogue                  ; CS:4C25  E97312
loc_4C28:
        mov byte ptr [g_hero_state], 11h        ; CS:4C28  C606770311
        mov byte ptr [357h], 0                  ; CS:4C2D  C606570300
        xor cl, cl                              ; CS:4C32  32C9
        and word ptr [g_hero_y], 0FFF0h         ; CS:4C34  83267C01F0
        mov ax, [g_fall_damage_acc]             ; CS:4C39  A17601
        sub ax, 14h                             ; CS:4C3C  2D1400
        jng loc_4C4E                            ; CS:4C3F  7E0D
        cmp word ptr [g_sfx_loop_timer], 0      ; CS:4C41  833E720100
        jnz loc_4C4E                            ; CS:4C46  7506
        shr ax, 1                               ; CS:4C48  D1E8
        sub [g_hero_hp], ax                     ; CS:4C4A  29069201
loc_4C4E:
        call loc_4C54                           ; CS:4C4E  E80300
        jmp player_sm_epilogue                  ; CS:4C51  E94712
loc_4C54:
        push ax                                 ; CS:4C54  50
        mov ax, 318h                            ; CS:4C55  B81803
        call snd_play_sfx_thunk                 ; CS:4C58  E86FD6
        pop ax                                  ; CS:4C5B  58
        ret                                     ; CS:4C5C  C3

pstate_10_fall_ladder:
        add word ptr [g_hero_y], 4              ; CS:4C5D  83067C0104
        call player_fall_accel                  ; CS:4C62  E84BFC
        mov ax, [g_fall_vel]                    ; CS:4C65  A1B201
        add [g_hero_y], ax                      ; CS:4C68  01067C01
        inc word ptr [g_fall_damage_acc]        ; CS:4C6C  FF067601
        call loc_4CCB                           ; CS:4C70  E85800
        call player_planeb_cursor               ; CS:4C73  E8F4FC
        call player_air_control                 ; CS:4C76  E85BFC
        call player_planeb_cursor               ; CS:4C79  E8EEFC
        cmp byte ptr [si+180h], 1               ; CS:4C7C  80BC800101
        jz loc_4C9B                             ; CS:4C81  7418
        mov ax, [g_hero_x]                      ; CS:4C83  A17A01
        and ax, 1Fh                             ; CS:4C86  251F00
        cmp ax, 8                               ; CS:4C89  3D0800
        jnl loc_4C91                            ; CS:4C8C  7D03
        jmp player_sm_epilogue                  ; CS:4C8E  E90A12
loc_4C91:
        cmp byte ptr [si+181h], 1               ; CS:4C91  80BC810101
        jz loc_4C9B                             ; CS:4C96  7403
        jmp player_sm_epilogue                  ; CS:4C98  E90012
loc_4C9B:
        mov byte ptr [g_hero_state], 11h        ; CS:4C9B  C606770311
        cmp byte ptr [378h], 0                  ; CS:4CA0  803E780300
        js loc_4CAB                             ; CS:4CA5  7804
        dec byte ptr [g_hero_state]             ; CS:4CA7  FE0E7703
loc_4CAB:
        and word ptr [g_hero_y], 0FFF0h         ; CS:4CAB  83267C01F0
        mov ax, [g_fall_damage_acc]             ; CS:4CB0  A17601
        sub ax, 14h                             ; CS:4CB3  2D1400
        jng loc_4CC5                            ; CS:4CB6  7E0D
        cmp word ptr [g_sfx_loop_timer], 0      ; CS:4CB8  833E720100
        jnz loc_4CC5                            ; CS:4CBD  7506
        shr ax, 1                               ; CS:4CBF  D1E8
        sub [g_hero_hp], ax                     ; CS:4CC1  29069201
loc_4CC5:
        call loc_4C54                           ; CS:4CC5  E88CFF
        jmp player_sm_epilogue                  ; CS:4CC8  E9D011
loc_4CCB:
        ret                                     ; CS:4CCB  C3

pstate_12_fall_r:
        add word ptr [g_hero_y], 4              ; CS:4CCC  83067C0104
        call player_fall_accel                  ; CS:4CD1  E8DCFB
        mov ax, [g_fall_vel]                    ; CS:4CD4  A1B201
        add [g_hero_y], ax                      ; CS:4CD7  01067C01
        inc word ptr [g_fall_damage_acc]        ; CS:4CDB  FF067601
        call loc_4CCB                           ; CS:4CDF  E8E9FF
        call player_planeb_cursor               ; CS:4CE2  E885FC
        call player_air_control                 ; CS:4CE5  E8ECFB
        call player_planeb_cursor               ; CS:4CE8  E87FFC
        xor cl, cl                              ; CS:4CEB  32C9
        cmp byte ptr [si+180h], 1               ; CS:4CED  80BC800101
        jz loc_4D2A                             ; CS:4CF2  7436
        mov ax, [g_hero_x]                      ; CS:4CF4  A17A01
        and ax, 1Ch                             ; CS:4CF7  251C00
        cmp ax, 8                               ; CS:4CFA  3D0800
        jl loc_4D06                             ; CS:4CFD  7C07
        cmp byte ptr [si+181h], 1               ; CS:4CFF  80BC810101
        jz loc_4D2A                             ; CS:4D04  7424
loc_4D06:
        test byte ptr [g_input_bits], 80h       ; CS:4D06  F606820380
        jnz loc_4D10                            ; CS:4D0B  7503
        jmp player_sm_epilogue                  ; CS:4D0D  E98B11
loc_4D10:
        call player_fire_weapon_r               ; CS:4D10  E8B748
        cmp ax, 0                               ; CS:4D13  3D0000
        jz loc_4D1B                             ; CS:4D16  7403
        jmp player_sm_epilogue                  ; CS:4D18  E98011
loc_4D1B:
        mov byte ptr [g_hero_state], 16h        ; CS:4D1B  C606770316
        mov cl, 1                               ; CS:4D20  B101
        mov byte ptr [356h], 1                  ; CS:4D22  C606560301
        jmp player_sm_epilogue                  ; CS:4D27  E97111
loc_4D2A:
        mov byte ptr [g_hero_state], 10h        ; CS:4D2A  C606770310
        mov byte ptr [357h], 0                  ; CS:4D2F  C606570300
        xor cl, cl                              ; CS:4D34  32C9
        call loc_4C54                           ; CS:4D36  E81BFF
        and word ptr [g_hero_y], 0FFF0h         ; CS:4D39  83267C01F0
        mov ax, [g_fall_damage_acc]             ; CS:4D3E  A17601
        sub ax, 14h                             ; CS:4D41  2D1400
        jng loc_4D53                            ; CS:4D44  7E0D
        cmp word ptr [g_sfx_loop_timer], 0      ; CS:4D46  833E720100
        jnz loc_4D53                            ; CS:4D4B  7506
        shr ax, 1                               ; CS:4D4D  D1E8
        sub [g_hero_hp], ax                     ; CS:4D4F  29069201
loc_4D53:
        call loc_4C54                           ; CS:4D53  E8FEFE
        jmp player_sm_epilogue                  ; CS:4D56  E94211

pstate_23_fall_l_fire:
        cmp byte ptr [356h], 0                  ; CS:4D59  803E560300
        jz loc_4D69                             ; CS:4D5E  7409
        dec cl                                  ; CS:4D60  FEC9
        mov byte ptr [356h], 0                  ; CS:4D62  C606560300
        jmp short loc_4D6B                      ; CS:4D67  EB02
loc_4D69:
        inc cl                                  ; CS:4D69  FEC1
loc_4D6B:
        add word ptr [g_hero_y], 4              ; CS:4D6B  83067C0104
        call player_fall_accel                  ; CS:4D70  E83DFB
        mov ax, [g_fall_vel]                    ; CS:4D73  A1B201
        add [g_hero_y], ax                      ; CS:4D76  01067C01
        inc word ptr [g_fall_damage_acc]        ; CS:4D7A  FF067601
        call loc_4CCB                           ; CS:4D7E  E84AFF
        call player_planeb_cursor               ; CS:4D81  E8E6FB
        call player_air_control                 ; CS:4D84  E84DFB
        cmp byte ptr [si+180h], 1               ; CS:4D87  80BC800101
        jnz loc_4D91                            ; CS:4D8C  7503
        jmp loc_4C28                            ; CS:4D8E  E997FE
loc_4D91:
        mov ax, [g_hero_x]                      ; CS:4D91  A17A01
        and ax, 1Fh                             ; CS:4D94  251F00
        cmp ax, 8                               ; CS:4D97  3D0800
        jl loc_4DA6                             ; CS:4D9A  7C0A
        cmp byte ptr [si+181h], 1               ; CS:4D9C  80BC810101
        jnz loc_4DA6                            ; CS:4DA1  7503
        jmp loc_4C28                            ; CS:4DA3  E982FE
loc_4DA6:
        cmp cl, 3                               ; CS:4DA6  80F903
        jz loc_4DB9                             ; CS:4DA9  740E
        cmp cl, 1                               ; CS:4DAB  80F901
        jz loc_4DB3                             ; CS:4DAE  7403
        jmp player_sm_epilogue                  ; CS:4DB0  E9E810
loc_4DB3:
        call player_fire_weapon_up              ; CS:4DB3  E8184A
        jmp player_sm_epilogue                  ; CS:4DB6  E9E210
loc_4DB9:
        mov byte ptr [g_hero_state], 0Bh        ; CS:4DB9  C60677030B
        xor cl, cl                              ; CS:4DBE  32C9
        jmp player_sm_epilogue                  ; CS:4DC0  E9D810

pstate_22_fall_r_fire:
        cmp byte ptr [356h], 0                  ; CS:4DC3  803E560300
        jz loc_4DD3                             ; CS:4DC8  7409
        dec cl                                  ; CS:4DCA  FEC9
        mov byte ptr [356h], 0                  ; CS:4DCC  C606560300
        jmp short loc_4DD5                      ; CS:4DD1  EB02
loc_4DD3:
        inc cl                                  ; CS:4DD3  FEC1
loc_4DD5:
        add word ptr [g_hero_y], 4              ; CS:4DD5  83067C0104
        call player_fall_accel                  ; CS:4DDA  E8D3FA
        mov ax, [g_fall_vel]                    ; CS:4DDD  A1B201
        add [g_hero_y], ax                      ; CS:4DE0  01067C01
        inc word ptr [g_fall_damage_acc]        ; CS:4DE4  FF067601
        call loc_4CCB                           ; CS:4DE8  E8E0FE
        call player_planeb_cursor               ; CS:4DEB  E87CFB
        call player_air_control                 ; CS:4DEE  E8E3FA
        cmp byte ptr [si+180h], 1               ; CS:4DF1  80BC800101
        jnz loc_4DFB                            ; CS:4DF6  7503
        jmp loc_4D2A                            ; CS:4DF8  E92FFF
loc_4DFB:
        mov ax, [g_hero_x]                      ; CS:4DFB  A17A01
        and ax, 1Fh                             ; CS:4DFE  251F00
        cmp ax, 8                               ; CS:4E01  3D0800
        jl loc_4E10                             ; CS:4E04  7C0A
        cmp byte ptr [si+181h], 1               ; CS:4E06  80BC810101
        jnz loc_4E10                            ; CS:4E0B  7503
        jmp loc_4D2A                            ; CS:4E0D  E91AFF
loc_4E10:
        cmp cl, 3                               ; CS:4E10  80F903
        jz loc_4E23                             ; CS:4E13  740E
        cmp cl, 1                               ; CS:4E15  80F901
        jz loc_4E1D                             ; CS:4E18  7403
        jmp player_sm_epilogue                  ; CS:4E1A  E97E10
loc_4E1D:
        call player_fire_weapon_l               ; CS:4E1D  E81449
        jmp player_sm_epilogue                  ; CS:4E20  E97810
loc_4E23:
        mov byte ptr [g_hero_state], 0Ch        ; CS:4E23  C60677030C
        xor cl, cl                              ; CS:4E28  32C9
        jmp player_sm_epilogue                  ; CS:4E2A  E96E10
loc_4E2D:
        call player_planeb_cursor               ; CS:4E2D  E83AFB
        xor ch, ch                              ; CS:4E30  32ED
        cmp byte ptr [si+180h], 1               ; CS:4E32  80BC800101
        jz loc_4E4B                             ; CS:4E37  7412
        mov ax, [g_hero_x]                      ; CS:4E39  A17A01
        and ax, 1Fh                             ; CS:4E3C  251F00
        cmp ax, 8                               ; CS:4E3F  3D0800
        jl loc_4E4D                             ; CS:4E42  7C09
        cmp byte ptr [si+181h], 1               ; CS:4E44  80BC810101
        jnz loc_4E4D                            ; CS:4E49  7502
loc_4E4B:
        inc ch                                  ; CS:4E4B  FEC5
loc_4E4D:
        ret                                     ; CS:4E4D  C3
loc_4E4E:
        call player_planeb_cursor               ; CS:4E4E  E819FB
        xor ch, ch                              ; CS:4E51  32ED
        cmp byte ptr [si], 1                    ; CS:4E53  803C01
        jz loc_4E69                             ; CS:4E56  7411
        mov ax, [g_hero_x]                      ; CS:4E58  A17A01
        and ax, 1Fh                             ; CS:4E5B  251F00
        cmp ax, 8                               ; CS:4E5E  3D0800
        jl loc_4E6B                             ; CS:4E61  7C08
        cmp byte ptr [si+1], 1                  ; CS:4E63  807C0101
        jnz loc_4E6B                            ; CS:4E67  7502
loc_4E69:
        inc ch                                  ; CS:4E69  FEC5
loc_4E6B:
        ret                                     ; CS:4E6B  C3

pstate_08_jump_l:
        cmp cl, 0Dh                             ; CS:4E6C  80F90D
        jnz loc_4E7C                            ; CS:4E6F  750B
        cmp byte ptr [g_jump_arc_cursor], 4     ; CS:4E71  803E580304
        jl loc_4E94                             ; CS:4E76  7C1C
        mov cl, 7                               ; CS:4E78  B107
        jmp short loc_4E94                      ; CS:4E7A  EB18
loc_4E7C:
        cmp cl, 6                               ; CS:4E7C  80F906
        jz loc_4E94                             ; CS:4E7F  7413
        cmp cl, 0                               ; CS:4E81  80F900
        jnz loc_4E92                            ; CS:4E84  750C
        cmp byte ptr [g_jump_arc_cursor], 4     ; CS:4E86  803E580304
        jl loc_4E94                             ; CS:4E8B  7C07
        add cl, 5                               ; CS:4E8D  80C105
        jmp short loc_4E94                      ; CS:4E90  EB02
loc_4E92:
        mov cl, 6                               ; CS:4E92  B106
loc_4E94:
        call player_planeb_cursor               ; CS:4E94  E8D3FA
        mov ax, [g_hero_x]                      ; CS:4E97  A17A01
        and ax, 1Fh                             ; CS:4E9A  251F00
        jnz loc_4EB2                            ; CS:4E9D  7513
        cmp byte ptr [si-1], 1                  ; CS:4E9F  807CFF01
        jz loc_4EBE                             ; CS:4EA3  7419
        cmp byte ptr [si+7Fh], 1                ; CS:4EA5  807C7F01
        jz loc_4EBE                             ; CS:4EA9  7413
        cmp byte ptr [si+0FFh], 1               ; CS:4EAB  80BCFF0001
        jz loc_4EBE                             ; CS:4EB0  740C
loc_4EB2:
        cmp byte ptr [g_jump_arc_cursor], 4     ; CS:4EB2  803E580304
        jl loc_4EBE                             ; CS:4EB7  7C05
        sub word ptr [g_hero_x], 4              ; CS:4EB9  832E7A0104
loc_4EBE:
        test byte ptr [g_input_bits], 1         ; CS:4EBE  F606820301
        jz loc_4F00                             ; CS:4EC3  743B
        mov ax, [g_hero_x]                      ; CS:4EC5  A17A01
        cmp ax, [1B4h]                          ; CS:4EC8  3B06B401
        jz loc_4F00                             ; CS:4ECC  7432
        and ax, 1Fh                             ; CS:4ECE  251F00
        jnz loc_4F00                            ; CS:4ED1  752D
        cmp byte ptr [si], 2                    ; CS:4ED3  803C02
        jnz loc_4F00                            ; CS:4ED6  7528
        and word ptr [g_hero_x], 0FFE0h         ; CS:4ED8  83267A01E0
        and word ptr [g_hero_y], 0FFF8h         ; CS:4EDD  83267C01F8
        mov byte ptr [378h], 0                  ; CS:4EE2  C606780300
        mov byte ptr [g_hero_state], 0Eh        ; CS:4EE7  C60677030E
        mov cl, 2                               ; CS:4EEC  B102
        mov byte ptr [347h], 0                  ; CS:4EEE  C606470300
        mov byte ptr [348h], 0                  ; CS:4EF3  C606480300
        mov byte ptr [353h], 0                  ; CS:4EF8  C606530300
        jmp player_sm_epilogue                  ; CS:4EFD  E99B0F
loc_4F00:
        test byte ptr [g_input_bits], 2         ; CS:4F00  F606820302
        jz loc_4F49                             ; CS:4F05  7442
        mov ax, [g_hero_x]                      ; CS:4F07  A17A01
        cmp ax, [1B4h]                          ; CS:4F0A  3B06B401
        jz loc_4F49                             ; CS:4F0E  7439
        and ax, 1Fh                             ; CS:4F10  251F00
        jnz loc_4F49                            ; CS:4F13  7534
        cmp byte ptr [si], 2                    ; CS:4F15  803C02
        jz loc_4F21                             ; CS:4F18  7407
        cmp byte ptr [si+80h], 2                ; CS:4F1A  80BC800002
        jnz loc_4F49                            ; CS:4F1F  7528
loc_4F21:
        and word ptr [g_hero_x], 0FFE0h         ; CS:4F21  83267A01E0
        and word ptr [g_hero_y], 0FFF8h         ; CS:4F26  83267C01F8
        mov byte ptr [378h], 0                  ; CS:4F2B  C606780300
        mov byte ptr [g_hero_state], 0Dh        ; CS:4F30  C60677030D
        mov cl, 2                               ; CS:4F35  B102
        mov byte ptr [347h], 0                  ; CS:4F37  C606470300
        mov byte ptr [348h], 0                  ; CS:4F3C  C606480300
        mov byte ptr [353h], 0                  ; CS:4F41  C606530300
        jmp player_sm_epilogue                  ; CS:4F46  E9520F
loc_4F49:
        cmp byte ptr [g_jump_arc_cursor], 16h   ; CS:4F49  803E580316
        jl loc_4F6F                             ; CS:4F4E  7C1F
        call loc_4E2D                           ; CS:4F50  E8DAFE
        cmp ch, 0                               ; CS:4F53  80FD00
        jz loc_4F6F                             ; CS:4F56  7417
loc_4F58:
        mov byte ptr [g_hero_state], 11h        ; CS:4F58  C606770311
        and word ptr [g_hero_y], 0FFF0h         ; CS:4F5D  83267C01F0
        xor cl, cl                              ; CS:4F62  32C9
        mov byte ptr [357h], 0                  ; CS:4F64  C606570300
        call loc_4C54                           ; CS:4F69  E8E8FC
        jmp player_sm_epilogue                  ; CS:4F6C  E92C0F
loc_4F6F:
        mov di, 0D922h                          ; CS:4F6F  BF22D9
        mov bl, [g_jump_arc_cursor]             ; CS:4F72  8A1E5803
        xor bh, bh                              ; CS:4F76  32FF
        mov ax, [bx+di]                         ; CS:4F78  8B01
        sub [g_hero_y], ax                      ; CS:4F7A  29067C01
        cmp word ptr [174h], 0                  ; CS:4F7E  833E740100
        jz loc_4F89                             ; CS:4F83  7404
        sub [g_hero_y], ax                      ; CS:4F85  29067C01
loc_4F89:
        call loc_4E4E                           ; CS:4F89  E8C2FE
        cmp ch, 0                               ; CS:4F8C  80FD00
        jz loc_4FB6                             ; CS:4F8F  7425
        and word ptr [g_hero_y], 0FFF0h         ; CS:4F91  83267C01F0
        add word ptr [g_hero_y], 10h            ; CS:4F96  83067C0110
        mov byte ptr [g_hero_state], 0Bh        ; CS:4F9B  C60677030B
        mov word ptr [g_fall_damage_acc], 0     ; CS:4FA0  C70676010000
        mov byte ptr [g_air_ctrl_steps], 0      ; CS:4FA6  C606450300
        mov word ptr [g_fall_vel], 0            ; CS:4FAB  C706B2010000
        xor cl, cl                              ; CS:4FB1  32C9
        jmp player_sm_epilogue                  ; CS:4FB3  E9E50E
loc_4FB6:
        cmp byte ptr [g_jump_arc_cursor], 12h   ; CS:4FB6  803E580312
        jl loc_4FC5                             ; CS:4FBB  7C08
        call loc_4E2D                           ; CS:4FBD  E86DFE
        cmp ch, 0                               ; CS:4FC0  80FD00
        jnz loc_4F58                            ; CS:4FC3  7593
loc_4FC5:
        cmp byte ptr [g_jump_arc_cursor], 4     ; CS:4FC5  803E580304
        jl loc_4FF6                             ; CS:4FCA  7C2A
        test byte ptr [g_input_bits], 80h       ; CS:4FCC  F606820380
        jz loc_4FF6                             ; CS:4FD1  7423
        call player_fire_weapon_r               ; CS:4FD3  E8F445
        cmp ax, 0                               ; CS:4FD6  3D0000
        jnz loc_4FF6                            ; CS:4FD9  751B
        cmp byte ptr [g_jump_arc_cursor], 2Ch   ; CS:4FDB  803E58032C
        jnl loc_4FF6                            ; CS:4FE0  7D14
        mov byte ptr [g_hero_state], 15h        ; CS:4FE2  C606770315
        mov cl, 1                               ; CS:4FE7  B101
        mov byte ptr [356h], 1                  ; CS:4FE9  C606560301
        add byte ptr [g_jump_arc_cursor], 2     ; CS:4FEE  8006580302
        jmp player_sm_epilogue                  ; CS:4FF3  E9A50E
loc_4FF6:
        add byte ptr [g_jump_arc_cursor], 2     ; CS:4FF6  8006580302
        cmp byte ptr [g_jump_arc_cursor], 2Eh   ; CS:4FFB  803E58032E
        jnl loc_5005                            ; CS:5000  7D03
        jmp player_sm_epilogue                  ; CS:5002  E9960E
loc_5005:
        mov byte ptr [g_hero_state], 0Bh        ; CS:5005  C60677030B
        xor cl, cl                              ; CS:500A  32C9
        mov byte ptr [g_air_ctrl_steps], 0      ; CS:500C  C606450300
        mov word ptr [g_fall_damage_acc], 0     ; CS:5011  C70676010000
        mov word ptr [g_fall_vel], 0            ; CS:5017  C706B2010000
        jmp player_sm_epilogue                  ; CS:501D  E97B0E

pstate_17_land_l:
        cmp byte ptr [357h], 0                  ; CS:5020  803E570300
        jnz loc_502E                            ; CS:5025  7507
        inc byte ptr [357h]                     ; CS:5027  FE065703
        jmp player_sm_epilogue                  ; CS:502B  E96D0E
loc_502E:
        sub word ptr [g_fall_damage_acc], 4     ; CS:502E  832E760104
        js loc_5038                             ; CS:5033  7803
        jmp player_sm_epilogue                  ; CS:5035  E9630E
loc_5038:
        mov cl, 2                               ; CS:5038  B102
        mov byte ptr [g_hero_state], 0          ; CS:503A  C606770300
        jmp player_sm_epilogue                  ; CS:503F  E9590E

pstate_16_land_r:
        cmp byte ptr [357h], 0                  ; CS:5042  803E570300
        jnz loc_5050                            ; CS:5047  7507
        inc byte ptr [357h]                     ; CS:5049  FE065703
        jmp player_sm_epilogue                  ; CS:504D  E94B0E
loc_5050:
        sub word ptr [g_fall_damage_acc], 4     ; CS:5050  832E760104
        js loc_505A                             ; CS:5055  7803
        jmp player_sm_epilogue                  ; CS:5057  E9410E
loc_505A:
        mov cl, 2                               ; CS:505A  B102
        mov byte ptr [g_hero_state], 1          ; CS:505C  C606770301
        jmp player_sm_epilogue                  ; CS:5061  E9370E

pstate_09_jump_r:
        cmp cl, 0Ch                             ; CS:5064  80F90C
        jnz loc_5074                            ; CS:5067  750B
        cmp byte ptr [g_jump_arc_cursor], 4     ; CS:5069  803E580304
        jl loc_508C                             ; CS:506E  7C1C
        mov cl, 5                               ; CS:5070  B105
        jmp short loc_508C                      ; CS:5072  EB18
loc_5074:
        cmp cl, 5                               ; CS:5074  80F905
        jz loc_508C                             ; CS:5077  7413
        cmp cl, 0                               ; CS:5079  80F900
        jnz loc_508A                            ; CS:507C  750C
        cmp byte ptr [g_jump_arc_cursor], 4     ; CS:507E  803E580304
        jl loc_508C                             ; CS:5083  7C07
        add cl, 4                               ; CS:5085  80C104
        jmp short loc_508C                      ; CS:5088  EB02
loc_508A:
        mov cl, 5                               ; CS:508A  B105
loc_508C:
        call player_planeb_cursor               ; CS:508C  E8DBF8
        mov ax, [g_hero_x]                      ; CS:508F  A17A01
        and ax, 1Fh                             ; CS:5092  251F00
        cmp ax, 8                               ; CS:5095  3D0800
        jnl loc_50AE                            ; CS:5098  7D14
        cmp byte ptr [si+1], 1                  ; CS:509A  807C0101
        jz loc_50BA                             ; CS:509E  741A
        cmp byte ptr [si+81h], 1                ; CS:50A0  80BC810001
        jz loc_50BA                             ; CS:50A5  7413
        cmp byte ptr [si+101h], 1               ; CS:50A7  80BC010101
        jz loc_50BA                             ; CS:50AC  740C
loc_50AE:
        cmp byte ptr [g_jump_arc_cursor], 4     ; CS:50AE  803E580304
        jl loc_50BA                             ; CS:50B3  7C05
        add word ptr [g_hero_x], 4              ; CS:50B5  83067A0104
loc_50BA:
        call player_planeb_cursor               ; CS:50BA  E8ADF8
        test byte ptr [g_input_bits], 1         ; CS:50BD  F606820301
        jz loc_50FF                             ; CS:50C2  743B
        mov ax, [g_hero_x]                      ; CS:50C4  A17A01
        cmp ax, [1B4h]                          ; CS:50C7  3B06B401
        jz loc_50FF                             ; CS:50CB  7432
        and ax, 1Fh                             ; CS:50CD  251F00
        jnz loc_50FF                            ; CS:50D0  752D
        cmp byte ptr [si], 2                    ; CS:50D2  803C02
        jnz loc_50FF                            ; CS:50D5  7528
        and word ptr [g_hero_x], 0FFE0h         ; CS:50D7  83267A01E0
        and word ptr [g_hero_y], 0FFF8h         ; CS:50DC  83267C01F8
        mov byte ptr [378h], 0                  ; CS:50E1  C606780300
        mov byte ptr [g_hero_state], 0Eh        ; CS:50E6  C60677030E
        mov cl, 2                               ; CS:50EB  B102
        mov byte ptr [347h], 0                  ; CS:50ED  C606470300
        mov byte ptr [348h], 0                  ; CS:50F2  C606480300
        mov byte ptr [353h], 0                  ; CS:50F7  C606530300
        jmp player_sm_epilogue                  ; CS:50FC  E99C0D
loc_50FF:
        test byte ptr [g_input_bits], 2         ; CS:50FF  F606820302
        jz loc_5148                             ; CS:5104  7442
        mov ax, [g_hero_x]                      ; CS:5106  A17A01
        cmp ax, [1B4h]                          ; CS:5109  3B06B401
        jz loc_5148                             ; CS:510D  7439
        and ax, 1Fh                             ; CS:510F  251F00
        jnz loc_5148                            ; CS:5112  7534
        cmp byte ptr [si], 2                    ; CS:5114  803C02
        jz loc_5120                             ; CS:5117  7407
        cmp byte ptr [si+80h], 2                ; CS:5119  80BC800002
        jnz loc_5148                            ; CS:511E  7528
loc_5120:
        and word ptr [g_hero_x], 0FFE0h         ; CS:5120  83267A01E0
        and word ptr [g_hero_y], 0FFF8h         ; CS:5125  83267C01F8
        mov byte ptr [378h], 0                  ; CS:512A  C606780300
        mov byte ptr [g_hero_state], 0Dh        ; CS:512F  C60677030D
        mov cl, 2                               ; CS:5134  B102
        mov byte ptr [347h], 0                  ; CS:5136  C606470300
        mov byte ptr [348h], 0                  ; CS:513B  C606480300
        mov byte ptr [353h], 0                  ; CS:5140  C606530300
        jmp player_sm_epilogue                  ; CS:5145  E9530D
loc_5148:
        cmp byte ptr [g_jump_arc_cursor], 16h   ; CS:5148  803E580316
        jl loc_516E                             ; CS:514D  7C1F
        call loc_4E2D                           ; CS:514F  E8DBFC
        cmp ch, 0                               ; CS:5152  80FD00
        jz loc_516E                             ; CS:5155  7417
loc_5157:
        mov byte ptr [g_hero_state], 10h        ; CS:5157  C606770310
        and word ptr [g_hero_y], 0FFF0h         ; CS:515C  83267C01F0
        xor cl, cl                              ; CS:5161  32C9
        mov byte ptr [357h], 0                  ; CS:5163  C606570300
        call loc_4C54                           ; CS:5168  E8E9FA
        jmp player_sm_epilogue                  ; CS:516B  E92D0D
loc_516E:
        mov di, 0D922h                          ; CS:516E  BF22D9
        mov bl, [g_jump_arc_cursor]             ; CS:5171  8A1E5803
        xor bh, bh                              ; CS:5175  32FF
        mov ax, [bx+di]                         ; CS:5177  8B01
        sub [g_hero_y], ax                      ; CS:5179  29067C01
        cmp word ptr [174h], 0                  ; CS:517D  833E740100
        jz loc_5188                             ; CS:5182  7404
        sub [g_hero_y], ax                      ; CS:5184  29067C01
loc_5188:
        call loc_4E4E                           ; CS:5188  E8C3FC
        cmp ch, 0                               ; CS:518B  80FD00
        jz loc_51B5                             ; CS:518E  7425
        and word ptr [g_hero_y], 0FFF0h         ; CS:5190  83267C01F0
        add word ptr [g_hero_y], 10h            ; CS:5195  83067C0110
        mov byte ptr [g_hero_state], 0Ch        ; CS:519A  C60677030C
        mov word ptr [g_fall_damage_acc], 0     ; CS:519F  C70676010000
        mov byte ptr [g_air_ctrl_steps], 0      ; CS:51A5  C606450300
        mov word ptr [g_fall_vel], 0            ; CS:51AA  C706B2010000
        xor cl, cl                              ; CS:51B0  32C9
        jmp player_sm_epilogue                  ; CS:51B2  E9E60C
loc_51B5:
        cmp byte ptr [g_jump_arc_cursor], 16h   ; CS:51B5  803E580316
        jl loc_51C4                             ; CS:51BA  7C08
        call loc_4E2D                           ; CS:51BC  E86EFC
        cmp ch, 0                               ; CS:51BF  80FD00
        jnz loc_5157                            ; CS:51C2  7593
loc_51C4:
        cmp byte ptr [g_jump_arc_cursor], 4     ; CS:51C4  803E580304
        jl loc_51F5                             ; CS:51C9  7C2A
        test byte ptr [g_input_bits], 80h       ; CS:51CB  F606820380
        jz loc_51F5                             ; CS:51D0  7423
        call player_fire_weapon_r               ; CS:51D2  E8F543
        cmp ax, 0                               ; CS:51D5  3D0000
        jnz loc_51F5                            ; CS:51D8  751B
        cmp byte ptr [g_jump_arc_cursor], 2Ch   ; CS:51DA  803E58032C
        jnl loc_51F5                            ; CS:51DF  7D14
        mov byte ptr [g_hero_state], 14h        ; CS:51E1  C606770314
        mov cl, 1                               ; CS:51E6  B101
        mov byte ptr [356h], 1                  ; CS:51E8  C606560301
        add byte ptr [g_jump_arc_cursor], 2     ; CS:51ED  8006580302
        jmp player_sm_epilogue                  ; CS:51F2  E9A60C
loc_51F5:
        add byte ptr [g_jump_arc_cursor], 2     ; CS:51F5  8006580302
        cmp byte ptr [g_jump_arc_cursor], 2Eh   ; CS:51FA  803E58032E
        jnl loc_5204                            ; CS:51FF  7D03
        jmp player_sm_epilogue                  ; CS:5201  E9970C
loc_5204:
        mov byte ptr [g_hero_state], 0Ch        ; CS:5204  C60677030C
        xor cl, cl                              ; CS:5209  32C9
        mov byte ptr [g_air_ctrl_steps], 0      ; CS:520B  C606450300
        mov word ptr [g_fall_damage_acc], 0     ; CS:5210  C70676010000
        mov word ptr [g_fall_vel], 0            ; CS:5216  C706B2010000
        jmp player_sm_epilogue                  ; CS:521C  E97C0C

pstate_21_jump_l_fire:
        cmp byte ptr [356h], 0                  ; CS:521F  803E560300
        jz loc_522F                             ; CS:5224  7409
        dec cl                                  ; CS:5226  FEC9
        mov byte ptr [356h], 0                  ; CS:5228  C606560300
        jmp short loc_5231                      ; CS:522D  EB02
loc_522F:
        inc cl                                  ; CS:522F  FEC1
loc_5231:
        call player_planeb_cursor               ; CS:5231  E836F7
        mov ax, [g_hero_x]                      ; CS:5234  A17A01
        and ax, 1Fh                             ; CS:5237  251F00
        jnz loc_524F                            ; CS:523A  7513
        cmp byte ptr [si-1], 1                  ; CS:523C  807CFF01
        jz loc_5254                             ; CS:5240  7412
        cmp byte ptr [si+7Fh], 1                ; CS:5242  807C7F01
        jz loc_5254                             ; CS:5246  740C
        cmp byte ptr [si+0FFh], 1               ; CS:5248  80BCFF0001
        jz loc_5254                             ; CS:524D  7405
loc_524F:
        sub word ptr [g_hero_x], 4              ; CS:524F  832E7A0104
loc_5254:
        cmp byte ptr [g_jump_arc_cursor], 16h   ; CS:5254  803E580316
        jl loc_527A                             ; CS:5259  7C1F
        call loc_4E2D                           ; CS:525B  E8CFFB
        cmp ch, 0                               ; CS:525E  80FD00
        jz loc_527A                             ; CS:5261  7417
loc_5263:
        mov byte ptr [g_hero_state], 11h        ; CS:5263  C606770311
        and word ptr [g_hero_y], 0FFF0h         ; CS:5268  83267C01F0
        xor cl, cl                              ; CS:526D  32C9
        mov byte ptr [357h], 0                  ; CS:526F  C606570300
        call loc_4C54                           ; CS:5274  E8DDF9
        jmp player_sm_epilogue                  ; CS:5277  E9210C
loc_527A:
        mov di, 0D922h                          ; CS:527A  BF22D9
        mov bl, [g_jump_arc_cursor]             ; CS:527D  8A1E5803
        xor bh, bh                              ; CS:5281  32FF
        mov ax, [bx+di]                         ; CS:5283  8B01
        sub [g_hero_y], ax                      ; CS:5285  29067C01
        cmp word ptr [174h], 0                  ; CS:5289  833E740100
        jz loc_5294                             ; CS:528E  7404
        sub [g_hero_y], ax                      ; CS:5290  29067C01
loc_5294:
        call loc_4E4E                           ; CS:5294  E8B7FB
        cmp ch, 0                               ; CS:5297  80FD00
        jz loc_52C1                             ; CS:529A  7425
        and word ptr [g_hero_y], 0FFF0h         ; CS:529C  83267C01F0
        add word ptr [g_hero_y], 10h            ; CS:52A1  83067C0110
        mov byte ptr [g_hero_state], 0Bh        ; CS:52A6  C60677030B
        mov word ptr [g_fall_vel], 0            ; CS:52AB  C706B2010000
        mov byte ptr [g_air_ctrl_steps], 0      ; CS:52B1  C606450300
        mov word ptr [g_fall_damage_acc], 0     ; CS:52B6  C70676010000
        xor cl, cl                              ; CS:52BC  32C9
        jmp player_sm_epilogue                  ; CS:52BE  E9DA0B
loc_52C1:
        cmp byte ptr [g_jump_arc_cursor], 12h   ; CS:52C1  803E580312
        jl loc_52D0                             ; CS:52C6  7C08
        call loc_4E2D                           ; CS:52C8  E862FB
        cmp ch, 0                               ; CS:52CB  80FD00
        jnz loc_5263                            ; CS:52CE  7593
loc_52D0:
        cmp cl, 3                               ; CS:52D0  80F903
        jl loc_5306                             ; CS:52D3  7C31
        mov cl, 6                               ; CS:52D5  B106
        mov byte ptr [g_hero_state], 8          ; CS:52D7  C606770308
        add byte ptr [g_jump_arc_cursor], 2     ; CS:52DC  8006580302
        cmp byte ptr [g_jump_arc_cursor], 2Eh   ; CS:52E1  803E58032E
        jnl loc_52EB                            ; CS:52E6  7D03
        jmp player_sm_epilogue                  ; CS:52E8  E9B00B
loc_52EB:
        mov byte ptr [g_hero_state], 0Bh        ; CS:52EB  C60677030B
        xor cl, cl                              ; CS:52F0  32C9
        mov word ptr [g_fall_vel], 0            ; CS:52F2  C706B2010000
        mov byte ptr [g_air_ctrl_steps], 0      ; CS:52F8  C606450300
        mov word ptr [g_fall_damage_acc], 0     ; CS:52FD  C70676010000
        jmp player_sm_epilogue                  ; CS:5303  E9950B
loc_5306:
        cmp cl, 1                               ; CS:5306  80F901
        jnz loc_530E                            ; CS:5309  7503
        call player_fire_weapon_up              ; CS:530B  E8C044
loc_530E:
        add byte ptr [g_jump_arc_cursor], 2     ; CS:530E  8006580302
        cmp byte ptr [g_jump_arc_cursor], 2Eh   ; CS:5313  803E58032E
        jnl loc_531D                            ; CS:5318  7D03
        jmp player_sm_epilogue                  ; CS:531A  E97E0B
loc_531D:
        mov byte ptr [g_hero_state], 0Bh        ; CS:531D  C60677030B
        xor cl, cl                              ; CS:5322  32C9
        mov word ptr [g_fall_vel], 0            ; CS:5324  C706B2010000
        mov byte ptr [g_air_ctrl_steps], 0      ; CS:532A  C606450300
        mov word ptr [g_fall_damage_acc], 0     ; CS:532F  C70676010000
        jmp player_sm_epilogue                  ; CS:5335  E9630B

pstate_20_jump_r_fire:
        cmp byte ptr [356h], 0                  ; CS:5338  803E560300
        jz loc_5348                             ; CS:533D  7409
        dec cl                                  ; CS:533F  FEC9
        mov byte ptr [356h], 0                  ; CS:5341  C606560300
        jmp short loc_534A                      ; CS:5346  EB02
loc_5348:
        inc cl                                  ; CS:5348  FEC1
loc_534A:
        call player_planeb_cursor               ; CS:534A  E81DF6
        mov ax, [g_hero_x]                      ; CS:534D  A17A01
        and ax, 1Fh                             ; CS:5350  251F00
        cmp ax, 8                               ; CS:5353  3D0800
        jnl loc_536C                            ; CS:5356  7D14
        cmp byte ptr [si+1], 1                  ; CS:5358  807C0101
        jz loc_5371                             ; CS:535C  7413
        cmp byte ptr [si+81h], 1                ; CS:535E  80BC810001
        jz loc_5371                             ; CS:5363  740C
        cmp byte ptr [si+101h], 1               ; CS:5365  80BC010101
        jz loc_5371                             ; CS:536A  7405
loc_536C:
        add word ptr [g_hero_x], 4              ; CS:536C  83067A0104
loc_5371:
        cmp byte ptr [g_jump_arc_cursor], 16h   ; CS:5371  803E580316
        jl loc_5397                             ; CS:5376  7C1F
        call loc_4E2D                           ; CS:5378  E8B2FA
        cmp ch, 0                               ; CS:537B  80FD00
        jz loc_5397                             ; CS:537E  7417
loc_5380:
        mov byte ptr [g_hero_state], 10h        ; CS:5380  C606770310
        and word ptr [g_hero_y], 0FFF0h         ; CS:5385  83267C01F0
        xor cl, cl                              ; CS:538A  32C9
        mov byte ptr [357h], 0                  ; CS:538C  C606570300
        call loc_4C54                           ; CS:5391  E8C0F8
        jmp player_sm_epilogue                  ; CS:5394  E9040B
loc_5397:
        mov di, 0D922h                          ; CS:5397  BF22D9
        mov bl, [g_jump_arc_cursor]             ; CS:539A  8A1E5803
        xor bh, bh                              ; CS:539E  32FF
        mov ax, [bx+di]                         ; CS:53A0  8B01
        sub [g_hero_y], ax                      ; CS:53A2  29067C01
        cmp word ptr [174h], 0                  ; CS:53A6  833E740100
        jz loc_53B1                             ; CS:53AB  7404
        sub [g_hero_y], ax                      ; CS:53AD  29067C01
loc_53B1:
        call loc_4E4E                           ; CS:53B1  E89AFA
        cmp ch, 0                               ; CS:53B4  80FD00
        jz loc_53DE                             ; CS:53B7  7425
        and word ptr [g_hero_y], 0FFF0h         ; CS:53B9  83267C01F0
        add word ptr [g_hero_y], 10h            ; CS:53BE  83067C0110
        mov byte ptr [g_hero_state], 0Ch        ; CS:53C3  C60677030C
        mov word ptr [g_fall_vel], 0            ; CS:53C8  C706B2010000
        mov byte ptr [g_air_ctrl_steps], 0      ; CS:53CE  C606450300
        mov word ptr [g_fall_damage_acc], 0     ; CS:53D3  C70676010000
        xor cl, cl                              ; CS:53D9  32C9
        jmp player_sm_epilogue                  ; CS:53DB  E9BD0A
loc_53DE:
        cmp byte ptr [g_jump_arc_cursor], 12h   ; CS:53DE  803E580312
        jl loc_53ED                             ; CS:53E3  7C08
        call loc_4E2D                           ; CS:53E5  E845FA
        cmp ch, 0                               ; CS:53E8  80FD00
        jnz loc_5380                            ; CS:53EB  7593
loc_53ED:
        cmp cl, 3                               ; CS:53ED  80F903
        jl loc_5423                             ; CS:53F0  7C31
        mov cl, 5                               ; CS:53F2  B105
        mov byte ptr [g_hero_state], 9          ; CS:53F4  C606770309
        add byte ptr [g_jump_arc_cursor], 2     ; CS:53F9  8006580302
        cmp byte ptr [g_jump_arc_cursor], 2Eh   ; CS:53FE  803E58032E
        jnl loc_5408                            ; CS:5403  7D03
        jmp player_sm_epilogue                  ; CS:5405  E9930A
loc_5408:
        mov byte ptr [g_hero_state], 0Ch        ; CS:5408  C60677030C
        xor cl, cl                              ; CS:540D  32C9
        mov word ptr [g_fall_vel], 0            ; CS:540F  C706B2010000
        mov byte ptr [g_air_ctrl_steps], 0      ; CS:5415  C606450300
        mov word ptr [g_fall_damage_acc], 0     ; CS:541A  C70676010000
        jmp player_sm_epilogue                  ; CS:5420  E9780A
loc_5423:
        cmp cl, 1                               ; CS:5423  80F901
        jnz loc_542B                            ; CS:5426  7503
        call player_fire_weapon_l               ; CS:5428  E80943
loc_542B:
        add byte ptr [g_jump_arc_cursor], 2     ; CS:542B  8006580302
        cmp byte ptr [g_jump_arc_cursor], 2Eh   ; CS:5430  803E58032E
        jnl loc_543A                            ; CS:5435  7D03
        jmp player_sm_epilogue                  ; CS:5437  E9610A
loc_543A:
        mov byte ptr [g_hero_state], 0Ch        ; CS:543A  C60677030C
        xor cl, cl                              ; CS:543F  32C9
        mov word ptr [g_fall_vel], 0            ; CS:5441  C706B2010000
        mov byte ptr [g_air_ctrl_steps], 0      ; CS:5447  C606450300
        mov word ptr [g_fall_damage_acc], 0     ; CS:544C  C70676010000
        jmp player_sm_epilogue                  ; CS:5452  E9460A

pstate_24_ladder_fire_r:
        mov byte ptr [378h], 1                  ; CS:5455  C606780301
        inc cl                                  ; CS:545A  FEC1
        cmp cl, 1                               ; CS:545C  80F901
        jnz loc_5464                            ; CS:545F  7503
        call player_fire_weapon_l               ; CS:5461  E8D042
loc_5464:
        cmp cl, 3                               ; CS:5464  80F903
        jnl loc_546C                            ; CS:5467  7D03
        jmp player_sm_epilogue                  ; CS:5469  E92F0A
loc_546C:
        mov byte ptr [g_hero_state], 0Eh        ; CS:546C  C60677030E
        mov cl, 3                               ; CS:5471  B103
        test byte ptr [359h], 1                 ; CS:5473  F606590301
        jnz loc_547E                            ; CS:5478  7504
        mov cl, [359h]                          ; CS:547A  8A0E5903
loc_547E:
        mov ax, [1B6h]                          ; CS:547E  A1B601
        mov [g_hero_y], ax                      ; CS:5481  A37C01
        jmp player_sm_epilogue                  ; CS:5484  E9140A

pstate_25_ladder_fire_l:
        mov byte ptr [378h], 0FFh               ; CS:5487  C6067803FF
        inc cl                                  ; CS:548C  FEC1
        cmp cl, 1                               ; CS:548E  80F901
        jnz loc_5496                            ; CS:5491  7503
        call player_fire_weapon_up              ; CS:5493  E83843
loc_5496:
        cmp cl, 3                               ; CS:5496  80F903
        jnl loc_549E                            ; CS:5499  7D03
        jmp player_sm_epilogue                  ; CS:549B  E9FD09
loc_549E:
        mov byte ptr [g_hero_state], 0Eh        ; CS:549E  C60677030E
        mov cl, 1                               ; CS:54A3  B101
        test byte ptr [359h], 1                 ; CS:54A5  F606590301
        jnz loc_54B0                            ; CS:54AA  7504
        mov cl, [359h]                          ; CS:54AC  8A0E5903
loc_54B0:
        mov ax, [1B6h]                          ; CS:54B0  A1B601
        mov [g_hero_y], ax                      ; CS:54B3  A37C01
        jmp player_sm_epilogue                  ; CS:54B6  E9E209

pstate_13_climb_walk:
        cmp byte ptr [g_tick_flip], 0           ; CS:54B9  803E6C0300
        jnz loc_54C3                            ; CS:54BE  7503
        jmp player_sm_epilogue                  ; CS:54C0  E9D809
loc_54C3:
        cmp cl, 14h                             ; CS:54C3  80F914
        jl loc_54CD                             ; CS:54C6  7C05
        xor cl, cl                              ; CS:54C8  32C9
        jmp loc_564B                            ; CS:54CA  E97E01
loc_54CD:
        cmp byte ptr [g_input_bits], 2          ; CS:54CD  803E820302
        jnz loc_54D7                            ; CS:54D2  7503
        jmp loc_564B                            ; CS:54D4  E97401
loc_54D7:
        test byte ptr [g_input_bits], 8         ; CS:54D7  F606820308
        jnz loc_54EF                            ; CS:54DC  7511
        test byte ptr [g_input_bits], 4         ; CS:54DE  F606820304
        jnz loc_54EF                            ; CS:54E3  750A
        mov byte ptr [348h], 0                  ; CS:54E5  C606480300
        mov byte ptr [353h], 0                  ; CS:54EA  C606530300
loc_54EF:
        test byte ptr [g_input_bits], 8         ; CS:54EF  F606820308
        jz loc_5560                             ; CS:54F4  746A
        test byte ptr [g_input_bits], 80h       ; CS:54F6  F606820380
        jz loc_5505                             ; CS:54FB  7408
        mov byte ptr [378h], 1                  ; CS:54FD  C606780301
        jmp loc_55CF                            ; CS:5502  E9CA00
loc_5505:
        test byte ptr [g_input_bits], 1         ; CS:5505  F606820301
        jz loc_550F                             ; CS:550A  7403
        jmp loc_5907                            ; CS:550C  E9F803
loc_550F:
        test byte ptr [g_input_bits], 2         ; CS:550F  F606820302
        jz loc_5560                             ; CS:5514  744A
        mov byte ptr [348h], 0                  ; CS:5516  C606480300
        inc byte ptr [353h]                     ; CS:551B  FE065303
        cmp byte ptr [353h], 2                  ; CS:551F  803E530302
        jng loc_5560                            ; CS:5524  7E3A
        call player_planeb_cursor               ; CS:5526  E841F4
        cmp byte ptr [si+1], 1                  ; CS:5529  807C0101
        jz loc_5560                             ; CS:552D  7431
        cmp byte ptr [si+81h], 1                ; CS:552F  80BC810001
        jz loc_5560                             ; CS:5534  742A
        cmp byte ptr [si+101h], 1               ; CS:5536  80BC010101
        jz loc_5560                             ; CS:553B  7423
        mov ax, [g_hero_y]                      ; CS:553D  A17C01
        and ax, 0Fh                             ; CS:5540  250F00
        jz loc_554C                             ; CS:5543  7407
        cmp byte ptr [si+181h], 1               ; CS:5545  80BC810101
        jz loc_5560                             ; CS:554A  7414
loc_554C:
        mov byte ptr [g_hero_state], 1          ; CS:554C  C606770301
        mov cl, 6                               ; CS:5551  B106
        add word ptr [g_hero_x], 8              ; CS:5553  83067A0108
        sub word ptr [g_hero_y], 4              ; CS:5558  832E7C0104
        jmp player_sm_epilogue                  ; CS:555D  E93B09
loc_5560:
        test byte ptr [g_input_bits], 4         ; CS:5560  F606820304
        jz loc_55CF                             ; CS:5565  7468
        test byte ptr [g_input_bits], 80h       ; CS:5567  F606820380
        jz loc_5575                             ; CS:556C  7407
        mov byte ptr [378h], 0FFh               ; CS:556E  C6067803FF
        jmp short loc_55CF                      ; CS:5573  EB5A
loc_5575:
        test byte ptr [g_input_bits], 1         ; CS:5575  F606820301
        jz loc_557F                             ; CS:557A  7403
        jmp loc_591C                            ; CS:557C  E99D03
loc_557F:
        test byte ptr [g_input_bits], 2         ; CS:557F  F606820302
        jz loc_55CF                             ; CS:5584  7449
        mov byte ptr [353h], 0                  ; CS:5586  C606530300
        inc byte ptr [348h]                     ; CS:558B  FE064803
        cmp byte ptr [348h], 2                  ; CS:558F  803E480302
        jng loc_55CF                            ; CS:5594  7E39
        call player_planeb_cursor               ; CS:5596  E8D1F3
        cmp byte ptr [si-1], 1                  ; CS:5599  807CFF01
        jz loc_55CF                             ; CS:559D  7430
        cmp byte ptr [si+7Fh], 1                ; CS:559F  807C7F01
        jz loc_55CF                             ; CS:55A3  742A
        cmp byte ptr [si+0FFh], 1               ; CS:55A5  80BCFF0001
        jz loc_55CF                             ; CS:55AA  7423
        mov ax, [g_hero_y]                      ; CS:55AC  A17C01
        and ax, 0Fh                             ; CS:55AF  250F00
        jz loc_55BB                             ; CS:55B2  7407
        cmp byte ptr [si+17Fh], 1               ; CS:55B4  80BC7F0101
        jz loc_55CF                             ; CS:55B9  7414
loc_55BB:
        mov byte ptr [g_hero_state], 0          ; CS:55BB  C606770300
        mov cl, 6                               ; CS:55C0  B106
        sub word ptr [g_hero_x], 8              ; CS:55C2  832E7A0108
        sub word ptr [g_hero_y], 4              ; CS:55C7  832E7C0104
        jmp player_sm_epilogue                  ; CS:55CC  E9CC08
loc_55CF:
        test byte ptr [g_input_bits], 80h       ; CS:55CF  F606820380
        jz loc_562B                             ; CS:55D4  7455
        cmp byte ptr [378h], 0                  ; CS:55D6  803E780300
        jz loc_562B                             ; CS:55DB  744E
        js loc_5605                             ; CS:55DD  7826
        call player_fire_weapon_r               ; CS:55DF  E8E83F
        cmp ax, 0                               ; CS:55E2  3D0000
        jnz loc_562B                            ; CS:55E5  7544
        mov ax, [g_hero_y]                      ; CS:55E7  A17C01
        mov [1B6h], ax                          ; CS:55EA  A3B601
        mov [359h], cl                          ; CS:55ED  880E5903
        test cl, 1                              ; CS:55F1  F6C101
        jnz loc_55FB                            ; CS:55F4  7505
        sub word ptr [g_hero_y], 4              ; CS:55F6  832E7C0104
loc_55FB:
        mov byte ptr [g_hero_state], 18h        ; CS:55FB  C606770318
        xor cl, cl                              ; CS:5600  32C9
        jmp player_sm_epilogue                  ; CS:5602  E99608
loc_5605:
        call player_fire_weapon_r               ; CS:5605  E8C23F
        cmp ax, 0                               ; CS:5608  3D0000
        jnz loc_562B                            ; CS:560B  751E
        mov ax, [g_hero_y]                      ; CS:560D  A17C01
        mov [1B6h], ax                          ; CS:5610  A3B601
        mov [359h], cl                          ; CS:5613  880E5903
        test cl, 1                              ; CS:5617  F6C101
        jnz loc_5621                            ; CS:561A  7505
        sub word ptr [g_hero_y], 4              ; CS:561C  832E7C0104
loc_5621:
        mov byte ptr [g_hero_state], 19h        ; CS:5621  C606770319
        xor cl, cl                              ; CS:5626  32C9
        jmp player_sm_epilogue                  ; CS:5628  E97008
loc_562B:
        test byte ptr [g_input_bits], 1         ; CS:562B  F606820301
        jnz loc_5635                            ; CS:5630  7503
        jmp player_sm_epilogue                  ; CS:5632  E96608
loc_5635:
        not byte ptr [347h]                     ; CS:5635  F6164703
        mov byte ptr [g_hero_state], 0Eh        ; CS:5639  C60677030E
        mov byte ptr [348h], 0                  ; CS:563E  C606480300
        mov byte ptr [353h], 0                  ; CS:5643  C606530300
        jmp player_sm_epilogue                  ; CS:5648  E95008
loc_564B:
        mov byte ptr [348h], 0                  ; CS:564B  C606480300
        mov byte ptr [353h], 0                  ; CS:5650  C606530300
        cmp byte ptr [347h], 0                  ; CS:5655  803E470300
        jnz loc_568A                            ; CS:565A  752E
        inc cl                                  ; CS:565C  FEC1
        cmp cl, 3                               ; CS:565E  80F903
        jg loc_5681                             ; CS:5661  7F1E
loc_5663:
        add word ptr [g_hero_y], 6              ; CS:5663  83067C0106
        call player_planeb_cursor               ; CS:5668  E8FFF2
        cmp byte ptr [si+180h], 1               ; CS:566B  80BC800101
        jnz loc_569B                            ; CS:5670  7529
        mov byte ptr [g_hero_state], 1Ah        ; CS:5672  C60677031A
        xor cl, cl                              ; CS:5677  32C9
        and word ptr [g_hero_y], 0FFF0h         ; CS:5679  83267C01F0
        jmp player_sm_epilogue                  ; CS:567E  E91A08
loc_5681:
        call loc_5931                           ; CS:5681  E8AD02
        not byte ptr [347h]                     ; CS:5684  F6164703
        dec cl                                  ; CS:5688  FEC9
loc_568A:
        dec cl                                  ; CS:568A  FEC9
        jz loc_5690                             ; CS:568C  7402
        jmp short loc_5663                      ; CS:568E  EBD3
loc_5690:
        call loc_5931                           ; CS:5690  E89E02
        inc cl                                  ; CS:5693  FEC1
        not byte ptr [347h]                     ; CS:5695  F6164703
        jmp short loc_564B                      ; CS:5699  EBB0
loc_569B:
        cmp byte ptr [si+100h], 2               ; CS:569B  80BC000102
        jnz loc_56A5                            ; CS:56A0  7503
        jmp player_sm_epilogue                  ; CS:56A2  E9F607
loc_56A5:
        cmp byte ptr [si+180h], 2               ; CS:56A5  80BC800102
        jnz loc_56AF                            ; CS:56AA  7503
        jmp player_sm_epilogue                  ; CS:56AC  E9EC07
loc_56AF:
        mov byte ptr [g_hero_state], 0Ah        ; CS:56AF  C60677030A
        xor cl, cl                              ; CS:56B4  32C9
        mov word ptr [g_fall_vel], 0            ; CS:56B6  C706B2010000
        mov byte ptr [g_air_ctrl_steps], 0      ; CS:56BC  C606450300
        mov word ptr [g_fall_damage_acc], 0     ; CS:56C1  C70676010000
        jmp player_sm_epilogue                  ; CS:56C7  E9D107

pstate_15_ladder_drop_chk:
        call player_planeb_cursor               ; CS:56CA  E89DF2
        cmp byte ptr [si+180h], 1               ; CS:56CD  80BC800101
        jnz loc_56D7                            ; CS:56D2  7503
        jmp player_sm_epilogue                  ; CS:56D4  E9C407
loc_56D7:
        mov ax, [g_hero_x]                      ; CS:56D7  A17A01
        and ax, 1Ch                             ; CS:56DA  251C00
        cmp ax, 8                               ; CS:56DD  3D0800
        jl loc_56EC                             ; CS:56E0  7C0A
        cmp byte ptr [si+181h], 1               ; CS:56E2  80BC810101
        jnz loc_56EC                            ; CS:56E7  7503
        jmp player_sm_epilogue                  ; CS:56E9  E9AF07
loc_56EC:
        mov byte ptr [g_hero_state], 0Ch        ; CS:56EC  C60677030C
        xor cl, cl                              ; CS:56F1  32C9
        mov word ptr [g_fall_vel], 0            ; CS:56F3  C706B2010000
        mov byte ptr [g_air_ctrl_steps], 0      ; CS:56F9  C606450300
        mov word ptr [g_fall_damage_acc], 0     ; CS:56FE  C70676010000
        jmp player_sm_epilogue                  ; CS:5704  E99407

pstate_14_climb_stand:
        cmp byte ptr [g_tick_flip], 0           ; CS:5707  803E6C0300
        jnz loc_5711                            ; CS:570C  7503
        jmp player_sm_epilogue                  ; CS:570E  E98A07
loc_5711:
        cmp cl, 14h                             ; CS:5711  80F914
        jl loc_571B                             ; CS:5714  7C05
        xor cl, cl                              ; CS:5716  32C9
        jmp loc_58A5                            ; CS:5718  E98A01
loc_571B:
        mov [344h], cl                          ; CS:571B  880E4403
        cmp byte ptr [g_input_bits], 1          ; CS:571F  803E820301
        jnz loc_5729                            ; CS:5724  7503
        jmp loc_58A5                            ; CS:5726  E97C01
loc_5729:
        test byte ptr [g_input_bits], 8         ; CS:5729  F606820308
        jnz loc_5741                            ; CS:572E  7511
        test byte ptr [g_input_bits], 4         ; CS:5730  F606820304
        jnz loc_5741                            ; CS:5735  750A
        mov byte ptr [348h], 0                  ; CS:5737  C606480300
        mov byte ptr [353h], 0                  ; CS:573C  C606530300
loc_5741:
        test byte ptr [g_input_bits], 8         ; CS:5741  F606820308
        jz loc_57BA                             ; CS:5746  7472
        test byte ptr [g_input_bits], 80h       ; CS:5748  F606820380
        jz loc_5757                             ; CS:574D  7408
        mov byte ptr [378h], 1                  ; CS:574F  C606780301
        jmp loc_5829                            ; CS:5754  E9D200
loc_5757:
        test byte ptr [g_input_bits], 1         ; CS:5757  F606820301
        jz loc_5761                             ; CS:575C  7403
        jmp loc_5907                            ; CS:575E  E9A601
loc_5761:
        test byte ptr [g_input_bits], 2         ; CS:5761  F606820302
        jz loc_57BA                             ; CS:5766  7452
        mov byte ptr [348h], 0                  ; CS:5768  C606480300
        inc byte ptr [353h]                     ; CS:576D  FE065303
        cmp byte ptr [353h], 2                  ; CS:5771  803E530302
        jg loc_577B                             ; CS:5776  7F03
        jmp loc_5560                            ; CS:5778  E9E5FD
loc_577B:
        mov byte ptr [353h], 0                  ; CS:577B  C606530300
        call player_planeb_cursor               ; CS:5780  E8E7F1
        cmp byte ptr [si+1], 1                  ; CS:5783  807C0101
        jz loc_57BA                             ; CS:5787  7431
        cmp byte ptr [si+81h], 1                ; CS:5789  80BC810001
        jz loc_57BA                             ; CS:578E  742A
        cmp byte ptr [si+101h], 1               ; CS:5790  80BC010101
        jz loc_57BA                             ; CS:5795  7423
        mov ax, [g_hero_y]                      ; CS:5797  A17C01
        and ax, 0Fh                             ; CS:579A  250F00
        jz loc_57A6                             ; CS:579D  7407
        cmp byte ptr [si+181h], 1               ; CS:579F  80BC810101
        jz loc_57BA                             ; CS:57A4  7414
loc_57A6:
        mov byte ptr [g_hero_state], 1          ; CS:57A6  C606770301
        mov cl, 6                               ; CS:57AB  B106
        add word ptr [g_hero_x], 8              ; CS:57AD  83067A0108
        sub word ptr [g_hero_y], 4              ; CS:57B2  832E7C0104
        jmp player_sm_epilogue                  ; CS:57B7  E9E106
loc_57BA:
        test byte ptr [g_input_bits], 4         ; CS:57BA  F606820304
        jz loc_5829                             ; CS:57BF  7468
        test byte ptr [g_input_bits], 80h       ; CS:57C1  F606820380
        jz loc_57CF                             ; CS:57C6  7407
        mov byte ptr [378h], 0FFh               ; CS:57C8  C6067803FF
        jmp short loc_5829                      ; CS:57CD  EB5A
loc_57CF:
        test byte ptr [g_input_bits], 1         ; CS:57CF  F606820301
        jz loc_57D9                             ; CS:57D4  7403
        jmp loc_591C                            ; CS:57D6  E94301
loc_57D9:
        test byte ptr [g_input_bits], 2         ; CS:57D9  F606820302
        jz loc_5829                             ; CS:57DE  7449
        mov byte ptr [353h], 0                  ; CS:57E0  C606530300
        inc byte ptr [348h]                     ; CS:57E5  FE064803
        cmp byte ptr [348h], 2                  ; CS:57E9  803E480302
        jng loc_5829                            ; CS:57EE  7E39
        call player_planeb_cursor               ; CS:57F0  E877F1
        cmp byte ptr [si-1], 1                  ; CS:57F3  807CFF01
        jz loc_5829                             ; CS:57F7  7430
        cmp byte ptr [si+7Fh], 1                ; CS:57F9  807C7F01
        jz loc_5829                             ; CS:57FD  742A
        cmp byte ptr [si+0FFh], 1               ; CS:57FF  80BCFF0001
        jz loc_5829                             ; CS:5804  7423
        mov ax, [g_hero_y]                      ; CS:5806  A17C01
        and ax, 0Fh                             ; CS:5809  250F00
        jz loc_5815                             ; CS:580C  7407
        cmp byte ptr [si+17Fh], 1               ; CS:580E  80BC7F0101
        jz loc_5829                             ; CS:5813  7414
loc_5815:
        mov byte ptr [g_hero_state], 0          ; CS:5815  C606770300
        mov cl, 6                               ; CS:581A  B106
        sub word ptr [g_hero_x], 8              ; CS:581C  832E7A0108
        sub word ptr [g_hero_y], 4              ; CS:5821  832E7C0104
        jmp player_sm_epilogue                  ; CS:5826  E97206
loc_5829:
        test byte ptr [g_input_bits], 80h       ; CS:5829  F606820380
        jz loc_5885                             ; CS:582E  7455
        cmp byte ptr [378h], 0                  ; CS:5830  803E780300
        jz loc_5885                             ; CS:5835  744E
        js loc_585F                             ; CS:5837  7826
        call player_fire_weapon_r               ; CS:5839  E88E3D
        cmp ax, 0                               ; CS:583C  3D0000
        jnz loc_5885                            ; CS:583F  7544
        mov ax, [g_hero_y]                      ; CS:5841  A17C01
        mov [1B6h], ax                          ; CS:5844  A3B601
        mov [359h], cl                          ; CS:5847  880E5903
        test cl, 1                              ; CS:584B  F6C101
        jnz loc_5855                            ; CS:584E  7505
        sub word ptr [g_hero_y], 4              ; CS:5850  832E7C0104
loc_5855:
        mov byte ptr [g_hero_state], 18h        ; CS:5855  C606770318
        xor cl, cl                              ; CS:585A  32C9
        jmp player_sm_epilogue                  ; CS:585C  E93C06
loc_585F:
        call player_fire_weapon_r               ; CS:585F  E8683D
        cmp ax, 0                               ; CS:5862  3D0000
        jnz loc_5885                            ; CS:5865  751E
        mov ax, [g_hero_y]                      ; CS:5867  A17C01
        mov [1B6h], ax                          ; CS:586A  A3B601
        mov [359h], cl                          ; CS:586D  880E5903
        test cl, 1                              ; CS:5871  F6C101
        jnz loc_587B                            ; CS:5874  7505
        sub word ptr [g_hero_y], 4              ; CS:5876  832E7C0104
loc_587B:
        mov byte ptr [g_hero_state], 19h        ; CS:587B  C606770319
        xor cl, cl                              ; CS:5880  32C9
        jmp player_sm_epilogue                  ; CS:5882  E91606
loc_5885:
        test byte ptr [g_input_bits], 2         ; CS:5885  F606820302
        jnz loc_588F                            ; CS:588A  7503
        jmp player_sm_epilogue                  ; CS:588C  E90C06
loc_588F:
        not byte ptr [347h]                     ; CS:588F  F6164703
        mov byte ptr [g_hero_state], 0Dh        ; CS:5893  C60677030D
        mov byte ptr [348h], 0                  ; CS:5898  C606480300
        mov byte ptr [353h], 0                  ; CS:589D  C606530300
        jmp player_sm_epilogue                  ; CS:58A2  E9F605
loc_58A5:
        mov byte ptr [348h], 0                  ; CS:58A5  C606480300
        mov byte ptr [353h], 0                  ; CS:58AA  C606530300
        cmp byte ptr [347h], 0                  ; CS:58AF  803E470300
        jnz loc_58D6                            ; CS:58B4  7520
        inc cl                                  ; CS:58B6  FEC1
        cmp cl, 3                               ; CS:58B8  80F903
        jg loc_58CD                             ; CS:58BB  7F10
loc_58BD:
        mov ax, [g_hero_y]                      ; CS:58BD  A17C01
        mov [1B8h], ax                          ; CS:58C0  A3B801
        sub word ptr [g_hero_y], 6              ; CS:58C3  832E7C0106
        call player_planeb_cursor               ; CS:58C8  E89FF0
        jmp short loc_58E7                      ; CS:58CB  EB1A
loc_58CD:
        call loc_5931                           ; CS:58CD  E86100
        not byte ptr [347h]                     ; CS:58D0  F6164703
        dec cl                                  ; CS:58D4  FEC9
loc_58D6:
        dec cl                                  ; CS:58D6  FEC9
        jz loc_58DC                             ; CS:58D8  7402
        jmp short loc_58BD                      ; CS:58DA  EBE1
loc_58DC:
        call loc_5931                           ; CS:58DC  E85200
        inc cl                                  ; CS:58DF  FEC1
        not byte ptr [347h]                     ; CS:58E1  F6164703
        jmp short loc_58A5                      ; CS:58E5  EBBE
loc_58E7:
        cmp byte ptr [si+80h], 2                ; CS:58E7  80BC800002
        jnz loc_58F1                            ; CS:58EC  7503
        jmp player_sm_epilogue                  ; CS:58EE  E9AA05
loc_58F1:
        cmp byte ptr [si-80h], 2                ; CS:58F1  807C8002
        jnz loc_58FA                            ; CS:58F5  7503
        jmp player_sm_epilogue                  ; CS:58F7  E9A105
loc_58FA:
        mov cl, [344h]                          ; CS:58FA  8A0E4403
        mov ax, [1B8h]                          ; CS:58FE  A1B801
        mov [g_hero_y], ax                      ; CS:5901  A37C01
        jmp player_sm_epilogue                  ; CS:5904  E99405
loc_5907:
        mov byte ptr [g_hero_state], 9          ; CS:5907  C606770309
        mov ax, [g_hero_x]                      ; CS:590C  A17A01
        mov [1B4h], ax                          ; CS:590F  A3B401
        mov cl, 0Ch                             ; CS:5912  B10C
        mov byte ptr [g_jump_arc_cursor], 0     ; CS:5914  C606580300
        jmp player_sm_epilogue                  ; CS:5919  E97F05
loc_591C:
        mov byte ptr [g_hero_state], 8          ; CS:591C  C606770308
        mov ax, [g_hero_x]                      ; CS:5921  A17A01
        mov [1B4h], ax                          ; CS:5924  A3B401
        mov cl, 0Dh                             ; CS:5927  B10D
        mov byte ptr [g_jump_arc_cursor], 0     ; CS:5929  C606580300
        jmp player_sm_epilogue                  ; CS:592E  E96A05
loc_5931:
        push ax                                 ; CS:5931  50
        mov ax, 240h                            ; CS:5932  B84002
        call snd_play_sfx_thunk                 ; CS:5935  E892C9
        pop ax                                  ; CS:5938  58
        ret                                     ; CS:5939  C3

pstate_07_freeze_noop:
        ret                                     ; CS:593A  C3

pstate_00_walk_l:
        call player_planeb_cursor               ; CS:593B  E82CF0
        cmp byte ptr [si+180h], 1               ; CS:593E  80BC800101
        jz loc_5972                             ; CS:5943  742D
        mov ax, [g_hero_x]                      ; CS:5945  A17A01
        and ax, 1Eh                             ; CS:5948  251E00
        cmp ax, 8                               ; CS:594B  3D0800
        jl loc_5957                             ; CS:594E  7C07
        cmp byte ptr [si+181h], 1               ; CS:5950  80BC810101
        jz loc_5972                             ; CS:5955  741B
loc_5957:
        mov byte ptr [g_hero_state], 0Bh        ; CS:5957  C60677030B
        mov word ptr [g_fall_vel], 0            ; CS:595C  C706B2010000
        mov byte ptr [g_air_ctrl_steps], 0      ; CS:5962  C606450300
        mov word ptr [g_fall_damage_acc], 0     ; CS:5967  C70676010000
        xor cl, cl                              ; CS:596D  32C9
        jmp player_sm_epilogue                  ; CS:596F  E92905
loc_5972:
        test byte ptr [g_input_bits], 8         ; CS:5972  F606820308
        jz loc_5983                             ; CS:5977  740A
        mov byte ptr [g_hero_state], 2          ; CS:5979  C606770302
        xor cl, cl                              ; CS:597E  32C9
        jmp player_sm_epilogue                  ; CS:5980  E91805
loc_5983:
        test byte ptr [g_input_bits], 2         ; CS:5983  F606820302
        jz loc_59FE                             ; CS:5988  7474
        call loc_5B38                           ; CS:598A  E8AB01
        jc loc_59E5                             ; CS:598D  7256
        call player_planeb_cursor               ; CS:598F  E8D8EF
        mov ax, [g_hero_x]                      ; CS:5992  A17A01
        and ax, 1Fh                             ; CS:5995  251F00
        cmp ax, 0Ch                             ; CS:5998  3D0C00
        jl loc_59D3                             ; CS:599B  7C36
        cmp byte ptr [si+181h], 2               ; CS:599D  80BC810102
        jnz loc_59D3                            ; CS:59A2  752F
        mov al, [g_input_bits]                  ; CS:59A4  A08203
        and al, 0Ch                             ; CS:59A7  240C
        jnz loc_59E5                            ; CS:59A9  753A
        add word ptr [g_hero_x], 20h            ; CS:59AB  83067A0120
loc_59B0:
        and word ptr [g_hero_x], 0FFE0h         ; CS:59B0  83267A01E0
        mov byte ptr [378h], 0                  ; CS:59B5  C606780300
        mov byte ptr [g_hero_state], 0Dh        ; CS:59BA  C60677030D
        mov cl, 1Ah                             ; CS:59BF  B11A
        mov byte ptr [347h], 0                  ; CS:59C1  C606470300
        mov byte ptr [348h], 0                  ; CS:59C6  C606480300
        mov byte ptr [353h], 0                  ; CS:59CB  C606530300
        jmp player_sm_epilogue                  ; CS:59D0  E9C804
loc_59D3:
        mov ax, [g_hero_x]                      ; CS:59D3  A17A01
        and ax, 1Fh                             ; CS:59D6  251F00
        cmp ax, 14h                             ; CS:59D9  3D1400
        jg loc_59E5                             ; CS:59DC  7F07
        cmp byte ptr [si+180h], 2               ; CS:59DE  80BC800102
        jz loc_59B0                             ; CS:59E3  74CB
loc_59E5:
        mov byte ptr [g_hero_state], 13h        ; CS:59E5  C606770313
        mov byte ptr [g_crouch_fire_latch], 0   ; CS:59EA  C606410300
        xor cl, cl                              ; CS:59EF  32C9
        mov byte ptr [g_crouch_no_key], 0       ; CS:59F1  C606550300
        mov byte ptr [g_crouch_scanned], 0      ; CS:59F6  C606540300
        jmp player_sm_epilogue                  ; CS:59FB  E99D04
loc_59FE:
        test byte ptr [g_input_bits], 1         ; CS:59FE  F606820301
        jz loc_5A64                             ; CS:5A03  745F
        test byte ptr [g_input_bits], 4         ; CS:5A05  F606820304
        jz loc_5A21                             ; CS:5A0A  7415
        mov byte ptr [g_hero_state], 8          ; CS:5A0C  C606770308
        mov ax, [g_hero_x]                      ; CS:5A11  A17A01
        mov [1B4h], ax                          ; CS:5A14  A3B401
        xor cl, cl                              ; CS:5A17  32C9
        mov byte ptr [g_jump_arc_cursor], 0     ; CS:5A19  C606580300
        jmp player_sm_epilogue                  ; CS:5A1E  E97A04
loc_5A21:
        mov ax, [g_hero_x]                      ; CS:5A21  A17A01
        and ax, 1Fh                             ; CS:5A24  251F00
        cmp ax, 14h                             ; CS:5A27  3D1400
        jg loc_5A36                             ; CS:5A2A  7F0A
        cmp byte ptr [si], 2                    ; CS:5A2C  803C02
        jz loc_5A41                             ; CS:5A2F  7410
        cmp ax, 0Ch                             ; CS:5A31  3D0C00
        jl loc_5A64                             ; CS:5A34  7C2E
loc_5A36:
        cmp byte ptr [si+1], 2                  ; CS:5A36  807C0102
        jnz loc_5A64                            ; CS:5A3A  7528
        add word ptr [g_hero_x], 20h            ; CS:5A3C  83067A0120
loc_5A41:
        and word ptr [g_hero_x], 0FFE0h         ; CS:5A41  83267A01E0
        mov byte ptr [378h], 0                  ; CS:5A46  C606780300
        mov byte ptr [g_hero_state], 0Eh        ; CS:5A4B  C60677030E
        mov cl, 1Ah                             ; CS:5A50  B11A
        mov byte ptr [347h], 0                  ; CS:5A52  C606470300
        mov byte ptr [348h], 0                  ; CS:5A57  C606480300
        mov byte ptr [353h], 0                  ; CS:5A5C  C606530300
        jmp player_sm_epilogue                  ; CS:5A61  E93704
loc_5A64:
        test byte ptr [g_input_bits], 80h       ; CS:5A64  F606820380
        jz loc_5A76                             ; CS:5A69  740B
        call player_fire_weapon_r               ; CS:5A6B  E85C3B
        cmp ax, 0                               ; CS:5A6E  3D0000
        jnz loc_5A76                            ; CS:5A71  7503
        jmp loc_5D84                            ; CS:5A73  E90E03
loc_5A76:
        cmp byte ptr [342h], 0                  ; CS:5A76  803E420300
        jnz loc_5AE0                            ; CS:5A7B  7563
        test byte ptr [g_input_bits], 4         ; CS:5A7D  F606820304
        jz loc_5AF2                             ; CS:5A82  746E
        mov ax, [g_hero_x]                      ; CS:5A84  A17A01
        and ax, 1Fh                             ; CS:5A87  251F00
        jnz loc_5AA8                            ; CS:5A8A  751C
        cmp byte ptr [si-1], 1                  ; CS:5A8C  807CFF01
        jnz loc_5A95                            ; CS:5A90  7503
        jmp player_sm_epilogue                  ; CS:5A92  E90604
loc_5A95:
        cmp byte ptr [si+7Fh], 1                ; CS:5A95  807C7F01
        jnz loc_5A9E                            ; CS:5A99  7503
        jmp player_sm_epilogue                  ; CS:5A9B  E9FD03
loc_5A9E:
        cmp byte ptr [si+0FFh], 1               ; CS:5A9E  80BCFF0001
        jnz loc_5AA8                            ; CS:5AA3  7503
        jmp player_sm_epilogue                  ; CS:5AA5  E9F303
loc_5AA8:
        sub word ptr [g_hero_x], 4              ; CS:5AA8  832E7A0104
        cmp cl, 2                               ; CS:5AAD  80F902
        jnz loc_5ABA                            ; CS:5AB0  7508
        push ax                                 ; CS:5AB2  50
        mov ax, 20Eh                            ; CS:5AB3  B80E02
        call snd_play_sfx_thunk                 ; CS:5AB6  E811C8
        pop ax                                  ; CS:5AB9  58
loc_5ABA:
        cmp cl, 6                               ; CS:5ABA  80F906
        jnz loc_5AC7                            ; CS:5ABD  7508
        push ax                                 ; CS:5ABF  50
        mov ax, 20Eh                            ; CS:5AC0  B80E02
        call snd_play_sfx_thunk                 ; CS:5AC3  E804C8
        pop ax                                  ; CS:5AC6  58
loc_5AC7:
        mov byte ptr [342h], 0                  ; CS:5AC7  C606420300
        cmp cl, 7                               ; CS:5ACC  80F907
        jng loc_5AD8                            ; CS:5ACF  7E07
        mov cl, 7                               ; CS:5AD1  B107
        add word ptr [g_hero_x], 4              ; CS:5AD3  83067A0104
loc_5AD8:
        inc cl                                  ; CS:5AD8  FEC1
        and cl, 7                               ; CS:5ADA  80E107
        jmp player_sm_epilogue                  ; CS:5ADD  E9BB03
loc_5AE0:
        inc cl                                  ; CS:5AE0  FEC1
        and cl, 7                               ; CS:5AE2  80E107
        mov byte ptr [342h], 0                  ; CS:5AE5  C606420300
        sub word ptr [g_hero_x], 4              ; CS:5AEA  832E7A0104
        jmp player_sm_epilogue                  ; CS:5AEF  E9A903
loc_5AF2:
        test byte ptr [g_input_bits], 1         ; CS:5AF2  F606820301
        jz loc_5B1E                             ; CS:5AF7  7425
        mov cl, 0FFh                            ; CS:5AF9  B1FF
        mov byte ptr [g_hero_state], 1Ah        ; CS:5AFB  C60677031A
        mov byte ptr [346h], 0                  ; CS:5B00  C606460300
        jmp player_sm_epilogue                  ; CS:5B05  E99303
loc_5B08:
        test byte ptr [g_input_bits], 1         ; CS:5B08  F606820301
        jz loc_5B2B                             ; CS:5B0D  741C
        mov cl, 1                               ; CS:5B0F  B101
        mov byte ptr [g_hero_state], 1Ah        ; CS:5B11  C60677031A
        mov byte ptr [346h], 0                  ; CS:5B16  C606460300
        jmp player_sm_epilogue                  ; CS:5B1B  E97D03
loc_5B1E:
        cmp cl, 0                               ; CS:5B1E  80F900
        jnz loc_5B26                            ; CS:5B21  7503
        jmp player_sm_epilogue                  ; CS:5B23  E97503
loc_5B26:
        mov cl, 39h                             ; CS:5B26  B139
        jmp player_sm_epilogue                  ; CS:5B28  E97003
loc_5B2B:
        cmp cl, 0                               ; CS:5B2B  80F900
        jnz loc_5B33                            ; CS:5B2E  7503
        jmp player_sm_epilogue                  ; CS:5B30  E96803
loc_5B33:
        mov cl, 2Dh                             ; CS:5B33  B12D
        jmp player_sm_epilogue                  ; CS:5B35  E96303
loc_5B38:
        mov si, 8314h                           ; CS:5B38  BE1483
        add ax, 10h                             ; CS:5B3B  051000
        add bx, 28h                             ; CS:5B3E  83C328
        mov bp, 0C7h                            ; CS:5B41  BDC700
loc_5B44:
        cmp word ptr [si+4], 0                  ; CS:5B44  837C0400
        js loc_5B79                             ; CS:5B48  782F
        cmp word ptr [si+6], 0                  ; CS:5B4A  837C0600
        jz loc_5B79                             ; CS:5B4E  7429
        mov ax, [si]                            ; CS:5B50  8B04
        mov bx, [si+2]                          ; CS:5B52  8B5C02
        sub ax, 4                               ; CS:5B55  2D0400
        sub bx, 0Ch                             ; CS:5B58  83EB0C
        cmp ax, [g_hero_x]                      ; CS:5B5B  3B067A01
        jnl loc_5B79                            ; CS:5B5F  7D18
        cmp bx, [g_hero_y]                      ; CS:5B61  3B1E7C01
        jnl loc_5B79                            ; CS:5B65  7D12
        add ax, 18h                             ; CS:5B67  051800
        add bx, 1Ch                             ; CS:5B6A  83C31C
        cmp ax, [g_hero_x]                      ; CS:5B6D  3B067A01
        jng loc_5B79                            ; CS:5B71  7E06
        cmp bx, [g_hero_y]                      ; CS:5B73  3B1E7C01
        jg loc_5B81                             ; CS:5B77  7F08
loc_5B79:
        add si, 8                               ; CS:5B79  83C608
        dec bp                                  ; CS:5B7C  4D
        jns loc_5B44                            ; CS:5B7D  79C5
        clc                                     ; CS:5B7F  F8
        ret                                     ; CS:5B80  C3
loc_5B81:
        stc                                     ; CS:5B81  F9
        ret                                     ; CS:5B82  C3

pstate_01_walk_r:
        call player_planeb_cursor               ; CS:5B83  E8E4ED
        cmp byte ptr [si+180h], 1               ; CS:5B86  80BC800101
        jz loc_5BBA                             ; CS:5B8B  742D
        mov ax, [g_hero_x]                      ; CS:5B8D  A17A01
        and ax, 1Fh                             ; CS:5B90  251F00
        cmp ax, 8                               ; CS:5B93  3D0800
        jl loc_5B9F                             ; CS:5B96  7C07
        cmp byte ptr [si+181h], 1               ; CS:5B98  80BC810101
        jz loc_5BBA                             ; CS:5B9D  741B
loc_5B9F:
        mov byte ptr [g_hero_state], 0Ch        ; CS:5B9F  C60677030C
        mov word ptr [g_fall_vel], 0            ; CS:5BA4  C706B2010000
        mov byte ptr [g_air_ctrl_steps], 0      ; CS:5BAA  C606450300
        mov word ptr [g_fall_damage_acc], 0     ; CS:5BAF  C70676010000
        xor cl, cl                              ; CS:5BB5  32C9
        jmp player_sm_epilogue                  ; CS:5BB7  E9E102
loc_5BBA:
        test byte ptr [g_input_bits], 4         ; CS:5BBA  F606820304
        jz loc_5BCB                             ; CS:5BBF  740A
        mov byte ptr [g_hero_state], 3          ; CS:5BC1  C606770303
        mov cl, 2                               ; CS:5BC6  B102
        jmp player_sm_epilogue                  ; CS:5BC8  E9D002
loc_5BCB:
        test byte ptr [g_input_bits], 2         ; CS:5BCB  F606820302
        jz loc_5C42                             ; CS:5BD0  7470
        call loc_5B38                           ; CS:5BD2  E863FF
        jc loc_5C29                             ; CS:5BD5  7252
        call player_planeb_cursor               ; CS:5BD7  E890ED
        mov ax, [g_hero_x]                      ; CS:5BDA  A17A01
        and ax, 1Fh                             ; CS:5BDD  251F00
        cmp ax, 0Ch                             ; CS:5BE0  3D0C00
        jl loc_5C1B                             ; CS:5BE3  7C36
        cmp byte ptr [si+181h], 2               ; CS:5BE5  80BC810102
        jz loc_5BF3                             ; CS:5BEA  7407
        cmp ax, 14h                             ; CS:5BEC  3D1400
        jg loc_5C29                             ; CS:5BEF  7F38
        jmp short loc_5C1B                      ; CS:5BF1  EB28
loc_5BF3:
        add word ptr [g_hero_x], 20h            ; CS:5BF3  83067A0120
loc_5BF8:
        and word ptr [g_hero_x], 0FFE0h         ; CS:5BF8  83267A01E0
        mov byte ptr [378h], 0                  ; CS:5BFD  C606780300
        mov byte ptr [g_hero_state], 0Dh        ; CS:5C02  C60677030D
        mov cl, 1Ch                             ; CS:5C07  B11C
        mov byte ptr [347h], 0                  ; CS:5C09  C606470300
        mov byte ptr [348h], 0                  ; CS:5C0E  C606480300
        mov byte ptr [353h], 0                  ; CS:5C13  C606530300
        jmp player_sm_epilogue                  ; CS:5C18  E98002
loc_5C1B:
        mov al, [g_input_bits]                  ; CS:5C1B  A08203
        and al, 0Ch                             ; CS:5C1E  240C
        jnz loc_5C29                            ; CS:5C20  7507
        cmp byte ptr [si+180h], 2               ; CS:5C22  80BC800102
        jz loc_5BF8                             ; CS:5C27  74CF
loc_5C29:
        mov byte ptr [g_hero_state], 12h        ; CS:5C29  C606770312
        mov byte ptr [g_crouch_fire_latch], 0   ; CS:5C2E  C606410300
        xor cl, cl                              ; CS:5C33  32C9
        mov byte ptr [g_crouch_no_key], 0       ; CS:5C35  C606550300
        mov byte ptr [g_crouch_scanned], 0      ; CS:5C3A  C606540300
        jmp player_sm_epilogue                  ; CS:5C3F  E95902
loc_5C42:
        test byte ptr [g_input_bits], 1         ; CS:5C42  F606820301
        jz loc_5CA8                             ; CS:5C47  745F
        test byte ptr [g_input_bits], 8         ; CS:5C49  F606820308
        jz loc_5C65                             ; CS:5C4E  7415
        mov byte ptr [g_hero_state], 9          ; CS:5C50  C606770309
        mov ax, [g_hero_x]                      ; CS:5C55  A17A01
        mov [1B4h], ax                          ; CS:5C58  A3B401
        xor cl, cl                              ; CS:5C5B  32C9
        mov byte ptr [g_jump_arc_cursor], 0     ; CS:5C5D  C606580300
        jmp player_sm_epilogue                  ; CS:5C62  E93602
loc_5C65:
        mov ax, [g_hero_x]                      ; CS:5C65  A17A01
        and ax, 1Fh                             ; CS:5C68  251F00
        cmp ax, 14h                             ; CS:5C6B  3D1400
        jg loc_5C7A                             ; CS:5C6E  7F0A
        cmp byte ptr [si], 2                    ; CS:5C70  803C02
        jz loc_5C85                             ; CS:5C73  7410
        cmp ax, 0Ch                             ; CS:5C75  3D0C00
        jl loc_5CA8                             ; CS:5C78  7C2E
loc_5C7A:
        cmp byte ptr [si+1], 2                  ; CS:5C7A  807C0102
        jnz loc_5CA8                            ; CS:5C7E  7528
        add word ptr [g_hero_x], 20h            ; CS:5C80  83067A0120
loc_5C85:
        and word ptr [g_hero_x], 0FFE0h         ; CS:5C85  83267A01E0
        mov byte ptr [378h], 0                  ; CS:5C8A  C606780300
        mov byte ptr [g_hero_state], 0Eh        ; CS:5C8F  C60677030E
        mov cl, 1Ch                             ; CS:5C94  B11C
        mov byte ptr [347h], 0                  ; CS:5C96  C606470300
        mov byte ptr [348h], 0                  ; CS:5C9B  C606480300
        mov byte ptr [353h], 0                  ; CS:5CA0  C606530300
        jmp player_sm_epilogue                  ; CS:5CA5  E9F301
loc_5CA8:
        test byte ptr [g_input_bits], 80h       ; CS:5CA8  F606820380
        jz loc_5CBA                             ; CS:5CAD  740B
        call player_fire_weapon_r               ; CS:5CAF  E81839
        cmp ax, 0                               ; CS:5CB2  3D0000
        jnz loc_5CBA                            ; CS:5CB5  7503
        jmp loc_5D3D                            ; CS:5CB7  E98300
loc_5CBA:
        cmp byte ptr [342h], 0                  ; CS:5CBA  803E420300
        jnz loc_5D2B                            ; CS:5CBF  756A
        test byte ptr [g_input_bits], 8         ; CS:5CC1  F606820308
        jnz loc_5CCB                            ; CS:5CC6  7503
        jmp loc_5B08                            ; CS:5CC8  E93DFE
loc_5CCB:
        mov ax, [g_hero_x]                      ; CS:5CCB  A17A01
        and ax, 1Fh                             ; CS:5CCE  251F00
        cmp ax, 8                               ; CS:5CD1  3D0800
        jnl loc_5CF3                            ; CS:5CD4  7D1D
        cmp byte ptr [si+1], 1                  ; CS:5CD6  807C0101
        jnz loc_5CDF                            ; CS:5CDA  7503
        jmp player_sm_epilogue                  ; CS:5CDC  E9BC01
loc_5CDF:
        cmp byte ptr [si+81h], 1                ; CS:5CDF  80BC810001
        jnz loc_5CE9                            ; CS:5CE4  7503
        jmp player_sm_epilogue                  ; CS:5CE6  E9B201
loc_5CE9:
        cmp byte ptr [si+101h], 1               ; CS:5CE9  80BC010101
        jnz loc_5CF3                            ; CS:5CEE  7503
        jmp player_sm_epilogue                  ; CS:5CF0  E9A801
loc_5CF3:
        add word ptr [g_hero_x], 4              ; CS:5CF3  83067A0104
        cmp cl, 2                               ; CS:5CF8  80F902
        jnz loc_5D05                            ; CS:5CFB  7508
        push ax                                 ; CS:5CFD  50
        mov ax, 20Eh                            ; CS:5CFE  B80E02
        call snd_play_sfx_thunk                 ; CS:5D01  E8C6C5
        pop ax                                  ; CS:5D04  58
loc_5D05:
        cmp cl, 6                               ; CS:5D05  80F906
        jnz loc_5D12                            ; CS:5D08  7508
        push ax                                 ; CS:5D0A  50
        mov ax, 20Eh                            ; CS:5D0B  B80E02
        call snd_play_sfx_thunk                 ; CS:5D0E  E8B9C5
        pop ax                                  ; CS:5D11  58
loc_5D12:
        mov byte ptr [342h], 0                  ; CS:5D12  C606420300
        cmp cl, 7                               ; CS:5D17  80F907
        jng loc_5D23                            ; CS:5D1A  7E07
        mov cl, 7                               ; CS:5D1C  B107
        sub word ptr [g_hero_x], 4              ; CS:5D1E  832E7A0104
loc_5D23:
        inc cl                                  ; CS:5D23  FEC1
        and cl, 7                               ; CS:5D25  80E107
        jmp player_sm_epilogue                  ; CS:5D28  E97001
loc_5D2B:
        inc cl                                  ; CS:5D2B  FEC1
        and cl, 7                               ; CS:5D2D  80E107
        mov byte ptr [342h], 0                  ; CS:5D30  C606420300
        add word ptr [g_hero_x], 4              ; CS:5D35  83067A0104
        jmp player_sm_epilogue                  ; CS:5D3A  E95E01
loc_5D3D:
        mov byte ptr [g_hero_state], 5          ; CS:5D3D  C606770305
        xor cl, cl                              ; CS:5D42  32C9
        jmp short loc_5D68                      ; CS:5D44  EB22

pstate_05_walk_r_fire:
        inc cl                                  ; CS:5D46  FEC1
        cmp cl, 3                               ; CS:5D48  80F903
        jnz loc_5D52                            ; CS:5D4B  7505
        push cx                                 ; CS:5D4D  51
        call player_fire_weapon_l               ; CS:5D4E  E8E339
        pop cx                                  ; CS:5D51  59
loc_5D52:
        cmp cl, 5                               ; CS:5D52  80F905
        jl loc_5D68                             ; CS:5D55  7C11
        test byte ptr [g_input_bits], 80h       ; CS:5D57  F606820380
        jz loc_5D7A                             ; CS:5D5C  741C
        call player_fire_weapon_r               ; CS:5D5E  E86938
        cmp ax, 0                               ; CS:5D61  3D0000
        jnz loc_5D7A                            ; CS:5D64  7514
        xor cl, cl                              ; CS:5D66  32C9
loc_5D68:
        mov di, 0D950h                          ; CS:5D68  BF50D9
        mov [g_hero_anim_phase], cl             ; CS:5D6B  880E6B03
        mov bl, cl                              ; CS:5D6F  8AD9
        xor bh, bh                              ; CS:5D71  32FF
        shl bx, 1                               ; CS:5D73  D1E3
        mov cl, [bx+di]                         ; CS:5D75  8A09
        jmp loc_5E9F                            ; CS:5D77  E92501
loc_5D7A:
        mov cl, 2                               ; CS:5D7A  B102
        mov byte ptr [g_hero_state], 1          ; CS:5D7C  C606770301
        jmp pstate_01_walk_r                    ; CS:5D81  E9FFFD
loc_5D84:
        mov byte ptr [g_hero_state], 6          ; CS:5D84  C606770306
        xor cl, cl                              ; CS:5D89  32C9
        jmp short loc_5D68                      ; CS:5D8B  EBDB

pstate_06_walk_l_fire:
        inc cl                                  ; CS:5D8D  FEC1
        cmp cl, 3                               ; CS:5D8F  80F903
        jnz loc_5D99                            ; CS:5D92  7505
        push cx                                 ; CS:5D94  51
        call player_fire_weapon_up              ; CS:5D95  E8363A
        pop cx                                  ; CS:5D98  59
loc_5D99:
        cmp cl, 5                               ; CS:5D99  80F905
        jl loc_5D68                             ; CS:5D9C  7CCA
        test byte ptr [g_input_bits], 80h       ; CS:5D9E  F606820380
        jz loc_5DB1                             ; CS:5DA3  740C
        call player_fire_weapon_r               ; CS:5DA5  E82238
        cmp ax, 0                               ; CS:5DA8  3D0000
        jnz loc_5DB1                            ; CS:5DAB  7504
        xor cl, cl                              ; CS:5DAD  32C9
        jmp short loc_5D68                      ; CS:5DAF  EBB7
loc_5DB1:
        mov cl, 2                               ; CS:5DB1  B102
        mov byte ptr [g_hero_state], 0          ; CS:5DB3  C606770300
        jmp pstate_00_walk_l                    ; CS:5DB8  E980FB

pstate_02_turn_l_to_r:
        test byte ptr [g_input_bits], 4         ; CS:5DBB  F606820304
        jz loc_5DCA                             ; CS:5DC0  7408
        mov byte ptr [g_hero_state], 3          ; CS:5DC2  C606770303
        jmp player_sm_epilogue                  ; CS:5DC7  E9D100
loc_5DCA:
        inc cl                                  ; CS:5DCA  FEC1
        cmp cl, 3                               ; CS:5DCC  80F903
        jnl loc_5DD4                            ; CS:5DCF  7D03
        jmp player_sm_epilogue                  ; CS:5DD1  E9C700
loc_5DD4:
        mov cl, 6                               ; CS:5DD4  B106
        mov byte ptr [g_hero_state], 1          ; CS:5DD6  C606770301
        jmp player_sm_epilogue                  ; CS:5DDB  E9BD00

pstate_03_turn_r_to_l:
        test byte ptr [g_input_bits], 8         ; CS:5DDE  F606820308
        jz loc_5DED                             ; CS:5DE3  7408
        mov byte ptr [g_hero_state], 2          ; CS:5DE5  C606770302
        jmp player_sm_epilogue                  ; CS:5DEA  E9AE00
loc_5DED:
        dec cl                                  ; CS:5DED  FEC9
        js loc_5DF4                             ; CS:5DEF  7803
        jmp player_sm_epilogue                  ; CS:5DF1  E9A700
loc_5DF4:
        mov cl, 6                               ; CS:5DF4  B106
        mov byte ptr [g_hero_state], 0          ; CS:5DF6  C606770300
        jmp player_sm_epilogue                  ; CS:5DFB  E99D00

pstate_04_spawn_idle:
        test byte ptr [g_input_bits], 8         ; CS:5DFE  F606820308
        jz loc_5E0F                             ; CS:5E03  740A
        mov byte ptr [g_hero_state], 2          ; CS:5E05  C606770302
        mov cl, 2                               ; CS:5E0A  B102
        jmp player_sm_epilogue                  ; CS:5E0C  E98C00
loc_5E0F:
        test byte ptr [g_input_bits], 4         ; CS:5E0F  F606820304
        jnz loc_5E19                            ; CS:5E14  7503
        jmp pstate_15_ladder_drop_chk           ; CS:5E16  E9B1F8
loc_5E19:
        mov byte ptr [g_hero_state], 3          ; CS:5E19  C606770303
        xor cl, cl                              ; CS:5E1E  32C9
        jmp short player_sm_epilogue            ; CS:5E20  EB79

; -----------------------------------------------------------------------------
; camera_scripted_pan  (CS:0x5E22-0x5E9A)
; Moves camera (g_cam_x, g_cam_y) toward scripted target (g_cam_target_x,
; g_cam_target_y) at flat +/-4 px/tick X and proportional halving Y.
; Ref: docs/camera-and-world-nav.md [PROVEN]
; -----------------------------------------------------------------------------
camera_scripted_pan:
        sub bp, bp                              ; CS:5E22  2BED
        mov dx, [g_cam_target_x]                ; CS:5E24  8B16EC02
        cmp dx, [g_cam_x]                       ; CS:5E28  3B160A00
        jz loc_5E53                             ; CS:5E2C  7425
        jg loc_5E37                             ; CS:5E2E  7F07
        sub word ptr [g_cam_x], 4               ; CS:5E30  832E0A0004
        jmp short loc_5E3C                      ; CS:5E35  EB05
loc_5E37:
        add word ptr [g_cam_x], 4               ; CS:5E37  83060A0004
loc_5E3C:
        mov dx, [g_cam_target_x]                ; CS:5E3C  8B16EC02
        cmp dx, [g_cam_x]                       ; CS:5E40  3B160A00
        jnz loc_5E54                            ; CS:5E44  750E
        mov ax, [g_cam_target_x]                ; CS:5E46  A1EC02
        mov [g_cam_x], ax                       ; CS:5E49  A30A00
        cmp byte ptr [g_cam_mode], 2            ; CS:5E4C  803E320002
        jg loc_5E54                             ; CS:5E51  7F01
loc_5E53:
        inc bp                                  ; CS:5E53  45
loc_5E54:
        mov dx, [g_cam_target_y]                ; CS:5E54  8B16EE02
        sub dx, [g_cam_y]                       ; CS:5E58  2B160C00
        jz loc_5E8B                             ; CS:5E5C  742D
        jg loc_5E6E                             ; CS:5E5E  7F0E
        sar dx, 1                               ; CS:5E60  D1FA
        jnz loc_5E68                            ; CS:5E62  7504
        dec word ptr [g_cam_y]                  ; CS:5E64  FF0E0C00
loc_5E68:
        add [g_cam_y], dx                       ; CS:5E68  01160C00
        jmp short loc_5E7A                      ; CS:5E6C  EB0C
loc_5E6E:
        sar dx, 1                               ; CS:5E6E  D1FA
        jnz loc_5E76                            ; CS:5E70  7504
        inc word ptr [g_cam_y]                  ; CS:5E72  FF060C00
loc_5E76:
        add [g_cam_y], dx                       ; CS:5E76  01160C00
loc_5E7A:
        mov dx, [g_cam_target_y]                ; CS:5E7A  8B16EE02
        cmp dx, [g_cam_y]                       ; CS:5E7E  3B160C00
        jnz loc_5E9A                            ; CS:5E82  7516
        cmp byte ptr [g_cam_mode], 2            ; CS:5E84  803E320002
        jg loc_5E9A                             ; CS:5E89  7F0F
loc_5E8B:
        or bp, bp                               ; CS:5E8B  0BED
        jz loc_5E9A                             ; CS:5E8D  740B
        cmp byte ptr [g_cam_mode], 4            ; CS:5E8F  803E320004
        jnl loc_5E9A                            ; CS:5E94  7D04
        inc byte ptr [g_cam_mode]               ; CS:5E96  FE063200
loc_5E9A:
        ret                                     ; CS:5E9A  C3

; -----------------------------------------------------------------------------
; player_sm_epilogue  (CS:0x5E9B-0x5FAA)
; Persists CL -> g_hero_anim_phase, runs planeb_event_probe, updates hero-follow
; camera (dead zones X in (80,208) flat 4px, Y in [32,80] half excess; world-3
; nudge latch DS:0x03D5), selects sprite = anim_base + sign_extend(CL) with
; 3 remaps (52->25, 54->35, 55->38), and calls draw_hero_sprite.
; Ref: docs/player-state-machine.md, docs/camera-and-world-nav.md [PROVEN]
; -----------------------------------------------------------------------------
player_sm_epilogue:
        mov [g_hero_anim_phase], cl             ; CS:5E9B  880E6B03
loc_5E9F:
        push cx                                 ; CS:5E9F  51
        call planeb_event_probe                 ; CS:5EA0  E80801
        pop cx                                  ; CS:5EA3  59
        mov ax, [g_hero_x]                      ; CS:5EA4  A17A01
        mov bx, [g_hero_y]                      ; CS:5EA7  8B1E7C01
        sub ax, [g_cam_x]                       ; CS:5EAB  2B060A00
        sub bx, [g_cam_y]                       ; CS:5EAF  2B1E0C00
        cmp byte ptr [g_cam_mode], 0            ; CS:5EB3  803E320000
        jz loc_5EC0                             ; CS:5EB8  7406
        call camera_scripted_pan                ; CS:5EBA  E865FF
        jmp loc_5F77                            ; CS:5EBD  E9B700
loc_5EC0:
        cmp ax, 50h                             ; CS:5EC0  3D5000
        jg loc_5ED4                             ; CS:5EC3  7F0F
        sub word ptr [g_cam_x], 4               ; CS:5EC5  832E0A0004
        jns loc_5EF1                            ; CS:5ECA  7925
        mov word ptr [g_cam_x], 0               ; CS:5ECC  C7060A000000
        jmp short loc_5EF1                      ; CS:5ED2  EB1D
loc_5ED4:
        mov dx, 140h                            ; CS:5ED4  BA4001
        sub dx, 70h                             ; CS:5ED7  83EA70
        cmp ax, dx                              ; CS:5EDA  3BC2
        jl loc_5EF1                             ; CS:5EDC  7C13
        add word ptr [g_cam_x], 4               ; CS:5EDE  83060A0004
        cmp word ptr [g_cam_x], 0EC0h           ; CS:5EE3  813E0A00C00E
        jl loc_5EF1                             ; CS:5EE9  7C06
        mov word ptr [g_cam_x], 0EC0h           ; CS:5EEB  C7060A00C00E
loc_5EF1:
        cmp byte ptr [g_world_num], 3           ; CS:5EF1  803E420003
        jnz loc_5F33                            ; CS:5EF6  753B
        cmp byte ptr [g_w3_cam_nudge_latch], 0  ; CS:5EF8  803ED50300
        jnz loc_5F26                            ; CS:5EFD  7527
        cmp byte ptr [g_sublevel], 0            ; CS:5EFF  803E430000
        jnz loc_5F33                            ; CS:5F04  752D
        cmp word ptr [g_hero_x], 340h           ; CS:5F06  813E7A014003
        jl loc_5F33                             ; CS:5F0C  7C25
        cmp word ptr [g_hero_x], 400h           ; CS:5F0E  813E7A010004
        jg loc_5F33                             ; CS:5F14  7F1D
        cmp word ptr [g_hero_y], 2A0h           ; CS:5F16  813E7C01A002
        jl loc_5F33                             ; CS:5F1C  7C15
        cmp word ptr [g_hero_y], 330h           ; CS:5F1E  813E7C013003
        jg loc_5F33                             ; CS:5F24  7F0D
loc_5F26:
        sub word ptr [g_cam_y], 4               ; CS:5F26  832E0C0004
        sub bx, 14h                             ; CS:5F2B  83EB14
        mov byte ptr [g_w3_cam_nudge_latch], 1  ; CS:5F2E  C606D50301
loc_5F33:
        cmp bx, 50h                             ; CS:5F33  83FB50
        jng loc_5F59                            ; CS:5F36  7E21
        mov dx, bx                              ; CS:5F38  8BD3
        sub dx, 50h                             ; CS:5F3A  83EA50
        sar dx, 1                               ; CS:5F3D  D1FA
        jnz loc_5F45                            ; CS:5F3F  7504
        inc word ptr [g_cam_y]                  ; CS:5F41  FF060C00
loc_5F45:
        add [g_cam_y], dx                       ; CS:5F45  01160C00
        cmp word ptr [g_cam_y], 360h            ; CS:5F49  813E0C006003
        jl loc_5F77                             ; CS:5F4F  7C26
        mov word ptr [g_cam_y], 360h            ; CS:5F51  C7060C006003
        jmp short loc_5F77                      ; CS:5F57  EB1E
loc_5F59:
        cmp bx, 20h                             ; CS:5F59  83FB20
        jnl loc_5F77                            ; CS:5F5C  7D19
        mov dx, 20h                             ; CS:5F5E  BA2000
        sub dx, bx                              ; CS:5F61  2BD3
        sar dx, 1                               ; CS:5F63  D1FA
        jnz loc_5F6B                            ; CS:5F65  7504
        dec word ptr [g_cam_y]                  ; CS:5F67  FF0E0C00
loc_5F6B:
        sub [g_cam_y], dx                       ; CS:5F6B  29160C00
        jns loc_5F77                            ; CS:5F6F  7906
        mov word ptr [g_cam_y], 0               ; CS:5F71  C7060C000000
loc_5F77:
        mov bl, [g_hero_state]                  ; CS:5F77  8A1E7703
        xor bh, bh                              ; CS:5F7B  32FF
        shl bx, 1                               ; CS:5F7D  D1E3
        shl bx, 1                               ; CS:5F7F  D1E3
        mov si, 0D818h                          ; CS:5F81  BE18D8
        mov al, cl                              ; CS:5F84  8AC1
        mov cx, [bx+si]                         ; CS:5F86  8B08
        cbw                                     ; CS:5F88  98
        add ax, cx                              ; CS:5F89  03C1
        cmp ax, 34h                             ; CS:5F8B  3D3400
        jnz loc_5F95                            ; CS:5F8E  7505
        mov ax, 19h                             ; CS:5F90  B81900
        jmp short loc_5FA7                      ; CS:5F93  EB12
loc_5F95:
        cmp ax, 36h                             ; CS:5F95  3D3600
        jnz loc_5F9F                            ; CS:5F98  7505
        mov ax, 23h                             ; CS:5F9A  B82300
        jmp short loc_5FA7                      ; CS:5F9D  EB08
loc_5F9F:
        cmp ax, 37h                             ; CS:5F9F  3D3700
        jnz loc_5FA7                            ; CS:5FA2  7503
        mov ax, 26h                             ; CS:5FA4  B82600
loc_5FA7:
        call draw_hero_sprite                   ; CS:5FA7  E89F00
        ret                                     ; CS:5FAA  C3

; -----------------------------------------------------------------------------
; planeb_event_probe / planeb_selector_dispatch  (CS:0x5FAB-0x6048)
; Probes plane-B cells covered by hero (val >= 3 -> event id into DS:0x932C).
; Dispatches 1-based selector via 12-entry table ss_planeb_selector_tbl (SS:3570).
; Ref: docs/triggers-and-difficulty.md [PROVEN]
; -----------------------------------------------------------------------------
planeb_event_probe:
        mov ax, [g_hero_x]                      ; CS:5FAB  A17A01
        mov bx, [g_hero_y]                      ; CS:5FAE  8B1E7C01
        add ax, 10h                             ; CS:5FB2  051000
        and ax, 0FFE0h                          ; CS:5FB5  25E0FF
        and bx, 0FFF0h                          ; CS:5FB8  83E3F0
        mov si, 5004h                           ; CS:5FBB  BE0450
        sar ax, 1                               ; CS:5FBE  D1F8
        sar ax, 1                               ; CS:5FC0  D1F8
        sar ax, 1                               ; CS:5FC2  D1F8
        sar ax, 1                               ; CS:5FC4  D1F8
        sar ax, 1                               ; CS:5FC6  D1F8
        shl bx, 1                               ; CS:5FC8  D1E3
        shl bx, 1                               ; CS:5FCA  D1E3
        shl bx, 1                               ; CS:5FCC  D1E3
        add si, ax                              ; CS:5FCE  03F0
        add si, bx                              ; CS:5FD0  03F3
        cmp byte ptr [si], 2                    ; CS:5FD2  803C02
        jna loc_5FDA                            ; CS:5FD5  7603
        call planeb_selector_dispatch           ; CS:5FD7  E84800
loc_5FDA:
        add si, 80h                             ; CS:5FDA  81C68000
        cmp byte ptr [si], 2                    ; CS:5FDE  803C02
        jna loc_5FE6                            ; CS:5FE1  7603
        call planeb_selector_dispatch           ; CS:5FE3  E83C00
loc_5FE6:
        add si, 80h                             ; CS:5FE6  81C68000
        cmp byte ptr [si], 2                    ; CS:5FEA  803C02
        jna loc_5FF2                            ; CS:5FED  7603
        call planeb_selector_dispatch           ; CS:5FEF  E83000
loc_5FF2:
        mov ax, [g_hero_x]                      ; CS:5FF2  A17A01
        and ax, 1Fh                             ; CS:5FF5  251F00
        cmp ax, 10h                             ; CS:5FF8  3D1000
        jl loc_6021                             ; CS:5FFB  7C24
        add si, 0FEFFh                          ; CS:5FFD  81C6FFFE
        cmp byte ptr [si], 2                    ; CS:6001  803C02
        jna loc_6009                            ; CS:6004  7603
        call planeb_selector_dispatch           ; CS:6006  E81900
loc_6009:
        add si, 80h                             ; CS:6009  81C68000
        cmp byte ptr [si], 2                    ; CS:600D  803C02
        jna loc_6015                            ; CS:6010  7603
        call planeb_selector_dispatch           ; CS:6012  E80D00
loc_6015:
        add si, 80h                             ; CS:6015  81C68000
        cmp byte ptr [si], 2                    ; CS:6019  803C02
        jna loc_6021                            ; CS:601C  7603
        call planeb_selector_dispatch           ; CS:601E  E80100
loc_6021:
        ret                                     ; CS:6021  C3

planeb_selector_dispatch:
        push si                                 ; CS:6022  56
        sub ah, ah                              ; CS:6023  2AE4
        mov al, [si]                            ; CS:6025  8A04
        sub al, 3                               ; CS:6027  2C03
        mov si, 932Ch                           ; CS:6029  BE2C93
        shl ax, 1                               ; CS:602C  D1E0
        shl ax, 1                               ; CS:602E  D1E0
        add si, ax                              ; CS:6030  03F0
        mov ax, [si]                            ; CS:6032  8B04
        or ax, ax                               ; CS:6034  0BC0
        js loc_6047                             ; CS:6036  780F
        jz loc_6047                             ; CS:6038  740D
        dec ax                                  ; CS:603A  48
        shl ax, 1                               ; CS:603B  D1E0
        mov di, 3570h                           ; CS:603D  BF7035
        add di, ax                              ; CS:6040  03F8
        mov ax, [ss:di]                         ; CS:6042  368B05
        call ax                                 ; CS:6045  FFD0
loc_6047:
        pop si                                  ; CS:6047  5E
        ret                                     ; CS:6048  C3

; -----------------------------------------------------------------------------
; draw_hero_sprite  (CS:0x6049-0x6068)
; Computes screen-relative hero coordinates against camera snapshot (DS:0x01AE/
; 0x01B0) and calls graphics export 1 (blit sprite).
; Ref: docs/player-state-machine.md [PROVEN]
; -----------------------------------------------------------------------------
draw_hero_sprite:
        mov cx, ax                              ; CS:6049  8BC8
        mov ax, [g_hero_x]                      ; CS:604B  A17A01
        sub ax, [g_hero_cam_snap_x]             ; CS:604E  2B06AE01
        mov bx, [g_hero_y]                      ; CS:6052  8B1E7C01
        sub bx, [g_hero_cam_snap_y]             ; CS:6056  2B1EB001
        mov [g_blit_x], ax                      ; CS:605A  A30400
        mov [g_blit_y], bx                      ; CS:605D  891E0600
        mov [g_blit_sprite_id], cx              ; CS:6061  890E0800
        call gfx_thunk_blit_spr1                ; CS:6065  E801D5
        ret                                     ; CS:6068  C3

CODE    ENDS
        END
