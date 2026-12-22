/* main.js — milestone 1 wiring.
 *
 * Loads a shipped level, decompresses it in-browser, renders plane A, and
 * drives the hero — real sprites, selected by the ported state machine — with
 * the proven kinematic constants and the ported camera. Anything not proven is
 * either absent or labelled: see game/player.js for the kinematic scope note
 * and game/states.js for how each of the 29 states was identified.
 */

import { fetchRaw, ensureGameData } from './io/game-files.js';
import { dclDecompress } from './formats/dcl.js';
import { decodePI1, sliceTiles, SCREEN_W, SCREEN_H } from './formats/pi1.js';
import { parseMap, TILE_COUNTS } from './formats/map.js';
import { parseAtlas, cutAll } from './formats/atlas.js';
import { Clock, LOGIC_HZ } from './engine/clock.js';
import { Renderer } from './render/renderer.js';
import { Player, ST, FOOTSTEP_SFX, CLIMB_STEP_SFX, setLandFlag357 } from './game/player.js';
import { sfxDrawsRandom } from './audio/adl-random.js';
import { InventoryPanel, drawInventoryPanel } from './game/inventory-panel.js';
import { runAllChecks, checkDescriptorAnchors, checkHeroSprites,
         checkSelectorsAndObjects, checkSpawn, checkEntityB, checkEntityA, checkSpawnA,
         checkWeaponsProjectiles, checkTriggerActions,
         checkZones, checkPopup, checkLevers, checkSpikes,
         checkMessages, checkLineBarriers, checkTitleMenu, checkHiscoresFile, checkTally,
         checkMapWriter,
         checkShop, checkMusic } from './verify/checks.js';
import { EventRunner, parsePalfils, palfilsNameFor } from './game/events.js';
import { Guardian, convertBezier, resetProcessJaw } from './game/guardian.js';
import { Guardian4 } from './game/guardian4.js';
import { PayoffScreen } from './game/payoff.js';
import { FlashPool } from './game/flash.js';
import { LineBarriers, parseLineBarrierRecords } from './game/line-barriers.js';
import { makeActionContext, makeGates, DOOR_TILES,
         ACTION_NAMES, killCategory4InBox } from './game/trigger-actions.js';
import { cameraForSpawn, Camera, scriptedCameraStep } from './game/camera.js';
import { spriteFor, STATE_INFO, UNMODELLED_PHASE_STATES } from './game/states.js';
import { applyObjectLoadMask } from './formats/object-mask.js';
import { buildDescriptorMap, GROUP_STEMS, HERO_DESCRIPTOR_MAX,
         LEVEL_LOAD_ORDER } from './formats/descriptors.js';
import { spriteForType, parseObjectCategories, sortForDraw, isDeadType,
         isUnstamped, OBJECT_SLOTS, activationBox, buildDrawSequence,
         activateObjects, insertSpawned, newActivationGate, activationDue,
         stepObjectFall, isFallEligible, dropCarriedItem,
         ObjectAnimClock, animatedObjectSprite, animatedObjectYOffset,
         triggerChest118Hoard, category5Draws, allocObject } from './game/objects.js';
import { parseObjectRecords, Score, Purse, TreasureBurst,
         INVENTORY_EMPTY } from './game/treasure.js';
import { CONSUMABLES, WEAPON_ARCS, INVULN_TICKS_SPAWN, InvulnAura, handlerSfx } from './game/consumables.js';
import { Starburst, SPRITE_BASE as SB_SPRITE, SPAWN_SFX, setStarburstGravityPhase } from './game/starburst.js';
import { Destructibles } from './game/destructible.js';
import { resetWeaponArc, setWeaponArc, projectileSprite, FIRE_SFX,
         TERRAIN_SFX, AXE_BOUNCE_SFX } from './game/projectiles.js';
import { parseGroupsB, parseGroupsA, GroupSlots, spriteForEntity, MAX_ENTITIES,
         CREATURE_DESCRIPTOR_BASE, groupSlotReleasable } from './game/spawn.js';
import { EntityB, MODE, MODE_TABLE, groundBelow, isDying, EST,
DEATH_SPRITE_BASE, DEATH_FRAMES, stealAttemptB, stepCarriedItemB,
groupRewardPosition, SFX_MATERIALISE } from './game/entity.js';
import { EntityA, CLASS_TABLES_A, spriteForEntityA, EST as ESTA,
groupRewardPositionA,
isDyingA, DEATH_SPRITE_BASE_A, DEATH_FRAMES_A, stepCarriedItem, stepAnimation, sysAFireTimers } from './game/entity-a.js';
import { VERDICT_NONE, stealGate } from './game/pathfind.js';
import { runSearch } from './game/pathfind-producers.js';
import { GodsRandom } from './game/random.js';
import { decodeStatusPanel, PANEL_Y0 as STATUS_PANEL_Y0 } from './game/status-panel.js';
import { stepHealthBarShimmer, drawHealthBar, GUARDIAN_BAR, GUARDIAN_BAR_X, guardianBarValue } from './game/health-bar.js';
import { sliceDigitFrames, clampMoneyForDisplay, drawScore, drawMoney, drawLives, ScoreMilestones } from './game/hud-digits.js';
import { LeverToggle, SFX_LEVER_TOGGLE } from './game/levers.js';
import { KillSmoke } from './game/kill-smoke.js';
import { Sparkles } from './game/sparkle.js';
import { FallingDrops } from './game/falling-drop.js';
import { GroupRuntimesA } from './game/sysa-group.js';
import { LoopSfx, spikeOnScreen } from './game/loop-sfx.js';
import { SpikeClock, stepSpikes, spikeSprites, spike130Sprite,
         SPIKE_TYPE, SPIKE117_TYPE, SPIKE130_TYPE } from './game/spikes.js';
/* Contact and the grid scan are reached through game/frame.js, which owns the
 * order they must run in — see the note there. */
/* creatureScansGrid is imported for the world-1B statue's own scan only (it
 * was used there without an import — a ReferenceError the first time an
 * awake statue ran, found by a no-undef lint). */
import { Health, HEALTH_MAX, attackHero, HURT_SFX, creatureScansGrid, combatHooks, setTargetSink } from './game/combat.js';
import { Nests, Brood } from './game/nest.js';
import { Statues } from './game/statue.js';
import { Ce64Creatures, Ce64Spits, OBJECT_TYPE as CE64_OBJECT_TYPE } from './game/ce64.js';
import { EnemyShots } from './game/enemy-shots.js';
import { LineHazards } from './game/line-hazard.js';
import { SelectorTwoSpawns, parseClasses as parseSelectorTwoClasses } from './game/selector2.js';
import { Cf40 } from './game/cf40.js';
import { PatGroups, parsePatDirectory, parsePatSpawnDescriptor } from './game/pat-objects.js';
import { MarkerList, stepMarkers } from './game/markers.js';
import { Debris } from './game/debris.js';
import { Popup } from './game/popup.js';
import { Shopkeeper, HEAL_BACK } from './game/shopkeeper.js';
import { MessageEngine, drawMessage, PRIORITY } from './game/message.js';
import { SeenBitmap, messageGate, composeObjectMessage,
         composeHint, HINT_TABLET_TYPE } from './game/message-compose.js';
import { buildObjectArena, appendHints, hintOffsetForX,
         stringAt } from './game/text-arena.js';
import { Arsenal, spawnableWeapons, ALT_EMITTER_NONE } from './game/hero-fire.js';
import { Familiar } from './game/familiar.js';
import { stepHeroFrame, stepCreatureDamage, targetGateOpen } from './game/frame.js';
import { DamageGrid, damageForTag, despawnConsumedHit } from './game/collision.js';
import { parseWeapons, hitBonus, dsWeaponTotal } from './game/weapons.js';
import { pickUpWeapon } from './game/pickup.js';
import { scanZones, unpackTeleportDest, portalSpriteForWorld,
         ZONE_TELEPORT, ZONE_EXIT, advanceWorld,
         clearNonPotionInventory, generatePassword, passwordSlotForWorld,
         passwordWorldForSlot, passwordToString, PASSWORD_SLOTS } from './game/zones.js';
import { DeathBurst, findRespawnPosition, loseLife, DEATH_SFX, DEATH_BURST_TICKS } from './game/death.js';
import { Progress, progressActions, reshutDoors } from './game/progress.js';
import { TitleMenu, PasswordEntry, NameEntry, HiscoreTable, HISCORE_TABLE_TICKS,
         drawCentered, MENU_ADVANCE, MENU_ARROW_LEFT_DESC, MENU_ARROW_RIGHT_DESC } from './game/title-menu.js';
import { DEFAULT_TABLE, encodeScoreBytes, rankOf, insertAt, bcdToNumber } from './formats/hiscores.js';
import { decodeJoyRecording } from './formats/joy.js';
import { CYCLE, JOYG_SHOWCASE_SPAWN, JOYG_SHOWCASE_LOADOUT, fileNameFor, nextState } from './game/attract.js';
import { ShopScreen, midLevelShopRoster, BUY_CONFIRM_SFX, MONEY_TICK_SFX, MOVE_SFX as SHOP_MOVE_SFX } from './game/shop.js';
import { Intro, buildIntroAssets } from './game/intro.js';
import { TallyScreen, CHA_CHING_SFX, tallyFanfareSfx } from './game/tally.js';
import { WebAudioBus } from './audio/audio-bus.js';
import { RolandPlayer } from './audio/roland-player.js';
import { MUSIC_CONTEXT, worldMusicContext, levelMusicVolume } from './audio/rol-driver.js';
import { parseMusContainer, isSmf, expandBlob } from './audio/mus-container.js';
import { MusicPlayer } from './audio/music-player.js';
import { PcmPlayer } from './audio/pcm-player.js';
import { parseSbSequence, SB_TICK_HZ } from './formats/sb-voice.js';

const LEVELS = ['1A','1B','2A','2B','3A','3B','4A','4B'];

/* The hero's spawn point on a fresh level load, GAME.EXE's DS:0x15a/0x15c.
 * NOT derived from the .MAP or PALFILS data at all — it is a hardcoded
 * per-world table at DS:0xe8ca (4 records of {u16 x, u16 y}), read directly
 * off the image and indexed by world (FUN_1000_2a37, CS:0x2AB5-0x2ACC). All
 * four points land inside the 4096x1024 world bounds, which is itself a
 * check on the read. */
const SPAWN_TABLE = {
  1: { x: 64,   y: 944 },
  2: { x: 3888, y: 112 },
  3: { x: 64,   y: 48  },
  4: { x: 384,  y: 496 },
};

function levelSpawn(world) {
  return SPAWN_TABLE[world] || { x: 64, y: 64 };
}

/* Palette slots 0/1 GAME.EXE installs at runtime over the level palette —
 * ST `0x0000` (black) and `0x0247` (blue), in EVERY world. The writer is now
 * found: `FUN_1000_006f`'s level-entry prologue (`CS:0x0101`/`0x0107`) and
 * `FUN_1000_21c2` (`CS:0x21EE`/`0x21F4`) store them straight into the
 * `DS:0x43E` palette buffer before the export-9 fade-in (`CS:0x010E`) —
 * live-confirmed, once per level entry, not per tick. See loadLevel. */
const PALETTE_SLOT01 = [[0, 0, 0], [73, 146, 255]];   // ST 0x0000, 0x0247 (round(n*255/7))

/* Read out of the PWEAPONS records' own text at the 80-byte stride. Taking
 * this order from memory instead put fireball and lightning bolt in each
 * other's places and made a correct claim elsewhere look wrong. */
const WEAPON_NAMES = ['knife', 'time bomb', 'fireball', 'flame',
  'lightning bolt', 'throwing star', 'spear', 'axe', 'hunter',
  'magic axe', 'mace'];

const $ = (id) => document.getElementById(id);

async function loadLevel(key) {
  const mapRaw  = await fetchRaw(`game/PLEV${key}.MAP`);
  const bitsRaw = await fetchRaw(`game/PBITS${key}.PI1`);
  const map   = parseMap(dclDecompress(mapRaw).data);
  const sheet = decodePI1(dclDecompress(bitsRaw).data);

  /* PALETTE SOURCE — `UNKNOWN_level_palette_source`, fully CLOSED live in
   * DOSBox (docs/asset-formats.md). The level palette is the
   * `DS:0x43E` buffer that graphics export 22 fills while loading the
   * `level<N>` sprite-atlas group — VGA.EXE's own group table
   * (`VGA:0x2188`) makes that group {PLEVEL<N>A, PLEVEL<N>B}, and export 22
   * copies EACH file's embedded palette into the same output buffer
   * (`VGA:0x0B1C`), so the last one — PLEVEL<N>B — always wins, whichever
   * sublevel is being played. Live: world 4 sublevel A installs PLEVEL4B's
   * palette, word for word (the only world whose A/B files differ). The
   * level-entry code then overwrites slots 0/1 with black/blue
   * (PALETTE_SLOT01) and fades in to it. Tile sheets (PBITS/PXTRA) never
   * contribute: their palette regions aren't valid ST words at all. */
  const palRaw = await fetchRaw(`game/PLEVEL${key[0]}B.PI1`);
  const palette = decodePI1(dclDecompress(palRaw).data).palette;
  for (let i = 0; i < 2; i++) {
    palette[4 * i] = PALETTE_SLOT01[i][0]; palette[4 * i + 1] = PALETTE_SLOT01[i][1];
    palette[4 * i + 2] = PALETTE_SLOT01[i][2]; palette[4 * i + 3] = 255;
  }

  /* TILE LIST — two sheets, truncated to the level's own count.
   * Export 17 builds min(count,120) tiles from PBITS<key>, then count-120 more
   * from PXTRA<key> (which ships only for the four levels with count > 120).
   * Slots beyond `count` are never written by export 17, so we do not provide
   * them: out-of-range plane-A values fall through to the empty path. */
  const count = TILE_COUNTS[key];
  let tiles = sliceTiles(sheet).slice(0, Math.min(count, 120));
  if (count > 120) {
    const xRaw = await fetchRaw(`game/PXTRA${key}.PI1`);
    const extra = sliceTiles(decodePI1(dclDecompress(xRaw).data));
    tiles = tiles.concat(extra.slice(0, count - 120));
  }
  const pfRaw = await fetchRaw(`game/${palfilsNameFor(key)}`);
  const palfilsData = dclDecompress(pfRaw).data;
  const palfils = parsePalfils(palfilsData);

  /* Object categories come from the world's own POBJECTS file (record +4,
   * big-endian). Verified byte-identical to the EXE's DS:0xef78 table for all
   * 132 records in all four worlds. Categories decide draw order only. */
  const objRaw = dclDecompress(await fetchRaw(`game/POBJECTS.00${key[0]}`)).data;
  const cats = parseObjectCategories(objRaw);
  /* The same file read the other way. CS:0x35FB copies +0..+7 of each 48-byte
   * record straight into the 10-byte runtime descriptor, so +6 — the VALUE —
   * is what the treasure award at CS:0x18A8 pays out. */
  const objValues = parseObjectRecords(objRaw).map((r) => r.value);
  /* CS:0x2234 (`sub_2234`) unconditionally stamps 0xAA + type (170 + type) into
   * every runtime object descriptor's sprite word, overwriting POBJECTS.004's
   * raw +5 file shift so World 4 type-130 spikes stay 0x12C (not Cf40). */
  const objSprites = Array.from({ length: objRaw.length / 48 | 0 },
    (_, t) => 0xaa + t);
  /* The SAME file read a third way: its 132 name/description pairs are the
   * front of the `DS:0x1fc6` string arena every in-level message reads its
   * words out of (game/text-arena.js). The 40 PALFILS hint strings are
   * appended to that same pool by FUN_1000_36b1, which is why the hint tablet
   * and the object composer both resolve text through one base. */
  const textPool = buildObjectArena(objRaw);
  const hints = appendHints(textPool.arena, palfilsData);
  textPool.arena = hints.arena;
  const groupsB = parseGroupsB(dclDecompress(pfRaw).data);
  const groupsA = parseGroupsA(dclDecompress(pfRaw).data);
  /* PALFILS +0x0718 — selector-2's own stationary-turret class descriptors
   * (game/selector2.js). Same window System-B's own per-world class table
   * loader (CS:0xad62) is unrelated to; this one is level-authored data. */
  const groupsSel2 = parseSelectorTwoClasses(dclDecompress(pfRaw).data);
  /* PALFILS +0x189C — the selector 7-10 line-barrier system's own 25-record
   * table (game/line-barriers.js). Parsed unconditionally like the other
   * PALFILS windows above; whether any record is ever actually reachable
   * from a shipped plane-B event on this level is decided at arm time. */
  const lineBarrierRecords = parseLineBarrierRecords(dclDecompress(pfRaw).data);
  /* PALFILS +0x0000 — selector-1's own PGOD0x.PAT spawn descriptors
   * (game/pat-objects.js), 100 records of 8 bytes. Parsed unconditionally
   * (the window exists in every PALFILS file); whether any of the 100
   * indices is ever actually reachable from a shipped trigger on this
   * particular level is not filtered here, matching how groupsA/groupsB/
   * groupsSel2 are also parsed in full above. */
  const patDescriptors = Array.from({ length: 100 },
    (_, i) => parsePatSpawnDescriptor(palfilsData, i));
  /* CS:0x3855 — the `PGOD0<world>.PAT` FILE READ is skipped on sublevel 'b'
   * (`cmp byte [0x43],0 / jnz 386a`, so 385c-3867's `CALL 0x257e` load runs
   * only for 'a').
   *
   * ⚠️ THAT IS NOT "no PAT objects on B sublevels", and reading it that way
   * cost this port 75 enemies across 1B/2B/4B. The load's destination is the
   * FIXED buffer DS:0x500 (CS:0x385F `mov bx,0x500`), which is exactly where
   * the per-frame walker reads its directory from (CS:0xB9B8 `mov bp,0x500 /
   * add bp,ax`). Nothing clears that buffer between sublevels, and the file
   * is per-WORLD — 1A and 1B both want PGOD01.PAT — so on entering 1B the
   * blob loaded for 1A is still resident and the walker seeds from it
   * normally. The skip is a don't-reload-the-same-file optimisation, not a
   * feature gate.
   *
   * Loading it for both sublevels therefore reproduces the bytes the
   * original has in memory during ordinary play, in which a world's 'a'
   * always precedes its 'b'. (Entering a 'b' level cold via password leaves
   * DS:0x500 holding whatever the previous world left there — genuinely
   * stale data the original reads anyway. That is not modelled; this port
   * serves the correct world's blob in every case.)
   *
   * A fetch failure leaves both `null` rather than throwing — the level
   * still loads, just with zero PAT objects. */
  let patDirectory = null, patBlobBytes = null;
  try {
    const patRaw = await fetchRaw(`game/PGOD0${key[0]}.PAT`);
    patBlobBytes = dclDecompress(patRaw).data;
    patDirectory = parsePatDirectory(patBlobBytes);
  } catch (e) {
    console.warn(`PGOD0${key[0]}.PAT failed to load — PAT objects inert on this level`, e);
  }
  /* The live objects in draw order, THEN the table's empty records. The
   * original's table is 200 fixed slots and CS:0x38D7 allocates the first
   * free one (`+4` negative), so a level whose map fills 170 slots still has
   * 30 free for runtime spawns (ACT0, dropped items). Dropping the empty
   * records made every such spawn fail as "object table full" — PJOYL2's
   * trigger 57, which DOSBox honours. Each record keeps its slot index. */
  map.objects.forEach((o, i) => { o.slot = i; });
  const drawObjects = sortForDraw(map.objects.filter((o) => !isDeadType(o.type)), cats);
  for (const o of map.objects) {
    if (isDeadType(o.type)) drawObjects.push(Object.assign(o, { dead: true, flag6: 0 }));
  }

  /* PWEAPONS is per-world, and Power (+0x06) genuinely differs between them —
   * the axe is 4 in worlds 1-2 and 12 in 3-4. The sprite fields and the pickup
   * count are pinned at the EXE-image values by the loader, so they are served
   * from the pinned tables in weapons.js, not from these bytes. */
  const weapons = parseWeapons(
    dclDecompress(await fetchRaw(`game/PWEAPONS.00${key[0]}`)).data);

  return { map, sheet, palette, tiles, tileCount: count, palfils, palfilsRaw: palfilsData, cats, drawObjects,
           objValues, objSprites, groupsB, groupsA, groupsSel2, lineBarrierRecords, patDescriptors, patDirectory, patBlobBytes,
           weapons, textPool, hints, world: +key[0] };
}

/* THE HERO'S SPRITES.
 * Descriptor numbering is cumulative across the atlases of a group, and the
 * cursor advances on BOTH the load and skip paths in the driver (VGA 0x0BD4 /
 * 0x0CAA), so an index is computable from frame counts alone. The `always`
 * group is PALWAYS1 (39) + PALWAYS2 (72) + PALWAYS3 (17) + PGODFONT (42), and
 * the hero is descriptors #0..#57 — verified by two predicted-then-measured
 * anchors (#127 = the 80x7 digit strip, #169 = the 208x46 title logo).
 *
 * ANCHOR: the sprite is drawn at exactly (X, Y), top-left, with no offset.
 * CS:0x6049 computes `heroX - [0x1ae]`, `heroY - [0x1b0]`, and all three
 * writers of that pair (CS:0x023f, 0x0a14, 0x92ad) copy [0xa]/[0xc] — the
 * scroll origin — into it immediately before `call 0x4993`. So those words are
 * a camera snapshot, not a per-sprite trim. Corroborated by the pickup test at
 * CS:0x6069 using (X + 0x10, Y + 0x28) as the hero's hot point, which is the
 * centre-bottom of a 32x48 box anchored at (X, Y). */
async function loadSprites(world) {
  /* `level<N>` is the per-world CREATURE group and it lands at descriptor
   * #450 — always(170) + objects(280) — which is exactly where the enemy
   * sprite-class bases start. Despite the name, PLEVEL<N><X>.PI1 is a 32x32
   * creature animation strip, not a tileset. */
  /* `smallfnt` (PSMLFNT) is the in-game message font — game/message.js. It is
   * the LAST group of the level load order (formats/descriptors.js), loaded at
   * CS:0x2c19 right after `CS:0x2c00` snapshots the descriptor cursor into
   * `DS:0x27e`, which is exactly the base the glyph blit adds the raw
   * character byte to. Appending it here shifts no existing descriptor. */
  const groups = LEVEL_LOAD_ORDER(world);
  const atlases = {}, images = {};
  for (const g of groups) {
    for (const s of GROUP_STEMS[g]) {
      atlases[s] = parseAtlas(dclDecompress(await fetchRaw(`game/${s}.DAT`)).data);
      images[s]  = decodePI1(dclDecompress(await fetchRaw(`game/${s}.PI1`)).data);
    }
  }
  const { map, ranges } = buildDescriptorMap(groups, (s) => atlases[s].count);
  const frames = [];
  for (let id = 0; id < map.length; id++) {
    const d = map[id];
    const f = atlases[d.stem].frames[d.frame];
    frames[id] = { ...f, pixels: cutAll(images[d.stem], { frames: [f] })[0].pixels };
  }
  /* CS:0x2B6F's per-world `objects` load mask: a frame whose bit is clear
   * draws the next built frame's bytes (formats/object-mask.js, Gods ranked
   * item 63, [PROVEN] live). World 2's levers and 1B's stone switches look
   * wrong in DOS, so they look wrong here too. */
  const objs = ranges.filter((r) => r.group === 'objects');
  if (objs.length) {
    applyObjectLoadMask(frames, objs[0].base,
      objs.reduce((n, r) => n + r.count, 0), world);
  }
  /* `DS:0x27e` — the glyph base (CS:0x2c4b's `[0x68]-0x1e00 >> 3`, snapshotted
   * BEFORE the smallfnt load, so it is that atlas's own record 0). The blit is
   * `sprite = rawByte + base` with no fold and no clamp, so exposing the font
   * as a byte-indexed array of frames IS the original's mapping. */
  const fontBase = ranges.find((r) => r.stem === 'PSMLFNT');
  const glyphs = fontBase
    ? frames.slice(fontBase.base, fontBase.base + fontBase.count) : null;
  /* `menuGlyphs` — PGODFONT, byte-indexed to match `glyphs`' own convention
   * even though the original's OWN indexing isn't ASCII-shaped (byte+0x3F,
   * a fixed constant landing on this group's own base — see title-menu.js's
   * MENU_ADVANCE citation). PGODFONT's records 0-25 line up with real ASCII
   * 'A'-'Z' directly (confirmed both by that offset arithmetic and visually,
   * `tools/atlas-render.mjs PGODFONT`: literal gold A-Z in order), so this
   * array is built with real ASCII codes as keys for drawText/drawCentered's
   * own `charCodeAt` lookup — a port-side convenience, not a claim that the
   * original indexes it this way. Digits '0'-'9' are ALSO remapped here,
   * since src/game/tally.js builds its bonus-line strings with real
   * ASCII digits — records 28-37, PIXEL-VERIFIED per-record this pass (an
   * earlier revision of this comment had them one off, at 29-38, having
   * mis-read record 29 as '0' from a cropped strip render; record 28 is the
   * real '0' — see title-menu.js's own MENU_ADVANCE citation for the full
   * record map, corrected there too). Nothing else beyond A-Z/0-9 is
   * defined (no period, no icons — the menu's own arrow sprites are fixed-
   * position blits, not flowed text, see MENU_ARROW_LEFT/RIGHT below). */
  const menuFontBase = ranges.find((r) => r.stem === 'PGODFONT');
  let menuGlyphs = null;
  if (menuFontBase) {
    menuGlyphs = [];
    for (let c = 0; c < 26; c++) menuGlyphs[0x41 + c] = frames[menuFontBase.base + c];
    for (let d = 0; d < 10; d++) menuGlyphs[0x30 + d] = frames[menuFontBase.base + 28 + d];
    /* Records 26 ('.') and 27 (space) — CS:0x30D4's own password/hiscore grid
     * blits PGODFONT records 0-39 directly by cell index (0x80+n), and
     * CS:0x3065's typed-buffer readout maps an empty slot's own alphabet
     * code (Space = 0x1C, see message.js's established a-z/digit/./space
     * encoding) to record (0x1C+0x7F)-0x80 = 27 — closing this project's own
     * long-standing "records 26-28 unidentified" ambiguity for record 27
     * specifically: it IS the space glyph, not a mystery icon. Keyed here by
     * real ASCII '.'/' ' so PasswordEntry's own GRID_CELLS (which already
     * uses literal '.'and ' ' characters) can look them up the same way it
     * looks up letters/digits. */
    menuGlyphs[0x2e] = frames[menuFontBase.base + 26];  // '.'
    menuGlyphs[0x20] = frames[menuFontBase.base + 27];  // ' ' (space)
  }
  /* PGODFONT records 38/39 — CS:0x30D4's own grid cells 38 (erase) and 39
   * (confirm), descriptors 0x80+38=166 and 0x80+39=167 respectively (DIRECT
   * indexing, unlike the title menu's own swapped-for-inward-pointing
   * MENU_ARROW_LEFT/RIGHT_DESC below — grid cell 38 really is drawn with
   * record 38, not record 40). Record 38 is the same LEFT-pointing arrow
   * MENU_ARROW_RIGHT_DESC already names (168+38=166, arithmetic coincidence
   * of the two independent numbering schemes landing on the same value, not
   * a shared meaning) — kept as its own named constant for clarity at the
   * password grid's own call site. */
  const GRID_ERASE_DESC = 166;   // 0x80+38 — LEFT-pointing arrow
  const GRID_CONFIRM_DESC = 167; // 0x80+39 — the small circular icon
  /* CS:0x3097's own cursor icon — descriptor 0x57+phase = 87..90, an
   * "always"-group PALWAYS2 sprite (`tools/atlas-render.mjs PALWAYS2`,
   * records 48-51): a 4-frame twinkling/sparkle star. See title-menu.js's
   * own CS:0x3097 citation for the animation-rate/position details. */
  const CURSOR_DESC_BASE = 87;
  const cursorFrames = [0, 1, 2, 3].map((i) => frames[CURSOR_DESC_BASE + i]);
  return { frames, ranges, glyphs, glyphBase: fontBase ? fontBase.base : -1, menuGlyphs,
           gridEraseIcon: frames[GRID_ERASE_DESC], gridConfirmIcon: frames[GRID_CONFIRM_DESC],
           cursorFrames,
           palette: images.PALWAYS1.palette, total: map.length };
}

/* CS:0x053B-0x055A — the guardian's one-shot load (DS:0x35C, the end of the
 * selector-11 tick) loads `guard<N>` through export 22 from the cursor
 * DS:0x130..0x134, which CS:0x2BB1-0x2BC0 saved right after `objects`: the
 * start of `level<N>`. So the guardian's atlas OVERWRITES the level's
 * creature sprites from descriptor 0x1C2 on (the ids every guardian draws
 * with), and the creatures past its end stay. [STATIC]. Its palette words
 * 2-15 equal the level's in all four worlds and CS:0x055D/0x0563 re-apply
 * the slot-0/1 override, so the palette does not change. */
async function overlayGuardSprites(sprites, world) {
  return overlayGroupSprites(sprites, world, `guard${world}`);
}

/* The same export-22 load for any group: the shop potion's `shop` group
 * (CS:0x05D7, PSHOPSPR + PSHOPFNT: 173 frames, which run past level<N> into
 * the small font behind it) and CS:0x21C2's restore of `level<N>` at the
 * shop exit and the level entry. */
async function overlayGroupSprites(sprites, world, group) {
  const lvl = sprites.ranges.find((r) => r.group === `level${world}`);
  if (!lvl) return;
  let id = lvl.base;
  for (const s of GROUP_STEMS[group]) {
    const atlas = parseAtlas(dclDecompress(await fetchRaw(`game/${s}.DAT`)).data);
    const img = decodePI1(dclDecompress(await fetchRaw(`game/${s}.PI1`)).data);
    for (const f of atlas.frames) sprites.frames[id++] = { ...f, pixels: cutAll(img, { frames: [f] })[0].pixels };
  }
  /* The message line blits glyph `byte + DS:0x27E` through the same
   * descriptors, and the small font sits right after level<N>. Only the
   * 173-frame `shop` group reaches it (live: the glyph base 0x21B held a
   * shop-font frame after the sublevel switch); level<N>'s own restore
   * (CS:0x21C2) stops short of it, so the font stays overwritten until the
   * next level load rebuilds the sprites. */
  if (sprites.glyphs && sprites.glyphBase >= 0) {
    for (let i = 0; i < sprites.glyphs.length; i++) sprites.glyphs[i] = sprites.frames[sprites.glyphBase + i];
  }
}

/* The status panel's two backdrops (game/status-panel.js). PSTATUS is the
 * ordinary one (boot CS:0x2A01, reloaded at every level entry CS:0x220C and
 * shop exit CS:0x6D97); PSTAT3 replaces it for a guardian fight (CS:0x05A3).
 * Both convert into the same buffer, so only one is ever on screen. */
async function loadStatusPanels() {
  const load = async (name) => decodeStatusPanel(dclDecompress(await fetchRaw(`game/${name}.PI1`)).data);
  return { status: await load('PSTATUS'), stat3: await load('PSTAT3') };
}

/* The title screen's own full-320x200 backdrop — PBACKSCR.PI1, confirmed
 * against a live DOSBox capture of the real title screen (not merely the
 * palette-only lead Gods/CLAUDE.md's own drivers-and-memory.md previously
 * had for this file — see title-menu.js's own header). Unlike the status
 * panel, this IS the full image: the menu draws it as one full-screen
 * blit, not the 40-row band decodeStatusPanel extracts. */
async function loadTitleBackground() {
  const raw = dclDecompress(await fetchRaw('game/PBACKSCR.PI1')).data;
  return decodePI1(raw);
}

/* INTROV.EXE's own pre-game sequence (game/intro.js) — see that file's own
 * header for the full asset/glyph-layout citation. */
async function loadIntroAssets() {
  const logoBg = decodePI1(dclDecompress(await fetchRaw('game/PSTBACK.PI1')).data);
  const portraitBg = decodePI1(dclDecompress(await fetchRaw('game/PONE.PI1')).data);
  const fontImg = decodePI1(dclDecompress(await fetchRaw('game/PINTROFT.PI1')).data);
  const fontAtlas = parseAtlas(dclDecompress(await fetchRaw('game/PINTROFT.DAT')).data);
  return buildIntroAssets(fontImg, fontAtlas, logoBg, portraitBg);
}

/* Draw a whole atlas into a canvas as a labelled grid, so the decoded frames
 * are inspectable rather than merely asserted to be correct. */
async function renderAtlas(name, canvas) {
  const dat = dclDecompress(await fetchRaw(`game/${name}.DAT`)).data;
  const img = decodePI1(dclDecompress(await fetchRaw(`game/${name}.PI1`)).data);
  const frames = cutAll(img, parseAtlas(dat));
  const COLS = 16, GUT = 3;
  const cw = Math.max(...frames.map((f) => f.w)) + GUT;
  const chh = Math.max(...frames.map((f) => f.h)) + GUT;
  const rows = Math.ceil(frames.length / COLS);
  canvas.width = COLS * cw; canvas.height = rows * chh;
  const ctx = canvas.getContext('2d');
  ctx.imageSmoothingEnabled = false;
  const id = ctx.createImageData(canvas.width, canvas.height);
  const pal = img.palette;
  frames.forEach((f, i) => {
    const ox = (i % COLS) * cw, oy = ((i / COLS) | 0) * chh;
    for (let y = 0; y < f.h; y++) {
      for (let x = 0; x < f.w; x++) {
        const v = f.pixels[y * f.w + x];
        if (!v) continue;
        const o = ((oy + y) * canvas.width + ox + x) * 4, c = v * 4;
        id.data[o] = pal[c]; id.data[o + 1] = pal[c + 1];
        id.data[o + 2] = pal[c + 2]; id.data[o + 3] = 255;
      }
    }
  });
  ctx.putImageData(id, 0, 0);
  return frames.length;
}

function renderChecks(results) {
  const host = $('checks');
  host.innerHTML = '';
  for (const r of results) {
    const d = document.createElement('div');
    /* A `note` row reports a measurement rather than asserting one. It must
     * NOT render as a green tick: next to an open UNKNOWN_ a tick reads as
     * resolved, and a check that cannot fail is not evidence. */
    d.className = `chk ${r.note ? 'note' : r.pass ? 'ok' : 'bad'}`;
    d.innerHTML = `<span class="m">${r.note ? '·' : r.pass ? '✓' : '✕'}</span>` +
                  `<span>${r.name}${r.detail ? ` <span class="d">(${r.detail})</span>` : ''}</span>`;
    host.appendChild(d);
  }
  const bad = results.filter((r) => !r.pass && !r.note).length;
  const s = $('summary');
  s.className = bad ? 'bad' : 'ok';
  s.textContent = bad
    ? `${bad} of ${results.length} invariants FAILED`
    : `all ${results.length} invariants hold, re-derived from the shipped bytes`;
}

async function main() {
  await ensureGameData({ button: $('btnFolder'), input: $('inpFolder'), status: $('status') });
  const sel = $('level');
  for (const k of LEVELS) {
    const o = document.createElement('option');
    o.value = k; o.textContent = `PLEV${k}`;
    sel.appendChild(o);
  }
  $('hz').textContent = LOGIC_HZ.toFixed(3);

  const renderer = new Renderer($('screen'));
  /* #11 audio backlog item — see audio/audio-bus.js's own header for what
   * this is and, explicitly, what it is not (not chip-accurate; a stylized
   * reproduction of already-cited SFX ids this port had nowhere to send
   * before now). `AudioContext` is created lazily inside the bus itself on
   * the first real play() call, not here — see that module for why. */
  const audio = new WebAudioBus();
  /* GODS.INI's sound setting. The shipped file says Sound Blaster, which
   * loads ADL.EXE (the default here); Roland loads ROL.EXE, whose music and
   * sound bank this port plays through audio/roland-player.js. `?sound=roland`
   * or the panel's picker choose it; the choice is remembered. */
  let roland = null;
  const ensureRoland = () => {
    if (!roland) { roland = new RolandPlayer(fetchRaw, () => audio.context()); audio.setRoland(roland); }
    return roland;
  };
  const soundSel = $('soundDriver');
  const initialDriver = (() => {
    const q = new URLSearchParams(location.search).get('sound');
    if (q === 'roland' || q === 'adlib') return q;
    try { return localStorage.getItem('gods.sound') === 'roland' ? 'roland' : 'adlib'; } catch { return 'adlib'; }
  })();
  if (initialDriver === 'roland') ensureRoland();
  audio.setDriver(initialDriver);
  if (soundSel) soundSel.value = initialDriver;

  /* #11 audio backlog item, music half — see audio/music-player.js's own
   * header. PGODS.MUS (mus-container.js's own header has the full citation
   * trail for why the other ten shipped .MUS/.RL files are not fetched at
   * all here) is played only by the non-Roland sound drivers, which never
   * pick a specific one of its 70 real tracks — UNKNOWN_pgods_mus_cue_
   * dispatch is CLOSED, live-confirmed in DOSBox: the real per-level music
   * is PGODSRL{A-G}.RL, dispatched by world number, but only under Roland
   * (see docs/drivers-and-memory.md; this port plays them on the
   * Roland path, audio/roland-player.js). So there is no level/event mapping
   * to port for PGODS.MUS itself — the same disclosed-affordance spirit as
   * the weapon picker below:
   * every track is offered on demand, none is claimed to belong to any
   * level or event. */
  const musicPlayer = new MusicPlayer();
  const musicSel = $('musicTrack');
  fetchRaw('game/PGODS.MUS').then((raw) => {
    /* expandBlob: the 3 dictionary-compressed blobs (19/20/40) come back
     * as plain SMF too — see mus-container.js. */
    const blobs = parseMusContainer(dclDecompress(raw).data).map((b) => expandBlob(b) ?? b);
    /* Also feeds audio.setPgodsBlobs() below — the SAME blobs this dev
     * music picker already parses double as the real per-id SFX instrument
     * source (formats/sfx-instrument.js's own header has the full
     * disassembly/live-capture citation trail for why). */
    audio.setPgodsBlobs(blobs);
    musicSel.innerHTML = '<option value="-1">(none)</option>';
    blobs.forEach((blob, i) => {
      if (!isSmf(blob)) return;
      const o = document.createElement('option');
      o.value = String(i);
      o.textContent = `track ${i}`;
      musicSel.appendChild(o);
    });
    musicSel.addEventListener('change', () => {
      const n = +musicSel.value;
      if (n < 0) { musicPlayer.stop(); return; }
      musicPlayer.play(blobs[n]);
    });
  });
  $('musicStop').addEventListener('click', () => {
    musicPlayer.stop();
    musicSel.value = '-1';
  });

  /* Verification first — if the formats are wrong we want to see it up front. */
  try {
    const { results, sampleMessages } = await runAllChecks(fetchRaw);
    /* The page must show what `npm run verify` shows. These groups used to be
     * node-only, so the panel silently reported a subset and a regression in
     * any of them was invisible here — which defeats the point of the panel. */
    for (const g of [
      checkDescriptorAnchors(fetchRaw), checkHeroSprites(fetchRaw),
      checkSelectorsAndObjects(fetchRaw), checkSpawn(fetchRaw),
      Promise.resolve(checkEntityB()), checkWeaponsProjectiles(fetchRaw),
    checkTriggerActions(fetchRaw), checkZones(fetchRaw),
    Promise.resolve(checkEntityA()), checkSpawnA(fetchRaw),
    Promise.resolve(checkPopup()), Promise.resolve(checkLevers()),
    Promise.resolve(checkSpikes()), checkMessages(fetchRaw),
    checkLineBarriers(fetchRaw), Promise.resolve(checkTitleMenu()),
    Promise.resolve(checkHiscoresFile()),
    Promise.resolve(checkTally()), Promise.resolve(checkShop()),
    checkMusic(fetchRaw), checkMapWriter(fetchRaw),
    ]) results.push(...await g);
    renderChecks(results);
    const mh = $('messages');
    mh.innerHTML = '';
    for (const m of sampleMessages) {
      const d = document.createElement('div');
      d.className = 'msg';
      d.textContent = `“${m}”`;
      mh.appendChild(d);
    }
  } catch (err) {
    $('summary').className = 'bad';
    $('summary').textContent = `check run failed: ${err.message}`;
    console.error(err);
  }

  try {
    const n = await renderAtlas('POBJ1', $('atlas'));
    $('atlasName').textContent = `POBJ1 — ${n} frames`;
  } catch (e) { console.error('atlas render failed', e); }

  let level = await loadLevel(LEVELS[0]);
/* The world-2 guardian's arm: SINCOS.DAT (SS:0x40B0) and BEZIER.DAT
 * (SS:0x48E0, loaded raw at CS:0x0570 and converted by CS:0xD489). */
const guardianTables = {
  sincos: await fetchRaw('game/SINCOS.DAT'),
  bezier: convertBezier(await fetchRaw('game/BEZIER.DAT')),
  /* World 4: the worm path (the last PGOD04.PAT record, CS:0xC94B) and the
   * head list PBUMLIST.BIN (CS:0x0588 -> SS:0x4F20). */
  w4: {
    pat: dclDecompress(await fetchRaw('game/PGOD04.PAT')).data,
    bumlist: dclDecompress(await fetchRaw('game/PBUMLIST.BIN')).data,
  },
};
  let hero = null;
  /* CS:0x0df8's own export-21 anchor (formats/descriptors.js, descriptor
   * #127) — sliced once per hero (re)load into ten 8x7 glyph frames the
   * score/lives/money digit renderers (game/hud-digits.js) share. */
  let digitFrames = null;
  try {
    hero = await loadSprites(level.world);
    digitFrames = sliceDigitFrames(hero.frames);
  } catch (e) { console.error('sprites failed to load', e); }

  /* Both backdrops, world-independent. DS:0x3E0 (panelStat3 below) says
   * which one the panel buffer holds. */
  let statusPanels = null;
  try {
    statusPanels = await loadStatusPanels();
  } catch (e) { console.error('status panel failed to load', e); }

  /* PBACKSCR.PI1 — the title screen's own full-screen backdrop, confirmed
   * live (see loadTitleBackground's own header). Closes the gap main.js
   * previously had no title screen to draw anything on at all. */
  let titleBackground = null;
  try {
    titleBackground = await loadTitleBackground();
  } catch (e) { console.error('title background failed to load', e); }

  /* PPAYOFF.PI1 — the game-completion screen (game/payoff.js, CS:0x03AC). */
  let payoffImage = null;
  try {
    payoffImage = decodePI1(dclDecompress(await fetchRaw('game/PPAYOFF.PI1')).data);
  } catch (e) { console.error('payoff image failed to load', e); }
  let introAssets = null;
  try {
    introAssets = await loadIntroAssets();
  } catch (e) { console.error('intro assets failed to load', e); }

  /* INTROV.EXE's intro music under the shipped GODS.INI (Sound Blaster,
   * driver id 4): PPLAYER.BIN's AH=1 handler (0000:01c4) starts BOTH the
   * FM song — PGODMUS2.MUS's only blob, a dictionary-compressed SMF
   * (mus-container.js's expandBlob) — and the PDEMOSB4.SB sample sequence
   * (formats/sb-voice.js). Both run off INTROV's 50 Hz counter, so they stay
   * in step with game/intro.js's INTRO_TIMELINE. The FM half plays through
   * this port's built-in synth (music-player.js), not an OPL model. */
  let introMusicBlob = null;
  try {
    const raw = dclDecompress(await fetchRaw('game/PGODMUS2.MUS')).data;
    introMusicBlob = expandBlob(parseMusContainer(raw)[0]);
  } catch (e) { console.error('intro music failed to load', e); }

  let introSbSequence = null;
  try {
    const sb = dclDecompress(await fetchRaw('game/PDEMOSB4.SB')).data;
    const player = dclDecompress(await fetchRaw('game/PPLAYER.BIN')).data;
    introSbSequence = parseSbSequence(sb, player);
  } catch (e) { console.error('intro SB sequence failed to load', e); }

  /* The true shipped "TOP TEN GODS" defaults (game/formats/hiscores.js's
   * own `DEFAULT_TABLE`, hardcoded rather than fetched — see that export's
   * own citation for why HISCORES.BIN itself is not a fetchable asset here)
   * — overridden below (see the `hiscoreEntries` declaration further down,
   * hoisted-`function` helpers) by whatever this browser's own localStorage
   * already holds, matching a real player's progress the same way
   * `loadPersistedPasswordSlots()` does. */
  const initialHiscores = DEFAULT_TABLE.map((e) => ({ ...e, scoreBytes: e.scoreBytes.slice() }));

  let spawn = levelSpawn(level.world);
  let player = new Player(spawn.x, spawn.y);
  player.spawnAtLevelStart(spawn.x, spawn.y);   // CS:0x8C34 — the level-load seed
  /* DS:0x178/0x368-0x36A, the DS:0x8B34 ring and the DS:0x16E respawn point —
   * selector 6's progress state (game/progress.js). CS:0x8C34 re-seeds it on
   * every level entry; the sublevel-B switch (CS:0x4828) does not. */
  const progress = new Progress();
  progress.reset(level.world, spawn.x, spawn.y);
  /* DS:0x8c3c — ACT6's four-slot smoke puff (game/kill-smoke.js). Held here,
   * outside the per-level action context, because the walker at CS:0x0239
   * runs from the main loop rather than from the verb: a puff seeded by the
   * last trigger before a level switch would otherwise have nothing to tick
   * it. It IS cleared per level, unlike leverToggle/spikeClock — CS:0x8EC2
   * and its three siblings free all four slots in the level-load routine. */
  const killSmoke = new KillSmoke();
  /* DS:0xb578 — the pickup sparkle (game/sparkle.js). Seeded from the object
   * pass inside stepHeroFrame, walked beside ACT6's smoke below. */
  const sparkles = new Sparkles();
  /* DS:0xcfcc — the drops world 4's PAT class 3 lets fall (CS:0x8B0E, walker
   * CS:0x8B57; game/falling-drop.js). */
  const fallingDrops = new FallingDrops();
  /* THE ACTION CONTEXT — what makes a fired trigger actually do something.
   * planeA/planeB are the live map arrays (subarray views into the bulk), so a
   * door written here is visible to the renderer and to collision on the very
   * next frame. Rebuilt per level: the tile constants and the trapdoor table
   * are both per-world. */
  const buildActionCtx = (lvl, inv, ars) => makeActionContext({
    planeA: lvl.map.planeA, planeB: lvl.map.planeB,
    /* ACT6 (CS:0x3bd1, "kill category-4 objects near the point") walks
     * ctx.objects directly — unlike ACT0/ACT1, which go through the `alloc`
     * hook below. Without this the array stays makeActionContext()'s own
     * empty default forever, so ACT6 always finds nothing to kill: every
     * lever-gated hazard (e.g. PLEV1A's world-1 spikes at (443,960)/(462,960),
     * gated on lever index 3) stays alive no matter what the player pulls.
     * `level.drawObjects` is REASSIGNED (not just mutated) by insertSpawned
     * after a loot settle or a carried-item drop, so this reference goes
     * stale mid-level — refreshed every tick just before events.step() runs,
     * below. */
    objects: lvl.drawObjects,
    /* The one instance above, so a rebuilt context never drops a puff that is
     * still mid-animation. */
    killSmoke,
    gates: makeGates(lvl.palfilsRaw),
    tiles: DOOR_TILES[lvl.world - 1],
    messages: lvl.map.messages,
    categoryOf: (type) => lvl.cats[type],
    inventory: inv,
    /* Refreshed from live `arsenal.slots` before `events.step()` (CS:0x3E3F).
     * Disarming uses Arsenal's `-1` empty convention (+ null state) so
     * `arsenal.step()` never indexes `this.weapons[65535]`. */
    weaponSlots: ars.slots.map((sl) => (sl.weapon < 0 ? 0xffff : sl.weapon)),
    clearWeaponSlot: (i) => { ars.slots[i].weapon = -1; ars.slots[i].st = null; },
    /* Without this, `makeActionContext`'s own default `sfx: () => {}` (a
     * deliberately silent no-op for tests) is what every ACT0/2/3/6/7/8/9
     * handler's `ctx.sfx(SFX.XXX)` call would reach here too — the exact
     * "recorded as already ported, actually never wired" trap this project's
     * own memory already flags for the message-line subsystem. */
    sfx: (id) => audio.play(id),
    /* CS:0x3A30: selector-3 trigger messages submit at priority 0x32 (50). */
    showMessage: (msg) => { if (msg) messages.post(msg, PRIORITY.trigger); },
    /* Same allocator the treasure burst uses — CS:0x38D7 first-fit, with the
     * 200-slot ceiling measured against what is actually live. */
    alloc: () => {
      const live = lvl.drawObjects.reduce((n, o) => n + (o.dead ? 0 : 1), 0);
      if (live >= OBJECT_SLOTS) return null;
      const sl = { x: 0, y: 0, type: 0, flag6: 1, dead: false };
      lvl.drawObjects.push(sl);
      return sl;
    },
    onDiverge: (why) => { diverged.push(why); },
  });
  const diverged = [];
  let events = new EventRunner(level.map, level.palfils);
  /* ENEMIES. The runtime group slots (SS:0x36b4) plus the entities they
   * materialise (DS:0x536). Activation arrives from the plane-B event chain:
   * selector 4 -> CS:0xde08. */
  /* The random source is regenerated once per LEVEL LOAD (CS:0x2b2a, right
   * after the .MAP loader) — not per frame and not per search. Seeded with a
   * constant here so a session is reproducible; the original uses the BIOS
   * tick count and is not. See game/random.js. */
  let rng = new GodsRandom(1);
  /* The sound driver draws from the game's ONE random table for some sfx
   * (audio/adl-random.js) — so playing one must advance `rng` too, or every
   * later draw (enemy AI, spawns) reads a different number than DOS. The
   * word drawn also picks the sound's variant (adl-random.js).
   * ROL.EXE never calls the game back for this: its variants come from its
   * own generator (rol-driver.js's RolRandom, CS:0x5FF), so under Roland a
   * sound leaves the game's table alone — and the attract recordings, made
   * with the AdLib driver's draws, would play out differently, as they
   * would in DOS. */
  let sfxTrace = null;   // ?debug: ids played since the last snap()
  /* ?debug: the tape cursor a shop pass reads (the shop runs 4 passes per 3
   * ticks, one tape entry each, and the live sweeps log each sound under its
   * own pass's DS:0x282), so the trace can attribute shop sounds exactly. */
  let sfxAt = null;
  {
    const rawPlay = audio.play.bind(audio);
    audio.play = (id) => {
      if (sfxTrace) sfxTrace.push(sfxAt === null ? id : `${id.toString(16)}@${sfxAt}`);
      const rnd = audio.driver !== 'roland' && sfxDrawsRandom(id) ? rng.next() : undefined;
      return rawPlay(id, rnd);
    };
    const rawStop = audio.stop.bind(audio);
    audio.stop = (id) => { if (sfxTrace) sfxTrace.push(`s${id.toString(16)}`); return rawStop(id); };
  }
  /* ── Music: sound exports 6-12 (audio.music, rol-driver.js) ─────────────
   * Only ROL.EXE implements them; under AdLib every call below is a bare
   * RETF, so the shipped AdLib/SB game plays no music in play. The call
   * sites are GAME.EXE's, docs/drivers-and-memory.md. */
  let musicStartTicks = 0;        // DS:0x3E8: CS:0x013C starts the level music on reaching 0
  let levelMusicOnLoad = true;    // cleared while a password entry goes to the shop (CS:0x00C4)
  let panelStat3 = false;        // DS:0x3E0: PSTAT3 is in the panel buffer (CS:0x05A3), not PSTATUS
let guardianMusic = false;      // DS:0x38A == 2: CS:0x0529 skips a second guardian load
  let titleLoopOnMenu = false;    // game over: CS:0x0993 jumps to CS:0x2C82 after the table
  const LEVEL_START_SFX = 0x7f12; // CS:0x00F7 (level load) and CS:0x0902 (respawn)
  const GAME_OVER_SFX = 0x6413;   // CS:0x0953
  /* The invulnerability aura's loop (bit 7: PPLAYER repeats it). Started with
   * the aura by the shield potion (CS:0x62CC) and at respawn (CS:0x0907), and
   * by the loop head (CS:0x012E) whenever it is re-entered with DS:0x172 set;
   * stopped (export 5, id 0x80) when the countdown runs out (CS:0xA9AA) or
   * the loop head finds none (CS:0x0137), and by every export 4. */
  const INVULN_LOOP_SFX = 0x0280, INVULN_LOOP_STOP = 0x80;
  /* ⚠️ BUG FIX, the same trap as the extra-life potion below: the shield,
   * freeze and giant-jump potions wrote their timers into the SPREAD COPY of
   * `fx` that applyConsumable is handed, so none of the three ever took
   * effect. Copied back here, from a pickup and from the shop alike (both
   * dispatch through DS:0xD8B8, CS:0x1822 / CS:0x6F32). The shield also
   * starts the aura's loop (CS:0x62C8 -> 0xA90B, then CS:0x62CC). */
  const takeTimedEffect = (effect, result) => {
    if (!result || typeof result.ticks !== 'number') return;
    if (effect === 'invulnerable') { fx.invuln = result.ticks; aura.start(); audio.play(INVULN_LOOP_SFX); }
    else if (effect === 'freeze') fx.freeze = result.ticks;
    else if (effect === 'giantJump') fx.giantJump = result.ticks;
  };
  const TITLE_MUSIC_VOLUME = 0x80, GUARDIAN_MUSIC_VOLUME = 0x96, SHOP_MUSIC_VOLUME = 0x80;
  /* CS:0x0116-0x011B: 0x1E, then `inc` on the way into the loop; CS:0x013C
   * decrements it once a pass, so the music starts on the 31st tick. */
  const LEVEL_MUSIC_DELAY = 0x1f;
/* CS:0x6DAD — the shop exit's own [0x3E8]; only the password path re-arms
 * it with LEVEL_MUSIC_DELAY at CS:0x0111. */
const SHOP_EXIT_MUSIC_DELAY = 5;
  /* ── The sound drivers' waits ────────────────────────────────────────────
   * Two exports make GAME.EXE wait inside the driver, with nothing else
   * running: export 4 (CS:0x22D0, both drivers) until the sound effects
   * have finished, and ROL's export 12 while a fade runs down or, with the
   * music simply playing, for 300 retraces. The port freezes its ticks (and
   * with them an attract tape) for the time the bus reports, then runs what
   * followed the call in the original. */
  let soundStallUntil = 0, stallDark = false;
  const afterStall = [];
  const soundStall = (ms, then, dark = false) => {
    const now = performance.now();
    if (ms > 0) {
      if (now >= soundStallUntil) stallDark = false;
      soundStallUntil = Math.max(soundStallUntil, now + ms);
      if (dark) stallDark = true;
    }
    if (!then) return;
    if (soundStallUntil > now) afterStall.push(then); else then();
  };
  const soundStalled = () => {
    /* A deferred step may stall again; what it queues then waits its turn. */
    while (afterStall.length && performance.now() >= soundStallUntil) afterStall.shift()();
    return performance.now() < soundStallUntil;
  };
  const waitSfx = (then, dark) => soundStall(audio.waitSfx(), then, dark);  // export 4
  const loadMusic = (ctx, dark) => soundStall(audio.music('load', ctx), undefined, dark);   // export 12
  const enterTitleLoopMusic = () => {                              // CS:0x2C82-0x2CAA
    audio.music('fadeOut');
    waitSfx();                                                     // CS:0x2C87
    loadMusic(MUSIC_CONTEXT.TITLE);
    audio.music('start', TITLE_MUSIC_VOLUME);
  };
  if (soundSel) {
    soundSel.addEventListener('change', () => {
      const d = soundSel.value === 'roland' ? 'roland' : 'adlib';
      try { localStorage.setItem('gods.sound', d); } catch { /* private mode */ }
      if (d === 'roland') ensureRoland();
      audio.setDriver(d);
      soundSel.blur();
      if (d !== 'roland') return;
      /* Pick the music up where the game is. */
      if (uiState === 'menu' || uiState === 'password' || uiState === 'hiscore-table') enterTitleLoopMusic();
      else if (uiState === 'shop') { audio.music('load', MUSIC_CONTEXT.SHOP); audio.music('start', SHOP_MUSIC_VOLUME); }
      else if (uiState === 'game' && level) {
        audio.music('load', guardian ? MUSIC_CONTEXT.GUARDIAN : worldMusicContext(level.world));
        audio.music('start', guardian ? GUARDIAN_MUSIC_VOLUME : levelMusicVolume(level.world));
      }
    });
  }
  /* CS:0x084B/0x0851 — target full, bar 1, so it animates up over 23 frames. */
  let health = new Health();

  /* ── THE ARSENAL AND THE DAMAGE GRID ────────────────────────────────────
   *
   * ⚠️ THE HERO STARTS UNARMED, and that is not a gap in the port. CS:0x914c
   * writes 0xFFFF into all three slot words (DS:0xdd10 / 0xdda2 / 0xde34) and
   * clears their 144-byte projectile areas; its two callers, CS:0x473 and
   * CS:0x8dd9, are the full game restarts. Nothing else ever seeds a slot, so
   * a weapon can only come from one of the 55 weapon pickups the eight maps
   * place (object type >= 0xC0). Wiring that pickup path is the next
   * increment — UNKNOWN_starting_weapon is therefore NOT open: the answer is
   * "none", and the dropdown below is an explicit DEV affordance, labelled as
   * such, so the fire chain is exercisable before pickups exist. */
  let arsenal = new Arsenal(level.weapons);
  /* The familiar (game/familiar.js): DS:0x16A.., ticked at CS:0x0215 inside
   * stepHeroFrame, drawn at CS:0x02B7. */
  const familiar = new Familiar();
  /* DS:0x343 (CS:0x9124-0x9146, 0xC359, 0xC481-0xC496): every writer computes
   * "a familiar lives or a slot holds the hunter", so it is tested at each
   * append. combat.js's creatureScansGrid appends through this sink. */
  setTargetSink(() => (targetGateOpen(health, arsenal) ? arsenal.targets : null));
  const grid = new DamageGrid();
  /* CS:0x9320 — decode a grid tag back to the weapon that stamped it. Bound
   * over the arsenal's live slots so the creature scan needs no other state.
   * `mode` defaults to 0 (every ordinary creature); the DS:0xce64 world-3
   * creature (game/ce64.js) forces mode:1 around its own contact/scan call,
   * which is what makes the starburst/invulnerability-aura potions deal it
   * only 50/0 damage instead of the usual 10000/10000 — see ce64.js's header.
   *
   * ⚠️ CS:0x937C/0x9382 — weapon +0x49 (weapons.js's `consumedOnHit`) lives
   * INSIDE this same decode in the original, so despawnConsumedHit runs here
   * too, right after damageForTag, rather than in collision.js's
   * damageForTag itself (which stays pure — many verify checks call it with
   * synthetic, non-mutable state). On any ordinary weapon hit, a weapon with
   * +0x49 set despawns the exact projectile record that just scored it —
   * single-hit, non-piercing. Every one of this port's grid consumers (the
   * hero's own creatureScansGrid, ce64/pat-objects/selector2/statue's
   * proxied scans) is threaded through this ONE decodeTag closure, so wiring
   * it here covers all of them at once. */
  const GUARDIAN_HIT_SFX = 0x021d;                      // CS:0x9375
  const decodeTag = (tag, mode = 0) => {
    const d = damageForTag(
      tag,
      arsenal.slots.map((s) => s.weapon),
      Object.fromEntries(arsenal.slots.filter((s) => s.st).map((s) => [s.weapon, s.st])),
      mode, hitBonus(level.world));                   // CS:0x9364-0x939F
    /* CS:0x936D-0x937B — with DS:0x34 set (a guardian fight, or ce64's own
     * bracket) every ordinary weapon hit plays 0x21D inside the decode.
     * [PROVEN] live: PJOYG1 under ROL plays it on each guardian-hit tick. */
    if (mode && d.weapon !== undefined) audio.play(GUARDIAN_HIT_SFX);
    despawnConsumedHit(d, arsenal.weapons, arsenal.slots.map((s) => s.area));
    /* CS:0x938E-0x9394 — the familiar's tag 0xFF deals its power DS:0x210
     * and flags AL = 1, which makes CS:0xAB4D drain the struck creature's
     * strength from the familiar (game/familiar.js hit, via combat.js). */
    if ((tag & 0xff) === 0xff) {
      return { special: 'familiar', damage: health.familiarPower,
               familiarHit: (bp) => {
                 if (familiar.hit(bp, health, (x, y) => starburst.spawn(x, y))) {
                   arsenal.altSelect = ALT_EMITTER_NONE;               // CS:0xC476
                 }
               } };
    }
    /* CS:0x93DD-0x9417 — a STARBURST particle (tag 0xFC) that hits something
     * outside guardian mode also sets off a new burst at the struck grid
     * cell: bp - 0x16CA split by 0x30 into row/column, 8 px each, plus the
     * camera. [PROVEN] live: a CS:0xA461 trace at PJOYL3 1043 returned into
     * CS:0x941A. */
    if ((tag & 0xff) === 0xfc && mode === 0) {
      const off = grid.lastHitSi - 0x16ca;
      if (off >= 0) {
        const row = Math.floor(off / 0x30), col = off % 0x30;
        starburst.spawn(col * 8 + cam.snapX, row * 8 + cam.snapY);   // CS:0x9417 -> 0xA461
      }
    }
    return d;
  };
  /* DS:0x365 — level progression only. 0 on world 1, so full damage here. */
  let difficulty = 0;
  let shotsFired = 0, creaturesShot = 0, picked = 0, consumed = 0, banked = 0;

  /* ── Treasure. DS:0x194 (money) and DS:0x3b5 (the packed-BCD score) are
   * separate quantities and only the money one is what the shop refunds
   * against. Both survive a level change; only a full restart clears them
   * (CS:0x0487 / CS:0x8D91). */
  /* The effect state the wired consumables write. DS:0x19c/0x172 (invuln),
   * DS:0x2fa (freeze), DS:0x174 (giant jump), DS:0x224 (lives) — each ticks
   * down once per frame the way the original does. Spawn protection is the
   * SHORT one: CS:0x085D calls the same helper then subtracts 170. */
  let fx = { invuln: 0, freeze: 0, giantJump: 0, lives: 2,
             arc: 0, shop: false, stateMachineSuspended: false };
  const aura = new InvulnAura();
  let lastAuraFx = [];
  const milestones = new ScoreMilestones(1);
  /* CS:0x3b4 — the health bar's own filled-segment shimmer phase (game/
   * health-bar.js). A genuine persistent global in the original (no writer
   * ever resets it on level load or restart), so it lives here beside
   * leverToggle/spikeClock/passwordSlots, not inside switchLevel's reset. */
  let healthBarShimmer = { phase: 0, tick: 0 };
  /* CS:0x01BD's own `jmp 0x9bb` (health.dead, combat.js) — game/death.js.
   * `deathSeq` is non-null for the ~1.2s burst; once the THIRD life is lost
   * (CS:0x093E `js`) `uiState` itself leaves 'game' for 'name-entry' or
   * 'hiscore-table' (the real CS:0x0943 cascade, below) — which already
   * freezes the tick loop via the ordinary `uiState !== 'game'` gate, so
   * there is no separate "game over, but still uiState 'game'" freeze flag
   * to track here any more (an earlier pass's own `gameOverState`,
   * superseded now that the screens it stood in for are real). */
  let deathSeq = null, lastDeathBurstFx = [];
  let chest118Triggered = false;   // DS:0x0360 — one-shot World 3B hoard latch
  /* The tick after a respawn is the original's CS:0x921B, the alternate tick
   * body CS:0x08F5 calls (drawn behind the blanked palette, then faded in).
   * It is a whole tick (tape poller, player, guardian hook and driver ...)
   * minus what only the main loop runs: the level timer CS:0x0154, the
   * freeze/giant-jump countdowns CS:0x0186/0x0199, the camera shake
   * CS:0x01CF, the ending gate CS:0x01E2, the brood CS:0x027F, the statue
   * CS:0x0297/0x029A, the score gate CS:0x02D5, the message countdown
   * CS:0x02DB and the tally check CS:0x02F0. [STATIC], read side by side. */
  let respawnTick = false;
  /* What CS:0x08F5 and CS:0x6DCB run AFTER their call to CS:0x921B: the
   * respawn tick polls the tape first, then the level-start sound plays.
   * Flushed at the end of the respawn tick below. [PROVEN] against the
   * PJOYL2/PJOYL3 sweeps: the shop's exit sound (CS:0x06A9) lands one tape
   * cursor after the exit pass. */
  let afterRespawnTick = [];
  /* CS:0xA461 — the starburst potion's 80-slot particle array. It is a real
   * damage source (tag 0xFC), so it lives beside the projectiles rather than
   * with the cosmetics. */
  /* CS:0x12FD/0x1312 (chest burst) and CS:0xA56F (starburst chain) read
   * the same DS:0x7E14 table as everything else, so both hold a view of the
   * CURRENT `rng` (which a level load replaces), not a generator of their own. */
  const sharedRandom = { next: () => rng.next() };
  let starburst = new Starburst(sharedRandom);
  starburst.onSpawn = () => audio.play(SPAWN_SFX);        // CS:0xA4B1, inside every spawn
  /* ⚠️ The spawn sound used to be played once per TICK when
   * `starburst.bursts` had changed, after the hero frame: a burst spawned
   * later in the tick (a chain hit in the creature scans) sounded a tick
   * late, and two in one tick sounded once. [PROVEN] live against the PJOYL3
   * sweep (1043/1049/1066): it belongs inside the spawn. */
  /* CS:0x73EC — breakable masonry. Only worlds 3-4 place solid 0x6d cells,
   * and only the six terrain-stopping weapons can reach it. */
  let blocks = new Destructibles(1);
  let purse = new Purse(), score = new Score();
  let burst = new TreasureBurst(sharedRandom);
  let opened = 0, lootLanded = 0, sbStamps = 0, lastBurstFx = null;
  let lastBlockFx = [];
  let lastNestFx = [], lastShotsFx = null, lastDebrisFx = [], lastLineHazardFx = null;
  let lastBroodFx = [], lastStatueFx = [], lastCe64Fx = [], lastSpitFx = [], lastSelectorTwoFx = [];
  let lastPatFx = [];
  let lastSpikeFx = [];
  let lastKillSmokeFx = [];
  let lastBlastFx = [];
  let lastSparkleFx = [];
  let lastTriggerSparkFx = null;   // CS:0x402B-0x40BF: ACT0/ACT1 7-frame spawn sparkle (sprites 80..86)
let lastDropFx = [];
  /* CS:0x0495-0x04A1 — the real boot state: all 4 slots empty. Keys now
   * enter through CROUCH + FIRE (CS:0x6069 -> game/pickup.js's `scanForKey`/
   * `collectKey`, wired into Player._crouch), so this no longer needs a
   * dev-seed to keep the chest-unlock branch reachable. */
  let inventory = [INVENTORY_EMPTY, INVENTORY_EMPTY, INVENTORY_EMPTY, INVENTORY_EMPTY];
  /* CS:0x02C0/0x02C3 -> game/inventory-panel.js. Drawn every tick regardless
   * of state (see that module's own header); only the highlight's
   * extend/retract animation is state-dependent. */
  let inventoryPanel = new InventoryPanel();
  /* Executing the verbs needs the inventory and the weapon slots, so the
   * context is attached here rather than beside the EventRunner. */
  events.actionCtx = buildActionCtx(level, inventory, arsenal);
  /* DS:0xb5dc — the marker list strategy 2 heads for, game/markers.js.
   * Populated below by the SAME per-object walk that drives fall physics
   * (CS:0x1511-0x1668) — every on-screen category<3 object appends one,
   * every frame, NOT gated on the hero touching it; a type-45 "attracts
   * monsters" potion resets the list and forces every System-B enemy onto
   * strategy 2 (DS:0x399). See game/markers.js's own header for why this is
   * a hard-capped, freeze-until-reset buffer rather than an accumulating
   * trail, and why its coordinates are screen-relative and FROZEN at write
   * time rather than world coordinates. */
  let markerList = new MarkerList();
  let slots = new GroupSlots();
  let enemies = [];
  let slotsA = new GroupSlots();
  /* SS:0x3768 — System A's group runtimes as bytes (leader, followers, the
   * trail ring that overruns its slot): game/sysa-group.js. Zeroed with the
   * slots, as CS:0xDE6F zeroes all 0x8E8 bytes. */
  let groupRtA = new GroupRuntimesA();
  let enemiesA = [];
  /* CS:0xBF5F/0xBF80 — the single-slot floating item-icon popup (game/
   * popup.js). Feeds selector2.js's own already-computed `rewards` array
   * (previously grown forever and never drained) and, below, System-B's own
   * per-GROUP elimination reward (`UNKNOWN_f030_item_drop`, descriptor
   * +0x10, spawn.js's `rewardId`) — both were fully decoded but had no
   * rendering module before this pass. */
  let popup = new Popup();
  /* CS:0x05BA/0x06B0/0x071E — the shop potion's shopkeeper (game/
   * shopkeeper.js). `shopSpritesIn` is DS:0x38A == 1: the shop group sits
   * over level<N> (CS:0x0608), until CS:0x21C2 puts the level back. */
  const shopkeeper = new Shopkeeper();
  let shopSpritesIn = false;
  let lastShopkeeperFx = null;
  /* CS:0x434e — the status-panel message line (game/message.js) and the
   * once-per-type "already shown" bitmap at DS:0x8cea (CS:0x462e). The bitmap
   * is cleared on a FULL level entry and not on the light re-entry path, so it
   * is rebuilt alongside the engine in switchLevel() below. */
  let messages = new MessageEngine();
  let seenTypes = new SeenBitmap();

  /**
   * `CS:0x4609` reached through the pickup dispatcher — the generic
   * name/description/value message, gated and de-duplicated.
   */
  function checkScoreMilestones({ exitPending = false } = {}) {
    const r = milestones.check(score.value, { exitPending });
    if (r.extraLife) {
      fx.lives++;
      audio.play(r.extraLife.sfx);
      messages.post(r.extraLife.message, r.extraLife.priority);
    }
    return r.bonusGem;
  }

  function postObjectMessage(type) {
    if (!level.textPool) return;
    /* `shopActive` is false because this port has no shop screen; that makes
     * the CS:0x461D gate reduce to "world 1, or the type-0x53 bypass", which
     * is exactly what the original does in a level. See messageGate's header
     * for why that is NOT the same as hard-coding "world 1 only". */
    if (!messageGate({ type, category: level.cats[type], world: level.world,
                       shopActive: false, seen: seenTypes })) return;
    const msg = composeObjectMessage(type, level.textPool);
    if (!msg) return;                       // CS:0x4679 — this type has no text
    /* CS:0x4717-0x4731 — a submit the engine REFUSED un-sets the seen bit, so
     * a message that lost a priority race is retried rather than lost. */
    if (!messages.post(msg, PRIORITY.object)) seenTypes.clear(type);
  }

  /**
   * The consumable branch of the dispatcher, `CS:0x1829`-`CS:0x1839`.
   *
   * Type 69 is the HINT TABLET and does not go through the composer at all:
   * `CS:0x63D5` builds its own buffer, submits at priority 100 and returns
   * `DX = 0`, which is what stops the player also seeing the tablet's own
   * "tablet / reveals clues". Every other handler returns a message TIER:
   *     0  -> no message          CS:0x182D `or dx,dx / jz`
   *     1  -> show it             CS:0x1831 `dec dx / jz`
   *   >=2  -> clear the priority barrier first, then show it   CS:0x1834
   */
  function postPickupMessage(c) {
    if (c.type === HINT_TABLET_TYPE) {
      /* CS:0x63DD-0x63FA: the key is the tablet's own WORLD X. The original
       * reads it back off the draw-list record it appended for this same
       * object and adds the camera origin — `(x - camX) + camX`, identically
       * the object's x, so this port compares the object's x directly. */
      const off = hintOffsetForX(level.hints.keys, level.hints.offs, c.x);
      /* ⚠️ NO MATCH IS A SHIPPED, REACHABLE BUG IN THE ORIGINAL, and it is
       * deliberately NOT reproduced. `CS:0x63FC` jumps to a nine-POP sequence
       * having pushed five words: it loads DS with the handler's own address,
       * eats its return address and RETs to the tablet's screen Y. Two of the
       * 46 shipped tablets reach it — PLEV1B's objects at x=348 and x=329,
       * against PALFILS.0B1's only live keys 1521/1611. What the corrupt path
       * was WRITTEN to show is the string at DS:0xed17, so that is what this
       * port shows. [PROVEN] live (tools/attract-capture/tablet_live.py, the
       * x=348 tablet after the real A->B switch): the RET lands on CS:0x0060
       * (the tablet's screen Y, 96) with DS = 0x63D5, runs the start-up tail
       * into the boot atlas loader CS:0x2882 and ends executing data at
       * 0x69D8:xxxx — the game HANGS, screen frozen. Not reproduced. */
      const hint = off >= 0 ? stringAt(level.textPool.arena, off) : null;
      messages.post(composeHint(hint), PRIORITY.hint);
      return;                               // CS:0x646C `sub dx,dx`
    }
    const tier = CONSUMABLES[c.rank] ? CONSUMABLES[c.rank].dx : 0;
    if (!tier) return;                      // CS:0x182F `jz 0x183c`
    if (tier >= 2) messages.barrier = 0;    // CS:0x1834 `mov byte [0x394],0`
    postObjectMessage(c.type);              // CS:0x1839 `call 0x4609`
  }
  /* Per-GROUP tracking for System-B's own elimination reward — NOT provided
   * by GroupSlots (which only tracks activation, never per-entity
   * membership or completion). Each entry mirrors the ORIGINAL's own
   * group-runtime "reward already given" latch (CS:0xEDAA/0xEDA6): fires
   * once every member is dead-or-dying (`state <= 0`, matching the
   * original's `(dead+dying) === count` test — this port's simple DYING
   * sentinel makes the two equivalent), at whichever member's own (frozen,
   * post-death) position happens to be read last. */
  let groupsB = [];
  /* System-A's OWN, separate group-elimination reward (CS:0xDFAC-0xE000,
   * `UNKNOWN_sysA_0x1f4_elimination_detector`) — a distinct mechanism from
   * System-B's above, not a duplicate, despite the identical +0x10 offset
   * on a different 50-record descriptor table. Same reward-fire condition
   * as System B (dead-or-dying === count, CS:0xDFC4). The original's
   * STRICTER dead-only slot-free condition IS now modelled — see the
   * release loop that follows the reward loop below.
   * ⚠️ This comment used to end "this port's GroupSlots has no fixed
   * runtime-slot cap to recycle", which was simply false: GroupSlots has
   * ten (spawn.js RUNTIME_SLOTS), activate() refuses when they are all
   * busy, and nothing ever freed one — so the pool filled and later
   * activations were consumed-and-lost. That was the bug.
   *
   * ⚠️ `groupsA`/`groupsB` are APPEND-ONLY for the life of a level: a group
   * that has paid its reward and released its slot keeps its record here
   * with `released: true`, because the latch is what stops a stale record
   * zeroing a slot a NEWER activation has since taken. So these arrays are
   * a log of every group ever activated, NOT a list of live ones — a
   * divergence from the original, where the ten fixed slot records are
   * reused wholesale and a released slot is indistinguishable from a fresh
   * one. Anything iterating them for "current enemies" must filter. */
  let groupsA = [];
  /* Stage 6 (CS:0xe659) is ported and now wired end to end for BOTH entity
   * systems: the reload timer, facing test and muzzle computation feed the
   * shared EnemyShots array below, the same one the nest creature fires
   * through. Counted separately per system so the split between the two
   * firing paths stays visible. */
  let firedByA = 0;
  let firedByB = 0;

  /* CS:0x8611 / CS:0x1FE7-0x2039 — the world-2 nest creature and the shared
   * enemy-shot array both exist as fully-ported, fully-tested modules
   * (nest.js, enemy-shots.js) that no caller in this file instantiated
   * before this pass. Wiring them here closes that gap for real, not just
   * for System A's stage 6. */
  let nests = new Nests(level.world, rng);
  let shots = new EnemyShots();
  /* CS:0x894E — the world-2 nest's own brood children, DS:0x8014 (world 2
   * only; NOT to be confused with the world-1 statue table below, which
   * shares the same DOS address by coincidence — game/statue.js's own header
   * explains why a JS port owns two separate arrays rather than one). Passed
   * into `nests.step()` below in place of the `null` this file previously
   * used, which is what silently made every nest death spawn nothing. */
  let brood = new Brood();
  /* DS:0xCF40 — the dormant flier (game/cf40.js), spawned from category-4
   * objects the CS:0x1C77 arm doesn't route elsewhere (types 97 / 130). */
  let cf40 = new Cf40(), lastCf40Fx = [];
  /* CS:0x7CBD/0x7B68/0x7C4B/0x7C7C — the world-1-sublevel-B awakened statue
   * (game/statue.js). Populated from the CURRENT level's own plane A once
   * `levelInfo` exists, below, and again on every level switch. */
  let statues = new Statues();
  /* CS:0x1045 — idle+FIRE's own lever/switch toggle (game/levers.js). ONE
   * instance for the whole session, matching the original's own persistent
   * globals (DS:0x346/0x3a2) — not reset on a level switch, since neither is
   * ever reset by the level-load routine either. */
  const leverToggle = new LeverToggle();
  /* CS:0x1447 — the retracting-spike hazard's shared animation clock
   * (game/spikes.js). Also a session-persistent global (DS:0x39b/0x39c/
   * 0x39f are never reset on level load), so every spike across every level
   * this session visits shares one continuous phase. */
  const spikeClock = new SpikeClock();
  /* DS:0x395 / DS:0x3DF — the spike and moving-barrier loop sounds
   * (game/loop-sfx.js). Never reset: nothing clears DS:0x3DF on a level load. */
  const loopSfx = new LoopSfx();
  const loopSfxOut = () => ({ roland: audio.driver === 'roland',
    play: (id) => audio.play(id), stop: (id) => audio.stop(id) });
  /* CS:0x148B/0x148F — DS:0x3a0, the rotating-crystal counter (type 54,
   * game/objects.js). Session-persistent for the same reason spikeClock is:
   * no direct-offset write anywhere in the image resets it. */
  const objectAnimClock = new ObjectAnimClock();
  /* DS:0x432/0x436/0x43a — the level-select password slots (game/zones.js's
   * `generatePassword`/`passwordSlotForWorld`), written by FUN_1000_69d7 on
   * a real level exit (bit 10 of the destination record's own +0x1e — see
   * zones.js) and otherwise persistent for the session, exactly like
   * leverToggle/spikeClock above: nothing in the original ever clears them,
   * not even a full restart, so `fullRestart()` below does not reset this
   * either. (The original's own storage — DS:0x432/0x436/0x43a — does get
   * overwritten by HISCORES.BIN's own load/save round-trip at CS:0x3211/
   * 0x3445; that file round-trip is the one writer this port doesn't have,
   * not something to "fix" by clearing passwordSlots on restart.) Index
   * 0/1/2 = the password that unlocks world 2/3/4 (game/zones.js's
   * `passwordWorldForSlot`). A generated password is surfaced both as event
   * text (see the ZONE_EXIT branch below) and — `UNKNOWN_password_entry_ui`
   * is now CLOSED — as a real target for the title screen's own "ENTER A
   * PASSWORD" grid (game/title-menu.js's `PasswordEntry`, dispatched from
   * `handleTitleKey` below). */
  /* `loadPersistedPasswordSlots` is declared further below (hoisted — a
   * plain `function`, not `const`), reading this port's own hard-disk-
   * install localStorage round-trip — see that declaration's own header. */
  let passwordSlots = loadPersistedPasswordSlots() || new Array(PASSWORD_SLOTS).fill(null);
  /* The inter-level bonus-tally + password-reveal sequence, game/tally.js.
   * Non-null while active — see the tick/render callbacks below for how it
   * gates the normal per-tick simulation, and `finishTallyScreen` for the
   * deferred exit effects (world advance, key clear, `switchLevel`) the
   * ZONE_EXIT branch used to run synchronously on the zone hit itself. */
  let tallyScreen = null;
  /* CS:0x7F0D — the world-3 DS:0xce64 creature and its "spit" sub-projectile
   * (game/ce64.js). Unlike nest.js/statue.js this module calls combat.js
   * directly, so main.js just hands it the real health/grid/decodeTag rather
   * than an injected closure. */
  let ce64Creatures = new Ce64Creatures(rng);
  let ce64Spits = new Ce64Spits(rng);
  /* DS:0xd2be — the Bresenham line-hazard pool (game/line-hazard.js).
   * CS:0xE659's `attackBits` divert to CS:0xE5E4 is wired for BOTH entity
   * systems: entity-a.js's `stageFacingAndFire` (called LAST, as stage 6) and
   * entity.js's `fireB` (called FIRST, before the DS:0xdbe0 mode dispatch —
   * see fireB's own header for why the two systems' call order differs) both
   * return a `{hazard:true,...}` descriptor instead of a muzzle when
   * attackBits != 0; both are routed the same way below. */
  let lineHazards = new LineHazards();
  let firedHazardsByA = 0;
  let firedHazardsByB = 0;
  /* CS:0xAD88/0xAD0D — the selector-2 stationary shooting turrets
   * (game/selector2.js). Reuses the SAME `shots`/`lineHazards` instances
   * every other emitter in this file shares — a turret's shot or hazard
   * fragment lives in the identical pool as the hero's projectiles and
   * enemy-shot family, exactly like the original's own shared arrays. */
  let selectorTwo = new SelectorTwoSpawns();
  /* CS:0xB908 — the selector-1 PGOD0x.PAT scripted objects
   * (game/pat-objects.js). `patDirectory`/`patBlobBytes` are `null` outside
   * sublevel 'a' (CS:0x3855's own load gate) or if the file failed to load,
   * in which case this stays permanently empty rather than throwing. */
  let patGroups = new PatGroups(level.patDirectory || []);
  patGroups.blobBytes = level.patBlobBytes || null;
  /* Selectors 7-10 — the "path job" / line-barrier system (game/
   * line-barriers.js). Mutates level.map.planeB directly (same convention
   * as the trigger-action verbs' own door/trapdoor writers), so it must be
   * (re)built against THIS level's own map object every level load. */
  let lineBarriers = new LineBarriers(level.map, level.lineBarrierRecords);
  /* CS:0x0172 `not byte [0x36c]` — the every-other-frame toggle the nest's
   * hatch animation reads (DS:0x36c). Not modelled elsewhere in this port
   * yet, so it is owned here. */
  let tock = 0;
  /* DS:0x36D — the other every-other-tick alternator (CS:0x0176-0x0181,
   * inc/wrap at 2). In step with `tock` except that the shop loop toggles
   * DS:0x36C alone (CS:0x6C9E), so after a shop the two can disagree.
   * Gravity (CS:0x48BB) and the rock burst pool (CS:0xB43A/0xB553/0xB5FF)
   * read this one. */
  let tock36d = 0;
  /* DS:0x8b4c — a purely visual, non-interacting particle effect (see
   * game/debris.js's header for the conflation this project made and
   * corrected chasing it). Fully ported and unit-tested but never
   * instantiated from this file before this pass — a shot the terrain
   * stopped left no puff behind it. */
  let debris = new Debris();
  /* Selector 11's guardian (game/guardian.js). Non-null means DS:0x34 = 1:
   * the main loop swaps the enemy suite for the guardian's driver. A new
   * level (every wireSpawn) starts without one. */
  let guardian = null, guardianFx = [];
  /* cs:[0xAD88] — the selector-2 turret walker's first byte. Selector 11
   * writes 0xC3 (RET) at CS:0xC4AA; the only other writer is the per-level
   * init FUN_1000_8C34 at CS:0x8E70 (0x90, NOP), called once from CS:0x0092.
   * So the turrets stay frozen and undrawn after the guardian dies, until
   * the next level load — not only while DS:0x34 is set. An exhaustive byte
   * search for `88 AD` in GAME.EXE finds only those two; [PROVEN] live: C3
   * after a forced world-4 guardian death with [0x34] = 0, 90 after the next
   * level load (docs/guardians.md). */
  let turretWalkerRet = false;
  /* DS:0x2D2 — the camera-x shake counter the world-3 guardian's 0xFD sets
   * (CS:0xD7E1), and the committed-camera-y nudge it applies (CS:0xD7E7,
   * `[0x270] -= 8`). The shake runs at CS:0x01CF whatever DS:0x34 holds. */
  let camShake = 0, camNudgeY = 0;
  /* After a guardian dies: DS:0x3BE, the CS:0xD9CA gate's score countdown,
   * and world 3's corpse (the CS:0xD557 gate). */
  let guardianScoreTicks = 0, guardianCorpse = null;
  /* World 4 (game/guardian4.js): the rise hook's background sprites this
   * tick, the ending gate CS:0xCC67 (the dead guardian), and the frozen
   * background — `w4Clean` is the export-19 save, `bgSnap` (below) the
   * export-18 snapshot export 0 blits back once DS:0x32 > 2, `w4Restore`
   * this tick's export-20 paste (the ending). */
  let guardianBg = [], guardianEnding = null;
  /* CS:0x037A's payoff screen (game/payoff.js) and its frame clock. */
  let payoffScreen = null, payoffLast = 0;
  let w4Clean = null, w4Restore = false, w4Freeze = null;
  /* ADBA:0 — graphics export 18's background snapshot (see export 0 in the
   * render callback). Level init clears DS:0x32, so a level starts without. */
  let bgSnap = null;
  /* DS:0x32 — the scripted camera (camera.js scriptedCameraStep) and its
   * target DS:0x2EC/0x2EE. Only the level (re)init clears it (CS:0x8D53);
   * a death keeps it. `camPending` is this tick's scripted result, applied
   * where the normal camera update would run. */
  let camScript = { mode: 0, tx: 0, ty: 0 }, camPending = null, camWasScripted = false;
  /* DS:0xAC90 — the materialise flash pool (game/flash.js). */
  const flashPool = new FlashPool();
  let flashFx = [];
  /* The respawn / game-over tail of the death sequence (CS:0x0930 on). */
  const respawnOrGameOver = () => {
          deathSeq = null;
          const { lives, gameOver } = loseLife(fx.lives);   // CS:0x093A/0x093E
          fx.lives = lives;
          if (gameOver) {
            /* CS:0x0943 onward — the real game-over cascade (docs/
             * dynamic-trace-and-runtime-data.md's "hiscore name-entry
             * screen" + "TOP TEN GODS" sections), superseding the earlier
             * `gameOverPlaceholder()`/"press R" stand-in death.js's own
             * header still documents (that function stays exported and
             * tested — see checks.js — it is just no longer what real play
             * reaches). `FUN_1000_318f`'s own `[0x38d]` gate (skip the
             * whole mechanism under some condition this project has not
             * traced) is not modelled — every game over here attempts the
             * real cascade. */
            pendingHiscoreRank = rankOf(hiscoreEntries, score.value);
            pendingHiscoreScoreBytes = encodeScoreBytes(score.bytes);
            /* CS:0x095D-0x0966's own 150-iteration fade — see
             * `gameOverFade`'s own header. The render callback below owns
             * the actual ramp and the transition into 'name-entry'/
             * 'hiscore-table' once it completes, the same split `quitFade`
             * already uses. */
            gameOverFade = {
              snapshot: renderer.buf.slice(), palette: level.palette, start: performance.now(),
              next: pendingHiscoreRank >= 0 ? 'name-entry' : 'hiscore-table',
            };
            audio.music('mute');                                    // CS:0x094D, export 10
            audio.play(GAME_OVER_SFX);                              // CS:0x0953
            /* CS:0x095A: export 4 waits for the jingle to end; only then
             * does the fade (CS:0x095D) start. */
            const jingleMs = audio.waitSfx();
            soundStall(jingleMs);
            gameOverFade.start += jingleMs;
            titleLoopOnMenu = true;                                 // CS:0x0993 jmp 0x2C82
            uiState = 'game-over-fade';
            $('event').textContent = 'GAME OVER';
          } else {
            health.respawn();                                       // CS:0x084B/0x0851
            /* CS:0x0845 reads DS:0x16E/0x170 — the last selector-6 checkpoint
             * (game/progress.js), which CS:0x8C34 seeds with the level spawn. */
            if (guardian) guardian.reset();                          // CS:0x086D call [0x288]
            const pos = findRespawnPosition(progress.respawn.x, progress.respawn.y,
              level.map.planeB);                                      // CS:0x0873-0x08BD
            player.teleportTo(pos.x, pos.y);                         // CS:0x08D6-0x08E6 (state 4)
            player.fallDamage = 0;                                   // CS:0x08E0, teleportTo doesn't touch this
            if (camScript.mode === 0) cam = cameraForSpawn(pos.x, pos.y, cam.lev3aLatch);   // CS:0x08C5 skips it while DS:0x32 is set; CS:0x21B5 preserves DS:0x3D5
            forceActivation();                                       // CS:0x08EB -> 0x1196
            fx.invuln = INVULN_TICKS_SPAWN;                          // CS:0x0860
            aura.start();                                            // CS:0x085D -> 0xA90B
            /* CS:0x08EE-0x0921: the music drops to volume 1 (export 8), the
             * level-start sound plays, and it fades back up (export 9) to the
             * level volume (CS:0x0370) — also inside a guardian fight. */
            audio.music('setVolume', 1);
            const respawnWorld = level.world;
            afterRespawnTick.push(() => waitSfx(() => {              // CS:0x08FB, export 4, after 0x921B
              audio.play(LEVEL_START_SFX);                           // CS:0x0902
              audio.play(INVULN_LOOP_SFX);                           // CS:0x0907, the aura's loop
              audio.music('fadeTo', levelMusicVolume(respawnWorld)); // CS:0x091C-0x0921
              /* CS:0x0926 `jmp 0x11b` -> 0x0126: the loop head plays the
               * aura's loop AGAIN while [0x172] is set (it always is after a
               * respawn), else stops it. [PROVEN] against the PJOYG2 sweep:
               * two 0x280 per respawn, from 0x090D and 0x0134. */
              if (fx.invuln > 0) audio.play(INVULN_LOOP_SFX); else audio.stop(INVULN_LOOP_STOP);
            }, true));
            musicStartTicks = 0;                                     // CS:0x0917 [0x3E8] = 0xFE
            respawnTick = true;                                      // CS:0x08F5 call 0x921B
            $('event').textContent = `respawned — ${fx.lives} ${fx.lives === 1 ? 'life' : 'lives'} left`;
          }
  };
  const wireSpawn = () => {
    guardian = null; guardianFx = []; camShake = 0; camNudgeY = 0;
    guardianScoreTicks = 0; guardianCorpse = null;
    guardianBg = []; guardianEnding = null;
    w4Clean = null; w4Restore = false; w4Freeze = null; bgSnap = null;
    camScript = { mode: 0, tx: 0, ty: 0 }; camPending = null; camWasScripted = false;
    flashPool.reset(); flashFx = [];
    /* Selector 11 — CS:0xC49C, the world's guardian (guardian.js for worlds
     * 1-3, guardian4.js for world 4). */
    events.onGuardian = () => {
      turretWalkerRet = true;                                      // CS:0xC4AA
      guardian = level.world === 4 ? new Guardian4(guardianTables.w4)
        : new Guardian(level.world, guardianTables);
      /* CS:0x0524-0x05B2 (DS:0x35C, the main loop's next pass): unless the
       * guardian is already loaded (DS:0x38A == 2), fade the level music
       * out, load context 5 (PGODSRLF.RL) and start it at 0x96. */
      if (!guardianMusic) {
        guardianMusic = true;
        panelStat3 = true;                                         // CS:0x059B/0x05A3
        audio.music('fadeOut');
        loadMusic(MUSIC_CONTEXT.GUARDIAN);
        audio.music('start', GUARDIAN_MUSIC_VOLUME);
        /* CS:0x05B7 jmp 0x011B -> 0x0126: the loop head's aura check. */
        if (fx.invuln > 0) audio.play(INVULN_LOOP_SFX); else audio.stop(INVULN_LOOP_STOP);
      }
      if (hero) overlayGuardSprites(hero, level.world).catch((e) => console.error('guard atlas', e));
      return true;
    };
    events.onSpawnB = (param) => {
      const d = level.groupsB[param];
      if (!d || !d.live) return;
      slots.activate(d);
    };
    events.onSpawnA = (param) => {
      const d = level.groupsA[param];
      if (!d || !d.live) return;
      slotsA.activate(d);
    };
    events.onSpawn2 = (param) => {
      const d = level.groupsSel2[param];
      if (!d || !d.live) return;
      selectorTwo.spawn(d, level.world);
    };
    events.onSpawn1 = (param) => {
      const d = level.patDescriptors && level.patDescriptors[param];
      if (!d) return;
      patGroups.activate(d, level.world);
    };
    /* Selectors 7-10 — arm one game/line-barriers.js record. `param` is a
     * record index (0..24), `selector` picks which of the record's own 4
     * target points/types applies (game/line-barriers.js's own
     * SELECTOR_TO_SLOT). */
    events.onPathJob = (param, selector) => { lineBarriers.arm(param, selector); };
    /* Selector 6 — CS:0x38F5 reads the hero's own DS:0x17A/0x17C. */
    events.onCheckpoint = () => {
      progress.checkpoint(player.x, player.y, levelInfo.world, levelInfo.sublevel);
    };
  };
  wireSpawn();
  /* CS:0xec60, run for every slot in state 2. Deliberately reproduced quirks:
   * a count-0 group is NOT freed (the original's `jmp 0xed38` only advances
   * the cursor), and the count is unchecked against the 10 slots — we clamp
   * and surface the clamp rather than silently truncating. */
  let clamped = 0;
  /* CS:0xFF59's sound, played the moment an entity starts materialising
   * (entity.js's `materialise`), so its random draw keeps the original's order. */
  /* CS:0xACEE — the contact hurt sound, played from inside combat.js's
   * attackHero for every landed hit. */
  combatHooks.hurtSfx = (id) => { if (!shopkeeper.active) audio.play(id); };   // CS:0xACE5: muted while cs:[0x71D] is NOP
  const playFlash = (e) => {
    if (!e.wantsFlash) return;
    e.wantsFlash = false;
    audio.play(SFX_MATERIALISE);                     // CS:0xFF5A, before the search
    if (flashPool.alloc(e.x, e.y)) e.materialise();  // CS:0xFF64 `jc` skips it when full
  };
  const runSpawns = () => {
    for (const slot of slots.slots) {
      if (slot.state !== 2) continue;
      const d = slot.desc;
      if (d.count === 0) continue;                 // never freed — faithful
      const n = Math.min(d.count, MAX_ENTITIES);
      if (d.count > MAX_ENTITIES) clamped++;
      const x = d.tileX * 32, y = d.tileY * 16;
      const onGround = groundBelow(level.map.planeB, x, y);
      const mode = ((d.flags >> 9) & 1) + (onGround ? 0 : 2);
      let delay = 0;
      const members = [];
      for (let i = 0; i < n; i++) {
        const e = Object.assign(
          new EntityB({ x, y, mode, speed: d.speed, hp: d.hp || 1,
                        cls: d.cls, delay }),
          { desc: d });      // the pathfinder reads +0x08/+0x09/+0x0c/+0x0d
        /* CS:0xECAE-0xECC2 — the spawn arms the fire timer +0x0E to a FULL
         * reload, (0x10 - (fire & 0xF)) << 2, so the first shot waits one
         * period. [PROVEN] against PJOYL3 1167: the port fired on the first
         * live tick, DOS did not. */
        if (d.fire & 0xf) e.reloadTimer = (0x10 - (d.fire & 0xf)) << 2;
        playFlash(e);        // CS:0xECAB — a zero stagger materialises at spawn
        /* CS:0xED0C-0xED13 — after spawning, the driver marks the slot live and
         * moves on to the NEXT slot: a new group is not ticked until the
         * following tick. [PROVEN] against PJOYL2 (the pathfinder's first draw). */
        e.spawnTick = true;
        enemies.push(e);
        members.push(e);
        delay += d.stagger;
      }
      /* CS:0xEDAA/0xEDA6 — this batch's own "reward already given" latch,
       * tracked here since GroupSlots has no per-entity membership of its
       * own. See spawn.js's `rewardId` and the file-header note on `popup`.
       * `slot` is carried so the group can RELEASE it on completion
       * (CS:0xEDB1) — without that the 10-slot pool fills and every later
       * selector-4 activation is consumed-and-lost. `released` latches the
       * free so a stale group record can never zero a slot that a NEWER
       * activation has since taken. */
      groupsB.push({ desc: d, members, rewardGiven: false, slot, released: false });
      slot.state = 1;
    }
  };
  /* CS:0xde7d, System A. Deliberately reproduced/disclosed quirks — see
   * entity-a.js's header: no per-entity stagger (the original's own DX
   * register never advances in this loop) and count clamped the same way
   * System B's is (the original has no bound either). */
  let clampedA = 0;
  const runSpawnsA = () => {
    for (const [g, slot] of slotsA.slots.entries()) {
      if (slot.state !== 2) continue;
      const d = slot.desc;
      if (d.count === 0) continue;
      const n = Math.min(d.count, MAX_ENTITIES);
      if (d.count > MAX_ENTITIES) clampedA++;
      const x = d.tileX * 32, y = d.tileY * 16;
      const members = [];
      for (let i = 0; i < n; i++) {
        /* CS:0xDED9 `mov [di+6],dx`, then VGA export 38 adds desc+0x14 to
         * DX per member (VGA:0x01F8): member i waits i*stagger ticks. Only
         * member 0 (DX = 0) flashes at once (CS:0xDEE0). [PROVEN] live. */
        const e = Object.assign(
          new EntityA({ x, y, cls: d.cls, hp: d.hp || 1, delay: (i * (d.stagger || 0)) & 0xffff }),
          /* DS:0xE96 + g*0x190 + i*0x28 — the entity's slot, whose fire timer
           * +0x0E carries over (entity-a.js sysAFireTimers). */
          { desc: d, slot: g * 10 + i });
        /* VGA:0x01B5-0x01C6 — export 38 seeds the fire timer +0x0E with
         * (16 - lo) * 4 when the descriptor's fire nibble lo is nonzero, and
         * leaves the slot's carried value otherwise. [PROVEN] live: 40 for
         * PLEV1A descriptor 0 (lo 6). The timer only runs once a member is
         * alive: CS:0xDF94 sends a negative +8 to the pre-life driver
         * CS:0xE2EC, which returns past the alive pipeline CS:0xE001. */
        const lo = (d.fireByte || 0) & 0xf;
        if (lo !== 0) sysAFireTimers[e.slot] = (0x10 - lo) * 4;
        playFlash(e);        // CS:0xDEE0 — only a zero wait (member 0) flashes at spawn; the rest at CS:0xE322
        e.spawnTick = true;  // CS:0xDF37 `jmp 0xdf62` — not ticked until the next tick
        enemiesA.push(e);
        members.push(e);
      }
      /* CS:0xDFED/DFDB — System-A's own "reward already given" latch, the
       * same shape as groupsB's above (this port has no group-runtime slot
       * of its own to hang it off, unlike CS:0xdf39's own `[bp+0x10]`).
       * `slot`/`released` carry System-A's own slot release (CS:0xDFF9) for
       * the same reason System B's do — see that block. */
      /* CS:0xDEED-0xDF2A — the runtime's materialise tail (+0x11 pre-select,
       * count, mask, rotation). CS:0xE30D doubles the HP of every member when
       * the pre-selected index equals SS:0x435, the GROUP-slot counter
       * (9 - slot), not the member index: a shipped mix-up, and unreachable
       * (no placed descriptor sets +4 bit 0). Gods ranked item 68. */
      const pre = groupRtA.materialise(g, d, () => rng.next());
      if (9 - g === pre) for (const e of members) e.hp = (e.hp * 2) & 0xffff;
      groupsA.push({ desc: d, members, rewardGiven: false, slot, released: false, k: g, justSpawned: true });
      slot.state = 1;
    }
  };
  /* CS:0x2189-0x21C1 (FUN_1000_2189): camera = clamp(spawn - (0x90,0x48)).
   * Proven, not guessed — see cameraForSpawn()'s own header in camera.js. */
  const camInit = (s) => cameraForSpawn(s.x, s.y);
  let cam = camInit(spawn);
  /* The direct CS:0x1196 calls (respawn 0x08EB, teleport 0x1015) recompute
   * the activation box on the spot, against the camera they just re-centred;
   * the per-tick pass is gated by CS:0x1187 (see the tick). */
  function forceActivation() {
    level.activationGate ??= newActivationGate();
    level.activationGate.force = true;
    activationDue(level.activationGate, cam.snapX, cam.snapY);
    activateObjects(level.drawObjects, activationBox(cam.snapX, cam.snapY), level.cats);
  }
  let levelInfo = { world: +LEVELS[0][0], sublevel: LEVELS[0][1] === 'A' ? 0 : 1 };
  /* CS:0x7E9B — the statue populator wants a 'a'/'b' string, not levelInfo's
   * own 0/1 encoding; producing zero records outside world 1 sublevel B is
   * the single invariant this module cares about most. */
  const sublevelLetter = (info) => (info.sublevel === 1 ? 'b' : 'a');
  statues.populate(level.map.planeA, levelInfo.world, sublevelLetter(levelInfo));
  /* `dying` is counted in the RENDER callback and was previously declared with
   * `let` inside the TICK callback — a different function scope, so the first
   * creature to die would have thrown a ReferenceError mid-frame. Hoisted here
   * beside its siblings, which is where the other counters already lived. */
  let outOfRange = 0, unstamped = 0, dying = 0;

  /* CS:0x42/0x43 -> a LEVELS key string. The real advance (FUN_1000_6b00,
   * see game/zones.js's `advanceWorld`) only ever produces sublevel A, so
   * this never needs to build a "B" key itself — but it takes `sublevel`
   * rather than hardcoding 'A' so it stays honest about that being the
   * advance rule's own output, not an assumption baked in here. */
  const levelKeyFor = (world, sublevel) => `${world}${sublevel === 1 ? 'B' : 'A'}`;

  /* True while `switchLevel` is mid-flight — the tick loop pauses rather
   * than scanning zones or stepping physics against a level that is only
   * half-loaded. There is no original-engine equivalent to cite here; DOS
   * just blocked on the synchronous file reads this port awaits instead. */
  let transitioning = false;

  async function switchLevel(key) {
    transitioning = true;
    try {
      sel.value = key;
      level = await loadLevel(key);
      try { hero = await loadSprites(level.world); digitFrames = sliceDigitFrames(hero.frames); }
      catch (e) { console.error('sprites failed to load', e); }
      spawn = levelSpawn(level.world);
      player = new Player(spawn.x, spawn.y);
      player.spawnAtLevelStart(spawn.x, spawn.y);   // CS:0x8C34 — the level-load seed
      progress.reset(level.world, spawn.x, spawn.y); // CS:0x8C34 — chain, counters, ring, respawn
      events = new EventRunner(level.map, level.palfils);
      slots = new GroupSlots(); enemies = []; clamped = 0; firedByB = 0;
      slotsA = new GroupSlots(); groupRtA = new GroupRuntimesA(); enemiesA = []; clampedA = 0; firedByA = 0;
      firedHazardsByA = 0; firedHazardsByB = 0;
      groupsB = []; groupsA = []; popup = new Popup();
      messages = new MessageEngine(); seenTypes = new SeenBitmap();
      rng = new GodsRandom(1);
      nests = new Nests(level.world, rng); shots = new EnemyShots(); tock = 0; tock36d = 0;
      lineHazards = new LineHazards();
      markerList = new MarkerList();                    // CS:0x1437
      brood = new Brood();
      cf40 = new Cf40(); lastCf40Fx = [];
      ce64Creatures = new Ce64Creatures(rng); ce64Spits = new Ce64Spits(rng);
      selectorTwo = new SelectorTwoSpawns();
      turretWalkerRet = false; lastSelectorTwoFx = [];   // CS:0x8E70 cs:[0xAD88] = 0x90
      lineBarriers = new LineBarriers(level.map, level.lineBarrierRecords);
      patGroups = new PatGroups(level.patDirectory || []);
      patGroups.blobBytes = level.patBlobBytes || null;
      debris = new Debris();
      /* ⚠️ FIXED — same bug as arsenal below, same root cause. A level
       * change resets health/bar to full (CS:0x084B/0x0851 — correct, an
       * ordinary level load DOES restore health), but the familiar's own
       * state (DS:0x168/0x210/0x304) is cleared only by CS:0x047D/0x8DDF
       * (full restarts) and CS:0xAB53 (the familiar's own death) — never by
       * an ordinary level load. `new Health()` below wiped it every time
       * regardless, which would silently re-close the shop's gate 2 the
       * moment the player left and re-entered any shop, even without the
       * familiar ever dying. Carried across explicitly instead. */
      const carriedTarget = health.target;
      const carriedFamiliar = { energy: health.familiarEnergy,
        power: health.familiarPower, wings: health.familiarWings };
      health = new Health();
      /* CS:0x8DD3/0x8E16: only a new game (fullRestart / enterAttractState)
       * resets health.target to 24; an ordinary level transition preserves
       * health.target and only resets health.bar to 1. */
      health.target = carriedTarget;
      health.familiarEnergy = carriedFamiliar.energy;
      health.familiarPower = carriedFamiliar.power;
      health.familiarWings = carriedFamiliar.wings;
      /* ⚠️ FIXED — this comment used to describe intent the code below it
       * didn't implement. A real level change is not a game restart, so
       * CS:0x914c does NOT run and the weapon slots should survive — but
       * this line unconditionally built a brand-new (unarmed) Arsenal on
       * EVERY level transition, silently disarming the hero every time,
       * which is what made the shop's own gate 1 (UNKNOWN_shop_eligibility_
       * gates, CLOSED — docs/shop.md) unreachable through its one real
       * entry path: entering a world 3/4 shop via password always calls
       * this function first. `reloadWorld` is the call that actually keeps
       * armed slots armed while re-pinning their counts under the new
       * world's PWEAPONS records (CS:0x35e9) and swapping in the per-world
       * Power table; `fullRestart()` is the one place arsenal is actually
       * rebuilt from scratch, mirroring CS:0x914c's own two callers being
       * full restarts, never a level transition. */
      arsenal.reloadWorld(level.weapons, key[1] === 'A' ? 0 : 1);
      events.actionCtx = buildActionCtx(level, inventory, arsenal);
      equipFromUI();
      grid.clear();
      shotsFired = 0; creaturesShot = 0; picked = 0; consumed = 0; banked = 0;
      /* A level change is not a restart: money, score and the inventory all
       * carry (only CS:0x0487/0x8D91/0x0498/0x8D80 clear them). The burst
       * does not — its ten records live in a fixed array that the next
       * chest overwrites wholesale anyway (CS:0x12EA never looks for free
       * slots). */
      burst = new TreasureBurst(sharedRandom); opened = 0; lootLanded = 0;
      starburst = new Starburst(sharedRandom);
      starburst.onSpawn = () => audio.play(SPAWN_SFX);      // CS:0xA4B1
      /* CS:0x2A37 (`call 75E1h`): clear the previous level's broken-block
       * restore list BEFORE loading the new map, never stamp old coordinates
       * onto the newly loaded level's planes. */
      blocks = new Destructibles(level.world);
      chest118Triggered = false;   // DS:0x0360
      /* CS:0x8EC2 and its three siblings free all four DS:0x8c3c slots on a
       * level load, so a puff never survives into the next level. */
      killSmoke.clear(); lastKillSmokeFx = [];
      /* CS:0x8E3A `call 0x1221` — the level load frees all ten sparkles. */
      sparkles.clear(); lastSparkleFx = [];
      lastTriggerSparkFx = null;
      /* CS:0x8E52 -> 0x8B4A -> 0x7F48 — disarm the drop walker, free its pool. */
      fallingDrops.clear(); lastDropFx = [];
      /* A level change is not a restart, so lives carry; the timers do not.
       * ⚠️ CORRECTED: no invulnerability at level start. The loader clears
       * DS:0x172 (CS:0x8CC7) and parks the countdown DS:0x19C at 0xFFFF
       * (CS:0x8E22); only the respawn (CS:0x085D) and the shield potion
       * (CS:0x62C8) call the aura's start, CS:0xA90B. [PROVEN] live: at a
       * world-2 level entry's CS:0x0126, DS:0x172 = 0, DS:0x19C = 0xFFFF. */
      fx = { ...fx, invuln: 0, freeze: 0, giantJump: 0,
             shop: false, stateMachineSuspended: false };
      aura.reset(); lastAuraFx = [];
      stealGate.active = false;   // DS:0x03CD
      /* CS:0x8CEB/0x8D06/0x8D0C: [0x35D] = 0, the walker off, [0x363] = -1;
       * the level load itself resets DS:0x38A (CS:0x2BFB). */
      shopkeeper.reset(); shopSpritesIn = false; lastShopkeeperFx = null;
      /* CS:0x0075 -> 0x2205/0x220C: a level entry after a guardian fight
       * reloads PSTATUS over PSTAT3. */
      panelStat3 = false;
      /* Not the original's own state (there is no "mid-death-sequence level
       * exit" in the shipped game — the death test and a level-exit trigger
       * are mutually exclusive events), but defensive: a level switch while
       * a death/game-over is in flight should not leave a stale one behind. */
      deathSeq = null; lastDeathBurstFx = []; gameOverFade = null;
      wireSpawn();
      cam = camInit(spawn);
      familiar.place(spawn, health.familiarEnergy);             // CS:0x8C56
      levelInfo = { world: +key[0], sublevel: key[1] === 'A' ? 0 : 1 };
      statues.clear().populate(level.map.planeA, levelInfo.world, sublevelLetter(levelInfo));
      outOfRange = 0; unstamped = 0;
      /* CS:0x00D3-0x00FA: export 12 with the world's context, then the
       * level-start sound; the music itself waits for CS:0x013C. The loader
       * clears DS:0x38A (CS:0x2BFB), so the next guardian loads afresh. */
      guardianMusic = false;
      waitSfx(undefined, true);                               // CS:0x8E76, inside the loader
      if (levelMusicOnLoad) {
        loadMusic(worldMusicContext(levelInfo.world), true);  // CS:0x00D8
        musicStartTicks = LEVEL_MUSIC_DELAY;
        waitSfx(() => audio.play(LEVEL_START_SFX), true);     // CS:0x00F3-0x00FA
      }
      $('event').textContent = '–';
    } finally {
      transitioning = false;
    }
  }

  /**
   * CS:0x4828 — progress bits 0, 3 and 11: switch the current world to
   * sublevel B WITHOUT a level entry. It sets [0x43]:=1 and jumps into the
   * loader (CS:0x2A4A), whose tail sees [0x38B] and goes to CS:0x484E
   * instead of the main loop's CS:0x006F — so CS:0x8C34 never runs. What
   * 484E does run: the object tables (CS:0x2234/0x8FEF/0x110A/0x1196), the
   * event re-arm (CS:0x3880), the scroll pages (CS:0x4602); the loader
   * itself re-reads the map, PALFILS, gates (CS:0x40C0), line barriers
   * (CS:0x75A9/0x75E1/0x75EF), the PAT file and statues (CS:0x7E9B).
   *
   * Carried, [PROVEN] live (world 1A -> 1B, see the doc): hero position,
   * camera, respawn point, DS:0x178, both counters and the ring. Carried
   * [STATIC] because no code on this path writes them: health, lives,
   * money, inventory, weapons, the fx timers, the zone array DS:0x8F68 (only
   * CS:0x41BC ever clears it) and the enemy runtime pools (their clears,
   * CS:0xDE6F/0xDBFB, live in CS:0x8C34). The level timer is pushed at
   * CS:0x4828 and popped at CS:0x488E around the load.
   *
   * Port simplifications, disclosed: the destructible-block queue restarts
   * empty (the original's DS:0xD0C6 queue is not cleared either, but its
   * cells belong to the map that was just replaced), the random table is not
   * regenerated (CS:0x37F6 is wall-clock seeded anyway), and the hero sprite
   * sheet is not reloaded (same world, same sheet).
   */
  async function enterSublevelB() {
    transitioning = true;
    try {
      const key = levelKeyFor(levelInfo.world, 1);
      const timer = events.actionCtx.timer;
      const zones = events.actionCtx.zones;
      sel.value = key;
      level = await loadLevel(key);
      events = new EventRunner(level.map, level.palfils);
      events.actionCtx = buildActionCtx(level, inventory, arsenal);
      events.actionCtx.timer = timer;
      events.actionCtx.zones = zones;
      lineBarriers = new LineBarriers(level.map, level.lineBarrierRecords);
      patGroups = new PatGroups(level.patDirectory || []);
      patGroups.blobBytes = level.patBlobBytes || null;
      blocks = new Destructibles(level.world);
      wireSpawn();
      levelInfo = { world: levelInfo.world, sublevel: 1 };
      statues.clear().populate(level.map.planeA, levelInfo.world, sublevelLetter(levelInfo));
      outOfRange = 0; unstamped = 0;
      /* CS:0x4869-0x487D — 484E's last act is CS:0x05D7 with its enable
       * patched to RET: the `shop` sprites go over level<N> from descriptor
       * 0x1C2 (DS:0x38A = 1), the walker's path record is primed and the
       * visit count put back. Nothing restores level<N> until a shop exit
       * or the next level entry (CS:0x21C2), so sublevel B's creatures draw
       * from shop frames: a shipped bug, kept on purpose (ranked item 60,
       * [PROVEN] live — tools/attract-capture/sublevel_live.py). PLEV1B puts
       * a shop potion 20 px from the hand-over, whose visit repairs it. */
      shopkeeper.start(levelInfo.world, false);
      shopkeeper.visits--;                                      // CS:0x4878
      shopSpritesIn = true;
      if (hero) await overlayGroupSprites(hero, levelInfo.world, 'shop');
      $('event').textContent = `sublevel B (CS:0x4828) — hero kept at (${player.x}, ${player.y})`;
    } finally {
      transitioning = false;
    }
  }

  /* CS:0x6553 — the tally, for whichever record DS:0x178 points at. Both an
   * exit zone (ACT4 via progress.setExit) and a selector-6 checkpoint whose
   * count reached the record's target land here. */
  function startProgressTally() {
    /* The original clears [0x36A] at the END of the bit walk (CS:0x696D);
     * nothing runs in between that could set it again (the tally screen and
     * the bit handlers both suspend the main loop), so clearing it first is
     * the same thing without a re-entry guard. */
    progress.pending = false;
    const rec = progress.take();
    if (!rec) return;
    const completedWorld = levelInfo.world;
    /* FUN_1000_69d7 (bit 10) — generate-if-empty, keyed to the world being
     * LEFT. Generated here rather than in the bit walk (a disclosed
     * simplification: this port's own `rng` draws no other randomness
     * during the tally sequence, so the exact tick the draw happens on
     * doesn't change the result) but only SHOWN if this call is what
     * freshly filled the slot — CS:0x69e3's own `cmp byte[SI],0/jnz` bails
     * silently on a slot that already had one, which this mirrors via
     * `wasEmpty`. */
    let passwordReveal = null;
    if (progressActions(rec.bits).includes('genPassword')) {
      const passwordSlot = passwordSlotForWorld(completedWorld);
      const wasEmpty = passwordSlot >= 0 && passwordSlot < passwordSlots.length &&
        !passwordSlots[passwordSlot];
      if (wasEmpty) {
        passwordSlots[passwordSlot] = generatePassword(rng); persistPasswordSlots();
        passwordReveal = {
          worldNumber: completedWorld + 1,             // CS:0x69f7 `inc cl` — see tally.js header
          code: passwordToString(passwordSlots[passwordSlot]),
        };
      }
    }
    /* CS:0x6565 — a record whose +4 word is 0 skips the screen entirely
     * (`jmp 0x694d`): world 1's third record, world 2's third and fourth,
     * world 4's second and third. */
    if (rec.bonus === 0) { runProgressBits(rec); return; }
    tallyScreen = new TallyScreen({
      title: rec.text.trim().replace(/\s+/g, ' '),
      lives: fx.lives,
      health: health.target,          // DS:0x192, not the chasing bar (DS:0x19a) — see combat.js's Health
      moneyTotal: purse.total,
      password: passwordReveal,
    });
    /* CS:0x6573-0x65AA: wait for the sounds, mute the music (export 10), the
     * fanfare, wait for IT to finish, then the music back (export 11) while
     * the counting runs. At the end (CS:0x67A5) another wait, then the bits. */
    waitSfx(() => {
      audio.music('mute');
      audio.play(tallyFanfareSfx(rec.word2));  // CS:0x657B -> FUN_1000_67f5, once on entry
      waitSfx(() => audio.music('unmute'));
    });
    tallyScreen.onDone = () => {
      tallyScreen = null;
      waitSfx(() => runProgressBits(rec));
    };
  }

  /* CS:0x694D — the record's bits, 11 down to 0, each through SS:0x35AA.
   * A sublevel switch returns into this walk (CS:0x489C `ret`), so the bits
   * below it act on the freshly loaded sublevel. */
  async function runProgressBits(rec) {
    for (const act of progressActions(rec.bits)) {
      switch (act) {
        case 'sublevelB': await enterSublevelB(); break;
        case 'genPassword': break;               // done in startProgressTally, see there
        case 'poolReset':
          /* FUN_1000_6992 (CS:0x6992-0x69D5, bit 9): reset all 12 runtime pools. */
          patGroups.clear(); lastPatFx = [];                 // sub_9026
          selectorTwo.clear(); lastSelectorTwoFx = [];       // sub_9026 + 0xB263 rockfall
          flashPool.reset();                                 // 0xB0C3
          lineHazards = new LineHazards(); lastLineHazardFx = null;   // 0xDBFB
          sparkles.clear(); lastSparkleFx = [];              // 0x1221
          lastTriggerSparkFx = null;
          lineBarriers.clear();                              // barrier_pool_reset
          if (level.world !== 3 && blocks) {                 // 0x69AA-0x69B4
            blocks.restoreAll(level.map.planeA, level.map.planeB);
          }
          blocks = new Destructibles(level.world); lastBlockFx = [];
          statues.clear(); lastStatueFx = [];                // 0x7E58
          ce64Spits.clear(); lastSpitFx = [];                // 0x80F7
          ce64Creatures.clear(); lastCe64Fx = [];            // 0x7F45
          nests.clear(); lastNestFx = [];                    // 0x8661
          brood.clear(); lastBroodFx = [];                   // 0x8661
          slots = new GroupSlots(); groupsB = []; enemies = [];       // 0xDE34
          slotsA = new GroupSlots(); groupRtA = new GroupRuntimesA();   // sub_DE6F
          groupsA = []; enemiesA = [];
          break;
        case 'clearKeys': clearNonPotionInventory(inventory, level.cats); break;   // FUN_1000_6ad4
        case 'reshutDoors':                                                          // CS:0x6AD0 -> 0x41BC
          reshutDoors(level.map.planeA, level.map.planeB, DOOR_TILES[level.world - 1],
            events.actionCtx.zones);
          break;
        case 'teleportCursor': progress.setTeleportCursor(levelInfo.world); break;  // CS:0x6973
        case 'timerReset': events.actionCtx.timer = 0; break;                       // CS:0x6B21
        case 'shop':
          /* CS:0x6BED — no shipped record sets bit 4. */
          console.warn('[progress] bit 4 (shop) set on record', rec.addr.toString(16));
          break;
        case 'advance': {
          /* FUN_1000_6b00 — +1, wrapped 5->1, sublevel FORCED to A. */
          const next = advanceWorld(levelInfo.world);
          await switchLevel(levelKeyFor(next.world, next.sublevel));
          break;
        }
      }
    }
    $('event').textContent = `progress record "${rec.text.trim()}" (bits 0x${rec.bits.toString(16)})`;
  }

  /**
   * CS:0x0473/CS:0x8DD9 — the full game restart CS:0x914c's own header
   * comment already names as the ONLY thing that clears the weapon slots,
   * money, score and inventory (a level change, `switchLevel`, deliberately
   * carries all four). Reached both from BEGIN QUEST (key='1A', the menu's
   * own cursor-0 dispatch: `world:=1, sublevel:='a'`) and from a correct
   * password guess (key = that world's own 'A' sublevel — CS:0x2ea0/0x2ead
   * sets the world directly, then falls into the SAME `sublevel:=0; JMP
   * 0x1000:2a37` tail BEGIN QUEST uses).
   */
  async function fullRestart(key = '1A') {
    /* CS:0x8D62-0x8D6E — every new-game start ([0x391] set at CS:0x0025 /
     * 0x2D94 / 0x2E09 / 0x2EA8) resets the difficulty scalar DS:0x365 to 0,
     * or 1 when the game starts in world 4. Nothing raises it per level: the
     * world-3 guardian's death does (CS:0xD5F7), and the game-completion loop
     * (CS:0x0445, clamped 2..4). [STATIC]. */
    difficulty = key[0] === '4' ? 1 : 0;
    fx.lives = 2;                       // CS:0x8DD9's own starting value
    purse = new Purse(); score = new Score();          // CS:0x0487/0x8D91
    milestones.reset(+key[0] || 1);                    // CS:0x8D9D-0x8DCD
    inventory = [INVENTORY_EMPTY, INVENTORY_EMPTY, INVENTORY_EMPTY, INVENTORY_EMPTY]; // CS:0x0498/0x8D80
    /* CS:0x8D73/0x8D78 — the selector and its pending copy, in the same
     * [0x391]-gated block (CS:0x8D58) as the score and inventory: a new game
     * only, not every level entry. */
    inventoryPanel.selector = inventoryPanel.pending = 0;
    /* CS:0x914c — clears all three weapon slots (the hero starts UNARMED,
     * docs/consumables-and-treasure.md). This is now the ONLY place
     * arsenal is rebuilt from scratch — switchLevel's own reloadWorld call
     * preserves it across an ordinary level change, matching CS:0x914c's
     * own two callers both being full restarts, never a level transition. */
    arsenal = new Arsenal(level.weapons);
    /* CS:0xC470 (dismiss the familiar) — called from these exact same two
     * full restarts (CS:0x047D/0x8DDF). switchLevel's own health reset
     * below now CARRIES the familiar's state forward across an ordinary
     * level change (see its own comment), so a full restart has to clear
     * it explicitly here instead, the same asymmetry as arsenal above. */
    health = new Health();                             // CS:0x8DD3 (target = 24)
    health.familiarEnergy = -1; health.familiarPower = 0; health.familiarWings = 0;
    familiar.reset();                                            // CS:0xC440, no burst ([0x391])
    resetWeaponArc(); fx.arc = 0;                                // CS:0x8DDC -> 0x95B5
    deathSeq = null; lastDeathBurstFx = []; paused = false; gameOverFade = null;
    await switchLevel(key);             // CS:0x914c's own two callers both fall into world 1
  }

  /* CS:0x043F-0x04AD — after the payoff screen the game starts again at
   * world 1A, harder, keeping the score and the lives (the ten "immortality"
   * gifts). [PROVEN] live (w4payoff.py): at the next CS:0x2A37, [0x42]/[0x43]
   * = 1/0, [0x365] 1 -> 2, lives 10 and the score unchanged, the key slots
   * [0x17E..0x184] = 0xFFFF, money [0x194/0x196] = 0, [0x366/0x367] = 3.
   *   0445  difficulty + 1, clamped to 2..4
   *   0473  CS:0x914C clears the weapon slots, 0x95B5 restores the standard
   *         arc, 0xC440 (with [0x391] set) dismisses the familiar
   *   048F  the inventory selector [0x366] and its pending copy [0x367] = 3
   *         (the level init zeroes both, CS:0x8D73/0x8D78, but only inside
   *         its [0x391]-gated new-game block, CS:0x8D58, which also zeroes
   *         the score this restart is proven to keep; whether that block
   *         runs here is not established)
   *   04A4  CS:0x228E ([0x3BB]/[0x3BC] = 0xFF), CC67 RET, jmp 0x2A37
   * [0x70]/[0x71] = 0xFF (CS:0x046B) are the score's HUD dirty flags; the port
   * redraws the HUD every frame, so there is nothing to mirror. */
  async function completionRestart() {
    difficulty = Math.min(4, Math.max(2, difficulty + 1));
    purse = new Purse();
    inventory = [INVENTORY_EMPTY, INVENTORY_EMPTY, INVENTORY_EMPTY, INVENTORY_EMPTY];
    arsenal = new Arsenal(level.weapons);
    resetWeaponArc(); fx.arc = 0;                                 // CS:0x95B5
    health.familiarEnergy = -1; health.familiarPower = 0; health.familiarWings = 0;
    familiar.reset();                                            // CS:0xC440, no burst ([0x391])
    inventoryPanel.selector = inventoryPanel.pending = 3;         // CS:0x048F / 0x0492
    deathSeq = null; lastDeathBurstFx = []; paused = false;
    uiState = 'game';
    await switchLevel('1A');
  }

  /* CS:0x0643 — DS:0x194:=0x3880, DS:0x196:=1. The FULL 32-bit value (not
   * the low word alone, an arithmetic mistake this session's own docs
   * correct — see docs/shop.md) is 0x1_3880 = 80000. */
  const SHOP_STARTING_MONEY = 80000;

  /* World 2's shop roster — `SS:0x51aa`'s own full raw list for this world
   * (docs/shop.md's `UNKNOWN_shop_roster_source`, CLOSED): the 12-id
   * "stable core" this project's own live captures agreed on, plus `2`
   * (gated on the hero's weapon slots, `UNKNOWN_shop_eligibility_gates`,
   * CLOSED — this is exactly the id that disagreed between the two live
   * captures). `ShopScreen#rebuildVisible` does the filtering; this is the
   * full candidate list, not a pre-filtered one. Every id is independently
   * confirmed a real `game/consumables.js` `CONSUMABLES` type — shop.md's
   * own cross-check. `194,197,201` are weapon-purchase ids (`WEAPON_ID_BASE
   * + weaponIndex` — fireball, throwing star, magic axe): `UNKNOWN_shop_
   * tradein_value`, CLOSED, docs/shop.md — every raw id `>=0xc0` buys
   * and equips that weapon, not "sells" anything. */
  const SHOP_ROSTER_WORLD_2 = [0, 2, 35, 36, 38, 42, 44, 51, 52, 53, 70, 71, 72, 194, 197, 201];

  /* Worlds 3 and 4 share the same 18 consumable ids (world 2's 13 minus `2`
   * plus `3,37,39,40,41`, all independently confirmed as real CONSUMABLES
   * types) but DIFFERENT weapon-purchase ids — `SS:0x51aa`'s own raw lists
   * genuinely diverge there, not a transcription choice. `2`/`3` (power
   * potions) and `40`/`41` (familiar boosts) are gated by the two
   * eligibility checks — `UNKNOWN_shop_eligibility_gates`, CLOSED, Gods/
   * docs/shop.md: gate 1 opens once the hero holds any weapon
   * (`arsenal.slots`), gate 2 opens once a familiar is alive
   * (`health.familiarEnergy`), reachable by buying `39` (the familiar
   * itself) in this same shop. `ShopScreen#rebuildVisible` applies both
   * gates AND the grid's 17-slot scroll truncation (the original's own
   * `0x25c` path — with every gate open and a full purse, world 3/4's own
   * 21/23-entry raw lists both exceed 17, so the single cheapest survivor
   * silently drops). */
  /* Verbatim SS:0x50EE (World 3, 21 entries) and SS:0x5148 (World 4, 23 entries)
   * verified byte-for-byte in game/GAME.EXE (offsets 149070 / 149160). Order
   * matters for equal-priced items so cell positions match DOS. */
  const SHOP_ROSTER_WORLD_3 = [
    0, 38, 197, 40, 35, 41, 36, 42, 194, 198, 37, 39, 2, 3, 44, 51, 52, 53, 70, 71, 72,
  ];
  const SHOP_ROSTER_WORLD_4 = [
    194, 198, 199, 200, 202, 0, 2, 3, 35, 36, 37, 38, 39, 40, 41, 42, 44, 51, 52, 53, 70, 71, 72,
  ];

  const shopRosterForWorld = (world) => (
    world === 2 ? SHOP_ROSTER_WORLD_2.slice()
    : world === 3 ? SHOP_ROSTER_WORLD_3.slice()
    : world === 4 ? SHOP_ROSTER_WORLD_4.slice()
    : []
  );

  /**
   * A correct password takes the player straight into that world's shop,
   * not the level itself. `FUN_1000_006f`'s own prologue runs the level
   * loader (`FUN_1000_8c34`) BEFORE its `DS:0x38c`/`DS:0x42` check redirects
   * into `FUN_1000_0643` (the shop's entry point) — the destination level
   * is already loaded and sitting in memory when the shop opens, and
   * leaving the shop does not load anything a second time. See
   * docs/shop.md's own "Forcing shop entry live" section for how this
   * order was established (and why entering the shop directly, skipping
   * the level load, crashes). Real prices are charged — `UNKNOWN_shop_
   * prices` is closed, see shop.js's own `PRICES` table and shop.md. */
  /* CS:0x2EA0 — a real password match AND the attract "L"+digit bypass land
   * here alike: [0x42]:=world, [0x391]:=1, JMP 0x2D9E -> the loader, whose
   * level start runs CS:0x8C34's full restart ([0x391] set) and then, at
   * CS:0x00BD-0x00CB, the shop — because [0x38C] (set when the title loop
   * starts, CS:0x2C8A; cleared only on the BEGIN QUEST path, CS:0x2D99, and
   * the joyg loader) is still 1 — for every world except 1. [PROVEN] live:
   * PJOYL2's "L2" opens the world-2 shop (VALUE 05000, money 80000). */
  async function enterViaPassword(matchWorld) {
    uiState = 'shop';
    /* CS:0x00CB: worlds 2-4 go to CS:0x0643 before the level's own export
     * 12, so no world music is loaded here. */
    levelMusicOnLoad = matchWorld === 1;
    try { await fullRestart(levelKeyFor(matchWorld, 0)); } finally { levelMusicOnLoad = true; }
    if (matchWorld === 1) { uiState = 'game'; return; }          // CS:0x00C4
    openShop(matchWorld, { midLevel: false });
  }

  /* The shop screen, from either entry: the password start (CS:0x0643 ->
   * 0x0693 -> 0x6C19) or the shopkeeper's contact (CS:0x081B -> 0x6BED).
   * The mid-level entry fades the level's music first (CS:0x6C0E) and keeps
   * the money; its exit (CS:0x6DF0, CX = 0x11B) goes straight back to the
   * main loop's head instead of through CS:0x0696's level-start sound. */
  function openShop(world, { midLevel }) {
    uiState = 'shop';
    /* CS:0x0693 -> 0x6C19: the shop's music (context 6, PGODSRLG.RL). */
    if (midLevel) audio.music('fadeOut');                       // CS:0x6C0E
    loadMusic(MUSIC_CONTEXT.SHOP);
    audio.music('start', SHOP_MUSIC_VOLUME);
    if (!midLevel) {
      purse = new Purse();
      purse.add(SHOP_STARTING_MONEY);                           // CS:0x0643 sets it, not adds
    }
    events.actionCtx.shopSummon = false;                        // CS:0x6C30 — DS:0x361 cleared on shop UI
    shopIterAcc = 0;
    shopScreen = new ShopScreen({
      prices: level.objValues,
      roster: midLevel ? midLevelShopRoster(world, shopkeeper.visits) : shopRosterForWorld(world),
      inventory,
      selectedSlot: inventoryPanel.selector,                    // CS:0x6F4B DS:0x0366
      state: { health, arsenal, lives: fx.lives },
      purse,
      onRefused: (text, priority) => {
        messages.barrier = 0;                                   // CS:0x6F6F
        messages.post(text, priority);
      },
      /* The same copy-back as a pickup's (see takeTimedEffect): the extra
       * life (type 42, in every shop roster) counts from the real lives. */
      onConsumable: (effect, result) => {
        if (result && typeof result.lives === 'number') fx.lives = result.lives;
        takeTimedEffect(effect, result);
      },
      onDone: () => {
        uiState = 'game'; shopScreen = null; paused = false;
        events.actionCtx.shopSummon = false;                    // CS:0x6C30 — DS:0x361 cleared on exit
        /* CS:0x6D7B-0x6D87: the LEV3A camera latch's nudge is paid back. */
        if (cam.lev3aLatch) { cam.lev3aLatch = false; cam.y += 0x20; }
        /* CS:0x6D97: the shop exit always reloads PSTATUS. */
        panelStat3 = false;
        /* CS:0x6D94 -> 0x21C2: level<N> goes back over the shop sprites. */
        if (shopSpritesIn) {
          shopSpritesIn = false;
          if (hero) overlayGroupSprites(hero, world, `level${world}`).catch((e) => console.error('[shop] level sprites', e));
        }
        /* CS:0x6D8F-0x6DA8 fade out and load the world's music. */
        audio.music('fadeOut');
        loadMusic(worldMusicContext(world));
        /* CS:0x6DCB — the exit runs the respawn tick CS:0x921B first. */
        respawnTick = true;
        if (midLevel) {
          /* CS:0x6DF3 `jmp cx` -> 0x011B -> 0x0126: the shield loop plays or
           * stops; no level-start sound (that is CS:0x0696's). */
          afterRespawnTick.push(() => {
            if (fx.invuln > 0) audio.play(INVULN_LOOP_SFX); else audio.stop(INVULN_LOOP_STOP);
          });
          musicStartTicks = SHOP_EXIT_MUSIC_DELAY;               // CS:0x6DAD [0x3E8] = 5
          return;
        }
        afterRespawnTick.push(() => waitSfx(() => {          // CS:0x06A2-0x06A9
          audio.play(LEVEL_START_SFX);
          /* -> CS:0x0111 ... 0x0126: a shield bought in the shop plays its
           * loop; otherwise the loop is stopped (CS:0x0137-0x0139). */
          if (fx.invuln > 0) audio.play(INVULN_LOOP_SFX); else audio.stop(INVULN_LOOP_STOP);
        }));
        musicStartTicks = LEVEL_MUSIC_DELAY;                  // CS:0x0111 re-arms DS:0x3E8
      },
    });
  }

  sel.addEventListener('change', () => { switchLevel(sel.value); });

  /* ── Attract mode (game/attract.js) ───────────────────────────────────
   * `attract` is null, or `{state, tape:{ticks, cursor}}` while the 6-state
   * `joyl`/`joyg` cycler is driving either the menu or real gameplay off a
   * decoded recording instead of the keyboard — see attract.js's own header
   * for the full CS:0x2DA6-0x2DEE trace this ports.
   *
   * `attractLoading` guards against re-entering `enterAttractState` while
   * its own `await`s are in flight (the SAME shape `transitioning` already
   * gives `switchLevel` — a joyg segment's own `enterAttractState` calls
   * `switchLevel` itself, so the two guards compose rather than duplicate). */
  let attractLoading = false;
  let shopTrace = null;   // ?debug: "cursor:tock" after each attract shop pass
  let shopIterAcc = 0;    // fractional shop passes owed during a demo (see the tape block)

  /**
   * Load `attract.js`'s `CYCLE[state]` and put the port into whatever state
   * that entry needs — CS:0x2DC7/0x2DCC (joyl: reset into the menu's own
   * redraw-poll head, `CS:0x2cc4`) or CS:0x2DE6/0x2DE9 (joyg: NOT a
   * fullRestart-bypassing jump as an earlier pass here assumed — CS:0x8C34
   * (`FUN_1000_8c34`, this whole function) turns out to BE one of
   * `fullRestart`'s own two real callers, confirmed by cross-referencing
   * its own comments' CS:0x8DD9/0x8DDF citations against this function's
   * body. So a joyg showcase entry is a full restart in every field
   * (lives/money/score/inventory/familiar/health, mirrored below in the
   * SAME order this function's own disassembly runs them) that happens to
   * land on a scripted position (`JOYG_SHOWCASE_SPAWN`) and weapon grant
   * (`JOYG_SHOWCASE_LOADOUT`, CS:0x8F3B) instead of world 1's own default
   * spawn and an unarmed hero — not a different, bespoke mechanism. */
  async function enterAttractState(state) {
    attractLoading = true;
    try {
      const entry = CYCLE[state];
      const bytes = dclDecompress(await fetchRaw(`game/${fileNameFor(entry)}`)).data;
      const { ticks } = decodeJoyRecording(bytes);
      if (entry.kind === 'joyl') {
        titleMenu.cursor = 0;                 // CS:0x2cc4 [0x385]:=0
        passwordEntry = null; nameEntry = null; hiscoreTable = null;
        uiState = 'menu';
        idleTicks = 0;                        // CS:0x2cc4's own idle-timer reset
      } else {
        /* CS:0x8C34 IS `fullRestart`'s own other real caller — confirmed
         * this pass, not assumed: `fullRestart`'s own comments already cite
         * CS:0x8DD9 (arsenal clear) and CS:0x8DDF (dismiss familiar) as one
         * of its "exact same two full restarts," and both addresses sit
         * inside THIS function, in its common prologue, before the
         * DS:0x3e7-gated showcase branch ever runs. So the showcase entry
         * is not "gameplay with some extra setup" — it is a full restart
         * that happens to land on a scripted position/loadout instead of
         * world 1's own default one. Mirrored here field-for-field:
         * lives=2 (CS:0x8DE2), money/score zeroed (CS:0x8DED/0x8D91),
         * inventory cleared (CS:0x8D80), familiar dismissed (CS:0x8DDF) —
         * all BEFORE switchLevel, exactly like fullRestart's own ordering,
         * since switchLevel deliberately carries money/score/inventory
         * forward and only clears familiar/health if this code already has. */
        fx.lives = 2;
        purse = new Purse(); score = new Score();
        milestones.reset(entry.world);                    // CS:0x8D9D-0x8DCD
        inventory = [INVENTORY_EMPTY, INVENTORY_EMPTY, INVENTORY_EMPTY, INVENTORY_EMPTY];
        inventoryPanel.selector = inventoryPanel.pending = 0;   // CS:0x8D73 / 0x8D78, [0x391] set
        health = new Health();                                       // CS:0x8DD3
        health.familiarEnergy = -1; health.familiarPower = 0; health.familiarWings = 0;
        familiar.reset();                                            // CS:0xC440, no burst ([0x391])
        resetWeaponArc(); fx.arc = 0;                                // CS:0x8DDC -> 0x95B5
        deathSeq = null; lastDeathBurstFx = []; paused = false; gameOverFade = null;
        difficulty = 0;                                   // CS:0x2E09 [0x391]=1 -> CS:0x8D62 (worlds 1-3)
        await switchLevel(levelKeyFor(entry.world, 1));   // sublevel B — JOYG_SUBLEVEL
        /* switchLevel's own `health = new Health()` already lands on
         * bar=START_BAR(1)/target=START_TARGET(24) — CS:0x8E16's own
         * `mov word[0x19a],1`, the SAME instruction `Health#respawn()` cites
         * (CS:0x0851) — so the showcase hero visibly climbs from 1 HP up to
         * full over the first ~23 ticks, matching a real respawn/restart's
         * own bar-chase animation exactly. Not a stand-in; confirmed by
         * cross-referencing the two call sites' identical opcode bytes. */
        const s = JOYG_SHOWCASE_SPAWN[entry.n];
        player = new Player(s.heroX, s.heroY);
        player.spawnAtLevelStart(s.heroX, s.heroY);       // CS:0x8C34
        cam = new Camera(s.camX, s.camY);
        /* CS:0x8F3B-0x8FC3 — a real, disassembly-derived per-world weapon
         * grant, not a fresh unarmed hero (game/attract.js's own
         * `JOYG_SHOWCASE_LOADOUT` citation). Each `count` is that many
         * separate `pickUpWeapon` calls, matching CS:0x8FE5's own `LOOP`.
         * CS:0x914c (the arsenal clear) already ran inside switchLevel's
         * OWN `arsenal.reloadWorld` this tick, but that preserves whatever
         * was armed rather than clearing it, so a fresh Arsenal is built
         * here too, matching fullRestart's own CS:0x914c/`new Arsenal`. */
        arsenal = new Arsenal(level.weapons);
        for (const { weapon, count } of JOYG_SHOWCASE_LOADOUT[entry.n]) {
          for (let i = 0; i < count; i++) pickUpWeapon(arsenal, weapon);
        }
        events.actionCtx = buildActionCtx(level, inventory, arsenal);
        uiState = 'game';
      }
      attract = { state, tape: { ticks, cursor: 0 } };
    } finally {
      attractLoading = false;
    }
  }

  /* CS:0x2CB3-0x2CC1 — reached only from the idle-timer path below, never
   * re-checked once inside the cycler (docs/dynamic-trace-and-runtime-
   * data.md's "Idle timeout has two layers" section: 3 hiscore-table shows
   * in a row with no real input). `DS:0x384 >= 2` (hard-disk install) is
   * what the original ALSO gates this on — always true for this port, see
   * `hiscoreEntries`' own header. */
  function startAttract() {
    idleCycles = 0;
    enterAttractState(0);   // fire-and-forget — same convention switchLevel's other callers use
  }

  /** Any real keypress during playback wins — see the keydown handler's
   *  own citation for why this isn't modelled from a specific address. */
  function stopAttract() {
    if (!attract) return;
    attract = null;
    uiState = 'menu';
    passwordEntry = null; nameEntry = null; hiscoreTable = null;
    shopScreen = null; tallyScreen = null; paused = false;
    idleTicks = 0; idleCycles = 0;
    /* Port-only exit (a real key mid-demo): a joyg segment may have loaded a
     * world's or the shop's music, so put the title's back (CS:0x2C82). */
    enterTitleLoopMusic();
  }

  /* ── The title screen ─────────────────────────────────────────────────
   * `uiState` gates BOTH the tick and render callbacks below. Every non-
   * 'game' state EXCEPT 'quitting'/'exit' is now TICK-POLLED (`step(input)`
   * on whichever widget is active), not keydown-driven — see title-menu.js's
   * own header for why this conversion was load-bearing, not cosmetic: the
   * attract-mode cycler (game/attract.js) needs a per-tick `input` object to
   * feed a `joyl`/`joyg` recording into, the exact same one real keyboard
   * input already fills every tick via the `input` object below. 'exit' is
   * this port's stand-in for QUIT's `INT 21h AH=4Ch` — see
   * Renderer.presentDosExit(). */
  /* Boots into 'intro' (INTROV.EXE's own pre-game sequence, game/intro.js)
   * rather than straight into 'menu' — GODS.EXE's real launch chain always
   * runs INTROV.EXE before GAME.EXE ever gets control (docs/dynamic-
   * trace-and-runtime-data.md). Any key skips it (see the keydown handler
   * below), matching a live-confirmed DOSBox test. */
  let uiState = 'intro';   // 'intro'|'menu'|'password'|'name-entry'|'hiscore-table'|'game-over-fade'|'shop'|'game'|'exit'|'quitting'
  const intro = new Intro({ roland: audio.driver === 'roland' });   // DS:0x195 == 2's waits
  /* Browsers refuse to start an AudioContext before a user gesture
   * (audio-bus.js's own header has the full citation for this port's
   * established convention: the FIRST sound always fires from inside a
   * real keydown handler). The intro plays automatically at boot, before
   * any gesture has happened, so `musicPlayer.play()` here creates the
   * context in a 'suspended' state and schedules silently — the SAME
   * keydown that skips the intro (above) is real user input and unlocks
   * it, but by then the intro is already over, so a plain 'pointerdown'
   * (a click, not a key — doesn't trigger the skip handler) is offered as
   * a way to hear it without cutting it short. Either path is a real user
   * gesture; a synthetic/automated one (Chrome-automation dispatch) is
   * NOT one and will not unlock it, matching the browser's own policy. */
  const introVoicePlayer = new PcmPlayer();
  const playIntroAudio = () => {
    /* Both layers start at INTROV counter 8 (live: the first DMA start);
     * a late unlock (pointerdown mid-intro) joins them at the current tick. */
    const behind = Math.max(0, intro.real - 8);
    /* Roland: PTITLE.RL on the MT-32 instead, started by the same call
     * (introv 0x0057 -> 0x14A6, AH=1 at 0x14B7), on PPLAYER's 50 Hz ticks. */
    if (audio.driver === 'roland') { ensureRoland().playTitle(behind); return; }
    if (introMusicBlob) musicPlayer.play(introMusicBlob, behind / SB_TICK_HZ);
    if (introSbSequence) introVoicePlayer.playSequence(introSbSequence, SB_TICK_HZ, behind);
  };
  /* Leaving the intro: GAME.EXE's title loop (CS:0x2C82) takes over. */
  const leaveIntro = () => {
    uiState = 'menu'; musicPlayer.stop(); introVoicePlayer.stop();
    if (roland) roland.silence();
    enterTitleLoopMusic();
  };
  playIntroAudio();
  const unlockIntroAudio = () => {
    if (uiState === 'intro') playIntroAudio();
  };
  addEventListener('pointerdown', unlockIntroAudio, { once: true });
  const titleMenu = new TitleMenu();
  let passwordEntry = null;
  let nameEntry = null;
  let hiscoreTable = null;
  /* Set when a GAME OVER's score beats the table's own last-place entry
   * (`hiscores.js`'s `rankOf`) — consumed the moment `nameEntry` submits,
   * see the death/game-over block below. */
  let pendingHiscoreRank = -1, pendingHiscoreScoreBytes = null;
  let shopScreen = null;
  /* CS:0x46E-onward — the live "TOP TEN GODS" table (docs/dynamic-
   * trace-and-runtime-data.md's own corrected HISCORES.BIN layout: 10 x
   * {name: 16 bytes, score: 4-byte packed BCD}). Loaded once below from the
   * shipped file, then overridden by whatever this browser's own localStorage
   * already holds — `DS:0x384 >= 2` (hard-disk install) is what makes this
   * round-trip to disk at all in the original (`docs/passwords.md`'s own
   * citation, cross-checked this session against `CS:0x229A`'s `INT 21h
   * AH=19h` "get default drive" source — see docs/dynamic-trace-and-
   * runtime-data.md's own correction); this port always models a hard-disk
   * install (the alternative makes the very feature the user asked to port
   * unreachable), so persisting via localStorage is the FAITHFUL behaviour
   * for that install type, not an arbitrary port addition — same reasoning
   * for `passwordSlots`' own persistence below, which gets it for the first
   * time in this same pass. */
  /* The keys keep the project's old name, so saves made before the rename
   * to re-gods still load. */
  const HISCORES_STORAGE_KEY = 'gods-web:hiscores:v1';
  const PASSWORDS_STORAGE_KEY = 'gods-web:passwordSlots:v1';
  function persistHiscores() {
    try {
      localStorage.setItem(HISCORES_STORAGE_KEY, JSON.stringify(
        hiscoreEntries.map((e) => ({ name: e.name, scoreBytes: Array.from(e.scoreBytes) }))));
    } catch { /* private browsing / storage disabled — silently stays in-memory only */ }
  }
  function loadPersistedHiscores() {
    try {
      const raw = localStorage.getItem(HISCORES_STORAGE_KEY);
      if (!raw) return null;
      return JSON.parse(raw).map((e) => {
        const scoreBytes = Uint8Array.from(e.scoreBytes);
        return { name: e.name, scoreBytes, score: bcdToNumber(scoreBytes) };
      });
    } catch { return null; }
  }
  let hiscoreEntries = loadPersistedHiscores() || initialHiscores;
  function persistPasswordSlots() {
    try { localStorage.setItem(PASSWORDS_STORAGE_KEY, JSON.stringify(passwordSlots)); }
    catch { /* see persistHiscores() */ }
  }
  function loadPersistedPasswordSlots() {
    try {
      const raw = localStorage.getItem(PASSWORDS_STORAGE_KEY);
      return raw ? JSON.parse(raw) : null;
    } catch { return null; }
  }
  /* CS:0x11e/0x120 (idle timer, reused level-timer pair) and CS:0x3d7 (idle-
   * cycle count) — `docs/dynamic-trace-and-runtime-data.md`'s own "Idle
   * timeout has two layers" section. Both apply to uiState 'menu' only (the
   * original's own gate is inside the MENU's poll loop specifically, not a
   * global idle timer — entering 'password'/'name-entry'/'hiscore-table'
   * leaves them untouched, exactly as CS:0x2CC4 only resets them on
   * re-entering the menu). ⚠️ DISCLOSED: this port resets `idleTicks` on
   * ANY recognized step() edge while the menu is up (movement or fire),
   * which is the natural, expected behaviour but was not independently
   * re-verified against a live capture of the exact reset condition this
   * session — the citation covers the 100-tick THRESHOLD and the "three
   * cycles" gate, not proof of what resets the counter mid-count. */
  let idleTicks = 0, idleCycles = 0;
  const IDLE_TICKS_THRESHOLD = 100;     // CS:0x2CF7 `cmp [0x11e],100`
  const IDLE_CYCLES_THRESHOLD = 2;      // CS:0x2CB3 `cmp [0x3d7],3` -> 2 hiscore shows then attract
  /* CS:0x2CBA `cmp [0x384],2 / jl` — hard-disk install only; this port
   * always models one (see hiscoreEntries' own header above), so the
   * attract cycler is always reachable, matching a real installed copy. */
  let attract = null;   // null, or {state, kind:'menu'|'game', ticks, cursor, world}
  /* ESC-to-quit and P-to-pause, live-confirmed in DOSBox (breakpoints at
   * CS:0x033E and CS:0x0357, GAME.EXE's per-tick FUN_1000_031a):
   *   CS:0x0335 CALL FUN_1000_2503 (INT 16h AH=1 peek / AH=0 read) ->
   *     AL==0x1B (ESC)  -> JMP FUN_1000_0996, which falls straight into the
   *       title-menu loop FUN_1000_2c82 (Begin Quest / Enter Password / Exit
   *       to DOS) — confirmed AL=0x011B at the breakpoint, screen back at the
   *       title menu one frame later.
   *     AL=='p'/'P'     -> CS:0x0357: a tight busy-wait (MOV [0x3ac],0 / CALL
   *       FUN_1000_2503 / JNC loop) that runs NOTHING else — no rendering, no
   *       ticks — until ANY key is read; confirmed live by an execute
   *       breakpoint at the loop head firing immediately after P, and by two
   *       frozen-then-resumed screen captures. Only Space sets [0x3ac]:=1 on
   *       exit (any other key leaves it 0); [0x3ac] itself has no reader
   *       anywhere else in GAME.EXE, so the practical effect is identical
   *       either way — the pause loop just falls through the SAME resume on
   *       any key. Confirmed live that ESC while paused does NOT quit — the
   *       pause loop has no ESC special-case, so it just unpauses like any
   *       other key (see the keydown handler below, which checks `paused`
   *       before `Escape`). */
  let paused = false;

/* CS:0x0996-0x09A6: ESC's target draws "QUIT GAME" (the SAME menu font as
 * above — see title-menu.js's MENU_ADVANCE citation) then calls the fade-out
 * driver export before falling into the title-menu loop — user-confirmed
 * live in DOSBox: "QUIT GAME is shortly on screen while the screen fades
 * out and exits to the menu". `uiState = 'quitting'` reproduces the VISIBLE
 * shape of that (frozen last game frame, "QUIT GAME" overlaid, palette
 * fading to black, then the menu) over `QUIT_FADE_MS` — a port-level
 * duration, not a byte-cited one: CS:0x359D is a single opaque driver call
 * with no GAME.EXE-side loop to time, so how long the real fade actually
 * takes is unmeasured, unlike everything else this pass confirmed with a
 * breakpoint. `quitFade.snapshot` is the world's own index buffer at the
 * instant ESC was pressed, so the frozen scene keeps rendering correctly
 * without re-running the (now-stopped) per-tick draw pipeline. */
const QUIT_FADE_MS = 600;
let quitFade = null;   // null | { snapshot: Uint8Array, palette: Uint8Array|number[], start: number }

/* CS:0x0943-0x098D — the game-over sequence's own "150-iteration palette
 * fade," full disassembly this pass: stop the music (export 10), play the
 * GAME OVER fanfare (`sfx 0x6413`, already identified — see the SFX-port
 * pass earlier this project), then `CX=0x96(150): { CALL 0x357f; CALL
 * 0x358d }` — 150 iterations of a driver-export pair (`0x357f`/`0x358d`
 * are themselves trampolines into the graphics driver's own export table,
 * `docs/drivers-and-memory.md`'s "Palette blank/fade-out/fade-in" family)
 * — before `CALL 0x318f` (name entry) and, once that returns, `AX=1; CALL
 * 0x359d` (fade back in, the SAME driver call `quitFade` above already
 * reproduces the shape of) ahead of `CALL 0x32c0` (the hiscore table).
 * `QUIT_FADE_MS`'s own header already disclosed why an exact duration
 * isn't recoverable (a tight software loop timed against the display
 * driver, not a byte-cited wall-clock figure) — this fade is the SAME kind
 * of call, so it gets the SAME treatment: a port-level duration, reusing
 * `quitFade`'s own snapshot-and-ramp mechanism rather than a second,
 * divergent implementation. Not modelled: the exact intermediate driver
 * calls between the fade-out and name-entry (CS:0x096E-0x0982, clearing
 * `DS:0x38d`/`0x33` and two more driver-export calls) — this port simply
 * shows the name-entry/hiscore-table screen once faded out, on its own
 * already-rendered background, rather than reproducing a specific
 * intermediate DAC state no player-visible difference hangs on. */
const GAME_OVER_FADE_MS = 600;
let gameOverFade = null;   // null | { snapshot, palette, start, next: 'name-entry'|'hiscore-table' }

  /* docs/dynamic-trace-and-runtime-data.md: UP/DOWN plays click sfx
   * 0x119, FIRE plays confirm sfx 0x233 — see title-menu.js's own citation
   * for the LEFT/RIGHT generalisation. Every widget below plays these from
   * its OWN `step()` return value now (title-menu.js's own header explains
   * why), not from a raw key event — this file just does `audio.play(r.sfx)`
   * wherever a `step()` result carries one. */

  /**
   * CS:0x2e6c-0x2e93 (byte-for-byte against each stored password; an empty,
   * never-generated slot never matches — zones.js's own `passwordSlots[i]`
   * is `null` until that world is first completed) PLUS CS:0x2e51-0x2e6a
   * (the attract-mode demo's own hardcoded "L"+digit bypass, `docs/
   * passwords.md`'s own citation — the demo can't feasibly script a real
   * password through recorded input, so while `attract` playback is live,
   * typing 'L' then a digit 2-4 sets the world directly, skipping the real
   * match loop). Both read the SAME submitted buffer regardless of whether
   * it came from a real player or a `joyl` recording driving this exact
   * widget — see game/attract.js's own header.
   * @returns {number} the world to jump to, or -1 (CS:0x2e8a, no match)
   */
  function matchPassword(submit) {
    const r = matchPasswordInner(submit);
    if (typeof window !== 'undefined' && window.__pwLog) window.__pwLog.push({ submit, world: r });   // ?debug
    return r;
  }
  function matchPasswordInner(submit) {
    for (let i = 0; i < passwordSlots.length; i++) {
      const pw = passwordSlots[i];
      if (pw && passwordToString(pw) === submit) return passwordWorldForSlot(i);
    }
    if (attract && submit.length === 2 && submit[0] === 'L' && submit[1] >= '2' && submit[1] <= '4') {
      return submit.charCodeAt(1) - '0'.charCodeAt(0);
    }
    return -1;
  }

  const input = { left: false, right: false, up: false, down: false, fire: false };
  const KEYMAP = {
    ArrowLeft: 'left', ArrowRight: 'right', ArrowUp: 'up', ArrowDown: 'down',
    KeyA: 'left', KeyD: 'right', KeyW: 'up', KeyS: 'down', Space: 'fire',
    /* Enter used to be a MENU-only confirm alias (the old keydown-driven
     * `handleTitleKey`'s own `MENU_CONFIRM_KEYS`). Now that every widget
     * reads the one shared `input` object, it maps to 'fire' everywhere,
     * including real gameplay — a harmless generalisation, not a citation. */
    Enter: 'fire',
  };
  addEventListener('keydown', (e) => {
    /* INTROV.EXE's own "any key skips straight to the title menu" —
     * live-confirmed (Enter, from mid-poem, landed on the real menu with no
     * intermediate screen). Checked before every other branch, including
     * attract, since attract mode is only ever reachable once 'menu' has
     * already been entered. */
    if (uiState === 'intro') { leaveIntro(); e.preventDefault(); return; }
    /* A real keypress during attract-mode playback always wins — port-only
     * (see game/attract.js's own header: the original has no clean way to
     * distinguish a real key from the recording's own writes to the SAME
     * per-tick byte, and this is the sensible behaviour for a browser port
     * regardless). Checked before every other branch below, including
     * 'shop', since the cycler's own joyl segments can drive that far. */
    if (attract) { stopAttract(); }
    if (uiState === 'shop') {
      /* The shop (game/shop.js) reads this SAME `{left,right,up,down,fire}`
       * object every tick via the Clock's own `shopScreen.step(input)` call
       * above — it needs no dedicated key handler, just a way into `input`. */
      const k = KEYMAP[e.code]; if (k) { input[k] = true; e.preventDefault(); }
      return;
    }
    if (uiState === 'password' || uiState === 'name-entry') {
      /* ESC/Backspace are port-only conveniences with no `input` bit of
       * their own (the original's per-tick joystick byte has neither) —
       * see title-menu.js's `LetterGrid#cancel`/`#eraseKey`. Everything
       * else (arrows/space) flows into `input` below like any other state,
       * consumed by the widget's own `step()` in the tick callback. */
      const widget = uiState === 'password' ? passwordEntry : nameEntry;
      if (e.code === 'Escape') {
        e.preventDefault();
        if (uiState === 'password') { passwordEntry = null; uiState = 'menu'; }
        else {
          /* CS:0x318f's own scope: cancelling name entry (port-only — the
           * original has no "back" here either) skips the insertion, not
           * the table — the table is always shown after a game over. */
          nameEntry = null;
          uiState = 'hiscore-table';
          hiscoreTable = new HiscoreTable(hiscoreEntries);
        }
        return;
      }
      if (e.code === 'Backspace') { e.preventDefault(); widget.eraseKey(); return; }
    }
    if (uiState !== 'game') {
      if (['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'Space', 'Enter']
        .includes(e.code)) e.preventDefault();
      const k = KEYMAP[e.code]; if (k) input[k] = true;
      return;
    }
    /* Paused (CS:0x0357's own busy-wait) resumes on ANY key, ESC included —
     * checked before the Escape/KeyP branches below so a paused ESC can't
     * fall through to the quit case; see the `paused` declaration above. */
    if (paused) { paused = false; e.preventDefault(); return; }
    if (e.code === 'Escape') {
      paused = false;
      tallyScreen = null; shopScreen = null;
      quitFade = { snapshot: renderer.buf.slice(), palette: level.palette, start: performance.now() };
      uiState = 'quitting';
      e.preventDefault();
      return;
    }
    if (e.code === 'KeyP') {
      if (!tallyScreen && !shopScreen) paused = true;
      e.preventDefault();
      return;
    }
    const k = KEYMAP[e.code]; if (k) { input[k] = true; e.preventDefault(); }
    /* CS:0x0943's own game-over sequence exits into the title/attract-mode
     * system — now REAL (see the death/game-over block below and game/
     * attract.js), not a placeholder: `uiState` itself leaves 'game' for
     * 'name-entry' or 'hiscore-table' the instant the third life is lost,
     * so there is no separate "press R" shortcut needed here any more —
     * those screens dismiss through their own FIRE/confirm handling
     * (title-menu.js's `LetterGrid`/`HiscoreTable`), reached via the
     * `uiState !== 'game'` branch above, not this one. */
  });
  addEventListener('keyup', (e) => {
    const k = KEYMAP[e.code]; if (k) { input[k] = false; e.preventDefault(); }
  });

  $('showUnk').addEventListener('change', (e) => {
    renderer.showUnknownTiles = e.target.checked;
  });

  /* ── the weapon picker, now a CHEAT rather than the only way to arm ──────
   * Real pickups work: walking over a type >= 0xC0 object arms the hero
   * through the original's own slot selector. This dropdown stays because
   * only 7 of the 11 weapons have a decoded spawn handler and a given level
   * may not place one of those seven — it forces a weapon so the fire chain
   * stays exercisable. It now routes through the SAME dispatcher a map pickup
   * uses, so it cannot diverge from it. Default is "none", as shipped. */
  const spawnable = spawnableWeapons(level.weapons);
  const wsel = $('weapon');
  wsel.innerHTML = '<option value="-1">none (as shipped — pick one up)</option>';
  for (const w of level.weapons) {
    const ok = spawnable.ok.includes(w.index);
    const o = document.createElement('option');
    o.value = String(w.index);
    o.textContent = WEAPON_NAMES[w.index] + (ok ? '' : ' — handler not decoded');
    o.disabled = !ok;
    wsel.appendChild(o);
  }
  function equipFromUI() {
    const n = +wsel.value;
    if (n < 0) return;                    // leave whatever was picked up
    pickUpWeapon(arsenal, n);             // CS:0x94a7, the real path
  }
  wsel.addEventListener('change', equipFromUI);

  const clock = new Clock(
    () => {
      /* The intro (game/intro.js) freezes everything else exactly like the
       * title menu/password/shop screens already do — it owns its own
       * clock and never reads `input` (skipping is keydown-driven, above). */
      if (uiState === 'intro') {
        intro.step();
        /* The real sequence does not loop (game/intro.js's own DOES NOT
         * LOOP header note) — it runs once and hands off, same as a skip. */
        if (intro.done) leaveIntro();
        return;
      }
      /* The sound drivers' waits (export 4, ROL's export 12): GAME.EXE sits in
       * the driver, so nothing ticks — not the menus, not an attract tape. */
      if (soundStalled()) return;
      /* Attract-mode playback (game/attract.js) overrides `input` from the
       * decoded recording, BEFORE anything below reads it — a `joyl` tick
       * feeds the menu/password widgets exactly like a real keypress would
       * (docs/passwords.md's "the recorded demo navigating this same title
       * menu with fake joystick input"); a `joyg` tick feeds real gameplay
       * the SAME way once `uiState` is 'game' (below). This is the whole
       * mechanism — no attract-specific branching anywhere else in this
       * callback, by construction (see title-menu.js's own header for why
       * the tick-poll conversion was what made this possible at all). */
      /* ⚠️ FIXED — reported live: "in attract mode the hero jumps off the
       * very first ladder and clips into a platform, at which point the
       * port begins to diverge from the DOS version." Root cause: this
       * block used to run — and advance `t.cursor` — UNCONDITIONALLY, even
       * while `transitioning`/`attractLoading` was true (a level load in
       * flight, e.g. the exact tick after a `joyl` recording's own BEGIN
       * QUEST selection fires `fullRestart('1A')` a few lines below, or the
       * attract-mode "L"+digit password bypass). `switchLevel`'s `await
       * loadLevel`/`await loadSprites` genuinely span multiple real
       * animation frames (a fetch + DCL decompress), during which the
       * 'game' branch below correctly holds the frame (`if (transitioning)
       * return;`) — but this block, running BEFORE that gate, kept
       * consuming (and discarding, since nothing downstream read `input`
       * that tick) recorded ticks the whole time. In the original, level
       * loads are synchronous DOS I/O — zero simulated ticks ever elapse
       * during one — so this port's own async load was silently eating a
       * few ticks' worth of the recording, permanently shifting every
       * later tick's input one frame-offset off. The desync is invisible on
       * an easy stretch of flat walking but produces exactly the reported
       * symptom the first time the recording's timing-sensitive moves (a
       * ladder mid-air grab, then a jump-off) land a frame or two away from
       * where the original's own synchronous timing puts them. Gating this
       * block the same way the 'game' branch already gates itself keeps the
       * tape's cursor and the actual number of simulated ticks in lockstep,
       * exactly like the original's blocking load. */
      /* The tally screen is gated the same way: CS:0x6553 is one blocking
       * call inside the main loop, so by the same reasoning no recorded tick
       * elapses while it runs. (Selector-6 checkpoints make mid-world tallies
       * reachable inside a demo; whether the original's own tape read sits in
       * the main loop rather than an interrupt was not traced — this follows
       * the load gate's assumption above.) */
      if (attract && tallyScreen) {
        input.up = input.down = input.left = input.right = input.fire = false;
      } else if (attract && shopScreen && !transitioning && !attractLoading) {
        /* The shop runs its OWN loop (CS:0x6C19): one DS:0x382 poll — one
         * tape entry — per pass, each pass ending in a 2-PIT-tick frame wait
         * (CS:0x6D72 `mov ax,2 / call 0x35ad`, i.e. 20 Hz: 4 passes per 3
         * of our ticks), plus one poll per pass of the fire-release wait
         * (CS:0x6E62), which has no frame wait at all. Feeding the tape in
         * exactly those units is what makes a recording's shop visit replay
         * the same way; see ShopScreen#iterate. */
        const t = attract.tape;
        shopIterAcc += 4 / 3;
        while (shopIterAcc >= 1 && shopScreen && !shopScreen.done && t.cursor < t.ticks.length) {
          shopIterAcc -= 1;
          /* CS:0x6C9E `not byte [0x36c]` — once per shop pass, right after the
           * pass's first poll (CS:0x6C93) and BEFORE its fire-release wait
           * (CS:0x6E62), so the pass that picks EXIT toggles too; only an
           * ended tape (CS:0x6E50, [0x382] = 0xFF) skips it. The level was
           * loaded (DS:0x36C = 0, CS:0x8CAF) BEFORE the shop, so gameplay
           * starts with the parity the shop leaves. [PROVEN] against PJOYL2:
           * DS:0x36C sampled live at 29 cursors across its 1190-cursor shop. */
          tock ^= 1;
          do {
            sfxAt = t.cursor + 1;   // ?debug attribution only: the pass's poll (CS:0x241D) has advanced DS:0x282
            const purchase = shopScreen.iterate(t.ticks[t.cursor].bits);
            t.cursor++;
            if (shopScreen?.moved) audio.play(SHOP_MOVE_SFX);   // EXIT's onDone nulls it
            if (shopScreen?.moneyTicked) audio.play(MONEY_TICK_SFX);   // CS:0x718B
            if (purchase && !purchase.refused) audio.play(BUY_CONFIRM_SFX);
            if (purchase && !purchase.refused && purchase.rank !== undefined && !purchase.storedInInventory) {   // CS:0x6F32, the handler
              const hid = handlerSfx(CONSUMABLES[purchase.rank], health);
              if (hid) audio.play(hid);
            }
            sfxAt = null;
          } while (shopScreen && shopScreen.fireWait && t.cursor < t.ticks.length);
          if (shopTrace) shopTrace.push(`${t.cursor}:${tock}`);   // ?debug
        }
        input.up = input.down = input.left = input.right = input.fire = false;
        if (t.cursor >= t.ticks.length) enterAttractState(nextState(attract.state));
        return;   // the shop owned this tick; gameplay resumes on the next one
      } else if (attract && !transitioning && !attractLoading) {
        const t = attract.tape;
        const frame = t.cursor < t.ticks.length ? t.ticks[t.cursor] : null;
        input.up = !!frame?.up; input.down = !!frame?.down;
        input.left = !!frame?.left; input.right = !!frame?.right; input.fire = !!frame?.fire;
        t.cursor++;
        /* CS:0xFF terminator exhausted (formats/joy.js strips it, so "ran
         * past the decoded ticks" IS "hit the terminator") — advance the
         * cycler. Disclosed: the original's own low-level "recording ended,
         * jump back to the dispatch head" mechanism was not traced this
         * pass — see attract.js's own header. */
        if (t.cursor >= t.ticks.length) enterAttractState(nextState(attract.state));
      }
      /* The inter-level tally/password sequence (game/tally.js) suspends
       * the normal per-tick simulation entirely, matching the original's
       * own state-machine-frozen tally screen (CS:0x6553's caller never
       * reaches FUN_1000_4993 while it runs) — see tally.js's own header.
       * `input.fire` is read directly rather than threaded through a
       * dedicated handler since the keydown listener below already sets it
       * while uiState stays 'game' throughout this sequence. */
      if (tallyScreen) {
        const award = tallyScreen.step(input.fire);
        if (award) {
          score.add(award);                                       // CS:0x6750 -> 0x0C80 (BCD score, not money)
          checkScoreMilestones({ exitPending: true });            // CS:0x6753 -> hud_draw_score -> loc_0CE5
        }
        /* `sfxPending` is reset to false at the TOP of every step() call
         * (tally.js), so this reads as a fresh, single-tick latch — safe to
         * play once here without a separate "already played" guard. */
        if (tallyScreen.sfxPending) audio.play(tallyScreen.sfxId || CHA_CHING_SFX);
        if (tallyScreen.done) tallyScreen.onDone();
        return;
      }
      /* The shop (game/shop.js) is its own frozen uiState, same reasoning
       * as the tally screen above but simpler — the shop's own onDone
       * (enterViaPassword) already handed off into 'game', so nothing here
       * needs to watch for a state change the way the tally screen's
       * onDone dispatch does. */
      if (shopScreen) {
        /* Read the RETURN value, not `lastPurchase` — `lastPurchase`
         * persists across ticks, so gating on it would replay the sound
         * every tick after a purchase instead of once, on the tick it
         * actually completed. Refusals have no cited sfx id (shop.md only
         * documents a message priority for them), so they stay silent.
         * During a demo the tape block above already drove the shop. */
        if (!attract) {
          /* The same pass units as the tape block above. Inside CS:0x6E62's
           * fire-release wait there is no frame wait and no tock toggle, so
           * it polls once per tick until FIRE is let go. */
          const pass = (toggle) => {
            if (toggle) tock ^= 1;                               // CS:0x6C9E, every pass
            const purchase = shopScreen.step(input);
            if (shopScreen?.moved) audio.play(SHOP_MOVE_SFX);   // EXIT's onDone nulls it
            if (shopScreen?.moneyTicked) audio.play(MONEY_TICK_SFX);   // CS:0x718B
            if (purchase && !purchase.refused) audio.play(BUY_CONFIRM_SFX);
            if (purchase && !purchase.refused && purchase.rank !== undefined && !purchase.storedInInventory) {   // CS:0x6F32, the handler
              const hid = handlerSfx(CONSUMABLES[purchase.rank], health);
              if (hid) audio.play(hid);
            }
          };
          if (shopScreen.fireWait) pass(false);
          else {
            shopIterAcc += 4 / 3;
            while (shopIterAcc >= 1 && shopScreen && !shopScreen.done && !shopScreen.fireWait) {
              shopIterAcc -= 1;
              pass(true);
            }
          }
        }
        return;
      }
      /* The title menu / password / name-entry / hiscore-table screens
       * freeze the whole simulation, same as the original's own menu loop
       * never runs FUN_1000_4993 (the per-frame player update) while it has
       * control — see the 'uiState' header comment above. Each widget plays
       * its own sfx from its `step()` return now (title-menu.js's header). */
      if (uiState === 'menu') {
        /* CS:0x2CF7 `cmp [0x11e],100` / CS:0x2CB3 `cmp [0x3d7],3` — the idle
         * timer only advances (and the whole cycler is only reachable) from
         * THIS state; see the `idleTicks`/`idleCycles` declaration above for
         * the reset-on-activity disclosure. */
        if (!attract) {
          idleTicks++;
          if (idleTicks >= IDLE_TICKS_THRESHOLD) {
            idleTicks = 0;
            hiscoreTable = new HiscoreTable(hiscoreEntries);
            uiState = 'hiscore-table';
            return;
          }
        }
        const r = titleMenu.step(input);
        if (r) {
          // any recognized edge resets BOTH counters — breaks the "N idle cycles IN A ROW" chain, see the disclosure above
          idleTicks = 0; idleCycles = 0;
          if (r.sfx) audio.play(r.sfx);
          if (r.action === 'begin') { uiState = 'game'; fullRestart('1A'); }
          else if (r.action === 'password') { uiState = 'password'; passwordEntry = new PasswordEntry(); }
          else if (r.action === 'exit') { uiState = 'exit'; }
        }
        return;
      }
      if (uiState === 'password') {
        const r = passwordEntry.step(input);
        if (r) {
          if (r.sfx) audio.play(r.sfx);
          if ('submit' in r) {
            /* CS:0x2e51-0x2e6a — the attract-mode "L"+digit bypass fires
             * ONLY during playback. ⚠️ CORRECTED: it lands on the SAME
             * continuation as a real match (CS:0x2EA0), so it opens the
             * shop too — see enterViaPassword. An earlier revision sent it
             * straight into gameplay. */
            const bypass = !!attract && r.submit.length === 2 && r.submit[0] === 'L'
              && r.submit[1] >= '2' && r.submit[1] <= '4';
            const world = bypass ? r.submit.charCodeAt(1) - 0x30 : matchPassword(r.submit);
            if (window.__pwLog) window.__pwLog.push({ submit: r.submit, bypass, world });   // ?debug
            passwordEntry = null;
            uiState = 'menu';                 // CS:0x2e8a default; overridden below on a match
            if (world > 0) enterViaPassword(world);
          }
        }
        return;
      }
      if (uiState === 'name-entry') {
        const r = nameEntry.step(input);
        if (r) {
          if (r.sfx) audio.play(r.sfx);
          if ('submit' in r) {
            /* CS:0x329A-0x32B6's own insert-and-shift-down — `hiscores.js`'s
             * `insertAt`. `pendingHiscoreRank`/`ScoreBytes` were captured at
             * the moment the third life was lost (the death/game-over block
             * below), before this screen ever opened. */
            insertAt(hiscoreEntries, pendingHiscoreRank,
              { name: r.submit, scoreBytes: pendingHiscoreScoreBytes, score: score.value });
            persistHiscores();
            nameEntry = null;
            uiState = 'hiscore-table';
            hiscoreTable = new HiscoreTable(hiscoreEntries);
          }
        }
        return;
      }
      if (uiState === 'payoff') {
        const now = performance.now();
        if (payoffScreen.step(now - payoffLast, !!input.fire)) {
          payoffScreen = null;
          completionRestart();                                     // CS:0x043F
        }
        payoffLast = now;
        return;
      }
      if (uiState === 'hiscore-table') {
        if (hiscoreTable.step(input)) {
          hiscoreTable = null;
          if (attract) { enterAttractState(nextState(attract.state)); return; }   // CS:0x2D07 `jmp 0x2caf`
          if (titleLoopOnMenu) {
            titleLoopOnMenu = false;
            idleTicks = 0; idleCycles = 0;
            titleMenu.cursor = 0;
            uiState = 'menu';
            enterTitleLoopMusic();                                                 // CS:0x0993
            return;
          }
          idleCycles++;
          if (idleCycles >= IDLE_CYCLES_THRESHOLD) { startAttract(); return; }     // CS:0x2CB3 -> 0x2DA6
          idleTicks = 0;
          titleMenu.cursor = 0;                                                    // CS:0x2CC9
          uiState = 'menu';
        }
        return;
      }
      if (uiState !== 'game') return;
      if (transitioning) return;    // a level load is in flight — hold the frame
      /* CS:0x0357's own busy-wait: pressing P freezes ticking until any key
       * is pressed — see the `paused` declaration and keydown handler above.
       * The render callback below still runs every rAF frame as usual; with
       * nothing left ticking, it just keeps redrawing the same frozen state,
       * matching the original's own silent freeze (no "PAUSED" overlay). */
      if (paused) return;
      /* CS:0x0172 `not [0x36c]` (and CS:0x0176's DS:0x36D alternator, which
       * stays equal to it) — at the TOP of the tick, before everything that
       * reads it: the player (CS:0x0254 — the climb gate, and gravity via
       * CS:0x48B0), the nest walker (CS:0x0282) and the rest. Both are zeroed
       * at level entry (CS:0x8CAC-0x8CB2), so the first tick after a load
       * sees 0xFF. ⚠️ An earlier revision flipped it near the END of the
       * tick, so every consumer ran on the opposite parity; PJOYG3's opening
       * fall (80->85->90 in DOSBox) is what exposed it. */
      tock ^= 1;
      tock36d ^= 1;                                     // CS:0x0176-0x0181
      /* CS:0x0154 -> 0x317D — the 32-bit level timer DS:0x11E/0x120 that
       * COND9/COND10 divide by 17. Advanced once per gameplay tick only (the
       * shop never calls it); zeroed at level init (CS:0x8EDE), at the shop
       * entry (CS:0x6B21) and by ACT14. It used to be the app's global tick
       * count, which failed PLEV2A's trigger 61 (`timer/17 < 50`) in PJOYL2. */
      const rt = respawnTick; respawnTick = false;           // CS:0x921B, see respawnTick
      if (!rt) events.actionCtx.timer = (events.actionCtx.timer + 1) >>> 0;
      /* CS:0x013C-0x014F — the level's music starts when DS:0x3E8 counts
       * down to 0 (export 6; a no-op if a guardian's music already plays). */
      if (musicStartTicks > 0 && --musicStartTicks === 0) {
        audio.music('start', levelMusicVolume(level.world));
      }
      /* DS:0x34 — a guardian is installed (selector 11). CS:0x01FC skips the
       * object pass (activation, walk, popup, chest burst) outside world 2;
       * CS:0x0223/0x0226/0x0272 skip the turrets, rock pools, kill smoke and
       * the enemy suite, which the guardian replaces. */
      const gm = guardian !== null;
      const objPass = !(gm && level.world !== 2);
      /* Per-tick order is the original's: snapshot the scroll origin, run the
       * state machine, probe plane B, then update the camera (CS:0x023f ->
       * 0x4993 -> 0x5ea0 -> 0x5ea4). Everything drawn this frame uses the
       * snapshot, so the hero and the background never skew apart. */
      /* CS:0x01CF -> 0x050C: while DS:0x2D2 counts down, the camera x moves
       * -4 when DS:0x36C is set and +4 otherwise, before this tick's snapshot. */
      if (camShake > 0 && !rt && !deathSeq) { cam.x += tock ? -4 : 4; camShake--; }
      cam.snapshot();
      /* CS:0x01E2 `call 0xCC67` and CS:0x01E5 `call [0x286]` — world 4's
       * ending gate (after its guardian died) and rise hook, both before the
       * object pass and the player, and neither in the hero's death ticks
       * (CS:0x01C4 jumps to CS:0x09BB past them). game/guardian4.js. */
      if (w4Freeze !== 'snap') guardianBg = [];   // a pending snapshot keeps its tick's parts
      w4Restore = false;
      if (!deathSeq && !health.dead) {
        if (guardianEnding && !rt) {
          w4Restore = guardianEnding.stepEnding(events.actionCtx.timer, {
            messages, lives: fx.lives,
            tally: () => { progress.pending = true; },            // [0x36A] = 1
            gift: (x, y, id) => {                                  // CS:0x1764 -> 0xC041
              const o = dropCarriedItem(level.drawObjects, id, x, y);
              if (o) level.drawObjects = insertSpawned(level.drawObjects.filter((q) => q !== o), level.cats, o);
            },
            complete: () => {                                      // [0x34A] = 1 -> CS:0x032E -> 0x037A
              payoffScreen = new PayoffScreen(); payoffLast = performance.now();
              uiState = 'payoff';
            },
          });
        }
        if (guardian && guardian.world === 4) {
          guardianBg = guardian.hook({ cam: { x: cam.snapX, y: cam.snapY }, camScript,
            sfx: (id) => audio.play(id), stopSfx: (id) => audio.stop(id) });
          if (guardian.freeze) { w4Freeze = guardian.freeze; guardian.freeze = null; }
        }
      }
      /* CS:0x0e83/0x0e8a — the health bar's own shimmer phase (game/health-
       * bar.js), gated on every OTHER tick in the original; unconnected to
       * anything else this tick does, so it advances here rather than
       * threading it through the render callback below. */
      stepHealthBarShimmer(healthBarShimmer);
      /* CS:0x019D -> 0x01CC -> 0x020F -> 0x0254: latch, clear the grid, move
       * and stamp the projectiles, THEN run the player. That order lives in
       * game/frame.js so the verification suite can drive it — see the note
       * there about the mutation that survived while it was inline here. */
      /* CS:0x11D3 — the activation pass, which owns `+6`. It runs ahead of the
       * object walk because the walk's own gate (CS:0x14A1) reads what it
       * writes. The box is recomputed from the SNAPPED camera. Passing `cats`
       * is what arms `fallDirty` on the same inactive->active edge CS:0x120F
       * marks dirty — see game/objects.js's fall-physics block. Gated by
       * CS:0x1187 (`activationDue`): the pass only runs when the camera
       * reaches a new 32 px column or moves 32 px in Y. A fresh level gets a
       * forced gate; respawn/teleport set `force` (their direct 0x1196 calls). */
      if (objPass) {                                   // CS:0x01FC
        level.activationGate ??= newActivationGate();
        if (activationDue(level.activationGate, cam.snapX, cam.snapY)) {
          activateObjects(level.drawObjects, activationBox(cam.snapX, cam.snapY), level.cats);
        }
        /* "in the DOS version the items don't stay up in the air but fall down
         * once they come into view" — CS:0x1511-0x1631, one object per call,
         * BEFORE the pickup contact test below (same order as the original's
         * single per-object walk: fall/bounce first, CS:0x168E's pickup call
         * second, same object, same tick). Only objects `activateObjects` just
         * armed (weapons, or category < 3) carry `fallDirty` at all. */
        for (const o of level.drawObjects) {
          if (o.dead || !(o.flag6 & 1)) continue;
          const thud = stepObjectFall(level.map, o, level.cats);   // 0x504 land, 0x505-0x507 bounce
          if (thud) audio.play(thud);
        }
        /* CS:0x160D, the SAME per-object body as the fall physics above (one
         * function, one gate) — every on-screen category<3 object appends a
         * marker every frame. See game/markers.js. */
        stepMarkers(level.drawObjects, level.cats, markerList,
                    { x: cam.snapX, y: cam.snapY });
        /* CS:0x1C91 `call 0x8611` — the world-2 nest creature's spawn, reached
         * from the object walk's category-4/sprite-0x11d dispatch arm, NOT
         * from the activation pass itself (a different per-frame walk over the
         * same array). Reproduces the documented shipped bug faithfully: the
         * object is marked dead here whether or not the spawn actually
         * succeeded (wrong world, or all 10 nest slots already busy). */
        for (const o of level.drawObjects) {
          if (o.dead || o.type !== 115 || !(o.flag6 & 1)) continue;
          nests.spawn(o.x - cam.snapX, o.y, cam.snapX);
          o.dead = true;
        }
        /* CS:0x1C7D `call 0x7f0d` — the world-3 DS:0xce64 creature's own spawn,
         * reached the same way as the nest's (object-walk, category-4 arm).
         * ⚠️ UNLIKE THE NEST, this object is only marked dead on a SUCCESSFUL
         * spawn — ce64.js's own header: "the sole caller CS:0x1C7D correctly
         * retries a full pool rather than consuming the object", the opposite
         * of the nest's own documented shipped bug just above. */
        for (const o of level.drawObjects) {
          if (o.dead || o.type !== CE64_OBJECT_TYPE || !(o.flag6 & 1)) continue;
          if (ce64Creatures.spawn(o.x - cam.snapX, o.y, cam.snapX)) o.dead = true;
        }
        /* CS:0x1CCC `call 0x8306` — every OTHER category-4 sprite (not 0x11F/
         * 0x12C/0xDC at CS:0x1B5B, nor 0x10A/0x11D at CS:0x1C77) spawns the
         * DS:0xCF40 flier; the object is freed only on success. */
        for (const o of level.drawObjects) {
          if (o.dead || !(o.flag6 & 1) || o.type < 0 || o.type >= 0xC0) continue;
          if (level.cats[o.type] !== 4) continue;
          const spr = level.objSprites[o.type];
          if (spr === 0x11f || spr === 0x12c || spr === 0xdc || spr === 0x10a || spr === 0x11d) continue;
          if (cf40.spawn(o.x - cam.snapX, o.y, cam.snapX)) o.dead = true;
        }
      }
      /* CS:0x01F2 — the line-barrier rescan (game/line-barriers.js's own
       * `tick()`), advancing every selector-7-10 barrier that has not yet
       * settled by one budget of Bresenham steps. `[PROVEN]` this session (frame.js's own
       * `LINE_BARRIERS_AT`, get_xrefs_to on CS:0x767A): called from BOTH
       * FUN_1000_006f (here, unconditionally, before pickup/projectiles/
       * the player), the death driver FUN_1000_09BB at CS:0x09C7 and the
       * respawn tick FUN_1000_921B at CS:0x9260 — so it
       * must run every tick regardless of `deathSeq`, which is why this call
       * sits ABOVE that gate rather than inside it. Corrects an earlier
       * pass that shipped this call near the END of the tick instead,
       * grouped with `lineHazards.step()` and disclosed only as "not pinned
       * to an exact CS: call site" — the site was one `get_xrefs_to` away,
       * and that placement was backwards, not merely unproven. One disclosed
       * residual: `grid.clear()`/`blocks.step()` (CS:0x01CC/0x01DF) run
       * inside `stepHeroFrame` below, i.e. AFTER this call, where the
       * original runs them BEFORE — semantically inert, since this system
       * touches neither the damage grid nor destructible blocks. Settle
       * barriers (the vast majority) are untouched by this call. */
      const rescan = lineBarriers.tick({ x: cam.snapX, y: cam.snapY });
      if (rescan) loopSfx.barrierTick(rescan.active, rescan.moved, loopSfxOut());   // CS:0x76F8

      /* CS:0x1447/0x1B72/0x1AF6 — the retracting spike hazard (types
       * 50/117/130, game/spikes.js). Undebounced flat damage, so it does NOT
       * route through the shared attackHero/creatureScansGrid contact path
       * every creature in this file uses — it applies straight to `health`.
       * It is part of FUN_1000_1432, the object walk, which CS:0x0206 calls
       * right after the barrier rescan above (CS:0x01F2) and before the
       * projectiles, the familiar and the player state machine (CS:0x0254) —
       * also from the death driver (CS:0x09DB) and the respawn tick
       * (CS:0x9274), so only the object-pass gate applies. [PROVEN] live
       * (tools/attract-capture/sound_sweep.py, PJOYL1 under ROL): on the
       * tick a lever's ACT6 kills the spikes (269, 743) the walk has already
       * counted them, and their loop stops on the NEXT tick. This block used
       * to sit after the player and stopped the loop a tick early. */
      if (objPass) {
        spikeClock.step(tock);
        /* CS:0x1450-0x148F, the same function: DS:0x39d (category-5
         * scenery) steps with DS:0x39c when DS:0x36c is 0xFF, DS:0x39e (the
         * shop potion) when it is 0, and DS:0x3a0 (the crystal) every tick. */
        objectAnimClock.step(tock);
        lastSpikeFx = stepSpikes(level.drawObjects, spikeClock,
          { x: player.x, y: player.y }, health, { invuln: fx.invuln > 0 });
        /* CS:0x1AD6 counts on-screen spikes into DS:0x39A; CS:0x14C4 starts
         * or stops their loop. */
        const spikesSeen = lastSpikeFx.filter((o) => spikeOnScreen(o.x - cam.snapX, o.y - cam.snapY)).length;
        loopSfx.spikeTick(spikesSeen, { ...loopSfxOut(), heroScripted: shopkeeper.active });   // CS:0x14D3
      }
      /* CS:0x01BD's own `jmp 0x9bb` skips the player state machine entirely
       * once the hero is dead (game/death.js) — everything else in this
       * tick (enemies, hazards, projectiles, events) keeps running, matching
       * the busiest reading of FUN_1000_09bb's own call graph; only the
       * player's own actions (fire, pickups, block-breaking, levers) stop. */
      const stepSelectorTwo = () => {
        const camS2 = { x: cam.snapX, y: cam.snapY };
        /* CS:0xAD88/0xAD0D — the selector-2 stationary shooting turrets
         * (game/selector2.js). `fire`/`spawnHazard` route into the SAME
         * `shots`/`lineHazards` pools every other emitter in this file
         * shares. `spawnHazard`'s target is deliberately the bare, unjittered
         * `hero.x+8, hero.y+6` this system's own CS:0xDBC6 computes — NOT
         * `lineHazards.spawnJittered`'s own jittered target — see
         * selector2.js's own `stepHandlerB` header for why. */
        lastSelectorTwoFx = selectorTwo.step(
          camS2, { x: player.x, y: player.y, state: player.stateIndex }, fx.freeze,
          health, grid, decodeTag, tock,
          (wx, wy, vx, cam) => shots.fire(wx, wy, vx, cam),
          (wx, wy, n, cam) => lineHazards.spawn(wx, wy, player.x + 8, player.y + 6, n),
          { invuln: fx.invuln > 0, score, debris, planeB: level.map.planeB,
            sfx: (id) => audio.play(id), flashPool, rng: () => rng.next(), difficulty,
            tock36d }).drawn;
      };
      /* With cs:[0xAD88] = RET nothing moves, fires or draws a turret. */
      const clearSelectorTwo = () => { lastSelectorTwoFx = []; };
      /* CS:0x01BD-0x01C9 (`bar <= 0`, combat.js's `health.dead`) — tested at
       * the TOP of the tick, before the player, against the bar the previous
       * tick's chase (CS:0x02C6) left. On a hit it jumps to the death driver
       * CS:0x09BB, which plays the death sound (CS:0x0A34) on this same tick.
       * The port used to detect it at the END of the chasing tick, starting
       * the burst (and its sound's random draw) a tick early — [PROVEN]
       * against PJOYG3 cursors 808/809. See game/death.js. */
      if (!deathSeq && health.dead) {
        deathSeq = new DeathBurst(player.x - cam.snapX, player.y - cam.snapY);
        audio.play(DEATH_SFX);   // once, right as the burst begins — this gate only ever fires once per death
        lastDebrisFx = [];
        lastBurstFx = null;
        lastBlockFx = [];
      }
      /* DS:0x32 as the player epilogue will see it (the driver only sets it
       * after the player). */
      camWasScripted = camScript.mode !== 0;
      camPending = null;
      player.doubleJump = fx.giantJump > 0;   // CS:0x4F6F / 0x53AD [DS:0x0174]
      let fr = null;
      {
      fr = stepHeroFrame({
        heroDead: !!deathSeq,                        // CS:0x09BB — see frame.js
        sparkle: sparkles,                           // CS:0x1239, from the pickup test
        /* CS:0xA2FC -> CS:0x3BE8: a time bomb's blast runs ACT6's kill over
         * its own box, inside the projectile step (before the player, and
         * before the ACT6 smoke walker CS:0x0239 — its puffs draw this tick). */
        areaKill: (box) => {
          events.actionCtx.objects = level.drawObjects;
      events.actionCtx.weaponSlots = arsenal.slots.map((sl) => (sl.weapon < 0 ? 0xffff : sl.weapon));
          killCategory4InBox(events.actionCtx, box.x0, box.y0, box.x1, box.y1);
        },
        familiar: { entity: familiar, rng: () => rng.next(),
                    hero: { x: player.x, y: player.y, state: player.stateIndex } },
        input, arsenal, grid, player,
        map: level.map, cam: { x: cam.snapX, y: cam.snapY }, world: level.world,
        /* CS:0x0206 — the object pass. `drawObjects` is the same array the
         * renderer walks, so collecting one removes it from the frame too. */
        objects: level.drawObjects, bar: health.bar,
        cats: level.cats, health, invuln: fx.invuln > 0,
        effects: { ...fx, starburst, shopkeeper,
                   hero: { x: player.x, y: player.y },
                   /* the teleport stone (CS:0x6217): its key table is the
                    * level's PALFILS +0x1770, its fallback DS:0x19E */
                   palfils: level.palfilsRaw, progress,
                   world: levelInfo.world, sublevel: levelInfo.sublevel },
        treasure: { values: level.objValues, inventory, purse, score, burst },
        starburst, blocks, debris,
        burst, tock, tock36d, inventory,
        /* CS:0x1045 — idle+FIRE's own lever/switch toggle (game/levers.js).
         * `level.palfils.levers` is the SAME parsed PALFILS window `events.js`
         * already reads for COND11/12; `leverToggle` mutates it in place, so
         * a level's own trigger conditions see the flip on the very next tick. */
        levers: level.palfils.levers, leverToggle, leverLocked: !!events.actionCtx.shopSummon,
        panel: inventoryPanel,                     // DS:0x366/0x367, the crouch FIRE tap
        shopkeeper,                                // CS:0x0248 / 0x49AA, the turn and the freeze
        beforePlayer: turretWalkerRet ? clearSelectorTwo : stepSelectorTwo,   // CS:0xC4AA patched 0xAD88 to RET
        objectPass: objPass,
        zoneScan: (x, y) => scanZones(events.actionCtx.zones, x, y),
        /* CS:0x38D7 — first-fit over the 200-slot runtime array. `drawObjects`
         * already excludes the map's dead slots, so the headroom here is
         * 200 minus what is live, which is the same number the original has. */
        alloc: () => {
          const live = level.drawObjects.reduce((n, o) => n + (o.dead ? 0 : 1), 0);
          if (live >= OBJECT_SLOTS) return null;
          const s = { x: 0, y: 0, type: 0, flag6: 1, dead: false };
          /* CS:0x13E0 marks the burst-settled loot's own dirty byte 0xFF the
           * instant it materializes into a real object, same mechanism as
           * activateObjects' CS:0x120F. Harmless fidelity: burst physics
           * already computes a resting position, so this is normally a
           * single immediate re-land (CS:0x1511 sees it already grounded and
           * row-aligned) rather than a visible drop. `s.type` is 0 here and
           * gets overwritten by the caller before use, so re-check eligibility
           * once the real type is known would need a second pass — the type
           * is always < 0xC0 treasure/consumable loot in practice (category
           * < 3), so arming it unconditionally matches shipped behaviour. */
          s.fallDirty = -1;
          level.drawObjects.push(s);
          return s;
        },
      });
      }
      /* CS:0x6139 (crouch tick) / CS:0x499A->0x1e06 (every other tick) — the
       * panel's own extend/retract highlight animation. Runs unconditionally,
       * same as the draw call itself. */
      inventoryPanel.step(player.state === ST.CROUCH);
      if (fr) {
      for (const t of fr.treasures) {
        if (t.sfx) audio.play(t.sfx);
        /* CS:0x18A4 (ordinary treasure, CX = type) and CS:0x18EF (a chest just
         * unlocked, CX = type|1 — the OPEN sprite's own type, which is why the
         * message reads "treasure chest / open" rather than "/ iron"). */
        if (t.outcome === 'collected') postObjectMessage(t.type);
        else if (t.outcome === 'unlocked') postObjectMessage(t.type | 1);
        if (t.outcome === 'collected') {
          $('event').textContent = `treasure +${t.value} (score +${t.score})`;
        } else if (t.outcome === 'unlocked') {
          opened++;
          $('event').textContent = `chest opened with key ${t.key} — +${t.value}, ` +
            `${t.loot.length} items thrown out`;
        } else if (t.outcome === 'locked') {
          $('event').textContent = `locked chest — needs key ${t.needsKey}`;
        }
      }
      /* CROUCH + FIRE, CS:0x6069 -> game/pickup.js's `scanForKey`/`collectKey`. */
      if (fr.keyCollected) {
        $('event').textContent =
          `key ${fr.keyCollected.type} collected (slot ${fr.keyCollected.slot})`;
        messages.barrier = 0;                                  // CS:0x6123
        postObjectMessage(fr.keyCollected.type);               // CS:0x6128 -> 0x4609
      }
      /* CS:0x615F-0x6197 — the crouch FIRE tap: 0x2831, then the newly
       * selected slot's item is named (CS:0x618E skips an empty slot). The
       * selector itself moves in player.js/inventory-panel.js. */
      if (fr.inventoryCycled) {
        audio.play(0x2831);
        const item = inventory[inventoryPanel.pending];
        if (item !== INVENTORY_EMPTY) {
          messages.barrier = 0;                                // CS:0x6192
          postObjectMessage(item);
        }
      }
      /* IDLE + FIRE, CS:0x1045 -> game/levers.js's `LeverToggle`. */
      if (fr.leverToggled) {
        audio.play(SFX_LEVER_TOGGLE);
        const on = leverToggle.animating() || (fr.leverToggled.type & 1);
        $('event').textContent =
          `lever/switch type ${fr.leverToggled.type} ${on ? 'ON' : 'OFF'}` +
          (leverToggle.animating() ? ' (animating)' : '');
      }
      /* CS:0x01DF (destructible blocks) and CS:0x0212 (starburst) update
       * every tick unconditionally, independent of chest-loot settling. */
      lastBlockFx = fr.blockFx || [];
      lastBurstFx = fr.burstFx;
      if (fr.burstFx) sbStamps += fr.burstFx.stamped;
      if (fr.loot.settled.length) {
        lootLanded += fr.loot.settled.length;
        /* ⚠️ RE-RANK ON INSERT. `sortForDraw` runs once at level load and
         * `alloc` appends, so a settled item would otherwise draw AFTER the
         * weapon pickups — where graphics export 32's three-band partition
         * puts ordinary treasure BEFORE them. Same failure this project
         * already recorded from the other side, when a stable cat-3/cat-5
         * partition left the 55 weapon pickups where they started. */
        for (const s of fr.loot.settled) {
          level.drawObjects = insertSpawned(
            level.drawObjects.filter((o) => o !== s), level.cats, s);
        }
      }
      lastDebrisFx = fr.debrisFx || [];
      if (fr.emitted) {                                    // CS:0x985f/0x9895, once per slot
        shotsFired++;
        for (let k = 0; k < (fr.emitted.sounds ?? 1); k++) audio.play(FIRE_SFX);
      }
      /* CS:0x5AAD/0x5ABA — already gated to WALK_FOOTSTEP_PHASES by
       * player.js, so this per-tick check IS the tuned cadence, not a bare
       * trigger. See audio/audio-bus.js's own header for why the earlier
       * "needs cadence tuning" caveat here was checked and closed. */
      if (fr.footstep) audio.play(FOOTSTEP_SFX);
      /* The FUN_1000_5931 thunk's four callers — the climb ping-pong's two
       * turn-arounds, already gated behind _climb's own tock===0 return. */
      if (fr.climbStep) audio.play(CLIMB_STEP_SFX);
      for (let i = 0; i < fr.landSfx; i++) audio.play(0x318);   // CS:0x4C54, every landing (player.js _enterLand)
      /* CS:0xA7F6 — one play per projectile the terrain stops this tick,
       * not one per tick: `fr.projectiles.hits` already carries one entry
       * per stop (Arsenal.step collects it from every slot's own
       * stepProjectiles call), the same array frame.js already drains for
       * the debris puff at each hit. */
      for (let i = 0; i < fr.projectiles.hits.length; i++) audio.play(TERRAIN_SFX);
      /* CS:0xa7ad — likewise one play per bounce this TICK. Arsenal.step's
       * own `this.axeBounced` is a lifetime total (for the HUD); the
       * returned `axeBounced` is the per-tick delta this hook needs. */
      for (let i = 0; i < fr.projectiles.axeBounced; i++) audio.play(AXE_BOUNCE_SFX);
      /* The time bomb's own bounce/land/detonate ids — Arsenal.step()
       * (hero-fire.js) already collects one entry per event this tick,
       * same shape as `hits`/`axeBounced` above. */
      for (const id of fr.projectiles.bombSfx) audio.play(id);
      lastBlastFx = fr.projectiles.blastFx || [];
      for (const c of fr.consumed) {
        consumed++;
        if (window.__consumedLog) window.__consumedLog.push({ ...c, result: c.result && { ...c.result } });   // ?debug
        /* CS:0x17EF and CS:0x181B — every category-0 pickup sounds 0x638
         * TWICE, before and after the rank count. [PROVEN] live: PJOYL3 1031
         * logs both (returns 0x17F5 / 0x1821). */
        if (c.sfx) { audio.play(c.sfx); audio.play(c.sfx); }
        /* CS:0x1829 — then the handler, which may play its own sound. */
        const handlerId = handlerSfx(CONSUMABLES[c.rank], health);
        if (handlerId) audio.play(handlerId);
        postPickupMessage(c);
        /* CS:0x6377 — over-healing is banked into DS:0x168 at 32 a point,
         * not discarded. UNKNOWN_DS_0168, so it is only counted here. */
        if (c.banked) banked += c.banked;
        /* ⚠️ BUG FIX. CS:0x62EC `inc word [0x224]` — the extra-life potion
         * (rank 10, type 42). `applyConsumable` was called with a SPREAD
         * COPY of `fx` (`{...fx, starburst, hero}`), so `state.lives` inside
         * that handler mutated a throwaway object; the potion incremented a
         * value nothing ever read back. `c.result.lives` already carries the
         * new total (consumables.js's own `state.lives = (state.lives??0)+1`
         * seeds from that same spread copy), so apply it to the REAL fx. */
        if (c.result && typeof c.result.lives === 'number') fx.lives = c.result.lives;
        takeTimedEffect(c.effect, c.result);
        /* ⚠️ The tablet reaches this loop through the `notWired` branch, since
         * its effect is not an `applyConsumable` state change. Left alone, the
         * debug HUD read `"tablet" (reveals clues) — hint: ...` while the panel
         * below was showing the hint perfectly — i.e. it still READ as
         * unported, which is the exact trap that hid this whole subsystem for
         * as long as it was hidden. Report what actually happened. */
        if (c.type === HINT_TABLET_TYPE) {
          const off = hintOffsetForX(level.hints.keys, level.hints.offs, c.x);
          $('event').textContent = off >= 0
            ? `tablet @x=${c.x} → hint "${String.fromCharCode(...stringAt(level.textPool.arena, off))}"`
            : `tablet @x=${c.x} → no PALFILS key (CS:0x63FC's own bug path) — "Hint Error"`;
          continue;
        }
        $('event').textContent = c.notWired
          ? `"${c.name}" (${c.desc || 'no description'}) — ${c.effect}: ${c.notWired}`
          : c.effect === 'health'
            ? `potion +${c.health}`
            : `"${c.name}" — ${c.effect}` +
              (c.result && c.result.ticks ? ` for ${c.result.ticks} frames` : '') +
              (c.result && c.result.arc ? ` (${c.result.arc})` : '');
      }
      for (const p of fr.picked) {
        picked++;
        if (p.sfx) audio.play(p.sfx);
        $('event').textContent = `picked up ${WEAPON_NAMES[p.weapon]}` +
          (p.duplicate ? ` (again — count ${p.count})` : ` into slot ${'ABC'[p.slot]}`);
      }
      }
      /* CS:0x02DB `call 0x4569` — the message line's own countdown and page
       * flip (game/message.js).
       *
       * ⚠️ ORDER, AND IT IS AN OFF-BY-ONE IF YOU GET IT WRONG. The original
       * picks objects up inside the player state machine at CS:0x0254 and
       * updates the message at CS:0x02DB — POST FIRST, THEN DECREMENT, in the
       * same frame. Running the update before the pickup block gives a
       * freshly-posted message 32 frames instead of 31.
       *
       * UNCONDITIONAL, and deliberately outside the `if (fr)` guard above:
       * CS:0x02DB is straight-line in the main loop, and `fr` is null on
       * death/game-over frames, where a message must still count down. */
      /* CS:0x0A21-0x0A30 — on the tick the death counter reaches 0x12 the
       * death driver has run only the pre-player half (above); `pop ax /
       * jmp 0x930` discards its pushed CS:0x0257 return, so the whole
       * post-player half (enemy suite, shot movers, messages, camera commit)
       * is skipped and the respawn jumps straight back to the loop head
       * (CS:0x0926 `jmp 0x11b`). [PROVEN] against PJOYL3 1486-1503: running
       * the enemies on that tick put every one of them a tick ahead. */
      if (deathSeq && deathSeq.counter >= DEATH_BURST_TICKS) {
        deathSeq.tick();
        respawnOrGameOver();
        return;
      }
      if (!rt) messages.step();                               // CS:0x02DB, not in CS:0x921B
      /* Re-sync ACT6's kill target: level.drawObjects is reassigned (not
       * mutated) by insertSpawned above on a loot settle / carried-item drop,
       * which would otherwise leave events.actionCtx.objects pointing at a
       * stale array. */
      events.actionCtx.objects = level.drawObjects;
      events.actionCtx.weaponSlots = arsenal.slots.map((sl) => (sl.weapon < 0 ? 0xffff : sl.weapon));
      /* plane-B cell -> event record -> selector 2 -> trigger evaluator */
      /* The plane-B probe is the player epilogue's (CS:0x5E9B -> 0x5FAB); the
       * death driver never reaches it. */
      const fired = (fr && fr.heroDead) ? null : events.step(player.x, player.y,
        events.makeState({ timer: events.actionCtx.timer, inventory,
          /* COND7/8 health target DS:0x192, COND13/14 the score, COND15/16
           * lives DS:0x224, COND3/4 the three weapon slots (0xFFFF = empty).
           * These used to default to 0 / empty, which made COND16 ("lives <
           * n") pass and fire PLEV2A's trigger 97 instead of 96 in PJOYL2. */
          health: health.target, lives: fx.lives, score: score.value,
          exitPending: progress.pending,
          slots3: arsenal.slots.map((s) => (s.weapon < 0 ? 0xFFFF : s.weapon)) }));
      /* ACT0/ACT1 spawn z-order re-ranking: insertSpawned expects freshly
       * spawned items to be inserted in draw order rather than left at tail. */
      if (events.actionCtx.spawned.length) {
        const fresh = events.actionCtx.spawned.splice(0);
        const freshSet = new Set(fresh);
        let list = level.drawObjects.filter((o) => !freshSet.has(o));
        for (const sl of fresh) list = insertSpawned(list, level.cats, sl);
        level.drawObjects = list;
        events.actionCtx.objects = list;
      }
      if (fired) {
        /* The verb now RUNS (game/trigger-actions.js); `fired.result` says what
         * it did. Doors and gates write the live plane arrays, so the change is
         * on screen next frame. */
        const r = fired.result;
        const what = r
          ? `${ACTION_NAMES[fired.verb] || `verb ${fired.verb}`}` +
            (r.ok === false ? ` — refused (${r.reason || 'no effect'})` : '') +
            (r.missed ? ' — MISS (ACT8 dead-guard path)' : '')
          : `verb ${fired.verb}`;
        $('event').textContent =
          `trigger ${fired.trigger}: ${what}` + (fired.msg ? ` — “${fired.msg}”` : '');
      }
      /* CS:0x4189's dead `js` is reachable in shipped data — 5 of 48 ACT8
       * records. Report it rather than diverging quietly. */
      while (diverged.length) console.warn('[trigger]', diverged.shift());

      /* CS:0x4A6D — the hero-vs-zone scan, run by the player itself from
       * idle's UP branch (CS:0x4A08, its only caller; see game/zones.js).
       * The hit is acted on here, as CS:0x0324 acts on `[0x370]` after the
       * player tick. `fr` is null on death ticks, where the player didn't run. */
      const zoneHit = fr ? player.zoneHit : null;
      /* The teleport stone (CS:0x6217) sets the SAME [0x370]/[0x3a8]/[0x22e]
       * from the object pass (CS:0x0206), earlier in the frame than the
       * player's zone scan — so a zone hit on the same tick overwrites it,
       * and only one teleport (or exit) runs. */
      let stonePacked = null;
      if (fr) for (const c of fr.consumed) {
        if (c.effect === 'teleport' && c.result && c.result.packed !== null) stonePacked = c.result.packed;
      }
      const teleportArg = zoneHit && zoneHit.kind === ZONE_TELEPORT ? zoneHit.arg
        : zoneHit && zoneHit.kind === ZONE_EXIT ? null
        : stonePacked;
      if (zoneHit && zoneHit.kind === ZONE_TELEPORT) audio.play(0x193a);   // CS:0x4AB7-0x4ABC
      /* CS:0x0FAC-0x0FDC only sets DS:0x178/DS:0x36A here; teleport arrival
       * (CS:0x0324) and the tally screen (CS:0x02F0) are deferred until the
       * end of the tick, after enemies/shots/hazards/health.chase/cam.update. */
      if (teleportArg === null && zoneHit && zoneHit.kind === ZONE_EXIT && !transitioning && !tallyScreen) {
        if (!progress.setExit(zoneHit.arg)) {
          $('event').textContent =
            `level exit — arg ${zoneHit.arg} out of range, inert (CS:0x0FC8)`;
        }
      }

      /* CS:0x0282 — the nest walker, BEFORE the System-B entity step at
       * 0x0285 (below) and after the CS:0x027F brood gate (game/nest.js's
       * `Brood`, now wired below instead of the `null` this file used to
       * pass, which is what silently made every nest death spawn nothing). */
      /* CS:0x0272 tests DS:0x34 AFTER the player, whose epilogue fires the
       * plane-B events — so a guardian installed this tick already replaces
       * the enemy suite this tick. The CS:0x01FC/0x0223/0x0226 gates above
       * ran before the player and used the tick-start value. */
      const gmLate = guardian !== null;
      /* CS:0x5EB3 — the player epilogue runs the scripted camera instead of
       * the normal one while DS:0x32 is set. It lands in the committed
       * camera; everything below still uses the snapshot (CS:0x0263). */
      if (camWasScripted && fr && !fr.heroDead) {
        camPending = { x: cam.x, y: cam.y };
        scriptedCameraStep(camPending, camScript);
      }
      const camNow = { x: cam.snapX, y: cam.snapY };
      /* CS:0x026F -> 0xA931: 4 orbiting invulnerability star orbs stamp tag
       * 0xFE (10,000 dmg) into the DamageGrid before enemy scans run. */
      lastAuraFx = fx.invuln > 0 ? aura.step(player, camNow, grid, tock) : [];
      /* CS:0x8997 (nest) / the brood's own call — the full CS:0xA9E4: hero
       * contact (ac59), then, if that did not report, the weapon grid scan
       * (a9ef), whose non-lethal hits draw the spark's two random numbers.
       * The port used to stop after the contact, so no shot could ever hurt
       * a nest or its brood. [PROVEN] against PJOYL2 cursors 1819/1820. */
      /* The statues take the bare contact and run their own scan
       * (`statueScanGrid`), so they keep this one. */
      const nestContact = (box) => attackHero(
        { x: box.x, y: box.y, w: box.w, h: box.h, strength: box.hp },
        { x: player.x, y: player.y, state: player.stateIndex }, health,
        { invuln: fx.invuln > 0, sfx: (id) => audio.play(id) }).strengthOut;
      const nestContactScan = (box) => {
        const out = attackHero(
          { x: box.x, y: box.y, w: box.w, h: box.h, strength: box.hp },
          { x: player.x, y: player.y, state: player.stateIndex }, health,
          { invuln: fx.invuln > 0, sfx: (id) => audio.play(id) }).strengthOut;
        if (out < 0) return out;
        const proxy = { x: box.x, y: box.y, state: out };
        creatureScansGrid(proxy, grid, camNow, decodeTag, difficulty, { w: box.w, h: box.h },
          null, { rng: () => rng.next(), debris, sfx: (id) => audio.play(id) });
        return proxy.state;
      };
      /* CS:0x027C -> 0x402B-0x40BF: ACT0/ACT1 7-frame spawn sparkle (sprites
       * 0x50..0x56 = 80..86), drawn via export 2 centered on the spawned item. */
      lastTriggerSparkFx = null;
      if (!gmLate && events.actionCtx.last && events.actionCtx.sparkPhase >= 0) {
        const sp = events.actionCtx.sparkPhase;
        const last = events.actionCtx.last;
        const sprId = last.type >= 0xc0
          ? (arsenal.weapons[last.type - 0xc0] ? arsenal.weapons[last.type - 0xc0].sprite : 0)
          : (0xaa + last.type);
        const f = hero && hero.frames[sprId];
        const w = f ? f.w : 16, h = f ? f.h : 16;
        lastTriggerSparkFx = {
          x: last.x - ((16 + w) >> 1) - camNow.x,
          y: last.y - ((16 - h) >> 1) - camNow.y,
          sprite: 0x50 + sp,
        };
        events.actionCtx.sparkPhase = sp + 1 >= 7 ? -1 : sp + 1;
      }
      if (!gmLate) {
        /* CS:0x027F `call 0x894d` — the brood runs BEFORE the nests
         * (CS:0x0282 `call 0x8687`), so children a nest death spawns this
         * tick first move next tick. [PROVEN] against a live DS:0x8014 peek
         * at PJOYL2 1898-1909: the port ran them the other way round and its
         * brood led DOS by exactly one step.
         * Ground-bounce honours "freezes aliens"; ballistic fall ignores it —
         * see Brood#step's own header for why that asymmetry is real. */
        /* CS:0x0279 `call 0x835c` — the DS:0xCF40 flier, FIRST in the suite. */
        lastCf40Fx = cf40.step({ cam: camNow, hero: { x: player.x, y: player.y, state: player.stateIndex },
          health, grid, decodeTag, difficulty, rng: () => rng.next(), debris, score,
          sfx: (id) => audio.play(id), invuln: fx.invuln > 0, freeze: fx.freeze, tock,
          respawnObject: (x, y, type) => {                     // CS:0x8565 -> 0x38D7
            const slot = allocObject(level.drawObjects);
            if (!slot) return;
            slot.x = x; slot.y = y; slot.type = type; slot.flag6 = 0;
          } });
        if (!rt) lastBroodFx = brood.step(camNow, fx.freeze, nestContactScan, level.map.planeB, score).drawn;
        const nestResult = nests.step(
          camNow, { x: player.x }, fx.freeze,
          nestContactScan, brood, tock);
        for (const s of nestResult.shots) {
          shots.fire(s.x, s.y, s.dir, camNow);
        }
        lastNestFx = nestResult.drawn;
      } else {
        lastCf40Fx = []; lastBroodFx = []; lastNestFx = [];
      }

      /* CS:0x7CBD/0x7B68 — the world-1-sublevel-B awakened statue. `statues`
       * is empty (zero records) outside world 1 sublevel B, so this is a
       * cheap no-op everywhere else. The trigger's own "don't wake on the
       * hero" probe and the live creature's contact test share the SAME
       * `nestContact` shape (`(box) => strengthOut`), since both are plain
       * attackHero calls with a caller-supplied box. Both run inside the
       * DS:0x35E bracket (CS:0x7C8B-0x7C93), which the nests' do not, so the
       * statue gets its own contact (combat.js KILL_ALT_SFX). */
      const statueContact = (box) => attackHero(
        { x: box.x, y: box.y, w: box.w, h: box.h, strength: box.hp },
        { x: player.x, y: player.y, state: player.stateIndex }, health,
        { invuln: fx.invuln > 0, sfx: (id) => audio.play(id), alt35e: true }).strengthOut;
      const statueScanGrid = (entity) => {
        const r = creatureScansGrid(entity, grid, camNow, decodeTag,
                                     difficulty, undefined, null,
                                     { rng: () => rng.next(), debris,
                                       sfx: (id) => audio.play(id), alt35e: true });
        return { killed: r.killed };
      };
      /* ⚠️ NOT `nestContact`. `checkTrigger`'s own "defer if the hero is
       * standing on the dormant statue" probe (`CS:0x7D6E call 0x1000:ac59`,
       * DIRECTLY — confirmed live in Ghidra, unlike statue.js's own live-
       * creature touch test at `CS:0x7C90 call 0x1000:a9e4`) never reaches
       * `a9e4`'s `abc0`, so it never plays a sound in the original — it
       * even snapshots/restores `health.target` around the call BECAUSE
       * it's a pure geometry probe, not a real hit. Reusing `nestContact`
       * here would have played `KILL_SFX` every tick the hero merely stands
       * near a dormant world-1-sublevel-B statue. */
      const statueTriggerProbe = (box) => attackHero(
        { x: box.x, y: box.y, w: box.w, h: box.h, strength: box.hp },
        { x: player.x, y: player.y, state: player.stateIndex }, health,
        { invuln: fx.invuln > 0, muteHurt: true }).strengthOut;   // CS:0x7D60 NOPs 0x071D
      /* CS:0xC041, via objects.js's dropCarriedItem — steal-and-carry's own
       * periodic and death-time drops both land here, for BOTH entity
       * systems (moved above the System-B loop, which now also needs it —
       * see CS:0xEE61/EEB1/F054/F059, entity.js's own stepCarriedItemB and
       * the DYING branch). Re-ranks the object array on a successful drop,
       * same reason as the treasure-burst loot settle below: allocObject
       * reuses a dead slot in place, but this port's own draw order is a
       * one-time sort at load, not a per-frame partition like the
       * original's export 32.
       *
       * Hoisted above the popup tick below, which needs it. */
      const dropCarriedIntoWorld = (id, x, y) => {
        const dropped = dropCarriedItem(level.drawObjects, id, x, y);
        if (dropped) {
          level.drawObjects = insertSpawned(
            level.drawObjects.filter((o) => o !== dropped), level.cats, dropped);
        }
      };

      /* ── THE SINGLE POPUP SLOT, AND WHO GETS IT ──────────────────────────
       *
       * Every "award an item on a kill" in the game contends for ONE slot
       * (DS:0x1a0). A loser is not queued and not lost: CS:0xBF6B lands it
       * immediately, right where it was awarded, instead of tossing it. So
       * WHICH channel wins a contended frame is observable — it decides
       * which reward arcs and which appears in place.
       *
       * The frame loop FUN_1000_006f fixes that priority by call order, and
       * this file now follows it exactly. Every entry below is a call site
       * inside 006f, read off the binary this session:
       *
       *     0x0209  CALL bf80   the TICK            <- here
       *     0x0223  CALL ad88   selector-2          (aefa)
       *     0x0285  CALL ed15   System B            (eda0, f068)
       *     0x028b  CALL df39   System A            (dfe7, e27d)
       *     0x0294  CALL b987   selector-1 PAT      (bba8)
       *     0x029a  CALL 7b68   the awakened statue (7ca2)
       *
       * ⚠️ The port previously ran this list almost exactly BACKWARDS —
       * statue first, tick last. Two consequences, both now fixed. The tick
       * frees the slot when an arc ends (CS:0xBFE9/0xC03B), so running it
       * last meant an award on the landing frame always saw a busy slot and
       * diverted, every single time. And PAT beat System A/B to the slot
       * when the original has PAT losing to both.
       *
       * The PAT walker is worth spelling out because it is the one channel
       * that can contend with ITSELF: CS:0xB977 is a bare 5-iteration loop
       * (`pop di / pop si / add si,0x1c / add di,0xc8 / dec [0x3a9] / jnz
       * b992`, RET at 0xB986) with NO tick call inside it, so when two
       * scripted groups finish on the same frame the first takes the slot
       * and the second diverts. pat-objects.js queues drops in slot-walk
       * order and the drain below replays that order, so both halves of
       * that behaviour survive the port.
       *
       * ── WHERE A REWARD BECOMES AN OBJECT ─────────────────────────────
       *
       * INLINE, at the award site — never deferred. `dropCarriedIntoWorld`
       * is handed to every popup.step/popup.spawn below because CS:0xC041
       * is reached by FALLING INTO it from three places that are all in the
       * middle of a frame: the arc's terminator (CS:0xBFE9/0xC03B), the
       * busy-slot divert (CS:0xBF6B) and the id-0x3D snap (CS:0xBF59). An
       * object created there exists for the REST of the frame, so later
       * channels — and entity.js's own steal probe, which is handed
       * `level.drawObjects` at CS:0xEE61 — can see it on the same tick.
       * An earlier revision queued these landings and drained them at the
       * bottom of the tick; that made a selector-2 divert invisible to the
       * System-B steal probe, which is a divergence, not a simplification. */
      if (objPass) popup.step(dropCarriedIntoWorld);            // CS:0x0209
      /* CS:0x16D1 -> loc_16F9: one-shot World 3B secret treasure-room hoard
       * when hero touches sprite 0x118 (type 110). */
      if (objPass && !chest118Triggered) {
        for (const o of level.drawObjects) {
          if (o.type === 110 && triggerChest118Hoard(
                o, { x: player.x, y: player.y }, health, chest118Triggered,
                dropCarriedIntoWorld, burst)) {
            chest118Triggered = true;
            break;
          }
        }
      }

      let statueResult = { popups: [], score: 0, drawn: [] };
      if (!gmLate && !rt) {
        statues.checkTrigger(camNow, level.map.planeA, levelInfo.world, health,
                              statueTriggerProbe, rng);
        statueResult = statues.step(
          camNow, { x: player.x, y: player.y }, fx.freeze,
          statueContact, statueScanGrid, tock);
        score.add(statueResult.score);
        lastStatueFx = statueResult.drawn;
      } else {
        lastStatueFx = [];
      }
      /* The statue's own kill award (CS:0xBF5F) is NOT drained here: its
       * walker is CS:0x029A, the LAST popup channel in the frame. The drain
       * lives at the bottom of this tick, past both entity systems. */

      /* CS:0x7F0D — the world-3 DS:0xce64 creature and its "spit". Neither
       * module needs injected callbacks (see ce64.js's own header for why it
       * calls combat.js directly, unlike nest.js/statue.js), so this just
       * hands them the real objects. */
      if (!gmLate) {
        const ce64Opts = { invuln: fx.invuln > 0, difficulty, debris, score,
                            sfx: (id) => audio.play(id) };
        lastCe64Fx = ce64Creatures.step(
          camNow, { x: player.x, y: player.y, state: player.stateIndex }, fx.freeze,
          health, grid, decodeTag, ce64Spits, ce64Opts).drawn;
        lastSpitFx = ce64Spits.step(
          camNow, { x: player.x, y: player.y, state: player.stateIndex }, fx.freeze,
          health, grid, decodeTag, ce64Opts).drawn;
      } else {
        lastCe64Fx = []; lastSpitFx = [];
      }

      /* CS:0x0239 `call 0x3cc7` — ACT6's smoke puffs advance a frame and
       * draw (game/kill-smoke.js). The walker sits in the main loop between
       * the starburst step (CS:0x0212) and the player state machine
       * (CS:0x0254), so a puff draws UNDER the hero and under every entity,
       * which is where the draw loop below puts it. */
      /* CS:0x0236 `call 0x1280` — the pickup sparkles, one call before the
       * smoke and behind the same DS:0x34 gate (also CS:0x0A0B on death
       * ticks and CS:0x92A4 on the respawn tick, both before 0x3CC7 too). */
      if (!gm) lastSparkleFx = sparkles.step(camNow); else lastSparkleFx = [];
      if (!gm) lastKillSmokeFx = killSmoke.step(camNow); else lastKillSmokeFx = [];        // CS:0x0226 gate

      /* The selector-2 walker (below, `stepSelectorTwo`) runs inside
       * stepHeroFrame, before the player (CS:0x0223). On death ticks the
       * death driver calls it here instead (CS:0x09F8). */
      if (!fr) (turretWalkerRet ? clearSelectorTwo : stepSelectorTwo)();
      /* CS:0x0223 / CS:0xAED0-0xAF0F — drain selector2.js's own group-
       * elimination rewards into the SAME single-slot popup. FIRST of the
       * six channels (the walker is CS:0xAD88, earlier in the frame than
       * either entity system), so on a contended frame selector-2 is the
       * one that gets to arc. It used to be drained last, after System A/B
       * and PAT had already taken the slot. */
      for (const r of selectorTwo.rewards) {
        const id = r.itemType !== null ? r.itemType + 0xb : r.popupValue;
        popup.spawn(r.x, r.y, id, dropCarriedIntoWorld);
      }
      selectorTwo.rewards.length = 0;
      /* CS:0x0254 -> 0x61CA: the crouch drop's item (player.js `_drop`), the
       * next popup channel after selector 2 and before the nest (0x0282). */
      if (fr && fr.dropped) popup.spawn(fr.dropped.x, fr.dropped.y, fr.dropped.id, dropCarriedIntoWorld);
      /* CS:0x0282 -> 0x87EF -> 0x8A27: a nest's kill drops its reward through
       * the popup (CS:0xBF5F) and scores 2500 (CS:0x0C8B), game/nest.js. In
       * the original's order this channel sits between selector 2 (0x0223)
       * and System B (0x0285), after the popup tick; nests.step itself runs
       * earlier in this file, so its rewards are applied here. */
      for (const r of nests.rewards || []) {
        popup.spawn(r.x, r.y, r.id, dropCarriedIntoWorld);
        score.add(r.score);
      }
      if (nests.rewards) nests.rewards.length = 0;

      /* CS:0xB987 — the PGOD0x.PAT scripted objects (game/pat-objects.js).
       * Reuses the SAME `shots`/`lineHazards` pools every other emitter in
       * this file shares. CS:0xBCCF's own contact/damage is now wired too
       * (attackHero, then — if that missed — creatureScansGrid, the SAME
       * canonical shape frame.js's stepCreatureDamage and this file's own
       * ce64Creatures.step() call already use), so a PAT object can now be
       * killed by the hero's touch or by a weapon hit, and awards score on
       * death via pat-objects.js's own `scoreForKey`. */
      /* CS:0x0291 `call 0x8b56` (and CS:0x92D8 on the respawn tick) — the
       * falling drops, one call before the PAT walk, so a drop CS:0xBD38
       * seeds this tick first moves on the next. */
      if (!gmLate) {
        lastDropFx = fallingDrops.step(camNow, {
          tock36d, planeA: level.map.planeA, blocks,
          slotAWeapon: arsenal.slots[0] ? arsenal.slots[0].weapon : -1,
          hero: { x: player.x, y: player.y, state: player.stateIndex }, health,
          invuln: fx.invuln > 0, sfx: (id) => audio.play(id) });
      } else {
        lastDropFx = [];
      }
      if (!gmLate) {
        lastPatFx = patGroups.step(
          camNow, fx.freeze, shots, lineHazards,
          { x: player.x, y: player.y, state: player.stateIndex }, () => rng.next(), tock,
          targetGateOpen(health, arsenal) ? arsenal.targets : null,
          health, grid, decodeTag,
          { invuln: fx.invuln > 0, difficulty, rng: () => rng.next(), debris, score,
            sfx: (id) => audio.play(id), tock36d, drops: fallingDrops });
      } else {
        lastPatFx = [];
      }

      if (!gmLate) {
        /* CS:0xFF93 -> 0xAC59, then the damage-grid scan, contact winning —
         * run PER MEMBER inside each system's own pass, as DOS does: System B
         * at CS:0xEDF4 (after the steal, CS:0xEDDA), System A at CS:0xE0AA
         * (after its pipeline, before its carried item and the slot's
         * election CS:0xEB37, which must see a member killed this tick as
         * dead). Both flow through the SAME shared routine (CS:0xff93/0xac59
         * are proven common to both systems). */
        const damageCtx = {
          grid, cam: { x: cam.snapX, y: cam.snapY },
          hero: { x: player.x, y: player.y, state: player.stateIndex },
          health, decodeTag, difficulty, arsenal,
          /* CS:0xAC4C — a weapon hit that damages a creature WITHOUT killing it
           * drops a stationary debris spark inside its own hitbox. */
          rng: () => rng.next(), debris,
          /* DS:0x172 — CS:0xACCC's `jnz` skips only the health subtraction, so
           * while this is set the hero takes no damage AND STILL KILLS what he
           * touches. Both the shield potion and spawn protection feed it. */
          invuln: fx.invuln > 0 ? 1 : 0,
          sfx: (id) => audio.play(id),
          systemA: new Set(enemiesA),        // the DS:0x35E bracket, CS:0xE0A5
          score,                              // CS:0xEFE7, the kill award
        };
        runSpawns();
        /* THE HUNT. CS:0xf11f/0xf1e5 run the pathfinder only from the two walk
         * modes, only on a tile crossing, and only when standing on ground —
         * so the verdict is sticky for a whole tile and an airborne or falling
         * enemy never searches. Applying a verdict outside that gate re-seeds
         * the hop cursor every frame and freezes the entity in mid-air. */
        for (const e of enemies) {
          if (e.spawnTick) { e.spawnTick = false; continue; }
          let verdict = VERDICT_NONE;
          const walking = e.mode === MODE.WALK_L || e.mode === MODE.WALK_R;
          if (fx.freeze === 0 && e.alive && walking && (e.x & 0x1c) === 0
              && groundBelow(level.map.planeB, e.x, e.y)) {
            const res = runSearch(e, {
              planeB: level.map.planeB,
              camX: cam.snapX, camY: cam.snapY,
              heroX: player.x, heroY: player.y,
              desc: e.desc,
              rnd: () => rng.next(),  // the single randomness input, CS:0x3836 (drawn after the cull)
              world: level.world,     // strategy 3's per-world waypoint list
              markers: markerList.entries,       // DS:0xb5dc
              markersOverride: markerList.override,   // DS:0x399
            });
            verdict = res.verdict;
            e.lastVerdict = verdict;   // ?debug
            e.lastSearch = res;        // ?debug
          }
          /* CS:0xE659, called BEFORE the mode dispatch for System B (see
           * entity.js's fireB header) — the muzzle/hazard it returns is routed
           * exactly like System A's own stage 6, below. */
          const muzzleB = e.tick(level.map.planeB, verdict, e.desc, fx.freeze > 0);
          playFlash(e);                                    // CS:0xFF53

          if (muzzleB && muzzleB.hazard) {
            firedHazardsByB++;
            if (muzzleB.attackBits === 1) {
              lineHazards.spawnJittered(muzzleB.x, muzzleB.y, player.x, player.y,
                                         muzzleB.n, () => rng.next());
            } else {
              lineHazards.spawnAtHero(muzzleB.x, muzzleB.y, player.x, player.y, muzzleB.n);
            }
          } else if (muzzleB) {
            firedByB++;
            shots.fire(muzzleB.x, muzzleB.y, muzzleB.dir, { x: cam.snapX, y: cam.snapY });
          }
          /* Steal-and-carry, System B — CS:0xEF01/0xEE06-0xEEB1. Unlike System
           * A, this runs for every ALIVE entity every tick regardless of its
           * own current mode/strategy (entity.js's own file header, point 1) —
           * the gate is the global `stealGate`, not this entity's strategy.
           *
           * ORDERING (load-bearing, invisible from either function alone):
           * this runs AFTER e.tick() above, which already ran the mode
           * dispatch (walk/fall/hop) — matching the original, where CS:0xEDDA
           * sits between the mode handler (CS:0xEDD3) and the contact test
           * (CS:0xEDF4), so a steal attempt sees the entity's POST-MOVE
           * position for this tick. stepCreatureDamage (contact) runs right
           * after it, per entity, so the steal also sees PRE-CONTACT state —
           * an entity that is about to take damage this tick still steals
           * normally. */
          if (e.alive && !e.justAlive) {                   // CS:0xEDF4: skip on materialise completion tick
            stealAttemptB(e, markerList.entries, e.desc, { x: cam.snapX, y: cam.snapY },
                           level.drawObjects);
            const carriedB = stepCarriedItemB(e, e.desc, level.world, () => rng.next());
            if (carriedB) dropCarriedIntoWorld(carriedB.id, carriedB.x, carriedB.y);
          }
          creaturesShot += stepCreatureDamage([e], damageCtx).killed;   // CS:0xEDF4
          if (e.deathDropId !== null) {
            popup.spawn(e.deathDropX, e.deathDropY, e.deathDropId, dropCarriedIntoWorld);
            e.deathDropId = null;
          }
        }
        runSpawnsA();
        /* System A's own pipeline, CS:0xe001 — all six stages, per entity.
         * camera/markers unlock strategies 1/2 (CS:0xe9da/0xe88c); grid unlocks
         * stage 3's attack/leap (CS:0xe487); the object array unlocks strategy
         * 2's own theft attempt (CS:0xE90E). All four are optional on tick()'s
         * own signature, so this call is the only thing that actually arms
         * them — see entity-a.js's header for what each one does. */
        /* CS:0xDF39 walks the ten runtime slots in order; each slot runs its
         * members (CS:0xDF93-0xDFAA), then the election CS:0xEB37
         * (CS:0xDFB9). A slot that materialises this tick does neither
         * (CS:0xDF37 `jmp 0xdf62`). */
        const stepA = (e, grp) => {
          const muzzle = e.tick(
            { x: player.x, y: player.y }, e.desc,
            () => rng.next(), fx.freeze > 0,
            { x: cam.snapX, y: cam.snapY }, markerList.entries, grid, level.drawObjects, grp);
          if (e.alive && !e.justAlive) {                   // CS:0xE094 -> loc_E199
            const recA = CLASS_TABLES_A[level.world]?.[e.cls];
            if (recA) stepAnimation(e, recA.base);
          }
          playFlash(e);                                    // CS:0xE322
          if (muzzle && muzzle.hazard) {
            /* CS:0xE5E4 — attackBits 1 throws at a jittered point near the
             * hero; 2 or 3 throw at the hero's exact position, muzzle +0x10 X. */
            firedHazardsByA++;
            if (muzzle.attackBits === 1) {
              lineHazards.spawnJittered(muzzle.x, muzzle.y, player.x, player.y,
                                         muzzle.n, () => rng.next());
            } else {
              lineHazards.spawnAtHero(muzzle.x, muzzle.y, player.x, player.y, muzzle.n);
            }
          } else if (muzzle) {
            firedByA++;
            shots.fire(muzzle.x, muzzle.y, muzzle.dir, { x: cam.snapX, y: cam.snapY });
          }
          creaturesShot += stepCreatureDamage([e], damageCtx).killed;   // CS:0xE0AA
          /* CS:0xE0C1-E198 — the carried-icon ease + probabilistic periodic
           * drop, a separate call site from tick()'s own six-stage pipeline
           * (entity-a.js's file header explains why) — only for a genuinely
           * ALIVE entity, matching the original's own alive-branch placement. */
          if (e.alive) {
            const carried = stepCarriedItem(e, e.desc, () => rng.next());
            if (carried) dropCarriedIntoWorld(carried.id, carried.x, carried.y);
          }
          /* CS:0xE25C-E282 — the one-shot death-time drop, recorded by tick()'s
           * own DYING branch (once, on the frame===-1 tick) and drained here
           * via popup.js (CS:0xBF5F), NOT dropCarriedIntoWorld/C041 — the
           * original genuinely calls the two different routines from these two
           * different sites. `level.drawObjects` arms popup's own busy-slot
           * divert to C041, closing that module's previously-disclosed gap. */
          if (e.deathDropId !== null) {
            popup.spawn(e.deathDropX, e.deathDropY, e.deathDropId, dropCarriedIntoWorld);
            e.deathDropId = null;
          }
        };
        for (const g of groupsA.filter((q) => !q.released).sort((a, b) => a.k - b.k)) {
          if (g.justSpawned) {
            g.justSpawned = false;
            for (const e of g.members) e.spawnTick = false;
            continue;
          }
          g.members.forEach((e, i) => stepA(e,
            { rt: groupRtA, k: g.k, i, members: g.members, planeA: level.map.planeA }));
          groupRtA.elect(g.k, g.members, g.desc, () => rng.next());   // CS:0xDFB9
        }
        /* CS:0x028E — the materialise flash pool's walker (game/flash.js). */
        flashFx = flashPool.step({ x: cam.snapX, y: cam.snapY });
        /* CS:0x0288 -> 0x071D — the shopkeeper, between System B (0x0285)
         * and System A (0x028B). A reported contact gives the 5 back, pops
         * the main loop's return address and jumps into the mid-level shop
         * (CS:0x0801-0x081B): the rest of this tick never runs. */
        lastShopkeeperFx = null;
        if (shopkeeper.active) {
          const w = shopkeeper.step(tock, level.map.planeB, { x: cam.snapX, y: cam.snapY },
            (atk) => attackHero(atk, { x: player.x, y: player.y, state: player.stateIndex }, health,
                                { invuln: fx.invuln > 0, muteHurt: true }),
            (id) => audio.play(id));
          lastShopkeeperFx = w.drawn;
          if (w.shop) {
            if (!(fx.invuln > 0)) health.damage(-HEAL_BACK);        // CS:0x0801-0x0808
            openShop(level.world, { midLevel: true });
            return;
          }
        }
      } else {
        /* CS:0x02A5 `call [0x284]` — the guardian's driver in place of the
         * whole enemy suite, then CS:0x02AE `call 0xDA62`, its spit mover
         * (world 1). game/guardian.js. */
        const gOpts = { tock, cam: { x: cam.snapX, y: cam.snapY },
          hero: { x: player.x, y: player.y, state: player.stateIndex }, health, grid,
          decodeTag, difficulty, rng: () => rng.next(), debris,
          sfx: (id) => audio.play(id), invuln: fx.invuln > 0,
          planeB: level.map.planeB,
          /* Descriptor rows for graphics export 1's returned bp (guardian4.js). */
          spriteRows: (id) => (hero && hero.frames[id] ? hero.frames[id].h : null),
          /* The world-3 script's 0xFD (CS:0xD7E1-0xD7EC): the hero's tick has
           * already run, so he is drawn at the old y this tick. */
          lift: () => { camShake = 8; camNudgeY -= 8; player.y -= 16; },
          /* World 2: DS:0x36D, DS:0x32, the marker list, and CS:0xDBC6
           * (DS:0x1F0 = 6 steps, aimed at the jittered hero +8/+6). */
          tock36d, camScript, markers: markerList,
          zap: (x, y, tx, ty) => lineHazards.spawn(x, y, tx, ty, 6),
          die: (w4) => w4.die({ rng: () => rng.next(), starburst, burst,
            sfx: (id) => audio.play(id) }) };
        const g = guardian;
        guardianFx = g.drive(gOpts);
        if (g.dead) {
          /* CS:0xD923 (and each world's extras) runs inside the driver, so
           * this tick's world gates below still run. [0x34] = 0: the normal
           * enemy suite resumes next tick. game/guardian.js `die`. */
          /* World 4 already ran it mid-driver (CS:0xC758, gOpts.die). */
          const d = g.deathOut || g.die({ rng: () => rng.next(), starburst, burst,
            sfx: (id) => audio.play(id),
            popup: (p) => popup.spawn(p.x, p.y, p.id, dropCarriedIntoWorld) });
          guardian = null;
          if (g.world === 4) {                               // CS:0xC76C / 0xC772
            guardianEnding = g;
            events.actionCtx.timer = 0;                      // CS:0xC64C [0x11E] = [0x120] = 0
          }
          guardianScoreTicks = d.scoreTicks;                 // [0x3BE], the CS:0xD9CA gate
          difficulty += d.difficulty;                        // CS:0xD5F7 (world 3), unclamped
          if (d.corpse) guardianCorpse = g;                  // CS:0xD557 NOPed
        }
        guardianFx = guardianFx.concat(g.moveSpits(gOpts));
      }
      if (!gmLate) guardianFx = [];
      else flashFx = [];
      /* CS:0x02B1 `call 0xd557` — world 3's corpse gate, on both branches. */
      if (guardianCorpse) guardianFx = guardianFx.concat(guardianCorpse.stepCorpse({ x: cam.snapX, y: cam.snapY }));
      /* CS:0x02D5 `call 0xd9ca` — after a guardian's death, +500 points a tick
       * (CS:0xD9CB dl=5 -> CS:0x0C8B) for world*20 ticks, starting on the
       * death tick itself; at zero it patches itself back to RET and restores
       * the level music (CS:0xD9DE-0xD9F2, below). [PROVEN] live by a
       * forced world-1 death (forcedeath.py): DS:0x3BE 19 and +500 on the
       * death tick. */
      if (guardianScoreTicks > 0 && !rt) {
        score.add(500); guardianScoreTicks--;
        /* CS:0xD9D8-0xD9F2 — at zero: fade out, the world's music back
         * (export 12), started at the level volume (CS:0x0370). */
        if (guardianScoreTicks === 0) {
          audio.music('fadeOut');
          loadMusic(worldMusicContext(level.world));
          audio.music('start', levelMusicVolume(level.world));
        }
      }
      /* `UNKNOWN_f030_item_drop` — System-B's own per-GROUP elimination
       * reward. CS:0xED78-ED80 sums `[0x3c3]` (state===0, dead) + `[0x1f4]`
       * (state<0 and NOT -2/-3, i.e. DYING) and compares to the descriptor's
       * own entity count — a LIVE per-tick recount, not a latch, so this is
       * `.every(...)` here too rather than a monotonic flag.
       * ⚠️ Correction to an earlier revision of this block, caught by
       * advisor() review before this was declared done: `state <= 0` is
       * WRONG — EST.WAITING (-2) and EST.MATERIALISING (-3) both satisfy
       * `<= 0`, so a freshly-spawned group (every member still waiting to
       * materialise) would have satisfied this the SAME tick runSpawns()
       * populated `members`, firing the reward at spawn rather than at
       * elimination. The original's own ff20 dispatch explicitly routes -2
       * and -3 away from the dying tally, so only FREE (0) and DYING (-1)
       * may count — exactly EST.FREE/EST.DYING here.
       * One acknowledged, disclosed timing gap: on the ORIGINAL, an entity
       * killed by THIS tick's own contact test is still mid-pass through the
       * "alive" branch and does not reach ff20/f030 until the FOLLOWING
       * tick, so a same-tick kill cannot complete a group until one tick
       * later. This port's flat (not per-group) entity loop makes that
       * one-tick deferral awkward to reproduce exactly, so a kill via
       * stepCreatureDamage (run per entity, right after its own tick())
       * can complete a group on the SAME tick here — a disclosed,
       * at-most-one-frame-early popup, not a mechanism error. */
      for (const g of groupsB) {
        if (g.rewardGiven) continue;
        /* A DYING member counts only once its first dying tick has run
         * (CS:0xFF20 -> 0xF030, which caches DS:0x202/0x204 and bumps
         * DS:0x1F4). One killed THIS tick went through the alive path, so it
         * is not counted until the next tick. [PROVEN] against PJOYL2 1758/1759:
         * the reward spawns a tick later, at the LAST member's position. */
        if (!g.members.every((e) => e.state === EST.FREE
            || (e.state === EST.DYING && e.deathCacheSeq >= 0))) continue;
        g.rewardGiven = true;
        if (g.desc.rewardId >= 0) {
          /* CS:0xED84: the position is DS:0x202/0x204 — a shared scratch pair
           * the original overwrites every time ANY member's own CS:0xF034
           * one-shot gate fires, so the reward lands wherever the group's
           * OWN most-recently-cached member died, not simply the last one in
           * spawn order. See entity.js's own `groupRewardPosition` for the
           * same-tick-kill race this now guards against (an earlier revision
           * of this loop read the cache directly and dropped every
           * entityCount===1 group's reward at (null, null)). */
          const { x, y } = groupRewardPosition(g.members);
          popup.spawn(x, y, g.desc.rewardId, dropCarriedIntoWorld);
        }
      }
      /* CS:0xEDAA-0xEDB1 — RELEASE THE RUNTIME SLOT. Read fresh off the
       * binary this session, because the predicate is NOT the reward's:
       *
       *     ed78  mov cl,[0x3c3]      ; members that are fully FREE
       *     ed7c  add cl,[0x1f4]      ; + members still DYING
       *     ed80  cmp cl,[si] / jnz   ; == count  -> the REWARD above
       *     edaa  mov al,[0x3c3]      ; fully-FREE members ONLY, no dying
       *     edad  cmp al,[si]
       *     edaf  jl  edb6            ; fewer than count -> keep the slot
       *     edb1  mov word [bp+0],0   ; <- free it
       *
       * So the reward fires on (FREE|DYING) === count but the slot frees
       * only on FREE >= count: a group mid-death-animation has already paid
       * its reward and still holds its slot. Reusing the reward predicate
       * here would free the slot one death-fade early.
       *
       * The port had NO release at all, and main.js's own comment claimed
       * GroupSlots had "no fixed runtime-slot cap to recycle" — it has ten
       * (spawn.js RUNTIME_SLOTS). Levels 2A/3A/4A/4B activate 25-38 distinct
       * System-B groups, so the pool filled and every later activation was
       * consumed-and-lost. See tools/spawn-census.mjs for the per-level count.
       *
       * `[si]` is the DESCRIPTOR's own count, not the materialised member
       * total; they differ only if count > MAX_ENTITIES, which no shipped
       * descriptor does (measured counts are {1,2,3,4,5,10}). Comparing
       * against members.length would silently change the predicate if that
       * ever stopped being true, so the descriptor's count is what is used. */
      for (const g of groupsB) {
        if (g.released) continue;
        if (!groupSlotReleasable(g.members, g.desc.count, EST.FREE)) continue;
        g.released = true;
        g.slot.state = 0;                                 // CS:0xEDB1
      }
      /* `UNKNOWN_sysA_0x1f4_elimination_detector` — System-A's OWN, separate
       * group-elimination reward. Same dead-or-dying-vs-count shape as
       * System B's loop above (CS:0xDFC4), but with the bias arrangement
       * INVERTED: System B's entity caches its own position WITH an `+8`
       * bias already baked in at write time (CS:0xED84); System A's own
       * entity cache (entity-a.js's DYING branch) is RAW, and the `+8`
       * bias — on BOTH X and Y, not X alone — is applied HERE, at this
       * read site, matching CS:0xDFC8-DFD2 exactly (`ax=[0x202]+8`,
       * `bx=[0x204]+8`). Getting this backwards either drops the bias
       * entirely or double-applies System B's own +8-on-X convention to
       * System A's reward position. */
      for (const g of groupsA) {
        if (g.rewardGiven) continue;
        if (!g.members.every((e) => e.state === ESTA.FREE
            || (e.state === ESTA.DYING && e.deathCacheSeq >= 0))) continue;   // as System B above
        g.rewardGiven = true;
        if (g.desc.rewardId >= 0) {
          /* Same same-tick-kill race as groupsB above (see entity.js's own
           * `groupRewardPosition` header) — entity-a.js's own
           * `groupRewardPositionA` applies the identical fallback with
           * System A's own +8-on-both-axes read-site bias. */
          const { x, y } = groupRewardPositionA(g.members);
          popup.spawn(x, y, g.desc.rewardId, dropCarriedIntoWorld);
        }
      }
      /* CS:0xDFF1-0xDFF9 — System A's own slot release, structurally
       * identical to System B's above and read off the binary the same way:
       *
       *     dfc0  add cl,[0x1f4] / dfc4 cmp cl,[si] / jnz   ; reward
       *     dff1  mov cl,[0x3c3]      ; fully-FREE members ONLY
       *     dff5  cmp cl,[si]
       *     dff7  jl  dffe            ; keep the slot
       *     dff9  mov word [bp+0],0   ; <- free it
       *
       * ⚠️ This project's docs cite "CS:0xDFF5" for this free; that address
       * is the CMP. The store is at CS:0xDFF9. */
      for (const g of groupsA) {
        if (g.released) continue;
        if (!groupSlotReleasable(g.members, g.desc.count, ESTA.FREE)) continue;
        g.released = true;
        g.slot.state = 0;                                 // CS:0xDFF9
      }
      /* CS:0x0294 / CS:0xBB87-0xBBA8 — drain the selector-1 GROUP drops
       * queued by pat-objects.js when a whole scripted group has been
       * killed. The queued position is SCREEN-relative (the original caches
       * it that way at CS:0xBBC1 and adds the camera back at CS:0xBB8E),
       * plus the +8 on BOTH axes that CS:0xBB96/0xBB99 apply.
       *
       * This is what makes level 1A's class-2 flying monster hand over its
       * knife: its descriptor byte +7 is 0, and `dropCarriedItem`'s own
       * CS:0xC059 split turns an id below 0x0B into weapon type id + 0xC0 —
       * object type 192, weapon index 0, "knife". Picking it up increments
       * the weapon's `count`, and volleySize() = count - base + 1 takes the
       * hero from one thrown knife to two.
       *
       * `UNKNOWN_pat_drop_pop_arc` — CLOSED. CS:0xBBA8 calls CS:0xBF5F, the
       * SAME toss the System-A/B/selector-2/nest rewards use, so the drop
       * goes through popup.spawn() rather than straight into the object
       * array: it arcs up and lands ~11px higher (15px for a weapon), and
       * only then becomes an object. Routing it here also means the PAT
       * drop now shares the single-slot and busy-divert semantics with
       * every other reward, instead of being the one path that bypassed
       * them.
       *
       * ⚠️ Drained HERE, after both entity systems, because the walker runs
       * at CS:0x0294 — later than System B (0x0285) and System A (0x028b).
       * PAT LOSES the slot to both; it does not win it. See the priority
       * table at the popup tick above. */
      for (const d of patGroups.drops) {
        popup.spawn(d.x + camNow.x + 8, d.y + camNow.y + 8, d.id, dropCarriedIntoWorld);
      }
      patGroups.drops.length = 0;

      /* CS:0x029A / CS:0x7CA2 — the awakened statue's own kill award. LAST
       * of the six channels, so it is the one most likely to find the slot
       * busy and land in place. */
      for (const p of statueResult.popups) popup.spawn(p.x, p.y, p.id, dropCarriedIntoWorld);

      /* No landing drain here, deliberately: CS:0xC041 already ran INLINE
       * for every award above, which is what the original does. See the
       * popup tick's own header. `popup.landed` stays empty in this build —
       * it is the queue the invariant suite drives the class through when
       * no landing callback is supplied. Before any of this, System-A,
       * System-B, selector-2, nest and statue awards were drawn and then
       * discarded — `UNKNOWN_popup_reward_not_collectable`. */
      /* CS:0x02BA — enemy shots move and hit, AFTER every emitter that can
       * fire one this tick (the nest at 0x0282, the entities at 0x0285), so
       * unlike the hero's own shots (which step BEFORE the player emits) an
       * enemy shot CAN hit on the very tick it is fired. A second, separate
       * damage path from the hero's own (CS:0x4501, not the grid) — see
       * enemy-shots.js's header for the three ways it differs. */
      /* CS:0x4561 — an enemy shot that hits the hero drops a stationary
       * debris puff too, through the SAME shared array as the projectile
       * terrain-stop puff (game/debris.js). The `debris` parameter existed
       * and was documented in this module before this pass; the caller
       * never passed the instance, AND never passed a health adapter this
       * module's own signature needs (`{invulnerable, hurt}` — the `Health`
       * class this file otherwise uses exposes `.damage()`/`fx.invuln`, not
       * that shape). Neither half of CS:0x4501 had ever actually run: no
       * live enemy shot had reached `hitsHero()` in this environment before
       * now, so the mismatch was silent. */
      lastShotsFx = shots.step(
        { x: cam.snapX, y: cam.snapY },
        { x: player.x, y: player.y, state: player.stateIndex },
        level.map.planeB,
        { invulnerable: fx.invuln > 0, hurt: (n) => health.damage(n) },
        debris);
      /* CS:0x02BD — DS:0xd2be's own pool, right after the enemy shots and
       * before the health-bar chase (game/frame.js's FRAME_ORDER). Nothing
       * spawns into it yet (see the `lineHazards` declaration above), so this
       * call only ever drains an empty pool today — wiring the spawn side is
       * future work, not this pass. */
      lastLineHazardFx = lineHazards.step(
        { x: cam.snapX, y: cam.snapY },
        { x: player.x, y: player.y, state: player.stateIndex },
        level.map.planeB,
        { invulnerable: fx.invuln > 0, hurt: (n) => health.damage(n) },
        debris, tock);
      /* CS:0x02c6 — the bar chases the target one unit per frame, and the
       * death test reads the BAR, so a fatal hit leaves a rescue window. */
      /* CS:0x0186 `dec word [0x2fa]` floored at CS:0x018C, CS:0xA99B
       * `dec word [0x19c]` clearing DS:0x172 at zero, and the giant-jump word
       * on the same shape. One tick each, once per frame. */
      if (fx.freeze > 0 && !rt) fx.freeze--;
      /* CS:0xA99B-0xA9AA: when the countdown runs out, DS:0x172 := 0 and the
       * aura's loop stops (export 5, id 0x80). */
      if (fx.invuln > 0 && --fx.invuln === 0) {
        aura.reset(); lastAuraFx = [];
        audio.stop(INVULN_LOOP_STOP);
      }
      if (fx.giantJump > 0 && !rt) fx.giantJump--;
      health.chase();
      if (!rt) {
        const gem = checkScoreMilestones({ exitPending: progress.pending });   // CS:0x02D8 -> hud_draw_score -> loc_0CE5
        if (gem) {
          messages.post(gem.message, gem.priority);
          popup.spawn(player.x + 8, player.y - 4, gem.popupId, dropCarriedIntoWorld);
          audio.play(gem.sfx);
        }
      }
      /* CS:0x0e15-0x0e24 — one HURT_SFX per bar-descent-start, latched so a
       * multi-frame descent from one hit plays it once, matching tally.js's
       * own `sfxPending` consume-and-reset pattern. */
      if (health.hurtSounds > 0) { audio.play(HURT_SFX); health.hurtSounds = 0; }
      if (deathSeq) {
        const r = deathSeq.tick();
        lastDeathBurstFx = r.sprites;
        if (r.done) respawnOrGameOver();
      }
      /* The camera step is the player epilogue's too (CS:0x5EA4); while the
       * death burst plays (CS:0x09BB) it does not run. */
      if (!camWasScripted && !(fr && fr.heroDead && deathSeq)) cam.update(player.x, player.y, levelInfo);
      else if (camPending) { cam.x = camPending.x; cam.y = camPending.y; }
      /* CS:0xD7E7 `[0x270] -= 8` lands on the camera the update just computed,
       * which CS:0x02EA commits. */
      if (camNudgeY) { cam.y += camNudgeY; camNudgeY = 0; }
      /* CS:0x0310 -> 0x05BA — the shop potion's countdown, at the end of the
       * main loop's tick (neither the respawn tick nor the death driver
       * reaches it). */
      if (!rt && !(fr && fr.heroDead)) {
        shopkeeper.stepCountdown(level.world, {
          clearScripts: () => {                                     // CS:0x9026
            for (const q of patGroups.slots) { q.active = false; q.materialised = false; }   // [0xB6B8 + 0x1C*k + 4] = 0
            selectorTwo.slots.fill(null);                                                   // [0xAEC0 + 0x20*k + 6] = 0
          },
          spritesLoaded: shopSpritesIn,
          loadSprites: () => {                                      // CS:0x05D7-0x0608
            shopSpritesIn = true;
            if (hero) overlayGroupSprites(hero, level.world, 'shop').catch((e) => console.error('[shopkeeper] sprites', e));
          },
        });
      }
      /* CS:0x02F0 — `cmp byte [0x36a],0 / call 0x6553`. */
      if (progress.pending && !transitioning && !tallyScreen && !rt) startProgressTally();
      /* CS:0x0324 — teleport arrival runs at the end of the tick, after
       * enemies, shots, hazards, health.chase(), and cam.update(). */
      if (teleportArg !== null) {
        const dest = unpackTeleportDest(teleportArg);
        player.teleportTo(dest.x, dest.y);
        cam = cameraForSpawn(dest.x, dest.y, cam.lev3aLatch);
        familiar.place(dest, health.familiarEnergy);              // CS:0x0FFC
        forceActivation();                                       // CS:0x1015 -> 0x1196
        slotsA = new GroupSlots(); groupRtA = new GroupRuntimesA();
        groupsA = [];
        enemiesA = [];
        respawnTick = true;
        $('event').textContent = `${zoneHit ? 'teleport zone' : 'teleport stone'} -> (${dest.x}, ${dest.y})`;
      }
      if (rt) for (const f of afterRespawnTick.splice(0)) f();   // CS:0x08FB / 0x0696, after 0x921B
    },
    () => {
      /* uiState === 'quitting' — see the `quitFade` declaration above.
       * Restoring the snapshot every frame (rather than drawing it once)
       * is what keeps this state's own render independent of the world's
       * per-tick pipeline, which `paused`-style is NOT running here (ticks
       * are already gated off by `uiState !== 'game'` in the tick callback
       * above). Driven off wall-clock time, not a frame/tick count, so it
       * is not subject to the display's own refresh rate. */
      if (uiState === 'quitting' && quitFade) {
        renderer.buf.set(quitFade.snapshot);
        const elapsed = performance.now() - quitFade.start;
        const fadeT = Math.max(0, 1 - elapsed / QUIT_FADE_MS);
        const menuGlyphs = hero && hero.menuGlyphs;
        drawCentered(renderer, menuGlyphs, 'QUIT GAME', 92, MENU_ADVANCE);
        renderer.present(quitFade.palette, fadeT);
        if (elapsed >= QUIT_FADE_MS) { uiState = 'menu'; quitFade = null; enterTitleLoopMusic(); }   // CS:0x09B8
        return;
      }
      /* uiState === 'game-over-fade' — CS:0x095D's own 150-iteration fade,
       * see `gameOverFade`'s own header above. Same snapshot-and-ramp shape
       * as `quitFade` just above (frozen last frame, fading to black), then
       * hands off to whichever screen the death/game-over block already
       * decided on (`gameOverFade.next`). */
      if (uiState === 'game-over-fade' && gameOverFade) {
        renderer.buf.set(gameOverFade.snapshot);
        const elapsed = performance.now() - gameOverFade.start;
        const fadeT = Math.min(1, Math.max(0, 1 - elapsed / GAME_OVER_FADE_MS));   // start may lie ahead (the jingle's wait)
        const menuGlyphs = hero && hero.menuGlyphs;
        drawCentered(renderer, menuGlyphs, 'GAME OVER', 92, MENU_ADVANCE);
        renderer.present(gameOverFade.palette, fadeT);
        if (elapsed >= GAME_OVER_FADE_MS) {
          /* CS:0x0978-0x0982: the title's music (context 4) under the name
           * entry and the table. */
          loadMusic(MUSIC_CONTEXT.TITLE);
          audio.music('start', TITLE_MUSIC_VOLUME);
          if (gameOverFade.next === 'name-entry') { uiState = 'name-entry'; nameEntry = new NameEntry(); }
          else { uiState = 'hiscore-table'; hiscoreTable = new HiscoreTable(hiscoreEntries); }
          gameOverFade = null;
        }
        return;
      }
      /* uiState !== 'game': draw the title screen instead of the world.
       * `hero.frames[169]` is the 208x46 GODS title logo — descriptor #169
       * in the "always" atlas group (PALWAYS1+2+3+PGODFONT), loaded by
       * loadSprites() for every world, so it, `hero.glyphs` (PSMLFNT) and
       * `hero.menuGlyphs` (PGODFONT — the menu's OWN font, see title-menu.js's
       * MENU_ADVANCE citation) are already available here with no extra
       * fetch — see loadSprites()'s own header for the #169 anchor. */
      if (uiState === 'intro') {
        if (introAssets) {
          intro.draw(renderer, introAssets);
          renderer.present(intro.palette(introAssets), intro.fadeT());
        }
        return;
      }
      if (uiState === 'payoff') {
        if (payoffScreen && payoffImage && introAssets) {
          payoffScreen.draw(renderer, payoffImage, introAssets.storyGlyphs);
          renderer.present(payoffImage.palette, payoffScreen.fadeT);   // export 9 from DS:0xDCE
        }
        return;
      }
      if (uiState !== 'game') {
        const glyphs = hero && hero.glyphs, menuGlyphs = hero && hero.menuGlyphs, logo = hero && hero.frames[169];
        const arrowLeft = hero && hero.frames[MENU_ARROW_LEFT_DESC], arrowRight = hero && hero.frames[MENU_ARROW_RIGHT_DESC];
        if (uiState === 'menu') titleMenu.draw(renderer, glyphs, menuGlyphs, arrowLeft, arrowRight, logo, titleBackground);
        else if (uiState === 'password') {
          passwordEntry.draw(renderer, glyphs, menuGlyphs, hero && hero.gridEraseIcon,
            hero && hero.gridConfirmIcon, titleBackground, passwordSlots,
            hero && hero.cursorFrames, clock.tick);
        }
        else if (uiState === 'name-entry') {
          nameEntry.draw(renderer, menuGlyphs, hero && hero.gridEraseIcon,
            hero && hero.gridConfirmIcon, titleBackground, hero && hero.cursorFrames, clock.tick);
        }
        else if (uiState === 'hiscore-table' && hiscoreTable) {
          hiscoreTable.draw(renderer, glyphs, menuGlyphs, titleBackground, passwordSlots);
        }
        else if (uiState === 'shop' && shopScreen) shopScreen.draw(renderer, glyphs);
        /* QUIT's stand-in — see Renderer.presentDosExit()'s own header. The
         * cursor blinks at a plain 2Hz (500ms on/off), matching a real DOS
         * prompt's own blink rate closely enough for this port's purposes —
         * not itself a byte-cited timing, since there's nothing in GAME.EXE
         * to cite: the blink is COMMAND.COM's/the BIOS's own, not the game's. */
        if (uiState === 'exit') renderer.presentDosExit(Math.floor(performance.now() / 500) % 2 === 0);
        /* PBACKSCR's OWN palette, not level.palette — like PSTATUS/PSTAT3
         * (status-panel.js's own PALETTE note), nothing in GAME.EXE installs
         * a fresh DAC for this screen; whatever palette is already active
         * colours it, and at this exact moment in the original that IS
         * PBACKSCR's own (no level has loaded yet to overwrite it). */
        else renderer.present(titleBackground ? titleBackground.palette : level.palette);
        return;
      }
      const camX = cam.snapX, camY = cam.snapY;
      renderer.clear(0);
      /* Graphics export 0 (VGA:0x10EE). With DS:0x32 > 2 it blits the
       * snapshot at ADBA:0 instead of rendering tiles. The snapshot is its
       * own: on the frame the scripted camera has just arrived (mode 2) it
       * renders the tiles and then falls into export 18 (VGA:0x115F `jmp
       * 0x10AD`), which saves them and sets mode 4 — the 2 -> 4 jump
       * [PROVEN] live in the world-4 fight (w4live.json, t 95 -> 96). The
       * port's camera has already moved that frame to 3, so the first frame
       * with mode > 2 renders and snapshots. Any scripted camera (worlds 2
       * and 4) freezes the background this way. */
      const frozenBg = camScript.mode > 2 && bgSnap;
      if (frozenBg) renderer.buf.set(bgSnap);
      else renderer.drawTilemap(level.map, level.tiles, camX, camY);
      /* Selectors 7-10 — the line-barrier system's own footprint (game/
       * line-barriers.js), drawn in the same pass/order as the tilemap
       * itself since it fills gaps IN that tilemap (plane A never carries
       * these tiles; this system draws over plane A's own "empty" cells). */
      if (!frozenBg) {
        renderer.drawBarrierSprites(lineBarriers.sprites(), level.tiles, camX, camY);
        if (camScript.mode > 2) bgSnap = renderer.buf.slice();
      }
      /* World 4's rise (game/guardian4.js hook): export 19 saves the clean
       * background, the body parts go on top, and on the last rise tick
       * export 18 snapshots the lot. After the death, export 20 pastes the
       * clean save back every tick. The original moves a 104 x 112 block
       * (VGA:0x0D9D / 0x0DD8: 13 bytes x 112 rows at back-buffer 0x9A4, i.e.
       * screen x 32-135, y 56-167 with the camera at (0xB60, 0x78)); every
       * opaque pixel the rise draws lies inside it (checked against the
       * atlas; the death erased the body completely live), and outside it
       * the save equals the snapshot, so the whole clean frame is the same
       * picture. */
      if (w4Freeze) w4Clean = renderer.buf.slice();
      if (w4Restore && w4Clean) renderer.buf.set(w4Clean);
      for (const d of guardianBg) {
        const bf = hero && hero.frames[d.sprite];
        if (bf) renderer.blitSprite(bf, d.x, d.y);
      }
      if (w4Freeze === 'snap') bgSnap = renderer.buf.slice();
      w4Freeze = null;
      /* CS:0x4222-0x4256: active teleport / level-exit portals (first 10
       * slots of DS:0x8F68), drawn with per-world sprite DS:0xE626. */
      if (events && events.actionCtx && events.actionCtx.zones) {
        const portalId = portalSpriteForWorld(level.world);
        const pf = hero && hero.frames[portalId];
        if (pf) {
          const zList = events.actionCtx.zones;
          const zLim = Math.min(10, zList.length);
          for (let zi = 0; zi < zLim; zi++) {
            const z = zList[zi];
            if (z && z.kind >= 0) renderer.blitSprite(pf, z.x - camX, z.y - camY);
          }
        }
      }
      /* OBJECTS, with real sprites: `170 + type`, or `302 + (type - 0xC0)` for
       * a weapon pickup. Drawn at (x, y) top-left, in the original's draw
       * order (cat-3/cat-5 behind, ordinary next, weapons on top — graphics
       * export 32). Dead slots are removed by a SIGN test at load, matching
       * CS:0x9000 `cmp word [si+0x4],0 / jns`. The retracting spike hazard
       * (game/spikes.js) is included INLINE via `buildDrawSequence` — see
       * game/objects.js for why it is not a separate pass in the original. */
      const isSpikeType = (t) => t === SPIKE_TYPE || t === SPIKE117_TYPE || t === SPIKE130_TYPE;
      const drawSeq = buildDrawSequence(level.drawObjects, isSpikeType, new Set(lastSpikeFx));
      for (const { obj: o, spike } of drawSeq) {
        if (spike) {
          const draw = (o.type === SPIKE130_TYPE)
            ? [spike130Sprite(o, spikeClock)]
            : (() => { const s = spikeSprites(o, spikeClock); return [s.base, s.overlay]; })();
          for (const d of draw) {
            const sx = d.x - camX, sy = d.y - camY;
            if (sx < -64 || sy < -64 || sx > SCREEN_W || sy > SCREEN_H) continue;
            let sf = hero && hero.frames[d.sprite];
            /* game/spikes.js: the base sprite's bottom edge is pinned at
             * objY+32 — draws `rows` rows starting `srcRowOffset` rows into
             * the frame, not the whole thing, or the composite gets a
             * duplicate crown and/or sinks into the floor tile below the
             * pit as pingpong changes — live-verified against a DOSBox
             * screenshot of this exact scene, at multiple pingpong phases. */
            if (sf && d.rows != null && d.rows < sf.h) {
              sf = { w: sf.w, h: d.rows, pixels: sf.pixels.subarray(d.srcRowOffset * sf.w) };
            }
            if (sf) renderer.blitSprite(sf, sx, sy);
            else renderer.strokeRect(sx - 2, sy - 2, 5, 5, 14);
          }
          continue;
        }
        const sx = o.x - camX, sy = o.y - camY;
        if (sx < -64 || sy < -64 || sx > SCREEN_W || sy > SCREEN_H) continue;
        /* CS:0x19BA — category 5 dispatches on the sprite id, and five
         * handlers draw a second sprite or swap the base (game/objects.js). */
        if (level.cats[o.type] === 5) {
          for (const d of category5Draws(spriteForType(o.type), sx, sy, objectAnimClock)) {
            const cf = hero && hero.frames[d.sprite];
            if (cf) renderer.blitSprite(cf, d.x, d.y);
          }
          continue;
        }
        /* CS:0x1D0E-0x1D86 — while a delayed special-lever toggle is
         * animating on THIS object, its sprite comes from the per-world
         * table (game/levers.js), not the ordinary `170+type` formula. */
        const leverSprite = leverToggle.spriteFor(o, level.world);
        /* CS:0x1669 — the ordinary category<3 draw dispatches on the STAMPED
         * SPRITE ID, and sprite 224 (type 54, the rotating crystal) picks a
         * frame from DS:0x3a0 instead of drawing its base sprite. See
         * game/objects.js. The lever override still wins: CS:0x1D0E's own
         * animation is a different, per-object path and must be tested
         * first, so `animatedObjectSprite` goes INSIDE the `??` fallback,
         * never wrapped around the finished `oid`. */
        const baseOid = spriteForType(o.type);
        const oid = leverSprite
          ?? animatedObjectSprite(baseOid, objectAnimClock);
        const oyOff = leverSprite ? 0 : animatedObjectYOffset(baseOid);
        const of_ = hero && hero.frames[oid];
        if (of_ && !isUnstamped(o.type)) {
          renderer.blitSprite(of_, sx, sy + oyOff);
        } else {
          /* Only reachable for a type in 132..191, which the stamp loop never
           * covers — zero such objects ship. Marked, never guessed. */
          unstamped++;
          renderer.strokeRect(sx - 2, sy - 2, 5, 5, 14);
        }
      }

      /* Breaking blocks. CS:0x7533 draws sprite `frame + [0x158]`, and
       * DS:0x158 is never written — so the sprite IS the frame, 0..3. */
      for (const b of lastBlockFx) {
        const bx = b.x - camX, by = b.y - camY;
        if (bx < -32 || by < -32 || bx > SCREEN_W || by > SCREEN_H) continue;
        const bf = hero && hero.frames[b.sprite];
        if (bf) renderer.blitSprite(bf, bx, by);
        else renderer.strokeRect(bx, by, 32, 16, 12);
      }

      /* Starburst particles. CS:0xA563 draws them with sprite 77 + phase,
       * a three-frame cycle the whole array shares. They are already in
       * screen space — the updater converted and culled them. */
      for (const pt of (lastBurstFx ? lastBurstFx.drawn : [])) {
        const sf = hero && hero.frames[pt.sprite];
        if (sf) renderer.blitSprite(sf, pt.x, pt.y);
        else renderer.strokeRect(pt.x - 1, pt.y - 1, 3, 3, 15);
      }

      /* Items still in flight out of an opened chest. CS:0x1356 draws them
       * with the SAME `170 + type` rule as a placed object — they are ordinary
       * treasure that happens to be moving, which is exactly why they can
       * settle into the object array and be collected. */
      for (const r of burst.records) {
        if (r.type < 0) continue;
        const sx = r.x - camX, sy = r.y - camY;
        if (sx < -64 || sy < -64 || sx > SCREEN_W || sy > SCREEN_H) continue;
        const bf = hero && hero.frames[spriteForType(r.type)];
        if (bf) renderer.blitSprite(bf, sx, sy);
      }

      /* ACT6'S SMOKE — CS:0x3CC7, sprites 108-114, the puff left where a
       * lever-neutralised hazard used to be (game/kill-smoke.js). Already in
       * screen space: the walker subtracts the scroll itself, every tick, so
       * a puff stays put in the world while the camera moves. Drawn here
       * because its walker runs at CS:0x0239 — before the player state
       * machine at CS:0x0254 and before the entities at CS:0x0285, so a puff
       * is under both. */
      /* PICKUP SPARKLES — CS:0x1280, sprites 86 down to 80 through export 2,
       * drawn at CS:0x0236, one call before the smoke below. */
      for (const d of lastSparkleFx) {
        const sf = hero && hero.frames[d.sprite];
        if (sf) renderer.blitSprite(sf, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 16, 16, 14); }
      }
      if (lastTriggerSparkFx) {
        const tf = hero && hero.frames[lastTriggerSparkFx.sprite];
        if (tf) renderer.blitSprite(tf, lastTriggerSparkFx.x, lastTriggerSparkFx.y);
      }
      for (const d of lastKillSmokeFx) {
        const kf = hero && hero.frames[d.sprite];
        if (kf) renderer.blitSprite(kf, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 32, 32, 14); }
      }

      /* ENEMIES — sprite = class_base + MODE_ANIM[mode] + frame (CS:0xf0ae).
       * Drawn before the hero, matching the original's draw order. */
      for (const e of enemies) {
        if (e.state === 0 || e.state === -2 || e.state === -3) continue;   // free / waiting / materialising
        const sx = e.x - camX, sy = e.y - camY;
        if (sx < -64 || sy < -64 || sx > SCREEN_W || sy > SCREEN_H) continue;
        if (isDying(e)) {
          /* ⚠️⚠️ CORRECTION, a later session — entity.js's own header traces
           * CS:0xF02A/0xF030 to the byte: the kill tick itself (frame still
           * -1, before tick()'s own DYING branch has run) draws via the
           * ORDINARY formula below with frame=-1; every later tick draws
           * DEATH_SPRITE_BASE + frame (0..6) through the SAME blitter, not
           * the class-table lookup. Both share this one draw call. */
          dying++;
          if (e.frame < 0) {
            const eid = spriteForEntity(level.world, e.cls, e.mode, e.frame,
                                        MODE_TABLE.map((m) => m.animBase));
            const ef = eid !== null && hero && hero.frames[eid];
            if (ef && eid >= CREATURE_DESCRIPTOR_BASE) renderer.blitSprite(ef, sx, sy);
            else { outOfRange++; renderer.strokeRect(sx, sy, 24, 24, 12); }
          } else if (e.frame < DEATH_FRAMES) {
            const df = hero && hero.frames[DEATH_SPRITE_BASE + e.frame];
            if (df) renderer.blitSprite(df, sx, sy);
            else { outOfRange++; renderer.strokeRect(sx, sy, 24, 24, 12); }
          }
          continue;
        }
        const eid = spriteForEntity(level.world, e.cls, e.mode, e.frame,
                                    MODE_TABLE.map((m) => m.animBase));
        const ef = eid !== null && hero && hero.frames[eid];
        if (ef && eid >= CREATURE_DESCRIPTOR_BASE) renderer.blitSprite(ef, sx, sy);
        else { outOfRange++; renderer.strokeRect(sx, sy, 24, 24, 12); }
      }

      /* CS:0x0288 -> 0x07BB — the shopkeeper, drawn between System B
       * (0x0285) and System A (0x028B) through the same CS:0x3569. */
      if (lastShopkeeperFx) {
        const f = hero && hero.frames[lastShopkeeperFx.sprite];
        if (f) renderer.blitSprite(f, lastShopkeeperFx.x, lastShopkeeperFx.y);
      }

      /* SYSTEM-A ENEMIES — sprite = CS:0xe199, class base + frame (+ a
       * world-dependent facing offset). Drawn in the same pass as System B's,
       * since the original's shared draw call (CS:0x3569) doesn't
       * distinguish the two either. */
      for (const e of enemiesA) {
        if (e.state === ESTA.FREE || e.state === ESTA.WAITING) continue;   // free / not yet visible
        const sx = e.x - camX, sy = e.y - camY;
        if (sx < -64 || sy < -64 || sx > SCREEN_W || sy > SCREEN_H) continue;
        if (isDyingA(e)) {
          /* CS:0xE0B2/E241/E247 — the kill tick (frame still -1) draws via
           * the ordinary formula below; every later tick draws
           * DEATH_SPRITE_BASE_A + frame (0..16) through the SAME blitter.
           * Mirrors System B's own DYING render above exactly, with A's own
           * constants (see entity-a.js's DEATH_FRAMES_A header). */
          dying++;
          if (e.frame < 0) {
            const eid = spriteForEntityA(level.world, e.cls, e, CLASS_TABLES_A);
            const ef = eid !== null && hero && hero.frames[eid];
            if (ef) renderer.blitSprite(ef, sx, sy);
            else { outOfRange++; renderer.strokeRect(sx, sy, 24, 24, 11); }
          } else if (e.frame < DEATH_FRAMES_A) {
            const df = hero && hero.frames[DEATH_SPRITE_BASE_A + e.frame];
            if (df) renderer.blitSprite(df, sx, sy);
            else { outOfRange++; renderer.strokeRect(sx, sy, 24, 24, 11); }
          }
          continue;
        }
        const eid = spriteForEntityA(level.world, e.cls, e, CLASS_TABLES_A);
        const ef = eid !== null && hero && hero.frames[eid];
        if (ef) renderer.blitSprite(ef, sx, sy);
        else { outOfRange++; renderer.strokeRect(sx, sy, 24, 24, 11); }
      }

      /* THE WORLD-2 NEST CREATURE — CS:0x8611/0x8688, already in screen
       * space (nest.js computes x-camX/y-camY itself). Sprites 512-520
       * (the creature), 285 (the object it stands on), 108-114 (death). */
      for (const d of lastNestFx) {
        const nf = hero && hero.frames[d.sprite];
        if (nf) renderer.blitSprite(nf, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 16, 16, 10); }
      }

      /* THE NEST'S BROOD CHILDREN — CS:0x894E, sprites off SS:0x360A (a
       * placeholder table — see nest.js's own UNKNOWN_brood_sprite_table)
       * plus the 0x6c(108)-base death burst every creature in this game
       * shares. */
      for (const d of lastCf40Fx) {                     // game/cf40.js, CS:0x3569
        const cf = hero && hero.frames[d.sprite];
        if (cf) renderer.blitSprite(cf, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 24, 24, 13); }
      }
      for (const d of lastBroodFx) {
        const bf = hero && hero.frames[d.sprite];
        if (bf) renderer.blitSprite(bf, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 16, 12, 13); }
      }

      /* THE GROUP-ELIMINATION REWARD POPUP — CS:0xBF5F/0xBF80, one shared
       * single slot fed by both System-B's own +0x10 reward and selector2.js's
       * own group-clear reward (see game/popup.js's header). `spriteId` is
       * null for the undecoded plain-numeric-id branch — this port draws
       * nothing for that case rather than guess a digit rendering. */
      {
        const pid = popup.spriteId;
        if (pid !== null) {
          const px = popup.x - camX, py = popup.y - camY;
          const pf = hero && hero.frames[pid];
          if (pf) renderer.blitSprite(pf, px, py);
          else { outOfRange++; renderer.strokeRect(px, py, 16, 16, 15); }
        }
      }

      /* THE WORLD-1 SUBLEVEL-B AWAKENED STATUE — CS:0x7B68/0x7C4B/0x7C7C,
       * sprites 450-455 (idle/moving) and 91-107 (death). */
      for (const d of lastStatueFx) {
        const sf = hero && hero.frames[d.sprite];
        if (sf) renderer.blitSprite(sf, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 32, 32, 14); }
      }

      /* THE WORLD-3 DS:0xce64 CREATURE — CS:0x7F5D, sprite table a
       * deliberate placeholder (see ce64.js's UNKNOWN_ce64_sprite_table) and
       * the 0x6c(108)-base death burst. */
      /* DS:0xAC90's materialise flashes (game/flash.js). */
      for (const d of flashFx) {
        const ff = hero && hero.frames[d.sprite];
        if (ff) renderer.blitSprite(ff, d.x, d.y);
      }
      /* CS:0x02B7 -> 0xC149 — the familiar, at DS:0x308/0x30A with sprite
       * DS:0x30C (game/familiar.js). */
      if (familiar.draw) {
        const ff = hero && hero.frames[familiar.draw.sprite];
        if (ff) renderer.blitSprite(ff, familiar.draw.x, familiar.draw.y);
      }
      /* Selector 11's guardian and its spits (game/guardian.js). */
      for (const d of guardianFx) {
        const gf = hero && hero.frames[d.sprite];
        if (gf) renderer.blitSprite(gf, d.x, d.y, d.clipBottom);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 32, 32, 13); }
      }

      for (const d of lastCe64Fx) {
        const cf = hero && hero.frames[d.sprite];
        if (cf) renderer.blitSprite(cf, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 32, 40, 15); }
      }

      /* THE CREATURE'S "SPIT" SUB-PROJECTILE — sprites 492 (windup),
       * 493-504 (flight) and 91-108 (death), all single-source this session,
       * see ce64.js's own provenance note. */
      for (const d of lastSpitFx) {
        const spf = hero && hero.frames[d.sprite];
        if (spf) renderer.blitSprite(spf, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 24, 24, 15); }
      }

      /* THE SELECTOR-2 STATIONARY TURRETS — CS:0xAD88, sprites off the
       * per-world class table's own spriteBase (worlds 1/2's ping-pong
       * table or world 4's hardcoded base) plus the shared 0x6c(108)-base
       * death burst. */
      for (const d of lastSelectorTwoFx) {
        const s2f = hero && hero.frames[d.sprite];
        if (s2f) renderer.blitSprite(s2f, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 24, 24, 15); }
      }

      /* PGOD0x.PAT SCRIPTED OBJECTS — CS:0xB987, sprite a fixed spriteBase
       * per class (UNKNOWN_pat_animation_frame — the per-tick walk-cycle
       * offset is not ported, see pat-objects.js's own header). */
      /* The class-3 drops — CS:0x8C17, sprite 543 through export 2, drawn
       * at CS:0x0291, before the PAT walk's own draws (CS:0x0294), so a drop
       * still inside its creature is drawn under it. */
      for (const d of lastDropFx) {
        const df = hero && hero.frames[d.sprite];
        if (df) renderer.blitSprite(df, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 8, 16, 15); }
      }
      for (const d of lastPatFx) {
        const pf = hero && hero.frames[d.sprite];
        if (pf) renderer.blitSprite(pf, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 32, 32, 15); }
      }

      /* ENEMY SHOTS — CS:0x1FE7/0x2039, the shared mechanism by which any
       * shooting enemy fires (the nest, and now System A's stage 6). */
      if (lastShotsFx) for (const d of lastShotsFx) {
        const sf = hero && hero.frames[d.sprite];
        if (sf) renderer.blitSprite(sf, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 8, 8, 9); }
      }

      /* THE LINE-HAZARD POOL — CS:0xdc37/0xdb4e, sprites 75/76. See
       * game/line-hazard.js; fed by both entity systems' attackBits!=0
       * divert (spawnJittered/spawnAtHero, below) and by selector2.js's own
       * handlers, so this loop is live whenever a hazard-throwing group is
       * on screen. */
      if (lastLineHazardFx) for (const d of lastLineHazardFx) {
        const lf = hero && hero.frames[d.sprite];
        if (lf) renderer.blitSprite(lf, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 8, 8, 11); }
      }

      /* DEBRIS — CS:0x1F73/0x356E, the stationary puff a shot leaves behind
       * when solid terrain stops it (CS:0xA816). Purely cosmetic: it cannot
       * hurt anything and cannot touch the map, so it draws through the
       * OTHER blitter (graphics export 2, not export 1) and is not stamped
       * into the damage grid. Sprite ids 58-68 — see game/debris.js. */
      for (const d of lastDebrisFx) {
        const df = hero && hero.frames[d.sprite];
        if (df) renderer.blitSprite(df, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 4, 4, 8); }
      }

      /* THE HERO'S OWN DEATH BURST — CS:0x0A3B-0x0AA2, game/death.js. Screen-
       * LOCKED (the original never re-subtracts the camera once seeded), so
       * these draw at their own stored (x,y) directly, unlike every other
       * sprite in this loop. */
      for (const b of lastDeathBurstFx) {
        const bf = hero && hero.frames[b.sprite];
        if (bf) renderer.blitSprite(bf, b.x, b.y);
        else { outOfRange++; renderer.strokeRect(b.x, b.y, 8, 8, 12); }
      }

      /* PROJECTILES. Drawn after the enemies and before the hero. CS:0x9CC9-
       * 0x9CE3: sprite = the weapon's own pinned descriptor (+0x0c, or +0x1e
       * when facing selects the second one) PLUS the weapon's shared current
       * animation frame (+0x04, stepped once per tick by CS:0x9d74 — see
       * stepMoverFrame in projectiles.js). This is what makes the knife (and
       * every other nonzero-frameCount weapon) visibly rotate as it flies. */
      for (const p of arsenal.live()) {
        const sx = p.x - camX, sy = p.y - camY;
        const pid = p.sprite !== undefined ? p.sprite : projectileSprite(p.weapon);
        const pf = hero && hero.frames[pid];
        /* CS:0x9D19-0x9D68 — Draw Style 2 (Spear) blits two adjacent sprites. */
        if (p.weapon.drawStyle === 2) {
          if (p.weapon.facing >= 0) {
            if (pf) renderer.blitSprite(pf, sx, sy + 2);
            else { outOfRange++; renderer.strokeRect(sx, sy + 2, 8, 8, 13); }
            const pf2 = hero && hero.frames[pid + 1];
            if (pf2) renderer.blitSprite(pf2, sx + 0x20, sy);
          } else {
            if (pf) renderer.blitSprite(pf, sx, sy);
            else { outOfRange++; renderer.strokeRect(sx, sy, 8, 8, 13); }
            const pf2 = hero && hero.frames[pid + 1];
            if (pf2) renderer.blitSprite(pf2, sx + 0x10, sy + 2);
          }
        } else {
          if (pf) renderer.blitSprite(pf, sx, sy);
          else { outOfRange++; renderer.strokeRect(sx, sy, 8, 8, 13); }
        }
      }
      /* THE TIME BOMB'S BLAST — game/bomb-blast.js: fragments (sprites
       * 77-79, export 2) and the smoke column (108-114, export 1), drawn by
       * the mover itself (CS:0xA3AF / 0xA3FE), in screen space. */
      for (const d of lastBlastFx) {
        const bf = hero && hero.frames[d.sprite];
        if (bf) renderer.blitSprite(bf, d.x, d.y);
        else { outOfRange++; renderer.strokeRect(d.x, d.y, 16, 16, 13); }
      }

      /* INVULNERABILITY AURA ORBS — CS:0xA97B, sprites 87..90 via export 2. */
      for (const a of lastAuraFx) {
        const af = hero && hero.frames[a.sprite];
        if (af) renderer.blitSprite(af, a.x, a.y);
        else { outOfRange++; renderer.strokeRect(a.x, a.y, 8, 8, 14); }
      }

      /* THE HERO. sprite = anim_base[state] + sign_extend(phase), then the
       * three hard remaps — ported verbatim from CS:0x5f77-0x5fa6.
       * ⚠️ `renderPhase`, not `phase`: walk+fire persists the raw counter in
       * DS:0x36b (CS:0x5D6B) and then renders through the DS:0xd950 recoil
       * table (CS:0x5D75). The two are different values in states 5 and 6. */
      const id = spriteFor(player.stateIndex, player.renderPhase);
      if (!deathSeq) {                                           // CS:0x01BD -> 0x09BB: skip hero under death burst
        const frame = hero && hero.frames[id];
        if (frame) {
          renderer.blitSprite(frame, player.x - camX, player.y - camY);
        } else {
          outOfRange++;
          renderer.strokeRect(player.x - camX, player.y - camY, 32, 48, 15);
        }
      }

      /* THE STATUS PANEL. Drawn LAST and opaque across the full width — see
       * renderer.js's own blitStatusPanel and status-panel.js's PROVENANCE
       * note on why that's enough to match the original's 160-row viewport
       * without also clipping the world draw above. Coloured through
       * level.palette like everything else this port draws (the panel's own
       * embedded palette is never installed in the original either). */
      if (statusPanels) renderer.blitStatusPanel(panelStat3 ? statusPanels.stat3 : statusPanels.status, STATUS_PANEL_Y0);

      /* THE CROUCH/INVENTORY PANEL — CS:0x02C0/0x02C3, game/inventory-
       * panel.js. Drawn every frame regardless of player state (not a
       * crouch-only popup), and PANEL-LOCAL in Y like every other overlay
       * here: FUN_1000_1e1a retargets the shared destination-segment word
       * DS:[0x0] to the status-panel buffer 0xacde at CS:0x1e78, and
       * FUN_1000_2274 (CS:0x02DE) copies that buffer to the screen at
       * `+0x1b80 = 160*44`. It is the FIRST overlay element the original
       * draws (CS:0x02C3, before the health bar at CS:0x02C9), onto a
       * backdrop already in the buffer — hence after blitStatusPanel and
       * before drawHealthBar here. */
      drawInventoryPanel(renderer, hero && hero.frames, inventory, inventoryPanel,
                         STATUS_PANEL_Y0);

      /* THE STATUS PANEL'S DYNAMIC OVERLAY — CS:0x02C9-0x02D8, straight-line
       * in the main loop right after the panel's own backdrop refresh
       * (game/health-bar.js, game/hud-digits.js). Drawn last, on top of the
       * just-blitted backdrop, exactly like the original draws these on top
       * of whatever the backdrop's own VRAM already held. */
      drawHealthBar(renderer, hero && hero.frames, health.bar, healthBarShimmer.phase, STATUS_PANEL_Y0);
      drawLives(renderer, digitFrames, fx.lives, STATUS_PANEL_Y0);
      /* CS:0x0B40/0x0BBF return at once while PSTAT3 is in (DS:0x3E0): a
       * guardian fight shows no money or score, and the money clamp
       * (CS:0x0B7B) waits too. The lives (CS:0x0AB1) are not gated. */
      if (!panelStat3) {
        clampMoneyForDisplay(purse);
        drawMoney(renderer, digitFrames, purse, STATUS_PANEL_Y0);
        drawScore(renderer, digitFrames, score, STATUS_PANEL_Y0);
      }
      /* CS:0x02E1 -> 0x0F4D: the guardian's bar over PSTAT3's digit tile,
       * while the guard<N> group is in (DS:0x38A == 2). After the kill its
       * DS:0x28A is negative, so the bar reads empty. */
      if (guardianMusic) {
        const gb = GUARDIAN_BAR[level.world];
        drawHealthBar(renderer, hero && hero.frames, guardianBarValue(guardian ? guardian.hp : -1, gb.max),
                      healthBarShimmer.phase, STATUS_PANEL_Y0, { base: gb.base, x: GUARDIAN_BAR_X });
      }
      /* THE MESSAGE LINE — game/message.js. Panel-local row 0x1d (absolute
       * screen row 189), drawn last because the original draws it into the
       * same panel page every overlay above writes to, after them. */
      drawMessage(renderer, hero && hero.glyphs, messages, STATUS_PANEL_Y0,
                  { loadStage: 0, shopActive: false, world: level.world });

      /* The tally/password overlay draws LAST, on top of the fully-composed
       * frame — matching the original, which draws it over whatever the
       * still-running game world already left in VRAM (see tally.js's own
       * header: both live captures show the hero and level tiles visible
       * underneath the text). */
      if (tallyScreen) tallyScreen.draw(renderer, hero && hero.menuGlyphs, digitFrames);

      /* A level-entry or respawn wait falls between the fade-out (graphics
       * export 8: CS:0x0082 / CS:0x0845) and the fade-in (export 9:
       * CS:0x010E / CS:0x0914), so the original shows black meanwhile. */
      renderer.present(level.palette, stallDark && performance.now() < soundStallUntil ? 0 : 1);

      $('fps').textContent = clock.fps.toFixed(0);
      $('pos').textContent = `${player.x},${player.y}`;
      const info = STATE_INFO[player.stateIndex];
      const ph = ((player.phase & 0xff) << 24) >> 24;
      const unmodelled = UNMODELLED_PHASE_STATES.includes(player.stateIndex);
      $('pstate').textContent =
        `${player.stateIndex} ${info.label} · phase ${ph}${unmodelled ? '*' : ''} · sprite #${id}` +
        (outOfRange ? ` · ${outOfRange} out-of-range!` : '') +
        (unstamped ? ` · ${unstamped} unstamped object types!` : '') +
        ` · ${enemies.filter((e) => e.alive).length}/${enemies.length} enemies` +
        ` · ${enemiesA.filter((e) => e.alive).length}/${enemiesA.length} sysA` +
        ` · ${nests.live} nests · ${brood.live} brood · ${statues.live} statues` +
        ` · ${ce64Creatures.live} ce64 · ${ce64Spits.count} spits · ${selectorTwo.live} sel2` +
        ` · ${patGroups.live} pat · ${lineBarriers.live} barriers` +
        ` · ${shots.live} shots · ${lineHazards.live} hazards · ${debris.live} debris` +
        ` · ${lastSpikeFx.length} spikes` +
        ` · hp ${health.bar}/${health.target > HEALTH_MAX ? HEALTH_MAX : health.target}`        + (health.dead ? ' DEAD' : '') +
        ` · money ${purse.total} · score ${score.value}` +
        ` · lives ${fx.lives}` +
        (deathSeq ? ` · death burst ${deathSeq.counter}/${0x12}` : '') +
        (fx.invuln ? ` · INVULN ${fx.invuln}` : '') +
        (fx.freeze ? ` · FROZEN ${fx.freeze}` : '') +
        (fx.giantJump ? ` · giant jump ${fx.giantJump}` : '') +
        (fx.arc ? ` · arc ${WEAPON_ARCS[fx.arc].name}` : '') +
        (blocks.broken || blocks.queue.some((q) => q.x >= 0)
          ? ` · blocks ${blocks.broken} broken` +
            (blocks.droppedHits ? `, ${blocks.droppedHits} hits DROPPED` : '') +
            (blocks.strandedSolid ? `, ${blocks.strandedSolid} STUCK SOLID` : '')
          : '') +
        (starburst.active ? ` · STARBURST ${starburst.liveCount} live` +
           ` (${starburst.bursts} bursts, ${starburst.chained} chained,` +
           ` ${sbStamps} stamps)` : '') +
        (fx.shop ? ' · SHOP (state machine suspended)' : '') +
        ` · chests ${opened} · keys [${inventory.map((v) => v === INVENTORY_EMPTY ? '-' : v).join(',')}]` +
        (lootLanded ? ` · ${lootLanded} loot landed` : '') +
        (burst.stranded ? ` · ${burst.stranded} loot STRANDED (object table full)` : '') +
        /* ALL FOUR allocator pools, not just System B's. Every one of them
         * consumes its event record before searching for a slot, so a
         * refusal is a permanently missing enemy — and for years only one
         * of the four counters had any read site at all, which is precisely
         * why the pools that never released a slot went unnoticed. Naming
         * the pool matters too: the fix for each is a different file. */
        (() => {
          const lost = [
            ['SysB', slots.lostActivations],
            ['SysA', slotsA.lostActivations],
            ['PAT', patGroups.lostActivations],
            ['turret', selectorTwo.refused],
          ].filter(([, n]) => n);
          /* System A's leader chain (game/sysa-group.js): where DOS would
           * hang in CS:0xEB76, and ring writes the port cannot follow onto
           * another slot's header. Gods ranked item 68. */
          const sysA = [
            ['election hang (DOS freezes here)', groupRtA.pickHangs],
            ['pick wrap', groupRtA.pickWraps],
            ['pick past group', groupRtA.pickOutside],
            ['ring stray writes', groupRtA.stray],
          ].filter(([, n]) => n);
          return (lost.length
            ? ` · activations lost: ${lost.map(([k, n]) => `${k} ${n}`).join(', ')} (pool full)`
            : '') + (sysA.length ? ` · SysA ${sysA.map(([k, n]) => `${k} ${n}`).join(', ')}` : '');
        })();
      /* Every counter the fire chain can raise, surfaced rather than swallowed:
       * an undecoded or NULL spawn handler, an out-of-range projectile `dir`,
       * and how many stamps actually reached the grid. A shot that fires but
       * never stamps can hit nothing, and that is invisible without this. */
      const live = [...arsenal.live()].length;
      $('shots').textContent =
        `${shotsFired} fired · ${live} live · ${arsenal.stamped} stamps · ` +
        `${creaturesShot} killed · ${arsenal.hitTerrain} walled` +
        (arsenal.noTarget ? ` · ${arsenal.noTarget} hunter shots found no target` : '') + ` · ` +
        `${picked} picked up · ${consumed} consumed` +
        (banked ? ` (+${banked} banked)` : '') + ` · held ` +
        (arsenal.slots.map((sl, i) => sl.weapon < 0 ? null
           : `${'ABC'[i]}:${WEAPON_NAMES[sl.weapon]}x${sl.st.count - sl.st.base + 1}`)
          .filter(Boolean).join(' ') || 'nothing') +
        (arsenal.undecodedHandler ? ` · ${arsenal.undecodedHandler} undecoded handler!` : '') +
        (arsenal.nullHandler ? ` · ${arsenal.nullHandler} NULL handler!` : '') +
        (arsenal.outOfRange ? ` · ${arsenal.outOfRange} bad dir!` : '') +
        (arsenal.badWeaponIndex ? ` · ${arsenal.badWeaponIndex} bad weapon type!` : '');
    },
  );
  clock.start();

  /* ?debug — a deterministic stepping handle for tools that compare the
   * port against a DOSBox capture. Automated browser tabs throttle rAF, so
   * `stepTicks` stops the real-time clock and calls the SAME tick callback
   * directly. An await-ed level load (`transitioning`/`attractLoading`) is
   * let finish before the next tick, as in the original, whose loads are
   * synchronous and consume no ticks. */
  if (new URLSearchParams(location.search).has('debug')) {
    const settle = async () => {
      while (transitioning || attractLoading || soundStalled()) await new Promise((r) => setTimeout(r, 5));
    };
    const snap = () => ({
      ui: uiState, attract: attract && { state: attract.state, cursor: attract.tape.cursor,
        length: attract.tape.ticks.length },
      x: player.x, y: player.y, st: player.stateIndex, camX: cam.x, camY: cam.y,
      world: levelInfo.world, sub: levelInfo.sublevel, tick: clock.tick,
      r: rng.cursor,
      slots: arsenal.slots.map((sl) => `${sl.weapon}:${sl.live}`).join(' '),
      hp: health.target, ph: player.phase, pst: player.state, freeze: fx.freeze, tock,
      sfx: sfxTrace.splice(0).map((id) => (typeof id === 'string' ? id : id.toString(16))).join(','),
      land: (player.landSites || []).map((a) => a.toString(16)).join(' '),   // CS:0x4C54 callers this tick
      inv: `${player.fireLatch | 0},${player.scanned | 0},${player.noKey | 0},${inventoryPanel.selector},${inventoryPanel.pending}`,   // [0x341],[0x354],[0x355],[0x366],[0x367]
    });
    sfxTrace = [];
    window.__gods = {
      snap,
      /* The selector-11 guardian, for comparing against DS:0x28A/0x28C/0xD030. */
      /* The live guardian object (for seeding carried-over state such as
       * the world-2 jaw counter DS:0x2F0, which no fight initialises). */
      guardianRaw: () => guardian,
      /* game/familiar.js, with the Health that holds its energy/power/wings. */
      familiar: () => ({ entity: familiar, health, arsenal, gateOpen: targetGateOpen(health, arsenal) }),
      /* DS:0x1BA and the hit bonus it gives this world (game/weapons.js). */
      weaponTotal: () => ({ total: dsWeaponTotal.value, bonus: hitBonus(level.world) }),
      /* DS:0x2F0 lives for the process; the diff harness resets it to the
       * static-image 0 (a first attract cycle) or seeds a later cycle's value. */
      resetProcessJaw,
      /* DS:0x357 lives for the process too; any attract cycle has landed
       * before (PJOYL1 lands), so the harness seeds 1. */
      setLandFlag357,
      /* DS:0x1d4, the starburst gravity phase, lives for the process too. */
      setStarburstGravityPhase,
      enemiesB: () => enemies,
      /* Force the installed guardian to die on the next driver call (the
       * port-side twin of tools/attract-capture/forcedeath.py). */
      killGuardian: (atHit = false) => {
        if (!guardian) return false;
        if (atHit) guardian.forceKill = true; else guardian.hp = -1;
        return true;
      },
      /* The shop potion's shopkeeper (game/shopkeeper.js): `summonShop` is
       * CS:0x61E9's [0x363] = 0x41, the twin of walker_live.py's poke. */
      /* DS:0x8014, the nest's brood (game/nest.js), for brood-compare.js. */
      brood: () => brood.slots,
      summonShop: () => shopkeeper.summon(),
      /* CS:0x4828 -> 0x484E, the sublevel switch (item 60's check), and a
       * descriptor's current frame. */
      sublevelSwitch: () => enterSublevelB(),
      spriteAt: (id) => { const f = hero && hero.frames[id]; return f ? { w: f.w, h: f.h } : null; },
      glyphAt: (i) => { const f = hero && hero.glyphs && hero.glyphs[i]; return f ? { w: f.w, h: f.h, same: f === hero.frames[hero.glyphBase + i] } : null; },
      shopkeeper: () => shopkeeper,
      heroRaw: () => ({ x: player.x, y: player.y, st: player.stateIndex, ph: player.phase }),
      uiState: () => uiState,
      deathState: () => ({ guardian: !!guardian, scoreTicks: guardianScoreTicks, chain: starburst.chain,
        sb: starburst.slots.map((q, i) => q.x >= 0 ? `${i}:${q.x},${q.y},${q.vx},${q.vy}` : null).filter(Boolean).join(' '),
        burst: burst.records.map((q) => `${q.x},${q.y},${q.vx},${q.vy},${q.type}`).join(' '),
        score: score.value }),
      starburst: () => ({ active: starburst.active, age: starburst.age, live: starburst.liveCount,
        bursts: starburst.bursts, refused: starburst.refused, chain: starburst.chain,
        slots: starburst.slots.map((q, i) => q.x >= 0 ? `${i}:${q.x},${q.y},${q.vx},${q.vy}` : null).filter(Boolean).join(' ') }),
      cf40: () => cf40.slots.map((q) => `${q.x},${q.y} hp${q.hp} st${q.state} f${q.face} v${q.vx},${q.vy}`),
      guardian() {
        if (guardian && guardian.world === 2) {
          const G = guardian;
          return { arm: G.armHp, body: G.bodyHp, hp: G.hp, x: G.x, y: G.y, hx: G.hx, hy: G.hy,
            cursor: G.cursor, burst: G.burst, ang: G.ang.join(','), spd: G.spd.join(','),
            tx: G.tx, ty: G.ty, jaw: G.jaw, cam32: camScript.mode, tip: `${G.tip.x},${G.tip.y}`,
            recs: (G.lastRecs || []).map((r) => r.join(',')).join(' '),
            arms: G.armPts.map((p) => `${p.x},${p.y}`).join(' '),
            pool: G.pool.filter((p) => p.live >= 0).map((p) => `${p.x},${p.y},${p.t}`).join(' ') };
        }
        return guardian && { hp: guardian.hp, x: guardian.x, frame: guardian.frame, step: guardian.step,
          pool: guardian.pool.filter((p) => p.frame >= 0).map((p) => `${p.x},${p.y},${p.vy},${p.vx}`).join(' ') };
      },
      /* Live enemies of every system, for comparing against DOSBox. */
      ents() {
        const f = (e) => `${e.x},${e.y}:${e.state}`;
        return {
          A: enemiesA.map(f).join(' '), B: enemies.map(f).join(' '),
          Bx: enemies.map((e) => `m${e.mode} d${e.delay} v${e.vel} t${e.timer} V${e.lastVerdict}`).join(' '),
          s2: selectorTwo.slots.filter(Boolean).map((sl) => sl.entities.map(f).join(' ')).join(' | '),
          s2hits: (selectorTwo.lastHits || []).join('; '),
          nests: nests.slots.filter((n) => n.x >= 0).map((n) => `${n.x},${n.y}:${n.state}/${n.hp}/t${n.timer}`).join(' '),
          brood: brood.slots.filter((b) => b.frame >= 0).map((b) => `${b.x},${b.y}:f${b.frame}/s${b.strength}`).join(' '),
          shots: arsenal.slots.map((sl) => sl.area.filter((r) => r.tag >= 0).map((r) => `${r.x},${r.y}`).join(' ')).join(' | '),
        };
      },
      /* One slot's projectile records, for comparing against DS:0xDD10+. */
      slotDetail(i) {
        const sl = arsenal.slots[i];
        return sl.area.slice(0, 9).map((r, k) =>
          `${r.tag}/${r.x}/${r.y}/${r.dir}/${sl.wobble ? sl.wobble[k] : ''}`).join(' ');
      },
      /* Load a captured DS:0x7E14 table (512 bytes as hex, little-endian
       * words) and DS:0x160 cursor into the shared generator, in place, so
       * every holder of `rng` sees it. */
      setRandom(hex, cursor) {
        for (let i = 0; i < rng.table.length; i++) {
          rng.table[i] = parseInt(hex.substr(i * 4, 2), 16) | (parseInt(hex.substr(i * 4 + 2, 2), 16) << 8);
        }
        rng.cursor = cursor & 0x1ff;
      },
      traceShop() { shopTrace = []; return shopTrace; },
      popup: () => popup && { active: popup.active, x: popup.x, y: popup.y, id: popup.id, vy: popup.vy },
      /* Live objects inside a world box. */
      objsNear(x0, y0, x1, y1) {
        return level.drawObjects.filter((o) => !o.dead && !isDeadType(o.type)
          && o.x >= x0 && o.x <= x1 && o.y >= y0 && o.y <= y1)
          .map((o) => `slot${o.slot} t${o.type} ${o.x},${o.y} f${o.flag6}`).join(' ');
      },
      /* The live object table itself (fall state included), for tracing. */
      objects: () => level.drawObjects,
      /* The object table: size, distinct slots, free (dead) slots. */
      objs() {
        const o = level.drawObjects;
        return { n: o.length, distinct: new Set(o).size,
          dead: o.filter((x) => x.dead || isDeadType(x.type)).length };
      },
      /* Record the caller of every random draw (stack frames 2-3), per tick. */
      traceRng() {
        const log = [];
        const raw = rng.next.bind(rng);
        rng.next = () => {
          const st = (new Error().stack || '').split('\n').slice(2, 5)
            .map((l) => l.trim().replace(/^at /, '').replace(/\(.*\/src\//, '(').replace(/\?t=\d+/, '')).join(' < ');
          log.push(`c${attract ? attract.tape.cursor : -1}: ${st}`);
          return raw();
        };
        return log;
      },
      /* The damage grid as left by the last tick, and the camera it used. */
      grid: () => ({ grid, cam: { x: cam.snapX, y: cam.snapY } }),
      /* Put the hero (and a spawn-style camera) at a world position, for
       * reproducing a reported scene. Not an original mechanism. */
      teleport(x, y) {
        uiState = 'game'; player.x = x; player.y = y; cam = cameraForSpawn(x, y);
        level.activationGate = null;          // forced pass, as a real teleport's direct 0x1196 call
        return snap();
      },
      render: () => clock.onRender(0),
      sel2: () => selectorTwo,
      async switchLevel(key) { await switchLevel(key); await settle(); return snap(); },
      levers: () => level.palfils.levers.map((l, i) => `${i}:${l.x},${l.y},${l.type}`).join(' '),
      fx: () => ({ ...fx }),
      takeTimedEffect: (effect, result) => takeTimedEffect(effect, result),
      stalledMs: () => Math.max(0, soundStallUntil - performance.now()),
      soundStall: (ms, then) => soundStall(ms, then),
      async startAttractAt(state) { clock.stop(); await enterAttractState(state); await settle(); return snap(); },
      /* Step until `n` ticks ran, recording a snapshot after each. */
      async stepTicks(n, record = true) {
        clock.stop();
        const out = [];
        for (let i = 0; i < n; i++) {
          await settle();
          clock.onTick(clock.tick++);
          await settle();
          if (record) out.push(snap());
        }
        return out;
      },
    };
  }
}

main().catch((e) => {
  document.getElementById('summary').className = 'bad';
  document.getElementById('summary').textContent = `fatal: ${e.message}`;
  document.getElementById('status').textContent = `fatal: ${e.message}`;
  console.error(e);
});
