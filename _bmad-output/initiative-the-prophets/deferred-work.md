# Deferred work

- source_plan: `_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/tickets/story-start-jonah-s-new-game-in-gath-hepher-plan.md`
  summary: Smoke suites back up the player's real user:// autosave and slots only in memory; a crash mid-run loses them.
  evidence: smoke_verify_title.gd holds `_backup` in memory, and the older suites delete or overwrite saves outright. Point saves at a test directory or write the backup to disk.
- source_plan: `_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/tickets/story-start-jonah-s-new-game-in-gath-hepher-plan.md`
  summary: The pause menu has no "Quit to title", so reaching New game again means quitting the app.
  evidence: pause_menu.gd has Resume, Continue and slots only; neither story 6.1 nor the UX contract asks for it.
- source_plan: `_bmad-output/initiative-the-prophets/tickets/epic-jonah-call/tickets/story-start-jonah-s-new-game-in-gath-hepher-plan.md`
  summary: The title backdrop copies Gath-hepher's tent and campfire layout and palette literals by hand instead of sharing them with the town.
  evidence: title_screen.tscn repeats the hub_town.tscn positions and regions with a magic Tiles offset; when story 6.3 dresses Gath-hepher, the title backdrop will drift unless it uses a shared sub-scene.
- source_plan: none (requested by the user after PR #46, overworld and town music)
  summary: The pause menu needs a music volume slider.
  evidence: Music plays on its own Music bus (default_bus_layout.tres, -6 dB), so a slider only has to set that bus's volume with AudioServer.set_bus_volume_db and keep the setting between sessions. pause_menu.gd has no options yet; an SFX bus and slider can join it once sound effects land.
