; =============================================================================
; asm/include/driver_api.inc
; Hardware/Driver Boundary Interface for GODS (DOS) — Borland TASM 2.0
;
; Both vector tables live in SS and are pinned by 54 MZ relocations:
;   SS:0x5252..0x52F5  — 41 graphics driver exports (VGA.EXE / EGA.EXE / TGA.EXE)
;   SS:0x52F6..0x5329  — 13 sound driver exports    (ROL / ADL / TDY / BPR)
; Source: docs/drivers-and-memory.md [PROVEN]
; =============================================================================

; --- Graphics Driver Export Vector Table (SS-relative) -----------------------
GFX_SLOT_BASE               EQU 5252h

GFX_DRAW_TILES              EQU 5252h   ; exp  0  VGA:10EE  Playfield tile renderer (11x9)
GFX_BLIT_SPRITE_1           EQU 5256h   ; exp  1  VGA:1D07  Masked sprite blit (clip set 1)
GFX_BLIT_SPRITE_2           EQU 525Ah   ; exp  2  VGA:1B86  Masked sprite blit (clip set 2)
GFX_ST_TO_EGA_PLANAR        EQU 525Eh   ; exp  3  VGA:1ECE  ST DEGAS planar -> EGA planar
GFX_COPY_VRAM_PAGE          EQU 5262h   ; exp  4  VGA:1F14  Whole-page VRAM copy (8800 B)
GFX_WAIT_RETRACE_END        EQU 5266h   ; exp  5  VGA:1F37  Wait vertical retrace end
GFX_WAIT_RETRACE_START      EQU 526Ah   ; exp  6  VGA:108E  Wait vertical retrace start
GFX_PALETTE_BLANK           EQU 526Eh   ; exp  7  VGA:1F44  Blank palette to black
GFX_PALETTE_FADE_OUT        EQU 5272h   ; exp  8  VGA:1017  Fade palette out
GFX_PALETTE_FADE_IN         EQU 5276h   ; exp  9  VGA:0FAA  Fade palette in (INT 10h AX=1012h)
GFX_CALIBRATE_RETRACE       EQU 527Ah   ; exp 10  VGA:0F71  Retrace period calibration
GFX_COPY_VISIBLE_PAGE       EQU 527Eh   ; exp 11  VGA:0F49  Copy visible page
GFX_INIT_MODE               EQU 5282h   ; exp 12  VGA:0F1A  Set video mode 0Dh, CRTC offset 16h
GFX_FRAME_SYNC              EQU 5286h   ; exp 13  VGA:0EE3  Frame sync trampoline -> exp 14
GFX_FRAME_FLIP_SCROLL       EQU 528Ah   ; exp 14  VGA:0E59  Hardware page flip + scroll
GFX_CLEAR_PAGE              EQU 528Eh   ; exp 15  VGA:0E22  Clear VRAM page
GFX_RESTORE_VIDEO_MODE      EQU 5292h   ; exp 16  VGA:0E10  Restore saved BIOS video mode
GFX_BUILD_TILE_CACHE        EQU 5296h   ; exp 17  VGA:204A  Build packed tile cache (PBITS+PXTRA)
GFX_BACKDROP_SAVE_RESTORE   EQU 529Ah   ; exp 18  VGA:10AD  Backdrop save/restore (352x160)
GFX_RECT_SAVE               EQU 529Eh   ; exp 19  VGA:0D9D  Save rect 104x112 at (32,56)
GFX_RECT_RESTORE            EQU 52A2h   ; exp 20  VGA:0DD8  Restore rect 104x112 at (32,56)
GFX_BLIT_DIGIT_GLYPH        EQU 52A6h   ; exp 21  VGA:0CED  Masked digit glyph blit (desc #127)
GFX_LOAD_ATLAS_GROUP        EQU 52AAh   ; exp 22  VGA:0AAD  Atlas group loader (P*.PI1/P*.DAT)
GFX_BUILD_SCROLL_PANEL_TAIL EQU 52AEh   ; exp 23  VGA:09FB  Pre-shifted panel rows 29-39
GFX_VGA_TO_ST_PLANAR        EQU 52B2h   ; exp 24  VGA:09C7  VGA planar -> ST DEGAS reverse conv
GFX_SAVE_BLOCK_24X16        EQU 52B6h   ; exp 25  VGA:0987  Save 24x16 block to VRAM scratch
GFX_RESTORE_BLOCK_24X16     EQU 52BAh   ; exp 26  VGA:09A7  Restore 24x16 block from scratch
GFX_SELECT_SCROLL_PHASE     EQU 52BEh   ; exp 27  VGA:0939  Select scroll page/phase
GFX_BUILD_SCROLL_PANEL_FULL EQU 52C2h   ; exp 28  VGA:0888  Pre-shifted panel all 40 rows
GFX_CACHE_BARRIER_SPRITES   EQU 52C6h   ; exp 29  VGA:0788  VRAM->RAM cache 26 barrier sprites
GFX_RESET_GC                EQU 52CAh   ; exp 30  VGA:0854  Reset VGA Graphics Controller
GFX_ST_TO_VGA_CONTIG        EQU 52CEh   ; exp 31  VGA:0868  ST-interleaved -> VGA planar (no pad)
; --- Pure game-logic exports hosted inside VGA.EXE (reconstructed in 10_vga_hosted_logic.asm) ---
GFX_LOGIC_PARTITION         EQU 52D2h   ; exp 32  VGA:06E6  Draw-order priority partition
GFX_INSTALL_INT9_KBD        EQU 52D6h   ; exp 33  VGA:0392  Install INT 9 keyboard ISR
GFX_REMOVE_INT9_KBD         EQU 52DAh   ; exp 34  VGA:041C  Remove INT 9 keyboard ISR
GFX_POLL_INT9_KBD           EQU 52DEh   ; exp 35  VGA:04C1  Poll INT 9 keyboard buffer
GFX_LOGIC_SPAWN_PARTICLE    EQU 52E2h   ; exp 36  VGA:024C  Particle/debris spawner
GFX_LOGIC_BEZIER            EQU 52E6h   ; exp 37  VGA:00B6  Cubic Bezier evaluator (BEZIER.DAT)
GFX_LOGIC_INIT_ENTITY       EQU 52EAh   ; exp 38  VGA:01B5  0x28-byte entity/object initializer
GFX_LOGIC_PATH_GRID_IDX     EQU 52EEh   ; exp 39  VGA:0203  Pixel -> pathfinder visited-grid idx
GFX_LOGIC_PLANEB_PTR        EQU 52F2h   ; exp 40  VGA:022E  Pixel -> plane-B map pointer

; --- Sound Driver Export Vector Table (SS-relative) --------------------------
SND_SLOT_BASE               EQU 52F6h

SND_INIT                    EQU 52F6h   ; exp  0  Init sound driver
SND_TIMER_1                 EQU 52FAh   ; exp  1  Timer hook 1
SND_TIMER_2                 EQU 52FEh   ; exp  2  Timer hook 2
SND_PLAY_SFX                EQU 5302h   ; exp  3  Play SFX by id (via CS:22CA)
SND_STOP_LOOPS              EQU 5306h   ; exp  4  Stop looping SFX (via CS:22D0)
SND_STOP_SFX                EQU 530Ah   ; exp  5  Stop specific SFX (via CS:22D6)
SND_MUSIC_ON                EQU 530Eh   ; exp  6  Start music playback
SND_FADE_OUT                EQU 5312h   ; exp  7  Fade music out
SND_SET_VOLUME              EQU 5316h   ; exp  8  Set music volume
SND_FADE_TO                 EQU 531Ah   ; exp  9  Fade music to target volume
SND_MUTE                    EQU 531Eh   ; exp 10  Mute audio
SND_UNMUTE                  EQU 5322h   ; exp 11  Unmute audio
SND_SELECT_MUSIC_CTX        EQU 5326h   ; exp 12  Select per-world music (PGODSRL{A..G}.RL)

; --- Macros matching GAME.EXE's `36 FF 1E <slot>` far-call idiom -------------
CALL_GFX MACRO slot
        call dword ptr ss:[slot]
ENDM

CALL_SND MACRO slot
        call dword ptr ss:[slot]
ENDM
