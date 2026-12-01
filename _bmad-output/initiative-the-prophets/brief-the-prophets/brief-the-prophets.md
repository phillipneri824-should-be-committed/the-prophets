---
title: "The Prophets — Product Brief"
template: brief
version: 1.3.0
status: draft
created: "2026-11-30"
updated: "2026-12-01"
assumptions_confirmed: true
mode: fast
sources:
  - "../forge-the-prophets/forge-the-prophets.md"
altitude: initiative
stakes: hobby
vision_version_ref: 1
---

# The Prophets — Product Brief

## Executive summary

**The Prophets** is a family-friendly 2D adventure game where children *play* Old Testament prophet stories instead of being quizzed on them. The player picks a prophet and enacts that prophet’s call and hardships across hub towns, **procedural side-scrolling adventure levels with platforming elements** (not exclusive fixed platform courses), puzzle dungeons, and light boss fights—Lego-game shaped, SNES/Saturn-era chunky pixel art, Godot 4 on Windows first with multi-platform as the goal.

Fun is the gate. The intent is to **normalize and familiarize** Biblical stories by associating joy with God’s word—not lectures, not theology debates, not Sunday-school software with jump buttons. Kids (primary) and adults who sit with them get short diegetic dialogue, stress-free saves and retries, combat only against clearly supernatural foes, and story-mandated good deeds that advance the prophet’s arc.

The first proving slice is **Jonah** as a four-beat tutorial campaign. Paper decisions yield to playfeel after a playable demo and real kids playtest ([forge vision v1](../forge-the-prophets/forge-the-prophets.md)).

## Problem

Parents and caregivers who want kids to grow familiar with Bible stories often face a bad tradeoff: dry materials kids abandon, or entertainment that never actually walks the story. Existing “Bible games” frequently collapse into **quiz-ware**—correct answers dressed as levels—which kids quit after the first sermon-in-disguise.

The status quo cost is twofold: kids don’t associate joy with Scripture, and adults waste time on products that feel obligatory rather than *fun*. Primary buyer/chooser is a parent or caregiver; the player is the child—same household, not a school procurement channel yet.

## Solution

A **Godot 4** 2D adventure on **Windows first** (web/phones later) where each prophet campaign is an **enactment** of that prophet’s story beats:

- **Hub towns** between chapters (Lego-town / Diablo-3 encampment style): explore, NPCs, side odd-jobs, upgrades, hints, easter eggs—not open world.
- **Adventure verbs:** traversal (procedural side-scroller with platforming elements as significant gameplay), puzzles, light combat vs unmistakably supernatural demons, bosses as chapter caps.
- **Moral frame:** player cannot harm people or animals; environmental comedy (e.g. livestock stampede flattening demons) is allowed when the payoff targets demons.
- **Good deeds:** story-mandated deeds are main quest when they *are* the prophet’s call; optional roadside mercies cost something now and return a later powerup (missed bonus ≠ sin); **no karma meter**.
- **Stress-free play:** auto-save (hub entry, chapter start/clear, quit), up to 5 named slots, generous checkpoint retry with no ability degradation and no game-over boot to title.
- **Audience:** kids primary; no dual-audience writing; ≤1–2 optional cosmetic/easter wins per level that never block younger players.

**Jonah v1 spine:** (1) Call / home hub → (2) Ship & storm → (3) Great fish dungeon/puzzle → (4) Nineveh short city beat + one story deed.

## What makes it different

| Alternative | Why switch |
|-------------|------------|
| Quiz / edutainment Bible apps | Fun-first enactment; teaching *is* the level design, not a quiz mode |
| Secular Lego-like adventure | Same play shape, but stories kids (and families) care about for faith formation |
| Atmosphere-only “Bible skin” platformer | Rejected—kid remembers the jump, not the prophet |
| Doing nothing | Familiarization doesn’t happen through osmosis of unused apps |

The durable advantage is **focus**: joy + enactment + non-violence toward innocents + stress-free kids UX—not a bigger content library on day one.

## Who it serves

- **Primary:** Children who like exploratory platform/adventure games; success = they want another chapter and can roughly retell what Jonah *did* because they played it.
- **Secondary:** Parents/caregivers who sit nearby or play along; success = they trust the tone (no immoral fun, no guilt meters, no scary-ambiguous “enemies”) and don’t have to manage saves or game-overs.

Age band roughly ~6–12 for the primary player; younger with a parent; teens via optional easter cosmetics only.

## Success criteria

| Signal | Passable | Good |
|--------|----------|------|
| Fun gate | Kids finish Jonah without being pushed | Kids ask to play again / next prophet |
| Familiarization | Can name Jonah’s main beats in their own words after play | Spontaneously connect hub/level moments to the story |
| Stress-free | No rage-quit from fails or save friction | Parent never needs to “fix” progress |
| Trust | No confusion about harming innocents; demons read as non-human | Parent would recommend to another family |

Stop-the-line: if playtests show kids treat it as quiz-ware or abandon after the first hub, revise vision before expanding roster.

## Scope

**In for first proving version**

- Jonah four-beat tutorial campaign + one hub pattern
- Chunky pixel art; clear demon silhouettes
- Godot 4, Windows desktop build/test
- Auto-save + 5 slots; generous retries
- Optional mercy pattern (at least one) framed as missed bonus, not guilt

**Out / later**

- Full prophet roster and campaign lengths (learn from Jonah playfeel)
- Mercy economy number tuning
- Multi-platform shipping (keep portable habits only)
- Dual-audience writing or hard-mode narrative track
- On-screen copyrighted Bible translation until licensing is settled (public-domain text or paraphrase-only until then)

## The ask
<!-- settled out: hobby / personal build — no sponsor pitch in this brief -->

## Vision
A growing set of prophet campaigns kids can pick from—same stress-free adventure grammar—until family play makes Old Testament stories feel *lived*, not assigned. Vision revisable after demo + real kids playtest (`vision_version` on the forge).

## Open questions

- Exact age positioning and packaging (home vs church/classroom later).
- Scripture text policy for any on-screen quotes (PD vs licensed).
- Which prophet ships second after Jonah proves the model.
