# FarmGame • first playable

One server, one short session. The first player operates the farm; use **Play Solo**, not Run. Stop and restart to reset. No persistence, external asset loading or production deployment.

## Install in private FarmGame

1. Open the intended private place in **Studio edit mode** with Play stopped. Save a local backup. Check for unrelated gameplay scripts (including any old pilot), custom cameras or geometry around `(0, 300, 0)`; resolve conflicts separately. Do not remove imported art. No plugin, package manager, upload or publish step is required.
2. **One edit operation:** execute the entire generated `install.luau` as a single Luau chunk with Studio MCP in edit mode, or paste it once into Studio’s Command Bar and run. Do not execute `installer.luau` (the source template). Expect `FarmGame installed: FarmSession + 3 modules, FarmView`.
3. Verify `ServerScriptService.FarmSession` (Script) with `Art`, `Economy`, `Scene` (ModuleScripts) and `StarterPlayer.StarterPlayerScripts.FarmView` (LocalScript). These are the only edit-time writes. Rerunning updates owned Source in place. A duplicate, unmarked name collision or pre-existing `Workspace.FarmSession` aborts preflight. Do not rename unrelated assets automatically. If a write fails, resolve the permission or source-edit conflict and repeat. The installer never deletes instances.
4. **Play** with one client; check Output on server and client. The farm appears only at runtime in `Workspace.FarmSession`, on an elevated platform with a fixed camera. A tap on a station or its label sends an action, not an amount. The avatar moves automatically; allow one second for a trip. Also check a phone in landscape using Device Emulator. Stop before saving any approved private edits; do not publish.

## Operator checks (not player instructions)

- Before tapping, wait five seconds. The avatar should stay on the farm at `(0, 303, 8)` even with a lower SpawnLocation. Use Reset Character, wait for respawn and check again; verify Output has no movement warning. Confirm the first Collect button is gold, the labels sit below the nests without hiding either hen, hover stays colored, and Egg price shows `$5 → $7`.
- Repeat on **801 × 413 landscape and desktop**. At spawn check that Hen clears the avatar, Stand sits beside the stall, and Open is legible above the crate. Check 18 px station text and at least 44 px button height at 801 × 413. Tap near the edges, including on the two-line Stock, Hire and Plant buttons. Watch the shopper approach and leave. Check that the seed packet, patch, then the avatar’s head and sprout stay clear. At completion look for the message in a purchased upgrade’s empty slot, not over the balance or coop. In narrow portrait the actions dock below the farm.
- Confirm the opening has one hen, two eggs, the empty stand and $0. Collect both, stock, verify no cash until the shopper arrives six seconds later. Look for one egg in the departing shopper’s hand, a falling count and +5 at the stand and balance.
- Buy the $10 hen after two sales; verify its arrival, a separate nest and the three $10 choices. Check laying 12 → 8 seconds, price 5 → 7 and shopper interval 6 → 4 seconds. Buy one, verify the other two remain and hire becomes available for $15. The speed change applies to future intervals, preserving any approach already underway.
- Hire with manual stock still queued. Confirm pickup from a real nest, basket movement, delivery and a basket badge showing the earliest carrier egg’s FIFO position, then a basket on its payout. Verify manual collection still works. Full nests hold three; held eggs and stock use numeric totals, with representative props (up to three eggs displayed on the shelf).
- Plant the free seed, watch from the patch. In **server** Explorer inspect `Workspace.FarmSession` attributes `PlantedAt`, `CarrierSalesBeforePlant`, `CarrierSalesAfterPlant`, `CompletedAt`. Times are session seconds; absent means not yet reached. Completion is only the first carrier sale after planting, never old manual stock. Repeat with a carrier sale **before** planting: it increments only the before count; plant and wait for the next carrier sale. Confirm “Farm running on its own” appears for three seconds alongside that basket payout, then the loop continues without repeating the message.
- For the unaided test give only the goal “Get your farm earning while you plant something.” Record payout explanation, upgrade prediction, delegation order and what the player still had to do. The checks above are for the operator, not a tutorial.

## Optional approved art

In edit mode, place an approved **copy** as a direct child of `ServerStorage.FarmArt` (Folder). See [art-slots.md](art-slots.md) for exact names, scales, sockets, clearance requirements and axes. Missing slots use native parts. No code change or reinstall: restart Play. Nothing is fetched by ID. Leave `Crate` absent until a matching **empty** crate is approved; the egg-filled pilot would show false stock.

Use one Archivable static Model or MeshPart per slot, upright +Y, front +Z, axis-aligned, at 1 Blender unit per stud. No scripts, constraints, hidden helpers or extra collision bounds. Runtime clones are anchored, made noncolliding, uniformly scaled to the listed X width and positioned by bottom center. Keep similar proportions; sockets do not follow arbitrary shapes. Original instances stay untouched.

Keep the existing 13 Willow Lane copies as oriented in Studio version 12. For fresh imports verify visible fronts face Studio +Z, not merely that the pivot is aligned; see [art-slots.md](art-slots.md). With imported Coop and Nest, check that both hens rest on grass without perch bars, including after the second walks in. With imported OpenSign check that no extra phone caption covers the lettering. Missing slots still use native fallbacks.

With `Workspace.Scenery` present at Play start, verify ground and paths remain but native sphere trees, fence and flower dots do not. At 801 × 413 and desktop check the strip beyond the fence, the windmill, the top balance, nest labels near the path and sale/queue badges above the stall. The wider view reduces world-object size, not button dimensions. Tap the nest, hen, crate and sign; watch for clear sightlines to the three displayed eggs. Inspect the turning carrier’s basket and shopper’s egg, including their tilt in motion. Check that both seed packet and planted sprout sit on the soil.

## Build and verify in the cloud

With Python 3 and the Luau CLI (`luau`, `luau-compile`) on PATH:

```sh
python3 tests/run.py
python3 build.py install.luau
sha256sum install.luau
```

The tests compile the generated installer and gameplay sources, run the real economy and execute the installer and spawn lifecycle against mocks. With Lune 0.11.2 run `lune run tests/scene.luau` for art sockets and `lune run tests/layout.luau` for projected HUD clearances. These use Roblox-compatible instances and CFrame math with mocked Model bounds, pivot methods and camera projection. Tests do not validate Studio permissions, actual screen rendering, interactions, streaming or imported mesh fit.

The deterministic throughput check simulates immediate manual transfers for ten minutes after one minute of warm-up. Two hens and the base stand give 10 sales/min ($50). Either speed upgrade alone still averages 10: production builds a queue and faster shopping can drain it. Price alone gives $70/min; both throughput upgrades together give $75/min before price. Price wins steady-state single-upgrade earnings, not necessarily time to the next purchase with backlogged eggs. Keep provisional numbers for the unaided test.
