# Jungle cosmetics (biome set 1–3)

Three equipment sets for the Fulgens explorer rig, four independent slots each (12 items):

| id | Set | Hat | Clothes | Pants | Boots |
|---|---|---|---|---|---|
| 1 | `leaf_scout` | green leaf cap, visor, two-leaf sprout | green leaf-print tunic, yellow neck scarf, brown belt + yellow buckle, scalloped leaf hem | light beige trousers, leaf knee patches | simple brown leather boots, tan cuff |
| 2 | `jungle_ranger` | tan safari (pith) hat, brown band, leaf badge | olive vest with 4 flap pockets over a tan short-sleeve shirt, orange scarf | olive cargo trousers, flap side pockets, brown belt + brass buckle | brown hiking boots, padded collar, cream laces, toe cap |
| 3 | `wild_guardian` | botanical crown: layered leaves on a leafy mound, three cream flowers | layered forest-green leaf cape, cream inner panel, gold flower clasp | dark green trousers, leaf knee patch, brown belt | brown boots with a green leaf cuff and a small flower |

## Where the real artwork lives

**The production artwork is vector** (Rive shapes, drawn by hand in the mascot's flat, outline-free palette),
inside `exploration/explorer/explorer.rml`. It is not raster: it stays sharp at any scale, deforms with
the rig's leg stretch / squash, and adds no image assets to the `.riv`.

The reference sheets in `assets/equipments/` (the generated "Jungle Mascot Cosmetic Sets" and
"Chibi Jungle Mascot Outfit Collection") were used only as design guides; no pixels were taken from them,
and the generated mascot in them is not used.

## The PNGs in this folder

`<set>/<slot>/<set>_<slot>_<view>.png` (36 files, `view` = `front` | `back` | `side`) are transparent
**as-worn renders** exported from the real rig at 2x (1024 x 1280 viewport of the 512 x 640 artboard):
the bare mascot and the mascot wearing exactly that one item are rendered at the same frame, and only the
changed pixels are kept. Use them for shop / inventory icons or documentation. They are cropped to the item,
so their size varies (roughly 300–570 px wide). Where a part of the mascot draws over the item on the rig,
the render has a matching gap (the paws over the pant hems in front/back, the near arm over the side tunic,
the far leg over the side trousers). Poses: front = `Explore_Idle` frame 1, back = `Walk_Away`,
side = `Explore_Walk` (right-facing).

`previews/` holds the verification contact sheets (see `exploration/INTEGRATION.md` → *Cosmetics: verification*).

## Components, attachment and draw order

Units are the rig's reference pixels under `Fit` (`Fit` scales them by 0.36 into the 512 x 640 artboard;
ground anchor (256, 620) = `Root`, feet on y = 0). Every component is a `Node` wrapper per slot and view
(`F_Hat`, `B_Hat`, ...) holding one child group per set (`F_Hat_LeafScout`, `F_Hat_JungleRanger`,
`F_Hat_WildGuardian`); each child's `opacity` is bound to the slot property through the "Is k" converter.
Wrapper ids: set *k*'s group id = wrapper id + *k* (e.g. `F_Hat` 0:2000 → Leaf Scout 0:2001).
Pivot = the attachment node's own pivot (components add no transform of their own), so they inherit its
translation, rotation, scale and every animation on it and its parents. First child draws on top.

| Brief's component | Node (wrapper id) | Attached to (pivot) | Local bounds x / y | Draw order |
|---|---|---|---|---|
| Hat front | `F_Hat` (0:2000) | `F_Head` (neck, (0,-590)) | ±284 (ranger ±382) / -790…-412 | after `F_Face`, before `F_HeadImage`: over head art, tuft and ears; under eyes/brows/mouth and the draw-ruled raised paws |
| Hat back | `B_Hat` (0:2100) | `B_Head` | ±284 (±382) / -790…-412 | first child: over fur head and ear backs |
| Hat side | `S_Hat` (0:2200) | `S_Head` | -264…+400 (visor/brim toward +x) | after `S_Face`, before `S_HeadImage` |
| Clothes front torso | `F_Clothes` (0:2010) | `FrontView` (moves with `Upper`) | ±262 / -618…-164 | under `F_Head` and `Pouch`, over `F_PantsWaist` and `F_Body` |
| Clothes back torso | `B_Clothes` (0:2110) | `BackView` | ±262 / -618…-164 | under `B_Tail` (tail stays in front) and `B_Head`, over `B_PantsWaist`, `B_Body` |
| Clothes side torso | `S_Clothes` (0:2210) | `S_Lean` (lean pivot) | ±212 / -618…-164 | under `S_Arm_Near` and `S_Pouch`, over `S_PantsWaist`, `S_ChestTuft`, `S_Body` |
| Sleeve front left / right | `F_Sleeve_L` (0:2030) / `F_Sleeve_R` (0:2040) | `F_Arm_L` / `F_Arm_R` (shoulder) | ±72 / -168…-8 | over the arm capsule, under the paw; arm (and sleeve) hang behind the body |
| Sleeve back left / right | `B_Sleeve_L` (0:2130) / `B_Sleeve_R` (0:2140) | `B_Arm_L` / `B_Arm_R` | ±72 / -168…-8 | same |
| Sleeve side near / far | `S_Sleeve_Near` (0:2230) / `S_Sleeve_Far` (0:2240) | `S_Arm_Near` / `S_Arm_Far` | ±72 / -150…+8 | over the arm capsule; far sleeve a shade darker |
| Pants waist front / back | `F_PantsWaist` (0:2020) / `B_PantsWaist` (0:2120) | `FrontView` / `BackView` | ±256 / -312…-176 | under the clothes torso, over the body |
| Pants waist side | `S_PantsWaist` (0:2220) | `S_Lean` | ±206 / -312…-176 | under `S_Clothes`, over the chest tuft and body |
| Pants leg left / right (front **and** back) | `PantsLeg_L` (0:2050) / `PantsLeg_R` (0:2060) | `Leg_L` / `Leg_R` (hip; follows the legs' `scaleY` stretch) | ±94 / -30…+161 | over the leg shape; the `Legs` group draws under `Upper`, so the waist covers the leg tops, and the boots (on the feet, drawn above the legs) cover the hems |
| Pants leg side near / far | `S_PantsLeg_Near` (0:2250) / `S_PantsLeg_Far` (0:2260) | `S_Leg_Near` / `S_Leg_Far` | ±82 / -30…+161 | after the foot node (boot on top), over the leg shape |
| Boot left / right (front **and** back) | `Boot_L` (0:2070) / `Boot_R` (0:2080) | `Foot_L` / `Foot_R` (follows their y / scale keys) | ±111 / -124…+58 | over the paw-foot shape; sole bottom y 57–58 = the paw's toe line, so ground contact is unchanged |
| Boot side near / far | `S_Boot_Near` (0:2270) / `S_Boot_Far` (0:2280) | `S_Foot_Near` / `S_Foot_Far` (heel-toe roll) | -80…+131 / -112…+52 | over the foot shape; toe toward +x; sole bottom y 51–52 = the paw's sole |

**Shared front/back legs.** The rig has one `Legs` group (feet + legs) for both the front and the back
view, so "front left leg" and "back left leg" (and the boots) are the same component, as the rig is
symmetrical. Left/right are screen-left/right, like every other part of the rig.

**Mirroring.** The left-facing side view is `SideFlip` scaleX -1 on the whole side rig, so the side
components need no mirrored copies. Front left/right pieces that differ (pocket, knee patch, leaf print)
are authored mirrored.

**One draw-rule change** to the existing rig: the forearm overlays `F_ArmFront_L/R` (shown while the paws
hold the pouch) were draw-ruled "above `F_Body`"; with clothes on they would have gone under the tunic.
They now sit "after `Bag`" (directly under the pouch, above the clothes): same result without clothes,
correct result with them. The bag shape got id 0:2090.

## Sitting rig (`scene.rml`, artboard `FulgensMascot`)

Its `Head` uses the same head art and transform as the explorer's `F_Head`, so the three hats are
attached there unchanged (`Hat` 0:950, groups 0:951–0:953, after the face features, before
`HeadImage`). The `Mascot` view model has the same four properties (`hatId` 0:930, `clothesId` 0:931,
`pantsId` 0:932, `bootsId` 0:933) with the same id meanings; only `hatId` is drawn there today.

## Adding a set (id 4, 5, ... e.g. a beach or snow set)

1. In `explorer.rml`, copy one `DataConverterFormula` "Is 3" to a new id (e.g. 0:1544), name it "Is 4",
   and change its two `operationValue="3"` tokens to `4`.
2. In each of the 23 wrappers above, add a group `<Node opacity="0" name="<Wrapper>_<SetName>" id="<wrapper id + 4>">`
   with `<DataBindContext sourcePathIds="0:1500-<slot property id>" propertyKey="18" converterId="<new converter>"/>`
   and its artwork, in the wrapper's local units (reuse an existing set's shapes as the size template).
   A set may fill only some slots: a slot with no group for that id simply shows nothing.
3. For the sitting rig, do the same in `scene.rml` (`Hat` wrapper, its own converter ids).
4. Verify (`rive . --verify`), check every view in the `CosmeticPreview` artboard, publish, re-sync the demo.

Wrapper ids step by 10 (0:2000, 0:2010, ...), so ids up to wrapper + 9 are free for sets 4–9.
