# OpenTTD for PlayStation Vita (PCH-1000 OLED)

Modern port of upstream **OpenTTD (17.0-dev, SDL3)** to the **PlayStation Vita**, featuring native **960 × 544 OLED** output, full **gamepad & dual-touchscreen support**, and an **in-game control remapping menu** (including optional, unbound-by-default rear touchpad support).

## Workspace Layout

```text
openttdvita/
├── openttd/                        # Upstream OpenTTD source (git branch: psvita)
├── toolchain/
│   ├── vdpm/                       # VitaSDK package manager repository
│   └── vitasdk/                    # Installed VitaSDK toolchain & Vita libraries (gitignored)
├── vita/
│   ├── vita-package.cmake          # SELF + PARAM.SFO + VPK packaging rules
│   └── sce_sys/                    # 8-bit indexed LiveArea assets & template.xml
├── scripts/
│   ├── setup-vitasdk.sh            # Bootstrap VitaSDK and install Vita libraries via vdpm
│   ├── generate-livearea.py        # Regenerate 8-bit indexed LiveArea PNG assets
│   ├── build-host-tools.sh         # Build native strgen / settingsgen tools
│   ├── build-vita.sh               # Cross-compile OpenTTD and build openttd.vpk
│   └── build-macos-tests.sh        # Build and run Catch2 controller unit tests on macOS
├── docs/
│   └── controller-and-port-design.md  # Architecture & prior art notes
└── build/                          # Out-of-source build artifacts (gitignored)
    ├── host-tools/                 # Native host strgen & settingsgen
    ├── vita/                       # PS Vita build + openttd.vpk
    └── macos/                      # Native macOS build & test runner
```

## Features

- **Native PCH-1000 OLED Display (`960 × 544`)**: Locked to native 544p fullscreen with direct `ABGR8888` (`ColourRGBA`) framebuffer rendering (zero color-swapping overhead, accurate OLED colors).
- **In-Game Control Remapping Menu (`Controls`)**:
  - Accessible from the **Main Menu -> Controls** and **In-Game Toolbar -> Settings -> Controls...**
  - **Buttons tab**: Remap any physical Vita button (`Cross`, `Circle`, `Square`, `Triangle`, `L`, `R`, `D-Pad`, `Start`, `Select`, plus external `L2`/`R2`/`L3`/`R3`) to 30+ OpenTTD actions, with interactive **Press Button to Select** detection and live input monitor.
  - **Sticks tab**: Configure Left & Right analog stick modes (`Move Cursor`, `Pan Map`, `Zoom / Scroll`, `Disabled`), cursor speed, map pan speed, radial deadzone, and Y-axis inversion.
  - **Front Touch tab**: Choose between **Direct Touch (Absolute)** (default), **Touchpad (Indirect Cursor)**, or **Disabled**, with sensitivity slider and gesture toggles (tap-to-click, 2-finger right-click, 2-finger pinch-to-zoom).
  - **Rear Touch tab**: **Disabled / Unbound by default** so resting fingers on the back of the Vita never trigger accidental input. Optionally enable **4-Zone Virtual Buttons** (`Top-Left / L2`, `Top-Right / R2`, `Bottom-Left / L3`, `Bottom-Right / R3`, each individually remappable), **Touchpad (Cursor)**, or **Pan Map**.
  - Saved automatically to `ux0:data/OpenTTD/controller.cfg`.
- **PS Vita System Integration**:
  - Personal data, saves, configs, and downloaded NewGRFs stored in `ux0:data/OpenTTD/`.
  - Bundled languages, baseset metadata, AI/GS scripts packaged inside `app0:` in `openttd.vpk`.
  - Requests max safe Vita clocks (`444 MHz ARM / 222 MHz Bus / 222 MHz GPU`) and initializes `SceNet` / `libcurl` for online content (BaNaNaS) and multiplayer.
  - Native PS Vita On-Screen Keyboard (`SceImeDialog`) via SDL3 text input, plus OpenTTD's built-in OSK.

## Default Controls (All Remappable In-Game)

| Input | Default Action |
|---|---|
| Left Analog Stick | Move Cursor |
| Right Analog Stick | Pan Map |
| D-Pad | Pan Map (Up / Down / Left / Right) |
| Cross (✕) | Left Click / Drag |
| Circle (◯) | Right Click / Scroll |
| Square (□) | Zoom In / Scroll Up |
| Triangle (△) | Zoom Out / Scroll Down |
| L Trigger | Hold Shift Modifier (cost estimate / fast pan) |
| R Trigger | Hold Ctrl Modifier (shared orders / auto-signals / join stations) |
| Start | Pause / Unpause |
| Select | Escape / Cancel Tool |
| Front Touchscreen | Direct Touch Mode (tap/drag directly, 2-finger drag = pan map, 2-finger tap = right click; switchable to Touchpad mode in-game) |
| Rear Touchpad | **Disabled (Unbound by default)** |

## Building from Source

```bash
# 1. Install VitaSDK + libraries (already done in this workspace)
./scripts/setup-vitasdk.sh

# 2. Cross-compile OpenTTD and build build/vita/openttd.vpk
./scripts/build-vita.sh

# 3. (Optional) Build and run native Catch2 unit tests on macOS
./scripts/build-macos-tests.sh
```

## Installing on PS Vita

1. Transfer `build/vita/openttd.vpk` to your PS Vita and install it with **VitaShell**.
2. OpenTTD needs a graphics baseset (such as **OpenGFX**) to play:
   - Either let OpenTTD download OpenGFX automatically on first boot over Wi-Fi via its built-in bootstrapper, **or**
   - Copy OpenGFX (and optionally OpenSFX / OpenMSX) into `ux0:data/OpenTTD/baseset/`.
3. Launch **OpenTTD** from LiveArea!
