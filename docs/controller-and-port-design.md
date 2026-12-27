# OpenTTD PS Vita Port & Remappable Controller/Touch Architecture

## 1. Prior Art & Existing Implementations

Upstream OpenTTD (currently **17.0-dev**, migrated from SDL2 to **SDL3**) is designed exclusively for mouse and keyboard input and does not ship native gamepad or multi-touch support.

Community solutions that exist elsewhere:
1. **`angguss/OpenTTD-vita` (and `rsn8887`'s v0.3 enhancements / Nintendo Switch `rsn8887/openttd`)**
   - Built on older OpenTTD 1.8/1.9 with SDL2.
   - Hardcoded Vita bindings: Left stick = mouse cursor, Right stick / D-pad = map pan, Cross/R = left click, Circle/L = right click, Square = zoom in, Triangle = zoom out, Front touch = indirect laptop touchpad (1-finger move/tap, 2-finger right-click/drag).
   - No in-game remapping UI, no configurable rear touchpad bindings, outdated OpenTTD codebase.
2. **`steffhip/openttd-controller-preload`**
   - Linux `LD_PRELOAD` wrapper that intercepts SDL calls and translates gamepad input into synthetic keyboard/mouse events. Not applicable to PS Vita static homebrew binaries and has no in-game UI.
3. **External OS Mappers (Steam Input / AntiMicroX / JoyToKey)**
   - Desktop/Steam Deck workarounds outside the game engine.

## 2. Target Hardware: PS Vita PCH-1000 (OLED Model)

- **Native Display:** `960 × 544` (16:9), 32-bit `SCE_DISPLAY_PIXELFORMAT_A8B8G8R8` (`SDL_PIXELFORMAT_ABGR8888` / little-endian `RGBA32`).
- **Graphics Colour Order:** Upstream OpenTTD uses `ColourBGRA` on little-endian platforms and `ColourRGBA` on Emscripten. On `__vita__`, we select `ColourRGBA` so the 32bpp blitter writes directly into SDL3's `VITA_CreateWindowFramebuffer` (`ABGR8888`) with zero color-swapping overhead and accurate OLED colors.
- **Display Lock:** `SDL_HINT_VITA_RESOLUTION="544"`, default resolution `960 × 544`, fullscreen mode, single native resolution listed on Vita.
- **Performance & Memory:**
  - `_newlib_heap_size_user = 220 * 1024 * 1024` (220 MiB heap, leaving ample memory for SceGxm/framebuffer/threads/SceNet/IME).
  - Request maximum safe Vita clocks (`444 MHz ARM`, `222 MHz Bus`, `222 MHz GPU`, `166 MHz Xbar`) via `scePowerSet*ClockFrequency`.
- **Filesystem Paths:**
  - Personal/save/config dir: `ux0:data/OpenTTD/` (`openttd.cfg`, `controller.cfg`, `hotkeys.cfg`, `save/`, `baseset/`, `newgrf/`, `content_download/`).
  - Bundled read-only game data inside VPK: `app0:` (`lang/`, `baseset/`, `ai/`, `game/`, `docs/`).

## 3. Native SDL3 Controller & Dual-Touch Architecture

VitaSDK (2026.08) ships **SDL3 3.4.22** with native Vita backends:
- `VITA_JoystickDriver` / `SDL_Gamepad` for physical buttons & dual analog sticks
- `VITA_InitTouch` / `VITA_PollTouch` exposing:
  - **Front Touchscreen**: `touchID = 1` (`SDL_TOUCH_DEVICE_DIRECT`)
  - **Rear Touchpad**: `touchID = 2` (`SDL_TOUCH_DEVICE_INDIRECT_ABSOLUTE`)
- Native Vita On-Screen Keyboard (`SceImeDialog`) via `SDL_StartTextInput()`
- Native Vita audio via `SDL_OpenAudioDeviceStream()`

We disable SDL's synthetic touch-to-mouse translation (`SDL_HINT_TOUCH_MOUSE_EVENTS="0"`) so OpenTTD owns full, configurable control over both touch panels independently.

### Core Modules Added to OpenTTD

| File | Responsibility |
|---|---|
| `src/controller.h` / `src/controller.cpp` | Platform-agnostic `ControllerManager` & `ControllerConfig`: SDL3 gamepad hotplug/polling, sub-pixel analog cursor + map panning, front touchscreen gesture engine (Touchpad / Direct / Disabled), rear touchpad engine (Disabled / 4-Zone Virtual Buttons / Touchpad / Pan Map), action dispatcher into OpenTTD's mouse/viewport/modifier/hotkey systems, INI persistence (`controller.cfg`). |
| `src/controller_gui.cpp` / `src/widgets/controller_widget.h` | Native in-game **Controller & Touch Controls** window (`WindowClass::ControllerSettings`) with 4 tabs (`Buttons`, `Sticks`, `Front Touch`, `Rear Touch`), interactive press-to-detect button binding, per-input action dropdowns, sensitivity/deadzone sliders, live save & reset to defaults. |
| `src/video/sdl3_v.cpp` / `src/video/sdl3_default_v.cpp` | Integrates `ControllerManager` into SDL3 init, `PollEvent()`, `InputLoop()`, and `Tick()` (realtime delta for smooth 60 FPS analog cursor & pan), sets Vita `960×544` OLED hints. |
| `src/tests/controller.cpp` | Catch2 unit tests verifying defaults (including rear touch unbound by default), INI persistence round-trip, analog deadzone/curve math, rear 4-zone hit-testing, and front touch gesture transitions. |

### Default PS Vita Controls (All Remappable In-Game)

- **Left Analog Stick:** Move Cursor (smooth quadratic curve + configurable deadzone & speed)
- **Right Analog Stick:** Pan Map (analog viewport scroll)
- **D-Pad:** Pan Map (Up/Down/Left/Right)
- **Cross (✕):** Left Click (holdable for drag-build & window dragging)
- **Circle (◯):** Right Click (holdable for tooltips & right-drag map scroll)
- **Square (□):** Zoom In
- **Triangle (△):** Zoom Out
- **R Trigger:** Ctrl Modifier (hold for shared orders, auto-signals, station joining)
- **L Trigger:** Shift Modifier (hold for cost estimation & fast pan)
- **Start:** Pause
- **Select:** Escape / Cancel Tool
- **Front Touchscreen:** Touchpad mode (1-finger slide = cursor, tap = left click, 2-finger tap = right click, 2-finger drag = left drag, 2-finger pinch = zoom). Switchable in-game to Direct Touch or Disabled.
- **Rear Touchpad:** **Disabled / Unbound by default** (mode = `Disabled`, all 4 rear zones = `Unbound`). Configurable in-game to `4-Zone Virtual Buttons` (Top-Left / Top-Right / Bottom-Left / Bottom-Right, each independently bindable to any action), `Touchpad (Cursor)`, or `Pan Map`.
