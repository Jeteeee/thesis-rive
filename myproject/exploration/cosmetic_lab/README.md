# cosmetic_lab: interactive cosmetic preview (not shipped)

```
cd myproject/exploration/cosmetic_lab
./sync.sh      # copy the current production rig (../explorer/explorer.rml + part images) into this project
rive .         # opens the CosmeticLab artboard (rive.yaml main: CosmeticLab)
```

- **Top left:** the three full sets, front view: Leaf Scout (1), Jungle Ranger (2), Wild Guardian (3).
- **Top right:** click controls.
  - **Animation:** Idle / Walk.
  - **All slots:** dresses every slot of the custom outfit at once.
  - **Hat / Clothes / Pants / Boots:** each row switches one slot independently: None, Leaf Scout, Ranger or Guardian. The highlighted button is the current value.
- **Bottom:** the custom outfit in four views: front, back, side facing right, and side facing left (carrying the pouch).
- **Idle mode:** the front plays `Explore_Idle`; the back and side views hold the first frame of their walk.
- **Walk mode:** the front plays `Walk_Return`, the back `Walk_Away`, and the side `Explore_Walk` (plus `Explore_CarrySide` on the left-facing view).

Every mascot is a nested instance of the production `FulgensExplorer` artboard, so the lab shows the real rig.
`lab.rml` is this project's only own source. `explorer.rml` here is a copy: edit the one in `../explorer`, then run `./sync.sh`.
Headless use: `rive . --commands`, then e.g. `pointer click@1231,236` (Hat → Ranger) and `screenshot <path>`.
Each `pointer click@x,y` goes at a button's centre. The columns are at x = 995 / 1113 / 1231 / 1349, and the rows at y = 130 (Animation), 180 (All slots), 236 (Hat), 284 (Clothes), 332 (Pants) and 380 (Boots).
