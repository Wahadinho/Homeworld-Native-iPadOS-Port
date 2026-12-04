# 🎮 Part 3: Multi-Touch Gestures & Tactical HUD Reference

This document provides a complete reference for the custom multi-touch gesture mapping and the OpenGL on-screen tactical HUD designed for playing **Homeworld (1999)** natively on iPadOS.

---

## 👆 Multi-Touch Gestures

| Gesture | Desktop Equivalent | In-Game Action |
| :--- | :--- | :--- |
| **1-Finger Tap** | Left-Click | Select unit, confirm Move disc destination, or interact with UI menus. |
| **1-Finger Drag** | Left-Click + Drag | Bandbox fleet selection *(switches to 1:1 camera pan when **PAN** mode is toggled on)*. |
| **1-Finger Long-Press** (`350 ms`) | `M` Key | Opens the 3D **Move** disc without clearing the currently selected ships. |
| **1-Finger Double-Tap** | Right-Click | Context action (attack target, harvest resource, or dock). |
| **2-Finger Drag** | Right-Click + Drag | Locked 1:1 3D camera orbit rotation around the focal point. |
| **2-Finger Pinch / Spread** | Mouse Scroll Wheel | Locked analog camera zoom out (pinch) and zoom in (spread). |
| **3-Finger Drag** | Middle-Click / Arrow Pan | Direct horizontal camera pan across the tactical map. |

---

## 🖥️ On-Screen Tactical HUD Layout

The custom OpenGL HUD overlay maps essential keyboard shortcuts and fleet controls onto ergonomically positioned screen zones within the `1180x820` UI coordinate space:

```mermaid
flowchart TB
    subgraph Screen["📱 iPad Landscape Tactical HUD (1180x820 UI Space)"]
        direction TB
        subgraph TopRow["Top Screen Edge"]
            direction LR
            TL["↖️ Top-Left (y=92)\n• ESC / MENU (Pin Taskbar)\n• Control Groups 1–10 Drawer"]
            TC["⬆️ Top-Center\n• Row 1: Formations (DELTA → CUSTOM)\n• Row 2: Tactics (EVASIVE / NEUTRAL / AGGRESSIVE)"]
        end

        subgraph MidRow["Center & Right Edge"]
            direction LR
            Center["🌌 3D Tactical Space Viewport\n(Multi-Touch Selection, Orbit, Zoom & Move Disc)"]
            RE["➡️ Right Edge (Centered)\n• View: FOCUS, SENSORS, OVERLAY\n• Prod: BUILD, RESEARCH, LAUNCH, DOCK\n• Fleet: GUARD, HARVEST, SPECIAL, HYPER, STOP"]
        end

        subgraph BotRow["Bottom Screen Edge"]
            direction LR
            BL["↙️ Bottom-Left (92 px margin)\n• MOVE (M)\n• SHIFT (3D Z-Axis / Multi-Select)\n• PAN (1-Finger Pan Toggle)"]
        end

        TopRow ~~~ MidRow ~~~ BotRow
    end
```

### HUD Zone Reference

#### 1. Top-Left (`y=92`)
* **`ESC`**: Opens the system/pause menu or cancels active commands.
* **`MENU`**: Pins or unpins the classic bottom Homeworld taskbar.
* **`1–10` Control Group Drawer**:
  * **Tap** a number (`1`–`0`) to select that fleet group.
  * **Long-press** (`380 ms`) any number to assign the current selection (`Ctrl + 1..0`), illuminating the button with a **neon-blue highlight**.
  * Closing the drawer keeps all actively assigned control groups visible on screen for one-tap access.

#### 2. Top-Center
* **Row 1 — Formations:** `DELTA`, `BROAD`, `X`, `CLAW`, `WALL`, `SPHERE`, `CUSTOM`
* **Row 2 — Tactics:** `EVASIVE`, `NEUTRAL`, `AGGRESSIVE`

#### 3. Bottom-Left (`92 px` bottom margin)
* **`MOVE` (`M`)**: Toggles the 3D movement disc.
* **`SHIFT`**: Toggles the `Shift` modifier for vertical **3D Z-axis elevation** on the Move disc or additive multi-ship selection.
* **`PAN`**: Toggles 1-finger map panning and detaches the camera from its current ship focus.

#### 4. Right Edge (Vertically Centered)

| Button | Shortcut | Category & Function |
| :--- | :---: | :--- |
| **`FOCUS`** | `F` | **Camera:** Focuses and locks camera onto selected units. |
| **`SENSORS`** | `~` | **Camera:** Toggles the tactical Sensors Manager map. |
| **`OVERLAY`** | `CapsLock` | **Camera:** Toggles tactical unit overlays and health bars. |
| **`BUILD`** | `B` | **Production:** Opens the Construction Manager. |
| **`RESEARCH`** | `R` | **Production:** Opens the Research Manager. |
| **`LAUNCH`** | `L` | **Carrier Ops:** Launches docked strike craft from carriers/mothership. |
| **`DOCK`** | `D` | **Carrier Ops:** Orders selected craft to dock for repair/refuel. |
| **`GUARD`** | `G` | **Fleet Order:** Orders selected ships to escort/guard target. |
| **`HARVEST`** | `H` | **Resource:** Orders Resource Collectors to gather RU asteroids/dust. |
| **`SPECIAL`** | `Z` | **Ability:** Activates ship-specific special ability (e.g., Cloak, GravWell). |
| **`HYPER`** | `J` | **Navigation:** Initiates Hyperspace jump. |
| **`STOP`** | `I` | **Fleet Order:** Halts all current movement and combat orders. |
