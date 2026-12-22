; =============================================================================
; asm/include/structs.inc
; Proven record layouts and field offsets for GODS (DOS)
; Sources: docs/drivers-and-memory.md, docs/entity-systems-spawning.md,
;          docs/camera-and-world-nav.md, docs/player-state-machine.md
; =============================================================================

; --- Sprite Descriptor (SS:0x1E00 + spriteId*8, stride 8) --------------------
SPRDESC_STRIDE          EQU 8
SPRDESC_NEG_W_MINUS1    EQU 0   ; i16 -(width - 1)
SPRDESC_H_MINUS1        EQU 2   ; u16 height - 1
SPRDESC_ARENA_OFF       EQU 4   ; u16 arena offset
SPRDESC_ARENA_SEG       EQU 6   ; u16 arena segment

; --- Player State Table Entry (DS:0xD818 + state*4, stride 4) ----------------
PSTATE_STRIDE           EQU 4
PSTATE_ANIM_BASE        EQU 0   ; u16 sprite animation base index
PSTATE_HANDLER          EQU 2   ; u16 near CS handler offset

; --- Respawn Arrival Zone Entry (SS:0x365A + i*6, 15 records, stride 6) ------
RESPAWN_ZONE_STRIDE     EQU 6
RESPAWN_ZONE_OFF        EQU 0   ; i16 plane-B cell offset
RESPAWN_ZONE_DX         EQU 2   ; i16 pixel X delta
RESPAWN_ZONE_DY         EQU 4   ; i16 pixel Y delta

; --- Draw-Order Partition Record (VGA export 32, stride 8) -------------------
DRAWREC_STRIDE          EQU 8
DRAWREC_KEY             EQU 4   ; i16 entity/object index (0..191) or <0

; --- Entity Init Record (VGA export 38, stride 0x28 = 40 bytes) --------------
ENTINIT_STRIDE          EQU 28h

; --- Runtime Object Record (DS:0x8314, 200 entries, stride 8) ----------------
OBJREC_STRIDE           EQU 8
OBJREC_X                EQU 0   ; i16 world X
OBJREC_Y                EQU 2   ; i16 world Y
OBJREC_TYPE             EQU 4   ; i16 object type (<0 empty)
OBJREC_ACTIVE           EQU 6   ; u16 active flag

; --- Runtime Object Descriptor (DS:0x2A4E + type*10, stride 10) --------------
OBJDESC_STRIDE          EQU 0Ah
OBJDESC_SPRITE_ID       EQU 0   ; u16 sprite id
OBJDESC_CATEGORY        EQU 4   ; u16 category (0=potion, 3=lever/etc., 4=hazard)

; --- Trigger Record (DS:0x7004 + idx*0x18, 100 entries, stride 24) -----------
TRIGREC_STRIDE          EQU 18h
TRIGREC_COND0_KIND      EQU 0   ; u16 condition 0 kind (0..16)
TRIGREC_COND0_ARG       EQU 2   ; u16 condition 0 arg
TRIGREC_COND1_KIND      EQU 4   ; u16 condition 1 kind
TRIGREC_COND1_ARG       EQU 6   ; u16 condition 1 arg
TRIGREC_COND2_KIND      EQU 8   ; u16 condition 2 kind
TRIGREC_COND2_ARG       EQU 0Ah ; u16 condition 2 arg
TRIGREC_X               EQU 0Ch ; i16 world X
TRIGREC_Y               EQU 0Eh ; i16 world Y
TRIGREC_ACTION          EQU 10h ; u16 action verb (bits 0..14), bit15=consume inv
TRIGREC_ACTION_ARG      EQU 12h ; u16 action arg
TRIGREC_MSG_ID          EQU 14h ; u16 message id

; --- Line-Barrier Definition (DS:0xA8A4 + idx*0x1C, 25 entries, stride 28) ---
BARDEF_STRIDE           EQU 1Ch
BARDEF_SRC_X            EQU 0   ; BE u16 source X
BARDEF_SRC_Y            EQU 2   ; BE u16 source Y
BARDEF_TILE             EQU 4   ; u8 plane-A tile id - 1 (read by VGA exp 29)
BARDEF_STEP_SEED        EQU 5   ; u8 step budget seed (n = seed + 1)
BARDEF_PT0_X            EQU 6   ; BE u16 target point 0 X (sel 7)
BARDEF_PT0_Y            EQU 8   ; BE u16 target point 0 Y
BARDEF_TYPES            EQU 16h ; i8[4] obstacle types for sel 7..10 (-1 disable)
BARDEF_FLAGS_W          EQU 1Ah ; bits 0..2 = width-1; bit 7 = skip plane-B stamp
BARDEF_ROWS_M1          EQU 1Bh ; u8 extra rows - 1

; --- Line-Barrier Runtime Slot (DS:0x1CA6 + idx*0x18, 25 entries, stride 24) -
BARRUN_STRIDE           EQU 18h
BARRUN_X                EQU 0   ; i16 displayed X
BARRUN_Y                EQU 2   ; i16 displayed Y
BARRUN_MODE             EQU 4   ; i8 0=fwd, 1=bwd, 2=settle, FF=free/disabled
BARRUN_PT_IDX           EQU 5   ; i8 1-based point index (FF=settled)
BARRUN_WALKER           EQU 6   ; Bresenham walker state (+6..+17)

; --- Destructible-Block Queue Entry (DS:0xD0C6, 40 entries, stride 6) --------
DESTRQ_STRIDE           EQU 6
DESTRQ_X                EQU 0   ; i16 world X (<0 = free)
DESTRQ_Y                EQU 2   ; i16 world Y
DESTRQ_FRAME            EQU 4   ; i16 state/frame (0xFFFF initial)
