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

# Cosmetics: modular jungle equipment (hat, clothes, pants, boots)

One rig, one state machine, shared animations. Four independent number properties on the existing
`Explorer` view model choose what Fulgens wears. Every front / back / side piece of a slot follows the
same property, so the selection survives every state change, view change and the left-facing mirror.
Rive only draws; owning, levelling, stats, costs and saving are Flutter's.

## View model properties (added to `Explorer`; existing properties unchanged)

| Property | Type | Default | Values |
|---|---|---|---|
| `hatId` | number | 0 | 0 none, 1 Leaf Scout, 2 Jungle Ranger, 3 Wild Guardian |
| `clothesId` | number | 0 | same |
| `pantsId` | number | 0 | same |
| `bootsId` | number | 0 | same |

* 4 and up are reserved for future (biome) sets; an id with no artwork shows nothing for that slot.
  Send whole numbers (the visibility formula is exact only for integers; 1.5 would draw two sets at 50 %).
* There are no legacy (non-data-binding) inputs for these: use data binding.
* A change applies on the next frame without restarting or retriggering anything: no transition reads the
  cosmetics, and the bound property only drives opacity.
* Mixed sets are fine: `{hatId: 1, clothesId: 3, pantsId: 2, bootsId: 1}` = Leaf Scout hat, Wild Guardian
  clothes, Jungle Ranger pants, Leaf Scout boots (verified, see below).
* The sitting rig (`FulgensMascot` in `scene.rml`, view model `Mascot`) has the same four properties with the
  same meanings. It draws **hats only**; the other three are accepted so one appearance object can be pushed
  to both rigs.

## Flutter (verified against the frontend's lockfile: `rive 0.14.11`, `rive_native 0.1.11`)

The frontend already loads `.riv` files with `FileLoader` + `RiveWidgetBuilder`. Add `dataBind:` to get the
`Explorer` instance, then write the numbers. `DataBind.auto()` binds the file's exported default instance
(`Default`, all slots 0); `RiveWidgetBuilder` disposes that instance together with its controller.

```dart
import 'package:rive/rive.dart';

/// Appearance only. Ownership, levels and stats stay in your game state.
class FulgensAppearance {
  const FulgensAppearance({this.hat = 0, this.clothes = 0, this.pants = 0, this.boots = 0});
  final int hat, clothes, pants, boots;
}

class ExplorerMascot extends StatefulWidget {
  const ExplorerMascot({super.key, required this.appearance});
  final FulgensAppearance appearance;
  @override
  State<ExplorerMascot> createState() => _ExplorerMascotState();
}

class _ExplorerMascotState extends State<ExplorerMascot> {
  late final FileLoader _loader = FileLoader.fromAsset(
    'assets/game/mascotAnimations/fulgens_explorer.riv',
    riveFactory: Factory.rive,
  );
  ViewModelInstance? _vm;

  void _apply(FulgensAppearance a) {
    final vm = _vm;
    if (vm == null) return;
    vm.number('hatId')?.value = a.hat.toDouble();
    vm.number('clothesId')?.value = a.clothes.toDouble();
    vm.number('pantsId')?.value = a.pants.toDouble();
    vm.number('bootsId')?.value = a.boots.toDouble();
  }

  // Exploration controls use the same instance, e.g. _vm?.trigger('startExploration')?.trigger();

  @override
  void didUpdateWidget(ExplorerMascot old) {
    super.didUpdateWidget(old);
    _apply(widget.appearance); // runtime switching: safe mid-animation
  }

  @override
  void dispose() {
    _loader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RiveWidgetBuilder(
        fileLoader: _loader,
        artboardSelector: ArtboardSelector.byName('FulgensExplorer'),
        stateMachineSelector: StateMachineSelector.byName('ExplorationController'),
        dataBind: DataBind.auto(),
        onLoaded: (state) {
          _vm = state.viewModelInstance;
          _apply(widget.appearance);
        },
        builder: (_, state) => switch (state) {
          RiveLoaded(:final controller) => RiveWidget(controller: controller, fit: Fit.contain),
          RiveFailed(:final error) => Text('Mascot failed: $error'),
          _ => const SizedBox.shrink(),
        },
      );
}
```

API used (read from the installed package source, not tested in a running app): `RiveWidgetBuilder.dataBind`,
`DataBind.auto()`, `RiveLoaded.viewModelInstance`, `ViewModelInstance.number(path)` → `ViewModelInstanceNumber`
(`double value` setter), `ViewModelInstance.trigger(path)?.trigger()`, `ArtboardSelector.byName`,
`StateMachineSelector.byName`. Select the artboard by name: the file now also contains the `CosmeticPreview`
test artboard.

### Flutter-side rules (not in Rive)

* Equipped ids (what Fulgens wears) and owned items are separate. A child may wear any **owned** item;
  stats come from the strongest **owned** item per slot, not from what is worn. Compute that in Dart and
  push only the four worn ids to Rive.
* Persist the four ids with the child's profile and apply them in `onLoaded`, so the mascot never shows
  undressed first.
* Gold / berry costs, levels and income never reach the `.riv`.

## Assets and attachment conventions

`assets/cosmetics/jungle/README.md` documents every component: node name and id, attachment transform,
local bounds, draw order, and how to add a set. Summary:

* Artwork is hand-drawn Rive vector inside `explorer.rml` (flat, outline-free, the mascot's palette).
  Transparent as-worn PNGs of every set / slot / view (36) are exported to
  `assets/cosmetics/jungle/<set>/<slot>/<set>_<slot>_<view>.png` for shop icons.
* 23 attachment wrappers: hats on `F_Head` / `B_Head` / `S_Head`; torsos in `FrontView` / `BackView` / `S_Lean`;
  sleeves on all six arm nodes (`F_Arm_L/R`, `B_Arm_L/R`, `S_Arm_Near/Far`); pants waists beside the torsos;
  pant legs on `Leg_L/R` (shared by front and back) and `S_Leg_Near/Far`; boots on `Foot_L/R` and
  `S_Foot_Near/Far`. Boot soles sit on the paws' original contact line; the ground anchor did not move.
* Visibility: `DataConverterFormula` "Is k" = `max(0, 1 - max(id - k, k - id))` (0:1541-0:1543), shared by
  every group of set k. A new set = one more converter + one group per wrapper.

## Preview / test harness: artboard `CosmeticPreview` (2048 x 700, in `explorer.rml`)

Four placements of the one `FulgensExplorer` rig: front `Explore_Idle`, back `Walk_Away`, side `Explore_Walk`,
and the left-facing side walk (`Explore_Walk` + `Explore_CarrySide`). All four are bound to one `Explorer`
instance (`CosmeticPreview.explorer` → instance `Preview`, Leaf Scout by default), so one change re-dresses
every view while they keep animating: 4^4 = 256 combinations, one artboard. Headless:

```
cd exploration/explorer
rive . --commands
artboard CosmeticPreview
data explorer/hatId=1
data explorer/clothesId=3
data explorer/pantsId=2
data explorer/bootsId=1
advance 400ms
screenshot preview.png
```

The `rive .` previewer always opens the project's `main` artboard (`FulgensExplorer`) and has no artboard picker.
For visual testing, use the separate preview project **`exploration/cosmetic_lab`**: run `./sync.sh`, then `rive .`.
It opens the interactive `CosmeticLab` artboard, which has:

* the three full sets side by side;
* click buttons per slot (plus an all-slots row);
* an Idle / Walk toggle;
* the custom outfit in front, back, side-right and side-left views.

See its README. It reads the presets `LeafScout` / `JungleRanger` / `WildGuardian` (Explorer instances 0:3511–0:3513,
all four slots = 1 / 2 / 3). The `Default` instance is still all zeros.
To test against the full state machine headless, use the main artboard and `data hatId=2` etc.

## Publishing

```
rive login                                   # once per machine (opens a browser approval)
cd exploration/explorer && rive . --publish  # build/fulgens_explorer.riv -> frontend assets/game/mascotAnimations/
cd ../exploration_demo && ./sync.sh && rive . --publish
cd ../.. && rive . --publish                 # sitting rig (scene.rml), if its .riv is shipped
```

## Cosmetics: verification (headless renders of the real rig, 2026-12-02)

Contact sheets: `assets/cosmetics/jungle/previews/`.

* **Every state, every set.** The state machine was driven through Idle, Tap, Start (front → back), Walk_Away,
  Curious, Walk_Return, Arrival, Reward_Waiting (pouch), Reward_Celebration, Explore_Walk, HappyWalk,
  LookAround, Hop, RewardFound (right → left flip), ReturnWalk (left-facing) and Finish (side → front):
  32 frames per run, one run per set (1,1,1,1 / 2,2,2,2 / 3,3,3,3). Every state was reached. Items stayed on
  their body part through head turns and bob, arm swing, leg stretch, heel-toe roll, hop squash and the mirror.
  The pouch stays above the clothes, the forearms holding it draw over the tunic, and raised paws pass in front of hats.
* **Mixed and partial.** `1,3,2,1`, `0,2,0,3`, `3,0,1,0` in all four preview views: each slot shows its own set.
* **No restart on change.** Wearing a full set, then setting all four ids to 0 mid-animation (during Walk_Away
  and Explore_Walk), gives frames pixel-identical to a run that wore nothing: pose and timing are untouched.
* **Existing look unchanged.** With all ids 0, idle, tap, side walk and back walk are pixel-identical to the
  previous rig; the sitting rig's idle, celebrate and scratch-head likewise.
* `rive . --verify` and `rive inspect` are clean for `explorer`, `exploration_demo` and the root project.

### Known limitations

* Front and back views share the legs and feet, so trousers and boots look the same from both sides.
* As-worn PNGs have gaps where the rig draws over the item (paws over pant hems, near arm over the side tunic).
* Explore_Idle's breathing scales only the body image (up to 1.9 %); the tunics are drawn wide enough that no
  fur shows, but they do not breathe with it.
* Sitting rig: hats only (its pose needs its own garment artwork); during `celebrate` the jump brings the top
  of a hat to the edge of the 512 x 512 artboard.
* The biome demos play `Explore_Walk` without a view model, so the demo mascots are undressed (ids 0).
* The equipment is a hand-drawn simplification of the reference sheets in flat shapes, not a pixel match.
