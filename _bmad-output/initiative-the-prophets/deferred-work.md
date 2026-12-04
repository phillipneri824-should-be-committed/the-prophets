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
