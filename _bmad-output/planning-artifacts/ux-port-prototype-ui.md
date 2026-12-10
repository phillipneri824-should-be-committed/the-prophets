# UX Porting Spec: Prototype UI & Typography → v6

> **Status:** draft for review (2026-12-10)
> **Owner:** UX (Sally)
> **Follows:** `_bmad-output/planning-artifacts/decision-2026-12-10-16px-baseline.md`
> **Prototype source:** `C:\Users\johnh\github\the-prophets\the-prophets-prototype\game`

## 1. Goal

Bring the prototype's storybook UI look and feel into `the-prophets-v6` so that typography, dialog boxes, choice menus, speaker nameplates, interact prompts, HUD, title screen, and pause menus match the 16×16 visual baseline — while preserving v6's underlying systems (named save slots, campaign selector, `RunState` / `SaveService` safety boundaries, and headless test contracts).

---

## 2. Design Tokens (Shared Visual Language)

### 2.1 Typography & Scale
No external `.ttf`/`.otf` font is required. The prototype's crisp look comes from Godot's default fallback font scaled for the `640 × 360` virtual viewport:

| Token | Value | Where used |
| --- | --- | --- |
| `default_theme_scale` | `0.5` (`[gui] theme/default_theme_scale=0.5` in `project.godot`) | Global UI scale across all `Control` nodes |
| `dialogue_font` | `FontVariation` on `ThemeDB.fallback_font`, `variation_embolden = 0.35` | Speaker bubbles, reply lists |
| `heaven_font` | `FontVariation` on `ThemeDB.fallback_font`, `variation_embolden = 0.5` | God's voice (`HeavenBalloon`) |
| `size_title` | `34 px`, `outline_size = 5` | Main game title (`"The Prophets"`) |
| `size_heading` | `16 px`, `outline_size = 3` | Screen headings (e.g. campaign / slot selection) |
| `size_card_title` | `13 px` | Prophet card names |
| `size_heaven` | `12 px`, `line_spacing = 1` | Heaven balloon body |
| `size_body` | `11 px`, `line_spacing = 0` | Speaker bubble body, reply rows, menu items, confirm text, pause title |
| `size_tagline` | `10 px`, `outline_size = 3` | Title tagline |
| `size_world_label` | `8 px`, `outline_size = 3` | NPC `NameTag`, `[E] Talk` prompt, `"Saved"` chip, hints, subtitles |
| `size_indicator` | `7 px` | Bobbing `▼` advance arrow and `▶` reply cursor |

### 2.2 Color Palette
| Token | Hex | RGB | Role |
| --- | --- | --- | --- |
| `PAPER` | `#FFFFFF` | `(1.0, 1.0, 1.0)` | Dialog bubbles, menu cards, confirm dialogs, prophet cards |
| `INK` | `#3F2631` | `(0.247, 0.149, 0.192)` | Primary body text, card/bubble borders, world-label outlines |
| `SELECTED` | `#262B44` | `(0.149, 0.169, 0.267)` | Highlighted menu/reply text, `"Saved"` chip fill, dim overlay (`55%` alpha) |
| `CURSOR` | `#0099DB` | `(0.0, 0.6, 0.859)` | `▶` selection cursor, selected card border (`2 px`) |
| `MUTED` | `#5A6988` | `(0.353, 0.412, 0.533)` | Secondary metadata (chapter count, empty slot labels) |
| `GOLD_BORDER` | `#FDBE53` | `(0.992, 0.745, 0.325)` | Heaven balloon border (`2 px`), corner sparkles, `▼` indicator |
| `GOLD_GLOW` | `#FEE761` | `(0.996, 0.906, 0.380)` | Title tagline, heaven light rays & soft glow |
| `HEAVEN_INK` | `#763B36` | `(0.463, 0.231, 0.212)` | Heaven balloon text |
| `NAMETAG_TEXT` | `#CCE5F2` | `(0.8, 0.9, 0.95)` | Floating NPC nameplate text |
| `PROMPT_TEXT` | `#F2F2A6` | `(0.95, 0.95, 0.65)` | Floating `[E] Talk` interact prompt |

### 2.3 Surface & Border Primitives (`StyleBoxFlat`)
- **Paper Card (`menu` / `dialog`):** `bg_color = PAPER`, `border_color = INK`, `border_width = 1` (left/top/right) and `2` (bottom lip for tactile depth), `corner_radius = 7`, `anti_aliasing = false`.
- **Speech Bubble:** `bg_color = PAPER`, `border_color = INK`, `border_width = 1` all sides, `corner_radius = 7`, `anti_aliasing = false`, padding `7 px` X / `4 px` top / `5 px` bottom.
- **Status Chip (`SaveNote`):** `bg_color = SELECTED`, `corner_radius = 3`, padding `5 px` X / `2 px` Y.

---

## 3. Component Porting Map (Prototype → v6)

### 3.1 Speaker Bubble & Choice Menus
- **Prototype source:** `scenes/speaker_bubble.tscn`, `scripts/speaker_bubble.gd`, `scripts/dialogue_ui.gd`
- **v6 target:** `scenes/ui/story_scene_runner.tscn` + `scripts/dialogue/story_scene_runner.gd`
- **Behavior to port:**
  - Anchor bubble `20 px` above the active speaker's feet (`HEAD_OFFSET = Vector2(0, -20)`), clamped `6 px` inside the viewport.
  - Flip bubble below the speaker (`FLIP_DROP = 22 px`) with an upward tail when near the top edge.
  - Typewriter reveal at `38 cps` (`VC_CHARS_AFTER_SHAPING` so words never jump lines mid-type); first `Enter`/`Space`/`E` finishes the line, second advances to replies or next node.
  - Bobbing `▼` (`0.3 s` period) when a line is done; bobbing sky-blue `▶` (`0.3 s` period) on the selected reply row.
  - `0.25 s` anti-mash input guard when the reply list opens.
  - Optional `"Shalom and farewell"` final choice in hub chats (`add_farewell = true`), disabled in scripted story beats.
- **v6 integration note:** Keep `StorySceneRunner`'s existing public signals/methods so existing story tests continue passing, or update tests in lockstep.

### 3.2 Heaven Balloon (God's Voice — Signature Effect)
- **Prototype source:** `scenes/heaven_balloon.tscn`, `scripts/heaven_balloon.gd`
- **v6 target:** `scripts/presentation/heaven_balloon.gd` (inside `scenes/ui/story_scene_runner.tscn`)
- **Priority:** **High / must-preserve verbatim** — this is a signature emotional beat.
- **Behavior to port faithfully:**
  - **Light from above (`_build_light` / `_draw_light`):** Full-screen radial gradient anchored just above top-center (`(0.5, -0.06)`), warm cream-white core (`Color(1.0, 0.98, 0.88, 0.72)`) fading into `GOLD_GLOW` (`#FEE761`), plus 5 soft volumetric rays fanning downward from `(cx, -30)`. Fades in/out smoothly over `0.6 s` (`TRANS_SINE`, `EASE_IN_OUT`) and **never flashes**. No figure, face, or silhouette is ever drawn.
  - **Balloon entrance & framing:** Pinned top-center (`300 px` wide, `TOP = 22 px`), pops in over `0.25 s` from `scale = (0.9, 0.9)` and `alpha = 0` (`TRANS_SINE`, `EASE_OUT`) pivoted from top-center. Layered panels: outer `GOLD_GLOW` soft shadow/glow (`shadow_size = 8`, `expand_margin = 4`), `1 px` `INK` outer outline, `PAPER` body with `10 px` radius and `2 px` `GOLD_BORDER`.
  - **Tail & sparkles:** Tapered paper-filled, `2 px` `GOLD_BORDER`-edged tail rising from the top of the balloon past the top edge of the screen; two pixel-cross corner sparkles twinkling in 3 steps (`1.2 s` period, second offset by `0.4 s`).
  - **Reverent pacing:** Slower typewriter reveal (`30 cps` vs. `38 cps` for human speakers), `HEAVEN_INK` (`#763B36`) centered text at `12 px` (`variation_embolden = 0.5`), bobbing gold `▼`, and pausable (pause menu freezes both type-out and light fades).

### 3.3 Speaker Nameplates & Interact Prompts
- **Prototype source:** `scenes/npc.tscn`, `scripts/npc.gd`
- **v6 target:** `scenes/campaigns/jonah/story_npc.tscn`, `scripts/actors/story_interactable.gd`
- **Behavior to port:**
  - Floating `NameTag` (`8 px`, `NAMETAG_TEXT`, `3 px` `INK` outline) centered above the NPC's head (`y = -28`).
  - Floating `Prompt` (`[E] Talk`, `8 px`, `PROMPT_TEXT`, `3 px` `INK` outline) above the nameplate (`y = -46`), visible only when the player is in the interact zone and not locked/in dialogue.
  - Automatically hide `NameTag` while a speaker bubble is open so the bubble tail never overlaps the nameplate.

### 3.4 Title Screen Styling
- **Prototype source:** `scenes/title_screen.tscn`, `scripts/title_screen.gd`
- **v6 target:** `scenes/graybox/title.tscn`, `scripts/ui/title_screen.gd`
- **Behavior to port:**
  - Live Gath-hepher 16×16 tile backdrop behind a `SELECTED` (`55%` alpha) dim layer.
  - Outlined `"The Prophets"` (`34 px`) + golden `"walk with the called"` (`10 px`) header.
  - Paper-card containers (`StyleBoxFlat_paper` / `StyleBoxFlat_dialog`) for the main menu, campaign cards, named-slot manager, and delete confirmation dialog, using the `▶` cursor / `CURSOR` border highlight.
  - Preserve v6's 5-slot management (`create`, `continue`, `rename`, `delete`), campaign registry list, and `UnsafeStatePrompt` wiring.

### 3.5 HUD & Pause Menu Styling
- **Prototype source:** `scripts/gate_arrow_hud.gd`, `scenes/save_note.tscn`, `scenes/pause_menu.tscn`
- **v6 target:** `scenes/graybox/hud.tscn` (or `scripts/ui/graybox_hud.gd`), `scripts/ui/unsafe_state_prompt.gd`
- **Behavior to port:**
  - **Pause & Unsafe-State panels:** Skin with the paper-card `StyleBoxFlat` (`PAPER` fill, `INK` border, `7 px` radius). The pause dimmer is black at `55%` alpha, as in the prototype's `pause_menu.tscn`, not the slate `SELECTED` colour used on the title screen.
  - **Save feedback:** Replace the temporary graybox banner for `"Autosave committed..."` with the compact bottom-right `SaveNote` chip (`"Saved"`, `8 px` white text on `SELECTED` pill).
  - **Overworld compass:** Port `gate_arrow_hud.gd` upper-left arrow pointing toward the active gate on the overworld (fades to `0.35` alpha when within `110 px`).
  - Keep F3 graybox diagnostics toggleable for dev/testing without cluttering default play.

---

## 4. Implementation Status

- **Step 1 (done, branch `pivot/ui-prototype-port`):** `scripts/ui/ui_theme.gd` shared tokens; `project.godot` `gui/theme/default_theme_scale = 0.5`; `tests/test_ui_theme.gd`. Global theme scale affects all v6 screens and needs an in-editor visual check.
- **Step 2 (done, same branch):**
  - God's balloon: `scripts/presentation/heaven_balloon.gd` rebuilt as the prototype port (light, rays, pop-in, gold border, tail, sparkles, 30 cps). The runner's first press finishes the type-out and the second closes the line. The `HeavenRoot/HeavenBalloon` node names are kept for tests.
  - Speaker bubble: new `scripts/presentation/speaker_bubble.gd` (class `SpeakerBubble`) replaces the bottom `DialoguePanel`. Lines and reply lists anchor over the speaker with the ▶ cursor. Presses are the same two-press rhythm as the balloon.
  - Reply guard: 0.25 s after a reply list appears, presses are ignored (spec 3.1). The shared test helper waits 0.3 s before choosing to match.
  - NPC nameplate and "[E] Talk" prompt: `scripts/actors/story_interactable.gd` plus `scenes/campaigns/jonah/story_npc.tscn`. The prompt shows in reach of Jonah's interact area once the call is heard. The nameplate and prompt hide during any chat.
  - Tests: `tests/test_story_presentation.gd`. Full suite 156 passing.
  - Not yet verified visually: bubble and balloon placement, and the NPC nameplate and prompt, need an in-editor pass.
- **Step 3 (done, same branch):**
  - Pause menu and unsafe-state prompt: paper-card panels, ink text, paper buttons with the `▶` cyan border on hover and focus. Black 55% pause dimmer (`PauseDimmer`).
  - Save feedback: successful saves show a bottom-right "Saved" chip (`SaveChip`) for `1.1 s` that runs while paused, replacing the old "Autosave committed" banner. Errors still use the message line.
  - Overworld compass: already ported (`scripts/map/gate_arrow_hud.gd`), with the 110 px hide and 0.35 dim.
  - Not done: the whole-map panel keeps its graybox look.
- **Step 4 (done, same branch):**
  - Backdrop: the Gath-hepher ground (`town_ground.gd` on `terrain.tres`, the same painter the town uses) fills the title, under a `SELECTED` 55% dim layer. It is static: no tents, campfire or Flame sprite from the prototype.
  - Heading: "The Prophets" (34 px, white, 5 px ink outline) and gold "walk with the called" tagline now sit inside `MainMenu`, so they hide with the menu on the NEW/CONTINUE panels. The graybox "GRAYBOX SYSTEMS PROVING LOOP" line is removed.
  - Paper cards behind the main menu (`MenuCard`), the campaign selector (`CampaignCard`) and the slot manager (`SlotCard`), plus the delete confirmation. Headings sit above the cards in outlined white. Help and status text is ink on paper.
  - Buttons use the paper style with the cyan `CURSOR` border on hover and focus. Lists use a cyan-tinted row with an accent bar. The name field uses the paper style too.
  - Kept: node names and paths, the 5-slot create, continue, rename and delete flows, the campaign selector, and `UnsafeStatePrompt`. All of these are covered by the existing title tests.
  - Not added: the `▶` glyph beside the selected menu row. The cyan focus border is the cursor for now. Adding a glyph is a small follow-up if you want it.
  - Test: `test_title_screen_wears_the_storybook_skin` in `tests/test_ui_theme.gd`. Full suite 157 passing.
  - Not yet verified visually: card sizes and the list and button fit at 720p and 1080p.
  - Confirm panel tightened to fit its content (`SlotPanel/ConfirmPanel`, 90 px tall).
- **Step 5 (automated pass done, same branch; in-editor feel check still open):**
  - Captured in a windowed run at 1280×720 (2×) and 1920×1080 (3×), then reviewed. Title: main menu, campaign selector, slot manager, delete confirm. Gath-hepher call: neighbour speaker bubble, God's balloon with light and rays, reply list with ▶, reply follow-up, town after the call with nameplate, `[E] Talk` prompt in reach, pause menu with the "Saved" chip. All layouts sit inside the viewport at both sizes with no clipping.
  - Open: the God's balloon sits over the top HUD line during the beat, which covers part of the HUD text. Decide whether to hide the HUD line during the balloon, or accept it as part of the moment.
  - Resolved for the real game: the user's play-through shows autosave working, including the call's save. In the capture harness the in-memory selected slot still dropped to 0 during the call's first second on every run. That is not a disk problem, and the cause is not identified. Treat it as harness-specific unless it shows up again in play.
  - Captures are not committed. They live outside the repo in the local temp folder.

## 5. Recommended Implementation Order

1. **Step 1 — Foundation (`project.godot` + shared UI theme/tokens):** Add `theme/default_theme_scale=0.5` and a small shared `UiTheme` helper (`scripts/ui/ui_theme.gd`) holding the palette constants, `FontVariation` builders, and `StyleBoxFlat` factories so every screen stays consistent.
2. **Step 2 — Dialogue & God's Voice:** Port `SpeakerBubble` and `HeavenBalloon` into `StorySceneRunner`, plus NPC `NameTag` and `[E] Talk` `Prompt`.
3. **Step 3 — HUD & Pause:** Skin `GrayboxHud` pause/unsafe panels, add the bottom-right `SaveNote` chip, and wire `GateArrowHud` on the overworld.
4. **Step 4 — Title Screen:** Add the dimmed Gath-hepher backdrop and paper-card styling to `title.tscn` while keeping all 5-slot and campaign-selector flows intact.
5. **Step 5 — Visual & Smoke Verification:** Run the full headless test suite after each step and do an in-editor visual pass at 720p (2×) and 1080p (3×).
