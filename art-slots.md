# Willow Lane • first playable art sockets

Source: `src/Art.luau` (slots, sizing, clones), `src/Scene.luau` (placement and motion), `src/Client.luau` (fixed player view). Provide one static GLB per named piece. Only approved copies in `ServerStorage.FarmArt.<Name>` are used; names below are case-sensitive direct children. Studio import, approval and placement of source copies belong to ROBL-1, not the installer.

## Shared convention

All tuples are **Roblox Studio X, Y, Z studs**, +Y up, **+Z front** toward the fixed camera, +X screen-right. This describes visible geometry in Studio, not a raw GLB axis or a pivot’s LookVector. Author at one Blender unit per stud, then verify size and facing after import. From +Z looking toward −Z, the sign should read normally, the coop ramp should point toward you and the stand counter should be in front of the canopy.

The first Willow Lane imports faced −Z in Studio. All 13 stored `FarmArt` copies were turned 180° around world Y for version 12. **Do not turn those copies again.** For a fresh import only, inspect the geometry and turn the stored copy 180° around Y if it faces away. Do not mirror or change scale. Runtime applies no corrective turn.

Every slot uses the **bottom center of its entire axis-aligned bounding box** as origin, including hats, ramps, lettering, hangers etc. Center the visible geometry accordingly. Runtime recalculates this pivot; do not depend on custom origins or attachments. Local offsets below are from that origin to the child’s bottom center. Parent rotation carries the child with it.

Supply a static Archivable Model or MeshPart, axis-aligned, no scripts, hidden helpers, cameras, collisions, constraints or animation. Clones are scaled **uniformly to X width only**, never squashed. Heights and depths are target envelopes after scaling, not additional forced scales. No pre-attached eggs, NPC props, signs, hens, nests or crops. Missing slots use native placeholders. Placement below uses farm coordinates: add 300 to world Y only.

## Poultry

| Name | X × Y × Z | Placement / interface |
| --- | --- | --- |
| Coop | 7.19 × 8.51 × 8.72 | One shared backdrop at (−12,0,−13.5), ramp included facing +Z, front edge −9.14. No baked perch, hen or nest. |
| Hen | 2.70 × 2.61 × 2.06 | Feet at (−18,0,−8) and (−6,0,−8) with imported Coop and Nest; Y 0.70 on fallback perches otherwise. Keep feet within ±0.55 Z. Second walks in from screen right. |
| Nest | 5 × 1.28 × 3.22 | Ground at (−18,0,−4) and (−6,0,−4). Straw rim may reach 1.28; seating surface **Y 0.88**. Keep egg row free of straw above this plane within ±1.67 X and ±0.48 Z. |
| Egg | 0.91 × 1.16 × 0.91 | Upright. Nest sockets (−1.17,0.88,0), (0,0.88,0), (+1.17,0.88,0). Same single reusable egg everywhere. |

Each fallback perch is 5.4 × 0.7 × 1.1, centered at the hen X/Z. Do not enlarge the coop to span both.

## Roadside

| Name | X × Y × Z | Placement / interface |
| --- | --- | --- |
| Stand | 9.10 × 9.58 × 6.34 | Ground at (12,0,−6). Counter **Y 3.10**. Support the full crate footprint X ±2.0, Z 0.59…2.73. Keep X ±2.1, Z 0.54…2.78 clear above counter, including the awning: camera looks steeply down from +Z. Rear canopy can use Z −3.17…0.5; posts outside X ±2.1. |
| OpenSign | 3.89 × 2.19 × 0.48 | Separate, including hangers. Stand-local (0,4.81,0.25), top Y 7.00. Provide mounting beam at Y 7.00; keep X ±1.95, Z 0.01…0.49 clear below it. Face lettering +Z. No lettering baked into Stand. |
| Crate | 4 × ~1 × 2.14 max | **EMPTY** open crate at Stand-local (0,3.10,1.66). Do not use the egg-filled pilot. Base/liner top Y 0.50, clear interior X ±1.61 and Z ±0.46 above liner. |

Crate egg bases are (−1.15,0.50,0), (0,0.50,0), (+1.15,0.50,0), i.e. Stand-local X −1.15/0/+1.15, Y 3.60, Z 1.66. Three display positions maximum; numeric count is independent.

## People and planting

| Name | X × Y × Z | Placement / interface |
| --- | --- | --- |
| Carrier | 2.70 × 4.34 × 2.40 | Empty hands. Basket bottom at Carrier-local (0,1.20,1.20). Hands meet sides near X ±1, Y 1.75. Keep torso behind Z 0.55 there. |
| Basket | 2 × ~1.2 × 1.28 | Empty, used for hiring and carrying. Egg base Basket-local (0,0.62,0). Keep central ±0.46 X/Z clear above 0.62, including handles. |
| Shopper | 2.70 × ~4.34 × 2.40 | Empty hand. Egg base Shopper-local (−0.65,1.70,0.96); palm below base, clear ±0.46 around egg axis. |
| Patch | 8 × 0.5 × 5 | Bare soil at (12,0,9), flat center Y 0.5. |
| Seed | 2.10 × 2.60 × ~0.5 | Upright carrot seed packet at Patch-local (0,0.50,0), removed at planting. |
| Sprout | 1.60 × ~1.5 × ~0.8 | Separate planted marker replacing packet at Patch-local (0,0.50,0); no growth. |

Moving props use the **final local CFrame chain**, including bounce, yaw and roll: Carrier → Basket → Egg; Shopper → Egg. Do not bake a world-facing compensation into any prop. Check the empty and loaded states from the fixed camera, especially between counter and awning and during turns.
