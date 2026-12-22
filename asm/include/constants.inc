; =============================================================================
; asm/include/constants.inc
; Proven DS:/SS: globals and game-logic constants for GODS (DOS)
; Sources: docs/player-state-machine.md, docs/camera-and-world-nav.md,
;          docs/drivers-and-memory.md, docs/message-line.md [PROVEN]/[STATIC]
; =============================================================================

; --- Input bitmask in DS:0x0382 (g_input_bits) -------------------------------
INP_UP              EQU 01h
INP_DOWN            EQU 02h
INP_LEFT            EQU 04h
INP_RIGHT           EQU 08h
INP_FIRE            EQU 80h

; --- Player state indices (DS:0x0377 / g_player_state_table at DS:0xD818) ----
PS_WALK_L           EQU 0   ; anim_base=0   CS:593B
PS_WALK_R           EQU 1   ; anim_base=11  CS:5B83
PS_TURN_L_TO_R      EQU 2   ; anim_base=8   CS:5DBB
PS_TURN_R_TO_L      EQU 3   ; anim_base=8   CS:5DDE
PS_SPAWN_IDLE       EQU 4   ; anim_base=9   CS:5DFE
PS_WALK_R_FIRE      EQU 5   ; anim_base=19  CS:5D46
PS_WALK_L_FIRE      EQU 6   ; anim_base=22  CS:5D8D
PS_FREEZE_NOOP      EQU 7   ; anim_base=9   CS:593A (bare RET)
PS_JUMP_L           EQU 8   ; anim_base=31  CS:4E6C
PS_JUMP_R           EQU 9   ; anim_base=29  CS:5064
PS_FALL_LADDER      EQU 10  ; anim_base=25  CS:4C5D
PS_FALL_L           EQU 11  ; anim_base=55  CS:4BCA (remapped 55->38)
PS_FALL_R           EQU 12  ; anim_base=54  CS:4CCC (remapped 54->35)
PS_CLIMB_WALK       EQU 13  ; anim_base=25  CS:54B9
PS_CLIMB_STAND      EQU 14  ; anim_base=25  CS:5707
PS_LADDER_DROP_CHK  EQU 15  ; anim_base=25  CS:56CA
PS_LAND_R           EQU 16  ; anim_base=29  CS:5042
PS_LAND_L           EQU 17  ; anim_base=31  CS:5020
PS_CROUCH_R         EQU 18  ; anim_base=29  CS:4AE0 (inventory panel open)
PS_CROUCH_L         EQU 19  ; anim_base=31  CS:4B55 (inventory panel open)
PS_JUMP_R_FIRE      EQU 20  ; anim_base=45  CS:5338
PS_JUMP_L_FIRE      EQU 21  ; anim_base=48  CS:521F
PS_FALL_R_FIRE      EQU 22  ; anim_base=45  CS:4DC3
PS_FALL_L_FIRE      EQU 23  ; anim_base=48  CS:4D59
PS_LADDER_FIRE_R    EQU 24  ; anim_base=39  CS:5455
PS_LADDER_FIRE_L    EQU 25  ; anim_base=42  CS:5487
PS_IDLE             EQU 26  ; anim_base=52  CS:49CA (remapped 52->25)
PS_STUB_WALK_L      EQU 27  ; anim_base=51  CS:4ACC
PS_STUB_WALK_R      EQU 28  ; anim_base=53  CS:4AD6

; --- World / Camera / Physics constants --------------------------------------
WORLD_CAM_MAX_X     EQU 0EC0h   ; 4096 - 320
WORLD_CAM_MAX_Y     EQU 0360h   ; 1024 - 160
HERO_MAX_HP         EQU 18h     ; 24
HERO_WALK_STEP      EQU 4       ; px/tick
HERO_MAX_FALL_VEL   EQU 0Ah     ; 10 (DS:0x01B2 cap)
HERO_AIR_CTRL_CAP   EQU 3       ; DS:0x0345 cap
PLANEB_BASE         EQU 5004h   ; DS:0x5004 (stride 128 bytes/row)
PLANEB_ROW_STRIDE   EQU 80h     ; 128 tiles per row
SPRITE_DESC_BASE    EQU 1E00h   ; SS:0x1E00 (stride 8 bytes)
PAL_OVERRIDE_SLOT1  EQU 0247h   ; ST 0x0247 blue override (all 4 worlds)

; --- Self-modifying code opcodes ---------------------------------------------
OPCODE_NOP          EQU 90h
OPCODE_RET          EQU 0C3h

; --- DS: global variable addresses (mirrors asm/symbols.json) ----------------
g_vram_page_seg         EQU 0000h
g_blit_x                EQU 0004h
g_blit_y                EQU 0006h
g_blit_sprite_id        EQU 0008h
g_cam_x                 EQU 000Ah
g_cam_y                 EQU 000Ch
g_sprite_desc_base      EQU 000Eh
g_cam_mode              EQU 0032h
g_fine_scroll_phase     EQU 0033h
g_guardian_gate         EQU 0034h
g_world_num             EQU 0042h
g_sublevel              EQU 0043h
g_money_dirty_a         EQU 006Eh
g_money_dirty_b         EQU 006Fh
g_psp_seg               EQU 0082h
g_fallback_pal          EQU 0086h
g_file_handle           EQU 0102h
g_bezier_p0x            EQU 0106h
g_bezier_p0y            EQU 0108h
g_bezier_p1x            EQU 010Ah
g_bezier_p1y            EQU 010Ch
g_bezier_p2x            EQU 010Eh
g_bezier_p2y            EQU 0110h
g_bezier_p3x            EQU 0112h
g_bezier_p3y            EQU 0114h
g_bezier_out_x          EQU 0116h
g_bezier_out_y          EQU 0118h
g_rng_state_a           EQU 011Eh
g_rng_state_b           EQU 0120h
g_rng_seed              EQU 0122h
g_atlas_arg0            EQU 0130h
g_atlas_arg1            EQU 0132h
g_atlas_desc_ptr        EQU 0134h
g_smallfnt_base_idx     EQU 0138h
g_level_spawn_x         EQU 015Ah
g_level_spawn_y         EQU 015Ch
g_saved_cam_y           EQU 0164h
g_tele_alt_flag         EQU 0168h
g_tele_alt_x            EQU 016Ah
g_tele_alt_y            EQU 016Ch
g_respawn_base_x        EQU 016Eh
g_respawn_base_y        EQU 0170h
g_sfx_loop_timer        EQU 0172h
g_fall_damage_acc       EQU 0176h
g_exit_dest_ptr         EQU 0178h
g_hero_x                EQU 017Ah
g_hero_y                EQU 017Ch
g_inv_slot0             EQU 017Eh
g_inv_slot1             EQU 0180h
g_inv_slot2             EQU 0182h
g_inv_slot3             EQU 0184h
g_hero_hp               EQU 0192h
g_money_lo              EQU 0194h
g_money_hi              EQU 0196h
g_hero_hp_bar           EQU 019Ah
g_hero_cam_snap_x       EQU 01AEh
g_hero_cam_snap_y       EQU 01B0h
g_fall_vel              EQU 01B2h
g_weapon_raw_dmg        EQU 01EAh
g_target_saved_hp       EQU 01ECh
g_barrier_rem_dist      EQU 01EEh
g_barrier_step_budget   EQU 01F0h
g_msg_submit_ptr        EQU 0212h
g_lever_anim_obj_ptr    EQU 020Eh
g_act6_min_x            EQU 0214h
g_act6_min_y            EQU 0216h
g_act6_max_x            EQU 0218h
g_act6_max_y            EQU 021Ah
g_lives                 EQU 0224h
g_barrier_restore_cnt   EQU 022Ch
g_tele_arg              EQU 022Eh
g_shop_prev_cursor      EQU 025Ah
g_msg_active_ptr        EQU 0260h
g_msg_page2_pending     EQU 0262h
g_msg_page_timer        EQU 0264h
g_msg_total_len         EQU 0276h
g_msg_page1_len         EQU 0280h
g_loop_state_word       EQU 0284h
g_guardian_hook_ptr     EQU 0286h
g_guardian_respawn_ptr  EQU 0288h
g_guardian_hp           EQU 028Ah
g_guardian_x            EQU 028Ch
g_guardian_y            EQU 028Eh
g_guardian_frame        EQU 0290h
g_guardian_script_ptr   EQU 0292h
g_path_verdict          EQU 02ACh
g_path_best_cost        EQU 02AEh
g_path_depth            EQU 02B0h
g_path_first_move       EQU 02B2h
g_path_open_cnt         EQU 02B6h
g_cam_target_x          EQU 02ECh
g_cam_target_y          EQU 02EEh
g_invuln_timer          EQU 02FAh
g_hp_bar_icon_base      EQU 0312h
g_shop_roster_cnt       EQU 0318h
g_shop_input_latch      EQU 0339h
g_shop_repeat_cnt       EQU 033Ah
g_crouch_fire_latch     EQU 0341h
g_air_ctrl_steps        EQU 0345h
g_lever_fire_latch      EQU 0346h
g_crouch_scanned        EQU 0354h
g_crouch_no_key         EQU 0355h
g_jump_arc_cursor       EQU 0358h
g_guardian_setup_flag   EQU 035Ch
g_guardian_phase        EQU 035Dh
g_player_gate           EQU 0363h
g_barrier_active_cnt    EQU 0364h
g_difficulty_scalar     EQU 0365h
g_inv_sel_shown         EQU 0366h
g_inv_sel_pending       EQU 0367h
g_exit_pending          EQU 036Ah
g_hero_anim_phase       EQU 036Bh
g_tick_flip             EQU 036Ch
g_tick_toggle           EQU 036Dh
g_tele_pending          EQU 0370h
g_cutscene_flag         EQU 0375h
g_hero_state            EQU 0377h
g_completion_flag       EQU 037Ah
g_boss_flag_380         EQU 0380h
g_input_bits            EQU 0382h
g_install_drive         EQU 0384h
g_ui_cursor             EQU 0385h
g_input_bits_up         EQU INP_UP
g_backscr_loaded        EQU 0387h
g_sprite_overlay_latch  EQU 038Ah
g_sublevel_b_flag       EQU 038Bh
g_shop_entry_flag       EQU 038Ch
g_flag_38d              EQU 038Dh
g_new_game_flag         EQU 0391h
g_msg_active            EQU 0393h
g_msg_priority_barrier  EQU 0394h
g_barrier_hit_flag      EQU 0395h
g_onscreen_obj_cnt      EQU 039Ah
g_lever_anim_phase      EQU 03A2h
g_trig_cond0_res        EQU 03A3h
g_trig_cond1_res        EQU 03A4h
g_trig_cond2_res        EQU 03A5h
g_act6_kill_cnt         EQU 03A6h
g_tele_kind             EQU 03A8h
g_flag_3ab              EQU 03ABh
g_flag_3ac              EQU 03ACh
g_hp_shimmer_phase      EQU 03B4h
g_shop_pi1_load_flag    EQU 03B3h
g_score_bcd0            EQU 03B5h
g_panel_dirty_p0        EQU 03B9h
g_panel_dirty_p1        EQU 03BAh
g_pause_or_quit_req     EQU 03BDh
g_destr_queue_cnt       EQU 03C0h
g_sys_selector          EQU 03C2h
g_w3_cam_nudge_latch    EQU 03D5h
g_init_val_3d6          EQU 03D6h
g_panel_is_stat3        EQU 03E0h
g_prot_verdict          EQU 03E5h
g_flag_3e6              EQU 03E6h
g_music_delay_cnt       EQU 03E8h
g_level_pal_buf         EQU 043Eh
g_level_pal_slot1       EQU 0440h
g_password_ptr_tbl      EQU 042Ah
g_barrier_runtime_tbl   EQU 1CA6h
g_barrier_restore_buf   EQU 1EFEh
g_obj_desc_tbl          EQU 2A4Eh
g_gate_state_tbl        EQU 2F8Ch
g_trigger_tbl           EQU 7004h
g_world1b_statue_or_brood EQU 8014h
g_event_master_tbl      EQU 8114h
g_obj_runtime_tbl       EQU 8314h
g_smoke_puff_pool       EQU 8C3Ch
g_debris_pool           EQU 8B4Ch
g_tele_exit_zones       EQU 8F68h
g_sel1_spawn_tbl        EQU 9008h
g_event_tbl             EQU 932Ch
g_sel2_spawn_tbl        EQU 9720h
g_lever_tbl             EQU 0A5F8h
g_trapdoor_tbl          EQU 0A82Ch
g_barrier_def_tbl       EQU 0A8A4h
g_rock_pool_10          EQU 0ACCCh
g_sel2_runtime_pool     EQU 0AEC0h
g_sel1_runtime_pool     EQU 0B6B8h
g_guardian_pool_15      EQU 0D030h
g_destr_queue           EQU 0D0C6h
g_path_open_list        EQU 0D476h
g_msg_work_buf          EQU 0D716h
g_player_state_table    EQU 0D818h
g_path_seed_tbl         EQU 0D966h
g_cat5_scenery_tbl      EQU 0DFB0h
g_lever_anim_tbl        EQU 0E01Eh
g_weapon_desc_tbl       EQU 0E2B6h
g_exit_dest_world_tbl   EQU 0E674h
g_exit_dest_table       EQU 0E67Ch
g_world_spawn_tbl       EQU 0E8CAh

; --- SS: global/table addresses ----------------------------------------------
ss_param_40a            EQU 040Ah
ss_atlas_mode_flag      EQU 0414h
ss_path_visited_grid    EQU 1C70h
ss_planeb_selector_tbl  EQU 3570h
ss_trig_action_tbl      EQU 3592h
ss_exit_bit_dispatch_tbl EQU 35AAh
ss_trig_cond_tbl        EQU 35B0h
ss_barrier_type_tbl     EQU 35ECh
ss_respawn_zone_tbl     EQU 365Ah
ss_shop_filtered_roster EQU 408Ch
ss_shop_source_roster_tbl EQU 51AAh
ss_guardian_world_tbl   EQU 537Ah
