# Fulgens forest exploration: Flutter integration

## Files

| File | Source project | Frontend path |
|---|---|---|
| `fulgens_explorer.riv` | `exploration/explorer` | `assets/game/mascotAnimations/` |
| `forest_ambient.riv` (optional sway loops) | `exploration/forest_ambient` | `assets/game/forest/` |
| `forest_traversal_demo.riv` (optional demo, 8.6 MB) | `exploration/forest_demo` | `assets/game/forest/` |
| 21 forest PNGs (`forest_*.png`) | `assets/forest` | `assets/game/forest/` |

Rebuild a `.riv`: `cd exploration/<project>` then `rive . --publish` (writes `build/<name>.riv`).
`forest_demo/explorer.rml` and `forest_demo/assets/parts` are copies of the explorer project; after
editing `explorer/explorer.rml`, copy it into `forest_demo/` before republishing the demo.

## Mascot: artboard `FulgensExplorer` (512 x 640), state machine `ExplorationController`

**Ground anchor:** (256, 620) in artboard pixels = (0.5, 0.969) normalised: bottom centre between the feet.
Every animation keeps the feet on this point (hops lift off it and land back). Position and scale the
artboard by this point.

| Animation | Frames @ 60 fps | Playback | View |
|---|---|---|---|
| Explore_Idle | 240 (4 s) | loop | front |
| Explore_Tap | 72 (1.2 s) | one-shot → Idle | front |
| Explore_Start | 90 (1.5 s) | one-shot → Walk_Away | front → 3/4 → back |
| Walk_Away | 72 (1.2 s) | loop, in place | back |
| Explore_Curious | 180 (3 s) | one-shot → Walk_Away | back (3/4-back head turns) |
| Walk_Return | 72 (1.2 s) | loop, in place | front, holding the pouch |
| Explore_Arrival | 90 (1.5 s) | one-shot → Reward_Waiting | front |
| Reward_Waiting | 180 (3 s) | loop | front, presenting the pouch |
| Reward_Celebration | 180 (3 s) | one-shot → Idle | front |
| Carry_On / Carry_Off | 1 | Carry layer | pouch visibility |

**Controls:** use the view model `Explorer` (data binding) or the legacy inputs (same names, PascalCase).

| View model | Legacy input | Type | Accepted in |
|---|---|---|---|
| `tapMascot` | `TapMascot` | trigger | Explore_Idle |
| `startExploration` | `StartExploration` | trigger | Explore_Idle |
| `showCuriosity` | `ShowCuriosity` | trigger | Walk_Away |
| `beginReturn` | `BeginReturn` | trigger | Walk_Away, Explore_Curious |
| `arrivedHome` | `ArrivedHome` | trigger | Walk_Return |
| `collectGold` | `CollectGold` | trigger | Reward_Waiting |
| `carryingGold` | `CarryingGold` | boolean | any time (Carry layer) |

Triggers fired in any other state are ignored, so animations never overlap.
`carryingGold` shows the pouch when either control style is true and hides it when both are false.
Set it true before `beginReturn`, and false after `collectGold`. Reward_Celebration also pops the pouch
away at its start, so Flutter's gold particles can take over.

## 60-second trip (Flutter owns the timer, rewards, position, scale, camera, shadows, particles)

| Time | Rive | Flutter |
|---|---|---|
| 0-1.5 s | fire `startExploration` (Explore_Start) | keep the mascot at home |
| 1.5-7 s | Walk_Away loops | move the anchor along the path to the far point, scale down |
| 7-53 s | (optional) `showCuriosity` | hide the mascot or show a traversal; the timer runs |
| 53 s | set `carryingGold`=true, fire `beginReturn` | place the mascot at the far point |
| 53-58.5 s | Walk_Return loops | move the anchor toward the camera, scale up |
| 58.5 s | fire `arrivedHome` (Arrival, then Reward_Waiting) | stop at home |
| on tap | fire `collectGold`, then set `carryingGold`=false | gold particles, reward UI, berry and gold logic |

The return walk switches views instantly (no cross-fade), because the mascot is normally off screen at that moment.

## Path, perspective and depth (taken from the demo, phone portrait, normalised to the screen)

* Vanishing point of the forest path: (0.50, 0.485).
* Suggested anchor path (x, y → mascot scale, where 1.0 is about 28 % of screen height):
  (0.50, 0.957 → 1.00), (0.50, 0.885 → 0.85), (0.50, 0.795 → 0.66), (0.50, 0.760 → 0.58),
  (0.50, 0.727 → 0.52), (0.52, 0.664 → 0.42), (0.52, 0.592 → 0.32).
  For in-between points, interpolate the scale with y (closer to the vanishing point means smaller).
* Depth sort by ground y: objects whose base is lower on screen than the mascot's anchor draw in front
  of it. Swap the order at the frame where they cross; this is how the demo's bush occludes the mascot.
* Forward camera: scale each layer around the vanishing point; nearer layers grow faster.

| Layer | Content | Parallax factor (start values) |
|---|---|---|
| 0 | sky and distant atmosphere (`forest_sky_distant` / `forest_background`) | 0.05 |
| 1 | distant forest silhouettes (in the background plate) | 0.15 |
| 2 | background trees (`tree_small_01`, `tree_large_02` small) | 0.30 |
| 3 | ground and path (`forest_path` / background plate) | 0.15-0.30 |
| 4 | midground (`bush_*`, `berry_bush_*`, `rock_01`, `plant_01`) | 0.60 |
| 5 | Fulgens and depth-sorted objects (`tree_large_01`, the bush being passed) | 0.60-0.85 |
| 6 | near trees and leaves (`foreground_*`, `leaves_*`, `branch_01`) | 0.85-1.00 |

`forest_foreground_*` and `forest_leaves_*` are frame-edge pieces. Their cut edges are only hidden while
they sit at full size against the screen edges, so do not shrink them toward the vanishing point.

## Ambient sway (`forest_ambient.riv`)

Each artboard plays its loop from its default state machine `Ambient`:
TreeLarge01, TreeLarge02, TreeSmall01 (6-7.5 s, nearly still); Branch01 (6 s, pivot at the joint);
Bush01, Bush02, BerryBush01, BerryBush02, Plant01 (3.6-4.6 s, anchored at the base);
LeavesLeft, LeavesRight, LeavesLeft02, LeavesRight02 (4.2-5.4 s, pivot at the outer corner);
ForegroundLeft, ForegroundRight, ForegroundLeft02, ForegroundRight02 (7.6-8.2 s, a slight sway).
Each artboard's art is anchored at the same point as the matching PNG's base.

---

# Side-scrolling exploration cutscene (Forest, Snowy Mountains, Beach)

## Files

| File | Source project | Frontend path |
|---|---|---|
| `fulgens_explorer.riv` (front, back **and side** rig) | `exploration/explorer` | `assets/game/mascotAnimations/` |
| `forest_exploration.riv` | `exploration/forest_exploration` | `assets/game/exploration/forest/` |
| `mountain_exploration.riv` | `exploration/mountain_exploration` | `assets/game/exploration/mountain/` |
| `beach_exploration.riv` | `exploration/beach_exploration` | `assets/game/exploration/beach/` |
| `exploration_demo.riv` (Rive-only preview, 8.5 MB, not for the app) | `exploration/exploration_demo` | `assets/game/exploration/` |
| scenery PNG/JPG per biome and layer | `assets/biomes/<biome>/<layer>/` | `assets/game/exploration/<biome>/<layer>/` |
| layer table (widths, parallax, anchors) | `exploration/exploration_config.json` | |

None of these are listed in `pubspec.yaml` yet: the frontend lists assets file by file. Add the files you actually load.
`exploration_demo` holds copies of the other sources: run `exploration_demo/sync.sh` before republishing it.

## Composition (1080 x 1920 portrait)

Stack three layers in Flutter, bottom to top: **`<Biome>Back`**, **Fulgens**, **`<Biome>Front`**.
Both biome artboards are full-screen and transparent where empty, so they line up exactly.

* Fulgens: place `FulgensExplorer` (512 x 640) so its ground anchor **(256, 620)** lands on scene **(432, 1500)**
  (40 % across, 78 % down) at **scale 0.9** (about 22 % of the screen height).
* Ground: the walking surface starts at scene y 1238; feet sit at y 1500.
* Upper ~35 % sky and distant scenery, middle ~35 % background and midground, lower ~30 % ground and occluders.

| Layer | Content | Parallax | Artboard |
|---|---|---|---|
| L0 | sky gradient, sky clouds | 0.05 (forest woods 0.10) | Back |
| L1 | mountain ranges / ocean horizon (+ misty ridge 0.20 in the mountains) | 0.15 | Back |
| L2 | background trees / pines / palms (hazed) | 0.30 | Back |
| L3 | midground segments A-D (trees, bushes, rocks, berries, shells) | 0.60 | Back |
| L4 | ground strip | 1.00 | Back |
| L5 | small props on the walking plane, behind Fulgens | 1.00 | Back |
| — | **Fulgens** | (stays in place) | separate |
| L6 | near occluders: bushes over the legs, a near tree/pine/palm, rocks, leaves | 1.20 | Front |

## Scrolling

Each biome artboard has a view model **`Exploration`**:

* **`distance`** (number): total ground travel in scene px. Every layer computes `x = -((distance * parallax) mod W)`
  inside Rive (modulo range mappers), so scrolling is seamless, never resets, and runs forward or backward.
  **Production: turn `autoScroll` off and write `distance` every frame from Flutter.**
* **`autoScroll`** (boolean, default true): Rive scrolls by itself at the matching walk speed (preview / simple use).

Write the same `distance` to both Back and Front.

**Speed and sync:** at mascot scale 0.9, Explore_Walk's planted foot travels **95.04 scene px/s**
(105.6 px/s per unit of mascot scale; stride 57 px per step, 1.2 s per two-step cycle).
Advance `distance` by `95.04 x dt` while walking and the feet do not slide.
Ease the speed in over ~0.5 s when walking starts and out when it stops.
For the return trip, decrease `distance` (scroll right) while Fulgens faces left.

## Side-view animations (`FulgensExplorer`)

| Animation | Frames @ 60 | Playback | Notes |
|---|---|---|---|
| Explore_Walk | 72 (1.2 s) | loop, in place | right-facing two-step cycle, blink, ear and tail follow-through |
| Explore_HappyWalk | 72 | loop (blend) | Explore_Walk + Explore_HappyFace: open smile, squint, bigger tail wag, head bob |
| Explore_LookAround | 120 (2 s) | one-shot | stops, looks up into the trees, turns to the viewer, ear twitch, blink, walks on |
| Explore_Hop | 48 (0.8 s) | one-shot | crouch, hop, tucked legs, lands and walks on |
| Explore_RewardFound | 150 (2.5 s) | one-shot | stops, wide eyes, "o", leans in, hops and turns round, the pouch pops into its paws |
| Explore_ReturnWalk | 72 | loop (blend) | Explore_Walk + Explore_CarrySide: **left-facing**, carrying the pouch |
| Explore_Finish | 90 (1.5 s) | one-shot | stops, plants feet, turns to the viewer (side to front), presents the pouch, then Reward_Waiting |

The left-facing view is the side rig flipped (`SideFlip` scaleX -1). It has no text or asymmetric marking that a flip
would expose. Near and far limbs keep their draw order: when flipped, the near limbs still draw in front.

## Controls (`ExplorationController`): view model `Explorer` (camelCase) or legacy input (PascalCase)

New: `beginSideWalk` (trigger), `lookAround` (trigger), `hop` (trigger), `rewardFound` (trigger), `happyWalk` (boolean).
Existing: `tapMascot`, `startExploration`, `showCuriosity`, `beginReturn`, `arrivedHome`, `collectGold`, `carryingGold`.

```
Explore_Idle --startExploration--> Explore_Start --> Walk_Away (home screen, walks into the distance)
Walk_Away / Explore_Idle --beginSideWalk--> Explore_Walk                    (cut to the side-scrolling scene)
Explore_Walk --lookAround--> Explore_LookAround --> Explore_Walk
Explore_Walk --hop--> Explore_Hop --> Explore_Walk
Explore_Walk <--happyWalk true/false--> Explore_HappyWalk  (lookAround / hop / rewardFound also work from here)
Explore_Walk --rewardFound--> Explore_RewardFound --> Explore_ReturnWalk (left-facing, carrying)
Explore_ReturnWalk --beginReturn--> Walk_Return       (cut back to the home screen, walking toward the camera)
Explore_ReturnWalk --arrivedHome--> Explore_Finish --> Reward_Waiting  (if the trip ends inside the side scene)
Walk_Return --arrivedHome--> Explore_Arrival --> Reward_Waiting
Reward_Waiting --collectGold--> Reward_Celebration --> Explore_Idle
```

Set `carryingGold = true` **when you fire `rewardFound`** (the pouch pops in during the hop), and false after `collectGold`.

## Suggested 60-second timing (Flutter owns the timer)

| Time | Flutter | Rive |
|---|---|---|
| 0-3 s | home screen; shrink Fulgens along the path (see the first half of this file) | `startExploration` |
| ~3 s | cross-fade to the biome scene, ease `distance` speed up to 95 px/s | `beginSideWalk` |
| 3-45 s | keep scrolling; occasionally `lookAround` (pause the scroll for ~1.7 s), `hop`, `happyWalk` | |
| ~45 s | slow the scroll to 0 | `rewardFound` + `carryingGold=true` |
| ~47.5-55 s | scroll backward at 95 px/s | (Explore_ReturnWalk) |
| ~55 s | cross-fade to the home screen; Fulgens far up the path | `beginReturn` |
| 55-60 s | grow Fulgens toward home | `arrivedHome` at the end |
| after | wait for the tap | `collectGold`, later `carryingGold=false` |

## Mobile notes

* Biome files are 2.2-2.8 MB each; the mascot is 0.9 MB. Load only the current biome.
* Opaque backdrops are JPEG (forest distant woods, ocean band); anything with transparent edges stays PNG.
* Off-screen strip copies are still drawn by Rive; with 3 copies per layer the cost is small, but Flutter-side
  recycling of the PNGs is the lighter option if profiling shows overdraw.
* Snow, falling leaves, dust, sparkles, shadows and the UI are Flutter's (not baked into any `.riv`).
