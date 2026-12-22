; =============================================================================
; asm/00_main_loop.asm
; GODS (DOS) — Entry, Main Tick Loop, Death/Respawn, HUD Overlay, Teleport Arrival
; Target: Borland TASM 2.0 (16-bit 8086 real mode, JUMPS /m)
; Source: game/GAME.EXE via analysis/disasm/cs_full.asm (linear = CS + 0x10000)
; =============================================================================
; RANGE: 0x0000-0x1044

        .8086
        JUMPS
        INCLUDE include/driver_api.inc
        INCLUDE include/constants.inc
        INCLUDE include/structs.inc

CODE    SEGMENT PUBLIC 'CODE'
        ASSUME CS:CODE


; -----------------------------------------------------------------------------
; game_entry  (CS:0x0000-0x006E)
; Entry point: initializes relocated DS/SS/SP, reads PSP:0x89 protection verdict,
; loads UNPACK/GFX/SND overlays, initializes callback/pointer tables, jumps to
; game_boot_assets (CS:0x2882).
; Ref: docs/execution-and-boot.md [PROVEN]
; -----------------------------------------------------------------------------
game_entry:
        mov ax, 0FFDh                           ; CS:0000  B8FD0F
        mov ds, ax                              ; CS:0003  8ED8
        mov ax, 1F3Dh                           ; CS:0005  B83D1F
        mov ss, ax                              ; CS:0008  8ED0
        mov ax, es                              ; CS:000A  8CC0
        mov [g_psp_seg], ax                     ; CS:000C  A38200
        mov al, [es:89h]                        ; CS:000F  26A08900
        sub al, 61h                             ; CS:0013  2C61
        mov [g_prot_verdict], al                ; CS:0015  A2E503
        mov ax, 400h                            ; CS:0018  B80004
        mov sp, ax                              ; CS:001B  8BE0
        xor ax, ax                              ; CS:001D  33C0
        mov byte ptr [ss:ss_atlas_mode_flag], 0FFh ; CS:001F  36C6061404FF
        mov byte ptr [g_new_game_flag], 1       ; CS:0025  C606910301
        mov word ptr [ss:ss_param_40a], 0C0h    ; CS:002A  36C7060A04C000
        mov byte ptr [g_init_val_3d6], 3        ; CS:0031  C606D60303
        mov [g_flag_3e6], al                    ; CS:0036  A2E603
        call io_load_unpack_overlay             ; CS:0039  E8BB28
        call io_load_gfx_driver                 ; CS:003C  E8C728
        call io_load_snd_driver                 ; CS:003F  E85E29
        call io_init_callbacks                  ; CS:0042  E85522
        mov si, 0AEC0h                          ; CS:0045  BEC0AE
        mov di, 0B000h                          ; CS:0048  BF00B0
        mov [si], di                            ; CS:004B  893C
        add si, 20h                             ; CS:004D  83C620
        mov cx, 9                               ; CS:0050  B90900
loc_0053:
        add di, 8Ch                             ; CS:0053  81C78C00
        mov [si], di                            ; CS:0057  893C
        add si, 20h                             ; CS:0059  83C620
        loop loc_0053                           ; CS:005C  E2F5
        xor al, al                              ; CS:005E  32C0
        mov [g_sublevel], al                    ; CS:0060  A24300
        mov [g_sublevel_b_flag], al             ; CS:0063  A28B03
        mov [g_shop_entry_flag], al             ; CS:0066  A28C03
        mov [g_flag_38d], al                    ; CS:0069  A28D03
        jmp game_boot_assets                    ; CS:006C  E91328

; -----------------------------------------------------------------------------
; main_tick  (CS:0x006F-0x0379)
; Level-entry prologue (CS:0x006F-0x0115) + main 15 Hz per-tick game loop.
; Arms SMC gates D211/DA62/D557, sets palette slot-1 override (0x0247), handles
; pause (P) and quit (ESC), runs barriers, projectiles, player SM, entities,
; HUD overlay, death check, and frame flip/sync.
; Ref: docs/execution-and-boot.md, docs/drivers-and-memory.md [PROVEN]
; -----------------------------------------------------------------------------
main_tick:
        call sub_2233                           ; CS:006F  E8C121
        call barrier_init_75EF                  ; CS:0072  E87A75
        call level_post_load_21C2               ; CS:0075  E84A21
        mov byte ptr [g_completion_flag], 0     ; CS:0078  C6067A0300
        mov byte ptr [g_boss_flag_380], 0       ; CS:007D  C606800300
        mov ax, 1                               ; CS:0082  B80100
        call gfx_thunk_pal_fade_out             ; CS:0085  E81535
        mov byte ptr [g_msg_active], 0          ; CS:0088  C606930300
        mov byte ptr [g_msg_priority_barrier], 0 ; CS:008D  C606940300
        call level_init_state                   ; CS:0092  E89F8B
        call event_tbl_unpack                   ; CS:0095  E8E837
        mov word ptr [g_loop_state_word], 0C4C5h ; CS:0098  C7068402C5C4
        mov byte ptr [g_guardian_gate], 0       ; CS:009E  C606340000
        mov al, 0C3h                            ; CS:00A3  B0C3
        mov [cs:smc_gate_D211], al              ; CS:00A5  2EA211D2  | SMC -> smc_gate_D211
        mov [cs:smc_gate_DA62], al              ; CS:00A9  2EA262DA  | SMC -> smc_gate_DA62
        mov [cs:smc_gate_D557], al              ; CS:00AD  2EA257D5  | SMC -> smc_gate_D557
        call sub_90E6                           ; CS:00B1  E83290
        call sub_9188                           ; CS:00B4  E8D190
        call obj_walk_1196                      ; CS:00B7  E8DC10
        call sub_1FD8                           ; CS:00BA  E81B1F
        cmp byte ptr [g_shop_entry_flag], 0     ; CS:00BD  803E8C0300
        jz loc_00D3                             ; CS:00C2  740F
        cmp byte ptr [g_world_num], 1           ; CS:00C4  803E420001
        jz loc_00CE                             ; CS:00C9  7403
        jmp shop_transition                     ; CS:00CB  E97505
loc_00CE:
        mov byte ptr [g_shop_entry_flag], 0     ; CS:00CE  C6068C0300
loc_00D3:
        mov al, [g_world_num]                   ; CS:00D3  A04200
        dec al                                  ; CS:00D6  FEC8
        CALL_SND SND_SELECT_MUSIC_CTX           ; CS:00D8  36FF1E2653  | SS:5326h
        call io_wait_tick_235B                  ; CS:00DD  E87B22
        call gfx_erase_msg_strip                ; CS:00E0  E81F45
        mov word ptr [ss:ss_param_40a], 0A0h    ; CS:00E3  36C7060A04A000
        call sub_921B                           ; CS:00EA  E82E91
        call sub_921B                           ; CS:00ED  E82B91
        call gfx_thunk_frame_sync               ; CS:00F0  E8B534
        call snd_stop_loops_thunk               ; CS:00F3  E8DA21
        push ax                                 ; CS:00F6  50
        mov ax, 7F12h                           ; CS:00F7  B8127F
        call snd_play_sfx_thunk                 ; CS:00FA  E8CD21
        pop ax                                  ; CS:00FD  58
        mov si, 43Eh                            ; CS:00FE  BE3E04
        mov word ptr [g_level_pal_slot1], 247h  ; CS:0101  C70640044702
        mov word ptr [si], 0                    ; CS:0107  C7040000
        mov ax, 1                               ; CS:010B  B80100
        call gfx_thunk_pal_fade_in              ; CS:010E  E88534
loc_0111:
        mov byte ptr [g_new_game_flag], 0       ; CS:0111  C606910300
        mov byte ptr [g_music_delay_cnt], 1Eh   ; CS:0116  C606E8031E
loc_011B:
        inc byte ptr [g_music_delay_cnt]        ; CS:011B  FE06E803
        mov word ptr [ss:ss_param_40a], 0A0h    ; CS:011F  36C7060A04A000
        cmp word ptr [g_sfx_loop_timer], 0      ; CS:0126  833E720100
        jz loc_0137                             ; CS:012B  740A
        push ax                                 ; CS:012D  50
        mov ax, 280h                            ; CS:012E  B88002
        call snd_play_sfx_thunk                 ; CS:0131  E89621
        pop ax                                  ; CS:0134  58
        jmp short loc_013C                      ; CS:0135  EB05
loc_0137:
        mov al, 80h                             ; CS:0137  B080
        call snd_stop_sfx_thunk                 ; CS:0139  E89A21
loc_013C:
        dec byte ptr [g_music_delay_cnt]        ; CS:013C  FE0EE803
        jz loc_014A                             ; CS:0140  7408
        jns loc_0154                            ; CS:0142  7910
        inc byte ptr [g_music_delay_cnt]        ; CS:0144  FE06E803
        jmp short loc_0154                      ; CS:0148  EB0A
loc_014A:
        mov al, 80h                             ; CS:014A  B080
        call loc_0370                           ; CS:014C  E82102
        CALL_SND SND_MUSIC_ON                   ; CS:014F  36FF1E0E53  | SS:530Eh
loc_0154:
        call title_menu_draw                    ; CS:0154  E82630
        call io_poll_input                      ; CS:0157  E8C322
        cmp byte ptr [g_pause_or_quit_req], 0   ; CS:015A  803EBD0300
        jz loc_0172                             ; CS:015F  7411
        js loc_0172                             ; CS:0161  780F
        cmp byte ptr [g_input_bits], 0FFh       ; CS:0163  803E8203FF
        jnz loc_0172                            ; CS:0168  7508
        mov byte ptr [g_pause_or_quit_req], 0   ; CS:016A  C606BD0300
        jmp loc_0996                            ; CS:016F  E92408
loc_0172:
        not byte ptr [g_tick_flip]              ; CS:0172  F6166C03
        inc byte ptr [g_tick_toggle]            ; CS:0176  FE066D03
        cmp byte ptr [g_tick_toggle], 2         ; CS:017A  803E6D0302
        jl loc_0186                             ; CS:017F  7C05
        mov byte ptr [g_tick_toggle], 0         ; CS:0181  C6066D0300
loc_0186:
        dec word ptr [g_invuln_timer]           ; CS:0186  FF0EFA02
        jns loc_0192                            ; CS:018A  7906
        mov word ptr [g_invuln_timer], 0        ; CS:018C  C706FA020000
loc_0192:
        cmp word ptr [174h], 0                  ; CS:0192  833E740100
        jz loc_019D                             ; CS:0197  7404
        dec word ptr [174h]                     ; CS:0199  FF0E7401
loc_019D:
        test byte ptr [g_input_bits], 80h       ; CS:019D  F606820380
        jnz loc_01A9                            ; CS:01A2  7505
        mov byte ptr [351h], 0                  ; CS:01A4  C606510300
loc_01A9:
        mov ax, [g_money_lo]                    ; CS:01A9  A19401
        mov dx, [g_money_hi]                    ; CS:01AC  8B169601
        mov [272h], ax                          ; CS:01B0  A37202
        mov [274h], dx                          ; CS:01B3  89167402
        mov ax, [g_hero_hp]                     ; CS:01B7  A19201
        mov [1ACh], ax                          ; CS:01BA  A3AC01
        cmp word ptr [g_hero_hp_bar], 0         ; CS:01BD  833E9A0100
        jns loc_01C7                            ; CS:01C2  7903
        jmp player_death_driver                 ; CS:01C4  E9F407
loc_01C7:
        jnz loc_01CC                            ; CS:01C7  7503
        jmp player_death_driver                 ; CS:01C9  E9EF07
loc_01CC:
        call 0ACF6h                             ; CS:01CC  E827AB
        cmp word ptr [2D2h], 0                  ; CS:01CF  833ED20200
        jz loc_01D9                             ; CS:01D4  7403
        call loc_050C                           ; CS:01D6  E83303
loc_01D9:
        call 3562h                              ; CS:01D9  E88633
        call 4222h                              ; CS:01DC  E84340
        call smc_gate_7500                      ; CS:01DF  E81E73
        call smc_gate_CC67                      ; CS:01E2  E882CA
        cmp byte ptr [g_guardian_gate], 0       ; CS:01E5  803E340000
        jz loc_01F2                             ; CS:01EA  7406
        mov si, [286h]                          ; CS:01EC  8B368602
        call si                                 ; CS:01F0  FFD6
loc_01F2:
        call smc_gate_767A                      ; CS:01F2  E88574
        cmp byte ptr [g_world_num], 2           ; CS:01F5  803E420002
        jz loc_0203                             ; CS:01FA  7407
        cmp byte ptr [g_guardian_gate], 1       ; CS:01FC  803E340001
        jz loc_020F                             ; CS:0201  740C
loc_0203:
        call 1187h                              ; CS:0203  E8810F
        call destructible_update                ; CS:0206  E82912
        call 0BF80h                             ; CS:0209  E874BD
        call 132Dh                              ; CS:020C  E81E11
loc_020F:
        call projectiles_tick                   ; CS:020F  E84392
        call 0A4C1h                             ; CS:0212  E8ACA2
        call 0C08Eh                             ; CS:0215  E876BE
        mov word ptr [1D2h], 8C54h              ; CS:0218  C706D201548C
        mov byte ptr [33Ch], 0FFh               ; CS:021E  C6063C03FF
        call smc_gate_AD88                      ; CS:0223  E862AB
        cmp byte ptr [g_guardian_gate], 0       ; CS:0226  803E340000
        jnz loc_023C                            ; CS:022B  750F
        call 0B1C2h                             ; CS:022D  E892AF
        call smc_gate_B3CE                      ; CS:0230  E89BB1
        call smc_gate_B4E7                      ; CS:0233  E8B1B2
        call 1280h                              ; CS:0236  E84710
        call 3CC7h                              ; CS:0239  E88B3A
loc_023C:
        mov ax, [g_cam_x]                       ; CS:023C  A10A00
        mov [g_hero_cam_snap_x], ax             ; CS:023F  A3AE01
        mov ax, [g_cam_y]                       ; CS:0242  A10C00
        mov [g_hero_cam_snap_y], ax             ; CS:0245  A3B001
        cmp byte ptr [g_player_gate], 0         ; CS:0248  803E630300
        js loc_0254                             ; CS:024D  7805
        call loc_06B0                           ; CS:024F  E85E04
        jmp short loc_0257                      ; CS:0252  EB03
loc_0254:
        call player_state_machine               ; CS:0254  E83C47
loc_0257:
        mov ax, [g_cam_x]                       ; CS:0257  A10A00
        mov [26Eh], ax                          ; CS:025A  A36E02
        mov ax, [g_cam_y]                       ; CS:025D  A10C00
        mov [270h], ax                          ; CS:0260  A37002
        mov ax, [g_hero_cam_snap_x]             ; CS:0263  A1AE01
        mov [g_cam_x], ax                       ; CS:0266  A30A00
        mov ax, [g_hero_cam_snap_y]             ; CS:0269  A1B001
        mov [g_cam_y], ax                       ; CS:026C  A30C00
        call 0A931h                             ; CS:026F  E8BFA6
        cmp byte ptr [g_guardian_gate], 0       ; CS:0272  803E340000
        jnz loc_02A5                            ; CS:0277  752C
        call smc_gate_835C                      ; CS:0279  E8E080
        call 402Bh                              ; CS:027C  E8AC3D
        call smc_gate_894D                      ; CS:027F  E8CB86
        call smc_gate_8687                      ; CS:0282  E80284
        call smc_gate_ED15                      ; CS:0285  E88DEA
        call smc_gate_071D                      ; CS:0288  E89204
        call smc_gate_DF39                      ; CS:028B  E8ABDC
        call 0B0EFh                             ; CS:028E  E85EAE
        call smc_gate_8B56                      ; CS:0291  E8C288
        call 0B987h                             ; CS:0294  E8F0B6
        call 7CBDh                              ; CS:0297  E8237A
        call 7B68h                              ; CS:029A  E8CB78
        call smc_gate_7F5C                      ; CS:029D  E8BC7C
        call 810Dh                              ; CS:02A0  E86A7E
        jmp short loc_02B1                      ; CS:02A3  EB0C
loc_02A5:
        mov si, [g_loop_state_word]             ; CS:02A5  8B368402
        call si                                 ; CS:02A9  FFD6
        call smc_gate_D211                      ; CS:02AB  E863CF
        call smc_gate_DA62                      ; CS:02AE  E8B1D7
loc_02B1:
        call smc_gate_D557                      ; CS:02B1  E8A3D2
        call 1F73h                              ; CS:02B4  E8BC1C
        call 0C149h                             ; CS:02B7  E88FBE
        call 205Eh                              ; CS:02BA  E8A11D
        call 0DC37h                             ; CS:02BD  E877D9
        call inv_panel_draw                     ; CS:02C0  E8971C
        call 1E1Ah                              ; CS:02C3  E8541B
        call health_bar_chase                   ; CS:02C6  E8360B
        call hud_draw_health_bar                ; CS:02C9  E8AB0B
        call hud_draw_lives                     ; CS:02CC  E8E207
        call hud_check_money_dirty              ; CS:02CF  E84F08
        call hud_draw_money                     ; CS:02D2  E86B08
        call smc_gate_D9CA                      ; CS:02D5  E8F2D6
        call hud_draw_score                     ; CS:02D8  E8E408
        call 4569h                              ; CS:02DB  E88B42
        call 2274h                              ; CS:02DE  E8931F
        call loc_0F4D                           ; CS:02E1  E8690C
        mov ax, [26Eh]                          ; CS:02E4  A16E02
        mov [g_cam_x], ax                       ; CS:02E7  A30A00
        mov ax, [270h]                          ; CS:02EA  A17002
        mov [g_cam_y], ax                       ; CS:02ED  A30C00
        cmp byte ptr [g_exit_pending], 0        ; CS:02F0  803E6A0300
        jz loc_030A                             ; CS:02F5  7413
        mov word ptr [ss:ss_param_40a], 0C0h    ; CS:02F7  36C7060A04C000
        call level_tally_screen                 ; CS:02FE  E85262
        mov word ptr [ss:ss_param_40a], 0A0h    ; CS:0301  36C7060A04A000
        jmp short loc_0310                      ; CS:0308  EB06
loc_030A:
        mov al, [g_init_val_3d6]                ; CS:030A  A0D603
        call gfx_thunk_frame_flip               ; CS:030D  E89D32
loc_0310:
        cmp byte ptr [g_player_gate], 0         ; CS:0310  803E630300
        js loc_031A                             ; CS:0315  7803
        jmp loc_05BA                            ; CS:0317  E9A002
loc_031A:
        cmp byte ptr [g_guardian_setup_flag], 0 ; CS:031A  803E5C0300
        jz loc_0324                             ; CS:031F  7403
        jmp guardian_fight_setup                ; CS:0321  E90002
loc_0324:
        cmp byte ptr [g_tele_pending], 0        ; CS:0324  803E700300
        jz loc_032E                             ; CS:0329  7403
        jmp teleport_or_exit_arrive             ; CS:032B  E97E0C
loc_032E:
        cmp byte ptr [34Ah], 0                  ; CS:032E  803E4A0300
        jnz game_completion_screen              ; CS:0333  7545
        call 2503h                              ; CS:0335  E8CB21
        jnc loc_0349                            ; CS:0338  730F
        cmp al, 1Bh                             ; CS:033A  3C1B
        jnz loc_0341                            ; CS:033C  7503
        jmp loc_0996                            ; CS:033E  E95506
loc_0341:
        cmp al, 70h                             ; CS:0341  3C70
        jz loc_0357                             ; CS:0343  7412
        cmp al, 50h                             ; CS:0345  3C50
        jz loc_0357                             ; CS:0347  740E
loc_0349:
        call 24F0h                              ; CS:0349  E8A421
        jmp loc_013C                            ; CS:034C  E9EDFD
        xor byte ptr [g_init_val_3d6], 1        ; CS:034F  8036D60301
        jmp loc_013C                            ; CS:0354  E9E5FD
loc_0357:
        mov byte ptr [g_flag_3ac], 0            ; CS:0357  C606AC0300
        call 2503h                              ; CS:035C  E8A421
        jnc loc_0357                            ; CS:035F  73F6
        cmp al, 20h                             ; CS:0361  3C20
        jnz loc_036D                            ; CS:0363  7508
        mov byte ptr [g_flag_3ac], 1            ; CS:0365  C606AC0301
        jmp loc_013C                            ; CS:036A  E9CFFD
loc_036D:
        jmp loc_013C                            ; CS:036D  E9CCFD
loc_0370:
        cmp byte ptr [g_world_num], 2           ; CS:0370  803E420002
        jnz loc_0379                            ; CS:0375  7502
        sub al, 14h                             ; CS:0377  2C14
loc_0379:
        ret                                     ; CS:0379  C3

; -----------------------------------------------------------------------------
; game_completion_screen  (CS:0x037A-0x0523)
; World-4 guardian completion sequence / ending crawl & restart setup.
; Ref: docs/guardians.md [PROVEN]
; -----------------------------------------------------------------------------
game_completion_screen:
        mov byte ptr [34Ah], 0                  ; CS:037A  C6064A0300
        mov ax, 1                               ; CS:037F  B80100
        call gfx_thunk_pal_fade_out             ; CS:0382  E81832
        mov byte ptr [g_fine_scroll_phase], 0   ; CS:0385  C606330000
        mov dx, 0EB0Ah                          ; CS:038A  BA0AEB
        mov byte ptr [ss:ss_atlas_mode_flag], 0FFh ; CS:038D  36C6061404FF
        mov ax, [g_atlas_desc_ptr]              ; CS:0393  A13401
        push ax                                 ; CS:0396  50
        mov ax, [g_atlas_arg1]                  ; CS:0397  A13201
        push ax                                 ; CS:039A  50
        mov ax, [g_atlas_arg0]                  ; CS:039B  A13001
        push ax                                 ; CS:039E  50
        mov ax, 43Eh                            ; CS:039F  B83E04
        push ax                                 ; CS:03A2  50
        push dx                                 ; CS:03A3  52
        mov bp, sp                              ; CS:03A4  8BEC
        call gfx_load_atlas_thunk               ; CS:03A6  E8991F
        add sp, 0Ah                             ; CS:03A9  83C40A
        mov byte ptr [g_sprite_overlay_latch], 4 ; CS:03AC  C6068A0304
        mov ax, 251Bh                           ; CS:03B1  B81B25
        mov es, ax                              ; CS:03B4  8EC0
        sub bx, bx                              ; CS:03B6  2BDB
        mov dx, 0EAFFh                          ; CS:03B8  BAFFEA
        call io_load_dcl_asset                  ; CS:03BB  E8C021
        call loc_04B0                           ; CS:03BE  E8EF00
        call gfx_thunk_pal_blank                ; CS:03C1  E8C931
        call 3588h                              ; CS:03C4  E8C131
        call gfx_thunk_frame_sync               ; CS:03C7  E8DE31
        call gfx_thunk_copy_vis                 ; CS:03CA  E8D531
        mov di, 0DCEh                           ; CS:03CD  BFCE0D
        push ds                                 ; CS:03D0  1E
        pop es                                  ; CS:03D1  07
        mov si, 2                               ; CS:03D2  BE0200
        mov ax, 251Bh                           ; CS:03D5  B81B25
        mov ds, ax                              ; CS:03D8  8ED8
        mov cx, 10h                             ; CS:03DA  B91000
loc_03DD:
        lodsw                                   ; CS:03DD  AD
        xchg al, ah                             ; CS:03DE  86C4
        stosw                                   ; CS:03E0  AB
        loop loc_03DD                           ; CS:03E1  E2FA
        push es                                 ; CS:03E3  06
        pop ds                                  ; CS:03E4  1F
        push word ptr [g_world_num]             ; CS:03E5  FF364200
        mov byte ptr [g_world_num], 6           ; CS:03E9  C606420006
        mov si, 0DCEh                           ; CS:03EE  BECE0D
        mov ax, 1                               ; CS:03F1  B80100
        call gfx_thunk_pal_fade_in              ; CS:03F4  E89F31
        pop word ptr [g_world_num]              ; CS:03F7  8F064200
        sub ax, ax                              ; CS:03FB  2BC0
        mov [g_rng_state_a], ax                 ; CS:03FD  A31E01
        mov di, 0EF58h                          ; CS:0400  BF58EF
        mov cx, 8                               ; CS:0403  B90800
loc_0406:
        push cx                                 ; CS:0406  51
        push di                                 ; CS:0407  57
        call loc_04B0                           ; CS:0408  E8A500
        pop di                                  ; CS:040B  5F
        mov si, [di]                            ; CS:040C  8B35
        add di, 2                               ; CS:040E  83C702
        push di                                 ; CS:0411  57
        mov bx, 0Ch                             ; CS:0412  BB0C00
        call loc_04C5                           ; CS:0415  E8AD00
        mov bx, 1Eh                             ; CS:0418  BB1E00
        pop di                                  ; CS:041B  5F
        mov si, [di]                            ; CS:041C  8B35
        add di, 2                               ; CS:041E  83C702
        push di                                 ; CS:0421  57
        call loc_04C5                           ; CS:0422  E8A000
        sub ax, ax                              ; CS:0425  2BC0
        call gfx_thunk_frame_flip               ; CS:0427  E88331
        pop di                                  ; CS:042A  5F
        pop cx                                  ; CS:042B  59
loc_042C:
        cmp byte ptr [39h], 0FAh                ; CS:042C  803E3900FA
        jc loc_042C                             ; CS:0431  72F9
        loop loc_0406                           ; CS:0433  E2D1
loc_0435:
        call io_poll_input                      ; CS:0435  E8E51F
        test byte ptr [g_input_bits], 80h       ; CS:0438  F606820380
        jz loc_0435                             ; CS:043D  74F6
        mov ax, 1                               ; CS:043F  B80100
        call gfx_thunk_pal_fade_out             ; CS:0442  E85831
        inc byte ptr [365h]                     ; CS:0445  FE066503
        cmp byte ptr [365h], 2                  ; CS:0449  803E650302
        jnl loc_0455                            ; CS:044E  7D05
        mov byte ptr [365h], 2                  ; CS:0450  C606650302
loc_0455:
        cmp byte ptr [365h], 4                  ; CS:0455  803E650304
        jl loc_0461                             ; CS:045A  7C05
        mov byte ptr [365h], 4                  ; CS:045C  C606650304
loc_0461:
        mov byte ptr [g_world_num], 1           ; CS:0461  C606420001
        mov byte ptr [g_sublevel], 0            ; CS:0466  C606430000
        mov al, 0FFh                            ; CS:046B  B0FF
        mov [71h], al                           ; CS:046D  A27100
        mov [70h], al                           ; CS:0470  A27000
        call 914Ch                              ; CS:0473  E8D68C
        call 95B5h                              ; CS:0476  E83C91
        inc byte ptr [g_new_game_flag]          ; CS:0479  FE069103
        call 0C440h                             ; CS:047D  E8C0BF
        mov byte ptr [g_new_game_flag], 0       ; CS:0480  C606910300
        sub ax, ax                              ; CS:0485  2BC0
        mov [g_money_lo], ax                    ; CS:0487  A39401
        mov [g_money_hi], ax                    ; CS:048A  A39601
        mov al, 3                               ; CS:048D  B003
        mov [g_inv_sel_shown], al               ; CS:048F  A26603
        mov [g_inv_sel_pending], al             ; CS:0492  A26703
        mov ax, 0FFFFh                          ; CS:0495  B8FFFF
        mov [g_inv_slot0], ax                   ; CS:0498  A37E01
        mov [g_inv_slot1], ax                   ; CS:049B  A38001
        mov [g_inv_slot2], ax                   ; CS:049E  A38201
        mov [g_inv_slot3], ax                   ; CS:04A1  A38401
        call inv_panel_mark_dirty               ; CS:04A4  E8E71D
        mov byte ptr [cs:smc_gate_CC67], 0C3h   ; CS:04A7  2EC60667CCC3  | SMC -> smc_gate_CC67
        jmp level_load_all                      ; CS:04AD  E98725
loc_04B0:
        mov ax, [g_vram_page_seg]               ; CS:04B0  A10000
        mov es, ax                              ; CS:04B3  8EC0
        mov ax, 251Bh                           ; CS:04B5  B81B25
        push ds                                 ; CS:04B8  1E
        mov ds, ax                              ; CS:04B9  8ED8
        sub di, di                              ; CS:04BB  2BFF
        mov si, 22h                             ; CS:04BD  BE2200
        call gfx_thunk_st_to_ega                ; CS:04C0  E8B030
        pop ds                                  ; CS:04C3  1F
        ret                                     ; CS:04C4  C3
loc_04C5:
        mov ax, si                              ; CS:04C5  8BC6
        mov dx, 0FFF8h                          ; CS:04C7  BAF8FF
loc_04CA:
        add dx, 4                               ; CS:04CA  83C204
        inc si                                  ; CS:04CD  46
        cmp byte ptr [si-1], 0                  ; CS:04CE  807CFF00
        jnz loc_04CA                            ; CS:04D2  75F6
        mov si, ax                              ; CS:04D4  8BF0
        mov ax, 0A0h                            ; CS:04D6  B8A000
        sub ax, dx                              ; CS:04D9  2BC2
        call loc_04DF                           ; CS:04DB  E80100
        ret                                     ; CS:04DE  C3
loc_04DF:
        mov cx, ax                              ; CS:04DF  8BC8
loc_04E1:
        lodsb                                   ; CS:04E1  AC
        cbw                                     ; CS:04E2  98
        or ax, ax                               ; CS:04E3  0BC0
        jnz loc_04EA                            ; CS:04E5  7503
        jmp 2273h                               ; CS:04E7  E9891D
loc_04EA:
        cmp ax, 20h                             ; CS:04EA  3D2000
        jz loc_0506                             ; CS:04ED  7417
        add ax, 1CBh                            ; CS:04EF  05CB01
        push si                                 ; CS:04F2  56
        push bx                                 ; CS:04F3  53
        push cx                                 ; CS:04F4  51
        mov [g_blit_x], cx                      ; CS:04F5  890E0400
        mov [g_blit_y], bx                      ; CS:04F9  891E0600
        mov [g_blit_sprite_id], ax              ; CS:04FD  A30800
        call gfx_thunk_blit_spr2                ; CS:0500  E86B30
        pop cx                                  ; CS:0503  59
        pop bx                                  ; CS:0504  5B
        pop si                                  ; CS:0505  5E
loc_0506:
        add cx, 8                               ; CS:0506  83C108
        jmp short loc_04E1                      ; CS:0509  EBD6
        ret                                     ; CS:050B  C3
loc_050C:
        mov al, [g_tick_flip]                   ; CS:050C  A06C03
        shl al, 1                               ; CS:050F  D0E0
        shl al, 1                               ; CS:0511  D0E0
        cbw                                     ; CS:0513  98
        or ax, ax                               ; CS:0514  0BC0
        jnz loc_051B                            ; CS:0516  7503
        mov ax, 4                               ; CS:0518  B80400
loc_051B:
        add [g_cam_x], ax                       ; CS:051B  01060A00
        dec word ptr [2D2h]                     ; CS:051F  FF0ED202
        ret                                     ; CS:0523  C3

; -----------------------------------------------------------------------------
; guardian_fight_setup  (CS:0x0524-0x05D6)
; Per-world guardian fight entry (gated on g_guardian_setup_flag, DS:0x035C).
; Replaces PSTATUS with PSTAT3 (sets g_panel_is_stat3 = 1) and selects music 5.
; Ref: docs/drivers-and-memory.md, docs/guardians.md [PROVEN]
; -----------------------------------------------------------------------------
guardian_fight_setup:
        mov byte ptr [g_guardian_setup_flag], 0 ; CS:0524  C6065C0300
        cmp byte ptr [g_sprite_overlay_latch], 2 ; CS:0529  803E8A0302
        jnz loc_0533                            ; CS:052E  7503
        jmp loc_013C                            ; CS:0530  E909FC
loc_0533:
        CALL_SND SND_FADE_OUT                   ; CS:0533  36FF1E1253  | SS:5312h
        call io_dos_exit_sub                    ; CS:0538  E8E302
        mov dx, 2A2Ch                           ; CS:053B  BA2C2A
        mov byte ptr [ss:ss_atlas_mode_flag], 0FFh ; CS:053E  36C6061404FF
        mov ax, [g_atlas_desc_ptr]              ; CS:0544  A13401
        push ax                                 ; CS:0547  50
        mov ax, [g_atlas_arg1]                  ; CS:0548  A13201
        push ax                                 ; CS:054B  50
        mov ax, [g_atlas_arg0]                  ; CS:054C  A13001
        push ax                                 ; CS:054F  50
        mov ax, 43Eh                            ; CS:0550  B83E04
        push ax                                 ; CS:0553  50
        push dx                                 ; CS:0554  52
        mov bp, sp                              ; CS:0555  8BEC
        call gfx_load_atlas_thunk               ; CS:0557  E8E81D
        add sp, 0Ah                             ; CS:055A  83C40A
        mov word ptr [g_level_pal_buf], 0       ; CS:055D  C7063E040000
        mov word ptr [g_level_pal_slot1], 247h  ; CS:0563  C70640044702
        cmp byte ptr [g_world_num], 2           ; CS:0569  803E420002
        jnz loc_0581                            ; CS:056E  7511
        mov dx, 0EAE0h                          ; CS:0570  BAE0EA
        mov bx, 48E0h                           ; CS:0573  BBE048
        push ss                                 ; CS:0576  16
        pop es                                  ; CS:0577  07
        mov cx, 640h                            ; CS:0578  B94006
        call 27D1h                              ; CS:057B  E85322
        call 0D489h                             ; CS:057E  E808CF
loc_0581:
        cmp byte ptr [g_world_num], 4           ; CS:0581  803E420004
        jnz loc_0596                            ; CS:0586  750E
        mov dx, 0EAF3h                          ; CS:0588  BAF3EA
        push ss                                 ; CS:058B  16
        pop es                                  ; CS:058C  07
        mov bx, 4F20h                           ; CS:058D  BB204F
        call io_load_dcl_asset                  ; CS:0590  E8EB1F
        call 2213h                              ; CS:0593  E87D1C
loc_0596:
        mov byte ptr [g_sprite_overlay_latch], 2 ; CS:0596  C6068A0302
        mov byte ptr [g_panel_is_stat3], 1      ; CS:059B  C606E00301
        mov dx, 0EB1Bh                          ; CS:05A0  BA1BEB
        call load_panel_pi1_body                ; CS:05A3  E86324
        call 9020h                              ; CS:05A6  E8778A
        mov al, 5                               ; CS:05A9  B005
        CALL_SND SND_SELECT_MUSIC_CTX           ; CS:05AB  36FF1E2653  | SS:5326h
        mov al, 96h                             ; CS:05B0  B096
        CALL_SND SND_MUSIC_ON                   ; CS:05B2  36FF1E0E53  | SS:530Eh
        jmp loc_011B                            ; CS:05B7  E961FB
loc_05BA:
        cmp byte ptr [g_player_gate], 19h       ; CS:05BA  803E630319
        jnz loc_05C4                            ; CS:05BF  7503
        call sub_9026                           ; CS:05C1  E8628A
loc_05C4:
        dec byte ptr [g_player_gate]            ; CS:05C4  FE0E6303
        js loc_05CD                             ; CS:05C8  7803
        jmp loc_031A                            ; CS:05CA  E94DFD
loc_05CD:
        cmp byte ptr [g_sprite_overlay_latch], 1 ; CS:05CD  803E8A0301
        jz loc_060D                             ; CS:05D2  7439
        call io_dos_exit_sub                    ; CS:05D4  E84702

guardian_tick_sub:
        mov word ptr [25Eh], 1C2h               ; CS:05D7  C7065E02C201
        mov dx, 0EAACh                          ; CS:05DD  BAACEA
        mov byte ptr [ss:ss_atlas_mode_flag], 0FFh ; CS:05E0  36C6061404FF
        mov ax, [g_atlas_desc_ptr]              ; CS:05E6  A13401
        push ax                                 ; CS:05E9  50
        mov ax, [g_atlas_arg1]                  ; CS:05EA  A13201
        push ax                                 ; CS:05ED  50
        mov ax, [g_atlas_arg0]                  ; CS:05EE  A13001
        push ax                                 ; CS:05F1  50
        mov ax, 172Eh                           ; CS:05F2  B82E17
        push ax                                 ; CS:05F5  50
        push dx                                 ; CS:05F6  52
        mov bp, sp                              ; CS:05F7  8BEC
        call gfx_load_atlas_thunk               ; CS:05F9  E8461D
        add sp, 0Ah                             ; CS:05FC  83C40A
        mov word ptr [g_level_pal_buf], 0       ; CS:05FF  C7063E040000
        call gfx_erase_msg_strip                ; CS:0605  E8FA3F
        mov byte ptr [g_sprite_overlay_latch], 1 ; CS:0608  C6068A0301
loc_060D:
        mov si, 0E91Ah                          ; CS:060D  BE1AE9
        mov al, [g_world_num]                   ; CS:0610  A04200
        dec al                                  ; CS:0613  FEC8
        add al, al                              ; CS:0615  02C0
        add al, [g_guardian_phase]              ; CS:0617  02065D03
        cbw                                     ; CS:061B  98
        add ax, ax                              ; CS:061C  03C0
        add si, ax                              ; CS:061E  03F0
        add ax, ax                              ; CS:0620  03C0
        add si, ax                              ; CS:0622  03F0
        lodsw                                   ; CS:0624  AD
        mov [266h], ax                          ; CS:0625  A36602
        lodsw                                   ; CS:0628  AD
        mov [268h], ax                          ; CS:0629  A36802
        lodsw                                   ; CS:062C  AD
        mov [26Ah], ax                          ; CS:062D  A36A02
        inc byte ptr [g_guardian_phase]         ; CS:0630  FE065D03
        mov word ptr [26Ch], 0                  ; CS:0634  C7066C020000

smc_gate_063A:
        mov byte ptr [cs:smc_gate_071D], 90h    ; CS:063A  2EC6061D0790  | SMC -> smc_gate_071D
        jmp loc_031A                            ; CS:0640  E9D7FC

; -----------------------------------------------------------------------------
; shop_transition  (CS:0x0643-0x081D)
; Saves/patches smc_gate_063A, enters shop screen flow, toggles smc_gate_071D.
; Ref: docs/shop.md, docs/drivers-and-memory.md
; -----------------------------------------------------------------------------
shop_transition:
        mov ax, 3880h                           ; CS:0643  B88038
        mov [g_money_lo], ax                    ; CS:0646  A39401
        mov word ptr [g_money_hi], 1            ; CS:0649  C70696010100
        mov byte ptr [g_guardian_phase], 0      ; CS:064F  C6065D0300
        mov al, [cs:smc_gate_063A]              ; CS:0654  2EA03A06  | SMC -> smc_gate_063A
        push ax                                 ; CS:0658  50
        mov byte ptr [cs:smc_gate_063A], 0C3h   ; CS:0659  2EC6063A06C3  | SMC -> smc_gate_063A
        call guardian_tick_sub                  ; CS:065F  E875FF
        pop ax                                  ; CS:0662  58
        mov [cs:smc_gate_063A], al              ; CS:0663  2EA23A06  | SMC -> smc_gate_063A
        mov word ptr [cs:smc_patch_6DF1], 696h  ; CS:0667  2EC706F16D9606  | SMC -> smc_patch_6DF1
        mov byte ptr [g_guardian_phase], 0      ; CS:066E  C6065D0300
        mov ax, [g_money_lo]                    ; CS:0673  A19401
        mov [254h], ax                          ; CS:0676  A35402
        mov ax, [g_money_hi]                    ; CS:0679  A19601
        mov [256h], ax                          ; CS:067C  A35602
        sub al, al                              ; CS:067F  2AC0
        mov [385h], al                          ; CS:0681  A28503
        mov [33Ah], al                          ; CS:0684  A23A03
        mov [339h], al                          ; CS:0687  A23903
        mov word ptr [258h], 0FFFFh             ; CS:068A  C7065802FFFF
        mov [g_msg_active], al                  ; CS:0690  A29303
        jmp sub_6C19                            ; CS:0693  E98365
        mov word ptr [cs:smc_patch_6DF1], 11Bh  ; CS:0696  2EC706F16D1B01  | SMC -> smc_patch_6DF1
        mov byte ptr [g_shop_entry_flag], 0     ; CS:069D  C6068C0300
        call snd_stop_loops_thunk               ; CS:06A2  E82B1C
        push ax                                 ; CS:06A5  50
        mov ax, 7F12h                           ; CS:06A6  B8127F
        call snd_play_sfx_thunk                 ; CS:06A9  E81E1C
        pop ax                                  ; CS:06AC  58
        jmp loc_0111                            ; CS:06AD  E961FA
loc_06B0:
        mov si, 0E91Ah                          ; CS:06B0  BE1AE9
        mov al, [g_world_num]                   ; CS:06B3  A04200
        dec al                                  ; CS:06B6  FEC8
        add al, al                              ; CS:06B8  02C0
        add al, [g_guardian_phase]              ; CS:06BA  02065D03
        cbw                                     ; CS:06BE  98
        add ax, ax                              ; CS:06BF  03C0
        add si, ax                              ; CS:06C1  03F0
        add ax, ax                              ; CS:06C3  03C0
        add si, ax                              ; CS:06C5  03F0
        cmp word ptr [si+4], 0                  ; CS:06C7  837C0400
        js loc_06E7                             ; CS:06CB  781A
        cmp byte ptr [g_hero_state], 0          ; CS:06CD  803E770300
        jnz loc_06DB                            ; CS:06D2  7507
        cmp byte ptr [g_hero_anim_phase], 2     ; CS:06D4  803E6B0302
        jz loc_0716                             ; CS:06D9  743B
loc_06DB:
        mov byte ptr [g_input_bits], 0          ; CS:06DB  C606820300
        or byte ptr [g_input_bits], 4           ; CS:06E0  800E820304
        jmp short loc_06FF                      ; CS:06E5  EB18
loc_06E7:
        cmp byte ptr [g_hero_state], 1          ; CS:06E7  803E770301
        jnz loc_06F5                            ; CS:06EC  7507
        cmp byte ptr [g_hero_anim_phase], 2     ; CS:06EE  803E6B0302
        jz loc_0716                             ; CS:06F3  7421
loc_06F5:
        mov byte ptr [g_input_bits], 0          ; CS:06F5  C606820300
        or byte ptr [g_input_bits], 8           ; CS:06FA  800E820308
loc_06FF:
        mov si, 0D818h                          ; CS:06FF  BE18D8
        mov cl, [g_hero_anim_phase]             ; CS:0702  8A0E6B03
        mov al, [g_hero_state]                  ; CS:0706  A07703
        sub ah, ah                              ; CS:0709  2AE4
        shl ax, 1                               ; CS:070B  D1E0
        shl ax, 1                               ; CS:070D  D1E0
        add si, ax                              ; CS:070F  03F0
        mov ax, [si+2]                          ; CS:0711  8B4402
        jmp ax                                  ; CS:0714  FFE0
loc_0716:
        mov cl, [g_hero_anim_phase]             ; CS:0716  8A0E6B03
        jmp player_sm_epilogue                  ; CS:071A  E97E57

smc_gate_071D:
        ret                                     ; CS:071D  C3
        mov ax, [266h]                          ; CS:071E  A16602
        mov bx, [268h]                          ; CS:0721  8B1E6802
        mov cx, [26Ah]                          ; CS:0725  8B0E6A02
        cmp byte ptr [g_tick_flip], 0           ; CS:0729  803E6C0300
        jz loc_078C                             ; CS:072E  745C
        shl cx, 1                               ; CS:0730  D1E1
        add ax, cx                              ; CS:0732  03C1
        shl cx, 1                               ; CS:0734  D1E1
        add ax, cx                              ; CS:0736  03C1
        mov dx, ax                              ; CS:0738  8BD0
        and dx, 1Fh                             ; CS:073A  83E21F
        cmp dx, 4                               ; CS:073D  83FA04
        jng loc_0747                            ; CS:0740  7E05
        cmp dx, 1Ch                             ; CS:0742  83FA1C
        jl loc_078C                             ; CS:0745  7C45
loc_0747:
        sar cx, 1                               ; CS:0747  D1F9
        sar cx, 1                               ; CS:0749  D1F9
        mov si, 5004h                           ; CS:074B  BE0450
        push ax                                 ; CS:074E  50
        push bx                                 ; CS:074F  53
        and bx, 0FFF0h                          ; CS:0750  83E3F0
        shl bx, 1                               ; CS:0753  D1E3
        shl bx, 1                               ; CS:0755  D1E3
        shl bx, 1                               ; CS:0757  D1E3
        add si, bx                              ; CS:0759  03F3
        and ax, 0FFE0h                          ; CS:075B  25E0FF
        sar ax, 1                               ; CS:075E  D1F8
        sar ax, 1                               ; CS:0760  D1F8
        sar ax, 1                               ; CS:0762  D1F8
        sar ax, 1                               ; CS:0764  D1F8
        sar ax, 1                               ; CS:0766  D1F8
        add si, ax                              ; CS:0768  03F0
        pop bx                                  ; CS:076A  5B
        pop ax                                  ; CS:076B  58
        add si, cx                              ; CS:076C  03F1
        cmp byte ptr [si], 1                    ; CS:076E  803C01
        jz loc_0788                             ; CS:0771  7415
        cmp byte ptr [si+80h], 1                ; CS:0773  80BC800001
        jz loc_0788                             ; CS:0778  740E
        cmp byte ptr [si+100h], 1               ; CS:077A  80BC000101
        jz loc_0788                             ; CS:077F  7407
        cmp byte ptr [si+180h], 1               ; CS:0781  80BC800101
        jz loc_078C                             ; CS:0786  7404
loc_0788:
        neg word ptr [26Ah]                     ; CS:0788  F71E6A02
loc_078C:
        mov [266h], ax                          ; CS:078C  A36602
        mov [268h], bx                          ; CS:078F  891E6802
        sub ax, [g_cam_x]                       ; CS:0793  2B060A00
        sub bx, [g_cam_y]                       ; CS:0797  2B1E0C00
        mov dx, [26Ch]                          ; CS:079B  8B166C02
        mov cx, [26Ah]                          ; CS:079F  8B0E6A02
        shl cx, 1                               ; CS:07A3  D1E1
        shl cx, 1                               ; CS:07A5  D1E1
        add cx, 4                               ; CS:07A7  83C104
        add cx, dx                              ; CS:07AA  03CA
        add cx, [25Eh]                          ; CS:07AC  030E5E02
        mov [g_blit_x], ax                      ; CS:07B0  A30400
        mov [g_blit_y], bx                      ; CS:07B3  891E0600
        mov [g_blit_sprite_id], cx              ; CS:07B7  890E0800
        call gfx_thunk_blit_spr1                ; CS:07BB  E8AB2D
        cmp byte ptr [g_tick_flip], 0           ; CS:07BE  803E6C0300
        jnz loc_07D9                            ; CS:07C3  7514
        inc word ptr [26Ch]                     ; CS:07C5  FF066C02
        and word ptr [26Ch], 7                  ; CS:07C9  83266C0207
        mov al, [26Ch]                          ; CS:07CE  A06C02
        cmp al, 2                               ; CS:07D1  3C02
        jz loc_07F7                             ; CS:07D3  7422
        cmp al, 6                               ; CS:07D5  3C06
        jz loc_07F7                             ; CS:07D7  741E
loc_07D9:
        mov ax, [266h]                          ; CS:07D9  A16602
        mov bx, [268h]                          ; CS:07DC  8B1E6802
        mov bp, 5                               ; CS:07E0  BD0500
        mov word ptr [1E2h], 20h                ; CS:07E3  C706E2012000
        mov word ptr [1E4h], 30h                ; CS:07E9  C706E4013000
        call 0AC59h                             ; CS:07EF  E867A4
        or bp, bp                               ; CS:07F2  0BED
        js loc_0801                             ; CS:07F4  780B
        ret                                     ; CS:07F6  C3
loc_07F7:
        push ax                                 ; CS:07F7  50
        mov ax, 20Eh                            ; CS:07F8  B80E02
        call snd_play_sfx_thunk                 ; CS:07FB  E8CC1A
        pop ax                                  ; CS:07FE  58
        jmp short loc_07D9                      ; CS:07FF  EBD8
loc_0801:
        cmp word ptr [g_sfx_loop_timer], 0      ; CS:0801  833E720100
        jnz loc_080D                            ; CS:0806  7505
        add word ptr [g_hero_hp], 5             ; CS:0808  8306920105
loc_080D:
        mov byte ptr [cs:smc_gate_071D], 0C3h   ; CS:080D  2EC6061D07C3  | SMC -> smc_gate_071D
        mov word ptr [ss:ss_param_40a], 0C0h    ; CS:0813  36C7060A04C000
        pop ax                                  ; CS:081A  58
        jmp 6BEDh                               ; CS:081B  E9CF63

io_dos_exit_sub:
        mov ah, 19h                             ; CS:081E  B419
        int 21h                                 ; CS:0820  CD21
        cmp al, 1                               ; CS:0822  3C01
        jg loc_0844                             ; CS:0824  7F1E
        call gfx_thunk_copy_vis                 ; CS:0826  E8792D
        mov si, 0ECF9h                          ; CS:0829  BEF9EC
        mov ax, 68h                             ; CS:082C  B86800
        mov bx, 28h                             ; CS:082F  BB2800
        call font_draw_godfont                  ; CS:0832  E8191A
        mov si, 0ED01h                          ; CS:0835  BE01ED
        mov ax, 40h                             ; CS:0838  B84000
        mov bx, 64h                             ; CS:083B  BB6400
        call font_draw_godfont                  ; CS:083E  E80D1A
        call gfx_thunk_frame_sync               ; CS:0841  E8642D
loc_0844:
        ret                                     ; CS:0844  C3

; -----------------------------------------------------------------------------
; player_respawn  (CS:0x0845-0x09BA)
; Recomputes respawn tile via 15-entry outward ring table ss_respawn_zone_tbl
; (SS:0x365A, stride 6, sentinel {0,0,0}), resets hero HP=24, state=4, camera
; (unless g_cam_mode != 0).
; Ref: docs/camera-and-world-nav.md [PROVEN]
; -----------------------------------------------------------------------------
player_respawn:
        mov ax, 1                               ; CS:0845  B80100
        call gfx_thunk_pal_fade_out             ; CS:0848  E8522D
        mov word ptr [g_hero_hp], 18h           ; CS:084B  C70692011800
        mov word ptr [g_hero_hp_bar], 1         ; CS:0851  C7069A010100
        mov word ptr [24Ch], 0FFFFh             ; CS:0857  C7064C02FFFF
        call 0A90Bh                             ; CS:085D  E8ABA0
        sub word ptr [19Ch], 0AAh               ; CS:0860  812E9C01AA00
        cmp byte ptr [g_guardian_gate], 0       ; CS:0866  803E340000
        jz loc_0873                             ; CS:086B  7406
        mov si, [288h]                          ; CS:086D  8B368802
        call si                                 ; CS:0871  FFD6
loc_0873:
        mov ax, [g_respawn_base_x]              ; CS:0873  A16E01
        mov bx, [g_respawn_base_y]              ; CS:0876  8B1E7001
        add ax, 10h                             ; CS:087A  051000
        add bx, 8                               ; CS:087D  83C308
        and ax, 0FFE0h                          ; CS:0880  25E0FF
        and bx, 0FFF0h                          ; CS:0883  83E3F0
        mov si, 5004h                           ; CS:0886  BE0450
        mov cx, ax                              ; CS:0889  8BC8
        mov dx, bx                              ; CS:088B  8BD3
        sar ax, 1                               ; CS:088D  D1F8
        sar ax, 1                               ; CS:088F  D1F8
        sar ax, 1                               ; CS:0891  D1F8
        sar ax, 1                               ; CS:0893  D1F8
        sar ax, 1                               ; CS:0895  D1F8
        shl bx, 1                               ; CS:0897  D1E3
        shl bx, 1                               ; CS:0899  D1E3
        shl bx, 1                               ; CS:089B  D1E3
        add si, ax                              ; CS:089D  03F0
        add si, bx                              ; CS:089F  03F3
        mov bp, 0Dh                             ; CS:08A1  BD0D00
        mov di, 365Ah                           ; CS:08A4  BF5A36
loc_08A7:
        mov bx, [ss:di]                         ; CS:08A7  368B1D
        cmp byte ptr [bx+si], 0FFh              ; CS:08AA  8038FF
        jz loc_08B5                             ; CS:08AD  7406
        add di, 6                               ; CS:08AF  83C706
        dec bp                                  ; CS:08B2  4D
        jns loc_08A7                            ; CS:08B3  79F2
loc_08B5:
        add cx, [ss:di+2]                       ; CS:08B5  36034D02
        add dx, [ss:di+4]                       ; CS:08B9  36035504
        mov [g_hero_x], cx                      ; CS:08BD  890E7A01
        mov [g_hero_y], dx                      ; CS:08C1  89167C01
        cmp byte ptr [g_cam_mode], 0            ; CS:08C5  803E320000
        jnz loc_08D6                            ; CS:08CA  750A
        mov ax, [g_hero_x]                      ; CS:08CC  A17A01
        mov bx, [g_hero_y]                      ; CS:08CF  8B1E7C01
        call camera_init_from_spawn             ; CS:08D3  E8B318
loc_08D6:
        mov byte ptr [g_hero_state], 4          ; CS:08D6  C606770304
        mov byte ptr [g_hero_anim_phase], 0     ; CS:08DB  C6066B0300
        mov word ptr [g_fall_damage_acc], 0     ; CS:08E0  C70676010000
        mov byte ptr [378h], 0                  ; CS:08E6  C606780300
        call obj_walk_1196                      ; CS:08EB  E8A808
        mov al, 1                               ; CS:08EE  B001
        CALL_SND SND_SET_VOLUME                 ; CS:08F0  36FF1E1653  | SS:5316h
        call sub_921B                           ; CS:08F5  E82389
        call gfx_thunk_frame_sync               ; CS:08F8  E8AD2C
        call snd_stop_loops_thunk               ; CS:08FB  E8D219
        push ax                                 ; CS:08FE  50
        mov ax, 7F12h                           ; CS:08FF  B8127F
        call snd_play_sfx_thunk                 ; CS:0902  E8C519
        pop ax                                  ; CS:0905  58
        push ax                                 ; CS:0906  50
        mov ax, 280h                            ; CS:0907  B88002
        call snd_play_sfx_thunk                 ; CS:090A  E8BD19
        pop ax                                  ; CS:090D  58
        mov ax, 0                               ; CS:090E  B80000
        mov si, 43Eh                            ; CS:0911  BE3E04
        call gfx_thunk_pal_fade_in              ; CS:0914  E87F2C
        mov byte ptr [g_music_delay_cnt], 0FEh  ; CS:0917  C606E803FE
        mov al, 80h                             ; CS:091C  B080
        call loc_0370                           ; CS:091E  E84FFA
        CALL_SND SND_FADE_TO                    ; CS:0921  36FF1E1A53  | SS:531Ah
        jmp loc_011B                            ; CS:0926  E9F2F7
loc_0929:
        mov si, 0EC27h                          ; CS:0929  BE27EC
        call sub_489D                           ; CS:092C  E86E3F
        ret                                     ; CS:092F  C3
loc_0930:
        mov byte ptr [6Ch], 0FFh                ; CS:0930  C6066C00FF
        mov byte ptr [6Dh], 0FFh                ; CS:0935  C6066D00FF
        dec word ptr [g_lives]                  ; CS:093A  FF0E2402
        js loc_0943                             ; CS:093E  7803
        jmp player_respawn                      ; CS:0940  E902FF
loc_0943:
        mov word ptr [ss:ss_param_40a], 0C0h    ; CS:0943  36C7060A04C000
        call loc_0929                           ; CS:094A  E8DCFF
        CALL_SND SND_MUTE                       ; CS:094D  36FF1E1E53  | SS:531Eh
        push ax                                 ; CS:0952  50
        mov ax, 6413h                           ; CS:0953  B81364
        call snd_play_sfx_thunk                 ; CS:0956  E87119
        pop ax                                  ; CS:0959  58
        call snd_stop_loops_thunk               ; CS:095A  E87319
        mov cx, 96h                             ; CS:095D  B99600
loc_0960:
        call 357Fh                              ; CS:0960  E81C2C
        call gfx_thunk_pal_blank                ; CS:0963  E8272C
        loop loc_0960                           ; CS:0966  E2F8
        mov ax, 15Eh                            ; CS:0968  B85E01
        call 2516h                              ; CS:096B  E8A81B
        mov byte ptr [g_flag_38d], 0            ; CS:096E  C6068D0300
        mov byte ptr [g_fine_scroll_phase], 0   ; CS:0973  C606330000
        mov ax, 4                               ; CS:0978  B80400
        CALL_SND SND_SELECT_MUSIC_CTX           ; CS:097B  36FF1E2653  | SS:5326h
        mov al, 80h                             ; CS:0980  B080
        CALL_SND SND_MUSIC_ON                   ; CS:0982  36FF1E0E53  | SS:530Eh
        call gameover_screen_a                  ; CS:0987  E80528
        mov ax, 1                               ; CS:098A  B80100
        call gfx_thunk_pal_fade_out             ; CS:098D  E80D2C
        call gameover_screen_b                  ; CS:0990  E82D29
        jmp title_menu_loop                     ; CS:0993  E9EC22
loc_0996:
        mov byte ptr [g_pause_or_quit_req], 0   ; CS:0996  C606BD0300
        mov si, 0EC1Dh                          ; CS:099B  BE1DEC
        call sub_489D                           ; CS:099E  E8FC3E
        mov byte ptr [g_flag_38d], 1            ; CS:09A1  C6068D0301
        mov ax, 1                               ; CS:09A6  B80100
        call gfx_thunk_pal_fade_out             ; CS:09A9  E8F12B
        mov word ptr [ss:ss_param_40a], 0C0h    ; CS:09AC  36C7060A04C000
        mov byte ptr [g_fine_scroll_phase], 0   ; CS:09B3  C606330000
        jmp title_menu_loop                     ; CS:09B8  E9C722

; -----------------------------------------------------------------------------
; player_death_driver  (CS:0x09BB-0x0AB0)
; Handles hero death sequence, decrements g_lives (DS:0x0224), ticks barriers
; via barrier_init_75EF/CS:767A, and tail-jumps to player_respawn or game over.
; Ref: docs/camera-and-world-nav.md [PROVEN]
; -----------------------------------------------------------------------------
player_death_driver:
        call 0ACF6h                             ; CS:09BB  E838A3
        call 3562h                              ; CS:09BE  E8A12B
        call 4222h                              ; CS:09C1  E85E38
        call smc_gate_7500                      ; CS:09C4  E8396B
        call smc_gate_767A                      ; CS:09C7  E8B06C
        cmp byte ptr [g_world_num], 2           ; CS:09CA  803E420002
        jz loc_09D8                             ; CS:09CF  7407
        cmp byte ptr [g_guardian_gate], 0       ; CS:09D1  803E340000
        jnz loc_09E4                            ; CS:09D6  750C
loc_09D8:
        call 1187h                              ; CS:09D8  E8AC07
        call destructible_update                ; CS:09DB  E8540A
        call 0BF80h                             ; CS:09DE  E89FB5
        call 132Dh                              ; CS:09E1  E84909
loc_09E4:
        call projectiles_tick                   ; CS:09E4  E86E8A
        call 0A4C1h                             ; CS:09E7  E8D79A
        call 0C08Eh                             ; CS:09EA  E8A1B6
        mov word ptr [1D2h], 8C54h              ; CS:09ED  C706D201548C
        mov byte ptr [33Ch], 0FFh               ; CS:09F3  C6063C03FF
        call smc_gate_AD88                      ; CS:09F8  E88DA3
        cmp byte ptr [g_guardian_gate], 0       ; CS:09FB  803E340000
        jnz loc_0A11                            ; CS:0A00  750F
        call 0B1C2h                             ; CS:0A02  E8BDA7
        call smc_gate_B3CE                      ; CS:0A05  E8C6A9
        call smc_gate_B4E7                      ; CS:0A08  E8DCAA
        call 1280h                              ; CS:0A0B  E87208
        call 3CC7h                              ; CS:0A0E  E8B632
loc_0A11:
        mov ax, [g_cam_x]                       ; CS:0A11  A10A00
        mov [g_hero_cam_snap_x], ax             ; CS:0A14  A3AE01
        mov ax, [g_cam_y]                       ; CS:0A17  A10C00
        mov [g_hero_cam_snap_y], ax             ; CS:0A1A  A3B001
        mov ax, 257h                            ; CS:0A1D  B85702
        push ax                                 ; CS:0A20  50
        cmp word ptr [24Ch], 0                  ; CS:0A21  833E4C0200
        js loc_0A33                             ; CS:0A26  780B
        cmp word ptr [24Ch], 12h                ; CS:0A28  833E4C0212
        jnz loc_0A66                            ; CS:0A2D  7537
        pop ax                                  ; CS:0A2F  58
        jmp loc_0930                            ; CS:0A30  E9FDFE
loc_0A33:
        push ax                                 ; CS:0A33  50
        mov ax, 7F3Ch                           ; CS:0A34  B83C7F
        call snd_play_sfx_thunk                 ; CS:0A37  E89018
        pop ax                                  ; CS:0A3A  58
        mov si, 0D752h                          ; CS:0A3B  BE52D7
        mov di, 0D76Eh                          ; CS:0A3E  BF6ED7
        push ds                                 ; CS:0A41  1E
        pop es                                  ; CS:0A42  07
        mov cx, 5                               ; CS:0A43  B90500
        mov ax, [g_hero_x]                      ; CS:0A46  A17A01
        mov bx, [g_hero_y]                      ; CS:0A49  8B1E7C01
        sub ax, [g_cam_x]                       ; CS:0A4D  2B060A00
        sub bx, [g_cam_y]                       ; CS:0A51  2B1E0C00
        add bx, 8                               ; CS:0A55  83C308
loc_0A58:
        stosw                                   ; CS:0A58  AB
        xchg ax, bx                             ; CS:0A59  93
        stosw                                   ; CS:0A5A  AB
        xchg ax, bx                             ; CS:0A5B  93
        movsw                                   ; CS:0A5C  A5
        movsw                                   ; CS:0A5D  A5
        loop loc_0A58                           ; CS:0A5E  E2F8
        mov word ptr [24Ch], 0                  ; CS:0A60  C7064C020000
loc_0A66:
        cmp word ptr [24Ch], 11h                ; CS:0A66  833E4C0211
        jz loc_0AA4                             ; CS:0A6B  7437
        mov si, 0D76Eh                          ; CS:0A6D  BE6ED7
        mov cx, 5                               ; CS:0A70  B90500
loc_0A73:
        mov ax, [si]                            ; CS:0A73  8B04
        mov bx, [si+2]                          ; CS:0A75  8B5C02
        add ax, [si+4]                          ; CS:0A78  034404
        add bx, [si+6]                          ; CS:0A7B  035C06
        inc word ptr [si+6]                     ; CS:0A7E  FF4406
        mov [si], ax                            ; CS:0A81  8904
        mov [si+2], bx                          ; CS:0A83  895C02
        add si, 8                               ; CS:0A86  83C608
        mov bp, 5Bh                             ; CS:0A89  BD5B00
        add bp, [24Ch]                          ; CS:0A8C  032E4C02
        mov [g_blit_x], ax                      ; CS:0A90  A30400
        mov [g_blit_y], bx                      ; CS:0A93  891E0600
        mov [g_blit_sprite_id], bp              ; CS:0A97  892E0800
        push si                                 ; CS:0A9B  56
        push cx                                 ; CS:0A9C  51
        call gfx_thunk_blit_spr1                ; CS:0A9D  E8C92A
        pop cx                                  ; CS:0AA0  59
        pop si                                  ; CS:0AA1  5E
        loop loc_0A73                           ; CS:0AA2  E2CF
loc_0AA4:
        inc word ptr [24Ch]                     ; CS:0AA4  FF064C02
        cmp word ptr [24Ch], 6                  ; CS:0AA8  833E4C0206
        jnz loc_0AAF                            ; CS:0AAD  7500
loc_0AAF:
        ret                                     ; CS:0AAF  C3
loc_0AB0:
        ret                                     ; CS:0AB0  C3

; -----------------------------------------------------------------------------
; hud_draw_lives / hud_draw_lives_val  (CS:0x0AB1-0x0B20)
; Draws 2-digit lives counter left-to-right (tens then ones) from X=0x42 (66),
; clamped to 99, using graphics export 21 (descriptor #127 digit strip).
; Ref: docs/drivers-and-memory.md [PROVEN]
; -----------------------------------------------------------------------------
hud_draw_lives:
        mov word ptr [g_blit_x], 42h            ; CS:0AB1  C70604004200
        mov word ptr [g_blit_y], 9              ; CS:0AB7  C70606000900
        mov word ptr [3Eh], 8                   ; CS:0ABD  C7063E000800
        mov dl, [g_fine_scroll_phase]           ; CS:0AC3  8A163300
        and dl, 4                               ; CS:0AC7  80E204
        jnz loc_0ADF                            ; CS:0ACA  7513
        cmp byte ptr [6Dh], 0                   ; CS:0ACC  803E6D0000
        jz loc_0AB0                             ; CS:0AD1  74DD
        mov byte ptr [6Dh], 0                   ; CS:0AD3  C6066D0000
        mov ax, 0ACDEh                          ; CS:0AD8  B8DEAC
        mov es, ax                              ; CS:0ADB  8EC0
        jmp short hud_draw_lives_val            ; CS:0ADD  EB11
loc_0ADF:
        cmp byte ptr [6Ch], 0                   ; CS:0ADF  803E6C0000
        jz loc_0AB0                             ; CS:0AE4  74CA
        mov byte ptr [6Ch], 0                   ; CS:0AE6  C6066C0000
        mov ax, 0AD4Ch                          ; CS:0AEB  B84CAD
        mov es, ax                              ; CS:0AEE  8EC0

hud_draw_lives_val:
        mov ax, [g_lives]                       ; CS:0AF0  A12402
        cmp ax, 63h                             ; CS:0AF3  3D6300
        jl loc_0AFB                             ; CS:0AF6  7C03
        mov ax, 63h                             ; CS:0AF8  B86300
loc_0AFB:
        mov bl, 0Ah                             ; CS:0AFB  B30A
        sub cl, cl                              ; CS:0AFD  2AC9
loc_0AFF:
        sub al, bl                              ; CS:0AFF  2AC3
        js loc_0B07                             ; CS:0B01  7804
        inc cl                                  ; CS:0B03  FEC1
        jmp short loc_0AFF                      ; CS:0B05  EBF8
loc_0B07:
        add al, bl                              ; CS:0B07  02C3
        push ax                                 ; CS:0B09  50
        sub dh, dh                              ; CS:0B0A  2AF6
        add [g_blit_x], dx                      ; CS:0B0C  01160400
        mov al, cl                              ; CS:0B10  8AC1
        call gfx_thunk_digit_glyph              ; CS:0B12  E8E302
        mov ax, [3Eh]                           ; CS:0B15  A13E00
        add [g_blit_x], ax                      ; CS:0B18  01060400
        pop ax                                  ; CS:0B1C  58
        call gfx_thunk_digit_glyph              ; CS:0B1D  E8D802
        ret                                     ; CS:0B20  C3

hud_check_money_dirty:
        mov ax, [g_money_lo]                    ; CS:0B21  A19401
        cmp ax, [272h]                          ; CS:0B24  3B067202
        jnz loc_0B34                            ; CS:0B28  750A
        mov dx, [g_money_hi]                    ; CS:0B2A  8B169601
        cmp dx, [274h]                          ; CS:0B2E  3B167402
        jz loc_0B3E                             ; CS:0B32  740A
loc_0B34:
        mov byte ptr [g_money_dirty_b], 0FFh    ; CS:0B34  C6066F00FF
        mov byte ptr [g_money_dirty_a], 0FFh    ; CS:0B39  C6066E00FF
loc_0B3E:
        ret                                     ; CS:0B3E  C3
loc_0B3F:
        ret                                     ; CS:0B3F  C3

; -----------------------------------------------------------------------------
; hud_draw_money  (CS:0x0B40-0x0BBE)
; Clamps 32-bit money (DS:0x0194/0x0196) to 500,000 (0x0007A120) IN PLACE and
; draws 6 decimal digits right-anchored at X=0x128 (296).
; Ref: docs/drivers-and-memory.md [PROVEN]
; -----------------------------------------------------------------------------
hud_draw_money:
        cmp byte ptr [g_panel_is_stat3], 0      ; CS:0B40  803EE00300
        jnz loc_0B3F                            ; CS:0B45  75F8
        mov bl, [g_fine_scroll_phase]           ; CS:0B47  8A1E3300
        and bl, 4                               ; CS:0B4B  80E304
        jnz loc_0B63                            ; CS:0B4E  7513
        cmp byte ptr [g_money_dirty_b], 0       ; CS:0B50  803E6F0000
        jz loc_0B3F                             ; CS:0B55  74E8
        mov byte ptr [g_money_dirty_b], 0       ; CS:0B57  C6066F0000
        mov ax, 0ACDEh                          ; CS:0B5C  B8DEAC
        mov es, ax                              ; CS:0B5F  8EC0
        jmp short loc_0B74                      ; CS:0B61  EB11
loc_0B63:
        cmp byte ptr [g_money_dirty_a], 0       ; CS:0B63  803E6E0000
        jz loc_0B3F                             ; CS:0B68  74D5
        mov byte ptr [g_money_dirty_a], 0       ; CS:0B6A  C6066E0000
        mov ax, 0AD4Ch                          ; CS:0B6F  B84CAD
        mov es, ax                              ; CS:0B72  8EC0
loc_0B74:
        mov ax, [g_money_lo]                    ; CS:0B74  A19401
        mov dx, [g_money_hi]                    ; CS:0B77  8B169601
        cmp dx, 7                               ; CS:0B7B  83FA07
        jl loc_0B92                             ; CS:0B7E  7C12
        cmp ax, 0A120h                          ; CS:0B80  3D20A1
        jng loc_0B92                            ; CS:0B83  7E0D
        mov ax, 0A120h                          ; CS:0B85  B820A1
        mov dx, 7                               ; CS:0B88  BA0700
        mov [g_money_lo], ax                    ; CS:0B8B  A39401
        mov [g_money_hi], dx                    ; CS:0B8E  89169601
loc_0B92:
        mov word ptr [g_blit_x], 128h           ; CS:0B92  C70604002801
        sub bh, bh                              ; CS:0B98  2AFF
        add [g_blit_x], bx                      ; CS:0B9A  011E0400
        mov word ptr [g_blit_y], 11h            ; CS:0B9E  C70606001100
        mov cx, 6                               ; CS:0BA4  B90600
loc_0BA7:
        mov bx, 0Ah                             ; CS:0BA7  BB0A00
        div bx                                  ; CS:0BAA  F7F3
        push ax                                 ; CS:0BAC  50
        mov ax, dx                              ; CS:0BAD  8BC2
        push cx                                 ; CS:0BAF  51
        call gfx_thunk_digit_glyph              ; CS:0BB0  E84502
        pop cx                                  ; CS:0BB3  59
        pop ax                                  ; CS:0BB4  58
        cwd                                     ; CS:0BB5  99
        sub word ptr [g_blit_x], 8              ; CS:0BB6  832E040008
        loop loc_0BA7                           ; CS:0BBB  E2EA
        ret                                     ; CS:0BBD  C3
loc_0BBE:
        ret                                     ; CS:0BBE  C3

; -----------------------------------------------------------------------------
; hud_draw_score  (CS:0x0BBF-0x0DF7)
; Draws 4 packed-BCD bytes (DS:0x03B5..0x03B8) LSB/low-nibble first, stepping
; left 8 px per digit from X=0x128 (296).
; Ref: docs/drivers-and-memory.md [PROVEN]
; -----------------------------------------------------------------------------
hud_draw_score:
        cmp byte ptr [g_panel_is_stat3], 0      ; CS:0BBF  803EE00300
        jnz loc_0BBE                            ; CS:0BC4  75F8
        mov bl, [g_fine_scroll_phase]           ; CS:0BC6  8A1E3300
        and bl, 4                               ; CS:0BCA  80E304
        jnz loc_0BE2                            ; CS:0BCD  7513
        cmp byte ptr [70h], 0                   ; CS:0BCF  803E700000
        jz loc_0BBE                             ; CS:0BD4  74E8
        mov byte ptr [70h], 0                   ; CS:0BD6  C606700000
        mov ax, 0ACDEh                          ; CS:0BDB  B8DEAC
        mov es, ax                              ; CS:0BDE  8EC0
        jmp short loc_0BF3                      ; CS:0BE0  EB11
loc_0BE2:
        cmp byte ptr [71h], 0                   ; CS:0BE2  803E710000
        jz loc_0BBE                             ; CS:0BE7  74D5
        mov byte ptr [71h], 0                   ; CS:0BE9  C606710000
        mov ax, 0AD4Ch                          ; CS:0BEE  B84CAD
        mov es, ax                              ; CS:0BF1  8EC0
loc_0BF3:
        mov word ptr [g_blit_x], 128h           ; CS:0BF3  C70604002801
        sub bh, bh                              ; CS:0BF9  2AFF
        add [g_blit_x], bx                      ; CS:0BFB  011E0400
        mov word ptr [g_blit_y], 5              ; CS:0BFF  C70606000500
        mov al, [g_score_bcd0]                  ; CS:0C05  A0B503
        push ax                                 ; CS:0C08  50
        and al, 0Fh                             ; CS:0C09  240F
        call gfx_thunk_digit_glyph              ; CS:0C0B  E8EA01
        sub word ptr [g_blit_x], 8              ; CS:0C0E  832E040008
        pop ax                                  ; CS:0C13  58
        shr al, 1                               ; CS:0C14  D0E8
        shr al, 1                               ; CS:0C16  D0E8
        shr al, 1                               ; CS:0C18  D0E8
        shr al, 1                               ; CS:0C1A  D0E8
        call gfx_thunk_digit_glyph              ; CS:0C1C  E8D901
        sub word ptr [g_blit_x], 8              ; CS:0C1F  832E040008
        mov al, [3B6h]                          ; CS:0C24  A0B603
        push ax                                 ; CS:0C27  50
        and al, 0Fh                             ; CS:0C28  240F
        call gfx_thunk_digit_glyph              ; CS:0C2A  E8CB01
        sub word ptr [g_blit_x], 8              ; CS:0C2D  832E040008
        pop ax                                  ; CS:0C32  58
        shr al, 1                               ; CS:0C33  D0E8
        shr al, 1                               ; CS:0C35  D0E8
        shr al, 1                               ; CS:0C37  D0E8
        shr al, 1                               ; CS:0C39  D0E8
        call gfx_thunk_digit_glyph              ; CS:0C3B  E8BA01
        sub word ptr [g_blit_x], 8              ; CS:0C3E  832E040008
        mov al, [3B7h]                          ; CS:0C43  A0B703
        push ax                                 ; CS:0C46  50
        and al, 0Fh                             ; CS:0C47  240F
        call gfx_thunk_digit_glyph              ; CS:0C49  E8AC01
        sub word ptr [g_blit_x], 8              ; CS:0C4C  832E040008
        pop ax                                  ; CS:0C51  58
        shr al, 1                               ; CS:0C52  D0E8
        shr al, 1                               ; CS:0C54  D0E8
        shr al, 1                               ; CS:0C56  D0E8
        shr al, 1                               ; CS:0C58  D0E8
        call gfx_thunk_digit_glyph              ; CS:0C5A  E89B01
        sub word ptr [g_blit_x], 8              ; CS:0C5D  832E040008
        mov al, [3B8h]                          ; CS:0C62  A0B803
        push ax                                 ; CS:0C65  50
        and al, 0Fh                             ; CS:0C66  240F
        call gfx_thunk_digit_glyph              ; CS:0C68  E88D01
        sub word ptr [g_blit_x], 8              ; CS:0C6B  832E040008
        pop ax                                  ; CS:0C70  58
        shr al, 1                               ; CS:0C71  D0E8
        shr al, 1                               ; CS:0C73  D0E8
        shr al, 1                               ; CS:0C75  D0E8
        shr al, 1                               ; CS:0C77  D0E8
        call gfx_thunk_digit_glyph              ; CS:0C79  E87C01
        call loc_0CE5                           ; CS:0C7C  E86600
        ret                                     ; CS:0C7F  C3
        mov al, [g_score_bcd0]                  ; CS:0C80  A0B503
        add al, dl                              ; CS:0C83  02C2
        daa                                     ; CS:0C85  27
        mov [g_score_bcd0], al                  ; CS:0C86  A2B503
        mov dl, 0                               ; CS:0C89  B200
        mov al, [3B6h]                          ; CS:0C8B  A0B603
        adc al, dl                              ; CS:0C8E  12C2
        daa                                     ; CS:0C90  27
        mov [3B6h], al                          ; CS:0C91  A2B603
        mov dl, 0                               ; CS:0C94  B200
        mov al, [3B7h]                          ; CS:0C96  A0B703
        adc al, dl                              ; CS:0C99  12C2
        daa                                     ; CS:0C9B  27
        mov [3B7h], al                          ; CS:0C9C  A2B703
        mov dl, 0                               ; CS:0C9F  B200
        mov al, [3B8h]                          ; CS:0CA1  A0B803
        adc al, dl                              ; CS:0CA4  12C2
        daa                                     ; CS:0CA6  27
        mov [3B8h], al                          ; CS:0CA7  A2B803
        mov byte ptr [70h], 0FFh                ; CS:0CAA  C6067000FF
        mov byte ptr [71h], 0FFh                ; CS:0CAF  C6067100FF
        ret                                     ; CS:0CB4  C3
loc_0CB5:
        inc word ptr [g_lives]                  ; CS:0CB5  FF062402
        mov byte ptr [6Ch], 1                   ; CS:0CB9  C6066C0001
        mov byte ptr [6Dh], 1                   ; CS:0CBE  C6066D0001
        push ax                                 ; CS:0CC3  50
        mov ax, 6416h                           ; CS:0CC4  B81664
        call snd_play_sfx_thunk                 ; CS:0CC7  E80016
        pop ax                                  ; CS:0CCA  58
        push ax                                 ; CS:0CCB  50
        push bx                                 ; CS:0CCC  53
        push cx                                 ; CS:0CCD  51
        push dx                                 ; CS:0CCE  52
        push si                                 ; CS:0CCF  56
        push di                                 ; CS:0CD0  57
        push bp                                 ; CS:0CD1  55
        mov word ptr [g_msg_submit_ptr], 0ED6Eh ; CS:0CD2  C70612026EED
        mov dl, 32h                             ; CS:0CD8  B232
        call msg_submit                         ; CS:0CDA  E87136
        pop bp                                  ; CS:0CDD  5D
        pop di                                  ; CS:0CDE  5F
        pop si                                  ; CS:0CDF  5E
        pop dx                                  ; CS:0CE0  5A
        pop cx                                  ; CS:0CE1  59
        pop bx                                  ; CS:0CE2  5B
        pop ax                                  ; CS:0CE3  58
        ret                                     ; CS:0CE4  C3
loc_0CE5:
        call 32B8h                              ; CS:0CE5  E8D025
        push dx                                 ; CS:0CE8  52
        push ax                                 ; CS:0CE9  50
        cmp dx, [188h]                          ; CS:0CEA  3B168801
        jl loc_0D2D                             ; CS:0CEE  7C3D
        jg loc_0CF8                             ; CS:0CF0  7F06
        cmp ax, [186h]                          ; CS:0CF2  3B068601
        jl loc_0D2D                             ; CS:0CF6  7C35
loc_0CF8:
        mov si, 0D7F0h                          ; CS:0CF8  BEF0D7
        add word ptr [18Eh], 4                  ; CS:0CFB  83068E0104
        add si, [18Eh]                          ; CS:0D00  03368E01
        mov dx, [si+2]                          ; CS:0D04  8B5402
        mov ax, [si]                            ; CS:0D07  8B04
        or dx, dx                               ; CS:0D09  0BD2
        jns loc_0D15                            ; CS:0D0B  7908
        sub word ptr [18Eh], 4                  ; CS:0D0D  832E8E0104
        call loc_0D86                           ; CS:0D12  E87100
loc_0D15:
        mov bx, [186h]                          ; CS:0D15  8B1E8601
        mov cx, [188h]                          ; CS:0D19  8B0E8801
        mov [186h], ax                          ; CS:0D1D  A38601
        mov [188h], dx                          ; CS:0D20  89168801
        mov di, 0ED80h                          ; CS:0D24  BF80ED
        call loc_0DB9                           ; CS:0D27  E88F00
        call loc_0CB5                           ; CS:0D2A  E888FF
loc_0D2D:
        pop ax                                  ; CS:0D2D  58
        pop dx                                  ; CS:0D2E  5A
        cmp byte ptr [g_exit_pending], 0        ; CS:0D2F  803E6A0300
        jnz loc_0D73                            ; CS:0D34  753D
        cmp dx, [18Ch]                          ; CS:0D36  3B168C01
        jl loc_0D73                             ; CS:0D3A  7C37
        jg loc_0D44                             ; CS:0D3C  7F06
        cmp ax, [18Ah]                          ; CS:0D3E  3B068A01
        jl loc_0D73                             ; CS:0D42  7C2F
loc_0D44:
        mov si, 0D804h                          ; CS:0D44  BE04D8
        add word ptr [190h], 4                  ; CS:0D47  8306900104
        add si, [190h]                          ; CS:0D4C  03369001
        mov dx, [si+2]                          ; CS:0D50  8B5402
        mov ax, [si]                            ; CS:0D53  8B04
        or dx, dx                               ; CS:0D55  0BD2
        jns loc_0D61                            ; CS:0D57  7908
        sub word ptr [190h], 4                  ; CS:0D59  832E900104
        call loc_0D74                           ; CS:0D5E  E81300
loc_0D61:
        mov bx, [18Ah]                          ; CS:0D61  8B1E8A01
        mov cx, [18Ch]                          ; CS:0D65  8B0E8C01
        mov [18Ah], ax                          ; CS:0D69  A38A01
        mov [18Ch], dx                          ; CS:0D6C  89168C01
        call loc_0D8B                           ; CS:0D70  E81800
loc_0D73:
        ret                                     ; CS:0D73  C3
loc_0D74:
        mov ax, [18Ch]                          ; CS:0D74  A18C01
loc_0D77:
        add al, 20h                             ; CS:0D77  0420
        daa                                     ; CS:0D79  27
        xchg al, ah                             ; CS:0D7A  86C4
        adc al, 0                               ; CS:0D7C  1400
        daa                                     ; CS:0D7E  27
        xchg al, ah                             ; CS:0D7F  86C4
        mov dx, ax                              ; CS:0D81  8BD0
        sub ax, ax                              ; CS:0D83  2BC0
        ret                                     ; CS:0D85  C3
loc_0D86:
        mov ax, [188h]                          ; CS:0D86  A18801
        jmp short loc_0D77                      ; CS:0D89  EBEC
loc_0D8B:
        call loc_0DB6                           ; CS:0D8B  E82800
        mov word ptr [g_msg_submit_ptr], 0ED95h ; CS:0D8E  C706120295ED
        mov dx, 31h                             ; CS:0D94  BA3100
        call msg_submit                         ; CS:0D97  E8B435
        mov ax, [g_hero_x]                      ; CS:0D9A  A17A01
        mov bx, [g_hero_y]                      ; CS:0D9D  8B1E7C01
        add ax, 8                               ; CS:0DA1  050800
        sub bx, 4                               ; CS:0DA4  83EB04
        mov cx, 12h                             ; CS:0DA7  B91200
        call item_popup_spawn                   ; CS:0DAA  E8B2B1
        push ax                                 ; CS:0DAD  50
        mov ax, 1E15h                           ; CS:0DAE  B8151E
        call snd_play_sfx_thunk                 ; CS:0DB1  E81615
        pop ax                                  ; CS:0DB4  58
        ret                                     ; CS:0DB5  C3
loc_0DB6:
        mov di, 0EDA6h                          ; CS:0DB6  BFA6ED
loc_0DB9:
        push ds                                 ; CS:0DB9  1E
        pop es                                  ; CS:0DBA  07
        push ax                                 ; CS:0DBB  50
        mov al, ch                              ; CS:0DBC  8AC5
        call loc_0DDE                           ; CS:0DBE  E81D00
        mov al, ch                              ; CS:0DC1  8AC5
        call loc_0DD2                           ; CS:0DC3  E80C00
        mov al, cl                              ; CS:0DC6  8AC1
        call loc_0DDE                           ; CS:0DC8  E81300
        mov al, cl                              ; CS:0DCB  8AC1
        call loc_0DD2                           ; CS:0DCD  E80200
        pop ax                                  ; CS:0DD0  58
        ret                                     ; CS:0DD1  C3
loc_0DD2:
        and al, 0Fh                             ; CS:0DD2  240F
        jnz loc_0DF2                            ; CS:0DD4  751C
        or ah, ah                               ; CS:0DD6  0AE4
        jnz loc_0DF2                            ; CS:0DD8  7518
        mov al, 20h                             ; CS:0DDA  B020
        stosb                                   ; CS:0DDC  AA
        ret                                     ; CS:0DDD  C3
loc_0DDE:
        and al, 0F0h                            ; CS:0DDE  24F0
        shr al, 1                               ; CS:0DE0  D0E8
        shr al, 1                               ; CS:0DE2  D0E8
        shr al, 1                               ; CS:0DE4  D0E8
        shr al, 1                               ; CS:0DE6  D0E8
        jnz loc_0DF2                            ; CS:0DE8  7508
        or ah, ah                               ; CS:0DEA  0AE4
        jnz loc_0DF2                            ; CS:0DEC  7504
        mov al, 20h                             ; CS:0DEE  B020
        stosb                                   ; CS:0DF0  AA
        ret                                     ; CS:0DF1  C3
loc_0DF2:
        add al, 30h                             ; CS:0DF2  0430
        stosb                                   ; CS:0DF4  AA
        inc ah                                  ; CS:0DF5  FEC4
        ret                                     ; CS:0DF7  C3

gfx_thunk_digit_glyph:
        mov bp, 52A6h                           ; CS:0DF8  BDA652  | slot GFX_BLIT_DIGIT_GLYPH
        call dword ptr [bp+0]                   ; CS:0DFB  FF5E00
        ret                                     ; CS:0DFE  C3

; -----------------------------------------------------------------------------
; health_bar_chase  (CS:0x0DFF-0x0E76)
; Advances displayed health bar g_hero_hp_bar (DS:0x019A) toward g_hero_hp
; (DS:0x0192, max 24). Death test checks the lagging bar, not raw HP.
; Ref: docs/player-state-machine.md [PROVEN]
; -----------------------------------------------------------------------------
health_bar_chase:
        mov ax, [g_hero_hp_bar]                 ; CS:0DFF  A19A01
        cmp ax, [g_hero_hp]                     ; CS:0E02  3B069201
        jg loc_0E10                             ; CS:0E06  7F08
        jl loc_0E2A                             ; CS:0E08  7C20
        mov byte ptr [3ADh], 0                  ; CS:0E0A  C606AD0300
        ret                                     ; CS:0E0F  C3
loc_0E10:
        dec word ptr [g_hero_hp_bar]            ; CS:0E10  FF0E9A01
        dec ax                                  ; CS:0E14  48
        cmp byte ptr [3ADh], 0                  ; CS:0E15  803EAD0300
        jnz loc_0E3B                            ; CS:0E1A  751F
        push ax                                 ; CS:0E1C  50
        mov ax, 0E42h                           ; CS:0E1D  B8420E
        call snd_play_sfx_thunk                 ; CS:0E20  E8A714
        pop ax                                  ; CS:0E23  58
        inc byte ptr [3ADh]                     ; CS:0E24  FE06AD03
        jmp short loc_0E3B                      ; CS:0E28  EB11
loc_0E2A:
        mov byte ptr [3ADh], 0                  ; CS:0E2A  C606AD0300
        inc ax                                  ; CS:0E2F  40
        cmp ax, 18h                             ; CS:0E30  3D1800
        jng loc_0E38                            ; CS:0E33  7E03
        mov ax, 18h                             ; CS:0E35  B81800
loc_0E38:
        mov [g_hero_hp_bar], ax                 ; CS:0E38  A39A01
loc_0E3B:
        ret                                     ; CS:0E3B  C3
        mov al, [g_fine_scroll_phase]           ; CS:0E3C  A03300
        push ax                                 ; CS:0E3F  50
        mov ax, [g_vram_page_seg]               ; CS:0E40  A10000
        push ax                                 ; CS:0E43  50
        mov word ptr [g_blit_x], 30h            ; CS:0E44  C70604003000
        mov word ptr [g_blit_y], 53h            ; CS:0E4A  C70606005300
        mov word ptr [g_blit_sprite_id], 77h    ; CS:0E50  C70608007700
        call gfx_thunk_blit_spr1                ; CS:0E56  E81027
        add word ptr [g_blit_x], 4              ; CS:0E59  8306040004
        add word ptr [g_blit_y], 5              ; CS:0E5E  8306060005
        mov si, 21F0h                           ; CS:0E63  BEF021
        mov word ptr [g_hp_bar_icon_base], 7Ah  ; CS:0E66  C70612037A00
        mov al, 4                               ; CS:0E6C  B004
        sub al, [g_hp_shimmer_phase]            ; CS:0E6E  2A06B403
        sub ah, ah                              ; CS:0E72  2AE4
        push ax                                 ; CS:0E74  50
        jmp short loc_0ED8                      ; CS:0E75  EB61

; -----------------------------------------------------------------------------
; hud_draw_health_bar / hud_render_health_bar  (CS:0x0E77-0x0FAB)
; Two-crop trick over 16x14 descriptors 122..126: empty top rows from #126,
; shimmer fill bottom rows from #122..#125 (cycled by g_hp_shimmer_phase).
; Ref: docs/drivers-and-memory.md [PROVEN]
; -----------------------------------------------------------------------------
hud_draw_health_bar:
        mov word ptr [g_hp_bar_icon_base], 7Ah  ; CS:0E77  C70612037A00
        mov word ptr [g_blit_x], 0Fh            ; CS:0E7D  C70604000F00
        cmp byte ptr [g_tick_toggle], 0         ; CS:0E83  803E6D0300
        jnz hud_render_health_bar               ; CS:0E88  7509
        inc byte ptr [g_hp_shimmer_phase]       ; CS:0E8A  FE06B403
        and byte ptr [g_hp_shimmer_phase], 3    ; CS:0E8E  8026B40303

hud_render_health_bar:
        mov al, [g_fine_scroll_phase]           ; CS:0E93  A03300
        push ax                                 ; CS:0E96  50
        mov ax, [g_vram_page_seg]               ; CS:0E97  A10000
        push ax                                 ; CS:0E9A  50
        mov si, 1E00h                           ; CS:0E9B  BE001E
        mov ax, [g_hp_bar_icon_base]            ; CS:0E9E  A11203
        add ax, 4                               ; CS:0EA1  050400
        shl ax, 1                               ; CS:0EA4  D1E0
        shl ax, 1                               ; CS:0EA6  D1E0
        shl ax, 1                               ; CS:0EA8  D1E0
        add si, ax                              ; CS:0EAA  03F0
        mov al, 4                               ; CS:0EAC  B004
        sub al, [g_hp_shimmer_phase]            ; CS:0EAE  2A06B403
        sub ah, ah                              ; CS:0EB2  2AE4
        push ax                                 ; CS:0EB4  50
        mov ax, 0ACDEh                          ; CS:0EB5  B8DEAC
        mov bl, [g_fine_scroll_phase]           ; CS:0EB8  8A1E3300
        mov byte ptr [g_fine_scroll_phase], 0   ; CS:0EBC  C606330000
        and bl, 4                               ; CS:0EC1  80E304
        jz loc_0EC9                             ; CS:0EC4  7403
        mov ax, 0AD4Ch                          ; CS:0EC6  B84CAD
loc_0EC9:
        mov [g_vram_page_seg], ax               ; CS:0EC9  A30000
        mov word ptr [g_blit_y], 7              ; CS:0ECC  C70606000700
        sub bh, bh                              ; CS:0ED2  2AFF
        add [g_blit_x], bx                      ; CS:0ED4  011E0400
loc_0ED8:
        mov ax, [g_hero_hp_bar]                 ; CS:0ED8  A19A01
        or ax, ax                               ; CS:0EDB  0BC0
        jns loc_0EE1                            ; CS:0EDD  7902
        sub ax, ax                              ; CS:0EDF  2BC0
loc_0EE1:
        mov byte ptr [ss:411h], 1Ch             ; CS:0EE1  36C60611041C
        mov dx, 18h                             ; CS:0EE7  BA1800
        sub dx, ax                              ; CS:0EEA  2BD0
        sar dx, 1                               ; CS:0EEC  D1FA
        mov [ss:si+2], dx                       ; CS:0EEE  36895402
        mov ax, [g_hp_bar_icon_base]            ; CS:0EF2  A11203
        add ax, 4                               ; CS:0EF5  050400
        mov [g_blit_sprite_id], ax              ; CS:0EF8  A30800
        push si                                 ; CS:0EFB  56
        push dx                                 ; CS:0EFC  52
        call gfx_thunk_blit_spr2                ; CS:0EFD  E86E26
        pop dx                                  ; CS:0F00  5A
        pop si                                  ; CS:0F01  5E
        inc dx                                  ; CS:0F02  42
        add [g_blit_y], dx                      ; CS:0F03  01160600
        mov cx, 0Ch                             ; CS:0F07  B90C00
        sub cx, dx                              ; CS:0F0A  2BCA
        pop ax                                  ; CS:0F0C  58
        sub [g_blit_sprite_id], ax              ; CS:0F0D  29060800
        shl ax, 1                               ; CS:0F11  D1E0
        shl ax, 1                               ; CS:0F13  D1E0
        shl ax, 1                               ; CS:0F15  D1E0
        sub si, ax                              ; CS:0F17  2BF0
        or cx, cx                               ; CS:0F19  0BC9
        jns loc_0F1F                            ; CS:0F1B  7902
        sub cx, cx                              ; CS:0F1D  2BC9
loc_0F1F:
        inc cx                                  ; CS:0F1F  41
        mov [ss:si+2], cx                       ; CS:0F20  36894C02
        mov di, [ss:si+4]                       ; CS:0F24  368B7C04
        push di                                 ; CS:0F28  57
        shl dx, 1                               ; CS:0F29  D1E2
        add [ss:si+4], dx                       ; CS:0F2B  36015404
        push si                                 ; CS:0F2F  56
        cmp dx, 1Ah                             ; CS:0F30  83FA1A
        jz loc_0F38                             ; CS:0F33  7403
        call gfx_thunk_blit_spr2                ; CS:0F35  E83626
loc_0F38:
        pop si                                  ; CS:0F38  5E
        pop di                                  ; CS:0F39  5F
        mov [ss:si+4], di                       ; CS:0F3A  36897C04
        pop ax                                  ; CS:0F3E  58
        mov [g_vram_page_seg], ax               ; CS:0F3F  A30000
        pop ax                                  ; CS:0F42  58
        mov [g_fine_scroll_phase], al           ; CS:0F43  A23300
        mov byte ptr [ss:411h], 0               ; CS:0F46  36C606110400
loc_0F4C:
        ret                                     ; CS:0F4C  C3
loc_0F4D:
        cmp byte ptr [g_sprite_overlay_latch], 2 ; CS:0F4D  803E8A0302
        jnz loc_0F4C                            ; CS:0F52  75F8
        mov word ptr [g_blit_x], 121h           ; CS:0F54  C70604002101
        push word ptr [g_hero_hp_bar]           ; CS:0F5A  FF369A01
        mov di, 0D7BAh                          ; CS:0F5E  BFBAD7
        mov al, [g_world_num]                   ; CS:0F61  A04200
        dec al                                  ; CS:0F64  FEC8
        cbw                                     ; CS:0F66  98
        add ax, ax                              ; CS:0F67  03C0
        add ax, ax                              ; CS:0F69  03C0
        add di, ax                              ; CS:0F6B  03F8
        mov ax, [di]                            ; CS:0F6D  8B05
        mov [g_hp_bar_icon_base], ax            ; CS:0F6F  A31203
        mov ax, [28Ah]                          ; CS:0F72  A18A02
        or ax, ax                               ; CS:0F75  0BC0
        jns loc_0F7B                            ; CS:0F77  7902
        sub ax, ax                              ; CS:0F79  2BC0
loc_0F7B:
        cwd                                     ; CS:0F7B  99
        rcl ax, 1                               ; CS:0F7C  D1D0
        rcl dx, 1                               ; CS:0F7E  D1D2
        rcl ax, 1                               ; CS:0F80  D1D0
        rcl dx, 1                               ; CS:0F82  D1D2
        rcl ax, 1                               ; CS:0F84  D1D0
        rcl dx, 1                               ; CS:0F86  D1D2
        mov bx, ax                              ; CS:0F88  8BD8
        mov cx, dx                              ; CS:0F8A  8BCA
        rcl bx, 1                               ; CS:0F8C  D1D3
        rcl cx, 1                               ; CS:0F8E  D1D1
        add ax, bx                              ; CS:0F90  03C3
        adc dx, cx                              ; CS:0F92  13D1
        mov bx, [di+2]                          ; CS:0F94  8B5D02
        div bx                                  ; CS:0F97  F7F3
        cmp ax, 18h                             ; CS:0F99  3D1800
        jng loc_0FA1                            ; CS:0F9C  7E03
        mov ax, 18h                             ; CS:0F9E  B81800
loc_0FA1:
        mov [g_hero_hp_bar], ax                 ; CS:0FA1  A39A01
        call hud_render_health_bar              ; CS:0FA4  E8ECFE
        pop word ptr [g_hero_hp_bar]            ; CS:0FA7  8F069A01
        ret                                     ; CS:0FAB  C3

; -----------------------------------------------------------------------------
; teleport_or_exit_arrive  (CS:0x0FAC-0x1044)
; g_tele_kind == 1: teleport-stone arrival (sets hero pos, re-inits camera,
; state := PS_SPAWN_IDLE). Otherwise: resolves ACT4 exit arg (2..5) through
; g_exit_dest_table (DS:0xE67C) and sets g_exit_pending = 1.
; Ref: docs/camera-and-world-nav.md [PROVEN]
; -----------------------------------------------------------------------------
teleport_or_exit_arrive:
        cmp byte ptr [g_tele_kind], 1           ; CS:0FAC  803EA80301
        jz loc_0FDF                             ; CS:0FB1  742C
        mov byte ptr [g_tele_pending], 0        ; CS:0FB3  C606700300
        mov ax, [g_tele_arg]                    ; CS:0FB8  A12E02
        sub ax, 2                               ; CS:0FBB  2D0200
        jns loc_0FC3                            ; CS:0FBE  7903
        jmp loc_013C                            ; CS:0FC0  E979F1
loc_0FC3:
        cmp ax, 4                               ; CS:0FC3  3D0400
        jl loc_0FCB                             ; CS:0FC6  7C03
        jmp loc_013C                            ; CS:0FC8  E971F1
loc_0FCB:
        shl ax, 1                               ; CS:0FCB  D1E0
        mov si, 0E67Ch                          ; CS:0FCD  BE7CE6
        add si, ax                              ; CS:0FD0  03F0
        mov ax, [si]                            ; CS:0FD2  8B04
        mov [g_exit_dest_ptr], ax               ; CS:0FD4  A37801
        mov byte ptr [g_exit_pending], 1        ; CS:0FD7  C6066A0301
        jmp loc_013C                            ; CS:0FDC  E95DF1
loc_0FDF:
        mov ax, [g_tele_arg]                    ; CS:0FDF  A12E02
        mov bl, al                              ; CS:0FE2  8AD8
        mov al, ah                              ; CS:0FE4  8AC4
        xor ah, ah                              ; CS:0FE6  32E4
        mov cl, 5                               ; CS:0FE8  B105
        shl ax, cl                              ; CS:0FEA  D3E0
        xor bh, bh                              ; CS:0FEC  32FF
        dec cl                                  ; CS:0FEE  FEC9
        shl bx, cl                              ; CS:0FF0  D3E3
        add ax, 10h                             ; CS:0FF2  051000
        mov [g_hero_x], ax                      ; CS:0FF5  A37A01
        mov [g_hero_y], bx                      ; CS:0FF8  891E7C01
        cmp word ptr [g_tele_alt_flag], 0       ; CS:0FFC  833E680100
        js loc_100F                             ; CS:1001  780C
        mov [g_tele_alt_x], ax                  ; CS:1003  A36A01
        mov [g_tele_alt_y], bx                  ; CS:1006  891E6C01
        sub word ptr [g_tele_alt_y], 28h        ; CS:100A  832E6C0128
loc_100F:
        call camera_init_from_spawn             ; CS:100F  E87711
        call sub_DE6F                           ; CS:1012  E85ACE
        call obj_walk_1196                      ; CS:1015  E87E01
        mov byte ptr [g_hero_anim_phase], 0     ; CS:1018  C6066B0300
        mov byte ptr [g_tele_pending], 0        ; CS:101D  C606700300
        mov byte ptr [g_hero_state], 4          ; CS:1022  C606770304
        mov ax, [g_cam_y]                       ; CS:1027  A10C00
        mov [g_saved_cam_y], ax                 ; CS:102A  A36401
        mov ax, 1                               ; CS:102D  B80100
        call gfx_thunk_pal_fade_out             ; CS:1030  E86A25
        call sub_921B                           ; CS:1033  E8E581
        call gfx_thunk_frame_sync               ; CS:1036  E86F25
        mov ax, 1                               ; CS:1039  B80100
        mov si, 43Eh                            ; CS:103C  BE3E04
        call gfx_thunk_pal_fade_in              ; CS:103F  E85425
        jmp loc_013C                            ; CS:1042  E9F7F0

CODE    ENDS
        END
