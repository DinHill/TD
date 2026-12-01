---
paths:
  - "src/client/UI/**"
  - "src/ReplicatedFirst/**"
---

# UI rules (React-lua + Charm)

## Structure

- `UI/App.luau` composes only: the HUD plus the one open screen from `SCREENS`.
- `UI/Screens/<Name>.luau`: a menu or the HUD. Split big screens into panels; **each panel reads
  its own atoms**, so a coin change re-renders one panel, not the whole HUD.
- `UI/Components/`: reusable, props-only pieces (Button, Slider, Toggle...). They never read atoms
  or call controllers - the one exception is `SoundController` for UI feedback sounds (clicks), so
  they live in one place. If a component is missing, add it there instead of inlining a one-off.
- One component per file, PascalCase file names.
- **One ScreenGui** (created in `App`). Never create another ScreenGui in a screen or controller.
  Use `ReactRoblox.createPortal` for world SurfaceGuis/BillboardGuis.

## Screen management

- `State.openScreen` is the single source of truth for which menu is open (`nil` = HUD only).
- Closed screens are **not mounted** - return nil, never `Visible = false`. Keep hooks above any
  early return.
- The HUD stays visible unless a full-screen menu needs it hidden.

## Data flow

- UI reads state with `ReactCharm.useAtom(State.x)` and calls controller methods for actions.
- UI never fires Blink events, never requires `Net`, never holds game logic or prices - controllers
  do that. Display values (costs, odds) come from shared formula modules so they match the server.
- Server-owned state shared by many screens → synced atoms. Fast-changing state with one consumer
  (combo counter, cast bar) → a controller signal + local `useState`.

## Style

- Colors, fonts, corner radius and sizes come from `UI/Theme.luau`. Never hard-code `Color3`, fonts
  or repeated sizes in screens. Ask before adding a new token family.
- Images come from `ReplicatedStorage.Shared.Data.Images` (`Images.CoinIcon`), never raw
  `rbxassetid://` strings - the module is preloaded during the loading screen.
- Every button goes through `Components/Button` (hover/press animation + click sound in one place).
- Animate with ReactSpring inside React, not TweenService.

## Responsive (phone, tablet, PC, console)

- **Scale over Offset** for size and position; use `AnchorPoint` for centering.
- The ScreenGui uses `ScreenInsets = CoreUISafeInsets`, so Scale positions already avoid the Roblox
  top bar and phone notches. Don't add offsets to dodge the top bar.
- `UIAspectRatioConstraint` for fixed proportions; `UISizeConstraint` for min/max.
- Text: `TextScaled = true` + `UITextSizeConstraint` (min/max).
- **Gotcha**: with `UIAspectRatioConstraint` + `DominantAxis = Width`, the height scale is ignored
  every frame - change the width scale to resize.
- Touch targets big enough for thumbs; check with the device simulator (`roblox-studio` skill).
- Every interactive element must work with gamepad selection (GuiNavigation is enabled in the
  client entry). Buttons react to `SelectionGained`/`SelectionLost` like hover; see
  `Components/Slider` for a value changed with the D-pad.
- Set `BackgroundTransparency` on text labels deliberately (default is an opaque white box).

## Avoid

- Hard-coded colors, fonts, asset ids, key names.
- Business logic or remotes in components.
- Mounting hidden screens.
- Offset-only layouts or PC-only designs.
- Giant screen files - split into panels and components.
