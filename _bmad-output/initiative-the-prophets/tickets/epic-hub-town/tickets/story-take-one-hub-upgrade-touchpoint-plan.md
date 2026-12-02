---
title: 'Take one hub upgrade touchpoint'
type: feature
ticket: '4'
created: '2026-12-01'
status: built
baseline_revision: '41c60b1be6adf0bcc67ee5e7f9f5125f265c7bfa'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: []
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** Hub towns support talk and one odd-job, but still lack a clear upgrade touchpoint that grants a light lasting benefit without RPG depth or stress-fail drain.

**Approach:** Add one unmistakable hub upgrade shrine (Campfire blessing) the player can take once for a small durable move-speed bump persisted in SaveGame; empty/maxed still opens and cancel/leave-able; soft-fail and named saves keep the blessing.

## Boundaries & Constraints

**Always:**
- Upgrade touchpoint is a distinct hub prop (not NPC dialogue, not the supply-crate odd-job)
- Offer is unmistakable as an upgrade/blessing (prompt + short accept/leave UI)
- Taking once changes durable player state (survives soft-fail, autosave, named slots, Continue)
- Soft-fail never removes or weakens the blessing
- Empty/maxed shrine still supports interact → view → Esc/Leave back to free explore
- Overworld return and adventure exit stay available idle/offered/taken
- Preserve overworld↔town loop, autosave, NPCs/dialogue, and HubOddJob from stories 1–3

**Never:**
- Combat RPG trees, loot grind, karma meter, or multi-tier upgrade catalog
- Chapter-cap bosses or Jonah-specific rewards
- Hanging the upgrade off Harbor Friend dialogue or SupplyCrate
- Ability drain / permanent loss on soft-fail or abandon
- Gating portals on taking or declining the upgrade
- Redesigning odd-job persistence (odd-job stays visit-only / unsaved)

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----------|--------------|---------------------------|----------------|
| Discover | Near Campfire shrine; blessing available | Clear upgrade prompt (e.g. `[E] Blessing`) | — |
| Take once | Interact → Accept | Durable speed blessing applied; short taken toast; shrine becomes maxed | Decline / Esc → free explore, no change |
| Maxed view | Interact when already blessed | Panel/text shows already taken; Esc/Leave closes to explore | Accept no-op / hidden |
| Soft-fail | Blessed player hits FailPit / soft-fail | Respawn at checkpoint; blessing still active | No drain |
| Save round-trip | Blessed; autosave or named slot; Continue/load | Blessing restored; move speed still boosted | Missing key → unblessed (legacy saves OK) |
| Leave town | Blessed or not; take OverworldExit | Portals work; blessing persists in SaveGame (unlike odd-job) | — |

</frozen-after-approval>

## Code Map

- `game/scripts/hub_odd_job.gd` + `hub_supply_crate.gd` + `OddJobHud` — **reuse pattern only** (status, toast, Area2D interact prompt); do not merge upgrade into odd-job or crate.
- `game/scenes/hub_town.tscn` — `World/Campfire` (~640,620) is the shrine host; add InteractZone + prompt Label; add `HubUpgrade` node + small HUD toast (mirror OddJobHud). Town wrappers `town_joppa.tscn` / `town_jerusalem.tscn` inherit shared hub.
- `game/scripts/hub_town.gd` — wire upgrade on `_ready` (find `HubUpgrade`); keep odd-job / portals / autosave untouched.
- **New:** `game/scripts/hub_upgrade.gd` — available/taken (maxed) API; open offer or maxed panel; Accept applies blessing + toast; Esc/Leave closes without change; read/write durable flag via SaveGame/player.
- **New:** `game/scripts/hub_upgrade_shrine.gd` (Campfire InteractZone) — player-near prompt; interact opens HubUpgrade UI (available or maxed).
- `game/scripts/player.gd` — `MOVE_SPEED` 220 today; add light blessing multiplier (e.g. ~1.15) applied when blessed; expose `is_speed_blessed()` / `apply_speed_blessing()` for hub + save restore. Soft-fail path must not clear it.
- `game/scripts/save_game.gd` — extend `capture_payload` / `apply_payload` with one bool key (e.g. `speed_blessing`); legacy payloads without key remain unblessed. No odd-job/quest keys.
- `game/scripts/smoke_verify_saves.gd` — keep green; extend or rely on upgrade smoke for blessing round-trip if needed.
- `game/scripts/smoke_verify_odd_job.gd` — must stay green; upgrade must not break crate/job or inject quest keys.
- **New:** `game/scripts/smoke_verify_upgrade.gd` — take blessing once; speed effect; soft-fail keeps blessing; save/Continue restores; maxed still leave-able; portals still work.
- `README.md` — document Campfire blessing + smoke command.
- Continuity: story 3 plan — odd-job stay visit-only; story 2 — leave Harbor Friend lore/hello indices alone.

## Tasks & Acceptance

**Execution:**
- [x] `game/scripts/hub_upgrade.gd` (+ shrine interact on `World/Campfire` in `hub_town.tscn`, wire in `hub_town.gd`) — available/taken UI; Accept once; Esc/Leave always; toast; never gates portals
- [x] `game/scripts/player.gd` + `game/scripts/save_game.gd` — light durable speed blessing; payload capture/apply; soft-fail does not clear
- [x] `game/scripts/smoke_verify_upgrade.gd` + README — prove take → benefit → soft-fail keep → save round-trip → maxed leave; keep odd-job/dialogue/hub/combat/saves/traverse smokes green

**Acceptance Criteria:**
- Given the hub after odd-job support, when the playtester finds the Campfire blessing, then it is unmistakable as an upgrade/offer (not a hidden cheat)
- Given they take the blessing once, when they continue playing (including soft-fail and named saves), then they keep a clear light move-speed benefit with no ability drain on fail
- Given the blessing is already taken, when they open the shrine again, then they can still cancel/leave back to free explore

## Implementation Notes

- Campfire InteractZone + UpgradeHud/HubUpgrade; Harbor Friend shifted to (520,616) so shrine/NPC interact zones stay distinct.
- Durable `speed_blessing` on SaveGame session + payload; player `SPEED_BLESSING_MULT` 1.15; `try_entry_autosave` / `apply_payload` sync onto player after scene loads.
- PauseMenu Esc closes open HubUpgrade before opening pause. Smoke covers decline, take, soft-fail keep, Continue restore, maxed leave, overworld portal persist.
- Review patches: `panel_closed` refreshes shrine prompt while still near; `adventure_stub` syncs speed blessing onto Player.

## Plan Change Log

## Review Triage Log

- 2026-12-01 quick — verdicts: high 0 / medium 2 / low 0 / false 0 / maybe-false 0
  - medium → patch — `hub_upgrade_shrine.gd` / `hub_upgrade.gd`: prompt stays hidden after panel close while still in zone (`close_panel` never refreshes shrine prompt)
  - medium → patch — `adventure_stub.gd`: adventure exit loads new Player without `_sync_speed_blessing_to_player` (hub/overworld sync only via `try_entry_autosave`)

## Design Notes

- **Flavor:** Campfire = “Traveler’s Blessing” — short accept/leave panel (not Harbor Friend dialogue). Prompt like `[E] Blessing` when near.
- **Benefit:** One boolean durable flag → ~15% `MOVE_SPEED` bump (Mario mushroom weight). Observable in smoke via speed or flag + payload.
- **State:** Global per save (Joppa or Jerusalem). Unlike HubOddJob, persist in SaveGame. Scene leave does not clear.
- **Maxed:** Same interact opens “Already blessed” + Leave/Esc only.
- **Repeat pattern:** New HubUpgrade + InteractZone scripts beside odd-job (do not consolidate into one hub-poke framework this story).

## Verification

**Commands:**
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless --quit-after 1` — exit 0
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_saves.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_combat.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_hub.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_dialogue.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_odd_job.gd` — OK
- `& "C:\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe" --path game --headless -s res://scripts/smoke_verify_upgrade.gd` — OK (take + soft-fail keep + save round-trip + maxed leave)
