# FarmGame • first playable

One server, one short session. The first player operates the farm; use **Play Solo**, not Run. Stop and restart to reset. No persistence, external asset loading or production deployment.

## Install in private FarmGame

1. Open the intended private place in **Studio edit mode** with Play stopped. Save a local backup. Check for unrelated gameplay scripts (including any old pilot), custom cameras or geometry around `(0, 300, 0)`; resolve conflicts separately. Do not remove imported art. No plugin, package manager, upload or publish step is required.
2. **One edit operation:** execute the entire generated `install.luau` as a single Luau chunk with Studio MCP in edit mode, or paste it once into Studio’s Command Bar and run. Do not execute `installer.luau` (the source template). Expect `FarmGame installed: FarmSession + 3 modules, FarmView`.
3. Verify `ServerScriptService.FarmSession` (Script) with `Art`, `Economy`, `Scene` (ModuleScripts) and `StarterPlayer.StarterPlayerScripts.FarmView` (LocalScript). These are the only edit-time writes. Rerunning updates owned Source in place. A duplicate, unmarked name collision or pre-existing `Workspace.FarmSession` aborts preflight. Do not rename unrelated assets automatically. If a write fails, resolve the permission or source-edit conflict and repeat. The installer never deletes instances.
4. **Play Solo** with one client; check Output on server and client. `Workspace.FarmSession` exists only in Play. Stop before saving any approved private edits. Do not publish.

**Camera switch:** first line of `StarterPlayer.StarterPlayerScripts.FarmView` (`src/Client.luau`): `local FIRST_PERSON = true`. With Play stopped set it to `false` for Roblox Classic zoomable third-person, then Play again. Restore `true` for the first-person test. Rerunning the installer restores the source default.

## Operator checks (not player instructions)

- On desktop and **801 × 413 landscape**, wait five seconds and Reset Character. Both times expect the path near `(0,303,18)` facing −Z at eye height, coop left and stall right. Check mouse look/WASD, touch drag/dynamic thumbstick and both controller sticks. Try switching input while playing. No auto-walk, fixed camera or bottom bar. Confirm Classic mode separately, including scroll/pinch. Narrow portrait may require turning to see both buildings.
- Walk up to each target. Use the native prompt (E, gamepad X or touch); look toward the object when two are nearby. The server checks a live owner within seven studs, unlocks and money. Verify no remote purchases. Check the world counts from spawn and while moving; tilt up for the stall count at close range. Only cash with a short source-tagged payout, held eggs when carrying and the one-time milestone belong on the HUD.
- Try walking through the coop, stand, back and left fences, posts, carrier and shopper. Buildings and fences should stop walking; low rails can be jumped. NPCs and carried props should never block or push. Follow the road to the elevated platform limits (X ±80, Z ±60); perimeter stops should prevent falls. A root below Y 296 returns to the path. Reset while carrying: eggs and farm progress should persist in this session.
- Confirm the opening has one hen, two eggs, the empty stand and $0. Collect both, stock, verify no cash until the shopper arrives six seconds later. Look for one egg in the departing shopper’s hand, a falling count and +5 at the stand and balance.
- Buy the $10 hen by the empty second nest after two sales. On arrival find three separate $10 boards: laying 12 → 8 seconds left of the coop, egg price $5 → $7 left of the stand, shoppers 6 → 4 seconds across the path to its right. Buy one, verify the other two remain and hire becomes available for $15. The speed change applies to future intervals, preserving any approach already underway.
- Hire at the basket on the left branch with manual stock still queued. Confirm pickup from a real nest, basket movement, delivery and “Carrier #N” showing the first carrier egg’s FIFO position on the stand. Each sale briefly replaces that line with source and amount. Check the same source on the cash change while facing away. Verify manual collection still works. Full nests hold three; held eggs and stock use numeric totals, with up to three eggs displayed on the shelf.
- Plant the free seed, watch from the patch. In **server** Explorer inspect `Workspace.FarmSession` attributes `PlantedAt`, `CarrierSalesBeforePlant`, `CarrierSalesAfterPlant`, `CompletedAt`. Times are session seconds; absent means not yet reached. Completion is only the first carrier sale after planting, never old manual stock. Repeat with a carrier sale **before** planting: it increments only the before count; plant and wait for the next carrier sale. Confirm “Farm running on its own” appears for three seconds alongside that basket payout, then the loop continues without repeating the message.
- For the unaided test give only the goal “Get your farm earning while you plant something.” Record payout explanation, upgrade prediction, delegation order and what the player still had to do. The checks above are for the operator, not a tutorial.

## Optional approved art

In edit mode, place an approved **copy** as a direct child of `ServerStorage.FarmArt` (Folder). See [art-slots.md](art-slots.md) for exact names, scales, sockets, clearance requirements and axes. Missing slots use native parts. No code change or reinstall: restart Play. Nothing is fetched by ID. Leave `Crate` absent until a matching **empty** crate is approved; the egg-filled pilot would show false stock.

Use one Archivable static Model or MeshPart per slot, upright +Y, front +Z, axis-aligned, at 1 Blender unit per stud. No scripts, constraints, hidden helpers or extra collision bounds. Runtime clones are anchored, made noncolliding, uniformly scaled to the listed X width and positioned by bottom center. Keep similar proportions; sockets do not follow arbitrary shapes. Original instances stay untouched.

Keep the existing 13 Willow Lane copies in private FarmGame v14+ as oriented since v12. Do not rotate or reimport. Verify both hens rest on grass without perch bars, including after arrival; check the single Open sign, crate eggs, basket and shopper hand in motion, and seed packet replaced by the sprout on the right branch.

Leave `Workspace.Scenery` in place. Check for no duplicated native trees, fence or flower dots. Runtime collision shells assume the v14+ ten-piece back run at Z −20 (first center X −27.86, pitch 4.88), eight left pieces at X −30.3 and pennant posts at farm-relative (−6.78,0,−12.05) and (5.82,0,−12.05). World Y adds 300. Compare shells in `Workspace.FarmSession.Collision` with actual placement before accepting. The installer does not add, move or repair scenery.

## Build and verify in the cloud

With Python 3 and the Luau CLI (`luau`, `luau-compile`) on PATH:

```sh
python3 tests/run.py
python3 build.py install.luau
sha256sum install.luau
```

The tests compile the installer and scripts, run the economy and mock installation, respawn and server range checks. With Lune 0.11.2 run `lune run tests/scene.luau` for art sockets, collisions and prompt approaches, then `lune run tests/layout.luau` for camera initialization, HUD state and estimated framing. These use Roblox-compatible instances and CFrames with mocked bounds, pivot methods and a 70° vertical FOV. Studio must verify permissions, controls, native prompt selection and readability, streaming, physics and real imported geometry.

The deterministic throughput check simulates immediate manual transfers for ten minutes after one minute of warm-up. Two hens and the base stand give 10 sales/min ($50). Either speed upgrade alone still averages 10: production builds a queue and faster shopping can drain it. Price alone gives $70/min; both throughput upgrades together give $75/min before price. Price wins steady-state single-upgrade earnings, not necessarily time to the next purchase with backlogged eggs. Keep provisional numbers for the unaided test.
