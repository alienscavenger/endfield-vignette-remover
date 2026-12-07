# Endfield Vignette Remover v1.7 – Maintainer handover

For anyone (person or AI) who maintains or ports this mod. It covers both the **shader fix** and the **installer package**.

- **Mod:** Arknights: Endfield, XXMI Launcher / EFMI (3DMigoto). Removes the dark band at the **top** of dialogue scenes and keeps the bottom band behind the subtitles.
- **Author:** alienscavenger
- **Versioning:** the mod version matches the Endfield version it was made for. v1.7 = Endfield 1.7.
- **Last updated:** 2026-12-07

**Status:**

- **Game version:** Arknights: Endfield 1.7.
- **Shader:** working on game version 1.7 (UI pixel shader `01c7738f6e4fd613`).
- **Installer:** the `/y` (no questions) paths were tested on Windows 11, before the latest simplifications. The interactive menus are still untested (see section 9).

---

## 1. Goal and constraints

- **Remove** the dark band at the **top** of dialogue scenes (behind Log / Hide UI / Auto-Play / Skip).
- **Keep** the bottom band, because it makes the subtitles readable.
- **Touch nothing else.** Other UI elements with a similar dark backing must stay.
- **Don't skip the draw call or disable the pixel shader.** The same shader draws icons, text, panels and most other UI.

---

## 2. The shader fix

### 2a. Code

The file is `ShaderFixes\01c7738f6e4fd613-ps_replace.txt`. It is the game's decompiled shader with this block added after `o0.xyz = r0.xyz;` at the end of `main`. The block was written on the earlier game build (shader `b08d318ffeac2dbe`) and carried over unchanged. The file name must be exact: a suffix like `_1` makes 3DMigoto ignore it.

```hlsl
  // VIGNETTE REMOVAL (resolution-independent stretch test)
  // Derivatives must be computed before any branch.
  float2 uvPerPx = fwidth(v2.xy) * float2(2048, 1024);   // atlas texels per screen pixel
  float2 uiPerPx = fwidth(v3.xy);                        // UI units per screen pixel
  float2 tpu = uvPerPx / max(uiPerPx, 1e-5);             // atlas texels per UI unit

  float vmax = max(v1.x, max(v1.y, v1.z));
  bool darkAlpha = vmax < 0.15 && v1.w > 0.0 && v1.w < 0.6;

  // Broad candidate, used only by the mode 2 readout
  bool isCandidate = darkAlpha && max(uvPerPx.x, uvPerPx.y) < 0.3;

  // Vignette signature in texels per UI unit
  bool isVignette = darkAlpha
                 && tpu.x > 0.0215 && tpu.x < 0.029
                 && tpu.y > 0.128  && tpu.y < 0.150;

  bool inRemovedHalf = v3.y > 0.0;   // top half in vertex space; unaffected by screen flips

  // Mode 2: readout of broad candidates. R = tpu.x / 0.3, G = tpu.y / 0.3, B = alpha
  if (IniParams[201].x == 2 && isCandidate)
  {
      o0 = float4(saturate(tpu.x / 0.3), saturate(tpu.y / 0.3), v1.w, 1);
      return;
  }

  if (isVignette)
  {
      // Mode 1: pure blue = discarded, pure red = kept
      if (IniParams[201].x == 1)
      {
          o0 = inRemovedHalf ? float4(0, 0, 1, 1) : float4(1, 0, 0, 1);
          return;
      }
      if (IniParams[200].x != 0 && inRemovedHalf)
          discard;
  }
```

### 2b. How it works

The vignette is a tiny patch of the UI atlas stretched across a full-width band. Normal UI is drawn at about 1 atlas texel per pixel. The vignette is drawn at a small, fixed stretch on both axes.

The stretch is measured **per UI unit** (`tpu`) rather than per screen pixel, so the same numbers hold at every resolution. The test only looks at near-black, semi-transparent pixels (`darkAlpha`). A matched pixel in the top half of UI space is `discard`ed; everything else draws normally.

| Part | Purpose |
|---|---|
| `uvPerPx` | Atlas texels moved per screen pixel (`fwidth` of the UV) |
| `uiPerPx` | UI units (`v3`) moved per screen pixel |
| `tpu` | Their ratio: atlas texels per UI unit. Depends only on the sprite size in the atlas and the element size in UI units, so it does not change with resolution |
| `darkAlpha` | Near-black vertex color and vertex alpha between 0 and 0.6. Includes the fade-in |
| `tpu` windows | The vignette's stretch signature. Every known false positive misses at least one axis |
| `v3.y > 0.0` | Top half in UI space. Unlike screen position, this does not flip |

### 2c. `mod.ini`

```ini
[Constants]
global $remove_vignette = 1
global $vignette_diag = 0

[KeyRemoveVignette]
key = NO_ALT CTRL 0
type = cycle
$remove_vignette = 1, 0

[KeyVignetteDiag]
key = NO_ALT CTRL 9
type = cycle
$vignette_diag = 1, 2, 0

[Present]
x200 = $remove_vignette
x201 = $vignette_diag
```

| Key (top-row numbers) | Effect |
|---|---|
| Ctrl+0 | Toggle the fix. On by default |
| Ctrl+9 | Diagnostic: mode 1 → mode 2 → off. Off by default |

- **No `persist`:** every launch starts with the fix on and the diagnostic off. 3DMigoto never writes these variables to `d3dx_user.ini`, so the installer doesn't touch that file. (A development build that saved them could leave lines in `d3dx_user.ini` that override the defaults; delete such lines by hand.)
- **Parameter slots:** `x200` / `x201`. If another mod uses them, change both the ini and the shader.

### 2d. Reloading and verifying

- **F10** reloads shaders and ini only when hunting mode is on. Otherwise, restart the game. F10 also resets ini variables to their `[Constants]` values.
- **Compile errors are silent.** If the shader fails to compile, 3DMigoto keeps the previous one without saying so. `d3d11_log.txt` is not written with the default `debug = 0`. To catch errors, test-compile outside the game, e.g. `D3DCompile` from `d3dcompiler_47.dll` with entry `main` and target `ps_5_0`.
- **Check every edit with mode 1** before judging the normal view.

---

## 3. Technical findings

### 3a. Identifiers

| Item | Value |
|---|---|
| UI pixel shader | `01c7738f6e4fd613` since the November 2026 update (was `b08d318ffeac2dbe`) |
| Sibling variant, not patched | `efd03dbeca26e8f3`: 5th texture, reads `v2.xyzw`, does not draw the vignette |
| Text pixel shader, not affected | `8241579e34ea6fc2` |
| UI atlas sampled by the vignette | 2048x1024 BC7 |

### 3b. Shader inputs

- `v0` = `SV_Position`. **Not reliable for top/bottom** (see 3d).
- `v1` = vertex color, RGBA.
- `v2.xy` = atlas UV.
- `v3.xy` = UI-space position. 0 at the screen center, **y up**: the top band is positive, the bottom band negative. About 0.93 UI units per screen pixel at 1440p.
- `v4` is unused.
- For these draws the effective output is `(t0 sample + cb0[5]) * vertex color`.

### 3c. The atlas position moves

The vignette's atlas patch sits at a different UV from launch to launch, and differs between dialogue and dialogue cutscenes. The atlas is probably packed at runtime. This is why detection by UV range does not work.

### 3d. Screen orientation flips; `v3.y` does not

`v0.y`-based top/bottom tests flip after some UI state changes: pressing Skip, switching between controller and mouse/keyboard, possibly others. The flip then sticks. `v3.y` keeps its sign in every state and at every resolution.

### 3e. Stretch measurements and false positives

Measured at 2560x1440 in screen-pixel units (`tpp`). The `tpu` windows are these values divided by about 0.93.

| Element | tpp.x | tpp.y | Alpha | Result |
|---|---|---|---|---|
| Dialogue top band (also during fade-in) | 0.024 | 0.131 | 0.46 (0.06–0.46 while fading in) | Removed |
| Dialogue bottom band | 0.024 | 0.126 | 0.47 | Matched, kept (bottom half) |
| Event Center backdrop | 0.002 | 0.212 | 0.40 | Fails on x |
| Operator "Level Up" box | ~0.01 | 0.021 | 0.50 | Fails on y |
| Ability matrix skill bars | 0.012 | 0.087 | 0.04 | Fails on both |
| AIC full-width bottom band | | | | Matches the broad test; bottom half, so kept |

The alpha range is kept wide on purpose. The stretch is constant during the fade-in, so the band is removed from its first frame.

### 3f. Tested

- **Game version:** 1.7.
- **Resolutions:** 2560x1440, 1920x1080, 1920x1440 (4:3), windowed. Mode 1 showed the top band blue and the bottom band red, including during the fade-in.
- **Scenes:** dialogue cutscenes work. Event Center, operator screen, ability matrix and Talent Nodes show no match.
- **Lowest texture quality:** works.
- **Untested:** ultrawide (21:9). If the UI canvas gets wider there, `tpu.x` may drop below 0.0215. Lowering the x bound to about 0.016 should be safe against the known false positives.
- **After the November 2026 port:** confirmed working in game. The full resolution list and the false-positive screens have not been re-checked yet.

### 3g. November 2026 shader changes (`b08d...` → `01c7...`)

- **`cb1` changed:** it grew from 20 to 23 entries and was renumbered. The fix reads no `cb1` values, so this didn't matter.
- **New optional radial tint path:** behind `cb1[4].w > 0.5`, the shader can blend toward `cb1[11]` by distance from `cb1[10].xy` in `v3` space. The dialogue vignette still uses the stretched-sprite path. **If a future update moves the vignette to this new path, the stretch test will stop matching.** The load test would still color it magenta; the "which axis fails" snippet would show nothing.

---

## 4. Diagnostics

**Built in (Ctrl+9):**

| Mode | Shows | Use |
|---|---|---|
| 1 | Pure blue = removed, pure red = matched but kept | Final check; finding false positives |
| 2 | R = `tpu.x / 0.3`, G = `tpu.y / 0.3`, B = alpha, on all broad candidates | Measuring a band. Convert: `tpu.x` = R × 0.3 / 255, `tpu.y` = G × 0.3 / 255 |

Mode 2 also colors broad candidates. Where layers overlap the topmost wins, so find the spot with mode 1 first.

**Extra snippets.** Paste these in place of the mode 2 block.

Load test (is the shader running at all?):

```hlsl
  o0 = float4(1, 0, 1, 1); return;
```

Which `tpu` axis fails:

```hlsl
  if (darkAlpha)
  {
      bool xOk = tpu.x > 0.0215 && tpu.x < 0.029;
      bool yOk = tpu.y > 0.128  && tpu.y < 0.150;
      if (xOk && yOk)  o0 = float4(1, 1, 1, 1);   // white:   matches
      else if (xOk)    o0 = float4(1, 1, 0, 1);   // yellow:  tpu.y out of window
      else if (yOk)    o0 = float4(0, 1, 1, 1);   // cyan:    tpu.x out of window
      else             o0 = float4(1, 0, 1, 1);   // magenta: both out
      return;
  }
```

`v3.y` sign readout (if the wrong band ever disappears):

```hlsl
  if (isVignette)
  {
      o0 = float4(v3.y > 0 ? 1 : 0, v3.y < 0 ? 1 : 0, saturate(abs(v3.y) / 1500.0), 1);
      return;
  }
```

---

## 5. Porting to a new game update

**Symptom of a hash change:** the band comes back. The old `-ps_replace.txt` is ignored silently because the game no longer uses that shader.

1. **Dump the shaders.** Set `export_hlsl = 2` in `d3dx.ini`, launch, and open a dialogue. 3DMigoto writes shaders to `ShaderCache\<hash>-ps_replace.txt`. **Turn it off again right away.** In November 2026 the game crashed about 2 minutes into each launch while export was on, but the UI shader was dumped before that.
2. **Search for the shader by its content, not its hash.** These four lines identified it in November 2026: `255 * v1.w`, `cb0[5].xyzw + r1.xyzw`, `float2(200,200)`, `3.14159274`. Pick the candidate whose inputs match the old shader: `v1.xyzw`, `v2.xy`, `v3.xy`, `v5.xyw`, textures t0–t3.
3. **Add the block from 2a** after `o0.xyz = r0.xyz;` and save the file as `ShaderFixes\<newhash>-ps_replace.txt`.
4. **Test-compile** it outside the game (see 2d).
5. **Check in game:** run the load test if needed, then mode 1 in a dialogue.
6. **If the band isn't colored:** run the "which axis fails" snippet. Read the band in mode 2 and re-center the `tpu` windows, keeping about ±15% margin on x and ±8% on y.
7. **If the wrong band turns blue:** run the `v3.y` readout before touching `inRemovedHalf`.
8. **Re-check the false-positive screens** (3e) with mode 1.
9. **Update the package** (see 10).

Note: XXMI Launcher may rewrite `d3dx.ini` on launch, so don't rely on old backups of it.

---

## 6. Dead ends (don't retry these)

- **UV-range detection:** the atlas patch moves between launches.
- **`v0.y` for top/bottom:** flips on Skip and on input-type switches.
- **`max(tpp) < 0.3` as the whole test:** far too broad; it matches every stretched solid fill.
- **Narrow alpha window:** would let the fade-in show.
- **Screen-pixel `tpp` windows:** only worked at one resolution.
- **`ddx`/`ddy` on vertex alpha:** vertex alpha is flat across each quad.
- **Decoding the vertex buffer dump:** unreliable (denormal floats read as zero).

**Untried fallback:** flag full-width quads in the vertex shader and pass the flag through the unused `v4`.

---

## 7. Installer package

The installer is `.bat` scripts, shipped as the repo contents (or a zip of them), made for players who have never modded. It needs no admin rights. Everything is written inside the player's `XXMI Launcher\EFMI` folder. It writes nothing to the registry and adds no Windows Settings > Apps entry, to keep the scripts as short and easy to review as possible.

```
endfield-vignette-remover\
  Install.bat
  Uninstall.bat
  README.md                               player readme (shown on GitHub, also copied into the mod folder)
  files\01c7738f6e4fd613-ps_replace.txt   the shader
  files\mod.ini
  .gitattributes                          repo only: keeps .bat/.txt/.ini byte-for-byte (-text)
  AGENT.md                                repo only: this file (maintainer handover for people and AI agents)
```

Install.bat refuses to run ("extract the zip first") unless `README.md`, `Uninstall.bat` and both `files\` entries sit next to it, so keep those names in sync with the scripts.

The `.bat` files are CRLF and ASCII only. README.md is UTF-8 Markdown. The shader file is LF, as dumped by 3DMigoto; that's fine.

SHA-256 (v1.7):

| File | SHA-256 |
|---|---|
| Install.bat | 8c3950680dd928a14c7df45b5af4e87eb9ccae8dbadb6b587844e9277bcae543 |
| Uninstall.bat | d528f7f65ddd7d1876c99d2600742aa44d10d8fbeaf5a9f11ef9e066faab6e88 |
| README.md | 8e44e4f010f97dd8f4c3f31d41281639903d40ecee96d4f1990e9f414336cf88 (as stored in git) |
| files\01c7738f6e4fd613-ps_replace.txt | 9d6b0a500f25178d969f10e8b06836c290bbaa52434eba502efdf7af6a6f69bf |
| files\mod.ini | 8b73fd7be1b9cc31971e2a558a0fb798431859900e68680d7fedcba760a4443a |

### What gets installed

| Target | Content |
|---|---|
| `EFMI\ShaderFixes\01c7738f6e4fd613-ps_replace.txt` | The shader. Contains the marker `VIGNETTE REMOVAL`, which the scripts use to tell "ours" from another mod's file |
| `EFMI\Mods\Remove Vignette\` | `mod.ini`, `README.md`, `Uninstall.bat` |
| `EFMI\Mods\Remove Vignette\Backup\` | Only if another mod already used the same shader. Restored on uninstall |

---

## 8. Install.bat and Uninstall.bat

### Install.bat

1. **Zip check.** If `files\` or the other scripts are missing (the player ran it from inside the zip), it says "extract the zip first" and stops.
2. **Intro and disclaimer,** then Y/N.
3. **Find EFMI,** in this order:
   1. `%APPDATA%\XXMI Launcher\EFMI`, then `%LOCALAPPDATA%\...`.
   2. Windows' installed-programs list (HKCU, HKLM, WOW6432Node), read only: entries whose DisplayName contains "XXMI".

   A folder only counts if it has `d3dx.ini` and `d3d11.dll`, and `d3dx.ini` mentions "Endfield". This rejects the other games' importer folders.
4. **Not found:** a help menu.
   - **No XXMI:** O opens the XXMI releases page, C checks again, F lets the player drag in a folder, Q quits. The on-screen steps: download the `.msi`, More info > Run anyway, Quick Installation, Endfield tile, EFMI icon, Install.
   - **XXMI without EFMI:** shorter steps, and L opens the launcher.
5. **Found:** shows the path and asks "Install here?". N goes to the drag-a-folder prompt. The prompt accepts EFMI, the XXMI root, or `EFMI\Mods` / `EFMI\ShaderFixes`.
6. **Install:**
   1. Other copies of this mod in `Mods` are turned off: their folder is renamed to `DISABLED <name>` after asking. Nothing is deleted.
   2. Another mod's shader in the same slot is backed up, once only.
   3. Files are copied.
7. **Done screen:**
   - Reminds the player to start the game from XXMI Launcher, that Ctrl+0 toggles the mod, and that Uninstall.bat removes it.
   - Warns if `Endfield.exe` is running.
   - Offers to open XXMI Launcher.

`/y` runs with no questions; `/y "C:\path"` also gives the folder. Exit codes: 0 ok, 1 cancelled / not extracted, 2 EFMI not found, 3 copy failed.

### Uninstall.bat

1. **Find EFMI.**
   - When run from the installed mod folder, it copies itself to `%TEMP%` and re-runs from there (`/fromtemp "<EFMI>"`) so it can delete its own folder.
   - Otherwise (the copy in the zip) it only checks the default `%APPDATA%\XXMI Launcher\EFMI`. For a custom XXMI location it tells the player to use the installed copy instead.
2. **Nothing installed:** if no mod folder and no marked shader is found, it says "Nothing to remove".
3. **After Y/N:**
   1. Delete the shader only if it has the marker, then restore any backup into the empty slot.
   2. Delete the mod folder, with one retry after about 1 s.
4. Folders renamed to `DISABLED ...` are left alone.

`/y` runs with no questions.

### Batch-script rules (keep them when editing)

- **Line endings:** CRLF, ASCII only (the `.bat` files).
- **No `&&` / `||` after external programs.** Use `if errorlevel 1` / `if not errorlevel 1` on the next line. This style also works in Wine, where `&&`/`||` are unreliable.
- **No `findstr`.** Use `%SystemRoot%\System32\find.exe` with redirected input (`< file`). The full path avoids a Git/Cygwin `find` on PATH; redirected input avoids find's header line.
- **No `%var%` paths inside `( ... )` blocks.** A `)` in a path breaks them; use `goto` style.
- **Subfolder listing:** use `for /f ... ('dir /b /ad ...')`, not `for /d`.
- **Subroutines:** end with an explicit `exit /b 0` / `exit /b 1` when the caller checks errorlevel.
- **Echo text:** blank lines with `echo.`; `>` must be written as `^>`.

---

## 9. Testing status

### Windows 11, `/y` mode, against fake EFMI trees

Run on the pre-release build. That build also had a cleanup step for a shader file from an earlier internal build. The current scripts are the same apart from that step being removed, and they have not been re-run since.

All of these passed:

- Fresh install
- Reinstall
- Uninstall from the installed copy (the folder itself is removed too)
- Another mod's `01c7...` file: backed up and restored byte-identical
- The "restart the game" line appears while `Endfield.exe` runs

**Caution:** `Uninstall.bat /y` run from the zip folder acts on the real `%APPDATA%\XXMI Launcher\EFMI`. To test against a fake tree, run the installed copy inside the fake tree instead.

### Wine 9, earlier internal build

All of these passed (with a stand-in `find.exe`, since Wine's lacks `/v` and `/i`):

- Duplicate copies turned off
- Backup and restore of another mod's shader
- `d3dx_user.ini` cleanup
- XXMI missing
- Custom XXMI location found through the installed-programs list
- A folder given as the XXMI root, or `Mods\` with a trailing slash
- A non-Endfield folder rejected
- "Extract first" when run without the rest of the zip

### Still to test before wide release

1. Re-run the `/y` tests above on the current scripts: fresh install, reinstall, uninstall, and the backup/restore of another mod's file.
2. Every interactive menu branch (Y/N, O/C/F/Q, L), including C after a real XXMI install.
3. What SmartScreen / "Open File – Security Warning" shows for a `.bat` from a downloaded zip. Match the README wording to it.
4. Dragging a folder into the console (option F).
5. Whether the real XXMI `.msi` writes `InstallLocation`. If not, custom installs fall back to option F.
6. Mode 1 at every resolution in 3f, and the false-positive screens, on the current game build.

---

## 10. Releasing a new version

1. Port the shader if needed (section 5). Replace `files\<hash>-ps_replace.txt`.
2. If the hash changed:
   - Update `SHADER=` in **both** scripts.
   - Players who update will still have the previous release's marked shader file, which the game no longer uses. Add a step that deletes it on install and uninstall, but only if it has the marker. Uninstall.bat's `:is_ours` / `:remove_shader` helpers already take a file name, so call them with the old one.
   - Update the README "Conflicts" / "Technical" sections and the version history.
3. Set `VERSION=` in Install.bat and the README header to the Endfield version the release is for. The mod version always matches the game version (v1.7 for Endfield 1.7). Rename the folder and the zip to match.
4. Re-test (section 9).
5. If you publish a zip (e.g. as a GitHub Release asset), include only the five package files (section 7) and post the zip's SHA-256 in the release notes.
6. In the release notes:
   - Point players to README.md.
   - List the tested and untested resolutions.
   - Say "use at your own risk": Hypergryph/Gryphline's terms may not allow client modifications.
   - Credit 3DMigoto (bo3b, DarkStarSword and contributors) and XXMI Launcher / EFMI (SpectrumQT).

---

## 11. Decisions

- **`.bat` instead of an `.exe`:**
  - It can be read in Notepad.
  - Antivirus flags it less often.
  - An unsigned NSIS `.exe` was built and worked, but was dropped.
- **Signing wasn't worth it:**
  - Microsoft's low-cost signing service is limited to certain countries.
  - OV/EV certificates cost roughly $129–350+ per year and need an HSM or token.
  - Since 2024 even EV no longer skips SmartScreen.
  - XXMI's own `.msi` is unsigned too.
- **No `d3dx_user.ini` cleanup.** The released `mod.ini` has no `persist`, so players never have lines to clean. The step was removed to keep the scripts bare.
- **No registry, no Settings > Apps entry.** Earlier builds registered an uninstall entry. It was removed to keep the installer as bare and easy to review as possible; players uninstall with `Uninstall.bat`.
- **`.msi` was considered** and rejected. It handles custom-path detection and backups less well than a script.
