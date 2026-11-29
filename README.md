# Arknights: Endfield — Dialogue Top Vignette Remover `v1.7`

> Removes the dark vignette band at the top of the screen during dialogue scenes while keeping the bottom subtitle backdrop intact.

---

## What It Does

During dialogue scenes, *Arknights: Endfield* places a dark gradient band across the **top** of the screen behind the UI controls (`Log`, `Hide UI`, `Auto-Play`, `Skip`).

* **Removes:** The top dark band for a cleaner, unobstructed view.
* **Keeps:** The bottom dark band so subtitles remain easy to read.
* **Safe:** Changes nothing else in the game.

---

## Requirements

* **OS:** Windows PC with *Arknights: Endfield* installed.
* **Mod Loader:** **[XXMI Launcher](https://github.com/SpectrumQT/XXMI-Launcher)** with **EFMI** (*Endfield Model Importer*) installed.
  * *Note: XXMI is a free, widely used mod loader supporting Endfield, Genshin Impact, Honkai: Star Rail, Wuthering Waves, and Zenless Zone Zero. If you don't have it yet, `Install.bat` will detect this and walk you through setup.*

---

## Installation

1. **Extract the archive:** Right-click the downloaded `.zip` file -> **Extract All** -> **Extract**.
   > *Running `Install.bat` directly from inside the zip archive will not work.*
2. **Run the installer:** Open the extracted folder and double-click **`Install.bat`**.
3. **Handle Windows prompts (if shown):**
   * If Windows displays *"Windows protected your PC"*, click **More info** -> **Run anyway**.
   * If asked *"Do you want to run this file?"*, click **Run**.
4. **Follow the prompts:** Follow the instructions in the command prompt window, pressing the corresponding letter keys (`Y`, `N`, `O`, `C`, etc.) when asked.

> **Want to inspect the script first?** Right-click `Install.bat` -> **Edit** (or open it in Notepad). All steps are documented at the top of the file.

---

## How to Play

Mods will **only** load when launching the game through XXMI:

1. Open **XXMI Launcher**.
2. Ensure **EFMI** is selected in the top-left corner.
3. Click **Start**.

*Starting the game normally via GRYPHLINK, Epic Games, or a standard desktop shortcut will launch the unmodded game.*

---

## In-Game Hotkeys

*Use the number row keys above the letters (not the Numpad).*

| Keybind | Function | Notes |
| :--- | :--- | :--- |
| **`Ctrl` + `0`** | Toggle Mod On / Off | Enabled by default every time the game starts. |
| **`Ctrl` + `9`** | Toggle Debug Overlay | **Leave off.** If the top band turns bright **BLUE** and the bottom turns **RED**, press `Ctrl + 9` up to 3 times until the colors disappear. |

---

## Troubleshooting

* **The top band is still there:**
  * Verify you launched the game through **XXMI Launcher** with **EFMI** selected.
  * Press **`Ctrl` + `0`** once in-game in case you accidentally toggled the mod off.
* **It stopped working after a game update:**
  * Major *Endfield* updates may alter the UI shader this mod targets. The top band will simply reappear without breaking anything else—check back for an updated release of the mod.

---

## Uninstallation

1. Double-click **`Uninstall.bat`** (located in the original extracted folder, or inside `XXMI Launcher\EFMI\Mods\Remove Vignette`).
   * *If you installed XXMI Launcher to a custom directory, use the copy inside your `EFMI\Mods\Remove Vignette` folder.*
2. If another mod previously used the same shader file before installation, the uninstaller will automatically restore it.

---

## Compatibility & Testing

* **Tested Game Version:** *Arknights: Endfield* `v1.7`
* **Tested Resolutions & Modes:** `2560x1440`, `1920x1080`, `1920x1440` (4:3), Windowed mode.
* **Tested Scenarios:** Standard dialogue, dialogue cutscenes, and scene fade-ins.
* **Untested:** Ultrawide (`21:9`) aspect ratios.

### Known Conflicts
* Replaces UI pixel shader **`01c7738f6e4fd613`**. Any other mod modifying this exact shader will conflict.
* Uses 3DMigoto parameter slots **`x200`** and **`x201`**.

---

## Technical Details (For Modders)

* **Installed Files (relative to `EFMI` directory):**
  * `ShaderFixes\01c7738f6e4fd613-ps_replace.txt`
  * `Mods\Remove Vignette\mod.ini` *(along with this README and `Uninstall.bat`)*
* **Silent CLI Flags:** Both `Install.bat /y` and `Uninstall.bat /y` support unattended execution without prompts.
* **Shader Logic:** Identifies the vignette via texture stretch ratios measured per UI unit, discarding pixels exclusively in the upper half of UI space (`v3.y > 0`). This ensures resolution and aspect-ratio independence.

### Changelog
* **`v1.7`** — Initial release for *Arknights: Endfield* 1.7.

---

## Disclaimer & Credits

**Disclaimer:** This is an unofficial fan modification and is not affiliated with, endorsed, or supported by Hypergryph / Gryphline. Client modifications may violate the game's Terms of Service—use at your own risk. This mod strictly alters how a single UI element renders on your screen; it does not modify core game files, account data, or network traffic.

**Credits:**
* **3DMigoto:** bo3b, DarkStarSword, and contributors
* **[XXMI Launcher](https://github.com/SpectrumQT/XXMI-Launcher) & EFMI:** SpectrumQT and the XXMI team