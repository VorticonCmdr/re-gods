; =============================================================================
; asm/data_tables.inc
; Read-only game-logic dispatch & lookup tables extracted verbatim from
; game/GAME.EXE (DS = file 0x10160, SS = file 0x1F560).
; Verified against docs/ and asm/symbols.json.
; =============================================================================

; --- Player State Table (DS:0xD818, 29 x {u16 anim_base, u16 handler}) -------
g_player_state_table_data:
        dw  0, pstate_00_walk_l             ; state  0 (CS:593B)
        dw 11, pstate_01_walk_r             ; state  1 (CS:5B83)
        dw  8, pstate_02_turn_l_to_r        ; state  2 (CS:5DBB)
        dw  8, pstate_03_turn_r_to_l        ; state  3 (CS:5DDE)
        dw  9, pstate_04_spawn_idle         ; state  4 (CS:5DFE)
        dw 19, pstate_05_walk_r_fire        ; state  5 (CS:5D46)
        dw 22, pstate_06_walk_l_fire        ; state  6 (CS:5D8D)
        dw  9, pstate_07_freeze_noop        ; state  7 (CS:593A)
        dw 31, pstate_08_jump_l             ; state  8 (CS:4E6C)
        dw 29, pstate_09_jump_r             ; state  9 (CS:5064)
        dw 25, pstate_10_fall_ladder        ; state 10 (CS:4C5D)
        dw 55, pstate_11_fall_l             ; state 11 (CS:4BCA)
        dw 54, pstate_12_fall_r             ; state 12 (CS:4CCC)
        dw 25, pstate_13_climb_walk         ; state 13 (CS:54B9)
        dw 25, pstate_14_climb_stand        ; state 14 (CS:5707)
        dw 25, pstate_15_ladder_drop_chk    ; state 15 (CS:56CA)
        dw 29, pstate_16_land_r             ; state 16 (CS:5042)
        dw 31, pstate_17_land_l             ; state 17 (CS:5020)
        dw 29, pstate_18_crouch_r           ; state 18 (CS:4AE0)
        dw 31, pstate_19_crouch_l           ; state 19 (CS:4B55)
        dw 45, pstate_20_jump_r_fire        ; state 20 (CS:5338)
        dw 48, pstate_21_jump_l_fire        ; state 21 (CS:521F)
        dw 45, pstate_22_fall_r_fire        ; state 22 (CS:4DC3)
        dw 48, pstate_23_fall_l_fire        ; state 23 (CS:4D59)
        dw 39, pstate_24_ladder_fire_r      ; state 24 (CS:5455)
        dw 42, pstate_25_ladder_fire_l      ; state 25 (CS:5487)
        dw 52, pstate_26_idle               ; state 26 (CS:49CA)
        dw 51, pstate_27_stub_walk_l        ; state 27 (CS:4ACC)
        dw 53, pstate_28_stub_walk_r        ; state 28 (CS:4AD6)

; --- Per-World Spawn Table (DS:0xE8CA, 4 x {u16 x, u16 y}) -------------------
g_world_spawn_tbl_data:
        dw   64,  944                             ; world 1 (64, 944)
        dw 3888,  112                             ; world 2 (3888, 112)
        dw   64,   48                             ; world 3 (64, 48)
        dw  384,  496                             ; world 4 (384, 496)

; --- Exit Destination Pointer Tables (DS:0xE674 / DS:0xE67C, 8 words) --------
g_exit_dest_world_tbl_data:
        dw 0E684h                             ; world 1 -> DS:E684
        dw 0E70Eh                             ; world 2 -> DS:E70E
        dw 0E7BAh                             ; world 3 -> DS:E7BA
        dw 0E820h                             ; world 4 -> DS:E820
g_exit_dest_table_data:
        dw 0E6EAh                             ; LEVEL ONE (arg=2) -> DS:E6EA
        dw 0E796h                             ; LEVEL TWO (arg=3) -> DS:E796
        dw 0E7FEh                             ; LEVEL THREE (arg=4) -> DS:E7FE
        dw 0E8A8h                             ; GAME (arg=5) -> DS:E8A8

; --- Plane-B Selector Dispatch Table (SS:0x3570, 11 entries, 1-based) --------
ss_planeb_selector_tbl_data:
        dw planeb_sel01_spawner               ; sel  1 (CS:B908)
        dw planeb_sel02_spawner               ; sel  2 (CS:AD06)
        dw planeb_sel03_trig_eval             ; sel  3 (CS:39AE)
        dw planeb_sel04_sysB_spawn            ; sel  4 (CS:DE08)
        dw planeb_sel05_sysA_spawn            ; sel  5 (CS:DE42)
        dw planeb_sel06_marker                ; sel  6 (CS:38F5)
        dw planeb_sel07_barrier               ; sel  7 (CS:75FC)
        dw planeb_sel08_barrier               ; sel  8 (CS:7600)
        dw planeb_sel09_barrier               ; sel  9 (CS:7605)
        dw planeb_sel10_barrier               ; sel 10 (CS:760A)
        dw planeb_sel11_guardian              ; sel 11 (CS:C49C)

; --- Trigger ACTION Verb Table (SS:0x3592, 15 entries) -----------------------
ss_trig_action_tbl_data:
        dw trig_act00_spawn_obj               ; ACT 0 (CS:3DA1)
        dw trig_act01_spawn_weapon            ; ACT 1 (CS:3E08)
        dw trig_act02_door_open               ; ACT 2 (CS:4276)
        dw trig_act03_teleport_zone           ; ACT 3 (CS:3D56)
        dw trig_act04_exit_zone               ; ACT 4 (CS:3D12)
        dw trig_act05_dispatch_event          ; ACT 5 (CS:3D08)
        dw trig_act06_kill_cat4               ; ACT 6 (CS:3BD1)
        dw trig_act07_gate_open               ; ACT 7 (CS:4144)
        dw trig_act08_gate_close              ; ACT 8 (CS:4180)
        dw trig_act09_door_close              ; ACT 9 (CS:42E7)
        dw trig_act10_clear_weapon            ; ACT10 (CS:3E3F)
        dw trig_act11_noop                    ; ACT11 (CS:3BCF)
        dw trig_act12_noop                    ; ACT12 (CS:3BD0)
        dw trig_cond00_act13_noop             ; ACT13 (CS:3BC1)
        dw trig_act14_zero_timer              ; ACT14 (CS:3BC2)

; --- Trigger CONDITION Predicate Table (SS:0x35B0, 17 entries) ---------------
ss_trig_cond_tbl_data:
        dw trig_cond00_act13_noop             ; COND 0 (CS:3BC1)
        dw trig_cond01_has_item               ; COND 1 (CS:3E69)
        dw trig_cond02_not_has_item           ; COND 2 (CS:3E88)
        dw trig_cond03_has_weapon             ; COND 3 (CS:3EA8)
        dw trig_cond04_not_has_weapon         ; COND 4 (CS:3EC1)
        dw trig_cond05_event_neg              ; COND 5 (CS:3EDB)
        dw trig_cond06_event_nonneg           ; COND 6 (CS:3EF7)
        dw trig_cond07_hp_gt                  ; COND 7 (CS:3F13)
        dw trig_cond08_hp_lt                  ; COND 8 (CS:3F21)
        dw trig_cond09_timer_gt               ; COND 9 (CS:3F2F)
        dw trig_cond10_timer_lt               ; COND10 (CS:3F51)
        dw trig_cond11_lever_on               ; COND11 (CS:3F6C)
        dw trig_cond12_lever_off              ; COND12 (CS:3F87)
        dw trig_cond13_score_gt               ; COND13 (CS:3FBE)
        dw trig_cond14_score_lt               ; COND14 (CS:3FF1)
        dw trig_cond15_lives_gt               ; COND15 (CS:3FA2)
        dw trig_cond16_lives_lt               ; COND16 (CS:3FB0)

; --- Line-Barrier Type Table (SS:0x35EA sentinel -1, SS:0x35EC types 0..10) --
        dw barrier_type_disable               ; type -1 sentinel (CS:78DC)
ss_barrier_type_tbl_data:
        dw barrier_type_cycle_fwd             ; type  0 (CS:78E9)
        dw barrier_type_cycle_bwd             ; type  1 (CS:790E)
        dw barrier_type_02_pt0                ; type  2 (CS:7933)
        dw barrier_type_03_pt1                ; type  3 (CS:794E)
        dw barrier_type_04_pt2                ; type  4 (CS:7969)
        dw barrier_type_05_pt3                ; type  5 (CS:7984)
        dw barrier_type_cycle_bwd             ; type  6 (CS:790E)
        dw barrier_type_07_pt0                ; type  7 (CS:799F)
        dw barrier_type_08_pt1                ; type  8 (CS:79BA)
        dw barrier_type_09_pt2                ; type  9 (CS:79D5)
        dw barrier_type_10_pt3                ; type 10 (CS:79F0)

; --- Respawn Arrival Zone Table (SS:0x365A, 15 x {off, dx, dy}) --------------
ss_respawn_zone_tbl_data:
        dw    1,   32,    0                      ; candidate  0
        dw   -1,  -32,    0                      ; candidate  1
        dw -128,    0,  -16                      ; candidate  2
        dw -127,   32,  -16                      ; candidate  3
        dw -129,  -32,  -16                      ; candidate  4
        dw  128,    0,   16                      ; candidate  5
        dw  129,   32,   16                      ; candidate  6
        dw  127,  -32,   16                      ; candidate  7
        dw  256,    0,   32                      ; candidate  8
        dw  257,   32,   32                      ; candidate  9
        dw  255,  -32,   32                      ; candidate 10
        dw  384,    0,   48                      ; candidate 11
        dw  385,   32,   48                      ; candidate 12
        dw  383,  -32,   48                      ; candidate 13
        dw    0,    0,    0                      ; all-zero fallback sentinel

; --- Guardian Per-World Entry Table (SS:0x537A, 4 entries) -------------------
ss_guardian_world_tbl_data:
        dw guardian_w1_init                   ; world 1 (CS:C4C6)
        dw guardian_w2_init                   ; world 2 (CS:C54C)
        dw guardian_w3_init                   ; world 3 (CS:C516)
        dw guardian_w4_init                   ; world 4 (CS:C5EA)
